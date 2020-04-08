SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[spqGetMthEndInfo_Mark]
(
	/*
		EXEC [test].[spqGetMthEndInfo_Mark]
			@pCompNo = 10,
			@pYearMth = '201711',
			@pAgentCodeIn = '9500026697',
			@pLineGrp = '',
			@pTranType = 'H', 
			@pIsSummary = 'Y',
			@pCreateRec = 'Y',
			@pTryRunMode = '1',
			@pLocationGrp = 'All',
			@pGlobalPointFxRate = '1.000000',
			@pFxRate_ForeignToHKD = '0.000000',
			@pCurrFxRateLst = null,
			@pUpdBy = 1000000124,
			@pErrMessage = '',
			@pRtnCode = 0

		exec [spa].[SetMthEndInfo] 10, '201507', '1000010180', '', 'H', 'N', 'N', 1, '', 0, 0, null, 1000000000, 0, ''

	*/
	/* Month End Process 月結
		@pTryRunMode
		0 - Normal (No need to save data to eSettleTran_TryRun Table)
		1 - 有轉碼/有消費 (save to TryRun Table)
		--------
		AUD Rolling -> (wFxRateCurrToLocal) AUD -> Commission -> (LocalToHKD:DailyRate) HKD [macau 出海外糧]
		RMB Rolling -> (wFxRateCurrToLocal) AUD -> Commission -> (LocalToHKD:DailyRate) HKD [macau 出海外糧]
		Import Drink (馬尼拉,澳門) -> (HKDToLocal:Divide DailyRate)
	*/
	@pCompNo int,
    @pYearMth VARCHAR(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pTranType varchar(1),			-- '', H, D
	@pIsSummary varchar(1),		-- Y/N (for pTranType='H')
	@pCreateRec varchar(1),		-- Y/N (Y-Save to Table, N-Preview)
	@pTryRunMode varchar(2)='0',	-- 0 - Normal, 1 - Try Run (For 消費SMS)
	@pLocationGrp varchar(15) = '',			-- '' only return commListDtl table
	@pGlobalPointFxRate numeric(12,6),			-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency (eg. AUD to HKD 8, Foreign to HKD) 
												-- ** use CurrList Daily Rate Instead	
	@pFxRate_ForeignToHKD numeric(12,6),		-- no use
	@pCurrFxRateLst xml,
	@pUpdBy bigint,	
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
	
	/** 
		@pLocationGrp = ''			-- For 查數易 Agent Summary get comm drink, only return commListDtl table
		@pLocationGrp = LocationGrp	-- For 獨立場月結 (old)
		@pLocationGrp = 'ALL'		-- For 綜合月結 [所有場mix] (new)
		-----------------------------------------
		Current MonthEnd gei Location:
		mac01
		aust01
		philip02 [philip02 +philip01] (卡卡灣, exclude all PHP Rolling)
		kor01
		-----------------------------------------
		Card Expense Compare Rule:
			*** total 積分= 前累積分+Free Expense+當月積分+匯入澳門積分			
			if total 積分 < bf card expense, then (total drink * 0.8)
			if total 積分 >= bf card expense, then (card expense / 0.8)
		轉碼 Remark:
			-- AUD Rolling -> (wFxRateCurrToLocal) AUD -> Commission -> (LocalToHKD:DailyRate) HKD [macau 出海外糧]
			-- CNY Rolling -> (wFxRateCurrToLocal) AUD -> Commission -> (LocalToHKD:DailyRate) CNY [macau 出海外糧]
			-- Import Drink (馬尼拉,澳門) -> (HKDToLocal:Divide DailyRate)
		Other Remark:
			-- 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
			-- 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
			-- 扣佣金Priority: 1 Commission (Other than @sLocationCurrCode) > 2 Commission (Is @sLocationCurrCode) > 3 commission (using DailyRate and 出糧 at Macau)		
			-- Macaua, Philip 佣金 扣其他場消費, 要 1:0.8
		-----------------------------------------
		deduct flow:
		step 01  -> 積分表	-Get All Points (贈送積分, Free Expense, 前累積分, 當月積分)
							-Set IsDrinktoCash to 'N' when 月息積分 or In CompExcludeDrinkToCash List
					** 扣積分Priority: 贈送積分> 過期積分 (前累+本月) > Free Expense> 前累積分> 當月積分> Global 馬尼拉,澳門積分
					** 扣消費Priority: 負積分> 累欠費(前欠消費+本月消費) > 累欠卡消費(前欠卡消費+本月卡消費)
					** 贈送積分 & Global (馬尼拉,澳門)積分互扣1:1, 其他地方8拆使用
					** 贈送積分(澳門), 月息積分(澳門), 澳洲積分, 韓國積分(其實韓國係無積分)=> 無折現
		-------
		step 02  -> Add Record which have (BF Drink, Current Exp, Bonus Points) but no Rolling
					Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
				    Update 'Allow to Use' base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) For Card Expense
		-------
		step 03  -> negative Card Expense Deduct positive card Expense
		step 04  -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
		-------
		#1: 消費 = (負積分(1) + 前欠消費(包括前卡消費)(2) + 本月消費(3))
		#2: 積分 = (前累電投積分(1) + 月息積分(2) + 本月電投積分(3) + 前累積分(4) + 當月積分(5))
		step 05  -> SET Expense DeductPriority (通用消費>永利消費)
		
		-------
		step 05A1 -> Create #sDeduct_ExpCompareList (Local)
				  -> 贈送積分 - 消費#1
					 (base on wDrinkDeductPriority) 	
		-------
		step 05B1 -> Create #sDeduct_ExpCompareList (Local)
				  -> (過期積分#2) - 消費#1
					 (base on wDrinkDeductPriority) (永利)	

		step 05B2 -> Create #sDeduct_ExpCompareList (Local)
				  -> (未過期積分#2) - 消費#1
					 (base on wDrinkDeductPriority) (永利)	
		-------
		step 05C1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05C1 Point 1 - 贈送積分扣(負積分 + 前欠消費)
				  -> Step 05C1 Point 2 - 贈送積分扣(前欠卡消費)
				  -> Step 05C1 Point 3 - 贈送積分扣(本月消費 + B分消費)
				  -> Step 05C1 Point 4 - 贈送積分扣(永利用大)
				  -> Step 05C1 Point 5 - 贈送積分扣(本月卡消費)
					 (base on wDrinkDeductPriority) (通用>永利)
		-------
		step 05D1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05D1 Point 1 - 過期積分#2 扣(負積分 + 前欠消費)
				  -> Step 05D1 Point 2 - 過期積分#2 扣(前欠卡消費)
				  -> Step 05D1 Point 3 - 過期積分#2 扣(本月消費 + B分消費)
				  -> Step 05D1 Point 4 - 過期積分#2 扣(永利用大)
				  -> Step 05D1 Point 5 - 過期積分#2 扣(本月卡消費)
					 (base on wDrinkDeductPriority) (通用>永利)

		step 05D2 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
				  -> Step 05D2 Point 1 - 未過期積分#2 扣(負積分 + 前欠消費) 
				  -> Step 05D2 Point 2 - 未過期積分#2 扣(前欠卡消費)
				  -> Step 05D2 Point 3 - 未過期積分#2 扣(本月消費 + B分消費) 
				  -> Step 05D2 Point 4 - 未過期積分#2 扣(永利用大) 
				  -> Step 05D2 Point 5 - 未過期積分#2 扣(本月卡消費) 
					 (base on wDrinkDeductPriority) (通用>永利)
		------- 	
		step 06  -> Update Expense Remain And Negative Drink Remain	(未扣佣金前)					
		------- 
		step 07  -> Create #sDeduct_ExpCompareList 
				 -> (跟Commission Rate 化做 HKD再　日Rate　化做當地貨幣 消費化做當地貨幣時做月Rate)
		Step 07A1 -> Use 佣金 - 負佣金 - (負積分 + 前欠消費 + 本月消費 + 卡消費)
		Step 07B1 -> Use 佣金 - Penalty  (Local And Global Location Deduct)
		-------					 
		step 08  -> Update Expense Remain And Negative Drink Remain	(未扣佣金後)	
		-------
		step 09  -> Check BF remain, Current Drink Remain (Expire)
				    remain drink which is expire at current period will Change Drink to Cash (DrinkToCash)
		step 10  -> BF Drink (Expire), 共用 Cur Drink (Expire) Change to DrinkToCash And Deduct Remain IOU Penalty after Commission Deduct
				 -> can only use DrinkGrp=0 gei DrinkToCash (wDrinkShareToCash)
		-------
		step 11  -> Create MthEndLst, MthEndLst_Bonus
				 -> update BF drink, BF Remain to Next Month, BF Drink to Cash, Drink Remain, Global Point, Free Drink, DrinkRemain, BF Exp, BF Penalty, 
					Expense, Card Expense, Commission to MthEndLst					
		step 12  -> Create RollCommissionDtlSum
		-------
		step 13  -> Create Record to DB
		step 14  -> Display Process Result
		-------
		--Insert Into eSettleTranDtlSum ------------------
			--不包括wCommExpSettle, 要用ExpRemain (未扣佣金前) 先岩, 因為wCommExpSettle 係扣左幾多Expense, 但未扣果D唔知, 同如果澳門出, DrinkToCash 同 ExpRemain 都要用日rate to HKD
			--如果有人民幣,港幣 gei 澳幣佣金可直扣 澳幣超額消費, 因為大家都係日rate(日月一樣)
			--得韓幣同澳幣 gei 澳幣佣金 唔可以直接扣 
			--如果係本地出 就分開每種出佣貨幣出佣
			--如果係澳門出 HKD同人民幣就照出 其他貨幣就用番港幣出
			--Refer 'Revert the AUD currency to Rolling Currency then change to HKD', 'Add Drink to Cash to Commission', 'Add ExpRemain to Commission'
	**/
)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
-- added by clifford
	Create table #sAllCompAgent
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,
		wCageCodeIn VARCHAR(14),    
        wAgentCodeIn varchar(14) ,
        UNIQUE Clustered (wCompNo,wCageCodeIn,wAgentCodeIn)
    )
--    	
	Create table #sAgentUnShowList
    (	
        wAgentCodeIn varchar(14) 
    );

	Create table #sAgentSettleLevelList
    (	
        wAgentCodeIn varchar(14) 
		--UNIQUE Clustered (wAgentCodeIn)
    );

    Create table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
		wCageCodeIn VARCHAR(14), 
    	wRollTypeCode varchar(10) ,
		wPlayType varchar (10) ,
		wChipCode varchar (10) ,
		wCurrCode varchar (3) ,
		wAgentCodeIn varchar(14) ,
		wLvlAgentCodeIn varchar(14) ,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wIsRewards VARCHAR(1),
		wType varchar(1)  default '',  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );
    
    Create table #sIOUBonus
    (	            
		wRid bigint not null,
        wRollTranNo varchar(14) , 
        wHoldAgentCodeIn varchar(14) , 
        wStatus varchar(2) ,
        wPartialPercentage numeric(16,6) null default 0,
        wBonusRate numeric(18,6) null default 0,
		wDrinkGrp int
        UNIQUE Clustered (wRollTranNo)
    );
    
    Create table #sRollList_Bonus
    (			
        wCompNo int,    
		wCageCodeIn VARCHAR(14),
        wRollTranNo varchar(14) ,
		wYearMth varchar(6) ,
        wAgentCodeIn varchar(14) ,
        wCardCode nvarchar(5) ,
        wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
        wCurr varchar(3) ,
		wCustType varchar(1) ,
        wRolling NUMERIC(22,4) default 0,        
        wBonusType varchar(10) , -- NORMAL, MONTHLY (月結M)
		wBonusStatus varchar(1) , -- Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
        wRollStatus varchar(1) , -- O - 未離場, C - 離場		
        wBonusRid bigint null,
        wHoldAgentCodeIn varchar(14) , 
        wPartialPercentage numeric(16,6) null default 0,        
        wBonusRate numeric(18,6) null default 0,
        wBonusRate_ToHolder numeric(18,6) null default 0,
        wBonusRate_ToRollAgent numeric(18,6) null default 0,
		wDrinkGrp int,
		wShowType varchar(3)
    );
     
	Create table #sRollList
    (	
        wCompNo int,    
		wCageCodeIn VARCHAR(14),    
        wAgentCodeIn varchar(14) ,
        wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(30) ,
		wChipCode varchar(10) ,
        wCurr varchar(3) ,
		wCustType varchar(1) ,
        wRolling NUMERIC(22,4) default 0,
		wDrinkGrp int,
		wIsLocalCapital char(1),	-- for oversea
		wCommRate NUMERIC(18,6) default 0,	-- for BPlay
    	wComm NUMERIC(18,4) default 0,	-- for BPlay
		wDrinkRate NUMERIC(18,6) default 0,	-- for BPlay
    	wDrinkShare NUMERIC(18,4) default 0,	-- for BPlay
		wShowType varchar(3),
		wIsTelbRolling char(1),
		wIsSCGunner CHAR(1),
		wPointSettleType VARCHAR(10)
    );
    
    CREATE TABLE #sMthEnd_BPlayList (
		RowID BIGINT NOT NULL ,
        wCompNo INT,
        wAgentCodeIn VARCHAR(14) NOT NULL ,
        wRefNo VARCHAR(20) NULL ,
        wSessionID BIGINT,
        wCommRate NUMERIC(18,6) DEFAULT 0,
        wSettleCommission NUMERIC(18,6) DEFAULT 0,
        wSettleCurrCode VARCHAR(3),
        wToAgentCodeIn VARCHAR(14),
        wCapitalType VARCHAR(15)
	);	
	    
    Create table #sCommList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL primary key,
		wPriority smallint,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14) ,    	
    	wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
    	wCurr varchar(3) ,
		wCustType varchar(1) ,
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wRollingOrg NUMERIC(22,4) default 0,
    	wCommOrg NUMERIC(18,4) default 0,    	
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
    	wRolling NUMERIC(22,4) default 0,
		wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wCommExpSettle NUMERIC(18,4) default 0,
    	wCommBFExpSettle NUMERIC(18,4) default 0,    	
		wCommPenaltySettle NUMERIC(18,4) default 0,
		wCommExternalExpSettle NUMERIC(18,4) default 0,
    	wDrinkShareSettle NUMERIC(18,4) default 0,
    	wDrinkNonShareSettle NUMERIC(18,4) default 0,
    	wDrinkShare_NegativeRemain NUMERIC(18,4) default 0,
        wDrinkNonShare_NegativeRemain NUMERIC(18,4) default 0,
		wDrinkShare_NegativeRemain_Final NUMERIC(18,4) default 0,
        wDrinkNonShare_NegativeRemain_Final NUMERIC(18,4) default 0,
    	wDrinkToCash NUMERIC(18,4) default 0,
		wDrinkToCashSettle NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
    	wDrinkShareExpirePeriod varchar(6) ,
    	wDrinkNonShareExpirePeriod varchar(6) ,
    	wDrinkGrp INT ,
		wAllowToDeductCardExp varchar(1) ,
		wSettleCurrCode varchar(3)  default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),		
		wFxRateLocalToHKD_Exp NUMERIC(12,6),
		wShowType varchar(3),
		wCommDeductPriority smallint null,
		wDrinkDeductPriority smallint null,
		wLocationGrp VARCHAR(15),
		wFxRateType CHAR(1),
		wIsTelbRolling char(1),
		wIsSCGunner CHAR(1),
		wPointSettleType VARCHAR(10),
		wIsRewards VARCHAR(1) DEFAULT 'N'
    	UNIQUE Clustered (wAgentCodeIn, wDrinkGrp, wRID, wLocationGrp)
    );
	CREATE NONCLUSTERED INDEX IDX_COMMLIST2 ON #sCommList (wRID)

    Create table #sCommListDtl
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14) ,
    	wDnAgentCodeIn varchar(14) ,
    	wRollTypeCode varchar(10) ,
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
    	wCurr varchar(3) ,
		wCustType varchar(1) ,
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
    	wCommRate NUMERIC(18,6) default 0,
    	wDrinkRate NUMERIC(18,6) default 0,
		wRollingOrg NUMERIC(22,4) default 0,		
    	wCommOrg NUMERIC(18,4) default 0,
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
		wRolling NUMERIC(22,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wDrinkGrp INT ,
    	wIsBonus varchar(1)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wBonusType varchar(10)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
    	wCondition varchar(5)  default '',  -- KEEP
    	wRollTranNo varchar(14) ,
		wSettleCurrCode varchar(3)  default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wFxRateLocalToHKD_Exp NUMERIC(12,6),
		wCommDeductPriority smallint null,
		wIsLocalCapital char(1),		-- for oversea
		wShowType varchar(3),
		wIsTelbRolling char(1),
		wIsSCGunner CHAR(1),
		wPointSettleType VARCHAR(10),
		wIsRewards VARCHAR(1) default 'N' 
    );  
		
    Create table #sPenaltyList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPenaltyRID bigint,
		wYearMth varchar(6) ,
		wCompNo int,       
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14) ,
		wCurrCode varchar(3),		
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
		wFxRateCurrToHKD_Pen_OrgTran NUMERIC(12,6) default 0,
		wFxRateCurrToHKD_Pen NUMERIC(12,6) default 0,
		wPenaltyOrg NUMERIC(18,4) default 0,
        wPenalty NUMERIC(18,4) default 0,
        wPenaltySettle NUMERIC(18,4) default 0,
        wSettleRID bigint,
		wMType varchar(10),
		wLocationGrp VARCHAR(15),
		wDeductSeq INT,
		wRateType CHAR(1)
    );    

	Create table #sExpSummaryList
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType VARCHAR(20),		-- BF_EXP, CUR_EXP, NEGPOINT_EXP, BPOINT_EXP
		wRecordRID bigint null,
		wCompNo int null,      
		wCageCodeIn VARCHAR(14) null,
        wAgentCodeIn varchar(14) ,  
		wAgentCode nvarchar(20) ,
		wCurrCode varchar(3) ,
		wFxRateLocalToHKD_Exp_OrgTran NUMERIC(12,6) default 0,
		wFxRateLocalToHKD_Exp NUMERIC(12,6) default 0,
        wExpirePeriod varchar(6),
		wExpShare_Org NUMERIC(18,4) default 0,
        wExpNonShare_Org NUMERIC(18,4) default 0,
		-----
        wExpShare NUMERIC(18,4) default 0,
        wExpNonShare NUMERIC(18,4) default 0,
        wExpShareSettle NUMERIC(18,4) default 0,
        wExpNonShareSettle NUMERIC(18,4) default 0,
		-----
        wExpShareRemain NUMERIC(18,4) default 0,
        wExpNonShareRemain NUMERIC(18,4) default 0,
		wExpShareRemain_Final NUMERIC(18,4) default 0,
        wExpNonShareRemain_Final NUMERIC(18,4) default 0,
        wDrinkGrp INT  null,
		wExpGroup varchar(10) , 
        wSubCard varchar(1) ,
        wFreeExp varchar(1) default 'N',
		wFxRateRMB NUMERIC(12,6) default 0,
		wFxRateHKD NUMERIC(12,6) default 0,
		wSettleCurrCode varchar(3) ,
		wSettleRID bigint,
		wExpTypeDeductPriority smallint NULL,
		wLocationGrp VARCHAR(15)

		UNIQUE Clustered (wType, wAgentCodeIn, wRID)	
    );

	Create table #sPointSummaryList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType VARCHAR(20),		-- BONUS_POINT, FREE_POINT, MTHINT_POINT, BF_TELB_POINT, BF_POINT, CURRENT_POINT, CUR_TELB_POINT
		wRecordRID bigint null,
		wCompNo int null,     
		wCageCodeIn VARCHAR(14) NULL, 
        wAgentCodeIn varchar(14) ,  
		wCurrCode nvarchar(5),
		wYearMth VARCHAR(6),
		wFxRateLocalToHKD_Point_OrgTran NUMERIC(12,6) default 0,
		wFxRateLocalToHKD_Point NUMERIC(12,6) default 0,
        wExpirePeriod varchar(6),
		wDrinkMix_Org NUMERIC(18,4) default 0,
		wDrinkShare_Org NUMERIC(18,4) default 0,
        wDrinkNonShare_Org NUMERIC(18,4) default 0,
		-----
		wDrinkMix NUMERIC(18,4) default 0,
        wDrinkShare NUMERIC(18,4) default 0,
        wDrinkNonShare NUMERIC(18,4) default 0,
		wDrinkMixSettle NUMERIC(18,4) default 0,
        wDrinkShareSettle NUMERIC(18,4) default 0,
        wDrinkNonShareSettle NUMERIC(18,4) default 0,
		-----
		wDrinkShareToCash_Point NUMERIC(18,4) default 0,
        wDrinkShareToCash NUMERIC(18,4) default 0,
        wDrinkShareToCashSettle NUMERIC(18,4) default 0,
		wDrinkNonShareToCash_Point NUMERIC(18,4) default 0,
		wDrinkNonShareToCash NUMERIC(18,4) default 0,		
		wDrinkToCashRate NUMERIC(18,4) default 0,		
        wDrinkGrp INT  null,
		wIsDrinkToCash varchar(1) default 'N',
        wSettleRID bigint,
		wAllowToDeductCardExp varchar(1) , 		
		wDrinkCurr varchar(3),
		wPointTypeDeductPriority smallint NULL,
		wLocationGrp VARCHAR(15),
		
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)	
    );    
	CREATE NONCLUSTERED INDEX IDX_POINTSUM2 ON #sPointSummaryList (wType, wRecordRID)

    Create table #sBFDrinkList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wType VARCHAR(20),
		wBFDrinkRID bigint,
		wCompNo int,      
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14) ,  
		wCurrCode varchar(3) ,
		wFxRate NUMERIC(12,6) default 0,
		wYearMth VARCHAR(6),       
        wExpirePeriod varchar(6),
        wBFDrinkShare NUMERIC(18,4) default 0,
        wBFDrinkNonShare NUMERIC(18,4) default 0,
        wBFDrinkShareSettle NUMERIC(18,4) default 0,
        wBFDrinkNonShareSettle NUMERIC(18,4) default 0,
        wBFDRinkShareToCash NUMERIC(18,4) default 0,
		wBFDRinkShareToCashSettle NUMERIC(18,4) default 0,
        wBFDRinkNonShareToCash NUMERIC(18,4) default 0 ,
        wDrinkGrp INT ,
        wSettleRID bigint,
		wAllowToDeductCardExp varchar(1) , 		
		wDrinkCurr varchar(3) ,
		wBFDrinkShare_Org NUMERIC(18,4) default 0,
        wBFDrinkNonShare_Org NUMERIC(18,4) default 0, 
		wImportCompNo int, 
		wImportCageCodeIn varchar(14) ,
		wLocationGrp VARCHAR(15),
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)
    );    
	CREATE NONCLUSTERED INDEX IDX_BFDrink2 ON #sBFDrinkList (wRID)

    Create table #sLineGrpLst
    (
        wLineGrp nvarchar(10) 
    );

    Create table #sExcludeAgentLst
    (
        wAgentCodeIn VARCHAR(14)
    );

    Create table #sSettleSet
    (
		wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14) ,
        wDrinkPeriod int,
        wDrinkStatus varchar(5) 
		unique clustered (wCompNo, wCageCodeIn, wAgentCodeIn)
    );

    Create table #sMthEndLst
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14)  default '',
    	wDnAgentCodeIn varchar(14)  default '',
		wTableType varchar(10) ,
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
    	wCurrCode varchar(3)  default '',
		wCustType varchar(1) ,
		wCurrCodeLocal varchar(3)  default '',
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
		wC_RollOrg NUMERIC(22,4) default 0,		
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,6) default 0,
    	wC_DrinkRate NUMERIC(18,6) default 0,   	
		wC_CommOrg NUMERIC(18,4) default 0,
    	wC_DrinkOrg NUMERIC(18,4) default 0,
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	    	
		wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
		wS_CommOrg NUMERIC(18,4) default 0,
    	wS_DrinkOrg NUMERIC(18,4) default 0,
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
		wI_RollOrg NUMERIC(22,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
		wI_CommOrg NUMERIC(18,4) default 0,
    	wI_DrinkOrg NUMERIC(18,4) default 0,
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
		wCI_RollOrg NUMERIC(22,4) default 0,
		wCI_Roll NUMERIC(22,4) default 0,   
    	wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,   	    	 	
		wCI_CommOrg NUMERIC(18,4) default 0,
    	wCI_DrinkOrg NUMERIC(18,4) default 0,
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		wMI_RollOrg NUMERIC(22,4) default 0,
		wMI_Roll NUMERIC(22,4) default 0,   
    	wMI_CommRate NUMERIC(18,6) default 0,
    	wMI_DrinkRate NUMERIC(18,6) default 0,   	    	 	
		wMI_CommOrg NUMERIC(18,4) default 0,
    	wMI_DrinkOrg NUMERIC(18,4) default 0,
    	wMI_Comm NUMERIC(18,4) default 0,
    	wMI_Drink NUMERIC(18,4) default 0,
    	wBFDrink NUMERIC(18,4) default 0,  
    	wBFDrinkDeduct NUMERIC(18,4) default 0,  
    	wBFExp NUMERIC(18,4) default 0,
        wBFExpDeduct NUMERIC(18,4) default 0,		
        wPenaltyDeduct NUMERIC(18,4) default 0,    	
    	wPenalty NUMERIC(18,4) default 0,
        wBFPenalty NUMERIC(18,4) default 0,
    	wCurTotComm NUMERIC(18,4) default 0,
    	wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp_Org NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_CardOrg NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wCurTotExpFxRate NUMERIC(12,6) default 0,
		wCurTotDrinkRemain_Share NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_NonShare NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkShareExpirePeriod varchar(6) ,
    	wDrinkNonShareExpirePeriod varchar(6),
		wDrinkToCash_Point NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wDrinkToCashSettle NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,	
		wBFExpRemain NUMERIC(18,4) default 0, -- Total BF ExpRemain
		wBFExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wBFExpRemainFinal_Card NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0, -- Total Current ExpRemain
		wExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wExpRemainFinal_Card NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,	
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(12,6) default 0,
		wSettleCurrCode varchar(3)  default '',
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wFxRateLocalToHKD_Exp NUMERIC(12,6),
		wCommissionHKD NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4),
    	wBonusType varchar(10)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5)  default '',  -- KEEP
    	wRollTranNo varchar(14)  default '', 
		wShowType VARCHAR(3),
		wSettleLevel int,
		wDrinkGrp CHAR(1),
		wTranType varchar(3),  --H: header, --D: Detail,
		wIsLocalCapital CHAR(1),
		wIsTelbRolling VARCHAR(1),
		wIsSCGunner VARCHAR(1),
		wPointSettleType VARCHAR(10),
		wIsRewards VARCHAR(1) default 'N'
		unique clustered (wAgentCodeIn, wCompNo, wCageCodeIn, wRowId)
    );	  

	  
	Create table #sMthEndLst_Bonus
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
		wCageCodeIn VARCHAR(14),
    	wAgentCodeIn varchar(14)  default '',
    	wDnAgentCodeIn varchar(18)  default '',
		wPlayType varchar(10) ,
		wChipCode varchar(10) ,
    	wCurrCode varchar(3)  default '',  
		wCustType varchar(1) ,
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0, 
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,  	
		wC_RollOrg NUMERIC(22,4) default 0, 
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,6) default 0,
    	wC_DrinkRate NUMERIC(18,6) default 0,   	
		wC_CommOrg NUMERIC(18,4) default 0,
    	wC_DrinkOrg NUMERIC(18,4) default 0,
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0, 
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
		wS_CommOrg NUMERIC(18,4) default 0,
    	wS_DrinkOrg NUMERIC(18,4) default 0,
    	wS_Comm NUMERIC(18,4) default 0,    	
		wS_Drink NUMERIC(18,4) default 0,
    	wI_RollOrg NUMERIC(22,4) default 0, 
		wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
		wI_CommOrg NUMERIC(18,4) default 0,
    	wI_DrinkOrg NUMERIC(18,4) default 0,
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,    	
		wCI_RollOrg NUMERIC(22,4) default 0, 
		wCI_Roll NUMERIC(22,4) default 0,    
		wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,    		
		wCI_CommOrg NUMERIC(18,4) default 0,
    	wCI_DrinkOrg NUMERIC(18,4) default 0,
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
		wMI_RollOrg NUMERIC(22,4) default 0, 
		wMI_Roll NUMERIC(22,4) default 0,    
		wMI_CommRate NUMERIC(18,6) default 0,
    	wMI_DrinkRate NUMERIC(18,6) default 0, 
		wMI_CommOrg NUMERIC(18,4) default 0,
    	wMI_DrinkOrg NUMERIC(18,4) default 0,
    	wMI_Comm NUMERIC(18,4) default 0,
    	wMI_Drink NUMERIC(18,4) default 0,
    	wBFDrink NUMERIC(18,4) default 0,  
    	wBFDrinkDeduct NUMERIC(18,4) default 0,  
    	wBFExp NUMERIC(18,4) default 0,
        wBFExpDeduct NUMERIC(18,4) default 0,
        wPenaltyDeduct NUMERIC(18,4) default 0,    	
    	wPenalty NUMERIC(18,4) default 0,
        wBFPenalty NUMERIC(18,4) default 0,
    	wCurTotComm NUMERIC(18,4) default 0,
    	wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkPeriod NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wDrinkToCashSettle NUMERIC(18,4) default 0,
		wBFExpRemain NUMERIC(18,4) default 0, -- Total BF ExpRemain
		wBFExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wBFExpRemainFinal_Card NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0,
		wExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wExpRemainFinal_Card NUMERIC(18,4) default 0, 
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,	
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wFxRateLocalToHKD_Exp NUMERIC(12,6),
		wCommissionCutoffHKD NUMERIC(18,4),
    	wBonusType varchar(10)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5)  default '',  -- KEEP
    	wRollTranNo varchar(14)  default '',    	
		wTranType varchar(3)  --H: header, --D: Detail,
		unique clustered (wAgentCodeIn, wCompNo, wCageCodeIn, wRowId)
    );	  

    Create table #sLocCompList
    (	
        wCompNo int,        
        wCageCodeIn varchar(14) ,
        wCName nvarchar(30) ,
		wCurr varchar(3) ,
        wDrinkGrp int,
        wSortSeq int,
        wStatus varchar(2) ,		
		wMain smallint,
		wNotForRolling smallint	,
		wCompNoMain INT,
		wCageCodeInMain varchar(14),
		wSettleTranNo VARCHAR(15),
		wSettleCageCodeIn varchar(14) ,
		wMainCompNo_Share int,
		wMainCageCodeIn_Share varchar(14) ,
		wMainCompNo_NonShare int,
		wMainCageCodeIn_NonShare varchar(14) ,
		wLastCompNo_Share int,
		wLastCageCodeIn_Share varchar(14) ,
		wLastCompNo_NonShare INT,
		wLastCageCodeIn_NonShare varchar(14) ,
		wLocationGrp VARCHAR(15)
    ); 

    Create table #sShareList
    (	
		wAgentCodeIn varchar(14)  primary KEY ,
		wHasMacauCapital CHAR(1),
		wHasForeignCapital CHAR(1)
    ); 

	Create table #sDeduct_ExpCompareList
    (			
		wAgentCodeIn varchar(14),
		wLocationGrp VARCHAR(15),
		----
		wCommHKD NUMERIC(18,4) default 0,
		wMixPointHKD NUMERIC(18,4) default 0,
		wSharePointHKD NUMERIC(18,4) default 0,
		wNonSharePointHKD NUMERIC(18,4) default 0,
		wTotalPointHKD NUMERIC(18,4) default 0,
		wShareExpHKD NUMERIC(18,4) default 0,
		wNonShareExpHKD NUMERIC(18,4) default 0,
		wTotalExpHKD NUMERIC(18,4) default 0,
		wCardExpHKD NUMERIC(18,4) default 0,
		wTotalCardExpHKD NUMERIC(18,4) default 0,
		wNegCommHKD NUMERIC(18,4) default 0,
		wPenaltyHKD NUMERIC(18,4) default 0,
		---- For Deduct Card Expense	
		wMixPointHKD_OS NUMERIC(18,4) default 0,
		wSharePointHKD_OS NUMERIC(18,4) default 0,
		wNonSharePointHKD_OS NUMERIC(18,4) default 0,
		wPointNotAllowToDeductCardExp NUMERIC(18,4) default 0,
		----
		wDeductPointRatio NUMERIC(18,4) default 0,
		wDeductCardExpRatio NUMERIC(18,4) default 0
    ); 

    Create table #sDrinkCompareList
    (	
		wLocationGrp VARCHAR(15),
		wAgentCodeIn varchar(14),
		wFreeExp NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,
		wCurDrink NUMERIC(18,4) default 0,
		wTotDrink NUMERIC(18,4) default 0, 
		wCardExp NUMERIC(18,4) default 0,
		wDrinkConvert NUMERIC(18,4) default 0,
		wCardExpConvert NUMERIC(18,4) default 0,
		wConvertDiff NUMERIC(18,4) default 0,
		wIsCardExpRule varchar(1),
		wDrinkDeduct NUMERIC(18,4) default 0,
		wCardExpDeduct NUMERIC(18,4) default 0
    ); 

  --  Create table #sCurrListTemp
  --  (	
		--wCurr nvarchar(10) ,
		--wCName nvarchar(20) ,
		--wEName nvarchar(20) ,
		--wFxRate NUMERIC(12,6) default 0,
		--wFxRateDivide numeric(12,6) default 0,
		--wFxRateDaily NUMERIC(12,6) default 0,
		--wFxRateDivideDaily numeric(12,6) default 0,
		--wToCurr nvarchar(10) 		
  --  );

	CREATE TABLE #sSettleTranDtl_TryRun (
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wSettleTranNo VARCHAR(14),
		wYearMth VARCHAR(6),
		wDate DATE,
		wCurDateTime DATETIME2(7),
		wShift CHAR(1),
		wSettleType VARCHAR(1),
		wSettleCompNo INT,
		wAgentCodeIn VARCHAR(14),
		wDnAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wCurrCodeLocal VARCHAR(3),
		wFxRateCurrToLocal NUMERIC(12, 6),
		wFxRateDivideCurrToLocal NUMERIC(12, 6),
		wC_RollOrg NUMERIC(18, 4),
		wC_Roll NUMERIC(18, 4),
		wC_CommRate NUMERIC(18, 6),
		wC_DrinkRate NUMERIC(18, 6),
		wC_CommOrg NUMERIC(18, 4),
		wC_DrinkOrg NUMERIC(18, 4),
		wC_Comm NUMERIC(18, 4),
		wC_Drink NUMERIC(18, 4),
		wS_RollOrg NUMERIC(18, 4),
		wS_Roll NUMERIC(18, 4),
		wS_CommRate NUMERIC(18, 6),
		wS_DrinkRate NUMERIC(18, 6),
		wS_CommOrg NUMERIC(18, 4),
		wS_DrinkOrg NUMERIC(18, 4),
		wS_Comm NUMERIC(18, 4),
		wS_Drink NUMERIC(18, 4),
		wI_RollOrg NUMERIC(18, 4),
		wI_Roll NUMERIC(18, 4),
		wI_CommRate NUMERIC(18, 6),
		wI_DrinkRate NUMERIC(18, 6),
		wI_CommOrg NUMERIC(18, 4),
		wI_DrinkOrg NUMERIC(18, 4),
		wI_Comm NUMERIC(18, 4),
		wI_Drink NUMERIC(18, 4),
		wCI_RollOrg NUMERIC(18, 4),
		wCI_Roll NUMERIC(18, 4),
		wCI_CommRate NUMERIC(18, 6),
		wCI_DrinkRate NUMERIC(18, 6),
		wCI_CommOrg NUMERIC(18, 4),
		wCI_DrinkOrg NUMERIC(18, 4),
		wCI_Comm NUMERIC(18, 4),
		wCI_Drink NUMERIC(18, 4),
		wBFDrink NUMERIC(18, 4),
		wBFDrinkDeduct NUMERIC(18, 4),
		wBFExp NUMERIC(18, 4),
		wBFExpDeduct NUMERIC(18, 4),
		wPenalty NUMERIC(18, 4),
		wPenaltyDeduct NUMERIC(18, 4),
		wCurTotComm NUMERIC(18, 4),
		wCurTotDrink NUMERIC(18, 4),
		wCurTotExp NUMERIC(18, 4),
		wDrinkToNextMonth NUMERIC(18, 4),
		wDrinkToCash NUMERIC(18, 4),
		wDrinkRemain NUMERIC(18, 4),
		wExpRemain NUMERIC(18, 4),
		wCommission NUMERIC(18, 4),
		wCommissionCutoff NUMERIC(18, 4),
		wTranType CHAR(1),
		wStatus CHAR(1),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wCurTotExp_Card NUMERIC(18, 4),
		wDrinkGrp INT,
		wSettleLevel INT,
		wSettleLineGrp NVARCHAR(10),
		wBonusType VARCHAR(10),
		wCondition VARCHAR(5),
		wCurTotDrinkRemain NUMERIC(18, 4),
		wDrinkToCashRate NUMERIC(18, 4),
		wLocationGrp VARCHAR(15),
		wTableType VARCHAR(10),
		wCurTotExp_Org NUMERIC(18, 4),
		wCurTotExp_CardOrg NUMERIC(18, 4),
		wCurTotExpFxRate NUMERIC(12, 6),
		wGlobalPoint_InHKD NUMERIC(18, 4),
		wGlobalPointUse_InHKD NUMERIC(18, 4),
		wGlobalPointUse_InForeignCurr NUMERIC(18, 4),
		wGlobalPointFxRateToLocal NUMERIC(12, 6),
		wFxRateCurrToHKD NUMERIC(12, 6),
		wFxRateDivideCurrToHKD NUMERIC(12, 6),
		wCommissionCutoffHKD NUMERIC(18, 4),
		wExpRemainFinal_Normal NUMERIC(18, 4),
		wExpRemainFinal_Card NUMERIC(18, 4),
		wDrinkShareExpirePeriod VARCHAR(6),
		wDrinkNonShareExpirePeriod VARCHAR(6),
		wPlayType VARCHAR(10),
		wChipCode VARCHAR(10),
		wShowType VARCHAR(3),
		wCustType CHAR(1),
		wBFExpRemain NUMERIC(18, 4),
		wBFExpRemainFinal_Normal NUMERIC(18, 4),
		wBFExpRemainFinal_Card NUMERIC(18, 4),
		wMI_RollOrg NUMERIC(18, 4),
		wMI_Roll NUMERIC(18, 4),
		wMI_CommRate NUMERIC(18, 6),
		wMI_DrinkRate NUMERIC(18, 6),
		wMI_CommOrg NUMERIC(18, 4),
		wMI_DrinkOrg NUMERIC(18, 4),
		wMI_Comm NUMERIC(18, 4),
		wMI_Drink NUMERIC(18, 4),
		wIsLocalCapital VARCHAR(1),
		wSettleCageCodeIn VARCHAR(14),
		wIsTelbRolling VARCHAR(1),
		wIsSCGunner VARCHAR(1),
		wPointSettleType VARCHAR(10),
		wIsRewards VARCHAR(1)
	)

	Create table #sCurrList
    (	
		wTableType varchar(10) ,
		wCurr varchar(3) ,
		wCName nvarchar(20) ,
		wEName nvarchar(20) ,
		wFxRate NUMERIC(12,6) default 0,
		wFxRateDivide NUMERIC(12,6) default 0,
		wFxRateDaily NUMERIC(12,6) default 0,
		wFxRateDivideDaily NUMERIC(12,6) default 0,
		wGlobalPointFxRate NUMERIC(12,6) default 0,
		wToCurr varchar(3) 		
    );

	-- New Temp Table For #sCurrList
	Create table #sSettleCurrList 
	(	
		wYearMth			VARCHAR(6),
		wType				VARCHAR(10),
		wCurrCode			VARCHAR(3), 
		wToCurrCode			VARCHAR(3), 
		wFxRate				NUMERIC(12,6) default 0, 
		wFxRateDivide		NUMERIC(12,6) default 0, 
		wFxRateDaily		NUMERIC(12,6) default 0, 
		wFxRateDivideDaily	NUMERIC(12,6) default 0
	);

	Create table #sSpecialSetting
    (	
        wAgentCodeIn varchar(14) ,
		wSetCode varchar(15) ,
		wValue numeric(18,6),
		wDeductValue numeric(18,6)
    );

	Create table #sAgentSettleAtMacauList
    (
		wLocationGrp VARCHAR(15),
        wAgentCodeIn varchar(14) ,
		wSettleCurrCode varchar(3) 
    );

	Create table #sExcludeRollingCurr
    (	
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
        wCurrCode VARCHAR(3) 
    );

	Create table #sRollCommissionDtlSum
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wTranType varchar(20) ,
        wAgentCodeIn varchar(18) ,
		wSettleCompNo int,
		wSettleCageCodeIn VARCHAR(14),
		wRollType VARCHAR(5) ,
		wPlayType VARCHAR(10) ,
		wChipCode VARCHAR(10) ,
		wCurrCode VARCHAR(10) ,
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0, 
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,  
		wFxRateCurrToHKD NUMERIC(12,6) default 0,
		wRolling NUMERIC(18,4),
		wCommLocal NUMERIC(18,4) default 0,		
		wCommLocalSettle NUMERIC(18,4) default 0,
		wCommHKD NUMERIC(18,4) default 0,		
		wCommHKDSettle NUMERIC(18,4) default 0,
		wSettleCurrCodeOrg VARCHAR(10) ,
		wSettleCommOrg NUMERIC(18,4) default 0,
		wSettleCurrCode VARCHAR(10) ,
		wSettleComm NUMERIC(18,4) default 0,
		wFxRateCurrToSettle NUMERIC(12,6) default 1,
		wPointRemain NUMERIC(18,4) default 0,
		wRemark NVARCHAR(100) ,
		wSettleAtMacau varchar(1) default 'N',
		wCommDeductPriority smallint null,
		wFinalResult varchar(1) default 'N',
		wLocationGrp VARCHAR(15),
		wRelateSettleLocationGrp VARCHAR(15),
		wFxRateType CHAR(1),
		wExpense NUMERIC(18,4) default 0,
		wDrinkGrp CHAR(1),
		wProcessType VARCHAR(40),
		wRelateKeyTmp VARCHAR(200),
		wRelateKey VARCHAR(30),
		wIsRewards VARCHAR(1) default 'N'
		
		unique clustered (wAgentCodeIn, wCommDeductPriority, wRID)
    );
	
	--Create table #sRollCommissionDiffDtlSum
 --   (	
	--	RowID bigint,
	--	wSettleTranNo VARCHAR(15),
 --       wAgentCodeIn varchar(18) ,
	--	wTranType varchar(20) ,
	--	wSettleCompNo int,
	--	wRollType VARCHAR(5) ,
	--	wPlayType VARCHAR(10) ,
	--	wChipCode VARCHAR(10) ,
	--	wCurrCode VARCHAR(10) ,
	--	wShowType varchar(3),
	--	wRolling NUMERIC(18,4),
	--	wComm NUMERIC(18,4) default 0,
	--	wPoint NUMERIC(18,4) default 0,
	--	wSettleCurrCode VARCHAR(10) ,
	--	wFxRate NUMERIC(12,6) default 1,
	--	wCustType char(1),
	--	wRemark NVARCHAR(100) ,
	--	wRelateSettleTranNo VARCHAR(15),
	--	wGuid varchar(29),
	--	wFxRateType CHAR(1),
	--	wMthComm NUMERIC(18,4) default 0
	--	unique clustered (wAgentCodeIn, RowID)
 --   );
	
	Create table #sCompCurrCode
    (	
		wCompNo int,
		wCurrCode varchar(3)
    );

	CREATE TABLE #sLoopPointComm
	(
		wRowID BIGINT,
		wRID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wDrinkGrp INT,
		wPointShare NUMERIC(18,4),
		wPointNonShare NUMERIC(18,4),
		wPointMix NUMERIC(18,4),
		wPointDeduct NUMERIC(18,4),
		wCardExpDeduct NUMERIC(18,4),
		wComm NUMERIC(18,4),
		wPenaltyDeductLimitOn CHAR(1),
		wDeductPointRatio NUMERIC(18,4) default 0,
		wDeductCardExpRatio NUMERIC(18,4) default 0,
		wType VARCHAR(20),
		wIsMacauMthRate varchar(1),
		wFxRateType CHAR(1) DEFAULT NULL,
		wIsRewards VARCHAR(1)
		UNIQUE Clustered (wRowID)
	);

	CREATE TABLE #sLoopExpDtl
	(
		wRowID BIGINT,
		wRID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wExpShare NUMERIC(18,4),
		wExpNonShare NUMERIC(18,4),
		wExpShareSettle NUMERIC(18,4),
		wExpNonShareSettle NUMERIC(18,4),
		wDrinkGrp INT,
		wExpGroup VARCHAR(10),
		wLocationGrp VARCHAR(15),
		wExpTypeDeductPriority smallint NULL,
		wType varchar(20),
		wRateType CHAR(1)
		UNIQUE Clustered (wRowID)
	);

	CREATE TABLE #sGuidAgent
	(
		wGuid BIGINT,
		wAgentCodeIn VARCHAR(14)
	);

	Create table #sCompExcludeDrinkToCash
    (	
        wCompNo INT,
        wCageCodeIn VARCHAR(14)
        UNIQUE Clustered (wCompNo, wCageCodeIn)
    )

	Create table #sLocationGrpPriorityList
    (
		wRowId int identity(1,1) primary key,
		wComboSetNo VARCHAR(5),
		wComboType VARCHAR(10),	-- '', LC (Local Deduct Combo - For All Point and Comm), GC-XXX (Global Deduct Combo)  [refer ** Set LocationGrp Priority List **]
		wLocationGrp VARCHAR(15),		
		wLocPointDeductPriority smallint null,
		wLocExpDeductPriority smallint null,
		wLocCommDeductPriority smallint null,
		wHaveBonusPoint char(1) default 'N',
		wHaveGlobalPoint char(1) default 'N',
		wHaveGlobalComm char(1) default 'N',		
		wDeductLocationGrp VARCHAR(15),
		wDeLocPointDeductPriority smallint null,
		wDeLocBonusPointDeductRatio NUMERIC(18,4) null,		-- Deduct Location using Ratio
		wDeLocGlobalPointDeductRatio NUMERIC(18,4) null,
		wDeLocGlobalCommDeductRatio NUMERIC(18,4) null,
		wIsGlobalDeduct VARCHAR(1),
		wSrcSeqId int
		UNIQUE Clustered (wComboType, wLocationGrp, wDeductLocationGrp)
    );

	Create table #sSettleCurrPriorityList
	(
		wProcessName varchar(50),
		wType varchar(20),
		wLocationGrp_Source VARCHAR(15),
		wLocationGrp_Target VARCHAR(15),
		wCurrCode varchar(3),
		wPriority INT
	)

	CREATE TABLE #sSettleTranPointSum_TryRun_RowIDList
	(
		RowID BIGINT
	)

	CREATE TABLE #sSettleTranDtlSum_TryRun_RowIDList
	(
		RowID BIGINT
	)

	CREATE TABLE #sSettleTranDtl_TryRun_RowIDList
	(
		RowID BIGINT
	)

	CREATE TABLE #sSettleTran_TryRun_RowIDList
	(
		RowID BIGINT
	)

	CREATE TABLE #sSettleTranBPointPay_TryRun_RowIDList
	(
		RowID BIGINT
	)

	CREATE TABLE #sOrgNeedGenAgentList
	(
		wAgentCodeIn VARCHAR(14)
	)

	CREATE TABLE #sNeedGenAgentList
	(
		wAgentCodeIn VARCHAR(14)
	)

	DECLARE @sDrinkToCashRateList TABLE
	(
		wLocationGrp VARCHAR(15),
		wDrinkToCashRate NUMERIC(18, 4),
		wDrinkToCashRate_Share NUMERIC(18, 4)
	)
	--------------------------------------------------------------------------------------	
	DECLARE @rtnEDMX TABLE (
			wCompCName nvarchar(60),
			wAgentCode nvarchar(40),
			wAgentCode_Display nvarchar(60),
			wAgentCName nvarchar(60),
			wDnAgentCode nvarchar(40),
			wDnAgentCode_Display nvarchar(60),
			wDnAgentCName nvarchar(60),
			wCompNo int,
			wAgentCodeIn varchar(14),
			wDnAgentCodeIn varchar(14),
			wCurrCode varchar(3),
			wCurrCodeLocal varchar(3),
			wFxRateCurrToLocal NUMERIC(12,6),
			wFxRateDivideCurrToLocal NUMERIC(12,6),
			wC_RollOrg NUMERIC(18, 4),
			wC_Roll NUMERIC(18, 4),
			wC_Comm NUMERIC(18, 4),
			wC_Drink NUMERIC(18, 4),
			wS_RollOrg NUMERIC(18, 4),
			wS_Roll NUMERIC(18, 4),
			wS_Comm NUMERIC(18, 4),
			wS_Drink NUMERIC(18, 4),
			wI_RollOrg NUMERIC(18, 4),
			wI_Roll NUMERIC(18, 4),
			wI_Comm NUMERIC(18, 4),
			wI_Drink NUMERIC(18, 4),
			wCI_RollOrg NUMERIC(18, 4),
			wCI_Roll NUMERIC(18, 4),
			wCI_Comm NUMERIC(18, 4),
			wCI_Drink NUMERIC(18, 4),
			wMI_RollOrg NUMERIC(18, 4),
			wMI_Roll NUMERIC(18, 4),
			wMI_Comm NUMERIC(18, 4),
			wMI_Drink NUMERIC(18, 4),
			wBFDrink NUMERIC(18, 4),
			wBFExp NUMERIC(18, 4),
			wBFExpDeduct NUMERIC(18, 4),
			wPenaltyDeduct NUMERIC(18, 4),
			wPenalty NUMERIC(18, 4),
			wBFPenalty NUMERIC(18, 4),
			wCurTotComm NUMERIC(18, 4),
			wCurTotDrink NUMERIC(18, 4),
			wCurTotExp_Org NUMERIC(18, 4),
			wCurTotExp NUMERIC(18, 4),
			wCurTotExp_CardOrg NUMERIC(18, 4), 
			wCurTotExp_Card NUMERIC(18, 4),
			wCurTotExpFxRate NUMERIC(12, 6),
			wCurTotDrinkRemain_Share NUMERIC(18, 4),
			wCurTotDrinkRemain_NonShare NUMERIC(18, 4),
			wDrinkRemain NUMERIC(18, 4),
			wDrinkToNextMonth NUMERIC(18, 4),
			wDrinkToCash NUMERIC(18, 4),
			wExpRemain NUMERIC(18, 4),
			wExpRemainFinal_Normal NUMERIC(18, 4),
			wExpRemainFinal_Card NUMERIC(18, 4),
			wCommission NUMERIC(18, 4),
			wCommissionCutoff NUMERIC(18, 4),
			wDrinkToCashRate NUMERIC(18, 4),
			wLocationGrp varchar(15),
			wGlobalPoint_InHKD NUMERIC(18, 4),
			wGlobalPointUse_InHKD NUMERIC(18, 4),
			wGlobalPointUse_InForeignCurr NUMERIC(18, 4), 
			wGlobalPointFxRateToLocal NUMERIC(12, 6),
			wFxRateCurrToHKD NUMERIC(12, 6),
			wFxRateDivideCurrToHKD NUMERIC(12,6),
			wCommissionCutoffHKD NUMERIC(18, 4),
			wTranType varchar(1),
			wShowType varchar(3),
			wPlayType varchar(10),
			wChipCode varchar(10),
			wCustType varchar(1)

		) 
		
	Declare @sCurrDateTime DATETIME2
	Declare @sServiceLogCnt INT
/*
	declare @Tmp table
	(
		wCompCName nvarchar(30),
		wAgentCodeIn varchar(14) default '',
		wAgentCode nvarchar(20),
		wAgentCode_Display nvarchar(30),
		wAgentCName nvarchar(30),
		wDnAgentCodeIn varchar(14) default '',
		wDnAgentCode nvarchar(20),
		wDnAgentCode_Display nvarchar(30),
		wDnAgentCName nvarchar(30),
		wCompNo int,
		wPlayType varchar(10),
		wChipCode varchar(10),
		wCurrCode varchar(3) default '',   
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
		wC_RollOrg NUMERIC(22,4) default 0,
		wC_Roll NUMERIC(22,4) default 0,
		wC_Comm NUMERIC(18,4) default 0,
		wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,
		wS_Comm NUMERIC(18,4) default 0,
		wS_Drink NUMERIC(18,4) default 0,
		wI_RollOrg NUMERIC(22,4) default 0,
		wI_Roll NUMERIC(22,4) default 0,
		wI_Comm NUMERIC(18,4) default 0,
		wI_Drink NUMERIC(18,4) default 0,
		wCI_RollOrg NUMERIC(22,4) default 0,
		wCI_Roll NUMERIC(22,4) default 0,
		wCI_Comm NUMERIC(18,4) default 0,
		wCI_Drink NUMERIC(18,4) default 0,
		wMI_RollOrg NUMERIC(22,4) default 0,
		wMI_Roll NUMERIC(22,4) default 0,
		wMI_Comm NUMERIC(18,4) default 0,
		wMI_Drink NUMERIC(18,4) default 0,
		wBFDrink NUMERIC(18,4) default 0,
		wBFExp NUMERIC(18,4) default 0,
		wBFExpDeduct NUMERIC(18,4) default 0,
		wPenaltyDeduct NUMERIC(18,4) default 0,
		wPenalty NUMERIC(18,4) default 0,
		wBFPenalty NUMERIC(18,4) default 0,
		wCurTotComm NUMERIC(18,4) default 0,
		wCurTotDrink NUMERIC(18,4) default 0,
		wCurTotExp_Org NUMERIC(18,4) default 0,
		wCurTotExp NUMERIC(18,4) default 0,
		wCurTotExp_CardOrg NUMERIC(18,4) default 0,
		wCurTotExp_Card NUMERIC(18,4) default 0,
		wCurTotExpFxRate NUMERIC(12,6) default 0,
		wCurTotDrinkRemain_Share NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_NonShare NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkToCash NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wLocationGrp varchar(15),
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(12,6) default 0,
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommissionCutoffHKD NUMERIC(18,4),
		wTranType varchar(3), --H: header, --D: Detail
		wShowType VARCHAR(3),
		wCustType VARChar(1)
	)
	select * from @Tmp;return;
	--*/
	--------------------------------------------------------------------------------------
	/*
	IF (@pAgentCodeIn != '' And @pYearMth = '201512')  -- temporary prevent rollsmary 查數易 gen monthend and preview only (add by marco 20151203)
	BEGIN
		SET @pCreateRec = 'N'		
	END
	*/
	IF (@pLocationGrp = 'philip01') -- need to use philip02, because philip01 group to philip02
	BEGIN 
		GOTO SPReturn;
	END

	DECLARE @sLocationGrp VARCHAR(15)
    
	IF @pLocationGrp = 'All' BEGIN
		SET @sLocationGrp = ''
	END
	ELSE BEGIN 
		SET @sLocationGrp = @pLocationGrp
	END 	
	--------------------------------------------------------------------------------------
	Declare @sTryRunDeveloperTestMode varchar(1) = 'Y'
	-- set to Y when testing the TryRun when develop (for code testing) 
	SET @sTryRunDeveloperTestMode = 'Y'
	
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'Start'
		Print convert(varchar(30), getdate(),121);
	END
	--------------------------------------------------------------------------------------
	-- For 查數易 Agent Summary get comm drink, only return commListDtl table
	IF (@pLocationGrp = '')
	BEGIN
		DECLARE @sCnt int, @sLineGrp nvarchar(10)

		SELECT @sCnt = count(*)
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
			AND ma.wLineGrp IN (
				SELECT DISTINCT mclg.wLineGrp
				FROM dbo.mCompanyLineGrp mclg
				WHERE mclg.wExpireYearMth = ''
					AND mclg.wLineGrp <> ''
				)
		IF (@sCnt = 1)
		BEGIN 
			SELECT @pLineGrp = ma.wLineGrp
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @pAgentCodeIn			
		END 
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01a'
		Print convert(varchar(30), getdate(),121);
	END

	--------------------------------------------------------------------------------------
	--SET @pCreateRec ='N'; -- for testing
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2), @sEndDateStr varchar(8), @sBase int    
	DECLARE @sNextYearMth varchar(6), @sDeductCardExpRatio NUMERIC(18,4), @sDefaultMainCompNo int, @sDefaultMainCageCodeIn VARCHAR(14), @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
	DECLARE @sCompNoMain INT, @sCageCodeInMain VARCHAR(14), @sCurDateTime datetime, @sSettleDate datetime, @sSettleTranNo varchar(15), @sSettleDateTime datetime
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Declare @sIsOversea varchar(2), @sLocationCurrCode varchar(3), @sMissCurrFxRate nvarchar(10)
	Declare @sCompanyCodeIn varchar(14), @sLocationName nvarchar(50)
	Declare @sDrinkNormalDeduct NUMERIC(18,4), @sDrinkMixDeduct NUMERIC(18,4), @sCommDeduct NUMERIC(18,4), @sCommDeduct_Org NUMERIC(18,4)

	DECLARE @sDebtAgentCodeIn AS VARCHAR(14)
	DECLARE @sDebtTtlExpense AS numeric(18,4)
	DECLARE @sDebtAAgentCodeIn AS NVARCHAR(20)
	DECLARE @sDebtASettleCompNo AS INT
	DECLARE @sDebtARollType AS VARCHAR(10)
	DECLARE @sDebtAPlayType AS VARCHAR(10)
	DECLARE @sDebtAChipCode AS VARCHAR(10)
	DECLARE @sDebtACurrCode AS VARCHAR(3)
	DECLARE @sDebtAComm AS numeric(18,4)

	DECLARE @sLoopPointCommCount INT ,@sLoopPointCommStart INT ,@sLoopExpDtlCount INT,@sLoopExpDtlStart BIGINT,@sLoopSeqNoStart BIGINT
	DECLARE @sLoopComboCount INT, @sLoopComboStart INT, @sLoopPointTypeCount INT, @sLoopComboType VARCHAR(10), @sLoopIsGlobalDeduct VARCHAR(1)
	DECLARE @sLoopComboLocationGrp varchar(15), @sLoopComboDecLocationGrp varchar(15), @sLoopComboPointDeductRatio NUMERIC(18,4), @sLoopComboCommDeductRatio NUMERIC(18,4)
	DECLARE @sLoopExpTypeStart INT
	DECLARE @sGuid BIGINT, @sGuid_Suffix VARCHAR(12)
	DECLARE @sLoopDeductPriority INT -- will cancel
	DECLARE @sRelateKeyTmp VARCHAR(200),@sTranType VARCHAR(20)
	DECLARE @sShowConfirmedSetting VARCHAR(1) = 'Y'
	DECLARE @sBPlayPointsCodeIn VARCHAR(14)

	-- Add queue process use
	DECLARE @vXML XML,
			@pErrCode INT = 0,
			@pErrMsg NVARCHAR(200)
	----
	SET @sLocationName = isnull((Select wTitle from vwCountry Where wLocationGrp = @pLocationGrp),'')
	SET @sCompanyCodeIn = '1000000000'
	SET @sBase = 10000;
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp);
	IF (@pLocationGrp = 'all') BEGIN
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, 'mac01');
	END
	SET @sDefaultMainCageCodeIn = dbo.fnGetMainCompCage(@sDefaultMainCompNo);
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);		
	SET @sNextYearMth= Convert(varchar(6),DATEADD(month, 1, 
							CONVERT(dateTime, Left(@pYearMth,4)+'/'+Right(@pYearMth,2)+'/01')), 112)
	Set @sDeductCardExpRatio =0.8;
	SET @sDefaultKeeperCodeIn = '1000000003';	-- 月結獎金暫存卡 
	Select @sEndDateStr= Convert(varchar(8), wEndDate, 112) From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo AND wCageCodeIn = @sDefaultMainCageCodeIn And wYear + wMonth = @pYearMth		
	SET @sGuid = FORMAT(DATEADD(HOUR, 8, GETUTCDATE()), 'yyyyMMddHHmmssfff') 
	SET @sGuid_Suffix = + '_' + Left(convert(nvarchar(4), @sDefaultMainCompNo) +'00',4) + '_' + 'MTD' + (CASE WHEN @pLineGrp !='' THEN '_' + @pLineGrp ELSE '' END)

	SET @sBPlayPointsCodeIn = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_POINTS_CARD') -- B分卡

	--OP#3302, In AgentSummary show all setting include undetermined record
	IF (@pAgentCodeIn <> '')
	BEGIN 
		SET @sShowConfirmedSetting = 'N'
	END
	----
	Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from mCompany Where wCompNo=@sDefaultMainCompNo), '')
	INSERT INTO #sCompCurrCode
	(
	    dbo.#sCompCurrCode.wCompNo,
	    dbo.#sCompCurrCode.wCurrCode
	)
	SELECT mc.wCompNo,
		mc.wCurrCode
	FROM dbo.mCompany mc
	WHERE mc.wStatus = 'A'

	/***** IF 卡卡灣, exclude all PHP Rolling *****/
	Insert into #sExcludeRollingCurr (wCompNo, wCageCodeIn, wCurrCode)
		Select 30, '3000000001','PHP'

	-- Comment at 2018-01-18
	/***** Set Comp List which Exclude DrinkToCash List *****/
	--Insert into #sCompExcludeDrinkToCash ( wCompNo, wCageCodeIn )
	--VALUES ( 31, '3100000001'),	-- 墨爾本
	--	   ( 35, '3500000001'), -- 韓國華克
	--	   ( 42, '4200000001') -- 韓國仁川

	/***** Set LocationGrp Priority List *****/
	--- LC (Local Deduct Combo - For All Point and Comm)
	--- GC-BP , GC-GP, GC-SHP, GC-COMM (Global Deduct Combo - Bonus Point, Global Point, Share Point, Commission)
	Insert into #sLocationGrpPriorityList
			(wComboSetNo, wComboType, wLocationGrp, wLocPointDeductPriority, wLocExpDeductPriority, wLocCommDeductPriority, wHaveBonusPoint, wHaveGlobalPoint, wHaveGlobalComm)
		Select '' as wComboSetNo, '' as wComboType, wLocationGrp, 99 as wLocPointDeductPriority, 99 as wLocExpDeductPriority, 99 as wLocCommDeductPriority, 
				'N' as wHaveBonusPoint, 'N' as wHaveGlobalPoint, 'Y' as wHaveGlobalComm				
		From mCompany 
		Where wStatus='A' And wLocationGrp Not In ('philip01') 
		Group by wLocationGrp
	---
	Update gp Set wLocPointDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 6 WHEN wLocationGrp='philip02' THEN 5
												WHEN wLocationGrp='viet01' THEN 4 WHEN wLocationGrp='aust01' THEN 3 
												WHEN wLocationGrp='camb01' THEN 2 WHEN wLocationGrp='kor01' THEN 1 
												ELSE wLocPointDeductPriority END)	
				  ,wLocExpDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 6 WHEN wLocationGrp='philip02' THEN 5
										  	   WHEN wLocationGrp='viet01' THEN 3 WHEN wLocationGrp='aust01' THEN 3 
											   WHEN wLocationGrp='camb01' THEN 2 WHEN wLocationGrp='kor01' THEN 1 
											   ELSE wLocExpDeductPriority END)	
				  ,wLocCommDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 6 WHEN wLocationGrp='philip02' THEN 5
										  	    WHEN wLocationGrp='viet01' THEN 4 WHEN wLocationGrp='aust01' THEN 3 
												WHEN wLocationGrp='camb01' THEN 2 WHEN wLocationGrp='kor01' THEN 1 
												ELSE wLocCommDeductPriority END)	
				  --,wHaveBonusPoint=(CASE WHEN wLocationGrp In ('mac01','philip02','viet01') THEN 'Y' ELSE wHaveBonusPoint END)	
				  --,wHaveGlobalPoint=(CASE WHEN wLocationGrp In ('mac01','philip02','viet01') THEN 'Y' ELSE wHaveGlobalPoint END)
				  -- OP#8696, 全球積分一對一互通及澳洲積分改可折現
				  ,wHaveBonusPoint='Y'
				  ,wHaveGlobalPoint='Y'
		From #sLocationGrpPriorityList gp
	
	--- Set Local Deduct Combo List
	Insert into #sLocationGrpPriorityList
			(wComboSetNo, wComboType, wLocationGrp, wLocPointDeductPriority, wLocExpDeductPriority, wLocCommDeductPriority, wHaveBonusPoint, wHaveGlobalPoint, wHaveGlobalComm,
			 wDeductLocationGrp, wDeLocPointDeductPriority, wDeLocBonusPointDeductRatio, wDeLocGlobalPointDeductRatio, wDeLocGlobalCommDeductRatio, wIsGlobalDeduct)
		Select '00' as wComboSetNo, 'LC' as wComboType, gp.wLocationGrp, gp.wLocPointDeductPriority, gp.wLocExpDeductPriority, gp.wLocCommDeductPriority, 
				gp.wHaveBonusPoint, gp.wHaveGlobalPoint, gp.wHaveGlobalComm,
				gp.wLocationGrp as wDeductLocationGrp, gp.wLocPointDeductPriority, 1 as wDeLocBonusPointDeductRatio, 1 as wDeLocGlobalPointDeductRatio, 1 as wDeLocGlobalCommDeductRatio, 'N' as wIsGlobalDeduct
		From #sLocationGrpPriorityList gp
		Where gp.wComboType=''
		Order by gp.wLocPointDeductPriority

	--- Set Global Deduct Combo List
	Declare @sDeductTypeCountStart INT=1
	WHILE @sDeductTypeCountStart <= 4
	BEGIN	
		Insert into #sLocationGrpPriorityList
				(wComboSetNo, wComboType, wLocationGrp, wLocPointDeductPriority, wLocExpDeductPriority, wLocCommDeductPriority, wHaveBonusPoint, wHaveGlobalPoint, wHaveGlobalComm,
				 wDeductLocationGrp, wDeLocPointDeductPriority, wDeLocBonusPointDeductRatio, wDeLocGlobalPointDeductRatio, wDeLocGlobalCommDeductRatio, wIsGlobalDeduct)
			Select Left('0'+ Convert(VARCHAR(2), @sDeductTypeCountStart),2) as wComboSetNo, 
					'GC-' + (CASE WHEN @sDeductTypeCountStart=1 THEN 'BP' 
								  WHEN @sDeductTypeCountStart=2 THEN 'GP' 
								  WHEN @sDeductTypeCountStart=3 THEN 'SHP' 
								  ELSE 'COMM' END) as wComboType, 
					gp1.wLocationGrp, gp1.wLocPointDeductPriority, gp1.wLocExpDeductPriority, gp1.wLocCommDeductPriority, 
					gp1.wHaveBonusPoint, gp1.wHaveGlobalPoint, gp1.wHaveGlobalComm,
					gp2.wLocationGrp as wDeductLocationGrp, gp2.wLocPointDeductPriority as wDeLocPointDeductPriority,
					-- OP#8696, 全球積分一對一互通
					--(CASE WHEN gp2.wHaveBonusPoint='Y' THEN 1 ELSE 0.8 END)	as wDeLocBonusPointDeductRatio,
					--(CASE WHEN gp2.wHaveGlobalPoint='Y' THEN 1 ELSE 0.8 END) as wDeLocGlobalPointDeductRatio,
					--(CASE WHEN gp2.wHaveGlobalComm='Y' THEN 1 ELSE 0.8 END) as wDeLocGlobalCommDeductRatio,
					1 AS wDeLocBonusPointDeductRatio,
					1 AS wDeLocGlobalPointDeductRatio,
					1 AS wDeLocGlobalCommDeductRatio,
					'Y' as wIsGlobalDeduct
			From #sLocationGrpPriorityList gp1
			Cross Join #sLocationGrpPriorityList gp2
			Where gp1.wComboType='' And gp2.wComboType='' And  gp1.wLocationGrp != gp2.wLocationGrp 
					And ((@sDeductTypeCountStart=1 And gp1.wHaveBonusPoint='Y')
							Or (@sDeductTypeCountStart In (2,3) And gp1.wHaveGlobalPoint='Y')
							Or (@sDeductTypeCountStart=4 And gp1.wHaveGlobalComm='Y'))
			Order by gp1.wLocPointDeductPriority, gp2.wLocPointDeductPriority
			---
			SET  @sDeductTypeCountStart =  @sDeductTypeCountStart + 1;
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01b'
		Print convert(varchar(30), getdate(),121);
	END

--Select 'A', * from #sLocationGrpPriorityList Order by wComboSetNo, wLocPointDeductPriority, wDeLocPointDeductPriority;goto spreturn;
	--------------------------------------------------------------------------------------
	---- Get FxRate of selected Period (for Settle and Rolling From Other Currency to Default Currency eg. RMB to HKD at Macau)
	--- GET From XML
	DECLARE @sDocHandleCurrtLst INT
--	set @pCurrFxRateLst = '
--<ArrayOfSettlementCurrList>\r\n  
--<SettlementCurrList>\r\n    
--<wTableType />\r\n  <wCurr>HKD</wCurr>\r\n  <wFxRate>1</wFxRate>\r\n  <wFxRateDivide>8</wFxRateDivide>\r\n  
--	<wFxRateDaily>1</wFxRateDaily>\r\n  <wFxRateDivideDaily>5.0001</wFxRateDivideDaily>\r\n  <wToCurr>AUD</wToCurr>\r\n  
--</SettlementCurrList>\r\n  
--<SettlementCurrList>\r\n    
--<wTableType />\r\n  <wCurr>RMB</wCurr>\r\n  <wFxRate>1.0000</wFxRate>\r\n  <wFxRateDivide>7</wFxRateDivide>\r\n  
--	<wFxRateDaily>1.0000</wFxRateDaily>\r\n  <wFxRateDivideDaily>5.0705</wFxRateDivideDaily>\r\n  <wToCurr>AUD</wToCurr>\r\n  
--</SettlementCurrList>\r\n
--<SettlementCurrList>\r\n    
--<wTableType />\r\n  <wCurr>AUD</wCurr>\r\n  <wFxRate>1.0000</wFxRate>\r\n  <wFxRateDivide>0.125</wFxRateDivide>\r\n  
--	<wFxRateDaily>1.0000</wFxRateDaily>\r\n  <wFxRateDivideDaily>6.2406</wFxRateDivideDaily>\r\n  <wToCurr>HKD</wToCurr>\r\n  
--</SettlementCurrList>\r\n
--<SettlementCurrList>\r\n    
--<wTableType />\r\n  <wCurr>RMB</wCurr>\r\n  <wFxRate>1.0000</wFxRate>\r\n  <wFxRateDivide>0.8125</wFxRateDivide>\r\n  
--	<wFxRateDaily>1.0000</wFxRateDaily>\r\n  <wFxRateDivideDaily>0.8125</wFxRateDivideDaily>\r\n  <wToCurr>HKD</wToCurr>\r\n  
--</SettlementCurrList>\r\n
--</ArrayOfSettlementCurrList>'

	/*** Currency List (commission-月/日[海外本地現金] Rate, Penalty-月Rate, Expense-日Rate[Import from other location]) ***/
	declare @sFlags int = 1;
	if (@pLineGrp != '') BEGIN
		set @sFlags = 2;
	END

	IF (@pCurrFxRateLst is not null) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrFxRateLst
		Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
		SELECT	*
			FROM OPENXML (@sDocHandleCurrtLst, '/ArrayOfSettlementCurrList/SettlementCurrList', @sFlags)
			WITH (
				wTableType varchar(10), wCurr varchar(3), wFxRate numeric(12,6), wFxRateDivide numeric(12,6), 
				wFxRateDaily numeric(12,6), wFxRateDivideDaily numeric(12,6), wToCurr varchar(3)
			)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
	END
	--SELECT * FROM  #sCurrList RETURN
	--- IF XML string Not Found, Get From System
	IF ((Select count(*) from #sCurrList) = 0) BEGIN
		IF (@pLocationGrp = '')
		BEGIN
			SET @pRtnCode = 0
			SET @pErrMessage = 'Success'

			DECLARE @sCurrCode varchar(3), @sCursor CURSOR
			SET @sCursor = CURSOR FAST_FORWARD FOR SELECT wCurrCode FROM dbo.mCompany mc GROUP by wCurrCode
			OPEN @sCursor

			FETCH NEXT FROM @sCursor INTO @sCurrCode

			WHILE @@FETCH_STATUS = 0
			BEGIN
				INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)	
				Select '', fn.wCurr, 1, fn.wFxRateDivide, 1, fn.wFxRateDivide, fn.wToCurr 
				FROM dbo.fnGetCurrList('', @sCurrCode, @pYearMth, '', '') AS fn

				FETCH NEXT FROM @sCursor INTO @sCurrCode
			END
		END
		ELSE 
		BEGIN
			-- Old
			--INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
			--EXEC dbo.spqGetSettlementCurrList @pLocationGrp, @pYearMth

			-- New (Nick, GetCurrLst)
			INSERT INTO #sSettleCurrList ( wYearMth, wType, wCurrCode, wToCurrCode, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily )
			EXEC [spq].[GetMthEndCurrList] @pYearMth

			INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
			SELECT 
				sscl.wType,
				sscl.wCurrCode,
				sscl.wFxRate,
				sscl.wFxRateDivide,
				sscl.wFxRateDaily,
				sscl.wFxRateDivideDaily,
				sscl.wToCurrCode 
			FROM #sSettleCurrList sscl
		END

		--Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
		--	EXEC dbo.spqGetCurrList '', '', @pYearMth, '';
		--Insert into #sCurrList
		--	Select '' as wTableType, wCurr, wCName, wEName, wFxRate, wFxRateDivide, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp
		--- For testing
			--Insert into #sCurrList
			--union all
			--Select 'HKD' as wTableType, 'HKD', '', '', 7, 1, 'AUD'			
			--union all
			--Select 'HKD' as wTableType, 'HKD', '', '', 1, 1, 'HKD'
			--union all
			--Select 'HKD' as wTableType, 'RMB', '', '', 7.5, 1, 'AUD'
			--union all
			--Select 'HKD' as wTableType, 'RMB', '', '', 0, 0.78, 'HKD'
	END
	
	--- Create FxRate which Same Currency of From/To		
	;With cteCurr as (
		Select wCurr as wCurr, wCurr as wToCurr from #sCurrList Group by wCurr
	)
	INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)	
		Select '' as wTableType, c.wCurr, 1, 1, 1, 1, c.wToCurr
		From cteCurr c
		Left Join #sCurrList cu on cu.wCurr=c.wCurr And cu.wToCurr=c.wToCurr
		Where cu.wCurr is null

	--- if RMB Use wFxRateDivide, others use wFxRate
	Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1)

	----
	Declare @sMissGlobalPointFxRateCurrStr varchar(100)
	SET @sMissGlobalPointFxRateCurrStr = isnull((Select Substring((select ','+ wCurr as 'data()' from #sCurrList 
				where wToCurr IN (SELECT wCurrCode FROM #sCompCurrCode) --@sLocationCurrCode 
					AND wCurr != wToCurr
					And ((isnull(wFxRateDaily,1)=1 And isnull(wFxRateDivideDaily,1)=1) Or (wFxRateDaily=0 Or wFxRateDivideDaily=0))
				FOR XML PATH('')),2,100)),'')
--SELECT @sMissGlobalPointFxRateCurrStr;goto spreturn;

	IF (LEN(@sMissGlobalPointFxRateCurrStr)) > 0 BEGIN
		--SELECT @sMissGlobalPointFxRateCurrStr return;
		set @pRtnCode = 1
		set @pErrMessage = N'Missing (當日) Exchange Rate of Currency: From ' + @sMissGlobalPointFxRateCurrStr + ' To ' + @sLocationCurrCode
		--RAISERROR (@pErrMessage, 11, 1)
		GOTO SPReturn;
	END
	--- Set Global Point Rate
	Update #sCurrList Set wGlobalPointFxRate=(CASE WHEN wFxRateDaily=1 THEN 1/wFxRateDivideDaily ELSE wFxRateDaily END)

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01c'
		Print convert(varchar(30), getdate(),121);
	END

--Select * from #sCurrList;goto spreturn;
	--------------------------------------------------------------------------------------	
	-- Get Company List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
	SELECT m.wCompNo, mc.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, wLocationGrp
	FROM mCompany m
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	--LEFT JOIN (
	--	SELECT wCompNo,
	--		MAX(wCageCodeIn) AS wCageCodeIn
	--	FROM mCage
	--	GROUP BY wCompNo
	--	) AS cg
	--	ON m.wCompNo = cg.wCompNo
	WHERE 
		m.wNotForRolling = 0
			AND 
			(
			@pLocationGrp = ''
			OR
			@pLocationGrp = 'All'
			OR 
			(@pLocationGrp Not In ('philip01','philip02') And m.wLocationGrp = @pLocationGrp)
			OR
			(@pLocationGrp In ('philip01','philip02') And (m.wLocationGrp = 'philip01' Or m.wLocationGrp = 'philip02'))
			)
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
		
	--- Set CompNoMain (use when create eSettleTran, eSettleTranDtl, eIOUBonusDtl, eBFTran - wCompNo)
	--- set wMainCompNo_NonShare, wLastCompNo_Share (use when create BFDrink Settle - wCompNo)
	UPDATE lc SET wCompNoMain = 33,wLocationGrp = 'philip02'
	FROM #sLocCompList lc WHERE wLocationGrp = 'philip01'
	--UPDATE lc SET wCompNoMain = mc.wCompNo, wMainCompNo_Share = mc.wCompNo
	UPDATE lc SET lc.wCompNoMain = CASE WHEN (@pLineGrp != '') THEN @pCompNo ELSE mc.wCompNo END , 
					lc.wCageCodeInMain = mc.wCageCodeIn, 
					lc.wMainCompNo_Share =  CASE WHEN @pLineGrp != '' THEN @pCompNo ELSE mc.wCompNo END,
					lc.wMainCageCodeIn_Share = mc.wCageCodeIn
	FROM #sLocCompList lc 
	INNER JOIN (SELECT wLocationGrp,MIN(m.wCompNo) AS wCompNo, MIN(mc.wCageCodeIn) AS wCageCodeIn FROM dbo.mCompany m INNER JOIN mCage mc ON mc.wCompNo = m.wCompNo GROUP BY wLocationGrp ) mc ON lc.wLocationGrp = mc.wLocationGrp		
	
	UPDATE lc 
	SET wMainCompNo_NonShare = (CASE WHEN wDrinkGrp = 1 THEN 60 ELSE 0 END),
		lc.wMainCageCodeIn_NonShare = (CASE WHEN wDrinkGrp = 1 THEN '6000000001' ELSE '' END)
	FROM #sLocCompList lc	
	
	--- set wLastCompNo_Share, wLastCompNo_NonShare (use when update #sMthEndLst- wExpRemain,wExpRemainFinal_Normal,wExpRemainFinal_Normal)
	UPDATE lc 
	SET wLastCompNo_Share = ISNULL(mc.wCompNo,0),
		wLastCageCodeIn_Share = ISNULL(mc.wCageCodeIn, '')
	FROM #sLocCompList lc
	LEFT JOIN (
		SELECT lca.wLocationGrp,
			MIN(wCompNo) AS wCompNo,
			MIN(lca.wCageCodeIn) AS wCageCodeIn
		FROM #sLocCompList lca
		INNER JOIN (
			SELECT wLocationGrp,
				MAX(wSortSeq) AS wSortSeq
			FROM #sLocCompList
			WHERE wStatus = 'A'
				AND wDrinkGrp = 0
				AND wNotForRolling = 0
			GROUP BY wLocationGrp
			) AS lcb
			ON lca.wLocationGrp = lcb.wLocationGrp
				AND lca.wSortSeq = lcb.wSortSeq
		GROUP BY lca.wLocationGrp
		) AS mc
		ON lc.wLocationGrp = mc.wLocationGrp

	UPDATE lc 
	SET wLastCompNo_NonShare = ISNULL(mc.wCompNo,0),
		lc.wLastCageCodeIn_NonShare = ISNULL(mc.wCageCodeIn, '')
	FROM #sLocCompList lc
	LEFT JOIN (
		SELECT lca.wLocationGrp,
			MIN(wCompNo) AS wCompNo,
			MIN(lca.wCageCodeIn) AS wCageCodeIn
		FROM #sLocCompList lca
		INNER JOIN (
			SELECT wLocationGrp,
				MAX(wSortSeq) AS wSortSeq
			FROM #sLocCompList
			WHERE wStatus = 'A'
				AND wDrinkGrp = 1
				AND wNotForRolling = 0
			GROUP BY wLocationGrp
			) AS lcb
			ON lca.wLocationGrp = lcb.wLocationGrp
				AND lca.wSortSeq = lcb.wSortSeq
		GROUP BY lca.wLocationGrp
		) AS mc
		ON lc.wLocationGrp = mc.wLocationGrp
	
	--- set wSettleTranNo, wSettleCageCodeIn (use when create eSettleTran, eSettleTranDtl , eBFTran - wSettleTranNo, wCageCodeIn)
	UPDATE #sLocCompList SET wSettleTranNo =  CAST(wCompNoMain  as varchar(2)) + '_' + @pYearMth + '_M' + @pLineGrp 
	UPDATE #sLocCompList SET wSettleCageCodeIn =  CAST(wCompNoMain  as varchar(2)) + '00000001'
	
--Select wLocationGrp, wCompNo, wCompNoMain, wMainCompNo_Share, wMainCompNo_NonShare, wLastCompNo_Share, wLastCompNo_NonShare, wSettleTranNo, wSettleCageCodeIn, wCName from #sLocCompList lc Order by lc.wLocationGrp, lc.wCompNo
--SELECT wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare;goto spreturn;

	--- Get Other Setting
	IF ((Select wLocationGrp From mCompany where wCompNo=@pCompNo) != @pLocationGrp) BEGIN
		SET @sCompNoMain = @sDefaultMainCompNo
		SET @sCageCodeInMain = @sDefaultMainCageCodeIn
	END 
	ELSE BEGIN
		SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
		SET @sCageCodeInMain = @sDefaultMainCageCodeIn
	END
	Select @sSettleDate = wEndDate from mSettlePeriod Where wCompNo=@sCompNoMain AND wCageCodeIn = @sCageCodeInMain And wYear+wMonth = @pYearMth	
	
-- Select @sCompNoMain, @sSettleDate, @sCageCodeIn; goto spreturn
	--------------------------------------------------------------------------------------	
	-- Get Currency priority List
	INSERT INTO #sSettleCurrPriorityList
	        ( wProcessName ,
	          wType ,
	          wLocationGrp_Source ,
	          wLocationGrp_Target ,
	          wCurrCode ,
	          wPriority
	        )
	SELECT mscps.wProcessName ,
           mscps.wType ,
           mscps.wLocationGrp_Source ,
           mscps.wLocationGrp_Target ,
           mscps.wCurrCode ,
           mscps.wPriority 
	FROM dbo.mSettleCurrPrioritySet mscps
	WHERE mscps.wProcessName = 'MTH_END_SETTLE'

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01d'
		Print convert(varchar(30), getdate(),121);
	END
		
	--------------------------------------------------------------------------------------	
	-- Get original NeedGen agent list
	INSERT INTO #sOrgNeedGenAgentList ( wAgentCodeIn )
	SELECT esttr.wAgentCodeIn
	FROM dbo.eSettleTran_TryRun esttr
	WHERE esttr.wNeedGen = 'Y'
		AND esttr.wYearMth = @pYearMth
		AND (
			@pAgentCodeIn = ''
			OR esttr.wAgentCodeIn = @pAgentCodeIn
			)
	GROUP BY esttr.wAgentCodeIn
	--------------------------------------------------------------------------------------	
	-- for suncity only
	if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin 
		--- SunCity Unshow List (Need not MonthEnd of 外團卡)
		--- Clear ZZ2000 at 2015/04/22 (嘉茵)
		Insert into #sAgentUnShowList
			select wAgentCodeIn from mAgent Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944')
				)
				And wType='AGENT'
		
		---- Other Special Setting
		-- CM_DePenLimit- 佣金扣罰息上限, DK_NoDeCardExp- 不用食津扣卡消費
		INSERT INTO #sSpecialSetting
			SELECT s.wAgentCodeIn, s.wSetCode, MAX(s.wValue), 0 AS wDeductValue
					FROM eSettleItemSetOther s
					--inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
				WHERE wYearMth = @pYearMth
				GROUP BY wAgentCodeIn, wSetCode
	END

	--------------------------------------------------------------------------------------
	Declare @sMthEndCount int
	--- Check if month end exist
	Select @sMthEndCount=COUNT(*), @sSettleTranNo = max(wSettleTranNo), @sSettleDateTime = max(wCurDateTime)
			From eSettleTran s 
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And (s.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
	
	-- For Try Test Test Mode
	IF @sTryRunDeveloperTestMode ='Y' BEGIN 
		Set @sMthEndCount = 0
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01e'
		Print convert(varchar(30), getdate(),121);
	END	

	---------------------------------------------------------------
	-- if NeedGen = '' no need to GEN again, just select the record from eSettleTran_TryRun & GOTO SPReturn
	Declare @sNeedGenMthEnd char(1) = 'Y'; -- default GEN again, update value when @pAgentCodeIn have value and 未做月結
	if (ISNULL(@pAgentCodeIn, '') != '') BEGIN
		select top 1 @sNeedGenMthEnd = wNeedGen from eSettleTran_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And (wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All') And wAgentCodeIn = @pAgentCodeIn
		SET @sNeedGenMthEnd = ISNULL(@sNeedGenMthEnd, 'Y')
	END

	---------------------------------------------------------------
	-- if already MonthEnd, then copy record to TryRun Table
	Declare @sSettleDateTime_TryRun datetime
	Select @sSettleDateTime_TryRun = max(wCurDateTime) From eSettleTran_TryRun s 
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp = CASE WHEN @pLocationGrp = 'All' THEN 'mac01' ELSE @pLocationGrp END
		AND (@pAgentCodeIn = '' OR s.wAgentCodeIn = @pAgentCodeIn)
	
	if (@sMthEndCount > 0 And (@sSettleDateTime <> isnull(@sSettleDateTime_TryRun, GETDATE()) Or @sNeedGenMthEnd='Y')) 
	BEGIN
		-- Add RowID in temp table ----
		INSERT INTO #sSettleTranBPointPay_TryRun_RowIDList ( RowID )
		SELECT bp.RowID
		FROM dbo.eSettleTranBPointPay_TryRun bp
		INNER JOIN dbo.eSettleTran_TryRun t ON t.wSettleTranNo = bp.wSettleTranNo AND t.wAgentCodeIn = bp.wToAgentCodeIn
		WHERE t.wSettleLineGrp=@pLineGrp And bp.wYearMth = @pYearMth And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All') And (t.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

		INSERT INTO #sSettleTranDtlSum_TryRun_RowIDList ( RowID )
		SELECT ds.RowID
		FROM eSettleTranDtlSum_TryRun ds
		INNER JOIN eSettleTran_TryRun t ON t.wSettleTranNo = ds.wSettleTranNo AND t.wAgentCodeIn = ds.wAgentCodeIn
		WHERE t.wSettleLineGrp=@pLineGrp And t.wYearMth = @pYearMth And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All') And (t.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

		INSERT INTO #sSettleTranDtl_TryRun_RowIDList ( RowID )
		SELECT d.RowID
		From eSettleTranDtl_TryRun d 
		Where d.wSettleLineGrp=@pLineGrp And d.wYearMth = @pYearMth And (d.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All') And (d.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

		INSERT INTO #sSettleTran_TryRun_RowIDList ( RowID )
		SELECT t.RowID
		From eSettleTran_TryRun t
		Where t.wSettleLineGrp=@pLineGrp And t.wYearMth = @pYearMth And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All') And (t.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')		
		-- Add RowID in temp table ----
		
		-- Use RowID to delete real table ----
		DELETE bp
		FROM eSettleTranBPointPay_TryRun bp 
		INNER JOIN #sSettleTranBPointPay_TryRun_RowIDList sstbpptrril
			ON sstbpptrril.RowID = bp.RowID

		DELETE ds
		FROM eSettleTranDtlSum_TryRun ds 
		INNER JOIN #sSettleTranDtlSum_TryRun_RowIDList sstdstrril
			ON sstdstrril.RowID = ds.RowID

		DELETE d
		From eSettleTranDtl_TryRun d 
		INNER JOIN #sSettleTranDtl_TryRun_RowIDList sstdtrril
			ON sstdtrril.RowID = d.RowID

		DELETE t
		From eSettleTran_TryRun t
		INNER JOIN #sSettleTran_TryRun_RowIDList ssttrril
			ON ssttrril.RowID = t.RowID
		-- Use RowID to delete real table ----

		---
		Select @sRecCount = count(*)+1 From eSettleTran s Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
		AND (@pAgentCodeIn= '' OR wAgentCodeIn = @pAgentCodeIn);
		--EXEC spaGetRowID @sCompNoMain, 'eSettleTran_TryRun', @sRecCount, @rtn = @sRID output;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTran_TryRun',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into eSettleTran_TryRun
				(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, 
				wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card,
				wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, 
				wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark, wRemarkCancel, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wDrinkToCashRate, wLocationGrp,
				wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt,wGuid, wRewardsC_Comm, wRewardsS_Comm, wRewardsI_Comm, wRewardsCI_Comm, wRewardsMI_Comm)
			Select @sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID, 
				wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, 
				wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card,
				wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, 
				wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark, wRemarkCancel, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wDrinkToCashRate, wLocationGrp,
				wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt,wGuid, wRewardsC_Comm, wRewardsS_Comm, wRewardsI_Comm, wRewardsCI_Comm, wRewardsMI_Comm
			From eSettleTran s WITH (NOLOCK)
			Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				AND (@pAgentCodeIn= '' OR wAgentCodeIn = @pAgentCodeIn)
		---
		Select @sRecCount = count(*)+1 From eSettleTranDTl s Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
			AND (@pAgentCodeIn= '' OR wAgentCodeIn = @pAgentCodeIn);
		--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDTl_TryRun', @sRecCount, @rtn = @sRID output;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtl_TryRun',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into eSettleTranDtl_TryRun
				(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
				wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
				wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_CommRate, 
				wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Roll, wCI_Comm, wCI_Drink, 
				wMI_CommRate, wMI_DrinkRate, wMI_RollOrg, wMI_Roll, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
				wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, 
				wDrinkToCashRate, wLocationGrp,wPlayType,wChipCode,wCustType,wShowType, 
				wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, 
				wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards)
			Select @sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID, 
				wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
				wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
				wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_CommRate, 
				wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Roll, wCI_Comm, wCI_Drink, 
				wMI_CommRate, wMI_DrinkRate, wMI_RollOrg, wMI_Roll, wMI_Comm, wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
				wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, 
				wDrinkToCashRate, wLocationGrp,wPlayType,wChipCode,wCustType,wShowType,
				wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, 
				wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, s.wIsRewards
			From eSettleTranDTl s WITH (NOLOCK)
			Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				AND (@pAgentCodeIn= '' OR wAgentCodeIn = @pAgentCodeIn)
		---
		Select @sRecCount = count(*)+1 From eSettleTranDtlSum s Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
			AND (@pAgentCodeIn= '' OR wAgentCodeIn = @pAgentCodeIn);
		--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
		EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum_TryRun',@sRecCount, @pReturnRID = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		INSERT INTO eSettleTranDtlSum_TryRun
			(
				RowID,
				wSettleTranNo,
				wAgentCodeIn,
				wTranType,
				wSettleCompNo,
				wRollType,
				wPlayType,
				wChipCode,
				wCurrCode,
				wShowType,
				wRolling,
				wComm,
				wPoint,
				wSettleCurrCode,
				wFxRate,
				wCustType, 
				wRemark,
				wCurDateTime,
				wGuid,
				wRelateSettleTranNo,
				wFxRateType,
				wExpense,
				wProcessType,
				wDrinkGrp,
				wRelateKey
			)
			SELECT 
				@sStartRID + (ROW_NUMBER() OVER (ORDER BY RowID)) AS RowID,
				wSettleTranNo,
				wAgentCodeIn,
				wTranType,
				wSettleCompNo,
				wRollType,
				wPlayType,
				wChipCode,
				wCurrCode,
				wShowType,
				wRolling,
				wComm,
				wPoint,
				wSettleCurrCode,
				wFxRate,
				wCustType, 
				wRemark, 
				wCurDateTime,
				wGuid,
				wRelateSettleTranNo,
				wFxRateType,
				wExpense,
				wProcessType,
				wDrinkGrp,
				wRelateKey
			FROM dbo.eSettleTranDtlSum esttr WITH (NOLOCK)
			WHERE esttr.wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
					AND (@pAgentCodeIn= '' OR wAgentCodeIn = @pAgentCodeIn)
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01f'
		Print convert(varchar(30), getdate(),121);
	END

	---------------------------------------------------------------
	--- Check TryRun Mode Condition
	/*
		TryRun		- have monthend -> then createrec = 'N' and show only
					- no monthend -> then can create rec or show only
		Not TryRun	- have monthend -> then can show only and can't create rec
					- no MonthEnd -> then can create rec or preview without create
	*/
	
	if (@pTryRunMode = '1') begin	-- Is Try Run
		if (@sMthEndCount > 0) begin
			SET @pCreateRec = 'N'	--- Have MonthEnd And Show Only
		end
		ELSE BEGIN
			IF (@pCreateRec = 'Y') begin
				SET @sMthEndCount =0;	--- No MonthEnd, can CreateRec again
			END
			ELSE BEGIN
				--- No MonthEnd, Show Only
				SELECT @sMthEndCount=COUNT(*), @sSettleTranNo = MAX(wSettleTranNo), @sSettleDateTime = MAX(wCurDateTime)
					FROM eSettleTran_TryRun s 
					WHERE s.wYearMth = @pYearMth AND s.wSettleLineGrp=@pLineGrp AND (s.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
			END
		END
	END	
	
	IF (@pLocationGrp = '')
	BEGIN
		Set @sMthEndCount = 0
	END
	---------------------------------------------------------------
	IF (@pCreateRec = 'Y' and @sNeedGenMthEnd = 'Y')
	BEGIN
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		IF @sMthEndCount > 0 GOTO SPReturn;
	END
	ELSE
	BEGIN
		IF (@sMthEndCount > 0 OR @sNeedGenMthEnd = '') AND @sTryRunDeveloperTestMode='N' BEGIN
		
			IF @sTryRunDeveloperTestMode = 'Y'
			BEGIN 
				PRINT @sNeedGenMthEnd
			END
			--- eSettleTran = eSettleTran_TryRun if monthend Existed
			IF (@pTranType = 'H' And @pIsSummary='Y')
			BEGIN
				;WITH cteSettleTranDtl AS (
					SELECT sd.wAgentCodeIn,
						sd.wCompNo,
						sd.wCageCodeIn,
						ISNULL(SUM((CASE WHEN lc.wDrinkGrp=0 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
						ISNULL(SUM((CASE WHEN lc.wDrinkGrp=1 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare
					FROM dbo.eSettleTranDtl_TryRun sd WITH (NOLOCK)
						LEFT JOIN #sLocCompList lc ON lc.wCompNo=sd.wSettleCompNo AND lc.wCageCodeIn = sd.wSettleCageCodeIn
					WHERE sd.wYearMth=@pYearMth AND sd.wTranType ='H' AND (sd.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
					GROUP BY sd.wAgentCodeIn,sd.wCompNo,sd.wCageCodeIn
				)
				SELECT lc.wCName AS wCompCName, 
						m.wAgentCode AS wAgentCode, m.wAgentCode_Display AS wAgentCode_Display, m.wCName AS wAgentCName,
						'' AS wDnAgentCode, '' AS wDnAgentCode_Display, '' AS wDnAgentCName,
						e.wCompNo, e.wAgentCodeIn, '' AS wDnAgentCodeIn, e.wCurrCode, e.wCurrCode AS wCurrCodeLocal, NULL AS wFxRateCurrToLocal, NULL AS wFxRateDivideCurrToLocal,
						(e.wC_Roll) AS wC_RollOrg, (e.wC_Roll) AS wC_Roll, (e.wC_Comm) AS wC_Comm, (e.wC_Drink) AS wC_Drink, 
						e.wS_Roll AS wS_RollOrg, e.wS_Roll , e.wS_Comm , e.wS_Drink , 
						e.wI_Roll AS wI_RollOrg, e.wI_Roll , e.wI_Comm , e.wI_Drink , 
						e.wCI_Roll AS wCI_RollOrg, e.wCI_Roll , e.wCI_Comm , e.wCI_Drink , 
						ISNULL(e.wMI_Roll,0) AS wMI_RollOrg, ISNULL(e.wMI_Roll,0) AS wMI_Roll, ISNULL(e.wMI_Comm,0) AS wMI_Comm, ISNULL(e.wMI_Drink,0) AS wMI_Drink,
						e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty AS wBFPenalty,
    					e.wCurTotComm , e.wCurTotDrink, e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate,  
						ISNULL(sd.wCurTotDrinkRemain_Share,0) AS wCurTotDrinkRemain_Share, ISNULL(sd.wCurTotDrinkRemain_NonShare,0) AS wCurTotDrinkRemain_NonShare, 
						e.wDrinkRemain , e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission, wCommissionCutoff,  
						e.wDrinkToCashRate, e.wLocationGrp, 
						e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
						'H' AS wTranType,'' AS wShowType,'' AS wPlayType,'' AS wChipCode, 'N' AS wCustType
				FROM eSettleTran_TryRun e WITH (NOLOCK) 
					LEFT JOIN mCompany lc ON lc.wCompNo = e.wCompNo
					LEFT JOIN mAgent m ON m.wAgentCodeIn = e.wAgentCodeIn
					LEFT JOIN cteSettleTranDtl sd ON sd.wAgentCodeIn=e.wAgentCodeIn	AND e.wCompNo = sd.wCompNo AND sd.wCageCodeIn = e.wCageCodeIn
				WHERE e.wYearMth=@pYearMth AND lc.wStatus ='A' AND wSettleLineGrp = @pLineGrp AND (e.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
					AND m.wAgentCodeIn NOT IN 
						(SELECT wAgentCodeIn FROM #sAgentUnShowList)
					AND (@pAgentCodeIn ='' OR m.wAgentCodeIn = @pAgentCodeIn) AND e.wStatus IN ('C','O')				
					AND ((e.wC_Roll)<>0 OR e.wS_Roll<>0 OR e.wI_Roll<>0 OR e.wCI_Roll<>0 OR isnull(e.wMI_Roll,0)<>0
						 OR e.wBFDrink<>0
						 OR e.wCurTotComm<>0 OR e.wCurTotDrink<>0 OR e.wBFExpDeduct<>0 OR e.wPenaltyDeduct<>0 
						 OR e.wCurTotExp<>0 OR e.wCurTotExp_Card <> 0
						 OR sd.wCurTotDrinkRemain_Share <>0 OR sd.wCurTotDrinkRemain_NonShare <>0
						 OR e.wCommissionCutoff<>0)
				ORDER BY m.wSort1, m.wSort2, m.wSort3
			END
			ELSE
			BEGIN			
				SELECT lc.wCName AS wCompCName, 
						m.wAgentCode AS wAgentCode, m.wAgentCode_Display AS wAgentCode_Display, m.wCName AS wAgentCName,
						m1.wAgentCode AS wDnAgentCode, m1.wAgentCode_Display AS wDnAgentCode_Display, m1.wCName AS wDnAgentCName,
						e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
						(e.wC_RollOrg) AS wC_RollOrg, (e.wC_Roll) AS wC_Roll, (e.wC_Comm) AS wC_Comm, (e.wC_Drink) as wC_Drink, 
						e.wS_RollOrg, e.wS_Roll, e.wS_Comm, e.wS_Drink, 
						e.wI_RollOrg, e.wI_Roll, e.wI_Comm, e.wI_Drink, 
						e.wCI_RollOrg, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink , 
						ISNULL(e.wMI_RollOrg,0) AS wMI_RollOrg, ISNULL(e.wMI_Roll,0) AS wMI_Roll, ISNULL(e.wMI_Comm,0) AS wMI_Comm, ISNULL(e.wMI_Drink,0) AS wMI_Drink ,
						e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty AS wBFPenalty,
    					e.wCurTotComm , e.wCurTotDrink, wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate, 
						ISNULL((CASE WHEN cp.wDrinkGrp=0 THEN e.wCurTotDrinkRemain ELSE 0 END),0) AS wCurTotDrinkRemain_Share,
						ISNULL((CASE WHEN cp.wDrinkGrp=1 THEN e.wCurTotDrinkRemain ELSE 0 END),0) AS wCurTotDrinkRemain_NonShare,
						e.wDrinkRemain, e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission, wCommissionCutoff,
						e.wDrinkToCashRate, e.wLocationGrp, 
						e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
						ISNULL(e.wTranType, 'H') AS wTranType,'' AS wShowType,'' AS wPlayType,'' AS wChipCode,'N' AS wCustType
				FROM eSettleTranDtl_TryRun e WITH (NOLOCK) 
					LEFT JOIN mCompany lc ON lc.wCompNo = e.wCompNo
					LEFT JOIN mAgent m ON m.wAgentCodeIn = e.wAgentCodeIn
					LEFT JOIN mAgent m1 ON m1.wAgentCodeIn = e.wDnAgentCodeIn
					LEFT JOIN #sLocCompList cp ON cp.wCompNo=e.wSettleCompNo AND cp.wCageCodeIn = e.wSettleCageCodeIn
				WHERE wYearMth =@pYearMth AND lc.wStatus ='A' AND (e.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
					AND (@pTranType = '' OR e.wTranType = @pTranType)
					AND m.wAgentCodeIn NOT IN 
						(SELECT wAgentCodeIn FROM #sAgentUnShowList)		
					AND (@pAgentCodeIn ='' OR m.wAgentCodeIn = @pAgentCodeIn)
					AND wSettleLineGrp = @pLineGrp
				ORDER BY e.wTranType DESC, e.wCompNo, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, lc.wDrinkGrp, lc.wSortSeq 
			END
			set @pRtnCode = 0
			set @pErrMessage = 'OK'
			GOTO SPReturn;
		END		
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01g'
		Print convert(varchar(30), getdate(),121);
	END

	--------------------------------------------------------------------------------------
	--- Add Service Log when start and CreateRec  = Y
	--/*	
	IF (@pCreateRec = 'Y')
	BEGIN
		-- Unsuccess to update end time, Set end time to '1900/01/01'
		IF (@pAgentCodeIn = '')
		BEGIN
			UPDATE esl
			SET esl.wEndDateTime = '1900/01/01'
			FROM dbo.eServiceLog esl
			WHERE esl.wProcessName = 'spa.SetMthEndInfo'
				AND esl.wAgentCodeIn = @pAgentCodeIn
				AND esl.wLocationGrp = @pLocationGrp
				AND esl.wYearMth = @pYearMth
				AND esl.wTryRun = @pTryRunMode
				AND esl.wLineGrp = @pLineGrp
				AND esl.wEndDateTime IS NULL
				AND DATEDIFF(MINUTE, esl.wStartDateTime, GETDATE()) > 30
		END 
		ELSE
		BEGIN
			UPDATE esl
			SET esl.wEndDateTime = '1900/01/01'
			FROM dbo.eServiceLog esl
			WHERE esl.wProcessName = 'spa.SetMthEndInfo'
				AND esl.wAgentCodeIn = @pAgentCodeIn
				AND esl.wLocationGrp = @pLocationGrp
				AND esl.wYearMth = @pYearMth
				AND esl.wTryRun = @pTryRunMode
				AND esl.wLineGrp = @pLineGrp
				AND esl.wEndDateTime IS NULL
				AND DATEDIFF(MINUTE, esl.wStartDateTime, GETDATE()) > 5
		END

		-- Add service log checking for check 
		SELECT @sServiceLogCnt = COUNT(1)
		FROM dbo.eServiceLog esl
		WHERE esl.wProcessName = 'spa.SetMthEndInfo'
			AND (esl.wAgentCodeIn = @pAgentCodeIn OR esl.wAgentCodeIn = '')
			AND esl.wLocationGrp = @pLocationGrp
			AND esl.wYearMth = @pYearMth
			AND esl.wTryRun = @pTryRunMode
			AND esl.wLineGrp = @pLineGrp
			AND esl.wEndDateTime IS NULL

		IF (@sServiceLogCnt > 0)
		BEGIN 
			SET @pRtnCode = 1
			SET @pErrMessage = 'Service Already existed'
			GOTO SPReturn;
		END 
		ELSE
        BEGIN
			SET @sCurrDateTime = GETDATE();
			INSERT INTO eServiceLog (wProcessName, wLocationGrp, wTryRun, wLineGrp, wYearMth, wStartDateTime, wEndDateTime, wUpdBy, wAgentCodeIn)
			SELECT 'spa.SetMthEndInfo', @pLocationGrp, @pTryRunMode, @pLineGrp, @pYearMth, @sCurrDateTime, NULL, @pUpdBy, @pAgentCodeIn
		END


		--- Not Macau Settle And Not a Try Run
		/*
		if (@pLocationGrp not in ('philip02','mac01') And @pLineGrp = '' And @pTryRunMode = '0') begin
			if (Select count(*) from eSettleTran Where wLocationGrp = 'mac01' And wSettleLineGrp = @pLineGrp And wYearMth = @pYearMth) = 0 begin
				set @pRtnCode = 1
				set @pErrMessage = 'Macau Location Need to Settle (1)'
				GOTO SPReturn;
			end
			if (Select count(*) from eSettleTran Where wLocationGrp = 'philip02' And wSettleLineGrp = @pLineGrp And wYearMth = @pYearMth) = 0 begin
				set @pRtnCode = 1
				set @pErrMessage = 'Manila Location Need to Settle (2)'
				GOTO SPReturn;
			end
		end
		*/
		--- Update eServiceLog
		/*
		IF (@pTryRunMode = 1) BEGIN
			Update eServiceLog Set wEndDateTime='1900/01/01' Where wEndDateTime is null AND wLineGrp = @pLineGrp -- For testing
		END
		ELSE BEGIN
			UPDATE eServiceLog SET wEndDateTime='1900/01/01' WHERE wEndDateTime IS NULL AND DATEDIFF(MINUTE, wStartDateTime, GETDATE()) > 30 AND wLineGrp = @pLineGrp
		END
		---
		IF (SELECT COUNT(*) FROM eServiceLog WHERE wProcessName = 'spa.SetMthEndInfo' AND wLocationGrp = @pLocationGrp AND wTryRun = @pTryRunMode
					  AND wLineGrp = @pLineGrp AND wYearMth = @pYearMth AND wEndDateTime IS NULL) > 0 begin
			set @pRtnCode = 1
			set @pErrMessage = 'Service Already existed'
			GOTO SPReturn;
		END
		ELSE BEGIN		
			SET @sCurrDateTime = getdate();
			INSERT INTO eServiceLog
					(wProcessName, wLocationGrp, wTryRun, wLineGrp, wYearMth, wStartDateTime, wEndDateTime, wUpdBy)
				SELECT 'spa.SetMthEndInfo', @pLocationGrp, @pTryRunMode, @pLineGrp, @pYearMth, @sCurrDateTime, NULL, @pUpdBy
		END
		*/
	END	
    --*/

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02'
		Print convert(varchar(30), getdate(),121);
	END

	--------------------------------------------------------------------------------------
	-- Get Line Group Info
	Declare @sInclude smallint
	---
	IF (@pLineGrp = '')
	BEGIN
		SET @sInclude = 0;
		INSERT INTO #sLineGrpLst
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, CASE WHEN  @pLocationGrp = 'All' THEN '' ELSE @pLocationGrp END ) Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END

	--------------------------------------------------------------------------------------
	-- Exclude Agent List
	INSERT INTO #sExcludeAgentLst
	        ( wAgentCodeIn )
	SELECT ma.wAgentCodeIn
	FROM dbo.mAgent ma
	WHERE ma.wType = 'AGENT'
		AND ma.wShareGrp = 'OJ'

 --select * from #sLineGrpLst	
/********************/

-- select getdate(), 2
	--------------------------------------------------------------------------------------
	-- calculate B數 股東佣差
	EXEC spa.SetBPlaySettle_MthComm @pYearMth, '', @pErrCode, @pErrMsg	

	--------------------------------------------------------------------------------------
	-- BF Expense (only have DrinkGrp=0), 當哂BFExp 無 Card Exp
	Insert into #sExpSummaryList 
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Exp_OrgTran, wFxRateLocalToHKD_Exp, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpGroup, wSettleRID, wDrinkGrp, wExpTypeDeductPriority,wLocationGrp)
		Select 2, 'BF_EXP', e.RowID, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wCurrCode, e.wFxRate as wFxRateLocalToHKD_Exp_OrgTran, 
				isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) as wFxRateLocalToHKD_Exp,
				(e.wInAmt - isnull(e.wTotSetAmt,0)) as wExpShare_Org, 0 as wExpNonShare_Org,
				(e.wInAmt - isnull(e.wTotSetAmt,0)) as wExpShare, 0 as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, 
				ISNULL(e.wExpGroup, '') as wExpGroup, 0 as wSettleRID, 0 as wDrinkGrp, null as wExpTypeDeductPriority, lc.wLocationGrp
			From eBFTran e 
				INNER JOIN #sLocCompList lc on lc.wCompNo= e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
				INNER JOIN mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				INNER JOIN #sCurrList cl ON e.wCurrCode = cl.wCurr AND wToCurr= 'HKD'
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
				And e.wActionType ='' And e.wItemGrp = 'BFEXP' And e.wStatus = 'O'
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)

-- select getdate(), 3
 --SELECT * from #sExpSummaryList Where wType='BF_EXP'; GOTO SPRETURN;
/********************/

	-- Expense List
	-- wDeductType = 'X' means use Cash and need not deduct the Drink Quota
	Insert into #sExpSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wCurrCode, wFxRateLocalToHKD_Exp, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpShareRemain, wExpNonShareRemain, wExpShareRemain_Final, wExpNonShareRemain_Final,
			 wDrinkGrp, wExpGroup, wSubCard, wFreeExp, wFxRateRMB, wFxRateHKD, wSettleCurrCode, wExpTypeDeductPriority,wLocationGrp)
		Select 3, 'CUR_EXP', max(e.RowID), e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, lc.wCurr,
				isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) as wFxRateLocalToHKD_Exp,
				round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare_Org,
				round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare_Org, 
				round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare,
				round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare, 
				0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wExpShareRemain, 0 as wExpNonShareRemain, 0 as wExpShareRemain_Final, 0 as wExpNonShareRemain_Final,
				lc.wDrinkGrp, (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END) as wExpGroup, 
				'N' as wSubCard, 'N' as wFreeExp, e.wFxRateRMB, e.wFxRateHKD, 
				null as wSettleCurrCode, null as wExpTypeDeductPriority, lc.wLocationGrp
			From mSettlePeriod s
				INNER JOIN eExpTran e on e.wCompNo = s.wCompNo And e.wPeriodCodeIn = s.wPeriodCodeIn
				INNER JOIN #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
				INNER JOIN mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				INNER JOIN #sCurrList cl ON e.wCurCode = cl.wCurr AND wToCurr= 'HKD'
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn
				
			Where  s.wYear = @sYear And s.wMonth = @sMonth	And isnull(e.wDeductType, '') !='X' 
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)	
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	
				AND eal.wAgentCodeIn IS NULL
			Group by e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, lc.wCurr, lc.wDrinkGrp, e.wFxRateRMB, e.wFxRateHKD, cl.wFxRateDaily, cl.wFxRateDivideDaily,
					 (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END), lc.wLocationGrp
			Having sum(isnull(e.wAmount,0))<>0

	--- Find Free Expense
	Update #sExpSummaryList set wFreeExp='Y' 
		Where wType='CUR_EXP' And wExpGroup != 'UO' And (wExpShare <0 Or wExpNonShare <0)
	--- Find SubCard and Change to MainCard AgentCodeIn
	--Update #sExpSummaryList set wSubCard='Y' 
	--	Where wType='CUR_EXP' And right(wAgentCode,1) between 'a' and 'z'
	UPDATE sesl
	SET sesl.wSubCard='Y' 
	FROM #sExpSummaryList sesl
	INNER JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = sesl.wAgentCodeIn
	WHERE sesl.wType='CUR_EXP' And right(ma.wAgentCode,1) between 'a' and 'z' AND ma.wType = 'AGNET'

	Update #sExpSummaryList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
		Where wType='CUR_EXP' And wSubCard='Y'
	Update #sExpSummaryList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
		Where wType='CUR_EXP' And wSubCard='Y' and right(wAgentCode,1) between 'a' and 'z'
	Update e set wAgentCodeIn=m.wAgentCodeIn 
		From #sExpSummaryList e
			inner join mAgent m on m.wAgentCode=e.wAgentCode And m.wType='AGENT'
		Where e.wType='CUR_EXP' And wSubCard='Y'

--select getdate(), 4
--Select 'A', * from #sExpSummaryList Order by wAgentCodeIn, wDrinkGrp; goto SPReturn;
--Select * from #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='Y' Order by wAgentCodeIn, wDrinkGrp; goto SPReturn;
--Select * from #sExpSummaryList Where wType='CUR_EXP' Order by wAgentCodeIn, wDrinkGrp; return;
/********************/

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02a'
		Print convert(varchar(30), getdate(),121);
	END

	---------------------------------------------------------------------------------
	-- BF Drink or 月息積分
	Insert into #sBFDrinkList
			(wType, wBFDrinkRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wYearMth, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle,
			 wBFDRinkShareToCash, wBFDRinkShareToCashSettle, wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToDeductCardExp, wDrinkCurr,
			 wBFDrinkShare_Org, wBFDrinkNonShare_Org, wLocationGrp)
		Select (CASE WHEN ISNULL(e.wPointType,'') = 'MTHINT_POINT' THEN 'MTHINT_POINT' 
					 WHEN ISNULL(e.wPointType,'') = 'TELEBET_POINT' THEN 'BF_TELB_POINT' 
					 ELSE 'BF_POINT' END) as wType, 
				e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN lc.wMainCompNo_Share ELSE lc.wMainCompNo_NonShare END) as wCompNo, 
				(CASE WHEN lc.wDrinkGrp = 0 THEN lc.wMainCageCodeIn_Share ELSE lc.wMainCageCodeIn_NonShare END) AS wCageCodeIn, 
				e.wAgentCodeIn, e.wCurrCode, e.wFxRate, (m.wYear + m.wMonth), e.wExpirePeriod,
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare, 
				0 as wBFDrinkShareSettle, 0 as wBFDrinkShareSettle, 0 as wBFDRinkShareToCash, 0 as wBFDRinkShareToCashSettle, 0 as wBFDRinkNonShareToCash, lc.wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToDeductCardExp, lc.wCurr as wDrinkCurr, 
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
				lc.wLocationGrp 
			From eBFTran e
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				inner join mSettlePeriod m2 on m2.wPeriodCodeIn=e.wPeriodCodeIn_Process
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)		
				LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn		
				--LEFT Join dbo.eMonthlyInterest mi ON mi.wPointID = e.RowID
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth<=@sMonth))
				And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
				And e.wExpirePeriod >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	
				AND eal.wAgentCodeIn IS NULL
--select getdate(), 5
--Select * from #sBFDrinkList; return;
/********************/	

	-- Penalty List (Get Normarl IOU Penalty Only)
	Insert into #sPenaltyList
		Select e.RowID, m.wYear+m.wMonth, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wCurrCode, ccc.wCurrCode,--@sLocationCurrCode,
			isnull((CASE WHEN e.wCurrCode=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0) as wFxRateCurrToLocal,
			isnull((CASE WHEN e.wCurrCode=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0) as wFxRateDivideCurrToLocal,
			e.wFxRate as wFxRateCurrToHKD_Pen_OrgTran, 
			isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) as wFxRateCurrToHKD_Pen,
			(e.wInAmt - e.wTotSettleAmt) as wPenaltyOrg, 
		   round((e.wInAmt - e.wTotSettleAmt),0) as wPenalty, 	
		   0 as wPenaltySettle, 0 as wSettleRID, wMType,
		   CASE WHEN mc.wLocationGrp = 'philip01' THEN 'philip02' ELSE mc.wLocationGrp END ,
		   --CASE WHEN  lc.wLocationGrp IS NULL THEN  mc.wLocationGrp ELSE lc.wLocationGrp  END,
		   (CASE WHEN wMType = 'IOU' THEN 0 ELSE 1 END) as wDeductSeq,
		   ISNULL(eit.wRateType, 'D') AS wRateType
		From eIOUPenalty e
			--LEFT Join #sLocCompList lc on lc.wCompNo = e.wCompNo
			inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = e.wCompNo
			Left Join #sCurrList cu on cu.wCurr = e.wCurrCode And cu.wToCurr = ccc.wCurrCode
			INNER JOIN #sCurrList cl ON cl.wCurr = e.wCurrCode AND cl.wToCurr= 'HKD'
			LEFT JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
			LEFT JOIN dbo.eIOUTran eit ON e.wIOURid = eit.RowID AND eit.wRefNo = e.wRefNo
		Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
			And e.wItemType ='' And e.wActionType ='' And e.wStatus = 'O'
			And e.wMType = 'IOU'
			And e.wDisable_Permanent != 1 And e.wDisable_Current != 1
			And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn);	

--select getdate(), 6
--Select * from #sPenaltyList ; return;		
/********************/	

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02b'
		Print convert(varchar(30), getdate(),121);
	END

	---------------------------------------------------------------------------------	
	-- Get Commission Rate of Rolling

    Insert into #sRateList (wCompNo, wCageCodeIn, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate, wIsRewards)
		exec [spq].[GetCommRate_Settlement] 0, '', @pYearMth, @pAgentCodeIn, '', @sLocationGrp, 'N', @sShowConfirmedSetting;

--select getdate(), 7
--SELECT * from #sRateList Order by wAgentCodeIn, wCompNo;goto spReturn;
/********************/

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02c'
		Print convert(varchar(30), getdate(),121);
	END

	---------------------------------------------------------------------------------		
	/*  
		eIOUBonus - Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
		Condition:  
		1. RollTran - CardCode ='Z' 
		2. Rolling >= 2500萬 (already filter at eIOUBonus)
		3. Rolling have not finished (離場) at month end (wStatus is 'O')
		
		已離場:
			 Normal - 即還 (自己)
			 => normal (A - ignore, P - ignore, H - ignore, C - ignore, I - Gain 現金佣)
			月M - 即還, 15日 (自己, 上線)
			 => 月M (A - ignore, P - 扣起獎金, H - ignore, C - Gain 獎金, I - Gain 現金佣)

		未離場 (扣起上線佣目的是怕會轉C,但差額先出比上線不能取回, 但現在 31號-5號 必需離場, 所以需要轉C都應該轉左, 
				月結M Entry 係月結後, Rolling橫越2個月都唔比轉)

		   Normal
		   => normal (RollStatus is O- 扣起上線佣[not handle])

		   月M
		   => 月M (P - 扣起獎金, RollStatus is O- 扣起上線佣[not handle])
	*/		

	IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin
		-- Bonus Rolling And 未離場 Rolling
		Declare @sHaveBonusIOU varchar(1)
		SET @sHaveBonusIOU = 'N'
		if (@pLineGrp = '') begin -- for SunCity only
			Select @sHaveBonusIOU = wValue From mSysTable Where wItemCode = 'IS_SHOW_IOU_MARKER_M'
			IF @sHaveBonusIOU IS NULL BEGIN
				SET @sHaveBonusIOU = 'N'
			END
		END	
		--
		IF @sHaveBonusIOU = 'Y' 
		BEGIN
			-- Get IOU Bonus Tran (A數 Only)
			Insert into #sIOUBonus (wRid, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wBonusRate, wDrinkGrp)
				Select b.RowID, b.wRollTranNo, b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt, lc.wDrinkGrp
					From eIOUBonus b
						inner join eRollTran rt on rt.wTranNo = b.wRollTranNo
						inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo AND lc.wCageCodeIn = rt.wCageCodeIn
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = lc.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
					Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) or b.wStatus = 'P')
							-- 不包括海外團 轉碼數
							-- Jay & Mark 海外團唔會有Rolling 數
							--And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
							And ISNULL(rt.wShowType,'') IN ('','E')
							--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
							AND er.wCompNo IS NULL
					
			--------------------------------------------------------------------------------------------------------------
			-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
			-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
			Insert into #sRollList_Bonus (wCompNo, wCageCodeIn, wRollTranNo, wYearMth, wAgentCodeIn, wCardCode, wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCustType,
										  wRolling, wBonusType, wBonusStatus, 
										  wRollStatus, wBonusRid, wHoldAgentCodeIn, wPartialPercentage, wBonusRate, wBonusRate_ToHolder, wBonusRate_ToRollAgent,
										  wDrinkGrp, wShowType)
				Select rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, max(rd.wYear+rd.wMonth), rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), 			
					   rt.wChipCode, rt.wCurrCode as wCurr, isnull(rt.wCustType,'N'), SUM(rr.wRollRatio * rd.wFxRateChip) as wRolling, 
					   (CASE WHEN rt.wCardCode like N'%Z%' THEN 'MONTHLY' ELSE 'NORMAL' END) as wBonusType, ib.wStatus as wBonusStatus, rt.wStatus as wRollStatus,
					   max(ib.wRid) as wBonusRid, MAX(ib.wHoldAgentCodeIn), max(ib.wPartialPercentage),(max(ib.wBonusRate)/@sBase) as wBonusRate, 0 as wBonusRate_ToHolder, 
					   0 as wBonusRate_ToRollAgent, ib.wDrinkGrp, '' as wShowType
				From #sIOUBonus ib
					inner join eRollTran rt on rt.wTranNo = ib.wRollTranNo
					inner join eRollTranDtl rd on rd.wTranNo = rt.wTranNo
					inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
					inner Join mAgent a on a.wAgentCodeIn = rt.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
					LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn
					LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = rt.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
				Where rd.wYear+rd.wMonth = @pYearMth
					-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					-- 不包括海外團 轉碼數
                    -- Jay & Mark 海外團唔會有Rolling 數
					-- And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)
					--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
					AND er.wCompNo IS NULL
					AND eal.wAgentCodeIn IS NULL
				Group by rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, 
						 isnull(rt.wCustType,'N'), ib.wStatus, rt.wStatus, ib.wDrinkGrp
				Having SUM(rr.wRollRatio) > 0			

			-- if 日結M, set Percentage to 100 because the rollType already change to Cash base on percentage when input 月M管理, and no need to change again		
			-- BonusRate set to zero becuase no bonus for 日結
			Update #sRollList_Bonus Set wPartialPercentage = 100, wBonusRate = 0 Where wBonusType ='NORMAL' And wRollTypeCode ='C'

			-- if 月結M, set Percentage to 100 and Bonus Rate to 0.02% (default setting) if IOU Bonus is 'P' 
			Update #sRollList_Bonus Set wHoldAgentCodeIn = null, wPartialPercentage = 100, 
										wBonusRate = (CASE WHEN wBonusRid is null THEN 200/@sBase ELSE wBonusRate END)  
				Where wBonusType ='MONTHLY' And wBonusStatus='P' -- And wRollStatus='O'
			-- Split the Bonus Rate base on Percentage (eg. if wPartialPercentage is 70%, means 70% to holder And 30% to Rolling Agent)

			Update #sRollList_Bonus Set wBonusRate_ToHolder = ROUND(wBonusRate * (wPartialPercentage/100),6),
					wBonusRate_ToRollAgent = wBonusRate - ROUND(wBonusRate * (wPartialPercentage/100),6)
				Where wBonusRate > 0
--select * from  #sRollList_Bonus;return

			--------------------------------------------------------------------------------------------------------------
			-- Get Commission Rate of Bonus Rolling
				--Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)		
				--	exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, @pLocationGrp, 'B';	
				--Update #sRateList Set wType ='B'
			
			--------------------------------------------------------------------------------------------------------------
			-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
			-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
			-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
			--------------------------------------------------------------------------------------------------------------
			/*
			IF (@pLocationGrp = '')
			BEGIN
				-- For 查數易 Agent Summary get comm drink, only return commListDtl table
				Insert into #sCommListDtl
					Select r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode,
							r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
							max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
							max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,						
							max(isnull(ra.wCommRate,0)) as wCommRate, max(isnull(ra.wDrinkRate,0)) as wDrinkRate,
							sum(r.wRolling) as wRollingOrg, 
							sum(r.wRolling) * 
									(isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END)) as wCommOrg,
							sum((CASE WHEN r.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
							sum((CASE WHEN r.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,							
							round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 			
							round((sum(r.wRolling) * 
									(isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END))
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),4) as wComm,
							round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),4) as wDrinkShare,
							round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),4) as wDrinkNonShare,	
							r.wDrinkGrp, 'Y' as wIsBonus,
							(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE' ELSE 'UPLINE' END) as wType,
							'' as wCondition, r.wRollTranNo,
							null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
							1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
						From #sRollList_Bonus r
							INNER JOIN #sRateList ra
								ON r.wCompNo = ra.wCompNo
									AND ra.wCageCodeIn = r.wCageCodeIn
									AND ra.wRollTypeCode = r.wRollTypeCode         
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
									AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
									AND r.wAgentCodeIn = ra.wAgentCodeIn --And ra.wType='B'
							LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo AND ccc.wCageCodeIn = r.wCageCodeIn
							Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
						Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
						Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
			END
			ELSE BEGIN
			*/
				-- For 獨立場月結 (old) or For 綜合月結 [所有場mix] (new)
				INSERT INTO #sCommListDtl
					SELECT r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn AS wAgentCodeIn, r.wAgentCodeIn AS wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode,
							r.wCurr, r.wCustType, ccc.wCurrCode AS wCurrCodeLocal, 
							MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) AS wFxRateCurrToLocal,
							MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) AS wFxRateDivideCurrToLocal,						
							MAX(ISNULL(ra.wCommRate,0)) AS wCommRate, MAX(ISNULL(ra.wDrinkRate,0)) AS wDrinkRate,
							SUM(r.wRolling) AS wRollingOrg, 
							(SUM(r.wRolling) * 
									(ISNULL(MAX(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate,0)) ELSE 0 END)))
									/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
									 AS wCommOrg,
							SUM((CASE WHEN r.wDrinkGrp = 0 THEN (ISNULL(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) AS wDrinkShareOrg,
							SUM((CASE WHEN r.wDrinkGrp = 1 THEN (ISNULL(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) AS wDrinkNonShareOrg,							
							ROUND(SUM(r.wRolling) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1),0) AS wRolling, 			
							ROUND(((SUM(r.wRolling) * 
									(ISNULL(MAX(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN MAX(ISNULL(r.wBonusRate,0)) ELSE 0 END))
									) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1))
									/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
									,4) AS wComm,
							ROUND((SUM((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * ISNULL(MAX(ra.wDrinkRate),0)
									) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1),4) AS wDrinkShare,
							ROUND((SUM((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * ISNULL(MAX(ra.wDrinkRate),0)
									) * ISNULL(MAX(cu.wFxRate),1) / ISNULL(MAX(cu.wFxRateDivide),1),4) AS wDrinkNonShare,	
							r.wDrinkGrp, 'Y' AS wIsBonus,
							(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE' ELSE 'UPLINE' END) AS wType,
							'' AS wCondition, r.wRollTranNo,
							NULL AS wSettleCurrCode, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, NULL AS wFxRateLocalToHKD_Exp,
							1 AS wCommDeductPriority, 'N' AS wIsLocalCapital, '' AS wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, ra.wIsRewards
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
						FROM #sRollList_Bonus r
							INNER JOIN #sRateList ra ON ra.wCompNo=r.wCompNo 
										AND ra.wCageCodeIn = r.wCageCodeIn
										AND ra.wRollTypeCode=r.wRollTypeCode 
										AND ra.wAgentCodeIn=r.wAgentCodeIn --And ra.wType='B'						
										AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
										AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
										AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
							INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
							LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo 
							LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode						
						GROUP BY r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr,
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo, ra.wIsRewards
						ORDER BY r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr,
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo, ra.wIsRewards
			--END
				
			-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
			Insert into #sCommListDtl
				Select r.wCompNo, r.wCageCodeIn, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) as wAgentCodeIn, 
						r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode,r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						max(isnull(r.wBonusRate_ToHolder,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) as wRollingOrg, 
						(SUM(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						 as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
						round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 				
						round(((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,4) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, 'N' AS wIsRewards
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo 
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
					Where r.wBonusRate_ToHolder >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
						  And (@pAgentCodeIn = '' Or
								  (@pAgentCodeIn !='' And (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) = @pAgentCodeIn))
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END), 
							 r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus
					Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END), 
							 r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus

			-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
			Insert into #sCommListDtl
				Select r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, 
						r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						max(isnull(r.wBonusRate_ToRollAgent,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) as wRollingOrg, 
						(SUM(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						 as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,				
						round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 
						round(((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1))
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,4) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, 'N' AS wIsRewards
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo 
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
					Where r.wBonusRate_ToRollAgent >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
							And (@pAgentCodeIn = '' Or (@pAgentCodeIn !='' And r.wAgentCodeIn = @pAgentCodeIn))
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
							 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus	
					Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
							 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus	

			-- Check if any Currcode fxrate Missing
			SET @sMissCurrFxRate = isnull((Select wCurr from #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0), '')
			IF @sMissCurrFxRate != '' BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Missing Exchange Rate of Currency ' + @sMissCurrFxRate + ' TO ' + @sLocationCurrCode
				--RAISERROR (@pErrMessage, 11, 1)
				GOTO SPReturn;
			END

			--- Get PayBack Bonus which is 扣起at Previous Month (A數 Only)
			;With TmpBonusKeepDtl as (
				select wRollTranNo, wYearMth_Create as wYearMth, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wCommGain_MIOU, wAgentCodeIn_Gain, 
					   wFxRateCurrToLocal, wFxRateDivideCurrToLocal
					From eioubonusDtl Where wStatus='KEEP'
			)
			,TmpBonusRtn as (
				Select rt.wCompNo, rd.wCageCodeIn, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,'') as wTableType,rt.wPlayType,rt.wChipCode,rt.wCustType,
						sum(rr.wRollRatio * rd.wFxRateChip) as wRollingOrg,
						round(sum(wRollRatio) * isnull(max(bd.wFxRateCurrToLocal),1) / isnull(max(bd.wFxRateDivideCurrToLocal),1),0) as wRolling,
						sum((CASE WHEN wRollTypeCode = 'C' THEN wCommGain_Cash 
								  WHEN wRollTypeCode = 'I' THEN wCommGain_IOU
								  WHEN wRollTypeCode = 'S' THEN wCommGain_Share 
								  WHEN wRollTypeCode = 'CI' THEN wCommGain_CIOU
								  WHEN wRollTypeCode = 'MI' THEN wCommGain_MIOU
							ELSE 0 END)) as wTotCommGain, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn as wAgentCodeIn_Roll, b.wPartialPercentage,
						bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
					From TmpBonusKeepDtl bd 
						inner join eIOUBonus b on b.wRollTranNo = bd.wRollTranNo
						inner join eRollTranDtl rd on rd.wTranNo = bd.wRollTranNo And rd.wYear+rd.wMonth = bd.wYearMth
						inner join eRolltranDtlRatio rr on rr.wReferRID = rd.RowID
						inner join eRollTran rt on rt.wTranNo = rd.wTranNo
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = rd.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
					Where b.wCompleteYear + b.wCompleteMonth = @pYearMth
							-- 不包括海外團 轉碼數
							-- Jay & Mark 海外團唔會有Rolling 數
							--And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)  
							And ISNULL(rt.wShowType,'') IN ('','E')
							--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
							AND er.wCompNo IS NULL
					Group by rt.wCompNo, rd.wCageCodeIn, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,''),rt.wPlayType,rt.wChipCode,rt.wCustType,
							 b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
			)
			, TmpBonusRtnFinal as (
				Select wCompNo, wCageCodeIn, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType,wPlayType,wChipCode,wCustType, wRollingOrg, wRolling, wTotCommGain, wAgentCodeIn_Gain as wAgentcodeIn, wPartialPercentage, 
					isnull(round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgent_GainComm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal
					From TmpBonusRtn
				union all
				Select wCompNo, wCageCodeIn, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType,wPlayType,wChipCode,wCustType, wRollingOrg, wRolling, wTotCommGain, wAgentCodeIn_Roll, 100- wPartialPercentage, 
					isnull(wTotCommGain - round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgentRoll_Comm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal 
					From TmpBonusRtn Where wPartialPercentage !=100
			)
			Insert into #sCommListDtl
				Select r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,
						r.wCurrCode, r.wCustType, ccc.wCurrCode, max(wFxRateCurrToLocal), max(wFxRateDivideCurrToLocal),
						0 as wCommRate, 0 as wDrinkRate,
						sum(r.wRollingOrg) as wRollingOrg, 
						sum(isnull(r.wTotCommGain,0)) as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,		
						sum(r.wRolling) as wRolling, 		
						sum(isnull(r.wAgent_GainComm, 0)) as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare, 			
						lc.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType, '' as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, 'N' AS wIsRewards
					From TmpBonusRtnFinal r
						inner join #sLocCompList lc on lc.wCompNo= r.wCompNo AND lc.wCageCodeIn = r.wCageCodeIn
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = lc.wCompNo 
					Group by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurrCode, r.wCustType, ccc.wCurrCode, lc.wDrinkGrp	
					Order by r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurrCode, r.wCustType, ccc.wCurrCode, lc.wDrinkGrp	

--select * from #sCommListDtl;return;
			---
			DELETE FROM #sCommListDtl WHERE wComm =0 AND wDrinkShare = 0 AND wDrinkNonShare = 0
	--Select * from #sIOUBonus
	--Select * from #sRollList_Bonus
	--Select * from #sCommListDtl c Order by c.wCompNo, c.wAgentCodeIn, c.wDnAgentCodeIn, c.wRollTypeCode, c.wCurr, c.wDrinkGrp;return; 
	/*
		Select c.wCompNo, c.wAgentCodeIn, wDnAgentCodeIn, wCurr, sum(c.wRolling) as wRolling, max(c.wCommRate) as wCommRate, max(c.wDrinkRate) as wDrinkRate,
			   sum(c.wCommOrg) as wCommOrg, sum(c.wDrinkShareOrg) as wDrinkShareOrg, sum(c.wDrinkNonShareOrg) as wDrinkNonShareOrg, sum(c.wComm) as wComm,
			   sum(c.wDrinkShare) as wDrinkShare, sum(c.wDrinkNonShare) as wDrinkNonShare, wDrinkGrp, wIsBonus, wBonusType, wCondition, '' as wRollTranNo	
				From #sCommListDtl c
				Where wBonusType != 'BONUS'
				Group by c.wCompNo, c.wAgentCodeIn, c.wDnAgentCodeIn, c.wRollTypeCode, c.wCurr, c.wDrinkGrp, wIsBonus, wBonusType, wCondition
				return;	
	*/	
		END		
	END
--select 'A', * from #sCommListDtl;goto spreturn;
--select getdate(), 8

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02d'
		Print convert(varchar(30), getdate(),121);
	END
	
	----------------------------------------------------------------------------------------------
	-- Find eSettleItemSetLevel			
	Insert into #sAgentSettleLevelList
		Select distinct v.wAgentCodeIn 
		From eSettleItemSetLevel v Where (@pAgentCodeIn='' Or v.wLvlAgentCodeIn = @pAgentCodeIn)
				And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)

    -- Rolling (A數)
    Insert into #sRollList
		Select rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode,
			rt.wCurrCode as wCurr, isnull(rt.wCustType,'N') as wCustType, sum(isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)) as wRoll, lc.wDrinkGrp, isnull(rd.wIsLocalCapital,'N'), 
			null as wCommRate, null as wComm, null as wDrinkRate, null as wDrinkShare, ISNULL(rt.wShowType, ''), 
			(CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N'END) AS wIsTelbRolling , ISNULL(rt.wIsSCGunner, 'N') AS wIsSCGunner, rt.wPointSettleType
		From eRollTranDtl rd
			inner join #sAgentSettleLevelList glv on glv.wAgentCodeIn=rd.wAgentCodeIn
			inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo AND lc.wCageCodeIn = rd.wCageCodeIn
			Left Join eRollTran rt on rt.wCompNo=rd.wCompNo And rt.wTranNo=rd.wTranNo
			Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
			Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)		
			LEFT JOIN #sExcludeAgentLst eal ON m.wAgentCodeIn = eal.wAgentCodeIn
			LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
			LEFT JOIN #sRollList_Bonus erb ON erb.wRollTranNo = rd.wTranNo AND erb.wRollTypeCode= rr.wRollTypeCode
		Where rd.wYear = @sYear And rd.wMonth = @sMonth
				--And (@pAgentCodeIn = '' Or rt.wAgentCodeIn In 
				--	(Select v.wAgentCodeIn From eSettleItemSetLevel v Where v.wLvlAgentCodeIn = @pAgentCodeIn
				--	And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)))
				--And rr.wRollRatio > 0 -- adjust 會負, so can't use
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And erb.wRollTranNo IS NULL
				-- 不包括海外團 轉碼數
                -- Jay & Mark 海外團唔會有Rolling 數
				--And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
				And ISNULL(rt.wShowType,'') IN ('', 'E')
				--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
				AND er.wCompNo IS NULL
				AND eal.wAgentCodeIn IS NULL
		Group by rd.wCompNo, rd.wCageCodeIn, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, isnull(rt.wCustType,'N'), lc.wDrinkGrp, 
				 isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), (CASE WHEN (ISNULL(rt.wTelbSessionID, 0) <> 0) THEN 'Y' ELSE 'N'END), ISNULL(rt.wIsSCGunner, 'N'), rt.wPointSettleType
			Having sum(isnull(rr.wRollRatio,0)) <>0

--Select 'A', * from #sRollList;goto spreturn	
	-----
	-- Rolling (B/BX數)
	--/*	
		;With cteTelebetB AS (
			SELECT ettd.wBPlayRefNo  
			FROM dbo.eTelebetTran ett
			INNER JOIN dbo.eTelebetTranDtl ettd
				ON ettd.wTelebetTranRid = ett.RowID
			WHERE ettd.wBPlayRefNo <> ''
				AND ettd.wType = 'FUND_IN'
				AND (
						ett.wAgentCodeIn = @pAgentCodeIn
						OR @pAgentCodeIn = ''
						)
			GROUP BY ettd.wBPlayRefNo
		),
		cteBPlayComm as (
			Select bpd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn as wAgentCodeIn, 
			(CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' 
				  WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' 
				  ELSE bpd.wCapitalType END) as wRollTypeCode, 
				isnull(rt.wTableType,'') as wTableType, isnull(rt.wCustType,'N') as wCustType,isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, 
				(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END) as wCurr, rd.wFxRateChip, 
				(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, 
				(bps.wDrinkRate/100) as wDrinkRate, sum(isnull(bps.wSettleDrink,0)) as wSettleDrink, lc.wDrinkGrp, 
				isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital, isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID
			From eBPlayTranSettle bps
					inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
					inner join eRollTran rt on rt.wTranNo = rd.wTranNo
					inner join #sLocCompList lc on lc.wCompNo= bpd.wCompNo AND lc.wCageCodeIn = bpd.wCageCodeIn
					Left Join mAgent m on m.wAgentCodeIn = bps.wBPlayAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					LEFT JOIN #sExcludeAgentLst eal ON m.wAgentCodeIn = eal.wAgentCodeIn
					LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode		-- 應該無PHP
					LEFT join cteTelebetB ctb ON bps.wRefNo = ctb.wBPlayRefNo
				Where bps.wRollTranYearMth = @sYear + @sMonth 
						And isnull(bps.wSettleInstantTranNo,'') =''
						AND bps.wType='MTHCOMM'
						And ((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						AND rt.wAgentCodeIn = bps.wBPlayAgentCodeIn
						And (@pAgentCodeIn = '' Or bps.wBPlayAgentCodeIn = @pAgentCodeIn)
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						AND ctb.wBPlayRefNo IS NULL	-- 不要好E投B月結出數
						AND eal.wAgentCodeIn IS NULL
				Group by bpd.wCompNo, rd.wCageCodeIn, bps.wBPlayAgentCodeIn, 
				(CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' 
				 WHEN isnull(bpd.wCapitalType,'') In ('M') THEN 'MI' 
				 ELSE bpd.wCapitalType END),
							isnull(rt.wTableType,''), isnull(rt.wCustType,'N'), rt.wChipCode, isnull(rt.wPlayType,'') , 
							(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END), rd.wFxRateChip, bps.wCommRate, bps.wDrinkRate, lc.wDrinkGrp, 
							isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID
		)
		Insert into #sRollList
		        ( wCompNo, wCageCodeIn, wAgentCodeIn , wRollTypeCode , wTableType , wPlayType , wChipCode , wCurr , wCustType ,  wRolling ,
		          wDrinkGrp , wIsLocalCapital , wCommRate , wComm , wDrinkRate , wDrinkShare ,
		          wShowType , wIsTelbRolling , wIsSCGunner , wPointSettleType
		        )
			Select bpc.wCompNo, bpc.wCageCodeIn, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType,wPlayType,wChipCode, bpc.wCurr, bpc.wCustType, (bp.wRolling * bpc.wFxRateChip) as wRolling, 
					bpc.wDrinkGrp, bpc.wIsLocalCapital, bpc.wCommRate, (bpc.wComm  * bpc.wFxRateChip), bpc.wDrinkRate, bpc.wSettleDrink AS wDrinkShare
					, bpc.wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
				from cteBPlayComm bpc
				inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID

		---
		-- B 數轉碼由上線接的ROLLING
		/*
		;With cteBPlayComm as (
			Select bpd.wCompNo, esti.wToAgentCodeIn as wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode, 
				isnull(rt.wTableType,'') as wTableType, isnull(rt.wCustType,'N') as wCustType,isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, 
				(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END) as wCurr, rd.wFxRateChip, 
				(bps.wCommRate/100) as wCommRate, sum(isnull(bps.wSettleCommission,0)) as wComm, lc.wDrinkGrp, 
				isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital, isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID
			From eBPlayTranSettle bps
					INNER JOIN dbo.eSettleTranInstant esti ON bps.wSettleInstantTranNo = esti.wSettleTranNo
					inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
					inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
					inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
					inner join eRollTran rt on rt.wTranNo = rd.wTranNo
					inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
					Left Join mAgent m on m.wAgentCodeIn = esti.wToAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
					LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode		-- 應該無PHP
				Where bps.wRollTranYearMth = @sYear + @sMonth 
						And isnull(bps.wSettleInstantTranNo,'') <> ''
						AND bps.wType='MTHCOMM'
						And ((ISNULL(rt.wShowType,'')='B' And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
						And (@pAgentCodeIn = '' Or esti.wToAgentCodeIn = @pAgentCodeIn)
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
						AND esti.wToAgentCodeIn <> bps.wBPlayAgentCodeIn
				Group by bpd.wCompNo, esti.wToAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
							isnull(rt.wTableType,''), isnull(rt.wCustType,'N'), rt.wChipCode, isnull(rt.wPlayType,'') , 
							(CASE WHEN rd.wFxRateChip<>1 THEN rd.wCurrCode ELSE bps.wSettleCurrCode END), rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
							isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID
		)
		Insert into #sRollList
			Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType,wPlayType,wChipCode, bpc.wCurr, bpc.wCustType, (bp.wRolling * bpc.wFxRateChip) as wRolling, 
					bpc.wDrinkGrp, bpc.wIsLocalCapital, 
					bpc.wCommRate, (bpc.wComm  * bpc.wFxRateChip), bpc.wShowType
				from cteBPlayComm bpc
				inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
		*/
--select 'A', wCurr, sum(wComm) from #sRollList where wShowType In ('BX','B') group by wCurr
--;goto spreturn;
				
	-- Delete #sRollList Where wRolling =0;	
/********************/	
--Select * from #sCommListDtl;
--Select * from #sRollList; goto SPReturn;
--select getdate(), 9;

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02e'
		Print convert(varchar(30), getdate(),121);
	END

	-- Commission List Dtl of Normal Rolling
	/*
	IF (@pLocationGrp = '')
	BEGIN
		-- For 查數易 Agent Summary get comm drink, only return commListDtl table
		Insert into #sCommListDtl
			Select r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) as wFxRateCurrToLocal,
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) as wFxRateDivideCurrToLocal,	
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wCommRate ELSE r.wCommRate END),0)), 
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wDrinkRate ELSE r.wDrinkRate END),0)),
					sum(r.wRolling) as wRollingOrg,
					(CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 					
						sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END)
						/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						as wCommOrg,
					sum((CASE WHEN r.wDrinkGrp = 0 And r.wShowType=''  
							--A 數
							THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) * r.wRolling  
							--B 數
							ELSE ISNULL(r.wDrinkShare, 0) END)) as wDrinkShareOrg,
					sum((CASE WHEN r.wDrinkGrp = 1 And r.wShowType='' 
							THEN isnull((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) * r.wRolling 
							ELSE 0 END)) as wDrinkNonShareOrg,
					round(sum(r.wRolling)
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wRolling,
					round((CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 
								sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
							/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,4) AS wComm,
					ROUND((CASE WHEN r.wShowType='' 
							--A 數
							THEN (SUM((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END))  
							* ISNULL(MAX((CASE WHEN r.wShowType='' THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) ELSE 0 END)),0))  
							--B 數
							ELSE SUM(ISNULL(r.wDrinkShare, 0)) END)
							* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,4) as wDrinkShare,
					round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) 
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,4) as wDrinkNonShare,				 			
					r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
					null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, null as wFxRateLocalToHKD_Exp,
					1 as wCommDeductPriority, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType
				From #sRollList r
					INNER JOIN #sRateList ra
						ON r.wCompNo = ra.wCompNo
							AND ra.wCageCodeIn = r.wCageCodeIn
							AND r.wRollTypeCode = ra.wRollTypeCode
							AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
							AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
							AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)							
							AND r.wAgentCodeIn = ra.wAgentCodeIn
							And isnull(ra.wType,'')=''
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo AND ccc.wCageCodeIn = r.wCageCodeIn
					Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
				Group by r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType
				Order by r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType
	END
	ELSE BEGIN
	*/
		-- For 獨立場月結 (old) And For 綜合月結 [所有場mix] (new)
		
		INSERT INTO #sCommListDtl
			SELECT r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode AS wCurrCodeLocal, 
					MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) AS wFxRateCurrToLocal,
					MAX(ISNULL((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) AS wFxRateDivideCurrToLocal,	
					(ISNULL((CASE WHEN r.wShowType IN ('','E') THEN ra.wCommRate ELSE r.wCommRate END),0)), 
					(ISNULL((CASE WHEN r.wShowType IN ('','E') THEN ra.wDrinkRate ELSE r.wDrinkRate END),0)),
					SUM(r.wRolling) AS wRollingOrg,
					(CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((ra.wCommRate),0) ELSE 					
						SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END)
						/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						AS wCommOrg,
					sum((CASE WHEN r.wDrinkGrp = 0 And r.wShowType IN ('','E') 
							--A 數
							THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) * r.wRolling  
							--B 數
							ELSE (CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0) ELSE 0 END) END)) as wDrinkShareOrg,
					SUM((CASE WHEN r.wDrinkGrp = 1 AND r.wShowType IN ('','E') THEN 
							ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) * r.wRolling ELSE 0 END)) AS wDrinkNonShareOrg,
					ROUND(SUM(r.wRolling)
							* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) AS wRolling,
					ROUND((CASE WHEN r.wShowType IN ('','E') THEN SUM(r.wRolling) * ISNULL((ra.wCommRate),0) ELSE 
								SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) 
							* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
							/ (CASE WHEN r.wCustType ='Y' AND r.wShowType!='BX' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,4) AS wComm,
					ROUND((CASE WHEN r.wShowType IN ('','E') 
							--A 數
							THEN (SUM((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END))  
							* ISNULL(MAX((CASE WHEN r.wShowType IN ('','E') THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) ELSE 0 END)),0))  
							--B 數
							ELSE SUM((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN ISNULL(r.wDrinkShare, 0) ELSE 0 END)) END)
							* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,4) as wDrinkShare,
					ROUND((SUM((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) 
							* ISNULL(MAX((CASE WHEN r.wShowType IN ('','E') THEN ISNULL((CASE WHEN (r.wIsTelbRolling = 'Y' AND r.wIsSCGunner = 'Y' AND r.wPointSettleType = 'NONE') THEN 0 ELSE ra.wDrinkRate END),0) ELSE 0 END)),0)) 
							* ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ ISNULL(MAX((CASE WHEN r.wIsLocalCapital='Y' OR r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,4) AS wDrinkNonShare,				 			
					r.wDrinkGrp, 'N' AS wIsBonus, '' AS wType, '' AS wCondition, '' AS wRollTranNo,
					NULL AS wSettleCurrCode, NULL AS wFxRateCurrToHKD, NULL AS wFxRateDivideCurrToHKD, NULL AS wFxRateLocalToHKD_Exp,
					1 AS wCommDeductPriority, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType, ra.wIsRewards
				FROM #sRollList r
					INNER JOIN #sRateList ra ON r.wCompNo=ra.wCompNo AND ra.wCageCodeIn = r.wCageCodeIn AND r.wRollTypeCode=ra.wRollTypeCode AND r.wAgentCodeIn=ra.wAgentCodeIn AND ISNULL(ra.wType,'')=''
									AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
									AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
									AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
					INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
					LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
				
				GROUP BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, ra.wIsRewards
				ORDER BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType, ra.wIsRewards
	--END
--SELECT * FROM #sCommListDtl
--SELECT 'A', * FROM #sCommListDtl;goto spreturn;

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02g'
		Print convert(varchar(30), getdate(),121);
	END

	------------------------------------------------------
	-- B數偷食回佣
	;WITH cteBCommReturn AS (
		SELECT ebpt.wCompNo,
			rd.wCageCodeIn,
			ebpts.wBPlayAgentCodeIn,
			ebpt.wAgentCodeIn,
			ebpts.wSettleCurrCode,
			(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END) AS wRollTypeCode,
			isnull(rt.wTableType, '') AS wTableType,
			isnull(rt.wCustType, 'N') AS wCustType,
			rt.wChipCode,
			isnull(rt.wPlayType, '') AS wPlayType,
			(ebpts.wCommRate/100) AS wCommRate,
			ebpts.wDrinkRate,
			lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital, 'N') AS wIsLocalCapital,
			isnull(rt.wShowType, '') AS wShowType,
			SUM(ebpts.wSettleCommission) AS wSettleCommission
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN eRollTranDtlBPlay rbp
			ON rbp.wReferRID = ebpts.wRollTranDtlRID
				AND rbp.wBPlayTranRefNo = ebpts.wRefNo
		INNER JOIN eBPlayTranDtl bpd
			ON bpd.RowID = rbp.wBPlayTranDtlRID
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = ebpts.wRefNo
		INNER JOIN eRollTranDtl rd
			ON rd.RowID = ebpts.wRollTranDtlRID
		INNER JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN #sLocCompList lc
			ON lc.wCompNo = rt.wCompNo
				AND lc.wCageCodeIn = ebpt.wCageCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
		LEFT JOIN #sLineGrpLst g
			ON g.wLineGrp IN (m.wLineGrp, m.wViewGrp)
		LEFT JOIN #sExcludeAgentLst eal
			ON m.wAgentCodeIn = eal.wAgentCodeIn
		WHERE ebpts.wType = 'MTHCOMMRTN'
			AND ebpts.wRollTranYearMth = @pYearMth
			AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	
			AND eal.wAgentCodeIn IS NULL
		GROUP BY ebpt.wCompNo,
			rd.wCageCodeIn,
			ebpts.wBPlayAgentCodeIn,
			ebpt.wAgentCodeIn,
			ebpts.wSettleCurrCode,
			(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END),
			isnull(rt.wTableType, ''),
			isnull(rt.wCustType, 'N'),
			rt.wChipCode,
			isnull(rt.wPlayType, ''),
			ebpts.wCommRate,
			ebpts.wDrinkRate,
			lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital, 'N'),
			isnull(rt.wShowType, '')
	)
	INSERT INTO #sCommListDtl (
		wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
		wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
		wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
		wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wRolling, 
		wComm, 
		wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
		wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
		wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
	)
	SELECT cbcr.wCompNo, cbcr.wCageCodeIn, cbcr.wBPlayAgentCodeIn, cbcr.wAgentCodeIn, cbcr.wRollTypeCode,
           cbcr.wTableType, cbcr.wPlayType, cbcr.wChipCode, cbcr.wSettleCurrCode, cbcr.wCustType, ccc.wCurrCode,
		   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
		   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END,
           cbcr.wCommRate, cbcr.wDrinkRate, 0, cbcr.wSettleCommission, 0, 0, 0, 
		   (cbcr.wSettleCommission 
		   * (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		   / (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		   0, 0, cbcr.wDrinkGrp, 'N', '', 
		   '', '', NULL, NULL, NULL, NULL, 
		   1, cbcr.wIsLocalCapital, cbcr.wShowType, 'N', 'N', '', 'N'
	FROM cteBCommReturn cbcr
	LEFT JOIN #sCompCurrCode ccc
		ON ccc.wCompNo = cbcr.wCompNo
	LEFT JOIN #sCurrList cu
		ON cu.wTableType = cbcr.wTableType
			AND cu.wCurr = cbcr.wSettleCurrCode
			AND cu.wToCurr = ccc.wCurrCode
--SELECT * FROM #sCommListDtl
--SELECT 'B', * FROM #sCommListDtl;goto spreturn;	
	------------------------------------------------------
	-- B數 股東佣差
	;WITH cteBCommReturn AS (
		SELECT ebpt.wCompNo,
			rd.wCageCodeIn,
			ebpts.wBPlayAgentCodeIn,
			ebpt.wAgentCodeIn,
			ebpts.wSettleCurrCode,
			(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END) AS wRollTypeCode,
			isnull(rt.wTableType, '') AS wTableType,
			isnull(rt.wCustType, 'N') AS wCustType,
			rt.wChipCode,
			isnull(rt.wPlayType, '') AS wPlayType,
			(ebpts.wCommRate/100) AS wCommRate,
			ebpts.wDrinkRate,
			lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital, 'N') AS wIsLocalCapital,
			isnull(rt.wShowType, '') AS wShowType,
			SUM(ebpts.wSettleCommission) AS wSettleCommission
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN eRollTranDtlBPlay rbp
			ON rbp.wReferRID = ebpts.wRollTranDtlRID
				AND rbp.wBPlayTranRefNo = ebpts.wRefNo
		INNER JOIN eBPlayTranDtl bpd
			ON bpd.RowID = rbp.wBPlayTranDtlRID
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = ebpts.wRefNo
		INNER JOIN eRollTranDtl rd
			ON rd.RowID = ebpts.wRollTranDtlRID
		INNER JOIN eRollTran rt
			ON rt.wTranNo = rd.wTranNo
		INNER JOIN #sLocCompList lc
			ON lc.wCompNo = rt.wCompNo
				AND lc.wCageCodeIn = ebpt.wCageCodeIn
		LEFT JOIN mAgent m
			ON m.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
		LEFT JOIN #sLineGrpLst g
			ON g.wLineGrp IN (m.wLineGrp, m.wViewGrp)	
		LEFT JOIN #sExcludeAgentLst eal
			ON m.wAgentCodeIn = eal.wAgentCodeIn
		WHERE ebpts.wType = 'MTHCOMM'
			AND ebpts.wRollTranYearMth = @pYearMth
			AND ebpt.wAgentCodeIn <> ebpts.wBPlayAgentCodeIn
			AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
			And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	
			AND eal.wAgentCodeIn IS NULL
		GROUP BY ebpt.wCompNo,
			rd.wCageCodeIn,
			ebpts.wBPlayAgentCodeIn,
			ebpt.wAgentCodeIn,
			ebpts.wSettleCurrCode,
			(CASE WHEN isnull(bpd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE bpd.wCapitalType END),
			isnull(rt.wTableType, ''),
			isnull(rt.wCustType, 'N'),
			rt.wChipCode,
			isnull(rt.wPlayType, ''),
			ebpts.wCommRate,
			ebpts.wDrinkRate,
			lc.wDrinkGrp,
			isnull(rd.wIsLocalCapital, 'N'),
			isnull(rt.wShowType, '')
	)
	INSERT INTO #sCommListDtl (
		wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
		wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
		wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
		wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wRolling, 
		wComm, 
		wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
		wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
		wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
	)
	SELECT cbcr.wCompNo, cbcr.wCageCodeIn, cbcr.wBPlayAgentCodeIn, cbcr.wAgentCodeIn, cbcr.wRollTypeCode,
           cbcr.wTableType, cbcr.wPlayType, cbcr.wChipCode, cbcr.wSettleCurrCode, cbcr.wCustType, ccc.wCurrCode,
		   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
		   CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END,
           cbcr.wCommRate, cbcr.wDrinkRate, 0, cbcr.wSettleCommission, 0, 0, 0, 
		   (cbcr.wSettleCommission 
		   * (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		   / (CASE WHEN cbcr.wIsLocalCapital='Y' OR cbcr.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		   0, 0, cbcr.wDrinkGrp, 'N', '', 
		   '', '', NULL, NULL, NULL, NULL, 
		   1, cbcr.wIsLocalCapital, cbcr.wShowType, 'N', 'N', '', 'N'
	FROM cteBCommReturn cbcr
	LEFT JOIN #sCompCurrCode ccc
		ON ccc.wCompNo = cbcr.wCompNo
	LEFT JOIN #sCurrList cu
		ON cu.wTableType = cbcr.wTableType
			AND cu.wCurr = cbcr.wSettleCurrCode
			AND cu.wToCurr = ccc.wCurrCode
--SELECT * FROM #sCommListDtl
--SELECT 'B', * FROM #sCommListDtl;goto spreturn;	

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-03'
		Print convert(varchar(30), getdate(),121);
	END
		
	---------------------------------------------
	-- 好E投 已即出B單 (回即出卡戶口)
	---------------------------------------------
	SELECT DISTINCT bps.RowID,
		bps.wCompNo,
		ebptd.wAgentCodeIn,
		bps.wRefNo,
		ett.wSessionID,
		(bps.wCommRate/100) AS wCommRate,
		bps.wSettleCommission,
		bps.wSettleInstantTranNo
	INTO #sBPlayList
	FROM eBPlayTranSettle bps WITH (NOLOCK)
	INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
		ON ebptd.wBPlayTranRID = ebpt.RowID
			AND ebptd.wSeqNo = 1
	INNER JOIN dbo.eTelebetTranDtl ettd WITH (NOLOCK)
		ON ettd.wBPlayRefNo = bps.wRefNo
	INNER JOIN dbo.eTelebetTran ett WITH (NOLOCK)
		ON ettd.wTelebetTranRid = ett.RowID
	WHERE bps.wRollTranYearMth = @pYearMth
		AND isnull(bps.wSettleInstantTranNo, '') <> ''
		AND bps.wType = 'MTHCOMM_EB'
		AND isnull(ebptd.wCapitalType, '') IN ('C', 'CM')
		AND bps.wSettleCommission > 0

	;WITH cteIntNo
	AS (
		SELECT DISTINCT sbpl.wSettleInstantTranNo,
			sbpl.wCompNo
		FROM #sBPlayList sbpl
		)
	SELECT ert.wTelbSessionID,
		ertd.wAgentCodeIn,
		ertd.wCompNo,
		ertd.wCageCodeIn,
		ert.wChipCode,
		ert.wCurrCode,
		ertdr.wRollTypeCode,
		ertdr.wRollRatio AS wRolling,
		ertd.wSettleInstantTranNo
	INTO #sMthEnd_RollLst
	FROM cteIntNo cb
	INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
		ON cb.wSettleInstantTranNo = ertd.wSettleInstantTranNo
			AND ertd.wCompNo = cb.wCompNo
	INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
		ON ert.wTranNo = ertd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio ertdr WITH (NOLOCK)
		ON ertdr.wReferRID = ertd.RowID
	WHERE ertd.wYear + ertd.wMonth = @pYearMth
		AND ertdr.wRollRatio <> 0
		AND ertd.wRemark LIKE N'%好E投%'

	;WITH cteRolling
	AS (
		SELECT srl.wTelbSessionID ,
               srl.wAgentCodeIn ,
               srl.wCompNo ,
               srl.wChipCode ,
               srl.wCurrCode ,
               srl.wRollTypeCode ,
               srl.wRolling ,
               srl.wSettleInstantTranNo,
			   sbpl.wCommRate,
			   sbpl.wSettleCommission
		FROM #sMthEnd_RollLst srl
		INNER JOIN #sBPlayList sbpl
			ON sbpl.wCompNo = srl.wCompNo
				AND sbpl.wSettleInstantTranNo = srl.wSettleInstantTranNo
				AND sbpl.wSessionID = srl.wTelbSessionID
		),
	cteInstantRolling
	AS (
		SELECT ert.wTelbSessionID ,
               ert.wAgentCodeIn ,
               ert.wCompNo ,
			   ert.wCageCodeIn,
               ert.wChipCode ,
               ert.wCurrCode ,
               ert.wRollTypeCode ,
               ert.wRolling ,
               ert.wSettleInstantTranNo,
			   cr.wCommRate,
			   cr.wSettleCommission
		FROM #sMthEnd_RollLst ert
		INNER JOIN cteRolling cr
			ON cr.wSettleInstantTranNo = ert.wSettleInstantTranNo
				AND cr.wCompNo = ert.wCompNo
		WHERE ert.wRolling * - 1 = cr.wRolling
			AND ert.wTelbSessionID = 9999999999
		),
	cteInstantRollingBE AS (
		SELECT ma.wAgentCode_Old,
			cr.wAgentCodeIn,
			cr.wCompNo,
			cr.wCageCodeIn,
			cr.wChipCode,
			cr.wCurrCode,
			cr.wRollTypeCode,
			cr.wRolling AS wRolling,
			cr.wCommRate,
		    cr.wSettleCommission
		FROM cteInstantRolling cr
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = cr.wAgentCodeIn
	)
	INSERT INTO #sCommListDtl (
		wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
		wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
		wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
		wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
		wRolling, 
		wComm, 
		wDrinkShare, 
		wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
		wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
		wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
	)
	SELECT cirbe.wCompNo, cirbe.wCageCodeIn, cirbe.wAgentCodeIn, cirbe.wAgentCodeIn, cirbe.wRollTypeCode,
	'', 'TEL', cirbe.wChipCode, cirbe.wCurrCode, '', '',
	CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
	CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
	cirbe.wCommRate, 0, cirbe.wRolling, cirbe.wSettleCommission, 0, 0, 
	(cirbe.wRolling
	* (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
	/ (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
	(cirbe.wSettleCommission
	* (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
	/ (CASE WHEN cirbe.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
	0, 
	0, slcl.wDrinkGrp, 'N', '',
	'', '', NULL, NULL, NULL, NULL, 
	1, '', 'BE', 'Y', 'Y', '', 'N'
	FROM cteInstantRollingBE cirbe
	INNER JOIN #sLocCompList slcl
		ON cirbe.wCompNo = slcl.wCompNo
			AND slcl.wCageCodeIn = cirbe.wCageCodeIn
	LEFT JOIN #sCompCurrCode ccc
		ON ccc.wCompNo = cirbe.wCompNo
	LEFT JOIN #sCurrList cu
		ON cu.wTableType = ''
			AND cu.wCurr = cirbe.wCurrCode
			AND cu.wToCurr = ccc.wCurrCode
	WHERE (
			cirbe.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-03a'
		Print convert(varchar(30), getdate(),121);
	END

	---------------------------------------------
	-- 好E投 B單
	---------------------------------------------
	--;WITH cteBPlayLst
	--AS (
	TRUNCATE TABLE #sMthEnd_BPlayList
	INSERT INTO #sMthEnd_BPlayList 
			(RowID, wCompNo, wAgentCodeIn, wRefNo, wSessionID, wCommRate, wSettleCommission, wToAgentCodeIn)
		SELECT DISTINCT bps.RowID,
			bps.wCompNo,
			ebptd.wAgentCodeIn,
			bps.wRefNo,
			ett.wSessionID,
			(bps.wCommRate/100) AS wCommRate,
			bps.wSettleCommission,
			esti.wToAgentCodeIn
		FROM eBPlayTranSettle bps
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = bps.wRefNo
		INNER JOIN dbo.eBPlayTranDtl ebptd
			ON ebptd.wBPlayTranRID = ebpt.RowID
				AND ebptd.wSeqNo = 1
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wBPlayRefNo = bps.wRefNo
		INNER JOIN dbo.eTelebetTran ett
			ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN dbo.eSettleTranInstant esti
			ON bps.wSettleInstantTranNo = esti.wSettleTranNo
		WHERE bps.wRollTranYearMth = @pYearMth
			AND isnull(bps.wSettleInstantTranNo, '') <> ''
			AND bps.wType = 'MTHCOMM_EB'
			AND isnull(ebptd.wCapitalType, '') IN ('C', 'CM')
			AND bps.wSettleCommission > 0
	--),

	;With cteInstantRolling
	AS (
		SELECT cb.wRefNo,
			cb.wCompNo,
			SUM(ertd.wRolling) AS wRolling 
		FROM dbo.eRollTranDtl ertd
		INNER JOIN dbo.eRollTran ert 
			ON ertd.wTranNo = ert.wTranNo
		INNER JOIN #sMthEnd_BPlayList cb
			ON cb.wSessionID = ert.wTelbSessionID
				AND ert.wCompNo = cb.wCompNo
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
			AND ertd.wSettleInstantTranNo != ''
		GROUP BY cb.wRefNo,
			cb.wCompNo
	),
	cteTelebetB
	AS (
		SELECT ettd.wTelebetTranRid,
			ettd.wBPlayRefNo
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		WHERE ettd.wBPlayRefNo <> ''
			AND ettd.wType = 'FUND_IN'
			AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		GROUP BY ettd.wTelebetTranRid,
			ettd.wBPlayRefNo
		),
	cteGuid
	AS (
		SELECT ettd.wGuid,
			ctb.wBPlayRefNo
		FROM dbo.eTelebetTran ett
		INNER JOIN dbo.eTelebetTranDtl ettd
			ON ettd.wTelebetTranRid = ett.RowID
		INNER JOIN cteTelebetB ctb
			ON ctb.wTelebetTranRid = ettd.wTelebetTranRid
		WHERE ettd.wType IN ('ROLLING', 'MTH_END_SETTLE')
		),
	cteRolltranDtl
	AS (
		SELECT cg.wBPlayRefNo,
			ertd.wCompNo,
			ertd.wCageCodeIn,
			ertd.wCurrCode,
			ert.wChipCode,
			SUM(ertd.wRolling) AS wRolling
		FROM cteGuid cg
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wGuid = cg.wGuid
		INNER JOIN dbo.eRollTran ert
			ON ert.wTranNo = ertd.wTranNo
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
			AND ertd.wAgentCodeIn <> '9500027293'
			AND (ertd.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		GROUP BY  cg.wBPlayRefNo,
			ertd.wCompNo,
			ertd.wCageCodeIn,
			ertd.wCurrCode,
			ert.wChipCode
		),
	cteMthCommEB
	AS (
		SELECT ebpts.wCompNo,
			ebpts.wRefNo,
			ebpts.wBPlayAgentCodeIn,
			ebpts.wSettleCurrCode,
			(ebpts.wCommRate/100) AS wCommRate,
			ebpts.wDrinkRate,
			SUM(ebpts.wSettleCommission) AS wSettleCommission
		FROM dbo.eBPlayTranSettle ebpts
		WHERE ebpts.wType = 'MTHCOMM_EB'
			AND ebpts.wRollTranYearMth = @pYearMth
			AND ebpts.wSettleCommission <> 0
			AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
			AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
		GROUP BY  ebpts.wCompNo,
			ebpts.wRefNo,
			ebpts.wBPlayAgentCodeIn,
			ebpts.wSettleCurrCode,
			ebpts.wCommRate,
			ebpts.wDrinkRate
		)
	INSERT INTO #sCommListDtl (
		wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
		wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
		wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
		wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
		wRolling, 
		wComm, 
		wDrinkShare, 
		wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
		wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
		wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
	)
	SELECT
	crtd.wCompNo, crtd.wCageCodeIn, cmceb.wBPlayAgentCodeIn, cmceb.wBPlayAgentCodeIn, (CASE WHEN isnull(ebptd.wCapitalType, '') IN ('C', 'CM') THEN 'C' ELSE ebptd.wCapitalType END),
	'', 'TEL', crtd.wChipCode, cmceb.wSettleCurrCode, '', '',
	CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
	CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
	cmceb.wCommRate, cmceb.wDrinkRate, (crtd.wRolling + ISNULL(cir.wRolling, 0))AS wRolling, cmceb.wSettleCommission, 0, 0, 
	((crtd.wRolling + ISNULL(cir.wRolling, 0)) 
	* (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
	/ (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
	(cmceb.wSettleCommission 
	* (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
	/ (CASE WHEN cmceb.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
	0, 
	0, slcl.wDrinkGrp, 'N', '',
	'', '', NULL, NULL, NULL, NULL, 
	1, '', 'BE', 'Y', 'Y', '', 'N'
	
	FROM cteMthCommEB cmceb
	INNER JOIN cteRolltranDtl crtd
		ON crtd.wCompNo = cmceb.wCompNo
			AND crtd.wBPlayRefNo = cmceb.wRefNo
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = cmceb.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd
		ON ebptd.wBPlayTranRID = ebpt.RowID
		AND ebptd.wSeqNo = 1
	INNER JOIN #sLocCompList slcl
		ON crtd.wCompNo = slcl.wCompNo
			AND slcl.wCageCodeIn = crtd.wCageCodeIn
	LEFT JOIN cteInstantRolling cir
		ON crtd.wBPlayRefNo = cir.wRefNo
			AND cir.wCompNo = crtd.wCompNo
	LEFT JOIN #sCompCurrCode ccc
		ON ccc.wCompNo = crtd.wCompNo
	LEFT JOIN #sCurrList cu
		ON cu.wTableType = ''
			AND cu.wCurr = cmceb.wSettleCurrCode
			AND cu.wToCurr = ccc.wCurrCode
	WHERE (
			cmceb.wBPlayAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-03b'
		Print convert(varchar(30), getdate(),121);
	END
	
	---------------------------------------------
	-- 即出 好E投 有佔成數 (回即出卡戶口)
	---------------------------------------------
	;WITH cteTeb
	AS (
		SELECT e.wCompNo,
			e.wCageCodeIn,
			e.wSessionID,
			e.wYearMth,
			e.wAgentCodeIn,
			e.wSettleCurrCode,
			e.wCommRate,
			e.wSettleCommission,
			e.wSettleInstantTranNo
		FROM eTelebetTranSettle e
		WHERE e.wYearMth = @pYearMth
			AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
			AND ISNULL(e.wSettleInstantTranNo, '') <> ''
			AND e.wRollTypeCode IN ('C', 'MI')
			AND e.wSettleCommission <> 0
		),
	cteRolling
	AS (
		SELECT ertd.wAgentCodeIn,
			cb.wCompNo,
			cb.wCageCodeIn,
			ertdr.wRollTypeCode,
			SUM(ertdr.wRollRatio) AS wRolling,
			cb.wCommRate,
			ertd.wSettleInstantTranNo,
			ert.wChipCode,
			ert.wCurrCode,
			SUM(cb.wSettleCommission) AS wSettleCommission
		FROM cteTeb cb
		INNER JOIN dbo.eRollTran ert WITH (NOLOCK)
			ON cb.wSessionID = ert.wTelbSessionID
				AND ert.wCompNo = cb.wCompNo
		INNER JOIN dbo.eRollTranDtl ertd WITH (NOLOCK)
			ON ertd.wTranNo = ert.wTranNo
				AND ertd.wSettleInstantTranNo = cb.wSettleInstantTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = ertd.RowID
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
			AND ertd.wAgentCodeIn <> cb.wAgentCodeIn
			AND ertdr.wRollRatio <> 0
		GROUP BY ertd.wAgentCodeIn,
			cb.wCompNo,
			cb.wCageCodeIn,
			ertdr.wRollTypeCode,
			cb.wCommRate,
			ertd.wSettleInstantTranNo,
			ert.wChipCode,
			ert.wCurrCode
		)
	INSERT INTO #sCommListDtl (
		wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
		wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
		wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
		wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
		wRolling, 
		wComm, 
		wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
		wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
		wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
	)
	SELECT 
		cr.wCompNo, cr.wCageCodeIn, cr.wAgentCodeIn, cr.wAgentCodeIn, cr.wRollTypeCode,
		'', 'TEL', cr.wChipCode, cr.wCurrCode, '', '',
		CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
		CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
		cr.wCommRate, 0, cr.wRolling, cr.wSettleCommission, 0, 0,
		(cr.wRolling
		* (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),
		(cr.wSettleCommission 
		* (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN cr.wCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		0, 0, slcl.wDrinkGrp, 'N', '',
		'', '', NULL, NULL, NULL, NULL, 
		1, '', 'BE', 'Y', 'Y', '', 'N'
	FROM cteRolling cr
	INNER JOIN #sLocCompList slcl
		ON cr.wCompNo = slcl.wCompNo
			AND slcl.wCageCodeIn = cr.wCageCodeIn
	LEFT JOIN #sCompCurrCode ccc
		ON ccc.wCompNo = cr.wCompNo
	LEFT JOIN #sCurrList cu
		ON cu.wTableType = ''
			AND cu.wCurr = cr.wCurrCode
			AND cu.wToCurr = ccc.wCurrCode
	WHERE (cr.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')

	---------------------------------------------
	-- 好E投 有佔成數
	---------------------------------------------
	DECLARE @sChipCodeExchangeList TABLE (
		wLocationGrp VARCHAR(30),
		wChipCode varchar(10),
		wFinalChipCode VARCHAR(10)
	)
	INSERT INTO @sChipCodeExchangeList ( wLocationGrp , wChipCode , wFinalChipCode )
	VALUES  ( 'philip02', 'HKDCNYA', 'HKDCNYA' ),
			( 'philip02', 'HKDCNYB', 'HKDCNYB' ),
			( 'philip02', 'CNYA', 'HKDCNYA' ),
			( 'philip02', 'CNYB', 'HKDCNYB' ),
			( 'philip01', 'HKDCNYA', 'CNYA' ),
			( 'philip01', 'HKDCNYB', 'CNYB' ),
			( 'philip01', 'CNYA', 'CNYA' ),
			( 'philip01', 'CNYB', 'CNYB' )

	INSERT INTO #sCommListDtl (
		wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wRollTypeCode, 
		wTableType, wPlayType, wChipCode, wCurr, wCustType, wCurrCodeLocal, 
		wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
		wCommRate, wDrinkRate, wRollingOrg, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, 
		wRolling, 
		wComm, 
		wDrinkShare, wDrinkNonShare , wDrinkGrp, wIsBonus, wBonusType, 
		wCondition, wRollTranNo, wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, 
		wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
	)
	SELECT 
		etts.wCompNo, etts.wCageCodeIn, ett.wAgentCodeIn, ett.wAgentCodeIn, etts.wRollTypeCode,
		'', 'TEL', sccel.wFinalChipCode, etts.wSettleCurrCode, '', '',
		CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END,
		CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END, 
		etts.wCommRate, etts.wDrinkRate, etts.wRollingAmt, etts.wSettleCommission, 0, 0,
		(etts.wRollingAmt
		* (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),
		(etts.wSettleCommission 
		* (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) 
		/ (CASE WHEN etts.wSettleCurrCode!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)), 
		0, 0, slcl.wDrinkGrp, 'N', '',
		'', '', NULL, NULL, NULL, NULL, 
		1, '', 'BE', 'Y', 'Y', '', 'N'
	FROM dbo.eTelebetTranSettle etts
	INNER JOIN dbo.eTelebetTran ett
		ON ett.wSessionID = etts.wSessionID
	INNER JOIN dbo.mCompany slcl
		ON etts.wCompNo = slcl.wCompNo
	LEFT JOIN @sChipCodeExchangeList sccel
		ON sccel.wChipCode = ett.wChipCode
			AND sccel.wLocationGrp = slcl.wLocationGrp
	LEFT JOIN #sCompCurrCode ccc
		ON ccc.wCompNo = etts.wCompNo
	LEFT JOIN #sCurrList cu
		ON cu.wTableType = ''
			AND cu.wCurr = etts.wSettleCurrCode
			AND cu.wToCurr = ccc.wCurrCode
	WHERE etts.wSettleInstantTranNo = ''
		AND etts.wYearMth = @pYearMth
		AND (ett.wAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
		AND etts.wSettleCommission <> 0

	--SELECT * FROM #sCommListDtl GOTO SPReturn;

	---------------------------------------------------------------------------------
	-- Find Settle List which is settle at HKD
	---------------------------------------------------------------------------------
	Declare @sDeductRatio numeric(18,4) = 1;
	;With cteAgentList as (
		Select distinct wAgentCodeIn,wLocationGrp From #sCommListDtl scld
		INNER JOIN #sLocCompList lc ON scld.wCompNo = lc.wCompNo AND lc.wCageCodeIn = scld.wCageCodeIn
		union all
		Select distinct wAgentCodeIn,wLocationGrp From #sBFDrinkList 
		union all
		Select distinct wAgentCodeIn,wLocationGrp From #sExpSummaryList Where wType IN ('CUR_EXP','BF_EXP','BPOINT_EXP')
	)
	Insert into #sAgentSettleAtMacauList
		Select c.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
			From (Select distinct wAgentCodeIn,wLocationGrp From cteAgentList) c
			inner join
				(Select wLocationGrp,v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
				INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNo AND lc.wLocationGrp IN ('aust01', 'kor01')
					Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							And v.wType = 'I'
							And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
			Group by c.wAgentCodeIn, v.wSettleCurrCode,c.wLocationGrp
	--- Add Upper which have no transaction
	/*
	Insert into #sAgentSettleAtMacauList
		Select v.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
			From 
				(Select wLvlAgentCodeIn as wAgentCodeIn,wLocationGrp From mAgentLevel v
						inner Join #sAgentSettleAtMacauList sh on sh.wAgentCodeIn = v.wAgentCodeIn
					Where v.wAgentCodeIn != v.wLvlAgentCodeIn 
							--AND v.wLvlAgentCodeIn Not In (Select wAgentCodeIn From #sAgentSettleAtMacauList)
					Group by v.wLvlAgentCodeIn,wLocationGrp) c
				inner join
				(Select v.wAgentCodeIn, v.wSettleCurrCode,lc.wLocationGrp From eSettleItemSet v 
					INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNoMain AND lc.wLocationGrp !='mac01'
					Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							And v.wType = 'I' And v.wRollTypeCode = 'C'
							And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
			Group by c.wAgentCodeIn, v.wSettleCurrCode,v.wLocationGrp	
	*/
	--------

	;WITH cte
			 AS (SELECT ROW_NUMBER() OVER (PARTITION BY wLocationGrp, wAgentCodeIn, wSettleCurrCode 
                                       ORDER BY ( SELECT 0)) RN
				FROM   #sAgentSettleAtMacauList)
			DELETE FROM cte
			WHERE  RN > 1

	-- Level 1 AgentCodeIn
	Insert into #sAgentSettleAtMacauList
		Select wLocationGrp,wAgentCodeIn, 'HKD' From mAgent ma
		CROSS JOIN (SELECT wLocationGrp FROM #sLocCompList WHERE wLocationGrp != 'mac01' GROUP BY wLocationGrp) ctea
			Where wAgentLevel =1 And wType ='AGENT'
	--------
	-- CompanyCodeIn
	Insert into #sAgentSettleAtMacauList
		Select wLocationGrp,@sCompanyCodeIn, 'HKD'
		FROM 
			(SELECT wLocationGrp FROM #sLocCompList WHERE wLocationGrp != 'mac01' GROUP BY wLocationGrp) ctea
	
--Select * from #sAgentSettleAtMacauList;
--Select * from #sBFDrinkList ;goto spreturn;
	
--select getdate(), 10
--SELECT * FROM #sAgentSettleAtMacauList goto spreturn;

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-02f'
		Print convert(varchar(30), getdate(),121);
	END

	---------------------------------------------
	-- Update HKD Settle's FxRate
	---------------------------------------------
	-- Set wFxRateLocaltoHKD_Exp
	Update cd Set wFxRateLocalToHKD_Exp = isnull(cuExp.wFxRateDaily,1) / isnull(cuExp.wFxRateDivideDaily,1)
		From #sCommListDtl cd			
			LEFT JOIN #sCurrList cuExp ON cuExp.wCurr = cd.wCurrCodeLocal AND cuExp.wToCurr = 'HKD'

	-- ** 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
	Update cd Set wSettleCurrCode='HKD', 
					wFxRateCurrToHKD=(CASE WHEN wIsLocalCapital='Y' THEN isnull(cu.wFxRateDaily,1) ELSE isnull(cu.wFxRate, 1) END), 
					wFxRateDivideCurrToHKD=(CASE WHEN wIsLocalCapital='Y' THEN isnull(cu.wFxRateDivideDaily, 1) ELSE isnull(cu.wFxRateDivide, 1) END),
					wFxRateLocalToHKD_Exp = isnull(cuExp.wFxRateDaily,1) / isnull(cuExp.wFxRateDivideDaily,1)
		From #sCommListDtl cd
			LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo AND lc.wCageCodeIn = cd.wCageCodeIn
			Inner Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = cd.wAgentCodeIn  AND lc.wLocationGrp = s.wLocationGrp
			LEFT JOIN #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD' 
			LEFT JOIN #sCurrList cuExp ON cuExp.wCurr = cd.wCurrCodeLocal AND cuExp.wToCurr = 'HKD'

	-- Update wFxRateCurrToHKD using currenct Location FxRate if upper settle Currency is HKD but downline settle currency is local currency (for oversea)
	-- ** 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
	-- Problem: if not Local Cash, but settle CurrCode is not hkd, (use suncity rate [RMB to PHP], if upper is hkd and downline is settle at php, then to settle curr use 當日 rate ??)
	Update cd Set wCommDeductPriority=3, wFxRateCurrToHKD=isnull(cug.wGlobalPointFxRate, 1), wFxRateDivideCurrToHKD=1
		From #sCommListDtl cd
			LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo AND lc.wCageCodeIn = cd.wCageCodeIn
			Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = cd.wDnAgentCodeIn AND lc.wLocationGrp = s.wLocationGrp
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
			Left Join #sCurrList cug on cug.wCurr=ccc.wCurrCode And cug.wToCurr=cd.wSettleCurrCode
		Where cd.wSettleCurrCode='HKD' And s.wAgentCodeIn is null

	------------------------------------------------------
	-- All Currency != LocationCurr need to deduct first (and not dailyrate commission)
	-- 扣佣金Priority: 1 Commission (Other than @sLocationCurrCode) > 2 Commission (Is @sLocationCurrCode) > 3 commission (using DailyRate and 出糧 at Macau)
	Update cd Set wCommDeductPriority=2
			From #sCommListDtl cd
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
			Where cd.wCurr=ccc.wCurrCode And wCommDeductPriority!=3
	--SELECT @sMissCurrFxRate, '1'
	--SELECT * FROM #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0 return;
	
	-- Check if any Currcode fxrate Missing
	--For Testing THOMAS TOTOTOT
	UPDATE  #sCommListDtl SET wFxRateCurrToLocal = 1,wFxRateDivideCurrToLocal =1 Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0
	---

	SET @sMissCurrFxRate = isnull((Select top 1 wCurr from #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0), '')
	--SELECT @sMissCurrFxRate RETURN
	--SET @sMissCurrFxRate = ''
	IF @sMissCurrFxRate != '' BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'Missing Exchange Rate of Currency ' + @sMissCurrFxRate + ' TO ' + @sLocationCurrCode
		--RAISERROR (@pErrMessage, 11, 1)
		GOTO SPReturn;
	END
	
	IF (@pLocationGrp = '')
	BEGIN
		-- For Display only, later remove when review MthEnd SP 2017-09-15, By Mark
		IF ((SELECT COUNT(*) FROM eAgentCommDrinkDtl WHERE wAgentCodeIn = @pAgentCodeIn AND wYearMth = @sYear+@sMonth) > 0)
		BEGIN
			DELETE eAgentCommDrinkDtl
			WHERE wAgentCodeIn = @pAgentCodeIn AND wYearMth = @pYearMth
		END 
		INSERT INTO dbo.eAgentCommDrinkDtl (
			wCompNo,
			wCageCodeIn,
			wAgentCodeIn,
			wDnAgentCodeIn,
			wYearMth,
			wRollTypeCode,
			wTableType,
			wPlayType,
			wChipCode,
			wCurr,
			wCustType,
			wCurrCodeLocal,
			wFxRateCurrToLocal,
			wFxRateDivideCurrToLocal,
			wCommRate,
			wDrinkRate,
			wRollingOrg,
			wCommOrg,
			wDrinkShareOrg,
			wDrinkNonShareOrg,
			wRolling,
			wComm,
			wDrinkShare,
			wDrinkNonShare,
			wDrinkGrp,
			wIsBonus,
			wBonusType,
			wCondition,
			wRollTranNo,
			wSettleCurrCode,
			wFxRateCurrToHKD,
			wFxRateDivideCurrToHKD,			
			wCommDeductPriority,
			wIsLocalCapital,
			wShowType,
			wIsTelbRolling,
			wIsSCGunner,
			wPointSettleType
			)
		SELECT --wRID,
			cld.wCompNo,
			cld.wCageCodeIn,
			cld.wAgentCodeIn,
			cld.wDnAgentCodeIn,
			@pYearMth,
			cld.wRollTypeCode,
			cld.wTableType,
			cld.wPlayType,
			cld.wChipCode,
			cld.wCurr,
			cld.wCustType,
			cld.wCurrCodeLocal,
			cld.wFxRateCurrToLocal,
			cld.wFxRateDivideCurrToLocal,
			cld.wCommRate,
			cld.wDrinkRate,
			cld.wRollingOrg,
			cld.wCommOrg,
			cld.wDrinkShareOrg,
			cld.wDrinkNonShareOrg,
			cld.wRolling,
			cld.wComm,
			cld.wDrinkShare,
			cld.wDrinkNonShare,
			cld.wDrinkGrp,
			cld.wIsBonus, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
			cld.wBonusType, -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
			cld.wCondition, -- KEEP
			cld.wRollTranNo,
			cld.wSettleCurrCode,
			cld.wFxRateCurrToHKD,
			cld.wFxRateDivideCurrToHKD,
			cld.wCommDeductPriority,
			cld.wIsLocalCapital, -- for oversea
			cld.wShowType, 
			cld.wIsTelbRolling,
			cld.wIsSCGunner,
			cld.wPointSettleType
		FROM #sCommListDtl cld
		ORDER BY wBonusType

		/* For wcf call */
		select  wCompCName,
		   wAgentCode,
		   wAgentCode_Display,
		   wAgentCName,
		   wDnAgentCode,
		   wDnAgentCode_Display,
		   wDnAgentCName,
		   wCompNo,
		   wAgentCodeIn,
		   wDnAgentCodeIn,
		   wCurrCode,
		   wCurrCodeLocal,
		   wFxRateCurrToLocal,
		   wFxRateDivideCurrToLocal,
		   wC_RollOrg,
		   wC_Roll,
		   wC_Comm,
		   wC_Drink,
		   wS_RollOrg,
		   wS_Roll,
		   wS_Comm,
		   wS_Drink,
		   wI_RollOrg,
		   wI_Roll,
		   wI_Comm,
		   wI_Drink,
		   wCI_RollOrg,
		   wCI_Roll,
		   wCI_Comm,
		   wCI_Drink,
		   wMI_RollOrg,
		   wMI_Roll,
		   wMI_Comm,
		   wMI_Drink,
		   wBFDrink,
		   wBFExp,
		   wBFExpDeduct,
		   wPenaltyDeduct,
		   wPenalty,
		   wBFPenalty,
		   wCurTotComm,
		   wCurTotDrink,
		   wCurTotExp_Org,
		   wCurTotExp,
		   wCurTotExp_CardOrg,
		   wCurTotExp_Card,
		   wCurTotExpFxRate,
		   wCurTotDrinkRemain_Share,
		   wCurTotDrinkRemain_NonShare,
		   wDrinkRemain,
		   wDrinkToNextMonth,
		   wDrinkToCash,
		   wExpRemain,
		   wExpRemainFinal_Normal,
		   wExpRemainFinal_Card,
		   wCommission,
		   wCommissionCutoff,
		   wDrinkToCashRate,
		   wLocationGrp,
		   wGlobalPoint_InHKD,
		   wGlobalPointUse_InHKD,
		   wGlobalPointUse_InForeignCurr,
		   wGlobalPointFxRateToLocal,
		   wFxRateCurrToHKD,
		   wFxRateDivideCurrToHKD,
		   wCommissionCutoffHKD,
		   wTranType,
		   wShowType,
		   wPlayType,
		   wChipCode,
		   wCustType from @rtnEDMX

		GOTO SPReturn
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-03c'
		Print convert(varchar(30), getdate(),121);
	END

--select 1,* from #sCommListDtl order by wAgentCodeIn; goto spreturn;
-- select c.wDnAgentCodeIn, m.wAgentCode, m.wCName  from @CommListDtl c Left Join mAgent m on m.wAgentCodeIn=c.wDnAgentCodeIn
--		Where c.wAgentCodeIn is null Group by c.wDnAgentCodeIn, m.wAgentCode, m.wCName
-- return;
/********************/

	-- Commission List
	Insert into #sCommList
		Select (CASE WHEN r.wIsRewards='Y' THEN 1 ELSE 2 END) as wPriority,
				r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wCurrCodeLocal, 
				r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal,
				sum((CASE WHEN r.wBonusType != 'BONUS' THEN r.wRollingOrg ELSE 0 END)) as wRollingOrg,
				sum(r.wCommOrg) as wCommOrg,
				sum(r.wDrinkShareOrg) as wDrinkShareOrg,
				sum(r.wDrinkNonShareOrg) as wDrinkNonShareOrg,
				sum((CASE WHEN r.wBonusType != 'BONUS' THEN r.wRolling ELSE 0 END)) as wRolling,
				round(sum(r.wComm),4) AS wComm,
				ROUND(SUM(r.wDrinkShare),4) as wDrinkShare,
				round(sum(r.wDrinkNonShare),4) as wDrinkNonShare,
				0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 0 as wCommExternalExpSettle,
				0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
				0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
				0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
				r.wDrinkGrp, '' as wAllowToDeductCardExp, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, r.wFxRateLocalToHKD_Exp, r.wShowType,
				r.wCommDeductPriority, null as wDrinkDeductPriority,
				lc.wLocationGrp, (CASE WHEN r.wIsLocalCapital='Y' THEN 'D' ELSE 'M' END), 
				r.wIsTelbRolling,
				r.wIsSCGunner,
				r.wPointSettleType,
				r.wIsRewards
			From #sCommListDtl r
			INNER JOIN #sLocCompList lc ON lc.wCompNo = r.wCompNo AND lc.wCageCodeIn = r.wCageCodeIn
			--INNER JOIN dbo.mCompany mc ON r.wCompNo  = mc.wCompNo
			Where r.wAgentCodeIn is not null
			Group by r.wCompNo, r.wCageCodeIn, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wCurrCodeLocal, 
					 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, r.wFxRateLocalToHKD_Exp, wShowType, wCommDeductPriority,
					 lc.wLocationGrp, r.wIsLocalCapital, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType, r.wIsRewards
			Order by r.wCompNo, r.wCageCodeIn, r.wDrinkGrp, r.wAgentCodeIn, max(r.wRID)
--SELECT * FROM #sCommList
	--------------------------------------------------------------------------------------
	-- 負積分 (From #sCommList)
	Insert into #sExpSummaryList 
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Exp, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpGroup, wSettleRID, wDrinkGrp, wExpTypeDeductPriority,wLocationGrp)
		Select 1, 'NEGPOINT_EXP', e.wRID, e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, e.wCurrCodeLocal, e.wFxRateLocalToHKD_Exp, 
				(e.wDrinkShareOrg) * -1 as wExpShare_Org, (e.wDrinkNonShare - isnull(e.wDrinkNonShareSettle,0)) * -1 as wExpNonShare_Org,
				(e.wDrinkShare - isnull(e.wDrinkShareSettle,0)) * -1 as wExpShare, (e.wDrinkNonShare - isnull(e.wDrinkNonShareSettle,0)) * -1 as wExpNonShare, 
				0 as wExpShareSettle, 0 as wExpNonShareSettle, 
				'' as wExpGroup, 0 as wSettleRID,  e.wDrinkGrp as wDrinkGrp, null as wExpTypeDeductPriority, lc.wLocationGrp
		From #sCommList e
		INNER JOIN #sLocCompList lc on lc.wCompNo= e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn 
		Where (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle)< 0

	--------------------------------------------------------------------------------------
	-- B分消費 (From eBPlayTranSettle)
	;WITH ctcBPointExpList AS (
		SELECT ebpts.wCompNo,
			ertd.wCageCodeIn,
			ebpts.wBPlayAgentCodeIn,
			ebpts.wSettleCurrCode,
			SUM(ebpts.wSettleDrink) AS wSettleDrink
		FROM dbo.eBPlayTranSettle ebpts 
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.RowID = ebpts.wRollTranDtlRID
		WHERE ebpts.wType = 'POINTPAY'
			AND ebpts.wRollTranYearMth = @pYearMth
			AND (
					@pAgentCodeIn = ''
					OR ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
					)
			AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
			AND ebpts.wSettleDrink <> 0
		GROUP BY ebpts.wCompNo,
			ertd.wCageCodeIn,
			ebpts.wBPlayAgentCodeIn,
			ebpts.wSettleCurrCode
	)
	Insert into #sExpSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wCurrCode, 
			 wFxRateLocalToHKD_Exp, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpShareRemain, wExpNonShareRemain, 
			 wExpShareRemain_Final, wExpNonShareRemain_Final, wDrinkGrp, wExpGroup, wSubCard, wFreeExp, 
			 wFxRateRMB, wFxRateHKD, wSettleCurrCode, wExpTypeDeductPriority,wLocationGrp)
	SELECT 4, 'BPOINT_EXP', 0, ebpts.wCompNo, ebpts.wCageCodeIn, ebpts.wBPlayAgentCodeIn, a.wAgentCode, ebpts.wSettleCurrCode,
		isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1) AS wFxRateLocalToHKD_Exp,
		round((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(ebpts.wSettleDrink, 0) ELSE 0 END), 2) AS wExpShare_Org,
		round((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(ebpts.wSettleDrink, 0) ELSE 0 END), 2) AS wExpNonShare_Org,
		round((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(ebpts.wSettleDrink, 0) ELSE 0 END), 2) AS wExpShare,
		round((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(ebpts.wSettleDrink, 0) ELSE 0 END), 2) AS wExpNonShare,
		0 AS wExpShareSettle, 0 AS wExpNonShareSettle, 0 AS wExpShareRemain, 0 AS wExpNonShareRemain,
		0 AS wExpShareRemain_Final, 0 AS wExpNonShareRemain_Final, lc.wDrinkGrp, '' AS wExpGroup, 'N' AS wSubCard, 'N' AS wFreeExp,
		1, 1, NULL AS wSettleCurrCode, NULL AS wExpTypeDeductPriority, lc.wLocationGrp
	FROM ctcBPointExpList ebpts
	INNER JOIN #sLocCompList lc
		ON lc.wCompNo = ebpts.wCompNo
			AND lc.wCageCodeIn = ebpts.wCageCodeIn
	INNER JOIN mAgent a
		ON a.wAgentCodeIn = ebpts.wBPlayAgentCodeIn
	INNER JOIN #sCurrList cl
		ON ebpts.wSettleCurrCode = cl.wCurr
			AND wToCurr = 'HKD'

--SELECT * from #sCommListDtl;
--select * from #sCommList where wDrinkShare <0 or wDrinkNonShare<0 order by wAgentCodeIn
--SELECT * from #sCommList;
--GOTO spreturn;	
/********************/
--SELECT * FROM #sCommListDtl RETURN

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-01-Start'
		Print convert(varchar(30), getdate(),121);
	END

	--------------------------------------------------------------------------------------
	/***************************************************
	step 01  -> 積分表	-Get All Points (贈送積分, Free Expense, 前累積分, 當月積分)
						-Set IsDrinktoCash to 'N' when 月息積分 or In CompExcludeDrinkToCash List
				** 扣積分Priority: 贈送積分> 過期積分 (前累+本月) > Free Expense> 前累積分> 當月積分> Global 馬尼拉,澳門積分
				** 扣消費Priority: 負積分> 累欠費(前欠消費+本月消費) > 累欠卡消費(前欠卡消費+本月卡消費)
				** 贈送積分 & Global (馬尼拉,澳門)積分互扣1:1, 其他地方8拆使用
				** 贈送積分(澳門), 月息積分(澳門), 澳洲積分, 韓國積分(其實韓國係無積分)=> 無折現
	****************************************************/
	-- Get 贈送積分 (暫時只有澳門有)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Point_OrgTran, wYearMth, wExpirePeriod, wDrinkMix_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkMix, wDrinkShare, wDrinkNonShare, wDrinkMixSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wIsDrinkToCash, wSettleRID, wAllowToDeductCardExp, wDrinkCurr, wLocationGrp)
		Select 1 as wPriority, 'BONUS_POINT', bp.RowID as wRecordRID, bp.wCompNo as wCompNo, '',
				bp.wAgentCodeIn, lc.wCurrCode as wCurrCode, 
				null as wFxRateLocalToHKD_Point_OrgTran, bp.wYearMth, @sYear+@sMonth as wExpirePeriod,
				bp.wPoints as wDrinkMix_Org, 0 as wDrinkShare_Org, 0 as wDrinkNonShare_Org,
				bp.wPoints as wDrinkMix, 
				0 as wDrinkShare, 0 as wDrinkNonShare,
				0 as wDrinkMixSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, 0 as wDrinkToCashRate, null as wDrinkGrp, 'N' as wIsDrinkToCash, 0 as wSettleRID, 
				'' as wAllowToDeductCardExp, lc.wCurrCode as wDrinkCurr, 
				(CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END)
			From eBonusPoints bp
				inner Join (Select * from mCompany Where (CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END) In
								(Select wLocationGrp From #sLocationGrpPriorityList Where wHaveBonusPoint='Y')
							) lc on lc.wCompNo = bp.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = bp.wAgentCodeIn				
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)	
				LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = bp.wCompNo
				Left Join #sCurrList cu on cu.wCurr=lc.wCurrCode And cu.wToCurr='HKD'
			WHERE  bp.wYearMth >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or bp.wAgentCodeIn=@pAgentCodeIn)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				AND eal.wAgentCodeIn IS NULL
			
	-- Get Free Expense (Get from #sExpSummaryList)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Point_OrgTran, wYearMth, wExpirePeriod, 
			 wDrinkMix_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkMix, wDrinkShare, wDrinkNonShare, wDrinkMixSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wIsDrinkToCash, wSettleRID, wAllowToDeductCardExp, wDrinkCurr, wLocationGrp)
		Select 2 as wPriority, 'FREE_POINT', e.wRID as wRecordRID, e.wCompNo as wCompNo, e.wCageCodeIn AS wCageCodeIn,
				e.wAgentCodeIn, lc.wCurr as wCurrCode, 
				isnull(wFxRateHKD, 1) as wFxRateLocalToHKD_Point_OrgTran, NULL AS wYearMth, null as wExpirePeriod,
				0 as wDrinkMix_Org, wExpShare_Org * -1 as wDrinkShare_Org, wExpNonShare_Org * -1 as wDrinkNonShare_Org,
				0 as wDrinkMix, wExpShare * -1 as wDrinkShare, wExpNonShare * -1 as wDrinkNonShare,
				0 as wDrinkMixSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, 0 as wDrinkToCashRate, lc.wDrinkGrp as wDrinkGrp, 'N' as wIsDrinkToCash, 0 as wSettleRID, 
				'' as wAllowToDeductCardExp, lc.wCurr as wDrinkCurr, e.wLocationGrp
			From #sExpSummaryList e
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn				
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)	
				LEFT JOIN #sExcludeAgentLst eal ON a.wAgentCodeIn = eal.wAgentCodeIn
				Left Join #sCurrList cu on cu.wCurr=lc.wCurr And cu.wToCurr='HKD'
			WHERE e.wType='CUR_EXP' And e.wFreeExp = 'Y'
				AND eal.wAgentCodeIn IS NULL

	-- 前累積分 or 月息積分 (Get From #sBFDrinkList, MTHINT_POINT or BF_TELB_POINT or BF_POINT)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Point_OrgTran, wYearMth, wExpirePeriod, 
			wDrinkMix_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkMix, wDrinkShare, wDrinkNonShare, wDrinkMixSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wIsDrinkToCash, wSettleRID, wAllowToDeductCardExp, wDrinkCurr, wLocationGrp)
		Select (CASE WHEN b.wType='MTHINT_POINT' THEN 4 
					 WHEN b.wType='BF_TELB_POINT' THEN 3 
					 ELSE 6 END) as wPriority, b.wType as wType, 
				b.wRID, b.wCompNo as wCompNo, b.wCageCodeIn AS wCageCodeIn, b.wAgentCodeIn, b.wCurrCode, 
				b.wFxRate as wFxRateLocalToHKD_Point_OrgTran, b.wYearMth, b.wExpirePeriod, 
				0 AS wDrinkMix_Org, b.wBFDrinkShare_Org as wDrinkShare_Org, b.wBFDrinkNonShare_Org as wDrinkNonShare_Org,
				0 as wDrinkMix, b.wBFDrinkShare as wDrinkShare, b.wBFDrinkNonShare as wDrinkNonShare, 
				0 as wDrinkMixSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, 0 as wDrinkToCashRate, b.wDrinkGrp, 'Y' as wIsDrinkToCash, 0 as wSettleRID, 
				'' as wAllowToDeductCardExp, b.wDrinkCurr as wDrinkCurr, b.wLocationGrp
			From #sBFDrinkList b			
			Left Join #sCurrList cu on cu.wCurr=b.wCurrCode And cu.wToCurr='HKD'

	-- 當月積分 (CURRENT_POINT, CUR_TELB_POINT)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRateLocalToHKD_Point_OrgTran, wYearMth, wExpirePeriod, wDrinkMix_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkMix, wDrinkShare, wDrinkNonShare, wDrinkMixSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wIsDrinkToCash, wSettleRID, wAllowToDeductCardExp, wDrinkCurr, wLocationGrp)
		SELECT (CASE WHEN b.wIsTelbRolling ='Y' THEN 5 ELSE 7 END) as wPriority, (CASE WHEN b.wIsTelbRolling = 'Y' THEN 'CUR_TELB_POINT' ELSE 'CURRENT_POINT' END), 
				b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, b.wCurr, b.wFxRateCurrToHKD as wFxRateLocalToHKD_Point_OrgTran, 
				@pYearMth AS wYearMth, (CASE WHEN b.wDrinkGrp = 0 THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod,
				0 as wDrinkMix_Org, b.wDrinkShareOrg as wDrinkShare_Org, b.wDrinkNonShareOrg as wDrinkNonShare_Org,
				0 as wDrinkMix, b.wDrinkShareOrg AS wDrinkShare, b.wDrinkNonShareOrg AS wDrinkNonShare, 0 as wDrinkMixSettle, b.wDrinkShareSettle, b.wDrinkNonShareSettle,
				(CASE WHEN b.wDrinkGrp = 0 THEN wDrinkToCash ELSE 0 END) as wDrinkShareToCash,
				(CASE WHEN b.wDrinkGrp = 1 THEN wDrinkToCash ELSE 0 END) as wDrinkNonShareToCash,
				0 as wDrinkToCashRate,
				b.wDrinkGrp, 'Y' as wIsDrinkToCash, null as wSettleRID, b.wAllowToDeductCardExp, b.wCurrCodeLocal, wLocationGrp
			From #sCommList b			
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0,1)>0			

	-- Set IsDrinktoCash to 'N' when 月息積分 or In CompExcludeDrinkToCash List
	UPDATE p
	SET wIsDrinkToCash = 'N'
	FROM #sPointSummaryList p
	--Left Join 
	--	(select wPointID From eMonthlyInterest Group by wPointID) mi on mi.wPointID=p.wRecordRID And p.wType='BF_POINT'
	LEFT JOIN #sCompExcludeDrinkToCash edc
		ON edc.wCompNo = p.wCompNo AND edc.wCageCodeIn = p.wCageCodeIn
	WHERE p.wType = 'MTHINT_POINT'
		OR p.wType = 'BF_TELB_POINT'
		OR (
			p.wType IN ('BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
			AND edc.wCompNo IS NOT NULL
			)

	-- Set Local Curr to HKD Rate
	Update p Set wFxRateLocalToHKD_Point = isnull(cu.wFxRateDaily,1) / isnull(cu.wFxRateDivideDaily,1), 
				 wFxRateLocalToHKD_Point_OrgTran = (CASE WHEN p.wType='BONUS_POINT' THEN isnull(cu.wFxRateDaily,1) / isnull(cu.wFxRateDivideDaily,1) ELSE wFxRateLocalToHKD_Point_OrgTran END)
		From #sPointSummaryList p
			Left Join #sCurrList cu on cu.wCurr=p.wCurrCode And cu.wToCurr='HKD'

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-01-END'
		Print convert(varchar(30), getdate(),121);
	END
/*	
	Select * from #sExpSummaryList order by wagentcodein, wtype; 
	Select * from #sPointSummaryList order by wagentcodein, wtype; goto spreturn;
*/
/********************/	
--select getdate(), 11;

	--------------------------------------------------------------------------------------
	/***************************************************
	step 02  -> Add Record which have (BF Drink, Current Exp, Bonus Points) but no Rolling
				Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
			    Update 'Allow to Use' base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) For Card Expense
	****************************************************/
	---------------------------------------------------------------------------------
	-- Add Record which have (BF Drink, Current Exp, B Point Exp, Bonus Points) but no Rolling
	Insert into #sCommList
		Select 2, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType,'' AS wTableType,'' AS wChipCode, ccc.wCurrCode as wCurrCode, '' as wCustType,
			ccc.wCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, 
			0 as wRollingOrg, 0 as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
			0 as wRolling, 0 as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare,
			0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 0 as wCommExternalExpSettle,
			0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
			0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
			0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
			0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
			0 as wDrinkGrp, '' as wAllowToDeductCardExp, 
			(CASE WHEN s.wAgentCodeIn is not null THEN 'HKD' ELSE null END) as wSettleCurrCode,
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRate ELSE null END) as wFxRateCurrToHKD, 
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRateDivide ELSE null END) as wFxRateDivideCurrToHKD, 
			(CASE WHEN s.wAgentCodeIn is not null THEN isnull(cu.wFxRateDaily,1) / isnull(cu.wFxRateDivideDaily,1) ELSE null END) as wFxRateDivideCurrToHKD_Exp,
			'' as wShowType,
			1 as wCommDeductPriority, null as wDrinkDeductPriority,b.wLocationGrp,'M' AS wFxRateType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, 'N' AS wIsRewards
		From 
			(Select distinct wLocationGrp,wCompNo, wCageCodeIn, wAgentCodeIn From #sBFDrinkList
				union
				Select distinct wLocationGrp,wCompNo, wCageCodeIn, wAgentCodeIn From #sExpSummaryList Where wType IN ('CUR_EXP','BPOINT_EXP')
				union
				Select distinct wLocationGrp,wCompNo, wCageCodeIn, wAgentCodeIn From #sPointSummaryList Where wType='BONUS_POINT'
			) as b
			Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = b.wAgentCodeIn AND s.wLocationGrp = b.wLocationGrp
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = b.wCompNo
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'
			Left Join #sCommList r on r.wAgentCodeIn=b.wAgentCodeIn AND r.wLocationGrp = b.wLocationGrp
		Where r.wAgentCodeIn is null
		Order by b.wCompNo, b.wAgentCodeIn
--Select * from #sCommList;return;
--select getdate(), 12
	---------------------------------------------------------------------------------
	-- Add Record which have (BF_EXP) but no Rolling and Run from 查數易
	IF (@pAgentCodeIn <> '') 
	BEGIN
		INSERT into #sCommList
		Select 2, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType,'' AS wTableType,'' AS wChipCode, ccc.wCurrCode as wCurrCode, '' as wCustType,
			ccc.wCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, 
			0 as wRollingOrg, 0 as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
			0 as wRolling, 0 as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare,
			0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 0 as wCommExternalExpSettle,
			0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
			0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
			0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
			0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
			0 as wDrinkGrp, '' as wAllowToDeductCardExp, 
			(CASE WHEN s.wAgentCodeIn is not null THEN 'HKD' ELSE null END) as wSettleCurrCode,
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRate ELSE null END) as wFxRateCurrToHKD, 
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRateDivide ELSE null END) as wFxRateDivideCurrToHKD, 
			(CASE WHEN s.wAgentCodeIn is not null THEN isnull(cu.wFxRateDaily,1) / isnull(cu.wFxRateDivideDaily,1) ELSE null END) as wFxRateDivideCurrToHKD_Exp,
			'' as wShowType,
			1 as wCommDeductPriority, null as wDrinkDeductPriority,b.wLocationGrp,'M' AS wFxRateType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, 'N' AS wIsRewards
		From #sExpSummaryList b
			Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = b.wAgentCodeIn AND s.wLocationGrp = b.wLocationGrp
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = b.wCompNo
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'
			Left Join #sCommList r on r.wAgentCodeIn=b.wAgentCodeIn AND r.wLocationGrp = b.wLocationGrp
		Where b.wType = 'BF_EXP'
			AND r.wAgentCodeIn is NULL
		ORDER by b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn
	END
	---------------------------------------------------------------------------------
	/*
		1. Current Drink to Next Month (base on Drink Period Setting)
		2. if have free expense then change to drink
	*/
	--- Get Drink Period Setting
	Insert into #sSettleSet
		Select s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, max(s.wDrinkPeriod), max(s.wDrinkStatus)
			From #sCommList c 
				inner join eSettleItemSet s on s.wCompNo=c.wCompNo AND s.wCageCodeIn = c.wCageCodeIn And s.wAgentCodeIn=c.wAgentCodeIn
			Where s.wRollTypeCode ='C' And s.wType='I' And s.wDrinkStatus ='C'
				And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
			Group by s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn
		Union All
		Select s.wCompNo, s.wCageCodeIn, '', max(wDrinkPeriod), 'O' 
			From eSettleItemSet s
				inner join #sLocCompList lc on lc.wCompNo= s.wCompNo AND lc.wCageCodeIn = s.wCageCodeIn
			Where s.wRollTypeCode ='C' And s.wType='D'
				And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
				And wLineGrp=@pLineGrp					
			Group by s.wCompNo, s.wCageCodeIn

	---	Apply Individual Setting (for free Expense, Current Drink)
	Update p Set wExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
		From #sPointSummaryList p
			inner join #sSettleSet s on s.wCompNo = p.wCompNo AND s.wCageCodeIn = p.wCageCodeIn And p.wAgentCodeIn = s.wAgentCodeIn
		Where s.wAgentCodeIn !='' And p.wType In ('FREE_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')

	---	Apply Default Setting which have no individual Setting (for free Expense, Current Drink)
	Update p Set wExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112) 
		From #sPointSummaryList p
			inner join #sSettleSet s on s.wCompNo = p.wCompNo AND s.wCageCodeIn = p.wCageCodeIn
		Where s.wAgentCodeIn ='' And isnull(p.wExpirePeriod,'')='' And p.wType In ('FREE_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')	

	---------------------------------------------------------------------------------	
	--- Update Allow to Use base on Settlement Other Setting 
	--  (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth, but current Expire can deduct) 
	Update p Set wAllowToDeductCardExp = 'Y' From #sPointSummaryList p
	Update p Set wAllowToDeductCardExp = (CASE WHEN isnull(ss.wValue,0) = 0 Or (isnull(ss.wValue,0) = 1 And p.wExpirePeriod = @pYearMth) THEN 'Y' ELSE 'N' END)
		From #sPointSummaryList p Left Join #sSpecialSetting ss on ss.wAgentCodeIn=p.wAgentCodeIn And ss.wSetCode='DK_NoDeCardExp'

	--- Change philip01 LocationGrp to philip02
	UPDATE #sExpSummaryList SET wLocationGrp = 'philip02' WHERE wLocationGrp  = 'philip01'
	UPDATE #sPointSummaryList SET wLocationGrp = 'philip02' WHERE wLocationGrp  = 'philip01'
	UPDATE #sBFDrinkList SET wLocationGrp = 'philip02' WHERE wLocationGrp  = 'philip01'

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-02-END'
		Print convert(varchar(30), getdate(),121);
	END	
/*	
	Select * from #sSettleSet;
	select * from #sPointSummaryList where wAllowToDeductCardExp='N';
	Select * from #sPointSummaryList Where isnull(wExpirePeriod,'')=''; goto SPReturn;
*/
--select getdate(), 13;

	--------------------------------------------------------------------------------------	
	/***************************************************
	Step 03 -> negative Card Expense Clear positive card Expense 
			   (no need to round point)
	****************************************************/
	-- Process negative Card Expense Clear positive card Expense
	Declare @sGExpRid bigint, @sGExpCompNo int, @sGExpAgentCodeIn varchar(14), @sGExpShare NUMERIC(18,4), @sGExpNonShare NUMERIC(18,4)
	Declare @sExpRid bigint, @sExpCompNo int, @sExpAgentCodeIn varchar(14), @sExpShare NUMERIC(18,4), @sExpShare_Org NUMERIC(18, 4),@sExpFxRate NUMERIC(12,6),@sRateType CHAR(1)
	Declare @sExpNonShare NUMERIC(18,4), @sExpNonShare_Org NUMERIC(18, 4),@sExpDrinkGrp int, @sExpCurrCode VARCHAR(3),@sExpGroup VARCHAR(10), @sIsRewards VARCHAR(1)
	--, @sExpFxRateToHKD NUMERIC(12,6)
	Declare @sExpLocationGrp VARCHAR(15), @sExpTypeDeductPriority smallint, @sExpType varchar(20)
	Declare @sGExpShareRemain NUMERIC(18,4), @sGExpNonShareRemain NUMERIC(18,4), @sGExpDrinkGrp INT,@sGExpLocationGrp VARCHAR(15)
	---
	
		;WITH cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp ,wLocationGrp
				From #sExpSummaryList esl
			Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp, wLocationGrp
		)		
		INSERT INTO #sLoopPointComm(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp, wPointShare, wPointNonShare)
		SELECT ROW_NUMBER() OVER(ORDER BY wRid),b.wRID, b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp , (b.wExpShare - b.wExpShareSettle), 
				(b.wExpNonShare - b.wExpNonShareSettle)
			From #sExpSummaryList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp AND b.wLocationGrp = e.wLocationGrp
			Where b.wType='CUR_EXP' And b.wFreeExp='N' And wExpGroup = 'UO' And (b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle)<0
		
	SELECT @sLoopPointCommCount =  COUNT(*) FROM #sLoopPointComm
	SET @sLoopPointCommStart = 1
	SET @sLoopExpDtlCount = 0
	SET @sLoopExpDtlStart = 1
	WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
	BEGIN
		SELECT @sGExpRid = wRID,  @sGExpAgentCodeIn = wAgentCodeIn, 
				@sGExpShare = wPointShare, @sGExpNonShare = wPointNonShare, @sGExpDrinkGrp = wDrinkGrp ,@sGExpLocationGrp = wLocationGrp FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart

		Set @sGExpShareRemain = @sGExpShare * -1;
		Set @sGExpNonShareRemain = @sGExpNonShare * -1;
		-----
		TRUNCATE TABLE #sLoopExpDtl
		INSERT INTO #sLoopExpDtl(wRowID ,wRID,wExpShare ,wExpNonShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wRid), wRID, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpSummaryList e
				Where e.wAgentCodeIn = @sGExpAgentCodeIn And e.wDrinkGrp = @sGExpDrinkGrp 
					  And e.wType='CUR_EXP' And e.wFreeExp='N' And e.wExpGroup = 'UO'
					  AND wLocationGrp  = @sGExpLocationGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 		
		-----
		SET @sLoopExpDtlStart = 1
		SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
		WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
		BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wExpNonShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
			IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;
			IF (@sGExpShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpShareRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpShareRemain END);	
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;					
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct * -1) Where wRID = @sGExpRid;
				--select 1, @sDrinkNormalDeduct, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
				SET @sGExpShareRemain = @sGExpShareRemain - @sDrinkNormalDeduct;
			END
			---
			IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpNonShareRemain END);
				Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct * -1) Where wRID = @sGExpRid;
				--Select 2, @sDrinkNormalDeduct, @sGExpCompNo
				SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sDrinkNormalDeduct;
			END
			
			SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
		END;
		SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;

	END;

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-03-END'
		Print convert(varchar(30), getdate(),121);
	END	

--Select * from #sExpSummaryList where wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0) Order by wAgentCodeIn; goto SPReturn;
/********************/
--select getdate(), 14;

	--------------------------------------------------------------------------------------
	/***************************************************
	Step 04 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
			   (no need to round point)
	****************************************************/
	-- Process Free Expense (送Expense)	(Settle use negative value)
	-- use negative deduct ExpGroup='' (deduct 飛房)
	---
	TRUNCATE TABLE #sLoopExpDtl
	TRUNCATE TABLE #sLoopPointComm
	SET @sLoopPointCommCount = 0
	SET @sLoopPointCommStart = 1
	SET @sLoopExpDtlCount = 0
	SET @sLoopExpDtlStart = 1
	
	-------	
		;WITH cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp, wLocationGrp
				From #sExpSummaryList 
			Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp,wLocationGrp
		)		
		INSERT INTO #sLoopPointComm(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wPointShare,wPointNonShare)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wPriority, b.wExpirePeriod),b.wRID, b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp , (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp AND b.wLocationGrp  = e.wLocationGrp
			Where b.wType = 'FREE_POINT' And (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle) > 0
			Order by b.wPriority, b.wExpirePeriod
	
	SELECT @sLoopPointCommCount =  COUNT(*) FROM #sLoopPointComm
	SET @sLoopPointCommStart = 1
	WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
	BEGIN
		SELECT	@sGExpRid = wRID,  @sGExpAgentCodeIn = wAgentCodeIn, @sGExpShare = wPointShare, @sGExpNonShare = wPointNonShare, 
				@sGExpDrinkGrp = wDrinkGrp ,@sGExpLocationGrp = wLocationGrp FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
		Set @sGExpShareRemain = @sGExpShare;
		Set @sGExpNonShareRemain = @sGExpNonShare;
		-----	
		TRUNCATE TABLE #sLoopExpDtl
		INSERT INTO #sLoopExpDtl(wRowID ,wRID,wExpShare ,wExpNonShare,wDrinkGrp)
		SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wExpShare - wExpShareSettle), 
				(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
			From #sExpSummaryList e
			Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
				AND wLocationGrp  = @sGExpLocationGrp
					And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		-----				
		SET @sLoopExpDtlStart = 1
		SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
		WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
		BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wExpNonShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
			IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;
			IF (@sGExpShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpShareRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpShareRemain END);
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;					
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sGExpRid;
				--select 1, @sDrinkNormalDeduct, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
				SET @sGExpShareRemain = @sGExpShareRemain - @sDrinkNormalDeduct;
			END
			---
			IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpNonShareRemain END);
				Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sGExpRid;
				--Select 2, @sDrinkNormalDeduct, @sGExpCompNo
				SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sDrinkNormalDeduct;
			END		
			SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
		END;
		
		SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
	END;

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-04-END'
		Print convert(varchar(30), getdate(),121);
	END	
	
/*
Select * from #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0)  Order by wAgentCodeIn;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkMixSettle <>0 ;-- goto SPReturn;
********************/
--select getdate(), 15;
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-05-Start' --34s
		Print convert(varchar(30), getdate(),121);
	END
	--------------------------------------------------------------------------------------
	/***************************************************
	step 05  -> SET Expense DeductPriority (通用消費>永利消費)	 				
	****************************************************/
	-- Process Point Deduct
	Declare @sPointRid bigint, @sPointCompNo int, @sPointAgentCodeIn varchar(18), @sPointMix NUMERIC(18,4), @sPointShare NUMERIC(18,4), @sPointNonShare NUMERIC(18,4)	
	Declare @sPointMixRemain NUMERIC(18,4), @sPointShareRemain NUMERIC(18,4), @sPointNonShareRemain NUMERIC(18,4), @sPointDrinkGrp INT,@sPointLocationGrp VARCHAR(15)
	DeClare @sPointCurrCode VARCHAR(3), 
	@sPointType VARCHAR(20)
	--@sPointFxRateToHKD NUMERIC(12,6), 
	--,@sPointRound INT
	Declare @sCardExp_PointRatio NUMERIC(18,4), @sCardExp_ExpRatio NUMERIC(18,4), @sExpFinalRate NUMERIC(12,6)
	,@sPointFinalRatio NUMERIC(18,12)
	, @sDeduct_ExpCompareCount INT
	
	-----------------------------------------------------------------
	-- SET Point And Expense Type DeductPriority (通用消費>永利消費)
	UPDATE b
	SET wExpTypeDeductPriority = (
			CASE WHEN b.wExpGroup != 'UO'
					AND b.wExpShare <> 0 THEN 1 WHEN b.wExpGroup != 'UO'
					AND b.wExpNonShare <> 0 THEN 2 WHEN b.wExpGroup = 'UO' THEN 3 ELSE 99 END
			)
	FROM #sExpSummaryList b

	-----
	UPDATE p
	SET wPointTypeDeductPriority = (CASE WHEN p.wDrinkShare <> 0 THEN 1 WHEN p.wDrinkNonShare <> 0 THEN 2 ELSE 99 END)
	FROM #sPointSummaryList p
	
	-----
	--------------------------------------------------------------------------------------
	/***************************************************
	step 05A1 -> Create #sDeduct_ExpCompareList (Local)
			  -> 贈送積分 - 消費#1
				 (base on wDrinkDeductPriority) 		 				
	****************************************************/
	UPDATE gp
	SET wSrcSeqId = NULL
	FROM #sLocationGrpPriorityList gp

	UPDATE gp
	SET wSrcSeqId = gp2.wSrcSeqId
	FROM #sLocationGrpPriorityList gp
	INNER JOIN (
		SELECT (
				ROW_NUMBER() OVER (
					ORDER BY gp.wComboSetNo,
						gp.wComboType,
						gp.wLocPointDeductPriority,
						gp.wDeLocPointDeductPriority
					)
				) AS wSrcSeqId,
			wRowId
		FROM #sLocationGrpPriorityList gp
		WHERE wComboType IN ('LC')
		) AS gp2
		ON gp2.wRowId = gp.wRowId

	--select * from #sLocationGrpPriorityList
	---
	SELECT @sLoopComboCount = COUNT(*) FROM #sLocationGrpPriorityList WHERE wComboType IN ('LC')

	SET @sLoopComboStart = 1

	WHILE (@sLoopComboStart <= @sLoopComboCount)
	BEGIN
		SELECT @sLoopComboType = wComboType,
			@sLoopIsGlobalDeduct = wIsGlobalDeduct,
			@sLoopComboLocationGrp = wLocationGrp,
			@sLoopComboDecLocationGrp = wDeductLocationGrp,
			@sLoopComboPointDeductRatio = wDeLocBonusPointDeductRatio
		FROM #sLocationGrpPriorityList
		WHERE wSrcSeqId = @sLoopComboStart
				
		BEGIN /* Step 05A1 Point 1 - 贈送積分扣(負積分 + 前欠消費(包括前卡消費) + 本月消費) */
			TRUNCATE TABLE #sDeduct_ExpCompareList
			;WITH ctePoint
			AS (
				SELECT b.wAgentCodeIn,
					b.wLocationGrp,
					sum((b.wDrinkMix - b.wDrinkMixSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
				FROM #sPointSummaryList b
				LEFT JOIN #sCurrList cl
					ON b.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
				WHERE wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
				GROUP BY b.wAgentCodeIn,
					b.wLocationGrp
				),
			cteExp
			AS (
				SELECT e.wAgentCodeIn,
					e.wLocationGrp,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
					SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
				FROM #sExpSummaryList e
				INNER JOIN (
					SELECT wAgentCodeIn
					FROM ctePoint
					GROUP BY wAgentCodeIn
					) p
					ON p.wAgentCodeIn = e.wAgentCodeIn
				WHERE e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wExpGroup <> 'UO'
				GROUP BY e.wAgentCodeIn,
					e.wLocationGrp
				)
			INSERT INTO #sDeduct_ExpCompareList (
				wAgentCodeIn,
				wLocationGrp,
				wMixPointHKD,
				wTotalPointHKD,
				wShareExpHKD,
				wNonShareExpHKD,
				wTotalExpHKD,
				wCardExpHKD,
				wTotalCardExpHKD,
				wDeductCardExpRatio,
				wMixPointHKD_OS
				)
			SELECT p.wAgentCodeIn,
				p.wLocationGrp,
				p.wMixPointHKD,
				p.wMixPointHKD AS wTotalPointHKD,
				e.wShareExpHKD,
				e.wNonShareExpHKD,
				(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
				wCardExp AS wCardExpHKD,
				wCardExp AS wTotalCardExpHKD,
				0 AS wDeductCardExpRatio,
				(CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD ELSE 0 END) AS wMixPointHKD_OS
			FROM ctePoint p
			INNER JOIN cteExp e
				ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp

			/*
			-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
			UPDATE p
			SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
				wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
			FROM #sDeduct_ExpCompareList p

			---
			UPDATE p
			SET wDeductPointRatio = @sDeductCardExpRatio,
				wDeductCardExpRatio = 1
			FROM #sDeduct_ExpCompareList p
			WHERE p.wDeductPointRatio = 1
				AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
			*/
			---
			SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
			---
			--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
			--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1

			-----------------------------------------------------------------
			-- 贈送積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費]	
			WHILE (@sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0)
			BEGIN
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm

				-----
				INSERT INTO #sLoopPointComm (
					wRowID,
					wRID,
					wAgentCodeIn,
					wLocationGrp,
					wPointMix,
					wDeductPointRatio,
					wDeductCardExpRatio,
					wCurrCode,
					wFxRate,
					wType
					)
				SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
					b.wRID,
					b.wAgentCodeIn,
					b.wLocationGrp,
					(b.wDrinkMix - b.wDrinkMixSettle),
					e.wDeductPointRatio AS wDeductPointRatio,
					e.wDeductCardExpRatio AS wDeductCardExpRatio,
					b.wCurrCode,
					b.wFxRateLocalToHKD_Point AS wFxRate,
					'BONUS_POINT'
				FROM #sDeduct_ExpCompareList e
				INNER JOIN #sPointSummaryList b
					ON b.wAgentCodeIn = e.wAgentCodeIn
						AND b.wLocationGrp = e.wLocationGrp
				LEFT JOIN #sSettleCurrPriorityList sscpl
					ON b.wLocationGrp = sscpl.wLocationGrp_Source
						AND sscpl.wType = 'POINT'
						AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
						AND sscpl.wCurrCode = b.wCurrCode
				WHERE b.wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
				ORDER BY b.wAgentCodeIn,
					b.wExpirePeriod,
					b.wPriority,
					ISNULL(sscpl.wPriority, 9)

				----- Expense ---------------------------------------
				-- [負積分>前欠消費>本月消費]	
				TRUNCATE TABLE #sLoopExpDtl

				-----
				INSERT INTO #sLoopExpDtl (
					wRowID,
					wRID,
					wAgentCodeIn,
					wExpShare,
					wExpNonShare,
					wExpShareSettle,
					wExpNonShareSettle,
					wDrinkGrp,
					wCurrCode,
					wFxRate,
					wLocationGrp,
					wExpTypeDeductPriority,
					wType,
					wExpGroup
					)
				SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
					e.wRID,
					e.wAgentCodeIn,
					(e.wExpShare - e.wExpShareSettle) AS wExpShare,
					(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
					0 AS wExpShareSettle,
					0 AS wExpNonShareSettle,
					e.wDrinkGrp AS wDrinkGrp,
					e.wCurrCode,
					e.wFxRateLocalToHKD_Exp AS wFxRate,
					e.wLocationGrp,
					wExpTypeDeductPriority,
					e.wType,
					e.wExpGroup
				FROM #sExpSummaryList e
				WHERE e.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sDeduct_ExpCompareList
						)
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wExpGroup <> 'UO'				
				ORDER BY e.wAgentCodeIn,
					e.wExpTypeDeductPriority,
					e.wPriority,
					e.wRecordRID

				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm

				SET @sLoopPointCommStart = 1

				WHILE (@sLoopPointCommStart <= @sLoopPointCommCount)
				BEGIN
					SELECT @sPointRid = wRID,
						@sPointAgentCodeIn = wAgentCodeIn,
						@sPointMix = wPointMix,
						@sPointLocationGrp = wLocationGrp,
						@sCardExp_PointRatio = wDeductPointRatio,
						@sCardExp_ExpRatio = wDeductCardExpRatio,
						@sPointCurrCode = wCurrCode,
						@sPointType = LTRIM(RTRIM(wType))
					FROM #sLoopPointComm
					WHERE wRowID = @sLoopPointCommStart

					SET @sPointMixRemain = @sPointMix;
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (
							SELECT TOP 1 wRowID
							FROM #sLoopExpDtl
							WHERE wAgentCodeIn = @sPointAgentCodeIn
								AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
							ORDER BY wRowID
							)

					--SET @sLoopExpDtlStart = 1				
					WHILE (@sLoopExpDtlStart <= @sLoopExpDtlCount)
					BEGIN
						SELECT @sExpRid = wRID,
							@sExpAgentCodeIn = wAgentCodeIn,
							@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpShare_Org = (wExpShare - wExpShareSettle),
							@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
							@sExpDrinkGrp = wDrinkGrp,
							@sExpCurrCode = wCurrCode,
							@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpLocationGrp = wLocationGrp,
							@sExpTypeDeductPriority = wExpTypeDeductPriority,
							@sExpType = LTRIM(RTRIM(wType)),
							@sExpGroup = wExpGroup
						FROM #sLoopExpDtl b
						LEFT JOIN #sCurrList cl
							ON b.wCurrCode = cl.wCurr
								AND cl.wToCurr = @sPointCurrCode
						WHERE wRowID = @sLoopExpDtlStart

						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sDrinkNormalDeduct = 0;
						------------------------------------
						SET @sCardExp_PointRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio ELSE 1 END)
						SET @sCardExp_ExpRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio ELSE 1 END)

						------------------------------------
						IF (@sPointMixRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
							BREAK;

						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
						IF (@sPointCurrCode = @sExpCurrCode)
						BEGIN
							--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
							SET @sExpFinalRate = 1
						END

						SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio

						------------------------------------
						IF (@sPointMixRemain > 0 AND @sExpShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain
							SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
						END
								---
						ELSE IF (@sPointMixRemain > 0 AND @sExpNonShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio
							SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
							--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END) 
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain / @sPointFinalRatio, 10);
						END

						------------------------------------
						--IF (@sLoopIsGlobalDeduct = 'Y' And @sDrinkNormalDeduct<>0) BEGIN
						IF (@sDrinkNormalDeduct <> 0)
						BEGIN
							SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + '3_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))

							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wTranType = 'H_PointDePoint'
									AND wRelateKeyTmp = @sRelateKeyTmp
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDePoint',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sPointFinalRatio,
									@sPointLocationGrp,
									@sExpLocationGrp,
									@sPointCurrCode,
									@sExpFinalRate,
									@sPointDrinkGrp,
									@sPointType,
									@sRelateKeyTmp
									)
							END

							---
							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp'
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDeExp',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate,
									@sExpLocationGrp,
									@sPointLocationGrp,
									@sExpCurrCode,
									@sExpFinalRate,
									@sExpDrinkGrp,
									@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									@sRelateKeyTmp
									)
							END
						END

						---
						SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
					END;

					---
					SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
				END;

				---
				SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			
			END

		---
			--select @sLoopExpTypeStart
			--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
			--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
			--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
			--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
			--select * from #sRollCommissionDtlSum
		END
		SET @sLoopComboStart = @sLoopComboStart + 1;
	END
		--------------------------------------------------------------------------------------
	/***************************************************
	step 05B1 -> Create #sDeduct_ExpCompareList (Local)
			  -> (過期積分#2) - 消費#1
				 (base on wDrinkDeductPriority) (永利)	

	step 05B2 -> Create #sDeduct_ExpCompareList (Local)
			  -> (未過期積分#2) - 消費#1
				 (base on wDrinkDeductPriority) (永利)				 				
	****************************************************/
	--------------------------------------------------------------------------------------
	SET @sLoopPointTypeCount = 1 -- 1 = "本月過期分" || 2 = "未過期積分"
	WHILE (@sLoopPointTypeCount <= 2)
	BEGIN
		UPDATE gp
		SET wSrcSeqId = NULL
		FROM #sLocationGrpPriorityList gp
	
		UPDATE gp
		SET wSrcSeqId = gp2.wSrcSeqId
		FROM #sLocationGrpPriorityList gp
		INNER JOIN (
			SELECT (
					ROW_NUMBER() OVER (
						ORDER BY gp.wComboSetNo,
							gp.wComboType,
							gp.wLocPointDeductPriority,
							gp.wDeLocPointDeductPriority
						)
					) AS wSrcSeqId,
				wRowId
			FROM #sLocationGrpPriorityList gp
			WHERE wComboType IN ('LC')
			) AS gp2
			ON gp2.wRowId = gp.wRowId
	
		---
		SELECT @sLoopComboCount = COUNT(*)
		FROM #sLocationGrpPriorityList
		WHERE wComboType IN ('LC')
	
		SET @sLoopComboStart = 1
	
		WHILE @sLoopComboStart <= @sLoopComboCount
		BEGIN
			SELECT @sLoopComboType = wComboType,
				@sLoopIsGlobalDeduct = wIsGlobalDeduct,
				@sLoopComboLocationGrp = wLocationGrp,
				@sLoopComboDecLocationGrp = wDeductLocationGrp,
				@sLoopComboPointDeductRatio = wDeLocGlobalPointDeductRatio
			FROM #sLocationGrpPriorityList
			WHERE wSrcSeqId = @sLoopComboStart
	
			BEGIN /* Point 1 - (過期積分(1), 未過期積分(2))扣(負積分 + 前欠消費(包括前卡消費) + 本月消費) */
				TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;WITH ctePoint
				AS (
					SELECT b.wAgentCodeIn,
						b.wLocationGrp,
						sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD, -- 1:1 or 8折 (for global point)
						sum((b.wDrinkNonShare - b.wDrinkNonShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD,
						sum((CASE WHEN b.wAllowToDeductCardExp = 'N' THEN (b.wDrinkShare - b.wDrinkShareSettle) ELSE 0 END) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
					FROM #sPointSummaryList b
					LEFT JOIN #sCurrList cl
						ON b.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
					WHERE wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkNonShare - b.wDrinkNonShareSettle) > 0
						AND b.wLocationGrp = @sLoopComboLocationGrp
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					GROUP BY b.wAgentCodeIn,
						b.wLocationGrp
					),
				cteExp
				AS (
					SELECT e.wAgentCodeIn,
						e.wLocationGrp,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
						SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
					FROM #sExpSummaryList e
					INNER JOIN (
						SELECT wAgentCodeIn
						FROM ctePoint
						GROUP BY wAgentCodeIn
						) p
						ON p.wAgentCodeIn = e.wAgentCodeIn
					WHERE e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpNonShare - e.wExpNonShareSettle) > 0
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wExpGroup <> 'UO'
					GROUP BY e.wAgentCodeIn,
						e.wLocationGrp
					)
				INSERT INTO #sDeduct_ExpCompareList (
					wAgentCodeIn,
					wLocationGrp,
					wSharePointHKD,
					wNonSharePointHKD,
					wTotalPointHKD,
					wShareExpHKD,
					wNonShareExpHKD,
					wTotalExpHKD,
					wCardExpHKD,
					wTotalCardExpHKD,
					wDeductCardExpRatio,
					wSharePointHKD_OS,
					wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
					)
				SELECT p.wAgentCodeIn,
					p.wLocationGrp,
					p.wSharePointHKD,
					p.wNonSharePointHKD,
					(p.wSharePointHKD + p.wNonSharePointHKD) AS wTotalPointHKD,
					e.wShareExpHKD,
					e.wNonShareExpHKD,
					(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
					wCardExp AS wCardExpHKD,
					wCardExp AS wTotalCardExpHKD,
					0 AS wDeductCardExpRatio,
					(CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD ELSE 0 END) AS wSharePointHKD_OS,
					(CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD ELSE 0 END) AS wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
				FROM ctePoint p
				INNER JOIN cteExp e
					ON e.wAgentCodeIn = p.wAgentCodeIn

				---
				SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
				---
				-----------------------------------------------------------------		
				SET @sLoopExpTypeStart = 2
	
				-----------------------------------------------------------------
				-- (過期積分(1), 未過期積分(2)) - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 永利]	
				WHILE @sLoopExpTypeStart = 2
					AND @sDeduct_ExpCompareCount > 0
				BEGIN
					--PRINT 'LOOP'
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
	
					-----
					INSERT INTO #sLoopPointComm (
						wRowID,
						wRID,
						wAgentCodeIn,
						wLocationGrp,
						wPointShare,
						wPointNonShare,
						wDeductPointRatio,
						wDeductCardExpRatio,
						wCurrCode,
						wFxRate,
						wType,
						wDrinkGrp
						)
					SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
						b.wRID,
						b.wAgentCodeIn,
						b.wLocationGrp,
						(b.wDrinkShare - b.wDrinkShareSettle),
						(b.wDrinkNonShare - b.wDrinkNonShareSettle),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio ELSE 1 END),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio ELSE 1 END),
						b.wCurrCode,
						b.wFxRateLocalToHKD_Point AS wFxRate,
						b.wType,
						b.wDrinkGrp
					FROM #sDeduct_ExpCompareList e
					INNER JOIN #sPointSummaryList b
						ON b.wAgentCodeIn = e.wAgentCodeIn
							AND b.wLocationGrp = e.wLocationGrp
					LEFT JOIN #sSettleCurrPriorityList sscpl
						ON b.wLocationGrp = sscpl.wLocationGrp_Source
							AND sscpl.wType = 'POINT'
							AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
							AND sscpl.wCurrCode = b.wCurrCode
					WHERE b.wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkNonShare - b.wDrinkNonShareSettle) > 0
						AND (
								(
								@sLoopExpTypeStart = 1
								AND e.wSharePointHKD > 0
								AND e.wShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 2
								AND e.wNonSharePointHKD > 0
								AND e.wNonShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 3
								AND b.wAllowToDeductCardExp = 'Y'
								AND e.wSharePointHKD > 0
								AND e.wTotalCardExpHKD > 0
								)
							)
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					ORDER BY b.wAgentCodeIn,
						b.wExpirePeriod,
						b.wPriority,
						ISNULL(sscpl.wPriority, 9)
	
					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 永利]	
					TRUNCATE TABLE #sLoopExpDtl
	
					-----
					INSERT INTO #sLoopExpDtl (
						wRowID,
						wRID,
						wAgentCodeIn,
						wExpShare,
						wExpNonShare,
						wExpShareSettle,
						wExpNonShareSettle,
						wDrinkGrp,
						wCurrCode,
						wFxRate,
						wLocationGrp,
						wType,
						wExpGroup
						)
					SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
						e.wRID,
						e.wAgentCodeIn,
						(e.wExpShare - e.wExpShareSettle) AS wExpShare,
						(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
						0 AS wExpShareSettle,
						0 AS wExpNonShareSettle,
						e.wDrinkGrp AS wDrinkGrp,
						e.wCurrCode,
						e.wFxRateLocalToHKD_Exp AS wFxRate,
						e.wLocationGrp,
						e.wType,
						wExpGroup
					FROM #sExpSummaryList e
					WHERE e.wAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sDeduct_ExpCompareList
							)
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpNonShare - e.wExpNonShareSettle) > 0
						AND (e.wExpTypeDeductPriority = @sLoopExpTypeStart)
						AND e.wExpGroup <> 'UO'
					ORDER BY e.wAgentCodeIn,
						e.wExpTypeDeductPriority,
						e.wPriority,
						e.wRecordRID
	
					-----
					SELECT @sLoopExpDtlCount = COUNT(*)
					FROM #sLoopExpDtl
	
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					SELECT @sLoopPointCommCount = COUNT(*)
					FROM #sLoopPointComm
	
					SET @sLoopPointCommStart = 1
	
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
					BEGIN
						SELECT @sPointRid = wRID,
							@sPointAgentCodeIn = wAgentCodeIn,
							@sPointShare = wPointShare,
							@sPointNonShare = wPointNonShare,
							@sPointLocationGrp = wLocationGrp,
							@sCardExp_PointRatio = wDeductPointRatio,
							@sCardExp_ExpRatio = wDeductCardExpRatio,
							@sPointCurrCode = wCurrCode,
							@sPointType = LTRIM(RTRIM(wType)),
							@sPointDrinkGrp = wDrinkGrp
						FROM #sLoopPointComm
						WHERE wRowID = @sLoopPointCommStart
	
						--select @sLoopPointCommStart
						--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
						SET @sPointShareRemain = @sPointShare;
						SET @sPointNonShareRemain = @sPointNonShare;
						-----------------------------------------------------
						SET @sLoopExpDtlStart = (
								SELECT TOP 1 wRowID
								FROM #sLoopExpDtl
								WHERE wAgentCodeIn = @sPointAgentCodeIn
									AND (wExpNonShare - wExpNonShareSettle) > 0
								ORDER BY wRowID
								)
	
						--SET @sLoopExpDtlStart = 1
						WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
						BEGIN
							SELECT @sExpRid = wRID,
								@sExpAgentCodeIn = wAgentCodeIn,
								@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpShare_Org = (wExpShare - wExpShareSettle),
								@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
								@sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode,
								@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpLocationGrp = wLocationGrp,
								@sExpType = LTRIM(RTRIM(wType)),
								@sExpGroup = wExpGroup
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl
								ON b.wCurrCode = cl.wCurr
									AND cl.wToCurr = @sPointCurrCode
							WHERE wRowID = @sLoopExpDtlStart
	
							--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							SET @sDrinkNormalDeduct = 0;
	
							------------------------------------
							IF ((@sPointShareRemain + @sPointNonShareRemain) = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
								BREAK;
	
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
							IF (@sPointCurrCode = @sExpCurrCode)
							BEGIN
								SET @sExpFinalRate = 1
							END
	
							SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio
	
							------------------------------------
							IF (@sPointShareRemain > 0 AND @sExpShare > 0)
							BEGIN
								SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
								SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare ELSE @sPointShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
								SET @sPointShareRemain = Round(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
							END
									---
							ELSE IF (@sPointNonShareRemain > 0 AND @sExpNonShare > 0)
							BEGIN
								SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio
								SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointNonShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
								SET @sPointNonShareRemain = Round(@sPointNonShareRemain / @sPointFinalRatio, 10);
							END
	
							------------------------------------
							IF (@sDrinkNormalDeduct <> 0)
							BEGIN
								SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))
	
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDePoint'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelateKeyTmp
										)
									VALUES (
										'H_PointDePoint',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										@sDrinkNormalDeduct / @sPointFinalRatio,
										@sPointLocationGrp,
										@sExpLocationGrp,
										@sPointCurrCode,
										@sExpFinalRate,
										@sPointDrinkGrp,
										@sPointType,
										@sRelateKeyTmp
										)
								END
	
								---
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDeExp'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelatekeyTmp
										)
									VALUES (
										'H_PointDeExp',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										(@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate),
										@sExpLocationGrp,
										@sPointLocationGrp,
										@sExpCurrCode,
										@sExpFinalRate,
										@sExpDrinkGrp,
										@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
										@sRelateKeyTmp
										)
								END
							END
	
							---
							SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
						END;
	
						---
						SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
					END;
	
					---
					SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
				END
				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
				--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
		END
			
			SET @sLoopComboStart = @sLoopComboStart + 1;
        END
		SET @sLoopPointTypeCount = @sLoopPointTypeCount + 1
		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			PRINT convert(VARCHAR(30), getdate(), 121);
		END
	END
	
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-05B1-END' + '05B2-END'
	END

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05C1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
			  -> Step 05C1 Point 1 - 贈送積分扣(負積分 + 前欠消費)
			  -> Step 05C1 Point 2 - 贈送積分扣(前欠卡消費)
			  -> Step 05C1 Point 3 - 贈送積分扣(本月消費 + B分消費)
			  -> Step 05C1 Point 4 - 贈送積分扣(永利用大)
			  -> Step 05C1 Point 5 - 贈送積分扣(本月卡消費)
				 (base on wDrinkDeductPriority) (通用>永利)	 				
	****************************************************/
	UPDATE gp
	SET wSrcSeqId = NULL
	FROM #sLocationGrpPriorityList gp

	UPDATE gp
	SET wSrcSeqId = gp2.wSrcSeqId
	FROM #sLocationGrpPriorityList gp
	INNER JOIN (
		SELECT (
				ROW_NUMBER() OVER (
					ORDER BY gp.wComboSetNo,
						gp.wComboType,
						gp.wLocPointDeductPriority,
						gp.wDeLocPointDeductPriority
					)
				) AS wSrcSeqId,
			wRowId
		FROM #sLocationGrpPriorityList gp
		WHERE wComboType IN ('LC', 'GC-BP')
		) AS gp2
		ON gp2.wRowId = gp.wRowId

	--select * from #sLocationGrpPriorityList
	---
	SELECT @sLoopComboCount = COUNT(*) FROM #sLocationGrpPriorityList WHERE wComboType IN ('LC', 'GC-BP')

	SET @sLoopComboStart = 1

	WHILE (@sLoopComboStart <= @sLoopComboCount)
	BEGIN
		SELECT @sLoopComboType = wComboType,
			@sLoopIsGlobalDeduct = wIsGlobalDeduct,
			@sLoopComboLocationGrp = wLocationGrp,
			@sLoopComboDecLocationGrp = wDeductLocationGrp,
			@sLoopComboPointDeductRatio = wDeLocBonusPointDeductRatio
		FROM #sLocationGrpPriorityList
		WHERE wSrcSeqId = @sLoopComboStart
				
		BEGIN /* Step 05C1 Point 1 - 贈送積分扣(負積分 + 前欠消費) */
			TRUNCATE TABLE #sDeduct_ExpCompareList
			;WITH ctePoint
			AS (
				SELECT b.wAgentCodeIn,
					b.wLocationGrp,
					sum((b.wDrinkMix - b.wDrinkMixSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
				FROM #sPointSummaryList b
				LEFT JOIN #sCurrList cl
					ON b.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
				WHERE wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
				GROUP BY b.wAgentCodeIn,
					b.wLocationGrp
				),
			cteExp
			AS (
				SELECT e.wAgentCodeIn,
					e.wLocationGrp,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
					SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
				FROM #sExpSummaryList e
				INNER JOIN (
					SELECT wAgentCodeIn
					FROM ctePoint
					GROUP BY wAgentCodeIn
					) p
					ON p.wAgentCodeIn = e.wAgentCodeIn
				WHERE e.wType IN ('BF_EXP', 'NEGPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wExpGroup <> 'UO'
				GROUP BY e.wAgentCodeIn,
					e.wLocationGrp
				)
			INSERT INTO #sDeduct_ExpCompareList (
				wAgentCodeIn,
				wLocationGrp,
				wMixPointHKD,
				wTotalPointHKD,
				wShareExpHKD,
				wNonShareExpHKD,
				wTotalExpHKD,
				wCardExpHKD,
				wTotalCardExpHKD,
				wDeductCardExpRatio,
				wMixPointHKD_OS
				)
			SELECT p.wAgentCodeIn,
				p.wLocationGrp,
				p.wMixPointHKD,
				p.wMixPointHKD AS wTotalPointHKD,
				e.wShareExpHKD,
				e.wNonShareExpHKD,
				(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
				wCardExp AS wCardExpHKD,
				wCardExp AS wTotalCardExpHKD,
				0 AS wDeductCardExpRatio,
				(CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD ELSE 0 END) AS wMixPointHKD_OS
			FROM ctePoint p
			INNER JOIN cteExp e
				ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp

			/*
			-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
			UPDATE p
			SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
				wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
			FROM #sDeduct_ExpCompareList p

			---
			UPDATE p
			SET wDeductPointRatio = @sDeductCardExpRatio,
				wDeductCardExpRatio = 1
			FROM #sDeduct_ExpCompareList p
			WHERE p.wDeductPointRatio = 1
				AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
			*/
			---
			SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
			---
			--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
			--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1

			-----------------------------------------------------------------
			-- 贈送積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
			WHILE (@sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0)
			BEGIN
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm

				-----
				INSERT INTO #sLoopPointComm (
					wRowID,
					wRID,
					wAgentCodeIn,
					wLocationGrp,
					wPointMix,
					wDeductPointRatio,
					wDeductCardExpRatio,
					wCurrCode,
					wFxRate,
					wType
					)
				SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
					b.wRID,
					b.wAgentCodeIn,
					b.wLocationGrp,
					(b.wDrinkMix - b.wDrinkMixSettle),
					e.wDeductPointRatio AS wDeductPointRatio,
					e.wDeductCardExpRatio AS wDeductCardExpRatio,
					b.wCurrCode,
					b.wFxRateLocalToHKD_Point AS wFxRate,
					'BONUS_POINT'
				FROM #sDeduct_ExpCompareList e
				INNER JOIN #sPointSummaryList b
					ON b.wAgentCodeIn = e.wAgentCodeIn
						AND b.wLocationGrp = e.wLocationGrp
				LEFT JOIN #sSettleCurrPriorityList sscpl
					ON b.wLocationGrp = sscpl.wLocationGrp_Source
						AND sscpl.wType = 'POINT'
						AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
						AND sscpl.wCurrCode = b.wCurrCode
				WHERE b.wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
				ORDER BY b.wAgentCodeIn,
					b.wExpirePeriod,
					b.wPriority,
					ISNULL(sscpl.wPriority, 9)

				----- Expense ---------------------------------------
				-- [負積分>前欠消費>本月消費 And 通用>永利]	
				TRUNCATE TABLE #sLoopExpDtl

				-----
				INSERT INTO #sLoopExpDtl (
					wRowID,
					wRID,
					wAgentCodeIn,
					wExpShare,
					wExpNonShare,
					wExpShareSettle,
					wExpNonShareSettle,
					wDrinkGrp,
					wCurrCode,
					wFxRate,
					wLocationGrp,
					wExpTypeDeductPriority,
					wType,
					wExpGroup
					)
				SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
					e.wRID,
					e.wAgentCodeIn,
					(e.wExpShare - e.wExpShareSettle) AS wExpShare,
					(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
					0 AS wExpShareSettle,
					0 AS wExpNonShareSettle,
					e.wDrinkGrp AS wDrinkGrp,
					e.wCurrCode,
					e.wFxRateLocalToHKD_Exp AS wFxRate,
					e.wLocationGrp,
					wExpTypeDeductPriority,
					e.wType,
					e.wExpGroup
				FROM #sExpSummaryList e
				WHERE e.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sDeduct_ExpCompareList
						)
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wType IN ('BF_EXP', 'NEGPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wExpGroup <> 'UO'				
				ORDER BY e.wAgentCodeIn,
					e.wExpTypeDeductPriority,
					e.wPriority,
					e.wRecordRID

				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm

				SET @sLoopPointCommStart = 1

				WHILE (@sLoopPointCommStart <= @sLoopPointCommCount)
				BEGIN
					SELECT @sPointRid = wRID,
						@sPointAgentCodeIn = wAgentCodeIn,
						@sPointMix = wPointMix,
						@sPointLocationGrp = wLocationGrp,
						@sCardExp_PointRatio = wDeductPointRatio,
						@sCardExp_ExpRatio = wDeductCardExpRatio,
						@sPointCurrCode = wCurrCode,
						@sPointType = LTRIM(RTRIM(wType))
					FROM #sLoopPointComm
					WHERE wRowID = @sLoopPointCommStart

					SET @sPointMixRemain = @sPointMix;
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (
							SELECT TOP 1 wRowID
							FROM #sLoopExpDtl
							WHERE wAgentCodeIn = @sPointAgentCodeIn
								AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
							ORDER BY wRowID
							)

					--SET @sLoopExpDtlStart = 1				
					WHILE (@sLoopExpDtlStart <= @sLoopExpDtlCount)
					BEGIN
						SELECT @sExpRid = wRID,
							@sExpAgentCodeIn = wAgentCodeIn,
							@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpShare_Org = (wExpShare - wExpShareSettle),
							@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
							@sExpDrinkGrp = wDrinkGrp,
							@sExpCurrCode = wCurrCode,
							@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpLocationGrp = wLocationGrp,
							@sExpTypeDeductPriority = wExpTypeDeductPriority,
							@sExpType = LTRIM(RTRIM(wType)),
							@sExpGroup = wExpGroup
						FROM #sLoopExpDtl b
						LEFT JOIN #sCurrList cl
							ON b.wCurrCode = cl.wCurr
								AND cl.wToCurr = @sPointCurrCode
						WHERE wRowID = @sLoopExpDtlStart

						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sDrinkNormalDeduct = 0;
						------------------------------------
						SET @sCardExp_PointRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio ELSE 1 END)
						SET @sCardExp_ExpRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio ELSE 1 END)

						------------------------------------
						IF (@sPointMixRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
							BREAK;

						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
						IF (@sPointCurrCode = @sExpCurrCode)
						BEGIN
							--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
							SET @sExpFinalRate = 1
						END

						SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio

						------------------------------------
						IF (@sPointMixRemain > 0 AND @sExpShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain
							SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
						END
								---
						ELSE IF (@sPointMixRemain > 0 AND @sExpNonShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio
							SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
							--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END) 
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain / @sPointFinalRatio, 10);
						END

						------------------------------------
						--IF (@sLoopIsGlobalDeduct = 'Y' And @sDrinkNormalDeduct<>0) BEGIN
						IF (@sDrinkNormalDeduct <> 0)
						BEGIN
							SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + '3_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))

							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wTranType = 'H_PointDePoint'
									AND wRelateKeyTmp = @sRelateKeyTmp
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDePoint',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sPointFinalRatio,
									@sPointLocationGrp,
									@sExpLocationGrp,
									@sPointCurrCode,
									@sExpFinalRate,
									@sPointDrinkGrp,
									@sPointType,
									@sRelateKeyTmp
									)
							END

							---
							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp'
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDeExp',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate,
									@sExpLocationGrp,
									@sPointLocationGrp,
									@sExpCurrCode,
									@sExpFinalRate,
									@sExpDrinkGrp,
									@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									@sRelateKeyTmp
									)
							END
						END

						---
						SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
					END;

					---
					SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
				END;

				---
				SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			
			END

		---
			--select @sLoopExpTypeStart
			--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
			--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
			--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
			--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
			--select * from #sRollCommissionDtlSum
		END

		BEGIN /* Step 05C1 Point 2 - 贈送積分扣(前欠卡消費) */ 
			TRUNCATE TABLE #sDeduct_ExpCompareList
			-- Create #sDeduct_ExpCompareList
			;WITH ctePoint
			AS (
				SELECT b.wAgentCodeIn,
					b.wLocationGrp,
					sum((b.wDrinkMix - b.wDrinkMixSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
				FROM #sPointSummaryList b
				LEFT JOIN #sCurrList cl
					ON b.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
				WHERE wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
				GROUP BY b.wAgentCodeIn,
					b.wLocationGrp
				),
			cteExp
			AS (
				SELECT e.wAgentCodeIn,
					e.wLocationGrp,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
					SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
				FROM #sExpSummaryList e
				INNER JOIN (
					SELECT wAgentCodeIn
					FROM ctePoint
					GROUP BY wAgentCodeIn
					) p
					ON p.wAgentCodeIn = e.wAgentCodeIn
				WHERE e.wType IN ('BF_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wExpGroup = 'UO'
				GROUP BY e.wAgentCodeIn,
					e.wLocationGrp
				)
			INSERT INTO #sDeduct_ExpCompareList (
				wAgentCodeIn,
				wLocationGrp,
				wMixPointHKD,
				wTotalPointHKD,
				wShareExpHKD,
				wNonShareExpHKD,
				wTotalExpHKD,
				wCardExpHKD,
				wTotalCardExpHKD,
				wDeductCardExpRatio,
				wMixPointHKD_OS
				)
			SELECT p.wAgentCodeIn,
				p.wLocationGrp,
				p.wMixPointHKD,
				p.wMixPointHKD AS wTotalPointHKD,
				e.wShareExpHKD,
				e.wNonShareExpHKD,
				(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
				wCardExp AS wCardExpHKD,
				wCardExp AS wTotalCardExpHKD,
				0 AS wDeductCardExpRatio,
				(CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD ELSE 0 END) AS wMixPointHKD_OS
			FROM ctePoint p
			INNER JOIN cteExp e
				ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp

			-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
			UPDATE p
			SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
				wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
			FROM #sDeduct_ExpCompareList p

			---
			UPDATE p
			SET wDeductPointRatio = @sDeductCardExpRatio,
				wDeductCardExpRatio = 1
			FROM #sDeduct_ExpCompareList p
			WHERE p.wDeductPointRatio = 1
				AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0

			---
			SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
			---
			--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
			--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1

			-----------------------------------------------------------------
			-- 贈送積分 - 卡消費 [卡消費 And 通用>永利]	
			WHILE (@sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0)
			BEGIN
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm

				-----
				INSERT INTO #sLoopPointComm (
					wRowID,
					wRID,
					wAgentCodeIn,
					wLocationGrp,
					wPointMix,
					wDeductPointRatio,
					wDeductCardExpRatio,
					wCurrCode,
					wFxRate,
					wType
					)
				SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
					b.wRID,
					b.wAgentCodeIn,
					b.wLocationGrp,
					(b.wDrinkMix - b.wDrinkMixSettle),
					e.wDeductPointRatio AS wDeductPointRatio,
					e.wDeductCardExpRatio AS wDeductCardExpRatio,
					b.wCurrCode,
					b.wFxRateLocalToHKD_Point AS wFxRate,
					'BONUS_POINT'
				FROM #sDeduct_ExpCompareList e
				INNER JOIN #sPointSummaryList b
					ON b.wAgentCodeIn = e.wAgentCodeIn
						AND b.wLocationGrp = e.wLocationGrp
				LEFT JOIN #sSettleCurrPriorityList sscpl
					ON b.wLocationGrp = sscpl.wLocationGrp_Source
						AND sscpl.wType = 'POINT'
						AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
						AND sscpl.wCurrCode = b.wCurrCode
				WHERE b.wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
				ORDER BY b.wAgentCodeIn,
					b.wExpirePeriod,
					b.wPriority,
					ISNULL(sscpl.wPriority, 9)

				----- Expense ---------------------------------------
				-- [卡消費 And 通用>永利]	
				TRUNCATE TABLE #sLoopExpDtl

				-----
				INSERT INTO #sLoopExpDtl (
					wRowID,
					wRID,
					wAgentCodeIn,
					wExpShare,
					wExpNonShare,
					wExpShareSettle,
					wExpNonShareSettle,
					wDrinkGrp,
					wCurrCode,
					wFxRate,
					wLocationGrp,
					wExpTypeDeductPriority,
					wType,
					wExpGroup
					)
				SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
					e.wRID,
					e.wAgentCodeIn,
					(e.wExpShare - e.wExpShareSettle) AS wExpShare,
					(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
					0 AS wExpShareSettle,
					0 AS wExpNonShareSettle,
					e.wDrinkGrp AS wDrinkGrp,
					e.wCurrCode,
					e.wFxRateLocalToHKD_Exp AS wFxRate,
					e.wLocationGrp,
					wExpTypeDeductPriority,
					e.wType,
					e.wExpGroup
				FROM #sExpSummaryList e
				WHERE e.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sDeduct_ExpCompareList
						)
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wType IN ('BF_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0	
					AND e.wExpGroup = 'UO'	
				ORDER BY e.wAgentCodeIn,
					e.wExpTypeDeductPriority,
					e.wPriority,
					e.wRecordRID

				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm

				SET @sLoopPointCommStart = 1

				WHILE (@sLoopPointCommStart <= @sLoopPointCommCount)
				BEGIN
					SELECT @sPointRid = wRID,
						@sPointAgentCodeIn = wAgentCodeIn,
						@sPointMix = wPointMix,
						@sPointLocationGrp = wLocationGrp,
						@sCardExp_PointRatio = wDeductPointRatio,
						@sCardExp_ExpRatio = wDeductCardExpRatio,
						@sPointCurrCode = wCurrCode,
						@sPointType = LTRIM(RTRIM(wType))
					FROM #sLoopPointComm
					WHERE wRowID = @sLoopPointCommStart

					SET @sPointMixRemain = @sPointMix;
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (
							SELECT TOP 1 wRowID
							FROM #sLoopExpDtl
							WHERE wAgentCodeIn = @sPointAgentCodeIn
								AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
							ORDER BY wRowID
							)

					--SET @sLoopExpDtlStart = 1				
					WHILE (@sLoopExpDtlStart <= @sLoopExpDtlCount)
					BEGIN
						SELECT @sExpRid = wRID,
							@sExpAgentCodeIn = wAgentCodeIn,
							@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpShare_Org = (wExpShare - wExpShareSettle),
							@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
							@sExpDrinkGrp = wDrinkGrp,
							@sExpCurrCode = wCurrCode,
							@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpLocationGrp = wLocationGrp,
							@sExpTypeDeductPriority = wExpTypeDeductPriority,
							@sExpType = LTRIM(RTRIM(wType)),
							@sExpGroup = wExpGroup
						FROM #sLoopExpDtl b
						LEFT JOIN #sCurrList cl
							ON b.wCurrCode = cl.wCurr
								AND cl.wToCurr = @sPointCurrCode
						WHERE wRowID = @sLoopExpDtlStart

						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sDrinkNormalDeduct = 0;
						------------------------------------
						SET @sCardExp_PointRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio ELSE 1 END)
						SET @sCardExp_ExpRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio ELSE 1 END)

						------------------------------------
						IF (@sPointMixRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
							BREAK;

						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
						IF (@sPointCurrCode = @sExpCurrCode)
						BEGIN
							--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
							SET @sExpFinalRate = 1
						END

						SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio

						------------------------------------
						IF (@sPointMixRemain > 0 AND @sExpShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain
							SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
						END
								---
						ELSE IF (@sPointMixRemain > 0 AND @sExpNonShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio
							SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
							--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain / @sPointFinalRatio, 10);
						END

						------------------------------------
						--IF (@sLoopIsGlobalDeduct = 'Y' And @sDrinkNormalDeduct<>0) BEGIN
						IF (@sDrinkNormalDeduct <> 0)
						BEGIN
							SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + '3_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))

							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wTranType = 'H_PointDePoint'
									AND wRelateKeyTmp = @sRelateKeyTmp
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDePoint',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sPointFinalRatio,
									@sPointLocationGrp,
									@sExpLocationGrp,
									@sPointCurrCode,
									@sExpFinalRate,
									@sPointDrinkGrp,
									@sPointType,
									@sRelateKeyTmp
									)
							END

							---
							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp'
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDeExp',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate,
									@sExpLocationGrp,
									@sPointLocationGrp,
									@sExpCurrCode,
									@sExpFinalRate,
									@sExpDrinkGrp,
									@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									@sRelateKeyTmp
									)
							END
						END

						---
						SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
					END;

					---
					SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
				END;

				---
				SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			END
			
		END

		BEGIN /* Step 05C1 Point 3 - 贈送積分扣(本月消費 + B分消費) */
			TRUNCATE TABLE #sDeduct_ExpCompareList
			;WITH ctePoint
			AS (
				SELECT b.wAgentCodeIn,
					b.wLocationGrp,
					sum((b.wDrinkMix - b.wDrinkMixSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
				FROM #sPointSummaryList b
				LEFT JOIN #sCurrList cl
					ON b.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
				WHERE wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
				GROUP BY b.wAgentCodeIn,
					b.wLocationGrp
				),
			cteExp
			AS (
				SELECT e.wAgentCodeIn,
					e.wLocationGrp,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
					SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
				FROM #sExpSummaryList e
				INNER JOIN (
					SELECT wAgentCodeIn
					FROM ctePoint
					GROUP BY wAgentCodeIn
					) p
					ON p.wAgentCodeIn = e.wAgentCodeIn
				WHERE e.wType IN ('CUR_EXP', 'BPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wExpGroup <> 'UO'
				GROUP BY e.wAgentCodeIn,
					e.wLocationGrp
				)
			INSERT INTO #sDeduct_ExpCompareList (
				wAgentCodeIn,
				wLocationGrp,
				wMixPointHKD,
				wTotalPointHKD,
				wShareExpHKD,
				wNonShareExpHKD,
				wTotalExpHKD,
				wCardExpHKD,
				wTotalCardExpHKD,
				wDeductCardExpRatio,
				wMixPointHKD_OS
				)
			SELECT p.wAgentCodeIn,
				p.wLocationGrp,
				p.wMixPointHKD,
				p.wMixPointHKD AS wTotalPointHKD,
				e.wShareExpHKD,
				e.wNonShareExpHKD,
				(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
				wCardExp AS wCardExpHKD,
				wCardExp AS wTotalCardExpHKD,
				0 AS wDeductCardExpRatio,
				(CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD ELSE 0 END) AS wMixPointHKD_OS
			FROM ctePoint p
			INNER JOIN cteExp e
				ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp

			/*
			-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
			UPDATE p
			SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
				wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
			FROM #sDeduct_ExpCompareList p

			---
			UPDATE p
			SET wDeductPointRatio = @sDeductCardExpRatio,
				wDeductCardExpRatio = 1
			FROM #sDeduct_ExpCompareList p
			WHERE p.wDeductPointRatio = 1
				AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
			*/
			---
			SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
			---
			--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
			--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1

			-----------------------------------------------------------------
			-- 贈送積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
			WHILE (@sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0)
			BEGIN
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm

				-----
				INSERT INTO #sLoopPointComm (
					wRowID,
					wRID,
					wAgentCodeIn,
					wLocationGrp,
					wPointMix,
					wDeductPointRatio,
					wDeductCardExpRatio,
					wCurrCode,
					wFxRate,
					wType
					)
				SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
					b.wRID,
					b.wAgentCodeIn,
					b.wLocationGrp,
					(b.wDrinkMix - b.wDrinkMixSettle),
					e.wDeductPointRatio AS wDeductPointRatio,
					e.wDeductCardExpRatio AS wDeductCardExpRatio,
					b.wCurrCode,
					b.wFxRateLocalToHKD_Point AS wFxRate,
					'BONUS_POINT'
				FROM #sDeduct_ExpCompareList e
				INNER JOIN #sPointSummaryList b
					ON b.wAgentCodeIn = e.wAgentCodeIn
						AND b.wLocationGrp = e.wLocationGrp
				LEFT JOIN #sSettleCurrPriorityList sscpl
					ON b.wLocationGrp = sscpl.wLocationGrp_Source
						AND sscpl.wType = 'POINT'
						AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
						AND sscpl.wCurrCode = b.wCurrCode
				WHERE b.wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
				ORDER BY b.wAgentCodeIn,
					b.wExpirePeriod,
					b.wPriority,
					ISNULL(sscpl.wPriority, 9)

				----- Expense ---------------------------------------
				-- [負積分>前欠消費>本月消費 And 通用>永利]	
				TRUNCATE TABLE #sLoopExpDtl

				-----
				INSERT INTO #sLoopExpDtl (
					wRowID,
					wRID,
					wAgentCodeIn,
					wExpShare,
					wExpNonShare,
					wExpShareSettle,
					wExpNonShareSettle,
					wDrinkGrp,
					wCurrCode,
					wFxRate,
					wLocationGrp,
					wExpTypeDeductPriority,
					wType,
					wExpGroup
					)
				SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
					e.wRID,
					e.wAgentCodeIn,
					(e.wExpShare - e.wExpShareSettle) AS wExpShare,
					(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
					0 AS wExpShareSettle,
					0 AS wExpNonShareSettle,
					e.wDrinkGrp AS wDrinkGrp,
					e.wCurrCode,
					e.wFxRateLocalToHKD_Exp AS wFxRate,
					e.wLocationGrp,
					wExpTypeDeductPriority,
					e.wType,
					e.wExpGroup
				FROM #sExpSummaryList e
				WHERE e.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sDeduct_ExpCompareList
						)
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wType IN ('CUR_EXP', 'BPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wExpGroup <> 'UO'				
				ORDER BY e.wAgentCodeIn,
					e.wExpTypeDeductPriority,
					e.wPriority,
					e.wRecordRID

				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm

				SET @sLoopPointCommStart = 1

				WHILE (@sLoopPointCommStart <= @sLoopPointCommCount)
				BEGIN
					SELECT @sPointRid = wRID,
						@sPointAgentCodeIn = wAgentCodeIn,
						@sPointMix = wPointMix,
						@sPointLocationGrp = wLocationGrp,
						@sCardExp_PointRatio = wDeductPointRatio,
						@sCardExp_ExpRatio = wDeductCardExpRatio,
						@sPointCurrCode = wCurrCode,
						@sPointType = LTRIM(RTRIM(wType))
					FROM #sLoopPointComm
					WHERE wRowID = @sLoopPointCommStart

					SET @sPointMixRemain = @sPointMix;
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (
							SELECT TOP 1 wRowID
							FROM #sLoopExpDtl
							WHERE wAgentCodeIn = @sPointAgentCodeIn
								AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
							ORDER BY wRowID
							)

					--SET @sLoopExpDtlStart = 1				
					WHILE (@sLoopExpDtlStart <= @sLoopExpDtlCount)
					BEGIN
						SELECT @sExpRid = wRID,
							@sExpAgentCodeIn = wAgentCodeIn,
							@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpShare_Org = (wExpShare - wExpShareSettle),
							@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
							@sExpDrinkGrp = wDrinkGrp,
							@sExpCurrCode = wCurrCode,
							@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpLocationGrp = wLocationGrp,
							@sExpTypeDeductPriority = wExpTypeDeductPriority,
							@sExpType = LTRIM(RTRIM(wType)),
							@sExpGroup = wExpGroup
						FROM #sLoopExpDtl b
						LEFT JOIN #sCurrList cl
							ON b.wCurrCode = cl.wCurr
								AND cl.wToCurr = @sPointCurrCode
						WHERE wRowID = @sLoopExpDtlStart

						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sDrinkNormalDeduct = 0;
						------------------------------------
						SET @sCardExp_PointRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio ELSE 1 END)
						SET @sCardExp_ExpRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio ELSE 1 END)

						------------------------------------
						IF (@sPointMixRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
							BREAK;

						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
						IF (@sPointCurrCode = @sExpCurrCode)
						BEGIN
							--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
							SET @sExpFinalRate = 1
						END

						SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio

						------------------------------------
						IF (@sPointMixRemain > 0 AND @sExpShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain
							SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
						END
								---
						ELSE IF (@sPointMixRemain > 0 AND @sExpNonShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio
							SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
							--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END) 
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain / @sPointFinalRatio, 10);
						END

						------------------------------------
						--IF (@sLoopIsGlobalDeduct = 'Y' And @sDrinkNormalDeduct<>0) BEGIN
						IF (@sDrinkNormalDeduct <> 0)
						BEGIN
							SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + '3_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))

							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wTranType = 'H_PointDePoint'
									AND wRelateKeyTmp = @sRelateKeyTmp
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDePoint',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sPointFinalRatio,
									@sPointLocationGrp,
									@sExpLocationGrp,
									@sPointCurrCode,
									@sExpFinalRate,
									@sPointDrinkGrp,
									@sPointType,
									@sRelateKeyTmp
									)
							END

							---
							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp'
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDeExp',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate,
									@sExpLocationGrp,
									@sPointLocationGrp,
									@sExpCurrCode,
									@sExpFinalRate,
									@sExpDrinkGrp,
									@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									@sRelateKeyTmp
									)
							END
						END

						---
						SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
					END;

					---
					SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
				END;

				---
				SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			
			END

		---
			--select @sLoopExpTypeStart
			--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
			--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
			--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
			--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
			--select * from #sRollCommissionDtlSum
		END

		BEGIN /* Step 05C1 Point 4 - 贈送積分扣(永利用大) */
			TRUNCATE TABLE #sDeduct_ExpCompareList
			-- Create #sDeduct_ExpCompareList
			;With ctePoint as (
				Select b.wAgentCodeIn, b.wLocationGrp,
						sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio as wSharePointHKD,	-- 1:1 or 8折 (for global point)
						0 as wNonSharePointHKD, 0 as wPointNotAllowToDeductCardExp
					from #sPointSummaryList b
					LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = 'HKD'
					Where wType In ('BONUS_POINT') And (b.wDrinkShare - b.wDrinkShareSettle) >0
						And b.wLocationGrp=@sLoopComboLocationGrp
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					Group by b.wAgentCodeIn, b.wLocationGrp
			)
			,cteExp as (
				Select e.wAgentCodeIn, e.wLocationGrp,
						0 as wShareExpHKD, 
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) as wNonShareExpHKD,
						0 as wCardExp
					From #sExpSummaryList e 
					Inner Join (Select wAgentCodeIn From ctePoint Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
					Where e.wType In ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP') And e.wFreeExp='N' And e.wExpGroup != 'UO'
							And (e.wExpNonShare - e.wExpNonShareSettle) > 0
							And e.wLocationGrp=@sLoopComboDecLocationGrp
					Group by e.wAgentCodeIn, e.wLocationGrp
			)
			Insert into #sDeduct_ExpCompareList 
					(wAgentCodeIn, wLocationGrp, wSharePointHKD, wNonSharePointHKD, wTotalPointHKD, wShareExpHKD, wNonShareExpHKD, wTotalExpHKD, wCardExpHKD, wTotalCardExpHKD, wDeductCardExpRatio,
					 wSharePointHKD_OS, wNonSharePointHKD_OS, wPointNotAllowToDeductCardExp)
				Select p.wAgentCodeIn, p.wLocationGrp, p.wSharePointHKD, p.wNonSharePointHKD, (p.wSharePointHKD + p.wNonSharePointHKD) as wTotalPointHKD,
						e.wShareExpHKD, e.wNonShareExpHKD, (e.wShareExpHKD + e.wNonShareExpHKD) as wTotalExpHKD, 
						wCardExp as wCardExpHKD, wCardExp as wTotalCardExpHKD, 0 as wDeductCardExpRatio, 
						0 as wSharePointHKD_OS, 0 as wNonSharePointHKD_OS, wPointNotAllowToDeductCardExp
					From ctePoint p
					inner Join cteExp e on e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
			---
			SET @sDeduct_ExpCompareCount = isnull((Select count(*) from #sDeduct_ExpCompareList),0)
			---
	 --select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
	--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end

			-----------------------------------------------------------------
			SET @sLoopExpTypeStart = 1
			-----------------------------------------------------------------
			-- 通用積分 - Expense (永利消費) (負積分 + 前欠消費 + 本月消費)
			WHILE @sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0
			BEGIN
				
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm
				-----
				INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wPointShare, wPointNonShare, wDeductPointRatio, wDeductCardExpRatio, wCurrCode, wFxRate,wType)
				SELECT 	ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),b.wRID,  b.wAgentCodeIn, b.wLocationGrp, 
						(b.wDrinkShare - b.wDrinkShareSettle), 0 as wPointNonShare,
						1 as wDeductPointRatio, 1 as wDeductCardExpRatio,
						b.wCurrCode, b.wFxRateLocalToHKD_Point as wFxRate,b.wType
					From #sDeduct_ExpCompareList e 
						inner join #sPointSummaryList b on b.wAgentCodeIn=e.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
						LEFT JOIN #sSettleCurrPriorityList sscpl
							ON b.wLocationGrp = sscpl.wLocationGrp_Source
								AND sscpl.wType = 'POINT'
								AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
								AND sscpl.wCurrCode = b.wCurrCode
								AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					Where b.wType In ('BONUS_POINT')
							And (b.wDrinkShare - b.wDrinkShareSettle) >0
							And ((@sLoopExpTypeStart = 1 And e.wSharePointHKD > 0 And e.wNonShareExpHKD > 0))	-- 用通用積分扣永利消費							
					Order by b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)

				----- Expense ---------------------------------------
				-- [負積分>前欠消費>本月消費 And 通用>永利]	
				TRUNCATE TABLE #sLoopExpDtl			
				-----
				INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp,wType,wExpGroup)
					SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn, e.wPriority, e.wRecordRID), 
							e.wRID, e.wAgentCodeIn, 0 as wExpShare, 
							(e.wExpNonShare - e.wExpNonShareSettle) as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, e.wDrinkGrp as wDrinkGrp, e.wCurrCode, 
							e.wFxRateLocalToHKD_Exp as wFxRate, e.wLocationGrp,e.wType,''
						From #sExpSummaryList e
						Where --e.wAgentCodeIn = @sPointAgentCodeIn AND e.wLocationGrp  = @sLoopComboDecLocationGrp
								e.wAgentCodeIn In (Select wAgentCodeIn From #sDeduct_ExpCompareList)
								And e.wLocationGrp = @sLoopComboDecLocationGrp
								And e.wType In ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP') And e.wFreeExp='N' And e.wExpGroup != 'UO'
								And (e.wExpNonShare - e.wExpNonShareSettle) > 0
								And (e.wExpTypeDeductPriority = 2)	-- hardcode get ExpNonShare
						Order by e.wAgentCodeIn, e.wPriority, e.wRecordRID
				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

	--select @sLoopExpTypeStart
	--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
	--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList

				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm
				SET @sLoopPointCommStart = 1
				WHILE @sLoopPointCommStart <= @sLoopPointCommCount
				BEGIN
				
					SELECT @sPointRid = wRID,  @sPointAgentCodeIn = wAgentCodeIn, @sPointShare = wPointShare, @sPointNonShare = wPointNonShare, @sPointLocationGrp = wLocationGrp, 
							@sCardExp_PointRatio = wDeductPointRatio, @sCardExp_ExpRatio = wDeductCardExpRatio, @sPointCurrCode = wCurrCode,@sPointType = LTRIM(RTRIM(wType))
						
						FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
					Set @sPointShareRemain = @sPointShare;
					Set @sPointNonShareRemain = @sPointNonShare;

					-----------------------------------------------------
					SET @sLoopExpDtlStart = (Select top 1 wRowID From #sLoopExpDtl 
											Where wAgentCodeIn=@sPointAgentCodeIn And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
											Order by wRowID)
					--SET @sLoopExpDtlStart = 1
					WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
					BEGIN		
						SELECT @sExpRid = wRID, @sExpAgentCodeIn = wAgentCodeIn, @sExpShare = (wExpShare-wExpShareSettle) * isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpNonShare = (wExpNonShare-wExpNonShareSettle) * isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode, @sExpFinalRate = isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpLocationGrp = wLocationGrp ,@sExpType = LTRIM(RTRIM(wType)),@sExpGroup = wExpGroup
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = @sPointCurrCode
							 WHERE wRowID = @sLoopExpDtlStart
						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sDrinkNormalDeduct=0;
						------------------------------------
						IF (@sPointShareRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn) BREAK;						
						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)	
						IF (@sPointCurrCode=@sExpCurrCode) BEGIN
							SET @sExpFinalRate = 1
						END						
						SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio 
						------------------------------------
						IF (@sPointShareRemain > 0 AND @sExpNonShare > 0) 
						BEGIN
							SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
							SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
							--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointShareRemain END);
							Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct /@sCardExp_ExpRatio/@sExpFinalRate) Where wRID = @sExpRid;	
										
							--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct /@sPointFinalRatio Where wRID = @sPointRid;
							Update #sLoopExpDtl SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct /@sExpFinalRate) Where wRID = @sExpRid;
							SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
							SET @sPointShareRemain = ROUND(@sPointShareRemain /@sPointFinalRatio,10);
						END
						------------------------------------
						IF (@sDrinkNormalDeduct<>0) BEGIN
						SET @sRelateKeyTmp = 'H_Point_'+ CAST (@sPointAgentCodeIn AS VARCHAR(20)) +   '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' +  @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(0 AS VARCHAR(1)) +  '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' +  @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' +  CAST(@sExpFinalRate AS  VARCHAR(18))
							IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
								wRelateKeyTmp = @sRelateKeyTmp
								AND wTranType = 'H_PointDePoint') = 1 BEGIN 
								UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + @sDrinkNormalDeduct /@sPointFinalRatio
								WHERE 
								wRelateKeyTmp = @sRelateKeyTmp
								AND wTranType = 'H_PointDePoint'
							END
							ELSE BEGIN
	-- print Round(@sDrinkNormalDeduct /@sPointFinalRatio,0,1)
								INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp) 
								VALUES
								--('H_PointDePoint', @sPointAgentCodeIn, @sPointCurrCode, Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1), @sPointLocationGrp, @sExpLocationGrp,@sPointCurrCode, @sExpFinalRate,0,@sPointType,
								('H_PointDePoint', @sPointAgentCodeIn, @sPointCurrCode, @sDrinkNormalDeduct /@sPointFinalRatio, @sPointLocationGrp, @sExpLocationGrp,@sPointCurrCode, @sExpFinalRate,0,@sPointType,
								@sRelateKeyTmp
								)
							END
							---
							IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
								wRelateKeyTmp = @sRelateKeyTmp
								AND wTranType = 'H_PointDeExp') = 1 BEGIN 
								UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  (@sDrinkNormalDeduct /@sCardExp_ExpRatio/ @sExpFinalRate)
								WHERE 
								wRelateKeyTmp = @sRelateKeyTmp
								AND wTranType = 'H_PointDeExp'
							END
							ELSE BEGIN
								INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp)
								VALUES
								('H_PointDeExp', @sPointAgentCodeIn, @sPointCurrCode, (@sDrinkNormalDeduct /@sCardExp_ExpRatio/@sExpFinalRate), @sExpLocationGrp, @sPointLocationGrp,@sExpCurrCode,@sExpFinalRate,1,@sExpType,
								@sRelateKeyTmp)
							END
						END
						---
						SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
					END;			
					---
					SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
				END;
				---
				SET  @sLoopExpTypeStart =  @sLoopExpTypeStart + 1;
			END
			
		END
        
		BEGIN /* Step 05C1 Point 5 - 贈送積分扣(本月卡消費) */ 
			TRUNCATE TABLE #sDeduct_ExpCompareList
			-- Create #sDeduct_ExpCompareList
			;WITH ctePoint
			AS (
				SELECT b.wAgentCodeIn,
					b.wLocationGrp,
					sum((b.wDrinkMix - b.wDrinkMixSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wMixPointHKD -- 1:1 or 8折 (for global point)
				FROM #sPointSummaryList b
				LEFT JOIN #sCurrList cl
					ON b.wCurrCode = cl.wCurr
						AND cl.wToCurr = 'HKD'
				WHERE wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
				GROUP BY b.wAgentCodeIn,
					b.wLocationGrp
				),
			cteExp
			AS (
				SELECT e.wAgentCodeIn,
					e.wLocationGrp,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
					SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
					SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
				FROM #sExpSummaryList e
				INNER JOIN (
					SELECT wAgentCodeIn
					FROM ctePoint
					GROUP BY wAgentCodeIn
					) p
					ON p.wAgentCodeIn = e.wAgentCodeIn
				WHERE e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wExpGroup = 'UO'
				GROUP BY e.wAgentCodeIn,
					e.wLocationGrp
				)
			INSERT INTO #sDeduct_ExpCompareList (
				wAgentCodeIn,
				wLocationGrp,
				wMixPointHKD,
				wTotalPointHKD,
				wShareExpHKD,
				wNonShareExpHKD,
				wTotalExpHKD,
				wCardExpHKD,
				wTotalCardExpHKD,
				wDeductCardExpRatio,
				wMixPointHKD_OS
				)
			SELECT p.wAgentCodeIn,
				p.wLocationGrp,
				p.wMixPointHKD,
				p.wMixPointHKD AS wTotalPointHKD,
				e.wShareExpHKD,
				e.wNonShareExpHKD,
				(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
				wCardExp AS wCardExpHKD,
				wCardExp AS wTotalCardExpHKD,
				0 AS wDeductCardExpRatio,
				(CASE WHEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD > 0 THEN p.wMixPointHKD - e.wShareExpHKD - e.wNonShareExpHKD ELSE 0 END) AS wMixPointHKD_OS
			FROM ctePoint p
			INNER JOIN cteExp e
				ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp

			-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
			UPDATE p
			SET wDeductPointRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
				wDeductCardExpRatio = (CASE WHEN p.wMixPointHKD_OS >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
			FROM #sDeduct_ExpCompareList p

			---
			UPDATE p
			SET wDeductPointRatio = @sDeductCardExpRatio,
				wDeductCardExpRatio = 1
			FROM #sDeduct_ExpCompareList p
			WHERE p.wDeductPointRatio = 1
				AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0

			---
			SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
			---
			--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
			--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1

			-----------------------------------------------------------------
			-- 贈送積分 - 卡消費 [卡消費 And 通用>永利]	
			WHILE (@sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0)
			BEGIN
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm

				-----
				INSERT INTO #sLoopPointComm (
					wRowID,
					wRID,
					wAgentCodeIn,
					wLocationGrp,
					wPointMix,
					wDeductPointRatio,
					wDeductCardExpRatio,
					wCurrCode,
					wFxRate,
					wType
					)
				SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
					b.wRID,
					b.wAgentCodeIn,
					b.wLocationGrp,
					(b.wDrinkMix - b.wDrinkMixSettle),
					e.wDeductPointRatio AS wDeductPointRatio,
					e.wDeductCardExpRatio AS wDeductCardExpRatio,
					b.wCurrCode,
					b.wFxRateLocalToHKD_Point AS wFxRate,
					'BONUS_POINT'
				FROM #sDeduct_ExpCompareList e
				INNER JOIN #sPointSummaryList b
					ON b.wAgentCodeIn = e.wAgentCodeIn
						AND b.wLocationGrp = e.wLocationGrp
				LEFT JOIN #sSettleCurrPriorityList sscpl
					ON b.wLocationGrp = sscpl.wLocationGrp_Source
						AND sscpl.wType = 'POINT'
						AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
						AND sscpl.wCurrCode = b.wCurrCode
				WHERE b.wType = 'BONUS_POINT'
					AND (b.wDrinkMix - b.wDrinkMixSettle) > 0
				ORDER BY b.wAgentCodeIn,
					b.wExpirePeriod,
					b.wPriority,
					ISNULL(sscpl.wPriority, 9)

				----- Expense ---------------------------------------
				-- [卡消費 And 通用>永利]	
				TRUNCATE TABLE #sLoopExpDtl

				-----
				INSERT INTO #sLoopExpDtl (
					wRowID,
					wRID,
					wAgentCodeIn,
					wExpShare,
					wExpNonShare,
					wExpShareSettle,
					wExpNonShareSettle,
					wDrinkGrp,
					wCurrCode,
					wFxRate,
					wLocationGrp,
					wExpTypeDeductPriority,
					wType,
					wExpGroup
					)
				SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
					e.wRID,
					e.wAgentCodeIn,
					(e.wExpShare - e.wExpShareSettle) AS wExpShare,
					(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
					0 AS wExpShareSettle,
					0 AS wExpNonShareSettle,
					e.wDrinkGrp AS wDrinkGrp,
					e.wCurrCode,
					e.wFxRateLocalToHKD_Exp AS wFxRate,
					e.wLocationGrp,
					wExpTypeDeductPriority,
					e.wType,
					e.wExpGroup
				FROM #sExpSummaryList e
				WHERE e.wAgentCodeIn IN (
						SELECT wAgentCodeIn
						FROM #sDeduct_ExpCompareList
						)
					AND e.wLocationGrp = @sLoopComboDecLocationGrp
					AND e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
					AND e.wFreeExp = 'N'
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0	
					AND e.wExpGroup = 'UO'	
				ORDER BY e.wAgentCodeIn,
					e.wExpTypeDeductPriority,
					e.wPriority,
					e.wRecordRID

				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm

				SET @sLoopPointCommStart = 1

				WHILE (@sLoopPointCommStart <= @sLoopPointCommCount)
				BEGIN
					SELECT @sPointRid = wRID,
						@sPointAgentCodeIn = wAgentCodeIn,
						@sPointMix = wPointMix,
						@sPointLocationGrp = wLocationGrp,
						@sCardExp_PointRatio = wDeductPointRatio,
						@sCardExp_ExpRatio = wDeductCardExpRatio,
						@sPointCurrCode = wCurrCode,
						@sPointType = LTRIM(RTRIM(wType))
					FROM #sLoopPointComm
					WHERE wRowID = @sLoopPointCommStart

					SET @sPointMixRemain = @sPointMix;
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (
							SELECT TOP 1 wRowID
							FROM #sLoopExpDtl
							WHERE wAgentCodeIn = @sPointAgentCodeIn
								AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
							ORDER BY wRowID
							)

					--SET @sLoopExpDtlStart = 1				
					WHILE (@sLoopExpDtlStart <= @sLoopExpDtlCount)
					BEGIN
						SELECT @sExpRid = wRID,
							@sExpAgentCodeIn = wAgentCodeIn,
							@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpShare_Org = (wExpShare - wExpShareSettle),
							@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
							@sExpDrinkGrp = wDrinkGrp,
							@sExpCurrCode = wCurrCode,
							@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
							@sExpLocationGrp = wLocationGrp,
							@sExpTypeDeductPriority = wExpTypeDeductPriority,
							@sExpType = LTRIM(RTRIM(wType)),
							@sExpGroup = wExpGroup
						FROM #sLoopExpDtl b
						LEFT JOIN #sCurrList cl
							ON b.wCurrCode = cl.wCurr
								AND cl.wToCurr = @sPointCurrCode
						WHERE wRowID = @sLoopExpDtlStart

						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sDrinkNormalDeduct = 0;
						------------------------------------
						SET @sCardExp_PointRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_PointRatio ELSE 1 END)
						SET @sCardExp_ExpRatio = (CASE WHEN @sExpTypeDeductPriority = 3 THEN @sCardExp_ExpRatio ELSE 1 END)

						------------------------------------
						IF (@sPointMixRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
							BREAK;

						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
						IF (@sPointCurrCode = @sExpCurrCode)
						BEGIN
							--SET @sPointFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
							SET @sExpFinalRate = 1
						END

						SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio

						------------------------------------
						IF (@sPointMixRemain > 0 AND @sExpShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain
							SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct/@sPointFinalRatio ,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sExpFinalRate / @sCardExp_ExpRatio) / @sExpFinalRate END)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain, 10);-- remain revert base on FinalRatio (the real value used)						
						END
								---
						ELSE IF (@sPointMixRemain > 0 AND @sExpNonShare > 0)
						BEGIN
							SET @sPointMixRemain = @sPointMixRemain * @sPointFinalRatio
							SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
							--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointMixRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointMixRemain,@sPointRound,1) END);
							SET @sDrinkNormalDeduct = (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointMixRemain END);

							UPDATE #sExpSummaryList
							SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointMixRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
							WHERE wRID = @sExpRid;

							--UPDATE #sPointSummaryList Set wDrinkMixSettle = wDrinkMixSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
							UPDATE #sPointSummaryList
							SET wDrinkMixSettle = wDrinkMixSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
							WHERE wRID = @sPointRid;

							UPDATE #sLoopExpDtl
							SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
							WHERE wRID = @sExpRid;

							SET @sPointMixRemain = @sPointMixRemain - @sDrinkNormalDeduct;
							SET @sPointMixRemain = Round(@sPointMixRemain / @sPointFinalRatio, 10);
						END

						------------------------------------
						--IF (@sLoopIsGlobalDeduct = 'Y' And @sDrinkNormalDeduct<>0) BEGIN
						IF (@sDrinkNormalDeduct <> 0)
						BEGIN
							SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + '3_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))

							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wTranType = 'H_PointDePoint'
									AND wRelateKeyTmp = @sRelateKeyTmp
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDePoint',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sPointFinalRatio,
									@sPointLocationGrp,
									@sExpLocationGrp,
									@sPointCurrCode,
									@sExpFinalRate,
									@sPointDrinkGrp,
									@sPointType,
									@sRelateKeyTmp
									)
							END

							---
							IF (
									SELECT COUNT(*)
									FROM #sRollCommissionDtlSum
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
									) = 1
							BEGIN
								UPDATE #sRollCommissionDtlSum
								SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp'
							END
							ELSE
							BEGIN
								INSERT INTO #sRollCommissionDtlSum (
									wTranType,
									wAgentCodeIn,
									wSettleCurrCode,
									wSettleComm,
									wLocationGrp,
									wRelateSettleLocationGrp,
									wCurrCode,
									wFxRateCurrToSettle,
									wDrinkGrp,
									wProcessType,
									wRelateKeyTmp
									)
								VALUES (
									'H_PointDeExp',
									@sPointAgentCodeIn,
									@sPointCurrCode,
									@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate,
									@sExpLocationGrp,
									@sPointLocationGrp,
									@sExpCurrCode,
									@sExpFinalRate,
									@sExpDrinkGrp,
									@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									@sRelateKeyTmp
									)
							END
						END

						---
						SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
					END;

					---
					SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
				END;

				---
				SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
			END
			
		END

		SET @sLoopComboStart = @sLoopComboStart + 1;
	END
	
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-05C1-END'
		PRINT convert(VARCHAR(30), getdate(), 121);
	END
	--------------------------------------------------------------------------------------
	/***************************************************
	step 05D1 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
			  -> Step 05D1 Point 1 - 過期積分#2 扣(負積分 + 前欠消費)
			  -> Step 05D1 Point 2 - 過期積分#2 扣(前欠卡消費)
			  -> Step 05D1 Point 3 - 過期積分#2 扣(本月消費 + B分消費)
			  -> Step 05D1 Point 4 - 過期積分#2 扣(永利用大)
			  -> Step 05D1 Point 5 - 過期積分#2 扣(本月卡消費)
				 (base on wDrinkDeductPriority) (通用>永利)

	step 05D2 -> Create #sDeduct_ExpCompareList (Local And Global Location Deduct)
			  -> Step 05D2 Point 1 - 未過期積分#2 扣(負積分 + 前欠消費) 
			  -> Step 05D2 Point 2 - 未過期積分#2 扣(前欠卡消費)
			  -> Step 05D2 Point 3 - 未過期積分#2 扣(本月消費 + B分消費) 
			  -> Step 05D2 Point 4 - 未過期積分#2 扣(永利用大) 
			  -> Step 05D2 Point 5 - 未過期積分#2 扣(本月卡消費) 
				 (base on wDrinkDeductPriority) (通用>永利)		 				
	****************************************************/
	--------------------------------------------------------------------------------------
	SET @sLoopPointTypeCount = 1 -- 1 = "本月過期分" || 2 = "未過期積分"
	WHILE (@sLoopPointTypeCount <= 2)
	BEGIN
		UPDATE gp
		SET wSrcSeqId = NULL
		FROM #sLocationGrpPriorityList gp
	
		UPDATE gp
		SET wSrcSeqId = gp2.wSrcSeqId
		FROM #sLocationGrpPriorityList gp
		INNER JOIN (
			SELECT (
					ROW_NUMBER() OVER (
						ORDER BY gp.wComboSetNo,
							gp.wComboType,
							gp.wLocPointDeductPriority,
							gp.wDeLocPointDeductPriority
						)
					) AS wSrcSeqId,
				wRowId
			FROM #sLocationGrpPriorityList gp
			WHERE wComboType IN ('LC', 'GC-GP')
			) AS gp2
			ON gp2.wRowId = gp.wRowId
	
		---
		SELECT @sLoopComboCount = COUNT(*)
		FROM #sLocationGrpPriorityList
		WHERE wComboType IN ('LC', 'GC-GP')
	
		SET @sLoopComboStart = 1
	
		WHILE @sLoopComboStart <= @sLoopComboCount
		BEGIN
			SELECT @sLoopComboType = wComboType,
				@sLoopIsGlobalDeduct = wIsGlobalDeduct,
				@sLoopComboLocationGrp = wLocationGrp,
				@sLoopComboDecLocationGrp = wDeductLocationGrp,
				@sLoopComboPointDeductRatio = wDeLocGlobalPointDeductRatio
			FROM #sLocationGrpPriorityList
			WHERE wSrcSeqId = @sLoopComboStart
	
			BEGIN /* Point 1 - (過期積分(1), 未過期積分(2))扣(負積分 + 前欠消費) */
				TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;WITH ctePoint
				AS (
					SELECT b.wAgentCodeIn,
						b.wLocationGrp,
						sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD, -- 1:1 or 8折 (for global point)
						sum((b.wDrinkNonShare - b.wDrinkNonShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD,
						sum((CASE WHEN b.wAllowToDeductCardExp = 'N' THEN (b.wDrinkShare - b.wDrinkShareSettle) ELSE 0 END) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
					FROM #sPointSummaryList b
					LEFT JOIN #sCurrList cl
						ON b.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
					WHERE wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND b.wLocationGrp = @sLoopComboLocationGrp
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					GROUP BY b.wAgentCodeIn,
						b.wLocationGrp
					),
				cteExp
				AS (
					SELECT e.wAgentCodeIn,
						e.wLocationGrp,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
						SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
					FROM #sExpSummaryList e
					INNER JOIN (
						SELECT wAgentCodeIn
						FROM ctePoint
						GROUP BY wAgentCodeIn
						) p
						ON p.wAgentCodeIn = e.wAgentCodeIn
					WHERE e.wType IN ('BF_EXP', 'NEGPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wExpGroup <> 'UO'
					GROUP BY e.wAgentCodeIn,
						e.wLocationGrp
					)
				INSERT INTO #sDeduct_ExpCompareList (
					wAgentCodeIn,
					wLocationGrp,
					wSharePointHKD,
					wNonSharePointHKD,
					wTotalPointHKD,
					wShareExpHKD,
					wNonShareExpHKD,
					wTotalExpHKD,
					wCardExpHKD,
					wTotalCardExpHKD,
					wDeductCardExpRatio,
					wSharePointHKD_OS,
					wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
					)
				SELECT p.wAgentCodeIn,
					p.wLocationGrp,
					p.wSharePointHKD,
					p.wNonSharePointHKD,
					(p.wSharePointHKD + p.wNonSharePointHKD) AS wTotalPointHKD,
					e.wShareExpHKD,
					e.wNonShareExpHKD,
					(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
					wCardExp AS wCardExpHKD,
					wCardExp AS wTotalCardExpHKD,
					0 AS wDeductCardExpRatio,
					(CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD ELSE 0 END) AS wSharePointHKD_OS,
					(CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD ELSE 0 END) AS wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
				FROM ctePoint p
				INNER JOIN cteExp e
					ON e.wAgentCodeIn = p.wAgentCodeIn

				---
				SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
				---
				-----------------------------------------------------------------		
				SET @sLoopExpTypeStart = 1
	
				-----------------------------------------------------------------
				-- 過期積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
				WHILE @sLoopExpTypeStart <= 3
					AND @sDeduct_ExpCompareCount > 0
				BEGIN
					--PRINT 'LOOP'
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
	
					-----
					INSERT INTO #sLoopPointComm (
						wRowID,
						wRID,
						wAgentCodeIn,
						wLocationGrp,
						wPointShare,
						wPointNonShare,
						wDeductPointRatio,
						wDeductCardExpRatio,
						wCurrCode,
						wFxRate,
						wType,
						wDrinkGrp
						)
					SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
						b.wRID,
						b.wAgentCodeIn,
						b.wLocationGrp,
						(b.wDrinkShare - b.wDrinkShareSettle),
						(b.wDrinkNonShare - b.wDrinkNonShareSettle),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio ELSE 1 END),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio ELSE 1 END),
						b.wCurrCode,
						b.wFxRateLocalToHKD_Point AS wFxRate,
						b.wType,
						b.wDrinkGrp
					FROM #sDeduct_ExpCompareList e
					INNER JOIN #sPointSummaryList b
						ON b.wAgentCodeIn = e.wAgentCodeIn
							AND b.wLocationGrp = e.wLocationGrp
					LEFT JOIN #sSettleCurrPriorityList sscpl
						ON b.wLocationGrp = sscpl.wLocationGrp_Source
							AND sscpl.wType = 'POINT'
							AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
							AND sscpl.wCurrCode = b.wCurrCode
					WHERE b.wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND (
								(
								@sLoopExpTypeStart = 1
								AND e.wSharePointHKD > 0
								AND e.wShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 2
								AND e.wNonSharePointHKD > 0
								AND e.wNonShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 3
								AND b.wAllowToDeductCardExp = 'Y'
								AND e.wSharePointHKD > 0
								AND e.wTotalCardExpHKD > 0
								)
							)
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					ORDER BY b.wAgentCodeIn,
						b.wExpirePeriod,
						b.wPriority,
						ISNULL(sscpl.wPriority, 9)
	
					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 通用>永利]	
					TRUNCATE TABLE #sLoopExpDtl
	
					-----
					INSERT INTO #sLoopExpDtl (
						wRowID,
						wRID,
						wAgentCodeIn,
						wExpShare,
						wExpNonShare,
						wExpShareSettle,
						wExpNonShareSettle,
						wDrinkGrp,
						wCurrCode,
						wFxRate,
						wLocationGrp,
						wType,
						wExpGroup
						)
					SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
						e.wRID,
						e.wAgentCodeIn,
						(e.wExpShare - e.wExpShareSettle) AS wExpShare,
						(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
						0 AS wExpShareSettle,
						0 AS wExpNonShareSettle,
						e.wDrinkGrp AS wDrinkGrp,
						e.wCurrCode,
						e.wFxRateLocalToHKD_Exp AS wFxRate,
						e.wLocationGrp,
						e.wType,
						wExpGroup
					FROM #sExpSummaryList e
					WHERE e.wAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sDeduct_ExpCompareList
							)
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wType IN ('BF_EXP', 'NEGPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND (e.wExpTypeDeductPriority = @sLoopExpTypeStart)
						AND e.wExpGroup <> 'UO'
					ORDER BY e.wAgentCodeIn,
						e.wExpTypeDeductPriority,
						e.wPriority,
						e.wRecordRID
	
					-----
					SELECT @sLoopExpDtlCount = COUNT(*)
					FROM #sLoopExpDtl
	
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					SELECT @sLoopPointCommCount = COUNT(*)
					FROM #sLoopPointComm
	
					SET @sLoopPointCommStart = 1
	
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
					BEGIN
						SELECT @sPointRid = wRID,
							@sPointAgentCodeIn = wAgentCodeIn,
							@sPointShare = wPointShare,
							@sPointNonShare = wPointNonShare,
							@sPointLocationGrp = wLocationGrp,
							@sCardExp_PointRatio = wDeductPointRatio,
							@sCardExp_ExpRatio = wDeductCardExpRatio,
							@sPointCurrCode = wCurrCode,
							@sPointType = LTRIM(RTRIM(wType)),
							@sPointDrinkGrp = wDrinkGrp
						FROM #sLoopPointComm
						WHERE wRowID = @sLoopPointCommStart
	
						--select @sLoopPointCommStart
						--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
						SET @sPointShareRemain = @sPointShare;
						SET @sPointNonShareRemain = @sPointNonShare;
						-----------------------------------------------------
						SET @sLoopExpDtlStart = (
								SELECT TOP 1 wRowID
								FROM #sLoopExpDtl
								WHERE wAgentCodeIn = @sPointAgentCodeIn
									AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
								ORDER BY wRowID
								)
	
						--SET @sLoopExpDtlStart = 1
						WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
						BEGIN
							SELECT @sExpRid = wRID,
								@sExpAgentCodeIn = wAgentCodeIn,
								@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpShare_Org = (wExpShare - wExpShareSettle),
								@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
								@sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode,
								@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpLocationGrp = wLocationGrp,
								@sExpType = LTRIM(RTRIM(wType)),
								@sExpGroup = wExpGroup
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl
								ON b.wCurrCode = cl.wCurr
									AND cl.wToCurr = @sPointCurrCode
							WHERE wRowID = @sLoopExpDtlStart
	
							--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							SET @sDrinkNormalDeduct = 0;
	
							------------------------------------
							IF ((@sPointShareRemain + @sPointNonShareRemain) = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
								BREAK;
	
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
							IF (@sPointCurrCode = @sExpCurrCode)
							BEGIN
								SET @sExpFinalRate = 1
							END
	
							SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio
	
							------------------------------------
							IF (@sPointShareRemain > 0 AND @sExpShare > 0)
							BEGIN
								SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
								SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare ELSE @sPointShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
								SET @sPointShareRemain = Round(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
							END
									---
							ELSE IF (@sPointNonShareRemain > 0 AND @sExpNonShare > 0)
							BEGIN
								SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio
								SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointNonShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
								SET @sPointNonShareRemain = Round(@sPointNonShareRemain / @sPointFinalRatio, 10);
							END
	
							------------------------------------
							IF (@sDrinkNormalDeduct <> 0)
							BEGIN
								SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))
	
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDePoint'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelateKeyTmp
										)
									VALUES (
										'H_PointDePoint',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										@sDrinkNormalDeduct / @sPointFinalRatio,
										@sPointLocationGrp,
										@sExpLocationGrp,
										@sPointCurrCode,
										@sExpFinalRate,
										@sPointDrinkGrp,
										@sPointType,
										@sRelateKeyTmp
										)
								END
	
								---
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDeExp'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelatekeyTmp
										)
									VALUES (
										'H_PointDeExp',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										(@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate),
										@sExpLocationGrp,
										@sPointLocationGrp,
										@sExpCurrCode,
										@sExpFinalRate,
										@sExpDrinkGrp,
										@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
										@sRelateKeyTmp
										)
								END
							END
	
							---
							SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
						END;
	
						---
						SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
					END;
	
					---
					SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
				END
				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
				--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
		END

			BEGIN /* Point 2 - (過期積分(1), 未過期積分(2))扣(前欠卡消費) */
				TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;WITH ctePoint
				AS (
					SELECT b.wAgentCodeIn,
						b.wLocationGrp,
						sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD, -- 1:1 or 8折 (for global point)
						sum((b.wDrinkNonShare - b.wDrinkNonShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD,
						sum((CASE WHEN b.wAllowToDeductCardExp = 'N' THEN (b.wDrinkShare - b.wDrinkShareSettle) ELSE 0 END) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
					FROM #sPointSummaryList b
					LEFT JOIN #sCurrList cl
						ON b.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
					WHERE wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND b.wLocationGrp = @sLoopComboLocationGrp
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					GROUP BY b.wAgentCodeIn,
						b.wLocationGrp
					),
				cteExp
				AS (
					SELECT e.wAgentCodeIn,
						e.wLocationGrp,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
						SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
					FROM #sExpSummaryList e
					INNER JOIN (
						SELECT wAgentCodeIn
						FROM ctePoint
						GROUP BY wAgentCodeIn
						) p
						ON p.wAgentCodeIn = e.wAgentCodeIn
					WHERE e.wType IN ('BF_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wExpGroup = 'UO'
					GROUP BY e.wAgentCodeIn,
						e.wLocationGrp
					)
				INSERT INTO #sDeduct_ExpCompareList (
					wAgentCodeIn,
					wLocationGrp,
					wSharePointHKD,
					wNonSharePointHKD,
					wTotalPointHKD,
					wShareExpHKD,
					wNonShareExpHKD,
					wTotalExpHKD,
					wCardExpHKD,
					wTotalCardExpHKD,
					wDeductCardExpRatio,
					wSharePointHKD_OS,
					wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
					)
				SELECT p.wAgentCodeIn,
					p.wLocationGrp,
					p.wSharePointHKD,
					p.wNonSharePointHKD,
					(p.wSharePointHKD + p.wNonSharePointHKD) AS wTotalPointHKD,
					e.wShareExpHKD,
					e.wNonShareExpHKD,
					(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
					wCardExp AS wCardExpHKD,
					wCardExp AS wTotalCardExpHKD,
					0 AS wDeductCardExpRatio,
					(CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD ELSE 0 END) AS wSharePointHKD_OS,
					(CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD ELSE 0 END) AS wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
				FROM ctePoint p
				INNER JOIN cteExp e
					ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
	
				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
				UPDATE p
				SET wDeductPointRatio = (CASE WHEN (p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp) >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
					wDeductCardExpRatio = (CASE WHEN (p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp) >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
				FROM #sDeduct_ExpCompareList p
	
				---
				UPDATE p
				SET wDeductPointRatio = @sDeductCardExpRatio,
					wDeductCardExpRatio = 1
				FROM #sDeduct_ExpCompareList p
				WHERE p.wDeductPointRatio = 1
					AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
	
				---
				SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--select * from #sDeduct_ExpCompareList;
				--PRINT 'LOOP BEFORE'
				-----------------------------------------------------------------		
				SET @sLoopExpTypeStart = 1
	
				-----------------------------------------------------------------
				-- 積分 - 卡消費 [卡消費 And 通用>永利]	
				WHILE @sLoopExpTypeStart <= 3
					AND @sDeduct_ExpCompareCount > 0
				BEGIN
					--PRINT 'LOOP'
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
	
					-----
					INSERT INTO #sLoopPointComm (
						wRowID,
						wRID,
						wAgentCodeIn,
						wLocationGrp,
						wPointShare,
						wPointNonShare,
						wDeductPointRatio,
						wDeductCardExpRatio,
						wCurrCode,
						wFxRate,
						wType,
						wDrinkGrp
						)
					SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
						b.wRID,
						b.wAgentCodeIn,
						b.wLocationGrp,
						(b.wDrinkShare - b.wDrinkShareSettle),
						(b.wDrinkNonShare - b.wDrinkNonShareSettle),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio ELSE 1 END),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio ELSE 1 END),
						b.wCurrCode,
						b.wFxRateLocalToHKD_Point AS wFxRate,
						b.wType,
						b.wDrinkGrp
					FROM #sDeduct_ExpCompareList e
					INNER JOIN #sPointSummaryList b
						ON b.wAgentCodeIn = e.wAgentCodeIn
							AND b.wLocationGrp = e.wLocationGrp
					LEFT JOIN #sSettleCurrPriorityList sscpl
						ON b.wLocationGrp = sscpl.wLocationGrp_Source
							AND sscpl.wType = 'POINT'
							AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
							AND sscpl.wCurrCode = b.wCurrCode
					WHERE b.wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND (
								(
								@sLoopExpTypeStart = 1
								AND e.wSharePointHKD > 0
								AND e.wShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 2
								AND e.wNonSharePointHKD > 0
								AND e.wNonShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 3
								AND b.wAllowToDeductCardExp = 'Y'
								AND e.wSharePointHKD > 0
								AND e.wTotalCardExpHKD > 0
								)
							)
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					ORDER BY b.wAgentCodeIn,
						b.wExpirePeriod,
						b.wPriority,
						ISNULL(sscpl.wPriority, 9)
	
					----- Expense ---------------------------------------
					-- [卡消費 And 通用>永利]	
					TRUNCATE TABLE #sLoopExpDtl
	
					-----
					INSERT INTO #sLoopExpDtl (
						wRowID,
						wRID,
						wAgentCodeIn,
						wExpShare,
						wExpNonShare,
						wExpShareSettle,
						wExpNonShareSettle,
						wDrinkGrp,
						wCurrCode,
						wFxRate,
						wLocationGrp,
						wType,
						wExpGroup
						)
					SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
						e.wRID,
						e.wAgentCodeIn,
						(e.wExpShare - e.wExpShareSettle) AS wExpShare,
						(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
						0 AS wExpShareSettle,
						0 AS wExpNonShareSettle,
						e.wDrinkGrp AS wDrinkGrp,
						e.wCurrCode,
						e.wFxRateLocalToHKD_Exp AS wFxRate,
						e.wLocationGrp,
						e.wType,
						wExpGroup
					FROM #sExpSummaryList e
					WHERE e.wAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sDeduct_ExpCompareList
							)
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wType IN ('BF_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND (e.wExpTypeDeductPriority = @sLoopExpTypeStart)
						AND e.wExpGroup = 'UO'
					ORDER BY e.wAgentCodeIn,
						e.wExpTypeDeductPriority,
						e.wPriority,
						e.wRecordRID
	
					-----
					SELECT @sLoopExpDtlCount = COUNT(*)
					FROM #sLoopExpDtl
	
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					SELECT @sLoopPointCommCount = COUNT(*)
					FROM #sLoopPointComm
	
					SET @sLoopPointCommStart = 1
	
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
					BEGIN
						SELECT @sPointRid = wRID,
							@sPointAgentCodeIn = wAgentCodeIn,
							@sPointShare = wPointShare,
							@sPointNonShare = wPointNonShare,
							@sPointLocationGrp = wLocationGrp,
							@sCardExp_PointRatio = wDeductPointRatio,
							@sCardExp_ExpRatio = wDeductCardExpRatio,
							@sPointCurrCode = wCurrCode,
							@sPointType = LTRIM(RTRIM(wType)),
							@sPointDrinkGrp = wDrinkGrp
						FROM #sLoopPointComm
						WHERE wRowID = @sLoopPointCommStart
	
						--select @sLoopPointCommStart
						--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
						SET @sPointShareRemain = @sPointShare;
						SET @sPointNonShareRemain = @sPointNonShare;
						-----------------------------------------------------
						SET @sLoopExpDtlStart = (
								SELECT TOP 1 wRowID
								FROM #sLoopExpDtl
								WHERE wAgentCodeIn = @sPointAgentCodeIn
									AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
								ORDER BY wRowID
								)
	
						--SET @sLoopExpDtlStart = 1
						WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
						BEGIN
							SELECT @sExpRid = wRID,
								@sExpAgentCodeIn = wAgentCodeIn,
								@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode,
								@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpLocationGrp = wLocationGrp,
								@sExpType = LTRIM(RTRIM(wType)),
								@sExpGroup = wExpGroup
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl
								ON b.wCurrCode = cl.wCurr
									AND cl.wToCurr = @sPointCurrCode
							WHERE wRowID = @sLoopExpDtlStart
	
							--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							SET @sDrinkNormalDeduct = 0;
	
							------------------------------------
							IF ((@sPointShareRemain + @sPointNonShareRemain) = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
								BREAK;
	
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
							IF (@sPointCurrCode = @sExpCurrCode)
							BEGIN
								SET @sExpFinalRate = 1
							END
	
							SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio
	
							------------------------------------
							IF (@sPointShareRemain > 0 AND @sExpShare > 0)
							BEGIN
								SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
								SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare ELSE @sPointShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
								SET @sPointShareRemain = Round(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
							END
									---
							ELSE IF (@sPointNonShareRemain > 0 AND @sExpNonShare > 0)
							BEGIN
								SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio
								SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointNonShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
								SET @sPointNonShareRemain = Round(@sPointNonShareRemain / @sPointFinalRatio, 10);
							END
	
							------------------------------------
							IF (@sDrinkNormalDeduct <> 0)
							BEGIN
								SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))
	
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDePoint'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelateKeyTmp
										)
									VALUES (
										'H_PointDePoint',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										@sDrinkNormalDeduct / @sPointFinalRatio,
										@sPointLocationGrp,
										@sExpLocationGrp,
										@sPointCurrCode,
										@sExpFinalRate,
										@sPointDrinkGrp,
										@sPointType,
										@sRelateKeyTmp
										)
								END
	
								---
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDeExp'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelatekeyTmp
										)
									VALUES (
										'H_PointDeExp',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										(@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate),
										@sExpLocationGrp,
										@sPointLocationGrp,
										@sExpCurrCode,
										@sExpFinalRate,
										@sExpDrinkGrp,
										@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
										@sRelateKeyTmp
										)
								END
							END
	
							---
							SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
						END;
	
						---
						SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
					END;
	
					---
					SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
				END

			END

			BEGIN /* Point 3 - (過期積分(1), 未過期積分(2))扣(本月消費 + B分消費) */
				TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;WITH ctePoint
				AS (
					SELECT b.wAgentCodeIn,
						b.wLocationGrp,
						sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD, -- 1:1 or 8折 (for global point)
						sum((b.wDrinkNonShare - b.wDrinkNonShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD,
						sum((CASE WHEN b.wAllowToDeductCardExp = 'N' THEN (b.wDrinkShare - b.wDrinkShareSettle) ELSE 0 END) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
					FROM #sPointSummaryList b
					LEFT JOIN #sCurrList cl
						ON b.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
					WHERE wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND b.wLocationGrp = @sLoopComboLocationGrp
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					GROUP BY b.wAgentCodeIn,
						b.wLocationGrp
					),
				cteExp
				AS (
					SELECT e.wAgentCodeIn,
						e.wLocationGrp,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
						SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
					FROM #sExpSummaryList e
					INNER JOIN (
						SELECT wAgentCodeIn
						FROM ctePoint
						GROUP BY wAgentCodeIn
						) p
						ON p.wAgentCodeIn = e.wAgentCodeIn
					WHERE e.wType IN ('CUR_EXP', 'BPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wExpGroup <> 'UO'
					GROUP BY e.wAgentCodeIn,
						e.wLocationGrp
					)
				INSERT INTO #sDeduct_ExpCompareList (
					wAgentCodeIn,
					wLocationGrp,
					wSharePointHKD,
					wNonSharePointHKD,
					wTotalPointHKD,
					wShareExpHKD,
					wNonShareExpHKD,
					wTotalExpHKD,
					wCardExpHKD,
					wTotalCardExpHKD,
					wDeductCardExpRatio,
					wSharePointHKD_OS,
					wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
					)
				SELECT p.wAgentCodeIn,
					p.wLocationGrp,
					p.wSharePointHKD,
					p.wNonSharePointHKD,
					(p.wSharePointHKD + p.wNonSharePointHKD) AS wTotalPointHKD,
					e.wShareExpHKD,
					e.wNonShareExpHKD,
					(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
					wCardExp AS wCardExpHKD,
					wCardExp AS wTotalCardExpHKD,
					0 AS wDeductCardExpRatio,
					(CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD ELSE 0 END) AS wSharePointHKD_OS,
					(CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD ELSE 0 END) AS wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
				FROM ctePoint p
				INNER JOIN cteExp e
					ON e.wAgentCodeIn = p.wAgentCodeIn

				---
				SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
				---
				-----------------------------------------------------------------		
				SET @sLoopExpTypeStart = 1
	
				-----------------------------------------------------------------
				-- 過期積分 - (負積分 + 前欠消費 + 本月消費) [負積分>前欠消費>本月消費 And 通用>永利]	
				WHILE @sLoopExpTypeStart <= 3
					AND @sDeduct_ExpCompareCount > 0
				BEGIN
					--PRINT 'LOOP'
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
	
					-----
					INSERT INTO #sLoopPointComm (
						wRowID,
						wRID,
						wAgentCodeIn,
						wLocationGrp,
						wPointShare,
						wPointNonShare,
						wDeductPointRatio,
						wDeductCardExpRatio,
						wCurrCode,
						wFxRate,
						wType,
						wDrinkGrp
						)
					SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
						b.wRID,
						b.wAgentCodeIn,
						b.wLocationGrp,
						(b.wDrinkShare - b.wDrinkShareSettle),
						(b.wDrinkNonShare - b.wDrinkNonShareSettle),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio ELSE 1 END),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio ELSE 1 END),
						b.wCurrCode,
						b.wFxRateLocalToHKD_Point AS wFxRate,
						b.wType,
						b.wDrinkGrp
					FROM #sDeduct_ExpCompareList e
					INNER JOIN #sPointSummaryList b
						ON b.wAgentCodeIn = e.wAgentCodeIn
							AND b.wLocationGrp = e.wLocationGrp
					LEFT JOIN #sSettleCurrPriorityList sscpl
						ON b.wLocationGrp = sscpl.wLocationGrp_Source
							AND sscpl.wType = 'POINT'
							AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
							AND sscpl.wCurrCode = b.wCurrCode
					WHERE b.wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND (
								(
								@sLoopExpTypeStart = 1
								AND e.wSharePointHKD > 0
								AND e.wShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 2
								AND e.wNonSharePointHKD > 0
								AND e.wNonShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 3
								AND b.wAllowToDeductCardExp = 'Y'
								AND e.wSharePointHKD > 0
								AND e.wTotalCardExpHKD > 0
								)
							)
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					ORDER BY b.wAgentCodeIn,
						b.wExpirePeriod,
						b.wPriority,
						ISNULL(sscpl.wPriority, 9)
	
					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 通用>永利]	
					TRUNCATE TABLE #sLoopExpDtl
	
					-----
					INSERT INTO #sLoopExpDtl (
						wRowID,
						wRID,
						wAgentCodeIn,
						wExpShare,
						wExpNonShare,
						wExpShareSettle,
						wExpNonShareSettle,
						wDrinkGrp,
						wCurrCode,
						wFxRate,
						wLocationGrp,
						wType,
						wExpGroup
						)
					SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
						e.wRID,
						e.wAgentCodeIn,
						(e.wExpShare - e.wExpShareSettle) AS wExpShare,
						(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
						0 AS wExpShareSettle,
						0 AS wExpNonShareSettle,
						e.wDrinkGrp AS wDrinkGrp,
						e.wCurrCode,
						e.wFxRateLocalToHKD_Exp AS wFxRate,
						e.wLocationGrp,
						e.wType,
						wExpGroup
					FROM #sExpSummaryList e
					WHERE e.wAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sDeduct_ExpCompareList
							)
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wType IN ('CUR_EXP', 'BPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND (e.wExpTypeDeductPriority = @sLoopExpTypeStart)
						AND e.wExpGroup <> 'UO'
					ORDER BY e.wAgentCodeIn,
						e.wExpTypeDeductPriority,
						e.wPriority,
						e.wRecordRID
	
					-----
					SELECT @sLoopExpDtlCount = COUNT(*)
					FROM #sLoopExpDtl
	
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					SELECT @sLoopPointCommCount = COUNT(*)
					FROM #sLoopPointComm
	
					SET @sLoopPointCommStart = 1
	
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
					BEGIN
						SELECT @sPointRid = wRID,
							@sPointAgentCodeIn = wAgentCodeIn,
							@sPointShare = wPointShare,
							@sPointNonShare = wPointNonShare,
							@sPointLocationGrp = wLocationGrp,
							@sCardExp_PointRatio = wDeductPointRatio,
							@sCardExp_ExpRatio = wDeductCardExpRatio,
							@sPointCurrCode = wCurrCode,
							@sPointType = LTRIM(RTRIM(wType)),
							@sPointDrinkGrp = wDrinkGrp
						FROM #sLoopPointComm
						WHERE wRowID = @sLoopPointCommStart
	
						--select @sLoopPointCommStart
						--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
						SET @sPointShareRemain = @sPointShare;
						SET @sPointNonShareRemain = @sPointNonShare;
						-----------------------------------------------------
						SET @sLoopExpDtlStart = (
								SELECT TOP 1 wRowID
								FROM #sLoopExpDtl
								WHERE wAgentCodeIn = @sPointAgentCodeIn
									AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
								ORDER BY wRowID
								)
	
						--SET @sLoopExpDtlStart = 1
						WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
						BEGIN
							SELECT @sExpRid = wRID,
								@sExpAgentCodeIn = wAgentCodeIn,
								@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpShare_Org = (wExpShare - wExpShareSettle),
								@sExpNonShare_Org = (wExpNonShare - wExpNonShareSettle),
								@sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode,
								@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpLocationGrp = wLocationGrp,
								@sExpType = LTRIM(RTRIM(wType)),
								@sExpGroup = wExpGroup
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl
								ON b.wCurrCode = cl.wCurr
									AND cl.wToCurr = @sPointCurrCode
							WHERE wRowID = @sLoopExpDtlStart
	
							--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							SET @sDrinkNormalDeduct = 0;
	
							------------------------------------
							IF ((@sPointShareRemain + @sPointNonShareRemain) = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
								BREAK;
	
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
							IF (@sPointCurrCode = @sExpCurrCode)
							BEGIN
								SET @sExpFinalRate = 1
							END
	
							SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio
	
							------------------------------------
							IF (@sPointShareRemain > 0 AND @sExpShare > 0)
							BEGIN
								SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
								SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare ELSE @sPointShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpShareSettle = wExpShareSettle + (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
								SET @sPointShareRemain = Round(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
							END
									---
							ELSE IF (@sPointNonShareRemain > 0 AND @sExpNonShare > 0)
							BEGIN
								SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio
								SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointNonShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpNonShareSettle = wExpNonShareSettle + (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare_Org ELSE (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate) END)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
								SET @sPointNonShareRemain = Round(@sPointNonShareRemain / @sPointFinalRatio, 10);
							END
	
							------------------------------------
							IF (@sDrinkNormalDeduct <> 0)
							BEGIN
								SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))
	
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDePoint'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelateKeyTmp
										)
									VALUES (
										'H_PointDePoint',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										@sDrinkNormalDeduct / @sPointFinalRatio,
										@sPointLocationGrp,
										@sExpLocationGrp,
										@sPointCurrCode,
										@sExpFinalRate,
										@sPointDrinkGrp,
										@sPointType,
										@sRelateKeyTmp
										)
								END
	
								---
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDeExp'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelatekeyTmp
										)
									VALUES (
										'H_PointDeExp',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										(@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate),
										@sExpLocationGrp,
										@sPointLocationGrp,
										@sExpCurrCode,
										@sExpFinalRate,
										@sExpDrinkGrp,
										@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
										@sRelateKeyTmp
										)
								END
							END
	
							---
							SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
						END;
	
						---
						SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
					END;
	
					---
					SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
				END
				--select @sLoopExpTypeStart
				--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
				--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
				--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
				--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
		END
			
			BEGIN /* Point 4 - (過期積分(1), 未過期積分(2))扣(永利用大) */
				TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;With ctePoint as (
					Select b.wAgentCodeIn, b.wLocationGrp,
							sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio as wSharePointHKD,	-- 1:1 or 8折 (for global point)
							0 as wNonSharePointHKD, 0 as wPointNotAllowToDeductCardExp
						from #sPointSummaryList b
						LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = 'HKD'
						Where wType In ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT') And (b.wDrinkShare - b.wDrinkShareSettle) >0
							And b.wLocationGrp=@sLoopComboLocationGrp
							AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
						Group by b.wAgentCodeIn, b.wLocationGrp
				)
				,cteExp as (
					Select e.wAgentCodeIn, e.wLocationGrp,
							0 as wShareExpHKD, 
							SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) as wNonShareExpHKD,
							0 as wCardExp
						From #sExpSummaryList e 
						Inner Join (Select wAgentCodeIn From ctePoint Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
						Where e.wType In ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP') And e.wFreeExp='N' And e.wExpGroup != 'UO'
								And (e.wExpNonShare - e.wExpNonShareSettle) > 0
								And e.wLocationGrp=@sLoopComboDecLocationGrp
						Group by e.wAgentCodeIn, e.wLocationGrp
				)
				Insert into #sDeduct_ExpCompareList 
						(wAgentCodeIn, wLocationGrp, wSharePointHKD, wNonSharePointHKD, wTotalPointHKD, wShareExpHKD, wNonShareExpHKD, wTotalExpHKD, wCardExpHKD, wTotalCardExpHKD, wDeductCardExpRatio,
						 wSharePointHKD_OS, wNonSharePointHKD_OS, wPointNotAllowToDeductCardExp)
					Select p.wAgentCodeIn, p.wLocationGrp, p.wSharePointHKD, p.wNonSharePointHKD, (p.wSharePointHKD + p.wNonSharePointHKD) as wTotalPointHKD,
							e.wShareExpHKD, e.wNonShareExpHKD, (e.wShareExpHKD + e.wNonShareExpHKD) as wTotalExpHKD, 
							wCardExp as wCardExpHKD, wCardExp as wTotalCardExpHKD, 0 as wDeductCardExpRatio, 
							0 as wSharePointHKD_OS, 0 as wNonSharePointHKD_OS, wPointNotAllowToDeductCardExp
						From ctePoint p
						inner Join cteExp e on e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
				---
				SET @sDeduct_ExpCompareCount = isnull((Select count(*) from #sDeduct_ExpCompareList),0)
				---
		 --select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
		--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end

				-----------------------------------------------------------------
				SET @sLoopExpTypeStart = 1
				-----------------------------------------------------------------
				-- 通用積分 - Expense (永利消費) (負積分 + 前欠消費 + 本月消費)
				WHILE @sLoopExpTypeStart <= 1 AND @sDeduct_ExpCompareCount > 0
				BEGIN
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
					-----
					INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wPointShare, wPointNonShare, wDeductPointRatio, wDeductCardExpRatio, wCurrCode, wFxRate,wType)
					SELECT 	ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),b.wRID,  b.wAgentCodeIn, b.wLocationGrp, 
							(b.wDrinkShare - b.wDrinkShareSettle), 0 as wPointNonShare,
							1 as wDeductPointRatio, 1 as wDeductCardExpRatio,
							b.wCurrCode, b.wFxRateLocalToHKD_Point as wFxRate,b.wType
						From #sDeduct_ExpCompareList e 
							inner join #sPointSummaryList b on b.wAgentCodeIn=e.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
							LEFT JOIN #sSettleCurrPriorityList sscpl
								ON b.wLocationGrp = sscpl.wLocationGrp_Source
									AND sscpl.wType = 'POINT'
									AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
									AND sscpl.wCurrCode = b.wCurrCode
						Where b.wType In ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
								And (b.wDrinkShare - b.wDrinkShareSettle) >0
								And ((@sLoopExpTypeStart = 1 And e.wSharePointHKD > 0 And e.wNonShareExpHKD > 0))	-- 用通用積分扣永利消費	
								AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))						
						Order by b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)

					----- Expense ---------------------------------------
					-- [負積分>前欠消費>本月消費 And 通用>永利]	
					TRUNCATE TABLE #sLoopExpDtl			
					-----
					INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp,wType,wExpGroup)
						SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn, e.wPriority, e.wRecordRID), 
								e.wRID, e.wAgentCodeIn, 0 as wExpShare, 
								(e.wExpNonShare - e.wExpNonShareSettle) as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, e.wDrinkGrp as wDrinkGrp, e.wCurrCode, 
								e.wFxRateLocalToHKD_Exp as wFxRate, e.wLocationGrp,e.wType,''
							From #sExpSummaryList e
							Where --e.wAgentCodeIn = @sPointAgentCodeIn AND e.wLocationGrp  = @sLoopComboDecLocationGrp
									e.wAgentCodeIn In (Select wAgentCodeIn From #sDeduct_ExpCompareList)
									And e.wLocationGrp = @sLoopComboDecLocationGrp
									And e.wType In ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP') And e.wFreeExp='N' And e.wExpGroup != 'UO'
									And (e.wExpNonShare - e.wExpNonShareSettle) > 0
									And (e.wExpTypeDeductPriority = 2)	-- hardcode get ExpNonShare
							Order by e.wAgentCodeIn, e.wPriority, e.wRecordRID
					-----
					SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

		--select @sLoopExpTypeStart
		--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
		--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList

					SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm
					SET @sLoopPointCommStart = 1
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
					BEGIN
				
						SELECT @sPointRid = wRID,  @sPointAgentCodeIn = wAgentCodeIn, @sPointShare = wPointShare, @sPointNonShare = wPointNonShare, @sPointLocationGrp = wLocationGrp, 
								@sCardExp_PointRatio = wDeductPointRatio, @sCardExp_ExpRatio = wDeductCardExpRatio, @sPointCurrCode = wCurrCode,@sPointType = LTRIM(RTRIM(wType))
						
							FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
						Set @sPointShareRemain = @sPointShare;
						Set @sPointNonShareRemain = @sPointNonShare;

						-----------------------------------------------------
						SET @sLoopExpDtlStart = (Select top 1 wRowID From #sLoopExpDtl 
												Where wAgentCodeIn=@sPointAgentCodeIn And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
												Order by wRowID)
						--SET @sLoopExpDtlStart = 1
						WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
						BEGIN		
							SELECT @sExpRid = wRID, @sExpAgentCodeIn = wAgentCodeIn, @sExpShare = (wExpShare-wExpShareSettle) * isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpNonShare = (wExpNonShare-wExpNonShareSettle) * isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpDrinkGrp = wDrinkGrp,
									@sExpCurrCode = wCurrCode, @sExpFinalRate = isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpLocationGrp = wLocationGrp ,@sExpType = LTRIM(RTRIM(wType)),@sExpGroup = wExpGroup
								FROM #sLoopExpDtl b
								LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = @sPointCurrCode
								 WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							SET @sDrinkNormalDeduct=0;
							------------------------------------
							IF (@sPointShareRemain = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn) BREAK;						
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)	
							IF (@sPointCurrCode=@sExpCurrCode) BEGIN
								SET @sExpFinalRate = 1
							END						
							SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio 
							------------------------------------
							IF (@sPointShareRemain > 0 AND @sExpNonShare > 0) 
							BEGIN
								SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
								SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointShareRemain END);
								Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct /@sCardExp_ExpRatio/@sExpFinalRate) Where wRID = @sExpRid;	
										
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct /@sPointFinalRatio Where wRID = @sPointRid;
								Update #sLoopExpDtl SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct /@sExpFinalRate) Where wRID = @sExpRid;
								SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
								SET @sPointShareRemain = ROUND(@sPointShareRemain /@sPointFinalRatio,10);
							END
							------------------------------------
							IF (@sDrinkNormalDeduct<>0) BEGIN
							SET @sRelateKeyTmp = 'H_Point_'+ CAST (@sPointAgentCodeIn AS VARCHAR(20)) +   '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' +  @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(0 AS VARCHAR(1)) +  '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' +  @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' +  CAST(@sExpFinalRate AS  varchar(18))
								IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDePoint') = 1 BEGIN 
									UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + @sDrinkNormalDeduct /@sPointFinalRatio
									WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDePoint'
								END
								ELSE BEGIN
		-- print Round(@sDrinkNormalDeduct /@sPointFinalRatio,0,1)
									INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp) 
									VALUES
									--('H_PointDePoint', @sPointAgentCodeIn, @sPointCurrCode, Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1), @sPointLocationGrp, @sExpLocationGrp,@sPointCurrCode, @sExpFinalRate,0,@sPointType,
									('H_PointDePoint', @sPointAgentCodeIn, @sPointCurrCode, @sDrinkNormalDeduct /@sPointFinalRatio, @sPointLocationGrp, @sExpLocationGrp,@sPointCurrCode, @sExpFinalRate,0,@sPointType,
									@sRelateKeyTmp
									)
								END
								---
								IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp') = 1 BEGIN 
									UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  (@sDrinkNormalDeduct /@sCardExp_ExpRatio/ @sExpFinalRate)
									WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_PointDeExp'
								END
								ELSE BEGIN
									INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp)
									VALUES
									('H_PointDeExp', @sPointAgentCodeIn, @sPointCurrCode, (@sDrinkNormalDeduct /@sCardExp_ExpRatio/@sExpFinalRate), @sExpLocationGrp, @sPointLocationGrp,@sExpCurrCode,@sExpFinalRate,1,@sExpType,
									@sRelateKeyTmp)
								END
							END
							---
							SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
						END;			
						---
						SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
					END;
					---
					SET  @sLoopExpTypeStart =  @sLoopExpTypeStart + 1;
				END

			END

			BEGIN /* Point 5 - (過期積分(1), 未過期積分(2))扣(本月卡消費) */
				TRUNCATE TABLE #sDeduct_ExpCompareList
				-- Create #sDeduct_ExpCompareList
				;WITH ctePoint
				AS (
					SELECT b.wAgentCodeIn,
						b.wLocationGrp,
						sum((b.wDrinkShare - b.wDrinkShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wSharePointHKD, -- 1:1 or 8折 (for global point)
						sum((b.wDrinkNonShare - b.wDrinkNonShareSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wNonSharePointHKD,
						sum((CASE WHEN b.wAllowToDeductCardExp = 'N' THEN (b.wDrinkShare - b.wDrinkShareSettle) ELSE 0 END) * b.wFxRateLocalToHKD_Point) * @sLoopComboPointDeductRatio AS wPointNotAllowToDeductCardExp
					FROM #sPointSummaryList b
					LEFT JOIN #sCurrList cl
						ON b.wCurrCode = cl.wCurr
							AND cl.wToCurr = 'HKD'
					WHERE wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND b.wLocationGrp = @sLoopComboLocationGrp
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					GROUP BY b.wAgentCodeIn,
						b.wLocationGrp
					),
				cteExp
				AS (
					SELECT e.wAgentCodeIn,
						e.wLocationGrp,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wShareExpHKD,
						SUM((CASE WHEN e.wExpGroup != 'UO' THEN (e.wExpNonShare - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wNonShareExpHKD,
						SUM((CASE WHEN e.wExpGroup = 'UO' THEN (e.wExpShare - e.wExpShareSettle) * e.wFxRateLocalToHKD_Exp ELSE 0 END)) AS wCardExp
					FROM #sExpSummaryList e
					INNER JOIN (
						SELECT wAgentCodeIn
						FROM ctePoint
						GROUP BY wAgentCodeIn
						) p
						ON p.wAgentCodeIn = e.wAgentCodeIn
					WHERE e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wExpGroup = 'UO'
					GROUP BY e.wAgentCodeIn,
						e.wLocationGrp
					)
				INSERT INTO #sDeduct_ExpCompareList (
					wAgentCodeIn,
					wLocationGrp,
					wSharePointHKD,
					wNonSharePointHKD,
					wTotalPointHKD,
					wShareExpHKD,
					wNonShareExpHKD,
					wTotalExpHKD,
					wCardExpHKD,
					wTotalCardExpHKD,
					wDeductCardExpRatio,
					wSharePointHKD_OS,
					wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
					)
				SELECT p.wAgentCodeIn,
					p.wLocationGrp,
					p.wSharePointHKD,
					p.wNonSharePointHKD,
					(p.wSharePointHKD + p.wNonSharePointHKD) AS wTotalPointHKD,
					e.wShareExpHKD,
					e.wNonShareExpHKD,
					(e.wShareExpHKD + e.wNonShareExpHKD) AS wTotalExpHKD,
					wCardExp AS wCardExpHKD,
					wCardExp AS wTotalCardExpHKD,
					0 AS wDeductCardExpRatio,
					(CASE WHEN p.wSharePointHKD - e.wShareExpHKD > 0 THEN p.wSharePointHKD - e.wShareExpHKD ELSE 0 END) AS wSharePointHKD_OS,
					(CASE WHEN p.wNonSharePointHKD - e.wNonShareExpHKD > 0 THEN p.wNonSharePointHKD - e.wNonShareExpHKD ELSE 0 END) AS wNonSharePointHKD_OS,
					wPointNotAllowToDeductCardExp
				FROM ctePoint p
				INNER JOIN cteExp e
					ON e.wAgentCodeIn = p.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
	
				-- if (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
				UPDATE p
				SET wDeductPointRatio = (CASE WHEN (p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp) >= p.wTotalCardExpHKD THEN 1 ELSE @sDeductCardExpRatio END),
					wDeductCardExpRatio = (CASE WHEN (p.wSharePointHKD_OS - wPointNotAllowToDeductCardExp) >= p.wTotalCardExpHKD THEN 1 / @sDeductCardExpRatio ELSE 1 END)
				FROM #sDeduct_ExpCompareList p
	
				---
				UPDATE p
				SET wDeductPointRatio = @sDeductCardExpRatio,
					wDeductCardExpRatio = 1
				FROM #sDeduct_ExpCompareList p
				WHERE p.wDeductPointRatio = 1
					AND ((p.wMixPointHKD_OS * p.wDeductPointRatio) - (p.wTotalCardExpHKD * wDeductCardExpRatio)) < 0
	
				---
				SET @sDeduct_ExpCompareCount = isnull((SELECT count(*) FROM #sDeduct_ExpCompareList ), 0)
				---
				--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
				--select * from #sDeduct_ExpCompareList;
				--PRINT 'LOOP BEFORE'
				-----------------------------------------------------------------		
				SET @sLoopExpTypeStart = 1
	
				-----------------------------------------------------------------
				-- 積分 - 卡消費 [卡消費 And 通用>永利]	
				WHILE @sLoopExpTypeStart <= 3
					AND @sDeduct_ExpCompareCount > 0
				BEGIN
					--PRINT 'LOOP'
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
	
					-----
					INSERT INTO #sLoopPointComm (
						wRowID,
						wRID,
						wAgentCodeIn,
						wLocationGrp,
						wPointShare,
						wPointNonShare,
						wDeductPointRatio,
						wDeductCardExpRatio,
						wCurrCode,
						wFxRate,
						wType,
						wDrinkGrp
						)
					SELECT ROW_NUMBER() OVER (ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)),
						b.wRID,
						b.wAgentCodeIn,
						b.wLocationGrp,
						(b.wDrinkShare - b.wDrinkShareSettle),
						(b.wDrinkNonShare - b.wDrinkNonShareSettle),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductPointRatio ELSE 1 END),
						(CASE WHEN @sLoopExpTypeStart = 3 THEN e.wDeductCardExpRatio ELSE 1 END),
						b.wCurrCode,
						b.wFxRateLocalToHKD_Point AS wFxRate,
						b.wType,
						b.wDrinkGrp
					FROM #sDeduct_ExpCompareList e
					INNER JOIN #sPointSummaryList b
						ON b.wAgentCodeIn = e.wAgentCodeIn
							AND b.wLocationGrp = e.wLocationGrp
					LEFT JOIN #sSettleCurrPriorityList sscpl
						ON b.wLocationGrp = sscpl.wLocationGrp_Source
							AND sscpl.wType = 'POINT'
							AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
							AND sscpl.wCurrCode = b.wCurrCode
					WHERE b.wType IN ('FREE_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
						AND (b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle) > 0
						AND (
								(
								@sLoopExpTypeStart = 1
								AND e.wSharePointHKD > 0
								AND e.wShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 2
								AND e.wNonSharePointHKD > 0
								AND e.wNonShareExpHKD > 0
								)
							OR (
								@sLoopExpTypeStart = 3
								AND b.wAllowToDeductCardExp = 'Y'
								AND e.wSharePointHKD > 0
								AND e.wTotalCardExpHKD > 0
								)
							)
						AND ((b.wExpirePeriod = @pYearMth AND @sLoopPointTypeCount = 1) OR (b.wExpirePeriod > @pYearMth AND @sLoopPointTypeCount = 2))
					ORDER BY b.wAgentCodeIn,
						b.wExpirePeriod,
						b.wPriority,
						ISNULL(sscpl.wPriority, 9)
	
					----- Expense ---------------------------------------
					-- [卡消費 And 通用>永利]	
					TRUNCATE TABLE #sLoopExpDtl
	
					-----
					INSERT INTO #sLoopExpDtl (
						wRowID,
						wRID,
						wAgentCodeIn,
						wExpShare,
						wExpNonShare,
						wExpShareSettle,
						wExpNonShareSettle,
						wDrinkGrp,
						wCurrCode,
						wFxRate,
						wLocationGrp,
						wType,
						wExpGroup
						)
					SELECT ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID),
						e.wRID,
						e.wAgentCodeIn,
						(e.wExpShare - e.wExpShareSettle) AS wExpShare,
						(e.wExpNonShare - e.wExpNonShareSettle) AS wExpNonShare,
						0 AS wExpShareSettle,
						0 AS wExpNonShareSettle,
						e.wDrinkGrp AS wDrinkGrp,
						e.wCurrCode,
						e.wFxRateLocalToHKD_Exp AS wFxRate,
						e.wLocationGrp,
						e.wType,
						wExpGroup
					FROM #sExpSummaryList e
					WHERE e.wAgentCodeIn IN (
							SELECT wAgentCodeIn
							FROM #sDeduct_ExpCompareList
							)
						AND e.wLocationGrp = @sLoopComboDecLocationGrp
						AND e.wType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP', 'BPOINT_EXP')
						AND e.wFreeExp = 'N'
						AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
						AND (e.wExpTypeDeductPriority = @sLoopExpTypeStart)
						AND e.wExpGroup = 'UO'
					ORDER BY e.wAgentCodeIn,
						e.wExpTypeDeductPriority,
						e.wPriority,
						e.wRecordRID
	
					-----
					SELECT @sLoopExpDtlCount = COUNT(*)
					FROM #sLoopExpDtl
	
					--select @sLoopExpTypeStart
					--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
					--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					SELECT @sLoopPointCommCount = COUNT(*)
					FROM #sLoopPointComm
	
					SET @sLoopPointCommStart = 1
	
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
					BEGIN
						SELECT @sPointRid = wRID,
							@sPointAgentCodeIn = wAgentCodeIn,
							@sPointShare = wPointShare,
							@sPointNonShare = wPointNonShare,
							@sPointLocationGrp = wLocationGrp,
							@sCardExp_PointRatio = wDeductPointRatio,
							@sCardExp_ExpRatio = wDeductCardExpRatio,
							@sPointCurrCode = wCurrCode,
							@sPointType = LTRIM(RTRIM(wType)),
							@sPointDrinkGrp = wDrinkGrp
						FROM #sLoopPointComm
						WHERE wRowID = @sLoopPointCommStart
	
						--select @sLoopPointCommStart
						--select * FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart 
						SET @sPointShareRemain = @sPointShare;
						SET @sPointNonShareRemain = @sPointNonShare;
						-----------------------------------------------------
						SET @sLoopExpDtlStart = (
								SELECT TOP 1 wRowID
								FROM #sLoopExpDtl
								WHERE wAgentCodeIn = @sPointAgentCodeIn
									AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
								ORDER BY wRowID
								)
	
						--SET @sLoopExpDtlStart = 1
						WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
						BEGIN
							SELECT @sExpRid = wRID,
								@sExpAgentCodeIn = wAgentCodeIn,
								@sExpShare = (wExpShare - wExpShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpNonShare = (wExpNonShare - wExpNonShareSettle) * isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode,
								@sExpFinalRate = isnull(cl.wFxRateDaily, 1) / isnull(cl.wFxRateDivideDaily, 1),
								@sExpLocationGrp = wLocationGrp,
								@sExpType = LTRIM(RTRIM(wType)),
								@sExpGroup = wExpGroup
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl
								ON b.wCurrCode = cl.wCurr
									AND cl.wToCurr = @sPointCurrCode
							WHERE wRowID = @sLoopExpDtlStart
	
							--select 'A',  * FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sPointCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							SET @sDrinkNormalDeduct = 0;
	
							------------------------------------
							IF ((@sPointShareRemain + @sPointNonShareRemain) = 0 OR @sPointAgentCodeIn != @sExpAgentCodeIn)
								BREAK;
	
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)			
							IF (@sPointCurrCode = @sExpCurrCode)
							BEGIN
								SET @sExpFinalRate = 1
							END
	
							SET @sPointFinalRatio = @sCardExp_PointRatio * @sLoopComboPointDeductRatio
	
							------------------------------------
							IF (@sPointShareRemain > 0 AND @sExpShare > 0)
							BEGIN
								SET @sPointShareRemain = @sPointShareRemain * @sPointFinalRatio
								SET @sExpShare = @sExpShare * @sCardExp_ExpRatio -- 乘大1.25 or 1:1
									--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointShareRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sPointShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointShareRemain >= @sExpShare) THEN @sExpShare ELSE @sPointShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointShareRemain = @sPointShareRemain - @sDrinkNormalDeduct;
								SET @sPointShareRemain = Round(@sPointShareRemain / @sPointFinalRatio, 10);-- remain revert base on FinalRatio (the real value used)						
							END
									---
							ELSE IF (@sPointNonShareRemain > 0 AND @sExpNonShare > 0)
							BEGIN
								SET @sPointNonShareRemain = @sPointNonShareRemain * @sPointFinalRatio
								SET @sExpNonShare = @sExpNonShare * @sCardExp_ExpRatio
								--SET @sDrinkNormalDeduct = (CASE WHEN (Round(@sPointNonShareRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sPointNonShareRemain,@sPointRound,1) END);
								SET @sDrinkNormalDeduct = (CASE WHEN (@sPointNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sPointNonShareRemain END);
	
								UPDATE #sExpSummaryList
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								--UPDATE #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + Round(@sDrinkNormalDeduct /@sPointFinalRatio,@sPointRound,1) Where wRID = @sPointRid;
								UPDATE #sPointSummaryList
								SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNormalDeduct / @sPointFinalRatio)
								WHERE wRID = @sPointRid;
	
								UPDATE #sLoopExpDtl
								SET wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct / @sExpFinalRate)
								WHERE wRID = @sExpRid;
	
								SET @sPointNonShareRemain = @sPointNonShareRemain - @sDrinkNormalDeduct;
								SET @sPointNonShareRemain = Round(@sPointNonShareRemain / @sPointFinalRatio, 10);
							END
	
							------------------------------------
							IF (@sDrinkNormalDeduct <> 0)
							BEGIN
								SET @sRelateKeyTmp = 'H_Point_' + CAST(@sPointAgentCodeIn AS VARCHAR(20)) + '_' + @sPointLocationGrp + '_' + @sExpLocationGrp + '_' + @sPointCurrCode + '_' + @sExpCurrCode + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + @sPointType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' + CAST(@sExpFinalRate AS VARCHAR(12))
	
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDePoint'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sPointFinalRatio)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDePoint'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelateKeyTmp
										)
									VALUES (
										'H_PointDePoint',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										@sDrinkNormalDeduct / @sPointFinalRatio,
										@sPointLocationGrp,
										@sExpLocationGrp,
										@sPointCurrCode,
										@sExpFinalRate,
										@sPointDrinkGrp,
										@sPointType,
										@sRelateKeyTmp
										)
								END
	
								---
								IF (
										SELECT COUNT(*)
										FROM #sRollCommissionDtlSum
										WHERE wRelateKeyTmp = @sRelateKeyTmp
											AND wTranType = 'H_PointDeExp'
										) = 1
								BEGIN
									UPDATE #sRollCommissionDtlSum
									SET wSettleComm = wSettleComm + (@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate)
									WHERE wRelateKeyTmp = @sRelateKeyTmp
										AND wTranType = 'H_PointDeExp'
								END
								ELSE
								BEGIN
									INSERT INTO #sRollCommissionDtlSum (
										wTranType,
										wAgentCodeIn,
										wSettleCurrCode,
										wSettleComm,
										wLocationGrp,
										wRelateSettleLocationGrp,
										wCurrCode,
										wFxRateCurrToSettle,
										wDrinkGrp,
										wProcessType,
										wRelatekeyTmp
										)
									VALUES (
										'H_PointDeExp',
										@sPointAgentCodeIn,
										@sPointCurrCode,
										(@sDrinkNormalDeduct / @sCardExp_ExpRatio / @sExpFinalRate),
										@sExpLocationGrp,
										@sPointLocationGrp,
										@sExpCurrCode,
										@sExpFinalRate,
										@sExpDrinkGrp,
										@sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
										@sRelateKeyTmp
										)
								END
							END
	
							---
							SET @sLoopExpDtlStart = @sLoopExpDtlStart + 1;
						END;
	
						---
						SET @sLoopPointCommStart = @sLoopPointCommStart + 1;
					END;
	
					---
					SET @sLoopExpTypeStart = @sLoopExpTypeStart + 1;
				END

			END
			
			SET @sLoopComboStart = @sLoopComboStart + 1;
        END
		SET @sLoopPointTypeCount = @sLoopPointTypeCount + 1

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			PRINT convert(VARCHAR(30), getdate(), 121);
		END
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-05D1-END' + '05D2-END'
	END

	---------------------------------------------------------------------------------	
	Declare @sCommRid bigint, @sCommCompNo int, @sCommAgentCodeIn varchar(18), @sComm NUMERIC(18,4)
	Declare @sCommRemain NUMERIC(18,4), @sCommDeductPenaltyLimitOn varchar(1), @sPenaltyDeductLimitRemain numeric(18,6), @sCommLocationGrp VARCHAR(15)
	DeClare @sCommCurrCode VARCHAR(3), @sCommFxRateToHKD NUMERIC(12,6), @sCommFinalRatio NUMERIC(18,12)
	Declare @sPenaltyDeduct numeric(18,6) ,@sCommRateDiff NUMERIC(12,6),@sCommIsMacauMthRate VARCHAR(1),@sCommFxRateType CHAR(1)
	
	/***************************************************
	step 06 -> Update Expense Remain And Negative Drink Remain	(未扣佣金前)	
	****************************************************/
	-- Expense Remain (未扣佣金前)
	Update #sExpSummaryList Set wExpShareRemain = wExpShare - wExpShareSettle,
								wExpNonShareRemain = wExpNonShare - wExpNonShareSettle	
			Where wType In ('BF_EXP','CUR_EXP') And wFreeExp='N'

	-- Negative Drink Remain (未扣佣金前)
	Update #sCommList Set wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
			Where (wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle) < 0	
	
	
	
	;WITH cteExpRemain AS (
	SELECT 'H_ExpRemain' AS wTranType,
			wAgentCodeIn AS wAgentCodeIn, 
			wCurrCode AS wSettleCurrCode,
			(CASE WHEN  wExpShare - wExpShareSettle != 0 THEN  wExpShare - wExpShareSettle ELSE wExpNonShare - wExpNonShareSettle END) AS wSettleComm,
			wlocationGrp AS wLocationGrp,
			wCurrCode AS wCurrCode,
			1 AS wFxRateCurrToSettle, 
			(CASE WHEN  wExpShare - wExpShareSettle != 0 THEN 0 ELSE 1 END)  AS wDrinkGrp
		FROM #sExpSummaryList Where wType In ('BF_EXP','CUR_EXP','NEGPOINT_EXP') And wFreeExp='N' AND (wExpShare - wExpShareSettle <> 0 OR (wExpNonShare - wExpNonShareSettle	) <> 0)

	--UNION ALL
	--SELECT 'H_ExpRemain' AS wTranType,
	--		wAgentCodeIn AS wAgentCodeIn, 
	--		wCurrCodeLocal  AS wSettleCurrCode,
	--		(CASE WHEN wDrinkShare_NegativeRemain != 0 THEN wDrinkShare_NegativeRemain ELSE wDrinkNonShare_NegativeRemain END) AS wSettleComm,
	--		wLocationGrp AS wLocationGrp,
	--		wCurrCodeLocal AS wCurrCode,
	--		1 AS wFxRateCurrToSettle, 
	--		(CASE WHEN wDrinkShare_NegativeRemain != 0 THEN 0 ELSE 1 END)  AS wDrinkGrp
	--	FROM #sCommList Where (wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle) < 0 AND (wDrinkShare_NegativeRemain!= 0 OR wDrinkNonShare_NegativeRemain != 0)
	)
	
		
	INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wCurrCode,wFxRateCurrToSettle,wDrinkGrp)
	SELECT wTranType, wAgentCodeIn, wSettleCurrCode, SUM(wSettleComm), wLocationGrp, wCurrCode,wFxRateCurrToSettle,wDrinkGrp
		FROM cteExpRemain 
		GROUP BY wTranType, wAgentCodeIn, wSettleCurrCode,  wLocationGrp, wCurrCode,wFxRateCurrToSettle,wDrinkGrp

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		PRINT convert(varchar(30), getdate(),121);
	END
STARTAT07:	

	/***************************************************
	step 07  -> Create #sDeduct_ExpCompareList 
			 -> 扣超額消費 1. 佣金, 超額消費 相同 currency 扣先, 要by location priority (local >澳>馬>墨>韓) 2. 佣金, 超額消費 不同currency 再扣, by location priority (local >澳>馬>墨>韓) + by currency (本地 currecy > HKD>CNY)

	Step 07A1 -> Use 佣金 - 負佣金 - (負積分 + 前欠消費 + 本月消費 + 卡消費)(Local And Global Location Deduct)
	****************************************************/
	---
	Update gp Set wSrcSeqId=null From #sLocationGrpPriorityList gp
	Update gp Set wSrcSeqId=gp2.wSrcSeqId
		From #sLocationGrpPriorityList gp
		inner Join 
			(Select (ROW_NUMBER() OVER(ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority)) as wSrcSeqId, wRowId
				FROM #sLocationGrpPriorityList gp 
				Where wComboType In ('LC','GC-COMM')) as gp2 on gp2.wRowId=gp.wRowId
--select * from #sLocationGrpPriorityList Where wComboType In ('LC','GC-COMM') Order by wSrcSeqId; goto spreturn;
	---
	DECLARE @sLoopComm AS INT = 1
	SET @sLoopComm = 1
	WHILE @sLoopComm <= 2 
	BEGIN	
		--SET @sLoopComboStart = 1
		SELECT @sLoopComboCount = COUNT(*) FROM #sLocationGrpPriorityList Where wComboType In ('LC','GC-COMM')
		SET @sLoopComboStart =1
		WHILE @sLoopComboStart <= @sLoopComboCount 
		BEGIN	
			SELECT @sLoopComboType = wComboType, @sLoopIsGlobalDeduct = wIsGlobalDeduct, @sLoopComboLocationGrp = wLocationGrp, @sLoopComboDecLocationGrp = wDeductLocationGrp, @sLoopComboCommDeductRatio = wDeLocGlobalCommDeductRatio	
				FROM #sLocationGrpPriorityList WHERE wSrcSeqId = @sLoopComboStart
			--SET @sLoopIsGlobalDeduct='N'; SET @@sLoopComboCommDeductRatio=1 ; SET @sLoopComboLocationGrp='mac01';SET @sLoopComboDecLocationGrp='mac01';
	
			TRUNCATE TABLE #sDeduct_ExpCompareList
			-- Create #sDeduct_ExpCompareList
			;With cteComm as (
				Select b.wAgentCodeIn, b.wLocationGrp,
						(sum((b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle)
								* (CASE WHEN wFxRateType = 'M' THEN ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ELSE isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) END))
								* @sLoopComboCommDeductRatio) as wCommHKD	-- 1:1 or 8折 (for global comm)					
					from #sCommList b
					LEFT JOIN #sCurrList cl ON b.wCurrCodeLocal = cl.wCurr AND cl.wToCurr = 'HKD'
					Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)> 0
							And b.wLocationGrp=@sLoopComboLocationGrp
					Group by b.wAgentCodeIn, b.wLocationGrp
			)
			,cteNegComm as (
				Select e.wAgentCodeIn, e.wLocationGrp,
						SUM((e.wComm - e.wCommExpSettle - e.wCommBFExpSettle - e.wCommPenaltySettle - e.wCommExternalExpSettle) * -1
							* (CASE WHEN wFxRateType = 'M' THEN ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ELSE isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) END)) as wNegCommHKD 
					From #sCommList e 
					Inner Join (Select wAgentCodeIn From cteComm Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
					LEFT JOIN #sCurrList cl ON e.wCurrCodeLocal = cl.wCurr AND cl.wToCurr = 'HKD'
					Where (e.wComm - e.wCommExpSettle - e.wCommBFExpSettle - e.wCommPenaltySettle - e.wCommExternalExpSettle)< 0
							And e.wLocationGrp=@sLoopComboDecLocationGrp
					Group by e.wAgentCodeIn, e.wLocationGrp
			)
			,cteExp as (
				Select e.wAgentCodeIn, e.wLocationGrp,
						SUM((e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) * e.wFxRateLocalToHKD_Exp) as wTotExpHKD 
					From #sExpSummaryList e 
					Inner Join (Select wAgentCodeIn From cteComm Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
					Where e.wType In ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP') And e.wFreeExp='N'
							And (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
							And e.wLocationGrp=@sLoopComboDecLocationGrp
					Group by e.wAgentCodeIn, e.wLocationGrp
			)
			--,ctePenalty as (
			--	Select e.wAgentCodeIn, e.wLocationGrp,
			--			SUM((e.wPenalty - e.wPenaltySettle) * e.wFxRateCurrToHKD_Pen) as wPenaltyHKD 
			--		From #sPenaltyList e 
			--		Inner Join (Select wAgentCodeIn From cteComm Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
			--		Where (wPenalty - wPenaltySettle) > 0
			--				And e.wLocationGrp=@sLoopComboDecLocationGrp
			--				And @sLoopIsGlobalDeduct = 'N'	-- Penalty deduct local only, no global deduct
			--		Group by e.wAgentCodeIn, e.wLocationGrp
			--)
			Insert into #sDeduct_ExpCompareList 
					(wAgentCodeIn, wLocationGrp, wCommHKD, wNegCommHKD, wTotalExpHKD, wPenaltyHKD)
				Select c.wAgentCodeIn, c.wLocationGrp, c.wCommHKD, isnull(nc.wNegCommHKD,0), isnull(e.wTotExpHKD,0), 0
					From cteComm c
					Left Join cteNegComm nc on nc.wAgentCodeIn = c.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
					Left Join cteExp e on e.wAgentCodeIn = c.wAgentCodeIn
					--Left Join ctePenalty pen on pen.wAgentCodeIn = c.wAgentCodeIn
			---
			SET @sDeduct_ExpCompareCount = isnull((Select count(*) from #sDeduct_ExpCompareList),0)
			---
	--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
	-- select * from #sDeduct_ExpCompareList;goto spreturn
	--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
	
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1
			-----------------------------------------------------------------
			-- 佣金 - 負佣金 - (負積分 + 前欠消費 + 本月消費 + 卡消費)
			-- Change @sLoopExpTypeStart: (1)-負佣金, (2)-(負積分 + 前欠消費 + 本月消費 + 卡消費)
			
			
			WHILE @sLoopExpTypeStart <= 2 And @sDeduct_ExpCompareCount >0
			BEGIN		
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
					-----
					INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wComm, wPenaltyDeductLimitOn, wCurrCode, wFxRate,wIsMacauMthRate,wFxRateType, wIsRewards)
					SELECT ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wPriority, b.wCommDeductPriority,ISNULL(sscpl.wPriority, 9)), 
						b.wRID, b.wAgentCodeIn, b.wLocationGrp, 				
						(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle) / (ISNULL(b.wFxRateCurrToLocal,1)/ISNULL(b.wFxRateDivideCurrToLocal,1)),
						(CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn, b.wCurr,
						--(CASE WHEN wFxRateType = 'M' THEN ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ELSE isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) END)
						ISNULL(b.wFxRateCurrToLocal,1)/ISNULL(b.wFxRateDivideCurrToLocal,1),CASE WHEN b.wSettleCurrCode = 'HKD' THEN 'Y' ELSE 'N' END ,b.wFxRateType, b.wIsRewards
					From #sDeduct_ExpCompareList e 
						inner join #sCommList b on b.wAgentCodeIn=e.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
						LEFT  JOIN #sCurrList cl ON b.wCurrCodeLocal = cl.wCurr AND cl.wToCurr = 'HKD'
						Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn And ss.wSetCode='CM_DePenLimit'
						LEFT JOIN #sSettleCurrPriorityList sscpl
							ON b.wLocationGrp = sscpl.wLocationGrp_Source
								AND sscpl.wType = 'COMM'
								AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
								AND sscpl.wCurrCode = b.wCurrCodeLocal
					Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)> 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
					ORDER BY b.wAgentCodeIn,
					b.wCommDeductPriority,
					ISNULL(sscpl.wPriority, 9)
	
	
				
	--select @sLoopExpTypeStart
	--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
	--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					----- Expense ---------------------------------------
							-- Change @sLoopExpTypeStart: (1)-負佣金, (2)-(負積分 + 前欠消費 + 本月消費 + 卡消費)
							TRUNCATE TABLE #sLoopExpDtl			
							-----
							IF (@sLoopExpTypeStart =1) BEGIN
								INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp, wType)
									SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn, e.wRID), 
											e.wRID, e.wAgentCodeIn, (e.wComm - e.wCommExpSettle - e.wCommBFExpSettle - e.wCommPenaltySettle - e.wCommExternalExpSettle)/ (ISNULL(e.wFxRateCurrToLocal,1)/ISNULL(e.wFxRateDivideCurrToLocal,1)) * -1,
											0 as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wDrinkGrp, e.wCurr, e.wFxRateLocalToHKD_Exp, e.wLocationGrp, 'NEG_COMM'
										From #sCommList e
										Where e.wAgentCodeIn In (Select wAgentCodeIn From #sDeduct_ExpCompareList)
												And e.wLocationGrp = @sLoopComboDecLocationGrp
												And (e.wComm - e.wCommExpSettle - e.wCommBFExpSettle - e.wCommPenaltySettle - e.wCommExternalExpSettle) < 0
											--	AND e.wCurr = @sCommCurrCode AND e.wAgentCodeIn = @sCommAgentCodeIn
										Order by e.wAgentCodeIn, e.wRID
							END
							ELSE IF (@sLoopExpTypeStart =2) BEGIN
								INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp, wType,wExpGroup)
									SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID), 
											e.wRID, e.wAgentCodeIn, (e.wExpShare - e.wExpShareSettle) as wExpShare, 
											(e.wExpNonShare - e.wExpNonShareSettle) as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, e.wDrinkGrp as wDrinkGrp, e.wCurrCode,
											e.wFxRateLocalToHKD_Exp as wFxRate, e.wLocationGrp, e.wType,wExpGroup
										From #sExpSummaryList e
										Where e.wAgentCodeIn In (Select wAgentCodeIn From #sDeduct_ExpCompareList)
												And e.wLocationGrp = @sLoopComboDecLocationGrp
												And e.wType In ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP') And e.wFreeExp='N'
												And (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
												--And (e.wExpTypeDeductPriority = (@sLoopExpTypeStart -1))	-- deduct 1 to adj to 1,2,3
											--	AND wCurrCode = @sCommCurrCode AND e.wAgentCodeIn = @sCommAgentCodeIn
										Order by e.wAgentCodeIn, e.wExpTypeDeductPriority, e.wPriority, e.wRecordRID
							END
							--ELSE IF (@sLoopExpTypeStart =3) BEGIN	-- Penalty deduct local only, no global deduct
							--	INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp, wType, wRateType)
							--		SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn, e.wPenaltyRID), 
							--				wRID, e.wAgentCodeIn, (wPenalty - wPenaltySettle),
							--				0 AS wExpNonShare, 0 AS wExpShareSettle, 0 AS wExpNonShareSettle, 0 AS wDrinkGrp, e.wCurrCode, e.wFxRateCurrToHKD_Pen_OrgTran, e.wLocationGrp, 'PENALTY', 'M' --e.wRateType 2016-09-02 Emily Wu 佣金扣罰息果PART不是跟M單的匯率,而統一用月RATE
							--			FROM #sPenaltyList e
							--			WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sDeduct_ExpCompareList)
							--						AND e.wLocationGrp = @sLoopComboDecLocationGrp									
							--						AND (wPenalty - wPenaltySettle) >0
							--						AND @sLoopIsGlobalDeduct = 'N'
							--						--AND e.wCurrCode = @sCommCurrCode AND e.wAgentCodeIn = @sCommAgentCodeIn
							--			ORDER BY e.wAgentCodeIn, e.wPenaltyRID
							--END
							SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
	
	
	
				SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm
				SET @sLoopPointCommStart = 1
				WHILE @sLoopPointCommStart <= @sLoopPointCommCount
				BEGIN
					
					SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wComm, @sCommDeductPenaltyLimitOn = wPenaltyDeductLimitOn, @sCommLocationGrp = wLocationGrp ,
							@sCommCurrCode = wCurrCode ,@sCommIsMacauMthRate = wIsMacauMthRate,@sCommFxRateType = CASE WHEN (wIsMacauMthRate = 'Y' AND wLocationGrp IN ('kor01', 'aust01')) THEN wFxRateType ELSE 'D' END,
							@sIsRewards = wIsRewards
						FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
					Set @sCommRemain = @sComm;
	
	
						
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (Select top 1 wRowID From #sLoopExpDtl 
											Where wAgentCodeIn=@sCommAgentCodeIn And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
											Order by wRowID)
					WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 				
					BEGIN
							SELECT @sExpRid = wRID, @sExpAgentCodeIn = wAgentCodeIn, @sExpShare = (wExpShare-wExpShareSettle), @sExpNonShare = (wExpNonShare-wExpNonShareSettle), @sExpDrinkGrp = wDrinkGrp,
									@sExpCurrCode = wCurrCode, @sExpFinalRate = isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpLocationGrp = wLocationGrp, @sExpType = LTRIM(RTRIM(wType)),
									@sExpGroup  = wExpGroup ,@sExpFxRate =  b.wFxRate, @sRateType = isnull(b.wRateType, 'D')
								FROM #sLoopExpDtl b
								LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = @sCommCurrCode
								 WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sCommCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							 --SELECT @sLoopComboLocationGrp ,@sLoopComboDecLocationGrp
							IF ((SELECT COUNT(*) FROM #sLoopExpDtl b WHERE wRowID = @sLoopExpDtlStart AND wCurrCode = @sCommCurrCode ) != 0 AND @sLoopComm = 1) OR ((SELECT COUNT(*) FROM #sLoopExpDtl b WHERE wRowID = @sLoopExpDtlStart AND wCurrCode != @sCommCurrCode ) != 0 AND @sLoopComm = 2)BEGIN
							
							 --SELECT @sLoopComboLocationGrp ,@sLoopComboDecLocationGrp
							SET @sCommDeduct=0;
							SET @sCommRateDiff = 1
							--IF (@sCommIsMacauMthRate = 'Y')  BEGIN
							--	IF (@sCommCurrCode = 'CNY') BEGIN
							--		SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--		IF (@sCommRateDiff = 1) BEGIN
							--			SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--		END 
	
							--	END 
							--	ELSE BEGIN
							--		SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
							--		IF (@sCommRateDiff = 1) BEGIN
							--			SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
							--		END 
							--	END
							--END 
							--ELSE 
	
							--IF (@sCommFxRateType = 'M' )BEGIN
							--	SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--	IF (@sCommRateDiff = 1) BEGIN
							--		SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--	END 
							--	ELSE BEGIN
							--		SET  @sCommRateDiff = @sCommRateDiff * @sExpFinalRate
							--	END 
							--END 
							--ELSE BEGIN
							--	SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--END 
	
							--IF (@sLoopExpTypeStart = 3 ) BEGIN
								--SELECT  @sCommRateDiff =  @sExpFxRate / (wFxRateDaily/wFxRateDivideDaily) * (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide)  FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
							--END
	
							
							IF (@sCommFxRateType = 'M')
							BEGIN
								IF (@sRateType = 'M')
								BEGIN
									--月Rate
									SELECT @sCommRateDiff = (wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
								END
								ELSE
	                            BEGIN
									IF ((@sCommLocationGrp = 'kor01' AND @sCommCurrCode = 'KRW') OR (@sCommLocationGrp = 'aust01' AND @sCommCurrCode = 'AUD'))
									BEGIN
										-- When ExpCurrCode=CommCurrCode  => 1 * (CommCurrCode to HKD FxRate 日月Rate Diff)
										-- When ExpCurrCode<>CommCurrCode  =>  (ExpCurrCode to CommCurrCode FxRate) * (ExpCurrCode to CommCurrCode FxRate 日月Rate Diff)
										SELECT @sCommRateDiff = (CASE WHEN @sExpCurrCode = @sCommCurrCode THEN 
																	1 * ((c1.wFxRateDaily/c1.wFxRateDivideDaily)/(c1.wFxRate/c1.wFxRateDivide)) 
																ELSE 
																	(CASE WHEN isnull(c.wFxRate/c.wFxRateDivide,0) Not In (0,1) THEN
																		(c.wFxRate/c.wFxRateDivide)
																	ELSE
																		(c.wFxRateDaily/c.wFxRateDivideDaily) * ((c1.wFxRateDaily/c1.wFxRateDivideDaily)/(c1.wFxRate/c1.wFxRateDivide)) 
																	END)
																END)
										FROM #sCurrList c
										cross join #sCurrList c1
										WHERE c.wCurr = @sExpCurrCode AND c.wToCurr = @sCommCurrCode					-- eg. CNY to AUD (For ExpCurrCode<>CommCurrCode)
												And  c1.wCurr = @sCommCurrCode AND c1.wToCurr = 'HKD'					-- eg. AUD to HKD (For ExpCurrCode=CommCurrCode, use HKD base to find 日月Rate Diff)
									END
									ELSE
									BEGIN
										--日Rate
										SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
									END
								END
							END
							ELSE
							BEGIN
								IF (@sRateType = 'M')
								BEGIN
									--月Rate
									SELECT @sCommRateDiff = (wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
								END
	                            ELSE
	                            BEGIN
									--日Rate
									SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
								END
							END
							------------------------------------
							IF (@sCommRemain = 0 OR @sCommAgentCodeIn != @sExpAgentCodeIn) BREAK;		
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)	
							--IF (@sCommCurrCode=@sExpCurrCode) BEGIN
								--SET @sCommFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
								--SET @sExpFinalRate =1
							--END						
								--SET @sExpFinalRate = @sExpFinalRate * @sCommRateDiff
							SET @sExpFinalRate = @sCommRateDiff
							SET @sCommFinalRatio =@sLoopComboCommDeductRatio 
							------------------------------------
							IF (@sCommRemain > 0 And @sExpShare > 0) 
							BEGIN
								SET @sCommRemain = @sCommRemain * @sCommFinalRatio	
								--SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,@sPointRound,1) END);
								SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare * @sCommRateDiff) THEN @sExpShare ELSE (@sCommRemain / @sCommRateDiff) END);
								SET @sCommDeduct_Org = @sCommDeduct
								--SET @sCommDeduct = CASE WHEN @sLoopExpTypeStart != 3 THEN @sCommDeduct ELSE ROUND(@sCommDeduct,0,1) END
		--select @sCommRemain, @sCommDeduct, @sLoopExpTypeStart
								---
								
								IF (@sLoopExpTypeStart =1) BEGIN
								
									Update #sCommList SET
											wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' THEN ((@sCommDeduct*((ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)))) * -1) ELSE 0 END),
											wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN (@sCommDeduct*((ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1))) * -1) ELSE 0 END)
										Where wRID = @sExpRid;
								
								END
								ELSE IF (@sLoopExpTypeStart =2) BEGIN
							
									Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + (@sCommDeduct) Where wRID = @sExpRid;
								END
								--ELSE IF (@sLoopExpTypeStart =3) BEGIN	-- Penalty deduct local only, no global deduct
								
								--	Update #sPenaltyList Set wPenaltySettle = wPenaltySettle +( @sCommDeduct) Where wRID = @sExpRid;
								--END
								---
								
								Update #sCommList SET
										--wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP', 'PENALTY') THEN Round(@sCommDeduct /@sCommFinalRatio / @sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommPenaltySettle = wCommPenaltySettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='PENALTY' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END)
										wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP', 'PENALTY') THEN @sCommDeduct*@sExpFinalRate /@sCommFinalRatio *(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN @sCommDeduct /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommPenaltySettle = wCommPenaltySettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='PENALTY' THEN @sCommDeduct_Org /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN @sCommDeduct /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END)
									Where wRID = @sCommRid;
								--UPDATE #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + ROUND(@sCommDeduct/@sExpFinalRate,@sPointRound,1) Where wRID = @sExpRid;
								UPDATE #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;
								---
								
								--SET @sCommRemain = @sCommRemain - ROUND(@sCommDeduct/@sExpFinalRate,0,1);
								SET @sCommRemain = @sCommRemain - (@sCommDeduct*@sExpFinalRate);
								SET @sCommRemain = Round(@sCommRemain /@sCommFinalRatio,10);	-- remain revert base on FinalRatio (the real value used)						
		--select 'remain',@sCommRemain, @sCommFinalRatio
							END
							---
							ELSE IF (@sCommRemain > 0 AND @sExpNonShare > 0) 
							BEGIN
								SET @sCommRemain = @sCommRemain * @sCommFinalRatio
								--SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sCommRemain,@sPointRound,1) END);
								SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpNonShare * @sCommRateDiff) THEN @sExpNonShare ELSE (@sCommRemain / @sCommRateDiff) END);
								
								---
								IF (@sLoopExpTypeStart = 2) BEGIN
								--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + ROUND(@sCommDeduct/@sExpFinalRate,@sPointRound,1) Where wRID = @sExpRid;					
									Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sCommDeduct Where wRID = @sExpRid;					
								END
								---
								Update #sCommList SET
										--wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP') THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END)
										wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP') THEN @sCommDeduct*@sExpFinalRate /@sCommFinalRatio*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN @sCommDeduct*@sExpFinalRate /@sCommFinalRatio*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN @sCommDeduct /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END)
									Where wRID = @sCommRid;
								Update #sLoopExpDtl SET wExpNonShareSettle = wExpNonShareSettle + (@sCommDeduct) Where wRID = @sExpRid;
								---
								SET @sCommRemain = @sCommRemain - (@sCommDeduct*@sExpFinalRate);
								SET @sCommRemain = Round(@sCommRemain /@sCommFinalRatio,10);						
							END
							------------------------------------
							
	
							IF ( @sCommDeduct<>0) BEGIN 
								SET @sRelateKeyTmp = 'H_CommDeExp' + CAST (@sCommAgentCodeIn AS VARCHAR(20)) +   '_' + @sCommLocationGrp + '_' + @sExpLocationGrp + '_' +  @sCommCurrCode + '_' + @sExpCurrCode + '_' + CAST(0 AS VARCHAR(1)) +  '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CASE WHEN (@sIsRewards = 'Y') THEN 'CUR_REWARDS_COMM' ELSE 'CUR_COMM' END + '_' +  @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' +  CAST(@sExpFinalRate AS  varchar(18)) + '_'+ @sCommFxRateType
								IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_CommDeExpComm') = 1 BEGIN 
									
									UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + @sCommDeduct /@sCommFinalRatio*@sExpFinalRate
									WHERE
									wRelateKeyTmp =@sRelateKeyTmp
									AND wTranType = 'H_CommDeExpComm'
								END
								ELSE BEGIN
							
		-- print Round(@sDrinkNormalDeduct /@sPointFinalRatio,0,1)
									INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wProcessType,wRelateKeyTmp,wFxRateType) 
									VALUES
									('H_CommDeExpComm', @sCommAgentCodeIn, @sCommCurrCode, @sCommDeduct /@sCommFinalRatio*@sExpFinalRate, @sCommLocationGrp, @sExpLocationGrp,@sCommCurrCode,@sExpFinalRate, CASE WHEN (@sIsRewards = 'Y') THEN 'CUR_REWARDS_COMM' ELSE 'CUR_COMM' END,
									@sRelateKeyTmp,@sCommFxRateType
									 )
								END
								---
								IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType =  'H_CommDeExpExp') = 1 BEGIN 
									UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  @sCommDeduct
									WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType =  'H_CommDeExpExp'
								END
								ELSE BEGIN
		-- print Round(@sDrinkNormalDeduct /@sCardExp_ExpRatio,0,1)
								
									INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp,wFxRateType)
									VALUES
									( 'H_CommDeExpExp', @sCommAgentCodeIn,@sCommCurrCode, @sCommDeduct, @sExpLocationGrp, @sCommLocationGrp, @sExpCurrCode,@sExpFinalRate,@sExpDrinkGrp,@sExpType +  CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									  @sRelateKeyTmp,'D'
									)
								END
							END
						END 
						
						---
						SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
					END;						
					---
					SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
				END;
				---
				SET  @sLoopExpTypeStart =  @sLoopExpTypeStart + 1;
			END
			---
			SET @sLoopComboStart = @sLoopComboStart + 1;
	
	--select @sLoopExpTypeStart
	--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
	--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
	--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
	--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
		END
		
	
		SET @sLoopComm = @sLoopComm + 1
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-07A1-END'
		Print convert(varchar(30), getdate(),121);
	END
--goto spreturn;
/********************	
Select * from #sPenaltyList where wPenaltySettle<>0		
Select * from #sCommList Where wCommExpSettle <>0 or wCommBFExpSettle<>0 or wCommPenaltySettle<>0 or wCommExternalExpSettle<>0
select * from #sRollCommissionDtlSum Where wTranType like N'%Comm%'
goto spreturn;
********************/
			
	/***************************************************
	step 07B1  -> Create #sDeduct_ExpCompareList 
			 -> Use 佣金  - Penalty (Local And Global Location Deduct)
	****************************************************/
	SET @sLoopComm = 1
	WHILE @sLoopComm <= 2 
	BEGIN	
		--SET @sLoopComboStart = 1
		SELECT @sLoopComboCount = COUNT(*) FROM #sLocationGrpPriorityList Where wComboType In ('LC','GC-COMM')
		SET @sLoopComboStart =1
		WHILE @sLoopComboStart <= @sLoopComboCount 
		BEGIN	
			SELECT @sLoopComboType = wComboType, @sLoopIsGlobalDeduct = wIsGlobalDeduct, @sLoopComboLocationGrp = wLocationGrp, @sLoopComboDecLocationGrp = wDeductLocationGrp, @sLoopComboCommDeductRatio = wDeLocGlobalCommDeductRatio	
				FROM #sLocationGrpPriorityList WHERE wSrcSeqId = @sLoopComboStart
			--SET @sLoopIsGlobalDeduct='N'; SET @@sLoopComboCommDeductRatio=1 ; SET @sLoopComboLocationGrp='mac01';SET @sLoopComboDecLocationGrp='mac01';
	
			TRUNCATE TABLE #sDeduct_ExpCompareList
			-- Create #sDeduct_ExpCompareList
			;With cteComm as (
				Select b.wAgentCodeIn, b.wLocationGrp,
						(sum((b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle)
								* (CASE WHEN wFxRateType = 'M' THEN ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ELSE isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) END))
								* @sLoopComboCommDeductRatio) as wCommHKD	-- 1:1 or 8折 (for global comm)					
					from #sCommList b
					LEFT JOIN #sCurrList cl ON b.wCurrCodeLocal = cl.wCurr AND cl.wToCurr = 'HKD'
					Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)> 0
							And b.wLocationGrp=@sLoopComboLocationGrp
					Group by b.wAgentCodeIn, b.wLocationGrp
			)
			,ctePenalty as (
				Select e.wAgentCodeIn, e.wLocationGrp,
						SUM((e.wPenalty - e.wPenaltySettle) * e.wFxRateCurrToHKD_Pen) as wPenaltyHKD 
					From #sPenaltyList e 
					Inner Join (Select wAgentCodeIn From cteComm Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
					Where (wPenalty - wPenaltySettle) > 0
							And e.wLocationGrp=@sLoopComboDecLocationGrp
							And @sLoopIsGlobalDeduct = 'N'	-- Penalty deduct local only, no global deduct
					Group by e.wAgentCodeIn, e.wLocationGrp
			)
			Insert into #sDeduct_ExpCompareList 
					(wAgentCodeIn, wLocationGrp, wCommHKD, wNegCommHKD, wTotalExpHKD, wPenaltyHKD)
				Select c.wAgentCodeIn, c.wLocationGrp, c.wCommHKD, 0, 0, isnull(pen.wPenaltyHKD,0)
					From cteComm c
					Left Join ctePenalty pen on pen.wAgentCodeIn = c.wAgentCodeIn
			---
			SET @sDeduct_ExpCompareCount = isnull((Select count(*) from #sDeduct_ExpCompareList),0)
			---
	--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
	-- select * from #sDeduct_ExpCompareList;goto spreturn
	--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end
	
			-----------------------------------------------------------------		
			-- 佣金 - Penalty
			-- Change @sLoopExpTypeStart: Penalty
			-----------------------------------------------------------------		
			SET @sLoopExpTypeStart = 1
			-----------------------------------------------------------------
			
			WHILE @sLoopExpTypeStart <= 1 And @sDeduct_ExpCompareCount >0
			BEGIN		
					----- Commission ---------------------------------------
					TRUNCATE TABLE #sLoopPointComm
					-----
					INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wComm, wPenaltyDeductLimitOn, wCurrCode, wFxRate,wIsMacauMthRate,wFxRateType, wIsRewards)
					SELECT ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wPriority, b.wCommDeductPriority,ISNULL(sscpl.wPriority, 9)), 
						b.wRID, b.wAgentCodeIn, b.wLocationGrp, 				
						(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle) / (ISNULL(b.wFxRateCurrToLocal,1)/ISNULL(b.wFxRateDivideCurrToLocal,1)),
						(CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn, b.wCurr,
						--(CASE WHEN wFxRateType = 'M' THEN ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ELSE isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) END)
						ISNULL(b.wFxRateCurrToLocal,1)/ISNULL(b.wFxRateDivideCurrToLocal,1),CASE WHEN b.wSettleCurrCode = 'HKD' THEN 'Y' ELSE 'N' END ,b.wFxRateType, b.wIsRewards
					From #sDeduct_ExpCompareList e 
						inner join #sCommList b on b.wAgentCodeIn=e.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
						LEFT  JOIN #sCurrList cl ON b.wCurrCodeLocal = cl.wCurr AND cl.wToCurr = 'HKD'
						Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn And ss.wSetCode='CM_DePenLimit'
						LEFT JOIN #sSettleCurrPriorityList sscpl
							ON b.wLocationGrp = sscpl.wLocationGrp_Source
								AND sscpl.wType = 'COMM'
								AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
								AND sscpl.wCurrCode = b.wCurrCodeLocal
					Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)> 0
					AND b.wLocationGrp = @sLoopComboLocationGrp
					ORDER BY b.wAgentCodeIn,
					b.wCommDeductPriority,
					ISNULL(sscpl.wPriority, 9)
	
	
				
	--select @sLoopExpTypeStart
	--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
	--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
					----- Expense ---------------------------------------
					-- Change @sLoopExpTypeStart: Penalty
					TRUNCATE TABLE #sLoopExpDtl			
					-----
					-- Penalty deduct local only, no global deduct
					INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp, wType, wRateType)
					SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn, e.wPenaltyRID), 
						wRID, e.wAgentCodeIn, (wPenalty - wPenaltySettle),
						0 AS wExpNonShare, 0 AS wExpShareSettle, 0 AS wExpNonShareSettle, 0 AS wDrinkGrp, e.wCurrCode, e.wFxRateCurrToHKD_Pen_OrgTran, e.wLocationGrp, 'PENALTY', 'M' --e.wRateType 2016-09-02 Emily Wu 佣金扣罰息果PART不是跟M單的匯率,而統一用月RATE
					FROM #sPenaltyList e
					WHERE wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sDeduct_ExpCompareList)
								AND e.wLocationGrp = @sLoopComboDecLocationGrp									
								AND (wPenalty - wPenaltySettle) >0
								AND @sLoopIsGlobalDeduct = 'N'
								--AND e.wCurrCode = @sCommCurrCode AND e.wAgentCodeIn = @sCommAgentCodeIn
					ORDER BY e.wAgentCodeIn, e.wPenaltyRID
					SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
	
	
	
					SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm
					SET @sLoopPointCommStart = 1
					WHILE @sLoopPointCommStart <= @sLoopPointCommCount
																																																																																																																																																																																																																																																											BEGIN
					
					SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wComm, @sCommDeductPenaltyLimitOn = wPenaltyDeductLimitOn, @sCommLocationGrp = wLocationGrp ,
							@sCommCurrCode = wCurrCode ,@sCommIsMacauMthRate = wIsMacauMthRate,@sCommFxRateType = CASE WHEN (wIsMacauMthRate = 'Y' AND wLocationGrp IN ('kor01', 'aust01')) THEN wFxRateType ELSE 'D' END,
							@sIsRewards = wIsRewards
						FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
					Set @sCommRemain = @sComm;
	
	
						
					-----------------------------------------------------
					SET @sLoopExpDtlStart = (Select top 1 wRowID From #sLoopExpDtl 
											Where wAgentCodeIn=@sCommAgentCodeIn And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
											Order by wRowID)
					WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 				
					BEGIN
							SELECT @sExpRid = wRID, @sExpAgentCodeIn = wAgentCodeIn, @sExpShare = (wExpShare-wExpShareSettle), @sExpNonShare = (wExpNonShare-wExpNonShareSettle), @sExpDrinkGrp = wDrinkGrp,
									@sExpCurrCode = wCurrCode, @sExpFinalRate = isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpLocationGrp = wLocationGrp, @sExpType = LTRIM(RTRIM(wType)),
									@sExpGroup  = wExpGroup ,@sExpFxRate =  b.wFxRate, @sRateType = isnull(b.wRateType, 'D')
								FROM #sLoopExpDtl b
								LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = @sCommCurrCode
								 WHERE wRowID = @sLoopExpDtlStart
							--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sCommCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
							 --SELECT @sLoopComboLocationGrp ,@sLoopComboDecLocationGrp
							IF ((SELECT COUNT(*) FROM #sLoopExpDtl b WHERE wRowID = @sLoopExpDtlStart AND wCurrCode = @sCommCurrCode ) != 0 AND @sLoopComm = 1) OR ((SELECT COUNT(*) FROM #sLoopExpDtl b WHERE wRowID = @sLoopExpDtlStart AND wCurrCode != @sCommCurrCode ) != 0 AND @sLoopComm = 2)BEGIN
							
							 --SELECT @sLoopComboLocationGrp ,@sLoopComboDecLocationGrp
							SET @sCommDeduct=0;
							SET @sCommRateDiff = 1
							--IF (@sCommIsMacauMthRate = 'Y')  BEGIN
							--	IF (@sCommCurrCode = 'CNY') BEGIN
							--		SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--		IF (@sCommRateDiff = 1) BEGIN
							--			SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--		END 
	
							--	END 
							--	ELSE BEGIN
							--		SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
							--		IF (@sCommRateDiff = 1) BEGIN
							--			SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
							--		END 
							--	END
							--END 
							--ELSE 
	
							--IF (@sCommFxRateType = 'M' )BEGIN
							--	SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--	IF (@sCommRateDiff = 1) BEGIN
							--		SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--	END 
							--	ELSE BEGIN
							--		SET  @sCommRateDiff = @sCommRateDiff * @sExpFinalRate
							--	END 
							--END 
							--ELSE BEGIN
							--	SELECT @sCommRateDiff =(wFxRateDaily/wFxRateDivideDaily)  FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode 
							--END 
	
							--IF (@sLoopExpTypeStart = 3 ) BEGIN
								--SELECT  @sCommRateDiff =  @sExpFxRate / (wFxRateDaily/wFxRateDivideDaily) * (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide)  FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
							--END
	
							
							IF (@sCommFxRateType = 'M')
							BEGIN
								IF (@sRateType = 'M')
								BEGIN
									--月Rate
									SELECT @sCommRateDiff = (wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
								END
								ELSE
	                            BEGIN
									IF ((@sCommLocationGrp = 'kor01' AND @sCommCurrCode = 'KRW') OR (@sCommLocationGrp = 'aust01' AND @sCommCurrCode = 'AUD'))
									BEGIN
										-- When ExpCurrCode=CommCurrCode  => 1 * (CommCurrCode to HKD FxRate 日月Rate Diff)
										-- When ExpCurrCode<>CommCurrCode  =>  (ExpCurrCode to CommCurrCode FxRate) * (ExpCurrCode to CommCurrCode FxRate 日月Rate Diff)
										SELECT @sCommRateDiff = (CASE WHEN @sExpCurrCode = @sCommCurrCode THEN 
																	1 * ((c1.wFxRateDaily/c1.wFxRateDivideDaily)/(c1.wFxRate/c1.wFxRateDivide)) 
																ELSE 
																	(CASE WHEN isnull(c.wFxRate/c.wFxRateDivide,0) Not In (0,1) THEN
																		(c.wFxRate/c.wFxRateDivide)
																	ELSE
																		(c.wFxRateDaily/c.wFxRateDivideDaily) * ((c1.wFxRateDaily/c1.wFxRateDivideDaily)/(c1.wFxRate/c1.wFxRateDivide)) 
																	END)
																END)
										FROM #sCurrList c
										cross join #sCurrList c1
										WHERE c.wCurr = @sExpCurrCode AND c.wToCurr = @sCommCurrCode					-- eg. CNY to AUD (For ExpCurrCode<>CommCurrCode)
												And  c1.wCurr = @sCommCurrCode AND c1.wToCurr = 'HKD'					-- eg. AUD to HKD (For ExpCurrCode=CommCurrCode, use HKD base to find 日月Rate Diff)
									END
									ELSE
									BEGIN
										--日Rate
										SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
									END
								END
							END
							ELSE
							BEGIN
								IF (@sRateType = 'M')
								BEGIN
									--月Rate
									SELECT @sCommRateDiff = (wFxRate/wFxRateDivide) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
								END
	                            ELSE
	                            BEGIN
									--日Rate
									SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode
								END
							END
							------------------------------------
							IF (@sCommRemain = 0 OR @sCommAgentCodeIn != @sExpAgentCodeIn OR @sCommDeductPenaltyLimitOn='Y') BREAK;		
							-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)	
							--IF (@sCommCurrCode=@sExpCurrCode) BEGIN
								--SET @sCommFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
								--SET @sExpFinalRate =1
							--END						
								--SET @sExpFinalRate = @sExpFinalRate * @sCommRateDiff
							SET @sExpFinalRate = @sCommRateDiff
							SET @sCommFinalRatio =@sLoopComboCommDeductRatio 
							------------------------------------
							IF (@sCommRemain > 0 And @sExpShare > 0) 
							BEGIN
								SET @sCommRemain = @sCommRemain * @sCommFinalRatio	
								--SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,@sPointRound,1) END);
								SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare * @sCommRateDiff) THEN @sExpShare ELSE (@sCommRemain / @sCommRateDiff) END);
								SET @sCommDeduct_Org = @sCommDeduct
								SET @sCommDeduct = ROUND(@sCommDeduct,0,1) 
		--select @sCommRemain, @sCommDeduct, @sLoopExpTypeStart
								---
								
								Update #sPenaltyList Set wPenaltySettle = wPenaltySettle +( @sCommDeduct) Where wRID = @sExpRid;
								---
								
								Update #sCommList SET
										--wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP', 'PENALTY') THEN Round(@sCommDeduct /@sCommFinalRatio / @sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommPenaltySettle = wCommPenaltySettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='PENALTY' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END)
										wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP', 'PENALTY') THEN @sCommDeduct*@sExpFinalRate /@sCommFinalRatio *(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN @sCommDeduct /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommPenaltySettle = wCommPenaltySettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='PENALTY' THEN @sCommDeduct_Org /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN @sCommDeduct /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END)
									Where wRID = @sCommRid;
								--UPDATE #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + ROUND(@sCommDeduct/@sExpFinalRate,@sPointRound,1) Where wRID = @sExpRid;
								UPDATE #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;
								---
								
								--SET @sCommRemain = @sCommRemain - ROUND(@sCommDeduct/@sExpFinalRate,0,1);
								SET @sCommRemain = @sCommRemain - (@sCommDeduct_Org * @sExpFinalRate);
								SET @sCommRemain = Round(@sCommRemain /@sCommFinalRatio,10);	-- remain revert base on FinalRatio (the real value used)						
		--select 'remain',@sCommRemain, @sCommFinalRatio
							END
							---
							ELSE IF (@sCommRemain > 0 AND @sExpNonShare > 0) 
							BEGIN
								SET @sCommRemain = @sCommRemain * @sCommFinalRatio
								--SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,@sPointRound,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sCommRemain,@sPointRound,1) END);
								SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpNonShare * @sCommRateDiff) THEN @sExpNonShare ELSE (@sCommRemain / @sCommRateDiff) END);
								
								---
								Update #sCommList SET
										--wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP') THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END),
										--wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN Round(@sCommDeduct /@sCommFinalRatio/@sExpFinalRate/(wFxRateCurrToLocal/wFxRateDivideCurrToLocal),@sPointRound,1) ELSE 0 END)
										wCommExpSettle = wCommExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType Not In ('BF_EXP') THEN @sCommDeduct*@sExpFinalRate /@sCommFinalRatio*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommBFExpSettle = wCommBFExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='N' And @sExpType='BF_EXP' THEN @sCommDeduct*@sExpFinalRate /@sCommFinalRatio*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END),
										wCommExternalExpSettle = wCommExternalExpSettle + (CASE WHEN @sLoopIsGlobalDeduct='Y' THEN @sCommDeduct /@sCommFinalRatio*@sExpFinalRate*(ISNULL(wFxRateCurrToLocal,1)/ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END)
									Where wRID = @sCommRid;
								Update #sLoopExpDtl SET wExpNonShareSettle = wExpNonShareSettle + (@sCommDeduct) Where wRID = @sExpRid;
								---
								SET @sCommRemain = @sCommRemain - (@sCommDeduct*@sExpFinalRate);
								SET @sCommRemain = Round(@sCommRemain /@sCommFinalRatio,10);						
							END
							------------------------------------
							
	
							IF ( @sCommDeduct<>0) BEGIN 
								SET @sRelateKeyTmp = 'H_CommDePen' + CAST (@sCommAgentCodeIn AS VARCHAR(20)) +   '_' + @sCommLocationGrp + '_' + @sExpLocationGrp + '_' +  @sCommCurrCode + '_' + @sExpCurrCode + '_' + CAST(0 AS VARCHAR(1)) +  '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + CASE WHEN (@sIsRewards = 'Y') THEN 'CUR_REWARDS_COMM' ELSE 'CUR_COMM' END  + '_' +  @sExpType + CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END + '_' +  CAST(@sExpFinalRate AS  varchar(18)) + '_'+ @sCommFxRateType
								IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_CommDePenComm') = 1 BEGIN 
									
									UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + @sCommDeduct /@sCommFinalRatio*@sExpFinalRate
									WHERE
									wRelateKeyTmp =@sRelateKeyTmp
									AND wTranType =  'H_CommDePenComm'
								END
								ELSE BEGIN
							
		-- print Round(@sDrinkNormalDeduct /@sPointFinalRatio,0,1)
									INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wProcessType,wRelateKeyTmp,wFxRateType) 
									VALUES
									('H_CommDePenComm', @sCommAgentCodeIn, @sCommCurrCode, @sCommDeduct /@sCommFinalRatio*@sExpFinalRate, @sCommLocationGrp, @sExpLocationGrp,@sCommCurrCode,@sExpFinalRate, CASE WHEN (@sIsRewards = 'Y') THEN 'CUR_REWARDS_COMM' ELSE 'CUR_COMM' END,
									@sRelateKeyTmp,@sCommFxRateType
									 )
								END
								---
								IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_CommDePenExp') = 1 BEGIN 
									UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  @sCommDeduct
									WHERE 
									wRelateKeyTmp = @sRelateKeyTmp
									AND wTranType = 'H_CommDePenExp'
								END
								ELSE BEGIN
		-- print Round(@sDrinkNormalDeduct /@sCardExp_ExpRatio,0,1)
								
									INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp,wFxRateType)
									VALUES
									( 'H_CommDePenExp', @sCommAgentCodeIn,@sCommCurrCode, @sCommDeduct, @sExpLocationGrp, @sCommLocationGrp, @sExpCurrCode,@sExpFinalRate,@sExpDrinkGrp,@sExpType +  CASE WHEN @sExpGroup = 'UO' THEN '_CARD' ELSE '' END,
									  @sRelateKeyTmp,'D'
									)
								END
							END
						END 
						
						---
						SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
					END;						
					---
					SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
				END;
				---
				SET  @sLoopExpTypeStart =  @sLoopExpTypeStart + 1;
			END
			---
			SET @sLoopComboStart = @sLoopComboStart + 1;
	
	--select @sLoopExpTypeStart
	--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
	--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
	--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
	--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
		END
		
	
		SET @sLoopComm = @sLoopComm + 1
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'S-07B1-END'
		Print convert(varchar(30), getdate(),121);
	END

--goto spreturn;
/********************	
Select * from #sPenaltyList where wPenaltySettle<>0		
Select * from #sCommList Where wCommExpSettle <>0 or wCommBFExpSettle<>0 or wCommPenaltySettle<>0 or wCommExternalExpSettle<>0
select * from #sRollCommissionDtlSum Where wTranType like N'%Comm%'
goto spreturn;
********************/	

	---------------------------------------------------------------------------------
	/***************************************************
	step 08  -> Update Expense Remain And Negative Drink Remain	(未扣佣金後)	
	****************************************************/	
	-- Expense Remain (扣佣金後)
	Update #sExpSummaryList Set wExpShareRemain_Final = wExpShare - wExpShareSettle,
								wExpNonShareRemain_Final = wExpNonShare - wExpNonShareSettle	
			Where wType In ('BF_EXP','CUR_EXP') And wFreeExp='N' 
	
	------------------------------------
	-- Negative Drink Remain (扣佣金後)
	--- Update 負積分 (wDrinkshareSettle, wDrinkNonShareSettle, wDrinkShare_NegativeRemain_Final, wDrinkNonShare_NegativeRemain_Final)
	-- 有可能重有drinktoCash 未扣, 因為宜家果扣消費有分共用,不共用積分, 錦扣哂同drinkgrp 積分同佣金後, 有可能再有用剩gei共用or 不共用積分 drinktoCash, 再扣 (refer ---- Current Drink List)
		Update c Set	wDrinkshareSettle = (e.wExpShareSettle * -1),
						wDrinkNonShareSettle = (e.wExpNonShareSettle * -1),
						wDrinkShare_NegativeRemain_Final = wDrinkShare - (e.wExpShareSettle * -1),
						wDrinkNonShare_NegativeRemain_Final = wDrinkNonShare - (e.wExpNonShareSettle * -1),
						wFxRateLocalToHKD_Exp = e.wFxRateLocalToHKD_Exp
			From #sExpSummaryList e
			inner Join #sCommList c on c.wRID = e.wRecordRID
			Where e.wType = 'NEGPOINT_EXP'

/********************	
Select * from #sExpSummaryList Where wType='CUR_EXP' And (wExpShareRemain <> wExpShareRemain_Final) Or (wExpNonShareRemain <> wExpNonShareRemain_Final)
Select * from #sCommList Where (wDrinkShare_NegativeRemain <> wDrinkShare_NegativeRemain_Final) or (wDrinkNonShare_NegativeRemain <> wDrinkNonShare_NegativeRemain_Final); goto SPReturn;   
********************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 09 -> Check BF remain, Current Drink Remain (Expire)
			   remain drink which is expire at current period will Change Drink to Cash (DrinkToCash)
	****************************************************/	
	----- BF Drink to Cash (Get Setting) (Only Share Drink (共用) can change to cash)
	DECLARE @sMacauDrinkToCashRate NUMERIC(18,4), @sMacauDrinkToCashRate_Share NUMERIC(18,4)
	DECLARE @sPhilipDrinkToCashRate NUMERIC(18,4), @sPhilipDrinkToCashRate_Share NUMERIC(18,4)

	INSERT INTO @sDrinkToCashRateList
	        ( wLocationGrp ,
	          wDrinkToCashRate ,
	          wDrinkToCashRate_Share
	        )
	SELECT lc.wLocationGrp,
		MAX(s.wDrinkToCashRate) AS wDrinkToCashRate,
		MAX(s.wDrinkToCashRate_Share) AS wDrinkToCashRate_Share
	FROM eSettleItemSet s
	INNER JOIN #sLocCompList lc
		ON lc.wCompNo = s.wCompNo
			AND lc.wCageCodeIn = s.wCageCodeIn
			AND wDrinkGrp = 0
	WHERE s.wRollTypeCode = 'C'
		AND s.wType = 'D'
		AND (
			s.wDrinkToCashRate <> 0
			OR s.wDrinkToCashRate_Share <> 0
			)
		AND (
			s.wEffectYearMth <= @pYearMth
			AND (
				s.wExpireYearMth = ''
				OR s.wExpireYearMth >= @pYearMth
				)
			)
		AND s.wLineGrp = @pLineGrp
	GROUP BY lc.wLocationGrp

	SELECT TOP 1
		@sMacauDrinkToCashRate = ISNULL(sdtcrl.wDrinkToCashRate,0)/100, 
		@sMacauDrinkToCashRate_Share = ISNULL(sdtcrl.wDrinkToCashRate_Share,0)/100
	FROM @sDrinkToCashRateList sdtcrl
	WHERE wLocationGrp = 'mac01'

	SELECT TOP 1
		@sPhilipDrinkToCashRate = ISNULL(sdtcrl.wDrinkToCashRate,0)/100, 
		@sPhilipDrinkToCashRate_Share = ISNULL(sdtcrl.wDrinkToCashRate_Share,0)/100
	FROM @sDrinkToCashRateList sdtcrl
	WHERE wLocationGrp = 'philip02'
--Select @sMacauDrinkToCashRate, @sMacauDrinkToCashRate_Share, @sPhilipDrinkToCashRate, @sPhilipDrinkToCashRate_Share

	---- Get Share List
	Insert into #sShareList
	        ( wAgentCodeIn,
	          wHasMacauCapital,
	          wHasForeignCapital
	        )
	SELECT e.wAgentCodeIn, 
		CASE WHEN (SUM(ISNULL(e.wCapitalAmt, 0)) > 0) THEN 'Y' ELSE 'N' END, 
		CASE WHEN (SUM(ISNULL(e.wForeignCapitalAmt, 0)) > 0) THEN 'Y' ELSE 'N' END
	FROM eCreditTran e
	INNER JOIN (
		SELECT wAgentCodeIn,
			e.wCurrCode,
			max(wCurDateTime) AS wInputDateTime
		FROM eCreditTran e
		WHERE convert(VARCHAR(8), wCurDateTime, 112) <= @sEndDateStr
		GROUP BY wAgentCodeIn,
			e.wCurrCode
		) c
		ON e.wAgentCodeIn = c.wAgentCodeIn
			AND e.wCurrCode = c.wCurrCode
			AND e.wCurDateTime = c.wInputDateTime
	WHERE (
			e.wCapitalAmt > 0
			OR e.wForeignCapitalAmt > 0
			)
		AND Convert(VARCHAR(8), e.wCurDateTime, 112) <= @sEndDateStr
	GROUP BY e.wAgentCodeIn

	--- Add AgentLevel 1 and (AgentLevel =0 And wagentcode='COMPANY') to Share List	
	Insert into #sShareList( wAgentCodeIn, wHasMacauCapital, wHasForeignCapital )	
	Select e.wAgentCodeIn, 'Y', 'N' 
	FROM mAgent e
	WHERE wAgentLevel=1 And wType ='AGENT' And wAgentCode between 'A' And 'Z' And len(wAgentCode)=1
	Union ALL
	Select e.wAgentCodeIn, 'Y', 'N' 
	FROM mAgent e
	WHERE wAgentLevel=0 And wType ='SYS' And wAgentCode='COMPANY'
	Union ALL
	SELECT ma.wAgentCodeIn, 'Y', 'Y'
	FROM dbo.mAgent ma
	WHERE ma.wAgentCode_Old IN ('ZCD1', 'UM1', 'ZZ599', 'AA18168', 'AA1558', 
								'AA17779', 'XX53669', 'AA424', 'AAAAY1', 'AA1552', 
								'AA4884', 'AA19999', 'AJC1', 'AJCL13', 'AA10001', 
								'AA1581', 'AA11116', 'AA1000', 'AA1090', 'AA1962',
								'AA36666', 'AA33399', 'XX89595', 'ZZ10092', 'AA15955',
								'AA16888', 'AA632', 'AA18888', 'XX61888', 'AA2068',
								'XX98222', 'XXXA7788', 'AA1795', 'ZZS8282', 'AA16688',
								'AA1446', 'AA26366', 'ZZS3090', 'ZZS3388', 'ZZ7279'
								)		--- 當股東Rate 折現
		AND ma.wType = 'AGENT'
		AND ma.wStatus = 'A'
		AND ma.wAgentCodeIn NOT IN (
			SELECT s.wAgentCodeIn
			FROM #sShareList s
			)

	----- BF Drink, Current Drink to Cash And Point Value which convert to Cash (Only Share Drink (共用) can change to cash if Expire)
	UPDATE p
	SET wDrinkShareToCash_Point = (
			CASE WHEN p.wDrinkGrp = 0
					AND p.wExpirePeriod = @pYearMth 
					AND p.wIsDrinkToCash = 'Y' 
			THEN ROUND(ISNULL((wDrinkShare - wDrinkShareSettle), 0), 0, 1) 
			ELSE 0 END
			),
		--wDrinkShareToCash = (
		--	CASE WHEN p.wDrinkGrp = 0
		--			AND p.wExpirePeriod = @pYearMth
		--			AND p.wIsDrinkToCash = 'Y' 
		--	THEN isnull(ROUND((wDrinkShare - wDrinkShareSettle), 0, 1) * CAST((CASE WHEN (s.wAgentCodeIn IS NOT NULL AND p.wLocationGrp <> 'philip02' AND s.wHasMacauCapital = 'Y') THEN @sMacauDrinkToCashRate_Share 
		--																			WHEN (s.wAgentCodeIn IS NOT NULL AND p.wLocationGrp = 'philip02' AND s.wHasForeignCapital = 'Y') THEN @sPhilipDrinkToCashRate_Share
		--																			WHEN (s.wAgentCodeIn IS NOT NULL AND p.wLocationGrp = 'philip02' AND s.wHasForeignCapital = 'N') THEN @sPhilipDrinkToCashRate
		--																			ELSE @sMacauDrinkToCashRate END) AS NUMERIC(18, 4)), 0) 
		--	ELSE 0 END
		--	),
		--wDrinkToCashRate = (CASE WHEN p.wIsDrinkToCash = 'N' THEN 0 ELSE (CASE WHEN (s.wAgentCodeIn IS NOT NULL AND p.wLocationGrp <> 'philip02' AND s.wHasMacauCapital = 'Y') THEN @sMacauDrinkToCashRate_Share 
		--																	   WHEN (s.wAgentCodeIn IS NOT NULL AND p.wLocationGrp = 'philip02' AND s.wHasForeignCapital = 'Y') THEN @sPhilipDrinkToCashRate_Share
		--																	   WHEN (s.wAgentCodeIn IS NOT NULL AND p.wLocationGrp = 'philip02' AND s.wHasForeignCapital = 'N') THEN @sPhilipDrinkToCashRate
		--																	   ELSE @sMacauDrinkToCashRate END) END)

		-- OP#8696 全球積分一對一互通及澳洲積分改可折現, 現時Live setting (2017-11-20) 得50 (NonShare), 70 (Share)
		wDrinkShareToCash = (
			CASE WHEN p.wDrinkGrp = 0
					AND p.wExpirePeriod = @pYearMth
					AND p.wIsDrinkToCash = 'Y' 
			THEN isnull(ROUND((wDrinkShare - wDrinkShareSettle), 0, 1) * CAST((CASE WHEN (s.wHasMacauCapital = 'Y' OR s.wHasForeignCapital = 'Y') THEN 0.7 ELSE 0.5 END) AS NUMERIC(18, 4)), 0) 
			ELSE 0 END
			),
		wDrinkToCashRate = (CASE WHEN p.wIsDrinkToCash = 'N' THEN 0 ELSE (CASE WHEN (s.wHasMacauCapital = 'Y' OR s.wHasForeignCapital = 'Y') THEN 0.7 ELSE 0.5 END) END)
	FROM #sPointSummaryList p
	LEFT JOIN #sShareList s
		ON s.wAgentCodeIn = p.wAgentCodeIn
	WHERE p.wType IN ('BF_POINT', 'CURRENT_POINT')

	INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm,wPointRemain, wLocationGrp, wCurrCode,wFxRateCurrToSettle,wProcessType,wRelateSettleLocationGrp) 
	SELECT 'H_DrinkToCash',wAgentCodeIn,wCurrCode,wDrinkShareToCash,wDrinkShareToCash_Point,wLocationGrp,wCurrCode,1,wType,wLocationGrp FROM #sPointSummaryList WHERE wDrinkShareToCash != 0  AND wType In ('BF_POINT', 'CURRENT_POINT')
	
	---------------------------------------------------------------------------------
	-- Point expire 
	INSERT INTO #sRollCommissionDtlSum (
		wTranType,
		wAgentCodeIn,
		wSettleCurrCode,
		wSettleComm,
		wPointRemain,
		wLocationGrp,
		wCurrCode,
		wFxRateCurrToSettle,
		wProcessType,
		wRelateSettleLocationGrp,
		wDrinkGrp
		)
	SELECT 'H_PointExpire',
		wAgentCodeIn,
		wCurrCode,
		0,
		CASE WHEN ((spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0) THEN (spsl.wDrinkShare - spsl.wDrinkShareSettle)
			 WHEN ((spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0) THEN (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
			 ELSE 0 END,
		wLocationGrp,
		wCurrCode,
		1,
		wType,
		wLocationGrp,
		wDrinkGrp
	FROM #sPointSummaryList spsl
	WHERE spsl.wType IN ('BF_TELB_POINT', 'CUR_TELB_POINT', 'MTHINT_POINT', 'BF_POINT')
		AND (
			(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
			OR (spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
			)
		AND spsl.wIsDrinkToCash = 'N'
		AND spsl.wExpirePeriod = @pYearMth

/************
Select * from #sPointSummaryList
Select * from #sPointSummaryList Where wDrinkShareToCash <> 0; goto SPReturn;
*************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 10  -> 前欠費 (Expire), 共用消費 (Expire) Change to DrinkToCash (wDrinkShareToCash) And Deduct Remain IOU Penalty after Commission Deduct
			 -> can only use DrinkGrp=0 gei DrinkToCash (wDrinkShareToCash)
	****************************************************/	
	-- Old Method (cancel at 201506): 
		-- Use 共用 BF Drink (Expire), 共用 Cur Drink (Expire), 共用 Import 馬尼拉,澳門 Drink[if oversea] (Expire) to Deduct Remain IOU Penalty after Commission Deduct
		-- can only use 共用 BF Drink, 共用 Cur Drink, 共用 Import 馬尼拉,澳門 Drink which is expire at current period And DrinkGrp = 0 to deduct iou penalty
	-- New Method: 
		-- BF Drink (Expire), 共用 Cur Drink (Expire) Change to DrinkToCash And Deduct Remain IOU Penalty after Commission Deduct
		-- don't use Import 馬尼拉,澳門 Drink[if oversea] (Expire) because we will not change import point to DrinkToCash
	-- Skip BF Drink (Expire), Cur Drink (Expire), 共用 Import 馬尼拉,澳門 Drink[if oversea] (Expire) to Deduct Remain IOU Penalty when find at exlcude setting (eg. N Line)
	Declare @sExpireDrinkDeductPenalty_Exclude nvarchar(50)
	select @sExpireDrinkDeductPenalty_Exclude=wValue from mSysTable where wItemCode ='MthEnd_ExpireDrinkDeductPenalty_Exclude'
	if isnull(@sExpireDrinkDeductPenalty_Exclude,'') !='' BEGIN
		IF PATINDEX('%|'+ @pLineGrp +'|%', @sExpireDrinkDeductPenalty_Exclude) > 0 Begin -- LineGrp find at string
			GOTO Step_DrinkToCash;
		END
	END
	----------------------	
	-- Process Deduct Penalty (Use BF Drink (Expire), 共用 Cur Drink (Expire) Change to DrinkToCash (wDrinkShareToCash))	
	Declare @sPenRid bigint, @sPenCompNo int, @sPenAgentCodeIn varchar(14), @sPenalty NUMERIC(18,4)
	Declare @sPenRemain NUMERIC(18,4), @sBFDrinkToCash NUMERIC(18,4), @sDrinkShareToCashDeduct NUMERIC(18,4),@sPenLocationGrp VARCHAR(15)
	--
	

	SET @sLoopComboStart = 1
	---
	Update gp Set wSrcSeqId=null From #sLocationGrpPriorityList gp
	Update gp Set wSrcSeqId=gp2.wSrcSeqId
		From #sLocationGrpPriorityList gp
		inner Join 
			(Select (ROW_NUMBER() OVER(ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority)) as wSrcSeqId, wRowId
				FROM #sLocationGrpPriorityList gp 
				Where wComboType In ('LC')) as gp2 on gp2.wRowId=gp.wRowId
--select * from #sLocationGrpPriorityList
	---
	SELECT @sLoopComboCount = COUNT(*) FROM #sLocationGrpPriorityList Where wComboType In ('LC')
	SET @sLoopComboStart =1
	WHILE @sLoopComboStart <= @sLoopComboCount 
	BEGIN	
		SELECT @sLoopComboType = wComboType, @sLoopIsGlobalDeduct = wIsGlobalDeduct, @sLoopComboLocationGrp = wLocationGrp, @sLoopComboDecLocationGrp = wDeductLocationGrp, @sLoopComboCommDeductRatio = wDeLocGlobalCommDeductRatio	
			FROM #sLocationGrpPriorityList WHERE wSrcSeqId = @sLoopComboStart
		--SET @sLoopIsGlobalDeduct='N'; SET @@sLoopComboCommDeductRatio=1 ; SET @sLoopComboLocationGrp='mac01';SET @sLoopComboDecLocationGrp='mac01';

		TRUNCATE TABLE #sDeduct_ExpCompareList
		-- Create #sDeduct_ExpCompareList
		;With cteDrinkToCash as (
			Select b.wAgentCodeIn, b.wLocationGrp,
					(sum((b.wDrinkShareToCash - b.wDrinkShareToCashSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboCommDeductRatio) as wDrinkToCashHKD	-- 1:1 or 8折 (for global comm)								
				from #sPointSummaryList b
				Where b.wType In ('BF_POINT', 'CURRENT_POINT') 
					And (b.wDrinkShareToCash - b.wDrinkShareToCashSettle) >0
					And b.wLocationGrp=@sLoopComboLocationGrp And b.wExpirePeriod = @pYearMth And b.wDrinkGrp= 0
				Group by b.wAgentCodeIn, b.wLocationGrp
		)
		,ctePenalty as (
			Select e.wAgentCodeIn, e.wLocationGrp,
					SUM((e.wPenalty - e.wPenaltySettle) * e.wFxRateCurrToHKD_Pen) as wPenaltyHKD 
				From #sPenaltyList e 
				Inner Join (Select wAgentCodeIn From cteDrinkToCash Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
				Where (wPenalty - wPenaltySettle) > 0
						And e.wLocationGrp=@sLoopComboDecLocationGrp
						And @sLoopIsGlobalDeduct = 'N'	-- Penalty deduct local only, no global deduct
				Group by e.wAgentCodeIn, e.wLocationGrp
		)
		Insert into #sDeduct_ExpCompareList 
				(wAgentCodeIn, wLocationGrp, wCommHKD, wPenaltyHKD)
			Select c.wAgentCodeIn, c.wLocationGrp, c.wDrinkToCashHKD, isnull(pen.wPenaltyHKD,0)
				From cteDrinkToCash c
				Inner Join ctePenalty pen on pen.wAgentCodeIn = c.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
		---
		SET @sDeduct_ExpCompareCount = isnull((Select count(*) from #sDeduct_ExpCompareList),0)
		---
--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
-- select * from #sDeduct_ExpCompareList;goto spreturn
--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end

		-----------------------------------------------------------------		
		SET @sLoopExpTypeStart = 1
		-----------------------------------------------------------------
		--  前欠費 (Expire), 共用消費 (Expire) Change to DrinkToCash (wDrinkShareToCash) And Deduct Remain IOU Penalty after Commission Deduct
		WHILE @sLoopExpTypeStart <= 1 And @sDeduct_ExpCompareCount >0
		BEGIN		
				----- Commission ---------------------------------------
				TRUNCATE TABLE #sLoopPointComm
				-----
				INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wComm, wPenaltyDeductLimitOn, wCurrCode, wFxRate)
					SELECT ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)), b.wRID, b.wAgentCodeIn, b.wLocationGrp, 				
						(b.wDrinkShareToCash - b.wDrinkShareToCashSettle),
						(CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn, 
						b.wCurrCode, b.wFxRateLocalToHKD_Point as wFxRate
					From #sDeduct_ExpCompareList e 
						inner join #sPointSummaryList b on b.wAgentCodeIn=e.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
						Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn And ss.wSetCode='CM_DePenLimit'
						LEFT JOIN #sSettleCurrPriorityList sscpl
							ON b.wLocationGrp = sscpl.wLocationGrp_Source
								AND sscpl.wType = 'POINT'
								AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
								AND sscpl.wCurrCode = b.wCurrCode
					Where b.wType In ('BF_POINT', 'CURRENT_POINT') 
							And (b.wDrinkShareToCash - b.wDrinkShareToCashSettle) >0
							And b.wExpirePeriod = @pYearMth And b.wDrinkGrp= 0
					Order by b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)

			
--select @sLoopExpTypeStart
--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList

			SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm
			SET @sLoopPointCommStart = 1
			WHILE @sLoopPointCommStart <= @sLoopPointCommCount
			BEGIN
				
				SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wComm, @sCommDeductPenaltyLimitOn = wPenaltyDeductLimitOn, @sCommLocationGrp = wLocationGrp ,
						@sCommCurrCode = wCurrCode ,@sCommFxRateToHKD = wFxRate 
					FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
				Set @sCommRemain = @sComm;


					----- Expense ---------------------------------------
				-- Penalty
				TRUNCATE TABLE #sLoopExpDtl			
				-----
				INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp, wType)
					SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn,CASE WHEN wCurrCode = @sCommCurrCode THEN 1 ELSE 2 END, e.wPenaltyRID), 
							wRID, e.wAgentCodeIn, (wPenalty - wPenaltySettle),
							0 as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wDrinkGrp, e.wCurrCode, e.wFxRateCurrToHKD_Pen, e.wLocationGrp, 'PENALTY'
						From #sPenaltyList e
						Where wAgentCodeIn In (Select wAgentCodeIn From #sDeduct_ExpCompareList)
									And e.wLocationGrp = @sLoopComboDecLocationGrp									
									And (wPenalty - wPenaltySettle) >0
									And @sLoopIsGlobalDeduct = 'N'
									AND wCurrCode  = @sCommCurrCode
						Order by e.wAgentCodeIn, e.wPenaltyRID
				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				-----------------------------------------------------
				SET @sLoopExpDtlStart = (Select top 1 wRowID From #sLoopExpDtl 
										Where wAgentCodeIn=@sCommAgentCodeIn And (wExpShare - wExpShareSettle) >0
										Order by wRowID)
				WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 				
				BEGIN		
						SELECT @sExpRid = wRID, @sExpAgentCodeIn = wAgentCodeIn, @sExpShare = (wExpShare-wExpShareSettle), @sExpNonShare = (wExpNonShare-wExpNonShareSettle), @sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode, @sExpFinalRate = isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpLocationGrp = wLocationGrp, @sExpType = LTRIM(RTRIM(wType)) 
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = @sCommCurrCode
							 WHERE wRowID = @sLoopExpDtlStart
						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sCommCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sCommDeduct=0;  
						------------------------------------
						IF (@sCommRemain = 0 OR @sCommAgentCodeIn != @sExpAgentCodeIn OR @sCommDeductPenaltyLimitOn='Y') BREAK;		


						--IF (@sLoopExpTypeStart = 3 ) BEGIN
							SELECT  @sCommRateDiff =  @sExpFxRate / (wFxRateDaily/wFxRateDivideDaily) * (wFxRateDaily/wFxRateDivideDaily)/(wFxRate/wFxRateDivide)  FROM #sCurrList WHERE wCurr = @sCommCurrCode AND wToCurr = 'HKD'
						--END

						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)
						--IF (@sCommCurrCode=@sExpCurrCode) BEGIN
						--	--SET @sCommFxRateToHKD = 1; SET @sExpFxRateToHKD = 1
							SET @sExpFinalRate = 1
						--END						
						SET @sCommFinalRatio = @sLoopComboCommDeductRatio 
						------------------------------------
						IF (@sCommRemain > 0 And @sExpShare > 0) 
						BEGIN
							SET @sCommRemain = @sCommRemain * @sCommFinalRatio	
							--SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,@sPointRound,1) END);
							SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
							SET @sCommDeduct = ROUND(@sCommDeduct,0,1)
	--select @sCommRemain, @sCommDeduct, @sLoopExpTypeStart
							---		
							Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + (@sCommDeduct/@sExpFinalRate) Where wRID = @sExpRid;
							--Update #sPointSummaryList Set wDrinkShareToCashSettle = wDrinkShareToCashSettle + Round( @sCommDeduct /@sCommFinalRatio,@sPointRound,1) Where wRID = @sCommRid;
							--Update #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + ROUND(@sCommDeduct/@sExpFinalRate,0,1) Where wRID = @sExpRid;
							Update #sPointSummaryList Set wDrinkShareToCashSettle = wDrinkShareToCashSettle + @sCommDeduct  Where wRID = @sCommRid;
							Update #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;
							---
							SET @sCommRemain = @sCommRemain - (@sCommDeduct/@sExpFinalRate);
							SET @sCommRemain = Round(@sCommRemain /@sCommFinalRatio,10);	-- remain revert base on FinalRatio (the real value used)						
	--select 'remain',@sCommRemain, @sCommFinalRatio
						
					END 


						IF ( @sCommDeduct<>0) BEGIN 
							SET @sRelateKeyTmp = 'H_CommDePen' + CAST (@sCommAgentCodeIn AS VARCHAR(20)) +   '_' + @sCommLocationGrp + '_' + @sExpLocationGrp + '_' +  @sCommCurrCode + '_' + @sExpCurrCode + '_' + CAST(0 AS VARCHAR(1)) +  '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + 'DRINKTOCASH'  + '_' +  @sExpType + '_' +  CAST(@sExpFinalRate AS  varchar(18))
							IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE
								wRelateKeyTmp =@sRelateKeyTmp
								AND wTranType = 'H_CommDePenComm') = 1 BEGIN 
								UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + @sCommDeduct /@sCommFinalRatio
								WHERE 
								wRelateKeyTmp =@sRelateKeyTmp
								AND wTranType = 'H_CommDePenComm'
							END
							ELSE BEGIN
	-- print Round(@sDrinkNormalDeduct /@sPointFinalRatio,0,1)
								INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wProcessType,wRelateKeyTmp) 
								VALUES
								('H_CommDePenComm', @sCommAgentCodeIn, @sCommCurrCode, @sCommDeduct /@sCommFinalRatio, @sCommLocationGrp, @sExpLocationGrp,@sCommCurrCode,@sExpFinalRate, 'DRINKTOCASH',
								@sRelateKeyTmp)
							END
							---
							IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp =@sRelateKeyTmp
									AND wTranType = 'H_CommDePenExp') = 1 BEGIN 
								UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  @sCommDeduct/@sExpFinalRate
								WHERE 
								wRelateKeyTmp =@sRelateKeyTmp
								AND wTranType = 'H_CommDePenExp'
							END
							ELSE BEGIN
	-- print Round(@sDrinkNormalDeduct /@sCardExp_ExpRatio,0,1)
								INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp)
								VALUES
								('H_CommDePenExp', @sCommAgentCodeIn, @sExpCurrCode,@sCommDeduct/@sExpFinalRate, @sExpLocationGrp, @sCommLocationGrp,@sCommCurrCode,@sExpFinalRate,@sExpDrinkGrp, 'PENALTY',
								@sRelateKeyTmp
								)
							END
						END

					---
					SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
				END;						
				---
				SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
			END;
			---
			SET  @sLoopExpTypeStart =  @sLoopExpTypeStart + 1;
		END
		---
		SET @sLoopComboStart = @sLoopComboStart + 1;

--select @sLoopExpTypeStart
--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
	END


	SET @sLoopComboStart = 1
	---
	Update gp Set wSrcSeqId=null From #sLocationGrpPriorityList gp
	Update gp Set wSrcSeqId=gp2.wSrcSeqId
		From #sLocationGrpPriorityList gp
		inner Join 
			(Select (ROW_NUMBER() OVER(ORDER BY gp.wComboSetNo, gp.wComboType, gp.wLocPointDeductPriority, gp.wDeLocPointDeductPriority)) as wSrcSeqId, wRowId
				FROM #sLocationGrpPriorityList gp 
				Where wComboType In ('LC')) as gp2 on gp2.wRowId=gp.wRowId
--select * from #sLocationGrpPriorityList
	---
	SELECT @sLoopComboCount = COUNT(*) FROM #sLocationGrpPriorityList Where wComboType In ('LC')
	SET @sLoopComboStart =1
	WHILE @sLoopComboStart <= @sLoopComboCount 
	BEGIN	
		SELECT @sLoopComboType = wComboType, @sLoopIsGlobalDeduct = wIsGlobalDeduct, @sLoopComboLocationGrp = wLocationGrp, @sLoopComboDecLocationGrp = wDeductLocationGrp, @sLoopComboCommDeductRatio = wDeLocGlobalCommDeductRatio	
			FROM #sLocationGrpPriorityList WHERE wSrcSeqId = @sLoopComboStart
		--SET @sLoopIsGlobalDeduct='N'; SET @@sLoopComboCommDeductRatio=1 ; SET @sLoopComboLocationGrp='mac01';SET @sLoopComboDecLocationGrp='mac01';

		TRUNCATE TABLE #sDeduct_ExpCompareList
		-- Create #sDeduct_ExpCompareList
		;With cteDrinkToCash as (
			Select b.wAgentCodeIn, b.wLocationGrp,
					(sum((b.wDrinkShareToCash - b.wDrinkShareToCashSettle) * b.wFxRateLocalToHKD_Point) * @sLoopComboCommDeductRatio) as wDrinkToCashHKD	-- 1:1 or 8折 (for global comm)								
				from #sPointSummaryList b
				Where b.wType In ('BF_POINT', 'CURRENT_POINT') 
					And (b.wDrinkShareToCash - b.wDrinkShareToCashSettle) >0
					And b.wLocationGrp=@sLoopComboLocationGrp And b.wExpirePeriod = @pYearMth And b.wDrinkGrp= 0
				Group by b.wAgentCodeIn, b.wLocationGrp
		)
		,ctePenalty as (
			Select e.wAgentCodeIn, e.wLocationGrp,
					SUM((e.wPenalty - e.wPenaltySettle) * e.wFxRateCurrToHKD_Pen) as wPenaltyHKD 
				From #sPenaltyList e 
				Inner Join (Select wAgentCodeIn From cteDrinkToCash Group by wAgentCodeIn) p on p.wAgentCodeIn = e.wAgentCodeIn
				Where (wPenalty - wPenaltySettle) > 0
						And e.wLocationGrp=@sLoopComboDecLocationGrp
						And @sLoopIsGlobalDeduct = 'N'	-- Penalty deduct local only, no global deduct
				Group by e.wAgentCodeIn, e.wLocationGrp
		)
		Insert into #sDeduct_ExpCompareList 
				(wAgentCodeIn, wLocationGrp, wCommHKD, wPenaltyHKD)
			Select c.wAgentCodeIn, c.wLocationGrp, c.wDrinkToCashHKD, isnull(pen.wPenaltyHKD,0)
				From cteDrinkToCash c
				Inner Join ctePenalty pen on pen.wAgentCodeIn = c.wAgentCodeIn --and e.wLocationGrp = p.wLocationGrp
		---
		SET @sDeduct_ExpCompareCount = isnull((Select count(*) from #sDeduct_ExpCompareList),0)
		---
--select @sLoopComboType, @sLoopComboLocationGrp, @sLoopComboDecLocationGrp
-- select * from #sDeduct_ExpCompareList;goto spreturn
--if @sLoopComboStart = 5 Begin select * from #sDeduct_ExpCompareList;goto spreturn end

		-----------------------------------------------------------------		
		SET @sLoopExpTypeStart = 1
		-----------------------------------------------------------------
		--  前欠費 (Expire), 共用消費 (Expire) Change to DrinkToCash (wDrinkShareToCash) And Deduct Remain IOU Penalty after Commission Deduct
		WHILE @sLoopExpTypeStart <= 1 And @sDeduct_ExpCompareCount >0
		BEGIN		
			----- Commission ---------------------------------------
			TRUNCATE TABLE #sLoopPointComm
			-----
			INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wComm, wPenaltyDeductLimitOn, wCurrCode, wFxRate)
				SELECT ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)), b.wRID, b.wAgentCodeIn, b.wLocationGrp, 				
					(b.wDrinkShareToCash - b.wDrinkShareToCashSettle),
					(CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn, 
					b.wCurrCode, b.wFxRateLocalToHKD_Point as wFxRate
				From #sDeduct_ExpCompareList e 
					inner join #sPointSummaryList b on b.wAgentCodeIn=e.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
					Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn And ss.wSetCode='CM_DePenLimit'
					LEFT JOIN #sSettleCurrPriorityList sscpl
						ON b.wLocationGrp = sscpl.wLocationGrp_Source
							AND sscpl.wType = 'POINT'
							AND sscpl.wLocationGrp_Target = @sLoopComboDecLocationGrp
							AND sscpl.wCurrCode = b.wCurrCode
				Where b.wType In ('BF_POINT', 'CURRENT_POINT') 
						And (b.wDrinkShareToCash - b.wDrinkShareToCashSettle) >0
						And b.wExpirePeriod = @pYearMth And b.wDrinkGrp= 0
				Order by b.wAgentCodeIn, b.wExpirePeriod, b.wPriority, ISNULL(sscpl.wPriority, 9)

			
--select @sLoopExpTypeStart
--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList

			SELECT @sLoopPointCommCount = COUNT(*) FROM #sLoopPointComm
			SET @sLoopPointCommStart = 1
			WHILE @sLoopPointCommStart <= @sLoopPointCommCount
			BEGIN
				
				SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wComm, @sCommDeductPenaltyLimitOn = wPenaltyDeductLimitOn, @sCommLocationGrp = wLocationGrp ,
						@sCommCurrCode = wCurrCode ,@sCommFxRateToHKD = wFxRate 
					FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
				Set @sCommRemain = @sComm;


					----- Expense ---------------------------------------
				-- Penalty
				TRUNCATE TABLE #sLoopExpDtl			
				-----
				INSERT INTO #sLoopExpDtl(wRowID ,wRID, wAgentCodeIn, wExpShare, wExpNonShare, wExpShareSettle, wExpNonShareSettle, wDrinkGrp, wCurrCode, wFxRate, wLocationGrp, wType)
					SELECT ROW_NUMBER() OVER(ORDER BY e.wAgentCodeIn,CASE WHEN wCurrCode = @sCommCurrCode THEN 1 ELSE 2 END, e.wPenaltyRID), 
							wRID, e.wAgentCodeIn, (wPenalty - wPenaltySettle),
							0 as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wDrinkGrp, e.wCurrCode, e.wFxRateCurrToHKD_Pen, e.wLocationGrp, 'PENALTY'
						From #sPenaltyList e
						Where wAgentCodeIn In (Select wAgentCodeIn From #sDeduct_ExpCompareList)
									And e.wLocationGrp = @sLoopComboDecLocationGrp									
									And (wPenalty - wPenaltySettle) >0
									And @sLoopIsGlobalDeduct = 'N'
									AND wCurrCode != @sCommCurrCode
						Order by e.wAgentCodeIn, e.wPenaltyRID
				-----
				SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl

				-----------------------------------------------------
				SET @sLoopExpDtlStart = (Select top 1 wRowID From #sLoopExpDtl 
										Where wAgentCodeIn=@sCommAgentCodeIn And (wExpShare - wExpShareSettle) >0
										Order by wRowID)
				WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 				
				BEGIN		
						SELECT @sExpRid = wRID, @sExpAgentCodeIn = wAgentCodeIn, @sExpShare = (wExpShare-wExpShareSettle), @sExpNonShare = (wExpNonShare-wExpNonShareSettle), @sExpDrinkGrp = wDrinkGrp,
								@sExpCurrCode = wCurrCode, @sExpFinalRate = isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1), @sExpLocationGrp = wLocationGrp, @sExpType = LTRIM(RTRIM(wType)) 
							FROM #sLoopExpDtl b
							LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND cl.wToCurr = @sCommCurrCode
							 WHERE wRowID = @sLoopExpDtlStart
						--SET @sPointRound = (CASE WHEN @sLoopIsGlobalDeduct='Y' And @sCommCurrCode<>@sExpCurrCode THEN 0 ELSE 10 END) 
						SET @sCommDeduct=0;  
						------------------------------------
						IF (@sCommRemain = 0 OR @sCommAgentCodeIn != @sExpAgentCodeIn OR @sCommDeductPenaltyLimitOn='Y') BREAK;		
						-- (Convert Point to HKD, then Convert HKD to Exp Currency, then 8折 or 1:1 For Card Exp And For global point)
						
						SELECT @sCommRateDiff = (wFxRateDaily/wFxRateDivideDaily) FROM #sCurrList WHERE wCurr = @sExpCurrCode AND wToCurr = @sCommCurrCode			
						SET @sExpFinalRate = @sCommRateDiff
						SET @sCommFinalRatio = @sLoopComboCommDeductRatio 
						------------------------------------
						IF (@sCommRemain > 0 And @sExpShare > 0) 
						BEGIN
							SET @sCommRemain = @sCommRemain * @sCommFinalRatio	
							--SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,@sPointRound,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,@sPointRound,1) END);
							SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare * @sCommRateDiff) THEN @sExpShare ELSE @sCommRemain  / @sCommRateDiff END);
							SET @sCommDeduct = @sCommDeduct
	--select @sCommRemain, @sCommDeduct, @sLoopExpTypeStart
							---		
							Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + (@sCommDeduct) Where wRID = @sExpRid;
							--Update #sPointSummaryList Set wDrinkShareToCashSettle = wDrinkShareToCashSettle + Round( @sCommDeduct /@sCommFinalRatio,@sPointRound,1) Where wRID = @sCommRid;
							--Update #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + ROUND(@sCommDeduct/@sExpFinalRate,0,1) Where wRID = @sExpRid;
							Update #sPointSummaryList Set wDrinkShareToCashSettle = wDrinkShareToCashSettle +   @sCommDeduct /@sCommFinalRatio*@sExpFinalRate Where wRID = @sCommRid;
							Update #sLoopExpDtl SET wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;
							---
							SET @sCommRemain = @sCommRemain - (@sCommDeduct*@sExpFinalRate);
							SET @sCommRemain = Round(@sCommRemain /@sCommFinalRatio,10);	-- remain revert base on FinalRatio (the real value used)						
	--select 'remain',@sCommRemain, @sCommFinalRatio
						
					END 


						IF ( @sCommDeduct<>0) BEGIN 
							SET @sRelateKeyTmp = 'H_CommDePen' + CAST (@sCommAgentCodeIn AS VARCHAR(20)) +   '_' + @sCommLocationGrp + '_' + @sExpLocationGrp + '_' +  @sCommCurrCode + '_' + @sExpCurrCode + '_' + CAST(0 AS VARCHAR(1)) +  '_' + CAST(@sExpDrinkGrp AS VARCHAR(1)) + '_' + 'DRINKTOCASH'  + '_' +  @sExpType + '_' +  CAST(@sExpFinalRate AS  varchar(18))
							IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE
								wRelateKeyTmp =@sRelateKeyTmp
								AND wTranType = 'H_CommDePenComm') = 1 BEGIN 
								UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + @sCommDeduct/@sCommFinalRatio*@sExpFinalRate
								WHERE 
								wRelateKeyTmp =@sRelateKeyTmp
								AND wTranType = 'H_CommDePenComm'
							END
							ELSE BEGIN
	-- print Round(@sDrinkNormalDeduct /@sPointFinalRatio,0,1)
								INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wProcessType,wRelateKeyTmp) 
								VALUES
								('H_CommDePenComm', @sCommAgentCodeIn, @sCommCurrCode, @sCommDeduct /@sCommFinalRatio*@sExpFinalRate, @sCommLocationGrp, @sExpLocationGrp,@sCommCurrCode,@sExpFinalRate, 'DRINKTOCASH',
								@sRelateKeyTmp)
							END
							---
							IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE 
									wRelateKeyTmp =@sRelateKeyTmp
									AND wTranType = 'H_CommDePenExp') = 1 BEGIN 
								UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +   @sCommDeduct 
								WHERE 
								wRelateKeyTmp =@sRelateKeyTmp
								AND wTranType = 'H_CommDePenExp'
							END
							ELSE BEGIN
	-- print Round(@sDrinkNormalDeduct /@sCardExp_ExpRatio,0,1)
								INSERT INTO #sRollCommissionDtlSum (wTranType, wAgentCodeIn, wSettleCurrCode, wSettleComm, wLocationGrp, wRelateSettleLocationGrp,wCurrCode,wFxRateCurrToSettle,wDrinkGrp,wProcessType,wRelateKeyTmp)
								VALUES
								('H_CommDePenExp', @sCommAgentCodeIn, @sCommCurrCode, @sCommDeduct , @sExpLocationGrp, @sCommLocationGrp,@sExpCurrCode,@sExpFinalRate,@sExpDrinkGrp, 'PENALTY',
								@sRelateKeyTmp
								)
							END
						END

					---
					SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
				END;						
				---
				SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
			END;
			---
			SET  @sLoopExpTypeStart =  @sLoopExpTypeStart + 1;
		END
		---
		SET @sLoopComboStart = @sLoopComboStart + 1;

--select @sLoopExpTypeStart
--Select sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList
--select sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList
--select wLocationGrp, sum(wDrinkShareSettle), sum(wDrinkShare-wDrinkShareSettle), sum(wDrinkNonShareSettle), sum(wDrinkNonShare-wDrinkNonShareSettle), sum(wDrinkMixSettle), sum(wDrinkMix-wDrinkMixSettle) from #sPointSummaryList Group by wLocationGrp
--select wLocationGrp, sum(wExpShareSettle), sum(wExpShare-wExpShareSettle), sum(wExpNonShareSettle), sum(wExpNonShare-wExpNonShareSettle) from #sExpSummaryList Group by wLocationGrp
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print '10-END'
		Print convert(varchar(30), getdate(),121);
	END
--goto spreturn;
Step_DrinkToCash:
	
	---------------------------------------------------------------------------------
	/***************************************************
	step 11  -> Create MthEndLst, MthEndLst_Bonus
			 -> update BF drink, BF Remain to Next Month, BF Drink to Cash, Drink Remain, Global Point, Free Drink, DrinkRemain, BF Exp, BF Penalty, 
				Expense, Card Expense, Commission to MthEndLst
	****************************************************/
	-- Update Temp Table From #sPointSummaryList
	/*
		#sPointSummaryList - wDrinkMixSettle, wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShareToCash, wDrinkToCashRate, wExpirePeriod, wAllowToDeductCardExp
		#sExpSummaryList (wFreeExp='Y') - wDrinkShareSettle, wDrinkNonShareSettle
		#sBFDrinkList (wType In BF_POINT, IMPORT_POINT) - wDrinkShareSettle, wDrinkNonShareSettle, wExpirePeriod,  wBFDrinkShareToCash, wBFDRinkNonShareToCash, wAllowToDeductCardExp
		#sCommList - wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkToCash, wDrinkToCashRate, wAllowToDeductCardExp
	*/
	-- Free Expense List
	Update e Set wExpShareSettle = p.wDrinkShareSettle *-1, 
				 wExpNonShareSettle = p.wDrinkNonShareSettle *-1
		From #sExpSummaryList e
			Inner Join #sPointSummaryList p on p.wRecordRID = e.wRID
		Where e.wType='CUR_EXP' And e.wFreeExp = 'Y' And p.wType = 'FREE_POINT'

	-- BF Drink, Month interest Drink 馬尼拉,澳門 Drink List
	Update e Set wBFDrinkShareSettle = p.wDrinkShareSettle, 
				 wBFDrinkNonShareSettle = p.wDrinkNonShareSettle,
				 wExpirePeriod = p.wExpirePeriod,
				 wBFDrinkShareToCash = p.wDrinkShareToCash,
				 wBFDRinkShareToCashSettle = p.wDrinkShareToCashSettle,
				 wBFDrinkNonShareToCash = p.wDrinkNonShareToCash,
				 wAllowToDeductCardExp = p.wAllowToDeductCardExp
		From #sBFDrinkList e
			Inner Join #sPointSummaryList p on p.wRecordRID = e.wRID
	  Where p.wType In ('BF_POINT', 'MTHINT_POINT', 'BF_TELB_POINT')
	 -- UPDATE #sPointSummaryList SET 
  --  	wDrinkMixSettle = ROUND(wDrinkMixSettle,0,1),
  --      wDrinkShareSettle = ROUND(wDrinkShareSettle,0,1),
  --      wDrinkNonShareSettle = ROUND(wDrinkNonShareSettle,0,1),
		--wDrinkShareToCashSettle = ROUND(wDrinkShareToCashSettle,0,1)
	---- Current Drink List
	Update e Set wDrinkShareSettle = p.wDrinkShareSettle * (wFxRateCurrToLocal/wFxRateDivideCurrToLocal) , 
				 wDrinkNonShareSettle = p.wDrinkNonShareSettle* (wFxRateCurrToLocal/wFxRateDivideCurrToLocal),
				 wDrinkShareExpirePeriod = (CASE WHEN e.wDrinkShare <>0 THEN p.wExpirePeriod ELSE '' END),
				 wDrinkNonShareExpirePeriod = (CASE WHEN e.wDrinkNonShare <>0 THEN p.wExpirePeriod ELSE '' END), 
				 wDrinkToCash = (CASE WHEN e.wDrinkShare <>0 THEN p.wDrinkShareToCash * (wFxRateCurrToLocal/wFxRateDivideCurrToLocal) ELSE p.wDrinkNonShareToCash * (wFxRateCurrToLocal/wFxRateDivideCurrToLocal) END), 
				 wDrinkToCashSettle = p.wDrinkShareToCashSettle * (wFxRateCurrToLocal/wFxRateDivideCurrToLocal),
				 wDrinkToCashRate = p.wDrinkToCashRate,
				 wAllowToDeductCardExp = p.wAllowToDeductCardExp
		From #sCommList e
			Inner Join #sPointSummaryList p on p.wRecordRID = e.wRID
		 Where p.wType IN ('CURRENT_POINT')

	---- Update DrinkToCashRate Where PointSummaryList Not Exist (No Rolling, No Point)
	Update e Set wDrinkToCashRate = (CASE WHEN dc.wCompNo is not null THEN 0 ELSE (CASE WHEN s.wAgentCodeIn is not null THEN @sMacauDrinkToCashRate_Share ELSE @sMacauDrinkToCashRate END) END) 
		From #sCommList e
			Left join #sShareList s on s.wAgentCodeIn=e.wAgentCodeIn
			Left Join #sCompExcludeDrinkToCash dc on dc.wCompNo=e.wCompNo
	  Where e.wDrinkToCashRate = 0

/*
Select * from #sBFDrinkList Order by wAgentCodeIn;
Select * from #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0,1)a>0 Order by wAgentCodeIn; 
Select * from #sCommList b Where b.wCommExpSettle<>0 Or b.wCommBFExpSettle<>0 Or b.wCommPenaltySettle<>0 Order by wAgentCodeIn; 
goto SPReturn;
*/
	-- Add Header
	Insert into #sAllCompAgent (wCompNo, wCageCodeIn, wAgentCodeIn )
		Select distinct c.wCompNo, c.wCageCodeIn, p.wAgentCodeIn from #sLocCompList c cross join #sCommList p
				 Where c.wStatus ='A'
	-- 	

	Insert into #sMthEndLst (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wTableType, wPlayType,wChipCode,
			wCurrCode, wCustType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wMI_RollOrg, wMI_Roll , wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink ,
			wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty,
    		wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate, 
			wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth,
    		wDrinkToCash, wDrinkToCashSettle, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
			wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff,
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wShowType, wTranType, wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards)
		Select p.wCompNo, p.wCageCodeIn, p.wAgentCodeIn, '' as wDnAgentCodeIn, '' as wTableType, '' AS  wPlayType,'' AS  wChipCode,
			ccc.wCurrCode as wCurrCode, '' as wCustType, ccc.wCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal,
			sum((CASE WHEN wRollTypeCode ='C' THEN wRollingOrg ELSE 0 END)) as wC_RollOrg,
			sum((CASE WHEN wRollTypeCode ='C' THEN wRolling ELSE 0 END)) as wC_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='C' THEN wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='C' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN wRollTypeCode ='S' THEN wRollingOrg ELSE 0 END)) as wS_RollOrg,
			sum((CASE WHEN wRollTypeCode ='S' THEN wRolling ELSE 0 END)) as wS_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='S' THEN wComm ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN wRollTypeCode ='S' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN wRollTypeCode ='I' THEN wRollingOrg ELSE 0 END)) as wI_RollOrg,
			sum((CASE WHEN wRollTypeCode ='I' THEN wRolling ELSE 0 END)) as wI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='I' THEN wComm ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN wRollTypeCode ='I' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wRollingOrg ELSE 0 END)) as wCI_RollOrg,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wRolling ELSE 0 END)) as wCI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wComm ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN wRollTypeCode ='CI' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wRollingOrg ELSE 0 END)) as wMI_RollOrg,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wRolling ELSE 0 END)) as wMI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wComm ELSE 0 END)) as wMI_Roll,
			sum((CASE WHEN wRollTypeCode ='MI' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			0 as wBFDrink, 0 as wBFDrinkDeduct, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 
			0 as Penalty, 0 as wBFPenalty, 	SUM(wComm) as wCurTotComm, SUM(wDrinkShare+wDrinkNonShare) as wCurTotDrink, 
			0 as wCurTotExp_Org, 0 as wCurTotExp, 0 as wCurTotExp_CardOrg, 0 as wCurTotExp_Card, null as wCurTotExpFxRate,
			round(SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END)),0) as wCurTotDrinkRemain_Share,
			round(SUM((CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)),0) as wCurTotDrinkRemain_NonShare,
			round(SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				 (CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				 ),0) as wDrinkRemain,
			SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				 (CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				 ) as wDrinkToNextMonth, 
			Sum(c.wDrinkToCash) as wDrinkToCash, Sum(wDrinkToCashSettle) AS wDrinkToCashSettle, max(c.wDrinkToCashRate), 
			isnull(Max(wDrinkShareExpirePeriod),'') as wDrinkShareExpirePeriod, isnull(Max(wDrinkNonShareExpirePeriod),'') as wDrinkNonShareExpirePeriod, 
			0 as wBFExpRemain, 0 as wBFExpRemainFinal_Normal, 0 as wBFExpRemainFinal_Card, 0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,			
			-- exclude wCommBFExpSettle,wCommExpSettle, 之後 wCommission 會加番 [未扣佣金前 gei wBFExpRemain, wExpRemain], 加左先係 真正 wCommission
			-- 如果只加 wCommBFExpSettle & wCommExpSettle, 扣唔哂gei Expense 無反映出來 
			-- eg. ExpRemain =100 if Comm 只有80, 錦 Comm[80] - CommExpSettle[80]=0, 其實真正 wCommission係 Comm[80]-ExpRemain[100]=-20 (refer to 'Add wExpRemain to Commission')
			round(SUM(wComm-wCommPenaltySettle-wCommExternalExpSettle),0) as wCommission, 
			0 as wCommissionCutoff,	
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN s.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRate,1) ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRateDivide,1) ELSE null END)) as wFxRateDivideCurrToHKD,
			max(c.wFxRateLocalToHKD_Exp) as wFxRateLocalToHKD_Exp,
			-- Revert the AUD currency to Rolling Currency then change to HKD
			(CASE WHEN max(isnull(s.wSettleCurrCode, ''))<>'' THEN 
					round(SUM((wComm-wCommPenaltySettle-wCommExternalExpSettle) 
								* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
								* c.wFxRateCurrToHKD / c.wFxRateDivideCurrToHKD)
							,0)
				ELSE null END) 
				as wCommissionHKD,	-- exclude wCommExpSettle, wCommExternalExpSettle
			--
			null as wCommissionCutoffHKD, '' as wBonusType, '' as wCondition, '' as wRollTranNo, '' as wShowType, 
			'H' as wTranType, ' ' AS wIsLocalCapital, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType, c.wIsRewards
		From #sAllCompAgent	as p -- modified by Clifford
		LEFT JOIN #sLocCompList lc ON p.wCompNo = lc.wCompNo AND lc.wCageCodeIn = p.wCageCodeIn
		Left Join #sCommList c on c.wCompNo = p.wCompNo AND c.wCageCodeIn = lc.wCageCodeIn And c.wAgentCodeIn = p.wAgentCodeIn
		Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = p.wAgentCodeIn AND s.wLocationGrp  = lc.wLocationGrp
		LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = p.wCompNo
		Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'	-- LocationCurrCode to HKD Fxate (For Drink To Cash)
			-- wAgentCodeIn != '1000000000'
		Group by p.wCompNo, p.wCageCodeIn, p.wAgentCodeIn, ccc.wCurrCode, c.wIsRewards

--/********************	
--select wCompNo, wAgentCodeIn, sum(wComm - wCommBFExpSettle-wCommPenaltySettle), sum(wComm), sum(wCommBFExpSettle), sum(wCommPenaltySettle), sum(wCommExpSettle)
--	from #sCommList Group by wCompNo, wAgentCodeIn;
--select * from #sCommList 
--Select * from #sMthEndLst Where wAgentCodeIn='1000000000'
--select wcommission, wExpRemain, * from #sMthEndLst;goto spreturn;
--Select  sum(round((wBFDrinkShare + wBFDrinkNonShare) * wPointFxRate, 0, 1) )
--						From #sBFDrinkList;
--goto spreturn;

		---------------------------------------------------------------------------------	
		---- update BF drink, BF Remain to Next Month, BF Drink to Cash, Drink Remain, GlobalPoint Use
		---- MthEndLst - DrinkToCash (include Current Drink And BF Drink)
		Update m set wBFDrink= isnull(b.wBFDrink,0), 
					 wBFDrinkDeduct= isnull(b.wBFDrinkDeduct,0),
					 wDrinkToCash= round(isnull(m.wDrinkToCash,0) + isnull(b.wBFDrinkToCash,0),0),
					 wDrinkToCashSettle = round(isnull(m.wDrinkToCashSettle,0) + isnull(b.wBFDrinkToCashSettle,0),0),
					 wDrinkRemain= isnull(m.wDrinkRemain,0) + isnull(b.wDrinkRemain,0),
					 wDrinkToNextMonth= isnull(m.wDrinkToNextMonth,0) + isnull(b.wDrinkRemain,0),
					 ---- GlobalPoint Use (Import 馬尼拉,澳門 Drink), no use now (for old 糧單, 綜合糧單 use eSettleTranDtlSum - 'H_PointDeExp', 'H_PointDePoint')
					 wGlobalPoint_InHKD = isnull(b.wGlobalPoint_InHKD,0),
					 wGlobalPointUse_InHKD= isnull(b.wGlobalPointUse_InHKD,0),
					 wGlobalPointUse_InForeignCurr= isnull(b.wGlobalPointUse_InForeignCurr,0),
					 wGlobalPointFxRateToLocal=0
			From #sMthEndLst m Left Join 
				  (Select bf.wCompNo as wCompNo,
							bf.wCageCodeIn AS wCageCodeIn, 
							wAgentCodeIn, 
							---- BF Drink
							SUM(wBFDrinkShare+wBFDrinkNonShare* (ISNULL(CurrLst.wFxRateCurrToLocal,1) /ISNULL(wFxRateDivideCurrToLocal,1)) ) as wBFDrink,
							SUM(wBFDrinkShareSettle+wBFDrinkNonShareSettle * (ISNULL(CurrLst.wFxRateCurrToLocal,1) /ISNULL(wFxRateDivideCurrToLocal,1))) as wBFDrinkDeduct,
							SUM(wBFDrinkShareToCash+wBFDRinkNonShareToCash * (ISNULL(CurrLst.wFxRateCurrToLocal,1) /ISNULL(wFxRateDivideCurrToLocal,1))) as wBFDrinkToCash,
							SUM(wBFDrinkShareToCashSettle * (ISNULL(CurrLst.wFxRateCurrToLocal,1) /ISNULL(wFxRateDivideCurrToLocal,1))) as wBFDrinkToCashSettle,
							SUM((CASE WHEN wExpirePeriod > @pYearMth 
									THEN (wBFDrinkShare + wBFDrinkNonShare - wBFDrinkShareSettle - wBFDrinkNonShareSettle) * (ISNULL(CurrLst.wFxRateCurrToLocal,1) /ISNULL(wFxRateDivideCurrToLocal,1)) ELSE 0 END)) as wDrinkRemain,
							---- no use now (for old 糧單, 綜合糧單 use eSettleTranDtlSum - 'H_PointDeExp', 'H_PointDePoint')
							SUM(0) as wGlobalPoint_InHKD,
							SUM(0) as wGlobalPointUse_InHKD,
							SUM(0) as wGlobalPointUse_InForeignCurr
							----
						From #sBFDrinkList bf LEFT JOIN 
						(SELECT wCompNo,wCageCodeIn,wCurrCode,wCurrCodeLocal,wFxRateCurrToLocal,wFxRateDivideCurrToLocal  FROM #sMthEndLst GROUP BY wCompNo,wCageCodeIn,wCurrCode,wCurrCodeLocal,wFxRateCurrToLocal,wFxRateDivideCurrToLocal ) AS CurrLst
						ON bf.wCompNo = CurrLst.wCompNo AND CurrLst.wCageCodeIn = bf.wCageCodeIn AND bf.wCurrCode = CurrLst.wCurrCode
						Group by bf.wCompNo, bf.wCageCodeIn, wAgentCodeIn) as b 
				   on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

		---- update Free Expense to Drink, Total Normal Expense (include free expense [負Expense]), Total Card Expense
		Update m set wCurTotDrinkRemain_Share = isnull(wCurTotDrinkRemain_Share,0) + isnull((CASE WHEN cp.wDrinkGrp=0 THEN b.wFreeExp ELSE 0 END),0),
					 wCurTotDrinkRemain_NonShare = isnull(wCurTotDrinkRemain_NonShare,0) + isnull((CASE WHEN cp.wDrinkGrp=1 THEN b.wFreeExp ELSE 0 END),0),
					 wDrinkRemain= isnull(wDrinkRemain,0) + isnull(b.wFreeExp,0),
					 wDrinkToNextMonth= isnull(wDrinkToNextMonth,0) + isnull(b.wFreeExp,0),
					 ----
					 wCurTotExp_Org= isnull(b.wExp_Org,0), 
					 wCurTotExp= isnull(b.wExp,0), 
					 ----
					 wCurTotExp_CardOrg= isnull(b.wCardExp_Org,0), 
					 wCurTotExp_Card= isnull(b.wCardExp,0),
					 ----
					 wCurTotExpFxRate= b.wExpFxRate
			From #sMthEndLst m 
			Left Join 
				(Select (CASE WHEN wFreeExp='N' And wExpGroup='UO' THEN lc.wMainCompNo_Share ELSE wCompNo END) as wCompNo, 
						wAgentCodeIn, 
						---- Free Expense
						SUM((CASE WHEN wFreeExp='Y' And (wExpShare+wExpNonShare-wExpShareSettle-wExpNonShareSettle) < 0 THEN (wExpShare+wExpNonShare-wExpShareSettle-wExpNonShareSettle) * -1 ELSE 0 END)) as wFreeExp,
						---- Total Normal Expense (include 負Expense)
						Round(SUM((CASE WHEN not (wFreeExp='N' And wExpGroup='UO') THEN wExpShare_Org+wExpNonShare_Org ELSE 0 END)),2) as wExp_Org,
						Round(SUM((CASE WHEN not (wFreeExp='N' And wExpGroup='UO') THEN wExpShare+wExpNonShare ELSE 0 END)),2) as wExp,						
						---- Total Card Expense
						round(SUM((CASE WHEN wFreeExp='N' And wExpGroup='UO' THEN wExpShare_Org+wExpNonShare_Org ELSE 0 END)),2) as wCardExp_Org,
						round(SUM((CASE WHEN wFreeExp='N' And wExpGroup='UO' THEN wExpShare+wExpNonShare ELSE 0 END)),2) as wCardExp,
						----
						null as wExpFxRate
					From #sExpSummaryList e
					INNER JOIN (SELECT wLocationGrp,wMainCompNo_Share FROM 	#sLocCompList GROUP BY wLocationGrp,wMainCompNo_Share)
					lc ON e.wLocationGrp = lc.wLocationGrp
					Where wType='CUR_EXP'
					Group by (CASE WHEN wFreeExp='N' And wExpGroup='UO' THEN lc.wMainCompNo_Share ELSE wCompNo END),
							 wAgentCodeIn
				) as b 
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Left JOIN #sLocCompList cp ON cp.wCompNo=m.wCompNo AND cp.wCageCodeIn = m.wCageCodeIn
			Where b.wCompNo is not null

		---- update Drink Remain to zero if Negative
		Update #sMthEndLst Set wDrinkRemain = 0 Where wDrinkRemain < 0

		---- update BF Exp
		Update m set wBFExp=b.wBFExp, wBFExpDeduct=b.wBFExpSettle
			From #sMthEndLst m 
				Left Join 
					(Select wCompNo, wCageCodeIn, wAgentCodeIn, SUM(wExpShare) as wBFExp, SUM(wExpShareSettle) as wBFExpSettle
						From #sExpSummaryList
						Where wType='BF_EXP' 
						Group by wCompNo, wCageCodeIn, wAgentCodeIn) as b
				on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn AND b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null

		---- update BF Penalty		
		--Select * from @sPenaltyList Where wAgentCodeIn='1000010266'					
		Update m set wBFPenalty=b.wPenalty, wPenaltyDeduct=b.wPenaltySettle
			From #sMthEndLst m Left Join 
				(Select wCompNo, wCageCodeIn, wAgentCodeIn, round(SUM(wPenalty * wFxRateCurrToLocal / wFxRateDivideCurrToLocal),0) as wPenalty, 
					round(SUM(wPenaltySettle * wFxRateCurrToLocal / wFxRateDivideCurrToLocal),2) as wPenaltySettle
					From #sPenaltyList Group by wCompNo, wCageCodeIn, wAgentCodeIn) 
				as b on b.wCompNo=m.wCompNo AND b.wCageCodeIn = m.wCageCodeIn AND b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null
--Select *	From #sPenaltyList Where wAgentCodeIn='1000010266'		
--select 1,* from #sMthEndLst;goto spreturn;		

		--- update ExpRemain (Share, Share-Card, NonShare, NonShare-Card), Not Inlcude BF_EXP
		-- 有可能重有drinktoCash 未扣, 因為宜家果扣消費有分共用,不共用積分, 錦扣哂同drinkgrp 積分同佣金後, 有可能再有用剩gei共用or 不共用積分 drinktoCash, 再扣 (refer ---- Current Drink List)
		-- 所以 wExpRemainFinal_Normal & wExpRemainFinal_Card 要再deduct drinktocash
		Update m set wBFExpRemain = round(isnull(b.wBFExpRemain_Normal,0),0) +
									round(isnull(b.wBFExpRemain_Card,0),0),			
					 wBFExpRemainFinal_Normal = round(ISNULL(b.wBFExpRemainFinal_Normal,0),0),
					 wBFExpRemainFinal_Card= round(ISNULL(b.wBFExpRemainFinal_Card,0),0),
					 wExpRemain= round(isnull(b.wExpRemain_Normal,0) + ISNULL(c.wDrink_NegativeRemain_Normal,0),0) +
								 round(isnull(b.wExpRemain_Card,0) + ISNULL(c.wDrink_NegativeRemain_Card,0),0),
					 wExpRemainFinal_Normal = round(ISNULL(b.wExpRemainFinal_Normal,0) + ISNULL(c.wDrink_NegativeRemainFinal_Normal,0) +
													ISNULL(ncomm.wComm_NegativeRemainFinal_Normal, 0),0),
					 wExpRemainFinal_Card= round(isnull(b.wExpRemainFinal_Card,0) + ISNULL(c.wDrink_NegativeRemainFinal_Card,0),0)
			From #sMthEndLst m 
			Left Join 
				(Select lc.wLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wBFExpRemain_Normal,
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wBFExpRemain_Card,
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wBFExpRemainFinal_Normal,
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wBFExpRemainFinal_Card,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Normal,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Card,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Normal,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Card
					From #sExpSummaryList e
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_Share FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share)
					lc ON e.wLocationGrp = lc.wLocationGrp
					 Where wType In ('BF_EXP','CUR_EXP') And wFreeExp='N' And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn,lc.wLastCompNo_Share
				 union all
				 Select lc.wLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wBFExpRemain_Normal,
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wBFExpRemain_Card,
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wBFExpRemainFinal_Normal,
						round(SUM((CASE WHEN wType='BF_EXP' And wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wBFExpRemainFinal_Card,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Normal,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Card,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Normal,
						round(SUM((CASE WHEN wType='CUR_EXP' And wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Card
					From #sExpSummaryList e 
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_NonShare)
					lc ON e.wLocationGrp = lc.wLocationGrp
					Where wType In ('BF_EXP','CUR_EXP') And wFreeExp='N' And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
					Group by wAgentCodeIn,lc.wLastCompNo_NonShare

				) as b
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Left Join 
				(Select lc.wLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM(wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain),2) * -1 as wDrink_NegativeRemain_Normal,
						round(SUM(wDrinkShare_NegativeRemain_Final + wDrinkNonShare_NegativeRemain_Final),2) * -1 as wDrink_NegativeRemainFinal_Normal,
						0 as wDrink_NegativeRemain_Card, 0 as wDrink_NegativeRemainFinal_Card
					From #sCommList e
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_Share FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share)
					lc ON e.wLocationGrp = lc.wLocationGrp
					Where wDrinkShare+ wDrinkNonShare < 0 
						And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn,lc.wLastCompNo_Share
				 union all
				 Select lc.wLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM(wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain),2) * -1 as wDrink_NegativeRemain_Normal,
						round(SUM(wDrinkShare_NegativeRemain_Final + wDrinkNonShare_NegativeRemain_Final),2) * -1 as wDrink_NegativeRemainFinal_Normal,
						0 as wDrink_NegativeRemain_Card, 0 as wDrink_NegativeRemainFinal_Card
					From #sCommList e
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_NonShare)
					lc ON e.wLocationGrp = lc.wLocationGrp
					WHERE wDrinkShare+ wDrinkNonShare < 0 
						And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
					Group by wAgentCodeIn,lc.wLastCompNo_NonShare
				) as c 
				on c.wCompNo=m.wCompNo And c.wAgentCodeIn=m.wAgentCodeIn
			Left Join 
				(Select lc.wLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle),2) * -1 as wComm_NegativeRemainFinal_Normal
					From #sCommList b 
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_Share FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share)
					lc ON b.wLocationGrp = lc.wLocationGrp
					Group by wAgentCodeIn,lc.wLastCompNo_Share Having round(sum(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle),2)<0
				) as ncomm
				on ncomm.wCompNo=m.wCompNo And ncomm.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null or c.wCompNo is not null or ncomm.wCompNo is not null

--select 'A', wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, * from #sMthEndLst;
		-- wExpRemainFinal_Normal & wExpRemainFinal_Card 要再deduct drinktocash
		-- wExpRemainFinal_Normal (0[0],  100>40[0], 30<100[70], 0<100[100]) 
		-- wExpRemainFinal_Card (0[0], 

		Update m set wExpRemainFinal_Normal = round((CASE WHEN wExpRemainFinal_Normal =0 THEN 0 
														  WHEN b.wDrinkToCashRemain >= wExpRemainFinal_Normal THEN 0
														  WHEN b.wDrinkToCashRemain < wExpRemainFinal_Normal THEN (wExpRemainFinal_Normal - b.wDrinkToCashRemain)
													 END),0),
					 wExpRemainFinal_Card= round((CASE WHEN wExpRemainFinal_Card =0 THEN 0
													   WHEN wExpRemainFinal_Normal - b.wDrinkToCashRemain >0 THEN 0
													   WHEN b.wDrinkToCashRemain - wExpRemainFinal_Normal >= wExpRemainFinal_Card THEN 0
													   WHEN b.wDrinkToCashRemain - wExpRemainFinal_Normal < wExpRemainFinal_Card THEN (wExpRemainFinal_Card - (b.wDrinkToCashRemain - wExpRemainFinal_Normal))
												  END),0)
			From #sMthEndLst m 
			Left Join 
				(Select lc.wLastCompNo_Share as wCompNo, wAgentCodeIn, 
						SUM((wDrinkToCash - wDrinkToCashSettle)) as wDrinkToCashRemain
					From #sMthEndLst e
					INNER JOIN #sLocCompList lc 
					ON e.wCompNo = lc.wCompNo
						AND lc.wCageCodeIn = e.wCageCodeIn
					Where wDrinkToCash>0 or wDrinkToCashSettle>0
					Group by wAgentCodeIn,lc.wLastCompNo_Share
				) as b
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null And (wExpRemainFinal_Normal >0 Or wExpRemainFinal_Card>0)	
/* Try Test
--Select * from #sMthEndLst;return;
Select * from #sExpSummaryList order by wagentcodein, wtype; 
Select * from #sPointSummaryList order by wagentcodein, wtype;
select '3a', wDrinkToCash, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommissionHKD, * from #sMthEndLst; goto spreturn;
*/
	--------------------------------------------------------------------------------- 	
	-- Add Drink to Cash to Commission
	Update e Set 
			wCommission= isnull(wCommission,0) + (isnull(e.wDrinkToCash,0) - isnull(e.wDrinkToCashSettle,0)),
			wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
								isnull(wCommissionHKD,0) + 
								((isnull(e.wDrinkToCash,0) - isnull(e.wDrinkToCashSettle,0)) *ISNULL( cug.wGlobalPointFxRate,1)) END) -- LocationCurr to HKD
		From #sMthEndLst e 
			Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
		Where e.wTranType ='H'

	-- Add ExpRemain to Commission (total of Normal and card expremain)
	Update e Set 
			wCommission= isnull(wCommission,0) + (isnull(e.wBFExpRemain,0) * -1) + (isnull(e.wExpRemain,0) * -1),
			wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
								isnull(wCommissionHKD,0) + 
								((isnull(e.wBFExpRemain,0) +isnull(e.wExpRemain,0)) * -1 * cug.wGlobalPointFxRate) END)	-- LocationCurr to HKD
		From #sMthEndLst e 
			Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
		Where e.wTranType ='H' And (e.wBFExpRemain >0 Or e.wExpRemain > 0)   /**** wExpRemain > 0 ******/

/* Try Test
--select 'A', wDrinkToCash, wExpRemain from #sMthEndLst where wExpRemain<>0 or wDrinkToCash <>0
select '3b',isnull(wCommissionHKD,0), isnull(e.wExpRemain,0), cug.wGlobalPointFxRate, wCommissionCutoffHKD, * from #sMthEndLst e
	Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
select '3c', isnull(wCommissionHKD,0) , isnull(f.wCommHKD,0), * from #sMthEndLst e 
		Left Join
			(Select wAgentCodeIn, SUM(wCommission) as wComm, SUM(wCommissionHKD) as wCommHKD 
			From #sMthEndLst Where wTranType = 'H' And wCompNo != @sDefaultMainCompNo Group by wAgentCodeIn) as f on f.wAgentCodeIn=e.wAgentCodeIn
		Where e.wTranType = 'H'	And e.wCompNo = @sDefaultMainCompNo; goto spReturn;
*/

	/*-----------------------------------------------------------------------------------
	If Not Oversea, Sum all commission and use 50 rule (if >50 then 50, if <50 the 0), 
	If Oversea, 本地Currency cut 個位, HKD use 50 rule
	-----------------------------------------------------------------------------------*/
	Update e Set 
			wCommissionCutoff= round(isnull(wCommission,0) + isnull(f.wComm ,0),0),		-- default MainCompNo + non-default MainCompNo
			wCommissionCutoffHKD= (CASE WHEN e.wSettleCurrCode is NULL AND f.wSettleCurrCode IS null THEN null ELSE
										round(isnull(wCommissionHKD,0) + isnull(f.wCommHKD,0),0) END)
		From #sMthEndLst e 
			INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
			LEFT Join
			(Select wAgentCodeIn,lc.wLocationGrp, SUM(wCommission) as wComm, SUM(wCommissionHKD) as wCommHKD,MAX(wSettleCurrCode) AS wSettleCurrCode 
			 FROM #sMthEndLst me
			--WHERE wTranType = 'H' And wCompNo != @sDefaultMainCompNo Group by wAgentCodeIn) as f		--- exclude default MainCompNo
			 INNER JOIN #sLocCompList lc ON lc.wCompNo = me.wCompNo AND lc.wCageCodeIn = me.wCageCodeIn
			 WHERE wTranType = 'H' And me.wCompNo NOT IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain) Group by wAgentCodeIn,lc.wLocationGrp) as f		--- exclude default MainCompNo
				 ON f.wAgentCodeIn=e.wAgentCodeIn AND f.wLocationGrp = lc.wLocationGrp
			
		Where e.wTranType = 'H'	And e.wCompNo IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain)
	--------------
	/*
	UPDATE e
	SET e.wCommissionCutOffHKD = NULL
	--SELECT * 
	FROM #sMthEndLst e 
	LEFT JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
	WHERE mc.wLocationGrp IN ('philip01', 'philip02')
	*/
	--------------
	--Remark by Mark (2016-08-08), 因為澳門出會睇wCommissionCutOffHKD <> 0, 所以直出整數.
	/*
	IF (@sIsOversea ='Y') BEGIN
		--- CommissionCutOff (cut 10位), CommissionCutOfHKD (cut 50位)
		Update e Set wCommissionCutOff = wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),1) as int),
					 wCommissionCutOffHKD =
						(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) < 50 
							THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int)
							ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) +50
						 END)
			From #sMthEndLst e  
			Where (wCommissionCutOff >0 or wCommissionCutOffHKD > 0) and wTranType ='H'
	END
	ELSE BEGIN
		--- CommissionCutOff, CommissionCutOfHKD (cut 50位)
		UPDATE e SET wCommissionCutOff =
					(CASE WHEN CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(wCommissionCutOff AS BIGINT)),2) AS INT) < 50 
						THEN wCommissionCutoff - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(wCommissionCutOff AS BIGINT)),2) AS INT)
						ELSE wCommissionCutoff - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(wCommissionCutOff AS BIGINT)),2) AS INT) +50
						END),
					wCommissionCutOffHKD =
					(CASE WHEN CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(wCommissionCutOffHKD AS BIGINT)),2) AS INT) < 50 
						THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(wCommissionCutOffHKD AS BIGINT)),2) AS INT)
						ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(wCommissionCutOffHKD AS BIGINT)),2) AS INT) +50
						END)
		FROM #sMthEndLst e  
		WHERE wCommissionCutOff >0 AND wTranType ='H'
	END
	*/
--Select 1,* from #sMthEndLst;return;

	------------------------------------------------------------------------------------			
	-- Add Detail
	
		Insert into #sMthEndLst 
		(wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wTableType,  wPlayType,wChipCode,
			wCurrCode, wCustType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , wC_CommOrg ,
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , wS_CommOrg,
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , wI_CommOrg,
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , wCI_CommOrg,
			wMI_RollOrg, wMI_Roll , wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink , wMI_CommOrg,
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty ,
    		wCurTotComm , wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth , 
			wDrinkToCash, wDrinkToCashSettle, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
			wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wShowType, wTranType, wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards)
		Select cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType,  wPlayType, wChipCode,
			cd.wCurr, cd.wCustType, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRollingOrg ELSE 0 END)) as wC_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			max((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			ROUND(SUM((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommOrg ELSE 0 END)),4) as wC_CommOrg,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRollingOrg ELSE 0 END)) as wS_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			max((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			ROUND(SUM((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommOrg ELSE 0 END)),4) as wS_CommOrg,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRollingOrg ELSE 0 END)) as wI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			ROUND(SUM((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommOrg ELSE 0 END)),4) as wI_CommOrg,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRollingOrg ELSE 0 END)) as wCI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			ROUND(SUM((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommOrg ELSE 0 END)),4) as wCI_CommOrg,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wRollingOrg ELSE 0 END)) as wMI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wRolling ELSE 0 END)) as wMI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wCommRate ELSE 0 END)) as wMI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkRate ELSE 0 END)) as wMI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wComm ELSE 0 END)) as wMI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			ROUND(SUM((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wCommOrg ELSE 0 END)),4) as wMI_CommOrg,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(cd.wComm),4) AS wCurTotComm, round(SUM(cd.wDrinkShare+cd.wDrinkNonShare),2) AS wCurTotDrink,0 as wCurTotExp_Org, 0 as wCurTotExp, 0 as wCurTotDrinkRemain_Share, 0 AS wCurTotDrinkRemain_NonShare, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod, 
			0 as wBFExpRemain, 0 as wBFExpRemainFinal_Normal, 0 as wBFExpRemainFinal_Card, 0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cd.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRate ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivide ELSE null END)) as wFxRateDivideCurrToHKD,
			max(cd.wFxRateCurrToHKD) as wFxRateCurrToHKD,
			null as wCommissionHKD, null as wCommissionCutoffHKD, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END) as wBonusType, cd.wCondition, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END) as wRollTranNo, 
			cd.wShowType, 'D', cd.wIsLocalCapital, cd.wIsTelbRolling, cd.wIsSCGunner, cd.wPointSettleType, cd.wIsRewards
		From #sCommListDtl cd
			 Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Group by cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, wPlayType,wChipCode, cd.wCurr, cd.wCustType, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END), cd.wCondition, 
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END),
				cu.wFxRate, cu.wFxRateDivide, cd.wShowType,cd.wCommRate,cd.wDrinkRate,cd.wIsLocalCapital, cd.wIsTelbRolling, cd.wIsSCGunner, cd.wPointSettleType, cd.wIsRewards

	------------------------------------------------------------------------------------
	-- Add Detail (BASE, UPLINE, Bonus)
	Insert into #sMthEndLst_Bonus (wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wPlayType,wChipCode, wCurrCode, wCustType, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wMI_RollOrg, wMI_Roll , wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink , 
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty,
    		wCurTotComm , wCurTotDrink, wCurTotExp, wDrinkRemain, wDrinkToNextMonth, 
			wDrinkPeriod, wDrinkToCash, wDrinkToCashSettle, 
			wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
			wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wFxRateLocalToHKD_Exp, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType
		)		
		Select cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn,  wPlayType,wChipCode,cd.wCurr,cd.wCustType, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRollingOrg ELSE 0 END)) as wC_RollOrg, 
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			max((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRollingOrg ELSE 0 END)) as wS_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			max((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRollingOrg ELSE 0 END)) as wI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRollingOrg ELSE 0 END)) as wCI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wRollingOrg ELSE 0 END)) as wMI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wRolling ELSE 0 END)) as wMI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wCommRate ELSE 0 END)) as wMI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkRate ELSE 0 END)) as wMI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wComm ELSE 0 END)) as wMI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='MI' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wMI_Drink,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(cd.wComm),2) as wCurTotComm, round(SUM(cd.wDrinkShare+cd.wDrinkNonShare),2) as wCurTotDrink, 0 as wCurTotExp, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkPeriod, 0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 
			0 as wBFExpRemain, 0 as wBFExpRemainFinal_Normal, 0 as wBFExpRemainFinal_Card, 0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRate ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivide ELSE null END)) as wFxRateDivideCurrToHKD,
			max(wFxRateLocalToHKD_Exp) as wFxRateLocalToHKD_Exp,
			null as wCommissionCutoffHKD, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END) as wBonusType, cd.wCondition, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END) as wRollTranNo, 'D'
		From #sCommListDtl cd
			Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Where cd.wBonusType != ''
		Group by cd.wCompNo, cd.wCageCodeIn, cd.wAgentCodeIn, cd.wDnAgentCodeIn , wPlayType,wChipCode, cd.wCurr, cd.wCustType, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				 cd.wBonusType, cd.wCondition, cd.wRollTranNo, cu.wFxRate, cu.wFxRateDivide

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print '11-END'
			Print convert(varchar(30), getdate(),121);
		END

--select * from #sCommListDtl order by wBonusType
--select * from #sMthEndLst order by wTranType, wBonusType;return;
--Select * From #sExpSummaryList c Where wType='CUR_EXP' And wFreeExp='Y' And round(c.wExpShare - c.wExpShareSettle,0) < 0
--		And wAgentCodeIn='1000010299'
--Select * From #sCommList c Where wAgentCodeIn='1000010299' 
/********************/
--return
--SELECT * FROM #sMthEndLst RETURN
--select * from #sCommListDtl order by wBonusType RETURN
--SELECT * FROM #sRollList RETURN
--SELECT * FROM #sRollCommissionDtlSum ORDER BY wtranType
	---------------------------------------------------------------------------------
	/***************************************************
	step 12 -> Create RollCommissionDtlSum
	****************************************************/
	/*
		--不包括wCommExpSettle, 要用ExpRemain (未扣佣金前) 先岩, 因為wCommExpSettle 係扣左幾多Expense, 但未扣果D唔知, 同如果澳門出, DrinkToCash 同 ExpRemain 都要用日rate to HKD
		--如果有人民幣,港幣 gei 澳幣佣金可直扣 澳幣超額消費, 因為大家都係日rate(日月一樣)
		--得韓幣同澳幣 gei 澳幣佣金 唔可以直接扣 
		--如果係本地出 就分開每種出佣貨幣出佣
		--如果係澳門出 HKD同人民幣就照出 其他貨幣就用番港幣出
		--Refer 'Revert the AUD currency to Rolling Currency then change to HKD', 'Add Drink to Cash to Commission', 'Add ExpRemain to Commission'
	*/
	--- Add Normal Comm (exclude wCommExpSettle, wCommExternalExpSettle) --- 'H_CommDeComm' = wCommExternalExpSettle
/*
select 'A', sum(wComm), sum(wCommBFExpSettle), sum(wCommPenaltySettle), sum(wCommExternalExpSettle) 
			from #sCommList estd
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = estd.wCurr And cu.wToCurr = estd.wCurrCodeLocal
			GROUP BY estd.wAgentCodeIn, estd.wCurr, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
			wSettleCurrCode, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType
*/
--select sum(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle), sum(b.wCommExpSettle)	from #sCommList b	;goto spreturn		
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType, wIsRewards)
		SELECT 'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, estd.wCurr AS wCurrCode, wCurrCodeLocal,
				estd.wFxRateCurrToLocal, estd.wFxRateDivideCurrToLocal, round(estd.wFxRateCurrToHKD / estd.wFxRateDivideCurrToHKD,6) as wFxRateCurrToHKD,
				SUM(estd.wRollingOrg), ROUND(SUM(wComm-wCommPenaltySettle-wCommExternalExpSettle-wCommExpSettle-wCommBFExpSettle),4) AS wCommLocal,
				estd.wCurr as wSettleCurrCodeOrg,
				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurr ELSE 
					(CASE WHEN estd.wCurr IN ('HKD','CNY') THEN estd.wCurr ELSE 'HKD' END) END) AS wSettleCurrCode,
				NULL AS wSettleComm,
				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE 
					(CASE WHEN estd.wCurr IN ('HKD','CNY') THEN 1 ELSE round(estd.wFxRateCurrToHKD / estd.wFxRateDivideCurrToHKD,6) END) END) AS wFxRateCurrToSettle,
				'Normal', 
				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType, estd.wIsRewards
		FROM #sCommList estd
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = estd.wCurr And cu.wToCurr = estd.wCurrCodeLocal
		Where not (estd.wRollingOrg = 0 And (wComm-wCommPenaltySettle-wCommExternalExpSettle- wCommBFExpSettle)=0)
		GROUP BY estd.wAgentCodeIn, estd.wCurr, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
			wSettleCurrCode, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType, estd.wIsRewards

		INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType, wIsRewards)
		SELECT 'H_Comm', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, estd.wCurr AS wCurrCode, wCurrCodeLocal,
				estd.wFxRateCurrToLocal, estd.wFxRateDivideCurrToLocal, round(estd.wFxRateCurrToHKD / estd.wFxRateDivideCurrToHKD,6) as wFxRateCurrToHKD,
				SUM(estd.wRollingOrg), ROUND(SUM(wComm),4) AS wCommLocal,
				estd.wCurr as wSettleCurrCodeOrg,
				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurr ELSE 
					(CASE WHEN estd.wCurr IN ('HKD','CNY') THEN estd.wCurr ELSE 'HKD' END) END) AS wSettleCurrCode,
				 ROUND(SUM(wCommOrg ),0) AS wSettleComm,
				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE 
					(CASE WHEN estd.wCurr IN ('HKD','CNY') THEN 1 ELSE round(estd.wFxRateCurrToHKD / estd.wFxRateDivideCurrToHKD,6) END) END) AS wFxRateCurrToSettle,
				'Normal', 
				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType, estd.wIsRewards
		FROM #sCommList estd
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = estd.wCurr And cu.wToCurr = estd.wCurrCodeLocal
		Where not (estd.wRollingOrg = 0 And (wComm)=0)
		GROUP BY estd.wAgentCodeIn, estd.wCurr, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
			wSettleCurrCode, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType, estd.wIsRewards

		

--select  'A', wCurrCodeLocal, SUM(wComm), SUM(wcommexpsettle), sum(wCommBFExpSettle), SUM(wCommPenaltySettle), SUM(wCommExternalExpSettle) ,  SUM(wComm - wCommBFExpSettle-wCommPenaltySettle-wCommExternalExpSettle)
--FROM #sCommList estd
--Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = estd.wCurr And cu.wToCurr = estd.wCurrCodeLocal
--		Where not (estd.wRollingOrg = 0 And (wComm - wCommBFExpSettle-wCommPenaltySettle)=0)
--		GROUP BY estd.wAgentCodeIn, estd.wCurr, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
--			wSettleCurrCode, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType

	--- Add Drink To Cash (wCommDeductPriority set to 4, the last deduct priority)
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType,wProcessType)	
	SELECT 'H_OrgPre', 
			p.wAgentCodeIn,
			0 AS wSettleCompNo,
			'' AS wSettleCageCodeIn,
			'' AS wRollType,
			'' AS wPlayType,
			'' AS wChipCode,
			p.wCurrCode,
			lc.wCurr,
			1 AS wFxRateCurrToLocal,
			1 AS wFxRateDivideCurrToLocal,
			ISNULL(cu.wGlobalPointFxRate, 1) AS wFxRateCurrToHKD,
			0 AS wRolling,
			SUM(isnull(p.wDrinkShareToCash, 0) - isnull(p.wDrinkShareToCashSettle, 0)) AS wCommLocal,
			p.wCurrCode,
			p.wCurrCode,
			NULL AS wSettleComm,
			1 AS wFxRateCurrToSettle,
			'',
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN 'Y' ELSE 'N' END)),
			4 AS wCommDeductPriority,
			lc.wLocationGrp,
			'M',
			'DrinkToCash'
	FROM #sPointSummaryList p
	LEFT JOIN #sLocCompList lc
			ON p.wCompNo = lc.wCompNo
				AND lc.wCageCodeIn = p.wCageCodeIn
	LEFT Join #sAgentSettleAtMacauList s 
			ON s.wAgentCodeIn = p.wAgentCodeIn 
				AND s.wLocationGrp = lc.wLocationGrp
	LEFT JOIN #sCurrList cu
		ON cu.wCurr = lc.wCurr
			AND cu.wToCurr = 'HKD'
	WHERE wDrinkShareToCash != 0  AND wType In ('BF_POINT', 'CURRENT_POINT')
	GROUP BY p.wAgentCodeIn, p.wCurrCode, lc.wCurr, lc.wLocationGrp, cu.wGlobalPointFxRate

	/*
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType,wProcessType)	
		SELECT  'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, 				
				estd.wCurrCode, estd.wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, ISNULL(cu.wGlobalPointFxRate,1) as wFxRateCurrToHKD,
				--ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
				0 AS wRolling, 
				SUM(isnull(estd.wDrinkToCash,0)-isnull(estd.wDrinkToCashSettle,0) * (ISNULL(wFxRateCurrToLocal,0)/ISNULL(wFxRateDivideCurrToLocal,0))) AS wCommLocal, 
				estd.wCurrCodeLocal as wSettleCurrCodeOrg,
				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurrCodeLocal ELSE 'HKD' END) AS wSettleCurrCode,
				NULL AS wSettleComm,
				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE cu.wGlobalPointFxRate END) AS wFxRateCurrToSettle,
				'', 
				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, 4 AS wCommDeductPriority,lc.wLocationGrp,'M','DrinkToCash'
		From #sMthEndLst estd 
			Left Join #sCurrList cu on cu.wCurr = estd.wCurrCodeLocal And cu.wToCurr = 'HKD'
			LEFT JOIN #sLocCompList lc ON estd.wCompNo = lc.wCompNo 
		Where estd.wTranType ='H' AND (isnull(estd.wDrinkToCash,0)-isnull(estd.wDrinkToCashSettle,0)) <> 0
		GROUP BY estd.wAgentCodeIn,estd.wCurrCode ,estd.wCurrCodeLocal, cu.wGlobalPointFxRate, wSettleCurrCode,lc.wLocationGrp
		HAVING SUM((isnull(estd.wDrinkToCash,0)-isnull(estd.wDrinkToCashSettle,0))) <>0
	*/


--INSERT INTO #sRollCommissionDtlSum
--			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
--				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType,wProcessType)	
--		SELECT  'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, 				
--				estd.wCurrCode, estd.wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, ISNULL(cu.wGlobalPointFxRate,1) as wFxRateCurrToHKD,
--				--ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
--				0 AS wRolling, 
--				(wBFExpRemainFinal_Normal + wBFExpRemainFinal_Card + wExpRemainFinal_Normal + wExpRemainFinal_Card )  * -1 AS wCommLocal, 
--				estd.wCurrCodeLocal as wSettleCurrCodeOrg,
--				(CASE WHEN estd.wSettleCurrCode IS NULL THEN estd.wCurrCodeLocal ELSE 'HKD' END) AS wSettleCurrCode,
--				NULL AS wSettleComm,
--				(CASE WHEN estd.wSettleCurrCode IS NULL THEN 1 ELSE cu.wGlobalPointFxRate END) AS wFxRateCurrToSettle,
--				'', 
--				(CASE WHEN estd.wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, 4 AS wCommDeductPriority,lc.wLocationGrp,'M','ExpenseRemain'
--		From #sMthEndLst estd	
--			LEFT JOIN #sLocCompList lc ON estd.wCompNo = lc.wCompNo 		
--			Left Join #sCurrList cu on cu.wCurr = estd.wCurrCodeLocal And cu.wToCurr = 'HKD'
--			LEFT JOIN  (SELECT wAgentCodeIn,SUM(wCommLocal) AS wComm FROM #sRollCommissionDtlSum where wTranType = 'H_OrgPre' GROUP BY wAgentCodeIn HAVING(SUM(wCommLocal) <>0) )rc ON  estd.wAgentCodeIn  = rc.wAgentCodeIn   
--		Where estd.wTranType = 'H'--	And estd.wCompNo IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain)
--		AND  rc.wAgentCodeIn IS NULL
--		AND (wBFExpRemainFinal_Normal + wBFExpRemainFinal_Card + wExpRemainFinal_Normal + wExpRemainFinal_Card ) != 0
	
	;WITH cteExpenseRemain AS
	(
		SELECT lc.wLastCompNo_Share AS wCompNo,
			lc.wLastCageCodeIn_Share AS wCageCodeIn,
			wAgentCodeIn,
			wCurrCode,
			ROUND(SUM((wExpShareRemain_Final + wExpNonShareRemain_Final)), 2) AS wExpRemainFinal_Normal
		FROM #sExpSummaryList e
		INNER JOIN ( SELECT wLocationGrp, wLastCompNo_Share, wLastCageCodeIn_Share FROM #sLocCompList GROUP BY wLocationGrp, wLastCompNo_Share, wLastCageCodeIn_Share ) lc
			ON e.wLocationGrp = lc.wLocationGrp
		WHERE wType IN ('BF_EXP', 'CUR_EXP')
			AND wFreeExp = 'N'
			AND wCompNo NOT IN ( SELECT wCompNo FROM #sLocCompList WHERE wDrinkGrp = 1 )
		GROUP BY wAgentCodeIn,
			lc.wLastCompNo_Share,
			lc.wLastCageCodeIn_Share,
			wCurrCode
		UNION ALL
		SELECT lc.wLastCompNo_NonShare AS wCompNo,
			lc.wLastCageCodeIn_NonShare AS wCageCodeIn,
			wAgentCodeIn,
			wCurrCode,
			round(SUM((wExpShareRemain_Final + wExpNonShareRemain_Final)), 2) AS wExpRemainFinal_Normal
		FROM #sExpSummaryList e
		INNER JOIN ( SELECT wLocationGrp, wLastCompNo_NonShare, wLastCageCodeIn_NonShare FROM #sLocCompList GROUP BY wLocationGrp, wLastCompNo_NonShare, wLastCageCodeIn_NonShare ) lc
			ON e.wLocationGrp = lc.wLocationGrp
		WHERE wType IN ('BF_EXP', 'CUR_EXP')
			AND wFreeExp = 'N'
			AND wCompNo IN ( SELECT wCompNo FROM #sLocCompList WHERE wDrinkGrp = 1 )
		GROUP BY wAgentCodeIn,
			lc.wLastCompNo_NonShare,
			lc.wLastCageCodeIn_NonShare,
			wCurrCode
	)
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType,wProcessType)	
	SELECT  'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, 				
			estd.wCurrCode, estd.wCurrCode, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, ISNULL(cu.wGlobalPointFxRate,1) as wFxRateCurrToHKD,
			--ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
			0 AS wRolling, 
			(wExpRemainFinal_Normal)  * -1 AS wCommLocal, 
			estd.wCurrCode as wSettleCurrCodeOrg,
			(CASE WHEN sml.wSettleCurrCode IS NULL THEN estd.wCurrCode ELSE 'HKD' END) AS wSettleCurrCode,
			NULL AS wSettleComm,
			(CASE WHEN sml.wSettleCurrCode IS NULL THEN 1 ELSE cu.wGlobalPointFxRate END) AS wFxRateCurrToSettle,
			'', 
			(CASE WHEN sml.wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, 4 AS wCommDeductPriority,lc.wLocationGrp,'M','ExpenseRemain'
	FROM (
		SELECT *
		FROM cteExpenseRemain
		WHERE wExpRemainFinal_Normal != 0
		) estd
	LEFT JOIN #sLocCompList lc
		ON estd.wCompNo = lc.wCompNo
			AND lc.wCageCodeIn = estd.wCageCodeIn
	LEFT JOIN #sAgentSettleAtMacauList sml
		ON lc.wLocationGrp = sml.wLocationGrp
			AND estd.wAgentCodeIn = sml.wAgentCodeIn
	LEFT JOIN #sCurrList cu
		ON cu.wCurr = estd.wCurrCode
			AND cu.wToCurr = 'HKD'

	--- Update CashToDrink Remain Point (即係幾多分轉左做Cash)
	;With cteDrinkToCash as (
		Select wLocationGrp, wCurrCode, wAgentCodeIn, sum(wDrinkShare - wDrinkShareSettle) as wDrinkRemain 
		From #sPointSummaryList p		
		Where p.wType In ('BF_POINT', 'CURRENT_POINT') And p.wDrinkGrp=0 And p.wExpirePeriod=@pYearMth
		Group by wLocationGrp, wCurrCode, wAgentCodeIn 
	)
	Update ds Set wPointRemain = dc.wDrinkRemain
		From #sRollCommissionDtlSum ds
		inner join cteDrinkToCash dc on dc.wLocationGrp=ds.wLocationGrp And dc.wCurrCode=ds.wCurrCode and dc.wAgentCodeIn=ds.wAgentCodeIn
		Where ds.wTranType='H_OrgPre' And ds.wProcessType='DrinkToCash'
				
	--- Add ExpRemain to Commission
--	INSERT INTO #sRollCommissionDtlSum
--			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, 
--				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType,wProcessType)	
--		SELECT  'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, 
--				estd.wCurrCodeLocal, estd.wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, ISNULL(cu.wGlobalPointFxRate,1) as wFxRateCurrToHKD,
--				--ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
--				0 AS wRolling, 
--				SUM((isnull(estd.wBFExpRemain,0) + isnull(estd.wExpRemain,0)) * -1) AS wCommLocal, 
--				estd.wCurrCodeLocal as wSettleCurrCodeOrg,
--				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurrCodeLocal ELSE 'HKD' END) AS wSettleCurrCode,
--				NULL AS wSettleComm,
--				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE ISNULL(cu.wGlobalPointFxRate,1) END) AS wFxRateCurrToSettle,
--				'', 
--				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, NULL AS wCommDeductPriority
--				,lc.wLocationGrp,'M','ExpRemain'
--		From #sMthEndLst estd 
--			Left Join #sCurrList cu on cu.wCurr = estd.wCurrCodeLocal And cu.wToCurr = 'HKD'
--			--Left Join #sCurrList cu on cu.wCurr = isnull(estd.wCurrCodeLocal, @sLocationCurrCode) And cu.wToCurr = 'HKD'
--			LEFT JOIN #sLocCompList lc ON estd.wCompNo = lc.wCompNo 
--		Where estd.wTranType ='H' AND ((isnull(estd.wBFExpRemain,0) + isnull(estd.wExpRemain,0)) * -1) <> 0
--		GROUP BY estd.wAgentCodeIn, estd.wCurrCodeLocal, ISNULL(cu.wGlobalPointFxRate,1), wSettleCurrCode,lc.wLocationGrp
--		HAVING SUM((isnull(estd.wBFExpRemain,0) + isnull(estd.wExpRemain,0)) * -1) <>0
----select 'A',1, * from #sRollCommissionDtlSum	

--	--- Add Import Commission, Export Commission to Export Location
--	;With cteImportPoint as (
--		SELECT wLocationGrp, wTranType, wSettleCurrCode as wCurr, wAgentCodeIn, 
--				SUM(wSettleComm * (CASE WHEN wTranType In (N'H_CommDeComm') THEN -1 ELSE 1 END)) AS wImpExpComm
--		FROM #sRollCommissionDtlSum 
--		--WHERE wTranType IN (N'H_CommDeExp',N'H_CommDeComm') --- 'H_CommDeComm' = wCommExternalExpSettle
--		WHERE wTranType IN (N'H_CommDeExp') --- 'H_CommDeComm' = wCommExternalExpSettle
--		AND wLocationGrp != wRelateSettleLocationGrp
--		GROUP BY wLocationGrp, wTranType, wSettleCurrCode, wAgentCodeIn
--	)	
--	INSERT INTO #sRollCommissionDtlSum
--			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
--				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType,wProcessType)
--	Select t.wTranType, t.wAgentCodeIn, t.wSettleCompNo, t.wRollType, t.wPlayType, t.wChipCode, t.wCurrCode, t.wCurrCodeLocal, t.wFxRateCurrToLocal, t.wFxRateDivideCurrToLocal, t.wFxRateCurrToHKD,
--			0 as wRolling, t.wImpExpComm as wCommLocal, t.wSettleCurrCodeOrg, t.wSettleCurrCode, t.wSettleComm, t.wFxRateCurrToSettle, t.wRemark, t.wSettleAtMacau, t.wCommDeductPriority, t.wLocationGrp, t.wFxRateType,wImpExpProcessType
--		From (
--			--Select ds.*, p.wImpExpComm, ds.wRemark + '-' + 'ExpComm' as wImpExpRemark
--			--	From cteImportPoint p
--			--	inner join #sRollCommissionDtlSum ds on p.wAgentCodeIn=ds.wAgentCodeIn And p.wCurr=ds.wCurrCodeLocal And p.wLocationGrp=ds.wLocationGrp
--			--	Where ds.wRemark=N'Normal' And p.wTranType=N'H_CommDeComm'
--			--union All
--			Select ds.*, p.wImpExpComm, ds.wProcessType + '-' + 'ImpComm' as wImpExpProcessType
--				From cteImportPoint p
--				inner join #sRollCommissionDtlSum ds on p.wAgentCodeIn=ds.wAgentCodeIn And p.wCurr=ds.wCurrCodeLocal And p.wLocationGrp=ds.wLocationGrp
--				Where ds.wProcessType=N'ExpRemain' And p.wTranType=N'H_CommDeExp'
--		) as t	

--select 'A',1a, * from #sRollCommissionDtlSum;
	-----------------------------------------------------------------
	TRUNCATE TABLE #sLoopExpDtl
	TRUNCATE TABLE #sLoopPointComm
	SET @sLoopPointCommCount = 0
	SET @sLoopPointCommStart = 1
	SET @sLoopExpDtlCount = 0
	SET @sLoopExpDtlStart = 1

--	-- Deduct ExpRemain which settle at current location and not macau (wSettleAtMacau='N')
--	DECLARE @sSCommExpRid bigint, @sSCommExpAgentCodeIn varchar(14), @sSCommExp NUMERIC(18,4), @sSCommLocationGrp VARCHAR(15), @sSCommRid bigint, @sSCommLocal NUMERIC(18,4)
--	DECLARE @sGSCommExpRemain NUMERIC(18,4), @sGSCommLocalRemain NUMERIC(18,4), @sGSCommLocalDeduct NUMERIC(18,4),@sGSCommLocationGrp VARCHAR(15)
		
--		INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wPointShare)
--		Select ROW_NUMBER() OVER(ORDER BY r.wAgentCodeIn),r.wRID, r.wAgentCodeIn,r.wLocationGrp, (r.wCommLocal * -1)
--			From #sRollCommissionDtlSum r		
--			Where r.wSettleAtMacau='N' And wCommLocal < 0 AND wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain','H_DrinkToCash')
--			Order by r.wAgentCodeIn

--	SELECT @sLoopPointCommCount =  COUNT(*) FROM #sLoopPointComm
--	SET @sLoopPointCommStart = 1
--	WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
--	BEGIN
--		SELECT @sSCommExpRid = wRID,  @sSCommExpAgentCodeIn = wAgentCodeIn, @sSCommExp = wPointShare, @sSCommLocationGrp = wLocationGrp FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
--		Set @sGSCommExpRemain = @sSCommExp;
--		-----				
--		TRUNCATE TABLE #sLoopExpDtl
--		INSERT INTO #sLoopExpDtl(wRowID ,wRID,wExpShare)
--			Select ROW_NUMBER() OVER(ORDER BY r.wAgentCodeIn, wCommDeductPriority),r.wRID, r.wCommLocal
--				From #sRollCommissionDtlSum r
--				Where r.wSettleAtMacau='N' And r.wCommLocal > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn AND wLocationGrp = @sSCommLocationGrp
--				Order by r.wAgentCodeIn, wCommDeductPriority

----select 'A',@sGSCommExpRemain
--		SET @sLoopExpDtlStart = 1
--		SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
--		WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount 
--		BEGIN				
--			SELECT @sSCommRid = wRID, @sSCommLocal = wExpShare FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
--			IF (@sGSCommExpRemain = 0) BREAK;
--			IF (@sGSCommExpRemain > 0) 
--			BEGIN
--				SET @sGSCommLocalDeduct = (CASE WHEN (@sGSCommExpRemain >= @sSCommLocal) THEN @sSCommLocal ELSE @sGSCommExpRemain END);	
--				Update #sRollCommissionDtlSum Set wCommLocalSettle = wCommLocalSettle + @sGSCommLocalDeduct Where wRID = @sSCommRid;					
--				Update #sRollCommissionDtlSum Set wCommLocalSettle = wCommLocalSettle + (@sGSCommLocalDeduct * -1) Where wRID = @sSCommExpRid;
--				--select 1, @sSCommRid, @sSCommLocal, @sGSCommExpRemain, @sGSCommLocalDeduct
--				SET @sGSCommExpRemain = @sGSCommExpRemain - @sGSCommLocalDeduct;
--			END
----select 'A', @sGSCommExpRemain, @sGSCommLocalDeduct			
--			SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;		
--		END;	

--		SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
--	END;
--select 'A',1a, * from #sRollCommissionDtlSum;

--	From #sRollCommissionDtlSum r WHERE wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain','H_DrinkToCash')
	-----------------------------------------------------------------
	-- revert from Location Currency to Org Rolling Currency, then change to HKD (settle at macau and outstandinf expremain)
	Update r Set wCommHKD = (r.wCommLocal * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) * wFxRateCurrToHKD,
				 wCommHKDSettle = (r.wCommLocalSettle * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) * wFxRateCurrToHKD
		From #sRollCommissionDtlSum r
		--WHERE (wSettleAtMacau='Y' And wCommLocal>0) Or wCommLocal <0
		Where ((wSettleAtMacau='Y' And wCommLocal>0) Or wCommLocal <0) 
			AND  wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain','H_DrinkToCash','H_PointExpire')

--	---- Deduct ExpRemain which settle at macau (wSettleAtMacau ='Y')
--	TRUNCATE TABLE #sLoopPointComm
--	SET @sLoopPointCommCount = 0
--	SET @sLoopPointCommStart = 1

--		INSERT INTO #sLoopPointComm(wRowID ,wRID, wAgentCodeIn, wLocationGrp, wPointShare)
--		Select ROW_NUMBER() OVER(ORDER BY r.wAgentCodeIn), r.wRID, r.wAgentCodeIn, r.wLocationGrp, (r.wCommHKD * -1)
--			From #sRollCommissionDtlSum r
--			Where wCommHKD < 0
--			AND wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain','H_DrinkToCash')
--			Order by r.wAgentCodeIn

--	SELECT @sLoopPointCommCount =  COUNT(*) FROM #sLoopPointComm
--	SET @sLoopPointCommStart = 1
--	WHILE @sLoopPointCommStart <= @sLoopPointCommCount 
--	BEGIN
--		SELECT @sSCommExpRid = wRID, @sSCommExpAgentCodeIn = wAgentCodeIn, @sSCommExp = wPointShare, @sSCommLocationGrp = wLocationGrp FROM #sLoopPointComm WHERE wRowID = @sLoopPointCommStart
--		Set @sGSCommExpRemain = @sSCommExp;
--		-----				
--		TRUNCATE TABLE #sLoopExpDtl
--		INSERT INTO #sLoopExpDtl(wRowID, wRID, wExpShare )
--			Select ROW_NUMBER() OVER(ORDER BY r.wAgentCodeIn, wCommDeductPriority), r.wRID, r.wCommHKD
--				From #sRollCommissionDtlSum r
--				Where r.wSettleAtMacau='Y' And wCommHKD > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn AND r.wLocationGrp = @sSCommLocationGrp
--				AND wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain','H_DrinkToCash')
--				Order by r.wAgentCodeIn, wCommDeductPriority

----select @sGSCommExpRemain
--		SET @sLoopExpDtlStart = 1
--		SELECT @sLoopExpDtlCount = COUNT(*) FROM #sLoopExpDtl
--		WHILE @sLoopExpDtlStart <= @sLoopExpDtlCount
--		BEGIN
--			SELECT @sSCommRid = wRID, @sSCommLocal = wExpShare FROM #sLoopExpDtl WHERE wRowID = @sLoopExpDtlStart
--			IF (@sGSCommExpRemain = 0) BREAK;
--			IF (@sGSCommExpRemain > 0) 
--			BEGIN
--				SET @sGSCommLocalDeduct = (CASE WHEN (@sGSCommExpRemain >= @sSCommLocal) THEN @sSCommLocal ELSE @sGSCommExpRemain END);					
--				-- if expremain deduct by wSettleAtMacau='Y' 的commission, change expremain - wSettleAtMacau to 'Y'
--				Update #sRollCommissionDtlSum Set wCommHKDSettle = wCommHKDSettle + @sGSCommLocalDeduct Where wRID = @sSCommRid;									
--				Update #sRollCommissionDtlSum Set wCommHKDSettle = wCommHKDSettle + (@sGSCommLocalDeduct * -1), wSettleAtMacau='Y' Where wRID = @sSCommExpRid;
--				-- select 1, @sSCommRid, @sSCommExpRid, @sSCommLocal, @sGSCommExpRemain, @sGSCommLocalDeduct
--				SET @sGSCommExpRemain = @sGSCommExpRemain - @sGSCommLocalDeduct;				
--			END
----select 'B', @sGSCommExpRemain, @sGSCommLocalDeduct				
--			SET  @sLoopExpDtlStart =  @sLoopExpDtlStart + 1;
--		END;

--		SET  @sLoopPointCommStart =  @sLoopPointCommStart + 1;
--	END;
--	PRINT 'DEF'
	-----------------------------------------------------------------
	-- if wSettleATMacau='N', revert from Location Currency to Org Rolling Currency, then Change to Settle Commission using Settle FxRate  [CNY (Rolling) -> PHP (Local) -> CNY (Rolling) -> CNY (settle)]
	-- if wSettleATMacau='Y', revert from HKD to Org Rolling Currency, then Change to Settle Commission using Settle FxRate (if wFxRateCurrToSettle=wFxRateCurrToHKD THEN no need to revert)
	
	Update r Set 
			wSettleCommOrg = round(((wCommLocal-wCommLocalSettle) * wFxRateDivideCurrToLocal / wFxRateCurrToLocal),0)	
			-- use CommLocal and not use CommHKD convert to SettleOrg because not accurate (eg. HKD -35799.0000 convert to AUD is 6,195 but the acccurate amt is 6212)
			--wSettleCommOrg = round((CASE 
			--					WHEN wSettleAtMacau='N' THEN
			--						((wCommLocal-wCommLocalSettle) * wFxRateDivideCurrToLocal / wFxRateCurrToLocal)
			--					WHEN wSettleAtMacau='Y' THEN										
			--						(wCommHKD-wCommHKDSettle) / wFxRateCurrToHKD
			--				   END),0)								
			,wSettleComm = round((CASE 
								WHEN wSettleAtMacau='N' THEN
									((wCommLocal-wCommLocalSettle) * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) * wFxRateCurrToSettle
								WHEN wSettleAtMacau='Y' THEN
									(CASE WHEN wFxRateCurrToSettle=wFxRateCurrToHKD THEN (wCommHKD-wCommHKDSettle)
									ELSE ((wCommHKD-wCommHKDSettle) / wFxRateCurrToHKD) * wFxRateCurrToSettle END)
							END),0)
	From #sRollCommissionDtlSum r 
	WHERE wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain','H_DrinkToCash','H_PointExpire',
							'H_CommDeExpComm','H_CommDeExpExp','H_CommDePenComm')
--select 'D', * from #sRollCommissionDtlSum; goto spreturn;
	--- 'H_OrgPre' (revert to Org Rolling Currency)
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wRolling, wSettleComm, wPointRemain, wSettleCurrCode, wFxRateCurrToSettle, wRemark, wFinalResult,wLocationGrp,wFxRateType,wProcessType, wIsRewards)	
		Select wTranType, wAgentCodeIn, 0 as wSettleCompNo, '' AS wSettleCageCodeIn, '' as wRollType, '' as wPlayType, '' as wChipCode, wCurrCode, 
				round(wRolling,0), round((wCommLocal * wFxRateDivideCurrToLocal / wFxRateCurrToLocal),0) as wComm,  
				round(isnull(wPointRemain * wFxRateDivideCurrToLocal / wFxRateCurrToLocal,0),0) as wPointRemain, 
				wSettleCurrCode, wFxRateCurrToSettle,
				wRemark + (CASE WHEN wCurrCode!=wCurrCodeLocal THEN N', '+ wCurrCode + N'->'+ wCurrCodeLocal + N' (' + 
					convert(varchar(20), convert(numeric(18,4), (wFxRateCurrToLocal/wFxRateDivideCurrToLocal))) +N')' ELSE '' END) as wRemark, 'Y' AS wFinalResult,wLocationGrp,wFxRateType,wProcessType, wIsRewards
			From #sRollCommissionDtlSum 
			WHERE  wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain',
									'H_DrinkToCash','H_PointExpire','H_CommDeExpComm','H_CommDeExpExp','H_CommDePenComm')
		Union all
		Select 'H_Org', wAgentCodeIn, 0 as wSettleCompNo, '' AS wSettleCageCodeIn, '' as wRollType, '' as wPlayType, '' as wChipCode,  wSettleCurrCodeOrg,
				round(sum(wRolling * wFxRateCurrToSettle),0), round(sum(wSettleCommOrg),0) as wComm, 0 as wPointRemain, wSettleCurrCode, wFxRateCurrToSettle,
				'' as wRemark, 'Y' AS wFinalResult,wLocationGrp,wFxRateType,wProcessType, wIsRewards
			From #sRollCommissionDtlSum 
			WHERE wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain',
								   'H_DrinkToCash','H_PointExpire','H_CommDeExpComm','H_CommDeExpExp','H_CommDePenComm')
			Group by wAgentCodeIn, wSettleCurrCodeOrg, wSettleCurrCode, wFxRateCurrToSettle,wSettleAtMacau,wLocationGrp,wFxRateType,wProcessType, wIsRewards
		Union all
		Select CASE WHEN (wIsRewards = 'Y') THEN 'H_Paid_Rewards' ELSE 'H_Paid' END, wAgentCodeIn, 0 as wSettleCompNo, '' AS wSettleCageCodeIn, '' as wRollType, '' as wPlayType, '' as wChipCode, wSettleCurrCode,
				round(sum(wRolling),0), Round(sum(wSettleComm),0) as wComm, 0 as wPointRemain, wSettleCurrCode, wFxRateCurrToSettle, 
				'' as wRemark, 'Y' AS wFinalResult,wLocationGrp,wFxRateType,wProcessType, wIsRewards
			From #sRollCommissionDtlSum 
			WHERE wTranType NOT IN('H_PointDePoint','H_PointDeExp','H_CommDeComm','H_CommDeExp','H_CommDePen','H_CommDePenExp','H_Comm','H_ExpRemain',
								   'H_DrinkToCash','H_PointExpire','H_CommDeExpComm','H_CommDeExpExp','H_CommDePenComm')
			Group by wAgentCodeIn, wSettleCurrCode, wSettleCurrCode, wFxRateCurrToSettle,wSettleAtMacau,wLocationGrp,wFxRateType,wProcessType, wIsRewards
		Order by wAgentCodeIn

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			Print '12-END'
			Print convert(varchar(30), getdate(),121);
		END
	
/*
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='N' and wCommLocalSettle<>0 order by wagentcodein, wRID
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='N' order by wagentcodein, wRID
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='Y' and wCommLocalSettle<>0 order by wagentcodein, wRID
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='Y' order by wagentcodein, wRID; goto spreturn	
Select 'A', * from #sRollCommissionDtlSum Where wFinalResult='Y' order by wagentcodein, wRID; goto spreturn	
*/
--SELECT 'Final', * FROM #sRollCommissionDtlSum;goto spreturn;
    ---------------------------------------------------------------------------------
	/***************************************************
	step 13  -> Create Record to DB
	****************************************************/	
	SET @sCurDateTime = getdate();
	Set @sSettleTranNo = CAST(@sCompNoMain as varchar(2)) + '_' + @pYearMth + '_M' + @pLineGrp; 
	---------------------------------
    -- Create Record or Preview
	DECLARE @sBeginTranCount INT
	IF (@pCreateRec = 'Y') BEGIN

	--SELECT * FROM #sRollCommissionDtlSum RETURN

		/*Set Guid*/
		TRUNCATE TABLE #sGuidAgent
		INSERT INTO #sGuidAgent(wGuid,wAgentCodeIn)
		SELECT @sGuid +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)) AS wGuid,wAgentCodeIn AS wAgentCodeIn
		From #sMthEndLst sd
		Where (sd.wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList) OR @pAgentCodeIn <> '') AND sd.wTranType='H'
		GROUP BY wAgentCodeIn
		-- Skip all trigger
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info		

		--- Del Record when TryRun, 不包括在 BeginTran 入面, try prevent deadlock 20160306
		IF (@pCreateRec = 'Y' And @pTryRunMode != '0') BEGIN
			-- Add RowID in temp table ----
			INSERT INTO #sSettleTranBPointPay_TryRun_RowIDList ( RowID )
			SELECT bp.RowID
			FROM dbo.eSettleTranBPointPay_TryRun bp
			INNER JOIN dbo.eSettleTran_TryRun t ON t.wSettleTranNo = bp.wSettleTranNo AND t.wAgentCodeIn = bp.wToAgentCodeIn
			WHERE t.wSettleLineGrp=@pLineGrp And t.wYearMth = @pYearMth
					And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All')
					And (@pAgentCodeIn='' OR t.wAgentCodeIn = @pAgentCodeIn)

			INSERT INTO #sSettleTranPointSum_TryRun_RowIDList ( RowID )
			SELECT ds.RowID
			FROM eSettleTranPointSum_TryRun ds 
			WHERE ds.wSettleLineGrp=@pLineGrp And ds.wSettleYearMth = @pYearMth And (ds.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn, '') = '')

			INSERT INTO #sSettleTranDtlSum_TryRun_RowIDList ( RowID )
			SELECT ds.RowID
			FROM eSettleTranDtlSum_TryRun ds 
			inner join eSettleTran_TryRun t on t.wSettleTranNo =ds.wSettleTranNo And t.wAgentCodeIn =ds.wAgentCodeIn 
			WHERE t.wSettleLineGrp=@pLineGrp And t.wYearMth = @pYearMth
					And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All')
					And (@pAgentCodeIn='' OR ds.wAgentCodeIn = @pAgentCodeIn)

			INSERT INTO #sSettleTranDtl_TryRun_RowIDList ( RowID )
			SELECT d.RowID
			From eSettleTranDtl_TryRun d
			Where d.wSettleLineGrp=@pLineGrp And d.wYearMth = @pYearMth And (d.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All')
				And (@pAgentCodeIn='' Or d.wAgentCodeIn = @pAgentCodeIn)

			INSERT INTO #sSettleTran_TryRun_RowIDList ( RowID )
			SELECT t.RowID
			FROM eSettleTran_TryRun t
			WHERE t.wSettleLineGrp=@pLineGrp AND t.wYearMth = @pYearMth AND (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'All')
				AND (@pAgentCodeIn='' OR t.wAgentCodeIn = @pAgentCodeIn)
			-- Add RowID in temp table ----

			-- Get ather run mthend process NeedGen Agent list
			INSERT INTO #sNeedGenAgentList ( wAgentCodeIn )
			SELECT esttr.wAgentCodeIn
			FROM dbo.eSettleTran_TryRun esttr
			WHERE esttr.wNeedGen = 'Y'
				AND esttr.wYearMth = @pYearMth
				AND (
					@pAgentCodeIn = ''
					OR esttr.wAgentCodeIn = @pAgentCodeIn
					)
				AND esttr.wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #sOrgNeedGenAgentList songal)
			GROUP BY esttr.wAgentCodeIn
			-- Get original need regen agent list

			-- Use RowID to delete real table ----
			DELETE bp
			FROM eSettleTranBPointPay_TryRun bp 
			INNER JOIN #sSettleTranBPointPay_TryRun_RowIDList sstbpptrril
				ON sstbpptrril.RowID = bp.RowID

			DELETE ds
			FROM dbo.eSettleTranPointSum_TryRun ds 
			INNER JOIN #sSettleTranPointSum_TryRun_RowIDList sstpstrril
				ON sstpstrril.RowID = ds.RowID

			DELETE ds
			FROM eSettleTranDtlSum_TryRun ds 
			INNER JOIN #sSettleTranDtlSum_TryRun_RowIDList sstdstrril
				ON sstdstrril.RowID = ds.RowID

			DELETE d
			From eSettleTranDtl_TryRun d 
			INNER JOIN #sSettleTranDtl_TryRun_RowIDList sstdtrril
				ON sstdtrril.RowID = d.RowID

			DELETE t
			From eSettleTran_TryRun t
			INNER JOIN #sSettleTran_TryRun_RowIDList ssttrril
			ON ssttrril.RowID = t.RowID
			-- Use RowID to delete real table ----
		END
	
		-- Keep the Last Trancount
		SET @sBeginTranCount = @@trancount
		---------------------------------
		BEGIN TRY
			IF @sBeginTranCount = 0
    			BEGIN transaction monthEnd;
			ELSE
    			SAVE TRANSACTION monthEnd;
			
			----------------------------------------------------------------------------------------
			IF (@pCreateRec = 'Y' AND @pTryRunMode = '0')
			BEGIN							
				
				/***************************************************************************/
				--- Create eSettleTranDtl
				Select @sRecCount = count(*)+1 from #sMthEndLst;
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtl', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtl',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'SETTLE', @sRecCount, @sRID, @sStartRID
				---
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'INSERT eSettleTranDtl'
					PRINT GETDATE()
				END
				Insert into eSettleTranDtl
						(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, 
						 wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						 wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						 wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						 wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						 wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, 
						 wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
						 wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						 wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, wDrinkGrp, 
						 wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						 wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt, wPlayType,wChipCode,wCustType, wShowType,
						 wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, 
						 wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards)
					Select @sStartRID +wRowId, 
						 mc.wCompNoMain, mc.wSettleCageCodeIn, mc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3', 'M', e.wCompNo, e.wCageCodeIn,e.wAgentCodeIn, wDnAgentCodeIn, 
						 wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						 wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						 wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						 wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						 wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, 
						 wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
						 wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
						 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, 
						 (wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain, wDrinkRemain, 
						 wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						 wCommission, wCommissionCutoff, 0 as wDrinkGrp, null as wSettleLevel, 
						 wTranType, 'O' as wStatus, @pLineGrp as wSettleLineGrp, wBonusType, wCondition, mc.wLocationGrp as wLocationGrp, 
						 wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, @pUpdBy, @sCurDateTime as wUpdDt,wPlayType,wChipCode,wCustType,wShowType,
						 wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, 
						 ISNULL(wIsLocalCapital, ''), wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
					From #sMthEndLst e
						INNER JOIN #sLocCompList mc ON e.wCompNo = mc.wCompNo AND mc.wCageCodeIn = e.wCageCodeIn
						Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Where m.wAgentCodeIn Not In 
						(select wAgentCodeIn from #sAgentUnShowList)
				-------
				--Update s Set 
				--	 wC_CommOrg=(CASE WHEN isnull(wC_Comm,0)<>0 THEN round(wC_CommRate * wC_RollOrg / (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
				--	 wC_DrinkOrg=(CASE WHEN isnull(wC_Drink,0)<>0 THEN round(wC_DrinkRate * wC_RollOrg,0) ELSE 0 END),
				--	 wS_CommOrg=(CASE WHEN isnull(wS_Comm,0)<>0 THEN round(wS_CommRate * wS_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
				--	 wS_DrinkOrg=(CASE WHEN isnull(wS_Drink,0)<>0 THEN round(wS_DrinkRate * wS_RollOrg,0) ELSE 0 END),
				--	 wI_CommOrg=(CASE WHEN isnull(wI_Comm,0)<>0 THEN round(wI_CommRate * wI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
				--	 wI_DrinkOrg=(CASE WHEN isnull(wI_Drink,0)<>0 THEN round(wI_DrinkRate * wI_RollOrg,0) ELSE 0 END),
				--	 wCI_CommOrg=(CASE WHEN isnull(wCI_Comm,0)<>0 THEN round(wCI_CommRate * wCI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
				--	 wCI_DrinkOrg=(CASE WHEN isnull(wCI_Drink,0)<>0 THEN round(wCI_DrinkRate * wCI_RollOrg,0) ELSE 0 END)
				--	from eSettleTranDtl s
				--	where s.wYearMth=@pYearMth And wTranType='D' And s.wSettleLineGrp=@pLineGrp
				--For Drink Not Rounding For Apps Not Roundng
					--Update s Set 
					-- wC_CommOrg=(CASE WHEN isnull(wC_Comm,0)<>0 THEN round(wC_CommRate * wC_RollOrg / (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					-- wC_DrinkOrg=(CASE WHEN isnull(wC_Drink,0)<>0 THEN wC_DrinkRate * wC_RollOrg ELSE 0 END),
					-- wS_CommOrg=(CASE WHEN isnull(wS_Comm,0)<>0 THEN round(wS_CommRate * wS_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					-- wS_DrinkOrg=(CASE WHEN isnull(wS_Drink,0)<>0 THEN wS_DrinkRate * wS_RollOrg ELSE 0 END),
					-- wI_CommOrg=(CASE WHEN isnull(wI_Comm,0)<>0 THEN round(wI_CommRate * wI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					-- wI_DrinkOrg=(CASE WHEN isnull(wI_Drink,0)<>0 THEN wI_DrinkRate * wI_RollOrg ELSE 0 END),
					-- wCI_CommOrg=(CASE WHEN isnull(wCI_Comm,0)<>0 THEN round(wCI_CommRate * wCI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
					-- wCI_DrinkOrg=(CASE WHEN isnull(wCI_Drink,0)<>0 THEN wCI_DrinkRate * wCI_RollOrg ELSE 0 END)
					--from eSettleTranDtl s
					--where s.wYearMth=@pYearMth And wTranType='D' And s.wSettleLineGrp=@pLineGrp AND wShowType = ''
					Update s Set 
					 wC_CommOrg=(CASE WHEN isnull(wC_Comm,0)<>0 THEN round(wC_CommRate * wC_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wC_DrinkOrg=(CASE WHEN isnull(wC_Drink,0)<>0 THEN wC_DrinkRate * wC_RollOrg ELSE 0 END),
					 wS_CommOrg=(CASE WHEN isnull(wS_Comm,0)<>0 THEN round(wS_CommRate * wS_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wS_DrinkOrg=(CASE WHEN isnull(wS_Drink,0)<>0 THEN wS_DrinkRate * wS_RollOrg ELSE 0 END),
					 wI_CommOrg=(CASE WHEN isnull(wI_Comm,0)<>0 THEN round(wI_CommRate * wI_RollOrg / (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wI_DrinkOrg=(CASE WHEN isnull(wI_Drink,0)<>0 THEN wI_DrinkRate * wI_RollOrg ELSE 0 END),
					 wCI_CommOrg=(CASE WHEN isnull(wCI_Comm,0)<>0 THEN round(wCI_CommRate * wCI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
					 wCI_DrinkOrg=(CASE WHEN isnull(wCI_Drink,0)<>0 THEN wCI_DrinkRate * wCI_RollOrg ELSE 0 END),
					 wMI_CommOrg=(CASE WHEN isnull(wMI_Comm,0)<>0 THEN round(wMI_CommRate * wMI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
					 wMI_DrinkOrg=(CASE WHEN isnull(wMI_Drink,0)<>0 THEN wMI_DrinkRate * wMI_RollOrg ELSE 0 END)
					from eSettleTranDtl s
					where s.wYearMth=@pYearMth And wTranType='D' And s.wSettleLineGrp=@pLineGrp AND wShowType IN ('','E')

					--Order by wRowId
					--Update eSettleTranDtl set wSettleTranNo=RowID Where wCompNo=@sCompNoMain And wYearMth= @pYearMth And wSettleTranNo='';		
				------- Update Drink Group
				Update eSettleTranDtl Set wDrinkGrp=c.wDrinkGrp From eSettleTranDtl s
					inner join mCompany c on c.wCompNo = s.wSettleCompNo
					Where wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				------- Update Level (99 - 其他戶口, 98-獎金)
				Update eSettleTranDtl Set wSettleLevel=0
					Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranType='D' And wAgentCodeIn=wDnAgentCodeIn
				Update s Set wSettleLevel= lv.wAgentLevel
					FRom eSettleTranDtl s
					inner join 
						(Select wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel From eSettleItemSetLevel v Where
							v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
						 as lv on lv.wLvlAgentCodeIn=s.wAgentCodeIn And lv.wAgentCodeIn=s.wDnAgentCodeIn
					Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranType='D' And s.wAgentCodeIn<>s.wDnAgentCodeIn
				--- 獎金類: 轉C 及 獎金
				IF @sHaveBonusIOU = 'Y' begin			
					Update eSettleTranDtl Set wSettleLevel=98
						Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
				end	

				/***************************************************************************/
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'INSERT eSettleTranDtlSum'
					PRINT GETDATE()
				END
				--- Add eSettleTranDtlSum And CommissionCutOff
				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wFinalResult='Y' 
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum'	
				END
						
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wGuid,wFxRateType,wProcessType)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, '', wRollType, wPlayType, wChipCode, wCurrCode, '' as wShowType,ISNULL( wRolling,0), 
						--ISNULL((CASE WHEN wTranType = 'H_Paid' And wSettleComm >0 THEN
						--		CASE WHEN wCurrCode ='AUD' THEN  -- (cut 10位)
						--			wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),1) as int)
						--		ELSE  -- (cut 50位)
						--			(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) < 50 
						--				THEN wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int)
						--				ELSE wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) +50
						--			END)
						--		END
						--	ELSE wSettleComm END),0), 
						wSettleComm,
						isnull(wPointRemain,0) as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix AS wGuid,wFxRateType,wProcessType
					FROM #sRollCommissionDtlSum estds 
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wFinalResult='Y'

				/***************************************************************************/
				--- Add eSettleTranDtlSum And CommissionCutOff

				UPDATE Rolls SET wRelateKey = wAgentCodeIn +'_' + @pYearMth +  '_P' + CAST(wRelKey AS VARCHAR(5))
				FROM 
				(SELECT ROW_NUMBER() OVER(PARTITION BY wAgentCodeIn ORDER BY wRID) AS wRelKey,* FROM #sRollCommissionDtlSum WHERE wTranType = 'H_PointDePoint') Rolls

				UPDATE Rolls SET wRelateKey = wAgentCodeIn +'_' + @pYearMth + '_C' + CAST(wRelKey AS VARCHAR(5))
				FROM 
				(SELECT ROW_NUMBER() OVER(PARTITION BY wAgentCodeIn ORDER BY wRID) AS wRelKey,* FROM #sRollCommissionDtlSum WHERE wTranType = 'H_CommDeExpComm' OR wTranType = 'H_CommDePenComm') Rolls

				UPDATE Rolls SET wRelateKey = er.wRelateKey
				FROM #sRollCommissionDtlSum Rolls INNER JOIN 
				  (SELECT wRelateKey,wRelateKeyTmp FROM #sRollCommissionDtlSum WHERE wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm')) er ON Rolls.wRelateKeyTmp = er.wRelatekeyTmp AND Rolls.wTranType IN ('H_CommDeExpExp','H_PointDeExp','H_CommDePenExp')
				
				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm','H_CommDeExpExp','H_PointDeExp','H_CommDePenExp')
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum'
				END
				--INSERT INTO eSettleTranDtlSum
				--	(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
    --                 wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey)
				--SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
				--		lc.wSettleTranNo, estds.wAgentCodeIn, CASE WHEN wTranType = 'H_PointDePoint' THEN 'H_PointDeExp'  WHEN wTranType = 'H_CommDeComm' THEN 'H_CommDeExp'  WHEN wTranType  = 'H_CommDePenExp' THEN 'H_CommDePen' ELSE wTranType END  , wSettleCompNo, wRollType, wPlayType, wChipCode, ISNULL(wCurrCode,'HKD'), '' as wShowType,ISNULL( wRolling,0), 
				--		CASE WHEN wTranType IN ('H_CommDeComm','H_CommDePen') THEN wSettleComm  ELSE 0 END, 
				--		CASE WHEN wTranType IN ('H_PointDePoint') THEN wSettleComm  ELSE 0 END as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
				--		ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix,CASE WHEN wTranType IN ('H_PointDeExp','H_CommDeExp','H_CommDePen') THEN wSettleComm ELSE 0 END,wProcessType,wDrinkGrp,wRelatekey
				--	FROM #sRollCommissionDtlSum estds 
				--	INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
				--	LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
				--	INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
				--	Where wTranType IN ('H_PointDePoint','H_CommDeComm','H_CommDePen','H_CommDeExp','H_PointDeExp','H_CommDePenExp')
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum'
				END
							
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey,wFxRateType)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, 
						CASE WHEN wTranType = 'H_PointDePoint' THEN 'H_PointDeExp'  
								WHEN wTranType = 'H_CommDeExpExp' OR wTranType = 'H_CommDeExpComm' THEN 'H_CommDeExp'  
								WHEN wTranType  = 'H_CommDePenComm' OR wTranType = 'H_CommDePenExp' THEN 'H_CommDePen' 
							ELSE wTranType END, 
						wSettleCompNo, '', wRollType, wPlayType, wChipCode, ISNULL(wCurrCode,'HKD'), '' as wShowType,ISNULL( wRolling,0), 
						CASE WHEN wTranType IN ('H_CommDeExpComm','H_CommDePenComm') THEN wSettleComm  ELSE 0 END, 
						CASE WHEN wTranType IN ('H_PointDePoint') THEN wSettleComm  ELSE 0 END as wPoint, 
						wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix,
						CASE WHEN wTranType IN ('H_PointDeExp','H_CommDeExpExp','H_CommDePenExp') THEN wSettleComm ELSE 0 END,
						wProcessType,wDrinkGrp,wRelatekey,CASE WHEN wTranType IN ('H_PointDeExp','H_CommDeExpExp','H_CommDePenExp') THEN 'D' ELSE (CASE WHEN wFxRateType IS NULL THEN 'M' ELSE wFxRateType END ) END
					FROM #sRollCommissionDtlSum estds 
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm','H_CommDeExpExp','H_PointDeExp','H_CommDePenExp')


				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wTranType IN ('H_Comm','H_ExpRemain','H_DrinkToCash','H_PointExpire')
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				
						
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, '', wRollType, wPlayType, wChipCode, ISNULL(wCurrCode,'HKD'), '' as wShowType,ISNULL( wRolling,0), 
						CASE WHEN wTranType != 'H_ExpRemain' THEN wSettleComm ELSE 0 END , 
						wPointRemain as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix,
						CASE WHEN wTranType = 'H_ExpRemain' THEN wSettleComm ELSE 0 END ,wProcessType,wDrinkGrp
					FROM #sRollCommissionDtlSum estds 
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType IN ('H_Comm','H_ExpRemain','H_DrinkToCash','H_PointExpire')

				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum'
				END

				SELECT @sRecCount = count(*) 
				FROM
					(SELECT  wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType FROM #sPointSummaryList estds 
					GROUP BY wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType) a
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				
				
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wLocationGrp,estds.wAgentCodeIn,estds.wCurrCode,estds.wDrinkGrp,estds.wType)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, 'H_PointExpDtl', 0, '', '','', '', ISNULL(wCurrCode,'HKD'), '' as wShowType,0, 
						0, 
						SUM(CASE WHEN wType = ('BONUS_POINT') THEN wDrinkMix  ELSE CASE WHEN wType IN ('MTHINT_POINT', 'BF_TELB_POINT','BF_POINT','CURRENT_POINT', 'CUR_TELB_POINT') THEN (CASE WHEN wDrinkGrp = 0  THEN wDrinkShare ELSE wDrinkNonShare END ) ELSE 0 END  END) as wPoint, wCurrCode,1, '' as wCustType, '', @sCurDateTime,
						ISNULL(lc.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix, 
						SUM(CASE WHEN wType IN ('FREE_POINT') THEN (CASE WHEN wDrinkGrp = 0  THEN wDrinkShare ELSE wDrinkNonShare END ) ELSE 0 END)  * -1 AS wExpense
						 ,wType,wDrinkGrp,''
					FROM #sPointSummaryList estds 
					
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					GROUP BY estds.wLocationGrp,estds.wAgentCodeIn,estds.wCurrCode,estds.wDrinkGrp,estds.wType,lc.wSettleTranNo,ga.wGuid


				SELECT @sRecCount = count(*)
					FROM 
						(SELECT  wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType FROM #sExpSummaryList estds 
					GROUP BY wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType,wExpGroup) a
				
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				
				
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wLocationGrp,estds.wAgentCodeIn,estds.wCurrCode,estds.wDrinkGrp,estds.wType)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, 'H_PointExpDtl', 0, '', '','', '', ISNULL(wCurrCode,'HKD'), '' as wShowType,0, 
						0, 
						SUM(CASE WHEN wType IN ('NEGPOINT_EXP') THEN (CASE WHEN wDrinkGrp = 0  THEN wExpShare ELSE wExpNonShare END) ELSE  0 END) * -1
						as wPoint, wCurrCode,1, '' as wCustType, '', @sCurDateTime,
						ISNULL(lc.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix, SUM(CASE WHEN wType NOT IN ('NEGPOINT_EXP') THEN (CASE WHEN wDrinkGrp = 0  THEN wExpShare ELSE wExpNonShare END) ELSE  0 END) ,
						wType + CASE WHEN  estds.wExpGroup = 'UO' THEN '_CARD' ELSE '' END ,
						wDrinkGrp,''
					FROM #sExpSummaryList estds 
					
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					GROUP BY estds.wLocationGrp,estds.wAgentCodeIn,estds.wCurrCode,estds.wDrinkGrp,estds.wType,lc.wSettleTranNo,ga.wGuid,estds.wExpGroup

				/***************************************************************************/

				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'INSERT eSettleTran'
					PRINT GETDATE()
				END
				
				--- Create eSettleTran 	
				Select @sRecCount = count(distinct wAgentCodeIn+wLocationGrp)+1 From eSettleTranDtl
									Where wTranType='H' And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTran', @sRecCount, @rtn = @sRID output ;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)		
				---
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTran'
				END
							
				Insert into eSettleTran
					( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, 
					  wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
					  wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink, 
					  wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
					  wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, 
					  wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
					  wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
					  wStatus, wPaidCompNo, wPaidCageCodeIn, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wSettleLineGrp, wLocationGrp, 
					  wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, 
					  wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
					  wCommissionCutoffHKD, wUpdBy, wUpdDt, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt,wGuid, 
					  wRewardsC_Comm, wRewardsS_Comm, wRewardsI_Comm, wRewardsCI_Comm, wRewardsMI_Comm)
					select @sStartRID +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)), 
							mc.wCompNoMain, CAST(mc.wCompNoMain AS VARCHAR(2)) + '00000001', mc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3','M',					
							sd.wAgentCodeIn, MAX(sd.wCurrCode), 
							SUM(isnull(sd.wC_Roll,0)), SUM(CASE WHEN (sd.wIsRewards = 'N') THEN ISNULL(sd.wC_Comm,0) ELSE 0 END), SUM(isnull(sd.wC_Drink,0)),
							SUM(isnull(sd.wS_Roll,0)), SUM(CASE WHEN (sd.wIsRewards = 'N') THEN isnull(sd.wS_Comm,0) ELSE 0 END), SUM(isnull(sd.wS_Drink,0)),
							SUM(isnull(sd.wI_Roll,0)), SUM(CASE WHEN (sd.wIsRewards = 'N') THEN isnull(sd.wI_Comm,0) ELSE 0 END), SUM(isnull(sd.wI_Drink,0)),
							SUM(isnull(sd.wCI_Roll,0)), SUM(CASE WHEN (sd.wIsRewards = 'N') THEN isnull(sd.wCI_Comm,0) ELSE 0 END), SUM(isnull(sd.wCI_Drink,0)),
							SUM(isnull(sd.wMI_Roll,0)), SUM(CASE WHEN (sd.wIsRewards = 'N') THEN isnull(sd.wMI_Comm,0) ELSE 0 END), SUM(isnull(sd.wMI_Drink,0)),
							SUM(isnull(sd.wBFDrink,0)), SUM(isnull(sd.wBFDrinkDeduct,0)), SUM(isnull(sd.wBFExp,0)), 
							SUM(isnull(sd.wBFExpDeduct,0)), SUM(isnull(sd.wPenalty,0)), SUM(isnull(sd.wPenaltyDeduct,0)), 
							SUM(isnull(sd.wCurTotComm,0)), SUM(isnull(sd.wCurTotDrink,0)), SUM(isnull(sd.wCurTotExp,0)), 
							SUM(isnull(sd.wCurTotExp_Card,0)), SUM(isnull(sd.wDrinkToNextMonth,0)), 
							SUM(isnull(sd.wDrinkToCash,0)), Max(isnull(sd.wDrinkToCashRate,0)), SUM(isnull(wCurTotDrinkRemain,0)), SUM(isnull(sd.wDrinkRemain,0)), 
							SUM(isnull(sd.wBFExpRemain,0)), SUM(isnull(sd.wBFExpRemainFinal_Normal,0)), SUM(isnull(sd.wBFExpRemainFinal_Card,0)),
							SUM(isnull(sd.wExpRemain,0)), SUM(isnull(sd.wExpRemainFinal_Normal,0)), SUM(isnull(sd.wExpRemainFinal_Card,0)), 
							SUM(isnull(sd.wCommission,0)), SUM(isnull(sd.wCommissionCutoff,0)), 'O', null as wPaidCompNo, NULL AS wPaidCageCodeIn, null as wPaidDate, '' as wPaidShift, 
							null as wPaidBy, null as wPaidDt, @pLineGrp as wSettleLineGrp, sd.wLocationGrp , 
							SUM(isnull(sd.wCurTotExp_Org,0)), SUM(isnull(sd.wCurTotExp_CardOrg,0)), MAX(isnull(sd.wCurTotExpFxRate,0)), 
							SUM(isnull(sd.wGlobalPoint_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InHKD,0)), 
							SUM(isnull(sd.wGlobalPointUse_InForeignCurr,0)), max(cug.wGlobalPointFxRate) as wGlobalPointFxRateToLocal,
							SUM(sd.wCommissionCutoffHKD), MAX(sd.wUpdBy), MAX(sd.wUpdDt), null as wCentralUpdBy, null as wAuthBy, null as wIVRAuthBy, null as wIVRAuthDt,
							CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix AS wGuid, 
							SUM(CASE WHEN (sd.wIsRewards = 'Y') THEN isnull(sd.wC_Comm,0) ELSE 0 END), 
							SUM(CASE WHEN (sd.wIsRewards = 'Y') THEN isnull(sd.wS_Comm,0) ELSE 0 END), 
							SUM(CASE WHEN (sd.wIsRewards = 'Y') THEN isnull(sd.wI_Comm,0) ELSE 0 END), 
							SUM(CASE WHEN (sd.wIsRewards = 'Y') THEN isnull(sd.wCI_Comm,0) ELSE 0 END), 
							SUM(CASE WHEN (sd.wIsRewards = 'Y') THEN isnull(sd.wMI_Comm,0) ELSE 0 END)
						From eSettleTranDtl sd						
							Left Join #sCurrList cug on cug.wCurr='HKD' And cug.wToCurr=sd.wCurrCodeLocal
						INNER JOIN (SELECT wCompNoMain,wSettleTranNo FROM #sLocCompList GROUP BY wCompNoMain,wSettleTranNo ) mc ON  sd.wSettleTranNo = mc.wSettleTranNo
						LEFT JOIN #sGuidAgent ga ON sd.wAgentCodeIn = ga.wAgentCodeIn
						Where sd.wTranType='H'
						Group by sd.wAgentCodeIn,mc.wCompNoMain, mc.wSettleTranNo,sd.wLocationGrp ,ga.wGuid
						
				/***************************************************************************/
				--- Create IOU Bonus (eIOUBonusDtl)
				-- Keep - 扣起 Bonus, PayBack - 補回上月扣起之Bonus

				IF @sHaveBonusIOU = 'Y' begin
					-- Add Bonus to IOUBonus Table (include the bonus keep before and get at this month)
					Insert into eIOUBonusDtl
							(wCompNo, wRollTranNo, wYearMth_Create, wAgentCodeIn_Gain, wRollingOrg, wRolling, wComm_Cash, wComm_IOU, wComm_Share, wComm_CIOU, wComm_MIOU, 
							  wPartialPercentage, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wCommGain_MIOU, wYearMth_Complete, wSettleTranNo, 
							  wType, wStatus, wCurrCode, wFxRate, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wUpdBy, wUpdDt)
						Select mc.wCompNoMain, m.wRollTranNo, @pYearMth, m.wAgentCodeIn , 
								(m.wC_RollOrg+m.wS_RollOrg+m.wI_RollOrg+m.wCI_RollOrg+m.wMI_RollOrg) as wRollingOrg,
								(m.wC_Roll+m.wS_Roll+m.wI_Roll+m.wCI_Roll+m.wMI_Roll) as wRolling, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm, m.wMI_Comm,
								b.wPartialPercentage, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm, m.wMI_Comm, 
								(CASE WHEN m.wCondition = 'KEEP' THEN '' ELSE @pYearMth END) as wYearMth_Complete, mc.wSettleTranNo,
								m.wBonusType, (CASE WHEN m.wCondition = 'KEEP' or m.wCondition='PAYBACK' THEN m.wCondition ELSE 'C' END) as wStatus,
								'HKD', isnull(wFxRateCurrToHKD,1), wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
								@pUpdBy, @sCurDateTime					
						From #sMthEndLst_Bonus m
							Left Join
								(Select wRollTranNo, min(wPartialPercentage) as wPartialPercentage From #sRollList_Bonus Group by wRollTranNo) b 
							on b.wRollTranNo = m.wRollTranNo
							INNER JOIN #sLocCompList mc ON m.wCompNo = mc.wCompNo AND mc.wCageCodeIn = m.wCageCodeIn
						Where m.wBonusType != ''
					-- Set BonusDtl status from 'KEEP' to 'KEEP_C' if the keep bonus get at this month
					UPDATE bd SET wStatus = 'KEEP_C' 
						FROM eIOUBonusDtl bd INNER JOIN eIOUBonus b ON b.wRollTranNo = bd.wRollTranNo
					WHERE bd.wStatus='KEEP' AND b.wCompleteYear + b.wCompleteMonth = @pYearMth
				END

				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'INSERT eBFTran'
					PRINT GETDATE()
				END
				
				/***************************************************************************/
				--- Create BF Expense (eBFTran - wItemGrp='BFEXP')
				--- Add BF Normal Expense
				SELECT @sRecCount =  COUNT(*) FROM  (Select  wagentcodein,lc.wCompNoMain From #sMthEndLst e INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
								  Where wExpRemainFinal_Normal > 0 GROUP BY wagentcodein,lc.wCompNoMain) A
				--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---

				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eBFTran'
				END
						
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn)), 
							lc.wCompNoMain, lc.wSettleCageCodeIn, CAST(lc.wCompNoMain as nvarchar(2)) +'_' + @pYearMth + '_001', @sSettleDate, '3',
							@sCurDateTime, '', e.wAgentCodeIn, '', ccc.wCurrCode, 
							max(e.wFxRateLocalToHKD_Exp) as wFxRate, 
							ROUND(sum(e.wExpRemainFinal_Normal),0) as wInAmt, 0 as wOutAmt, '' as wExpirePeriod, '' as wActionType, 'BFEXP', @pYearMth + N'月結' as wRemark, 
							lc.wSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(@sCompNoMain as varchar(2)) +'_' + @sNextYearMth + '_001', 'O' as wStatus, 
							max(e.wFxRateLocalToHKD_Exp) * ROUND(sum(e.wExpRemainFinal_Normal),0) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, '', @pUpdBy, @sCurDateTime
					From #sMthEndLst e	---
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = e.wCompNo
						INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
					Where e.wTranType ='H' And wExpRemainFinal_Normal > 0 --And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList)
					Group by wAgentCodeIn, ccc.wCurrCode,lc.wCompNoMain, lc.wSettleCageCodeIn,lc.wSettleTranNo

				/***************************************************************************/
				--- Add BF Card Expense	
				SELECT @sRecCount =  COUNT(*) FROM  (Select  wagentcodein,lc.wCompNoMain From #sMthEndLst e INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
								  Where wExpRemainFinal_Card > 0 GROUP BY wagentcodein,lc.wCompNoMain) A
				--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn)), 
							lc.wCompNoMain, lc.wCageCodeIn, CAST(lc.wCompNoMain as varchar(2)) +'_' + @pYearMth + '_001', @sSettleDate, '3',
							@sCurDateTime, '', e.wAgentCodeIn, '', ccc.wCurrCode, 
							max(e.wFxRateLocalToHKD_Exp) as wFxRate, 
							ROUND(sum(e.wExpRemainFinal_Card),0) as wInAmt, 0 as wOutAmt, '' as wExpirePeriod, '' as wActionType, 'BFEXP', @pYearMth + N'月結' as wRemark, 
							lc.wSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(@sCompNoMain as nvarchar(2)) +'_' + @sNextYearMth + '_001', 'O' as wStatus, 
							max(e.wFxRateLocalToHKD_Exp) * ROUND(sum(e.wExpRemainFinal_Card),0) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, 'UO', @pUpdBy, @sCurDateTime
					From #sMthEndLst e
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = e.wCompNo
						INNER JOIN #sLocCompList lc ON e.wCompNo = lc.wCompNo AND lc.wCageCodeIn = e.wCageCodeIn
					Where wExpRemainFinal_Card > 0 --And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList)
					Group by wAgentCodeIn, ccc.wCurrCode,lc.wCompNoMain, lc.wCageCodeIn,lc.wSettleTranNo

				---
				Update eBFTran set wTranNo = RowID Where wCompNo IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain) And SUBSTRING(wPeriodCodeIn,4,6)= @pYearMth 
								And wTranNo='' And wActionType ='' And wItemGrp='BFEXP' ;		
				
				/***************************************************************************/
				--- Create BF Expense Settle (eBFTran - wItemGrp='BFEXP')			
				Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BF_EXP' And wExpShareSettle >0;
				--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;		
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
		--select @sRecCount, @sRID, @sStartRID
				Update s  set wSettleRID = s1.wRecRID
					From #sExpSummaryList s 
						inner Join 
						(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
							From #sExpSummaryList 
							Where wType='BF_EXP' And wExpShareSettle >0) as s1 on s1.wRID = s.wRID; 
		--select 'BFEXPSET', @sRecCount, @sRID, @sStartRID
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select wSettleRID, 
							e.wCompNo, cg.wCageCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @pYearMth + '_001', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', wCurrCode, wFxRateLocalToHKD_Exp_OrgTran, 0 as wInAmt, wExpShareSettle as wOutAmt,
							'' as wExpirePeriod, 'ADJ' as wActionType, 'BFEXP', @pYearMth + N'月結佣回' as wRemark, cg.wSettleTranNo,
							0 as wTotSetAmt, null as wLastSettleDate, CAST(e.wCompNo as varchar(2)) +'_' + @pYearMth + '_001',
							'O', 0 as wInAmtHKD, (wExpShareSettle * wFxRateLocalToHKD_Exp_OrgTran) as wOutAmtHKD, 0 as wTotSetAmtHKD, @pUpdBy, @sCurDateTime										
					From #sExpSummaryList e 
						Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo AND cg.wCageCodeIn = e.wCageCodeIn
					Where e.wType='BF_EXP' And e.wExpShareSettle >0;
					--Order by wSettleRID
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo=''	
									And wActionType ='ADJ' And wItemGrp='BFEXP';				
				--- Create eBFTranSettle Record
				Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BF_EXP' And wExpShareSettle >0;
				--EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTranSettle',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wCurrCode, wFxRate, wAmountHKD)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							e.wCompNo, cg.wCageCodeIn, e.wRecordRID, e.wSettleRID, e.wExpShareSettle, @pUpdBy, @sCurDateTime,
							e.wCurrCode, e.wFxRateLocalToHKD_Exp_OrgTran, (e.wExpShareSettle * e.wFxRateLocalToHKD_Exp_OrgTran) as wAmountHKD					
					From #sExpSummaryList e
						Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo AND cg.wCageCodeIn = e.wCageCodeIn
					Where e.wType='BF_EXP' And e.wExpShareSettle >0;
				--- Update Header base on wBFExpRID
				Update e Set wTotSetAmt = wTotSetAmt + b.wExpShareSettle, wLastSettleDate = @sSettleDate,
							 wTotSetAmtHKD = (wTotSetAmt + b.wExpShareSettle) * e.wFxRate,
							 wStatus = (CASE WHEN wTotSetAmt + b.wExpShareSettle = wInAmt THEN 'C' ELSE 'O' END)
					From eBFTran e 
						Left Join #sExpSummaryList b on b.wRecordRID = e.RowID 
					Where b.wRecordRID is not null And b.wType='BF_EXP' And b.wExpShareSettle >0;			
				
				/***************************************************************************/
				--- Create BF Drink (eBFTran - wItemGrp='DRINK')
		--		Select @sRecCount = count(*)+1 From 
		--						(Select distinct wCompNo, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
		--						  From #sCommList 
		--						 Where (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
		--							And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0) a;						 
		--		--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
		--		EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
		--		SET @sStartRID = @sRID - (@sRecCount-1)
		----select 'BFDRINK', @sRecCount, @sRID, @sStartRID
		--		PRINT 'Star eBFTran A'
		--		Insert into eBFTran
		--				(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
		--				  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
		--				  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
		--				  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
		--			Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
		--					c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
		--					@sCurDateTime, '', wAgentCodeIn, '', ccc.wCurrCode as wCurrCode, max(isnull(wFxRateCurrToHKD,1)) as wFxRate,
		--					ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) as wInAmt, 0 as wOutAmt,
		--					(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod, 
		--					'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, cg.wSettleTranNo AS wSettleTranNo, 0,
		--					null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
		--					ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * max(isnull(wFxRateCurrToHKD,1)) as wInAmtHKD,
		--					0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
		--					@pUpdBy, @sCurDateTime
		--			From #sCommList c 
		--			Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo
		--			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = c.wCompNo
		--			Where (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
		--				  And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0
		--			Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, ccc.wCurrCode,cg.wSettleTranNo
		--			--Order by wAgentCodeIn
				---

				Select @sRecCount = count(*)+1 From 
								(Select c.wCompNo
								  From #sPointSummaryList c
								Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo AND cg.wCageCodeIn = c.wCageCodeIn
								LEFT JOIN #sCurrList cl ON cl.wCurr = c.wCurrCode AND wToCurr = 'HKD'
								 Where (wExpirePeriod > @pYearMth ) AND wType IN ('CURRENT_POINT', 'CUR_TELB_POINT')
								 Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wExpirePeriod,c.wCurrCode,cg.wSettleTranNo,cl.wFxRateDaily, (CASE WHEN wType = 'CUR_TELB_POINT' THEN 'TELEBET_POINT' ELSE 'NORMAL' END)
								 HAVING ROUND(sum(ISNULL(wDrinkShare,0)+ISNULL(wDrinkNonShare,0)-ISNULL(wDrinkShareSettle,0)-ISNULL(wDrinkNonShareSettle,0)),0) >0) a;						 
				--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'BFDRINK', @sRecCount, @sRID, @sStartRID
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'Star eBFTran A'
				END
				
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt, wPointType)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_001', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', c.wCurrCode as wCurrCode, isnull(wFxRateDaily,1) as wFxRate,
							ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) as wInAmt, 0 as wOutAmt,
							( c.wExpirePeriod ) as wExpirePeriod, 
							'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, cg.wSettleTranNo AS wSettleTranNo, 0,
							null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_001', 'O' as wStatus, 
							ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * isnull(wFxRateDaily,1) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
							@pUpdBy, @sCurDateTime, (CASE WHEN wType = 'CUR_TELB_POINT' THEN 'TELEBET_POINT' ELSE 'NORMAL' END)
					From #sPointSummaryList c
					Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo AND cg.wCageCodeIn = c.wCageCodeIn
					--LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = c.wCompNo
					LEFT JOIN #sCurrList cl ON cl.wCurr = c.wCurrCode AND wToCurr = 'HKD'
					 Where (wExpirePeriod > @pYearMth ) AND wType IN ('CURRENT_POINT', 'CUR_TELB_POINT')

					Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wExpirePeriod,c.wCurrCode,cg.wSettleTranNo,cl.wFxRateDaily, (CASE WHEN wType = 'CUR_TELB_POINT' THEN 'TELEBET_POINT' ELSE 'NORMAL' END)
					HAVING ROUND(sum(ISNULL(wDrinkShare,0)+ISNULL(wDrinkNonShare,0)-ISNULL(wDrinkShareSettle,0)-ISNULL(wDrinkNonShareSettle,0)),0) >0
					--Order by wAgentCodeIn
				
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'Start eBFTran A'
				END
				
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo='' 
											And wActionType ='' And wItemGrp='DRINK';
				
				/***************************************************************************/
				--- Create BF Drink (Free Expense) (eBFTran - wItemGrp='DRINK')
				Select @sRecCount = count(*)+1 From 
								(Select c.wCompNo
								  From #sPointSummaryList c
									Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo AND cg.wCageCodeIn = c.wCageCodeIn
									LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = c.wCompNo
									Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = c.wCurrCode And cu.wToCurr = 'HKD'
								Where c.wType ='FREE_POINT' And round(c.wDrinkShare - c.wDrinkShareSettle,0) > 0 And c.wExpirePeriod > @pYearMth
								Group by c.wCompNo, cg.wCageCodeIn, c.wAgentCodeIn, c.wExpirePeriod, c.wCurrCode,cg.wSettleTranNo) a;						 
				--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--select 'BFDRINK', @sRecCount, @sRID, @sStartRID				
				---	
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'Start eBFTran B'
				END
				
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt, wPointType)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_001', @sSettleDate, '3',
							@sCurDateTime, '', c.wAgentCodeIn, '', c.wCurrCode as wCurrCode, max(isnull(cu.wFxRate,1)) as wFxRate,
							ROUND(sum(wDrinkShare - wDrinkShareSettle),0) as wInAmt, 0 as wOutAmt,
							wExpirePeriod as wExpirePeriod, 
							'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, cg.wSettleTranNo, 0 as wTotSetAmt,
							null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_001', 'O' as wStatus, 
							ROUND(sum(wDrinkShare - wDrinkShareSettle),0) * max(isnull(cu.wFxRate,1)) as wInAmt, 
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, @pUpdBy, @sCurDateTime, 'NORMAL'
					From #sPointSummaryList c
						Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo AND cg.wCageCodeIn = c.wCageCodeIn
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = c.wCompNo
						Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = c.wCurrCode And cu.wToCurr = 'HKD'
					Where c.wType ='FREE_POINT' And round(c.wDrinkShare - c.wDrinkShareSettle,0) > 0 And c.wExpirePeriod > @pYearMth
					Group by c.wCompNo, cg.wCageCodeIn, c.wAgentCodeIn, c.wExpirePeriod, c.wCurrCode,cg.wSettleTranNo
					--Order by wAgentCodeIn
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo='' 
													And wActionType ='' And wItemGrp='DRINK';
				
				/***************************************************************************/
				--- Create BF Drink Settle (eBFTran - wItemGrp='DRINK')
				Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				--EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				Update s set wSettleRID = s1.wRecRID
					From #sBFDrinkList s Left Join 
						(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
						 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0) as s1 on s1.wRID = s.wRID; 
		--select 'BFDRINKSET', @sRecCount, @sRID, @sStartRID						
				---
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'Start eBFTran C'
				END
				
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt, wPointType)
					Select wSettleRID, 
							(CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as wCompNo, 
							cg.wCageCodeIn, CAST((CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as varchar(2)) +'_' + @pYearMth + '_001', @sSettleDate, '3',
							@sCurDateTime, '' as wTranNo, wAgentCodeIn, '' as wFrAgentCodeIn, 
							d.wCurrCode, d.wFxRate, 0 as wInAmt, 
							round((wBFDrinkShareSettle + wBFDrinkNonShareSettle), 0, 1) as wOutAmt,
							'' as wExpirePeriod, 'ADJ' as wActionType, 'DRINK', 
							@pYearMth + N'月結' as wRemark, 
							mc.wSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, 
							CAST((CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as nvarchar(2)) +'_' + @pYearMth + '_001', 'O', 
							0 as wInAmtHKD, ((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wFxRate) as wOutAmt,
							0 as wTotSetAmtHKD,	@pUpdBy, @sCurDateTime, 
							(CASE WHEN d.wType = 'MTHINT_POINT' THEN 'MTHINT_POINT' 
								  WHEN d.wType = 'BF_TELB_POINT' THEN 'TELEBET_POINT' 
								  ELSE 'NORMAL' END)
					From #sBFDrinkList d Left Join 
						(SELECT wCompNo, max(wCageCodeIn) AS wCageCodeIn FROM dbo.mCage Group by wCompNo) cg on cg.wCompNo = (CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END)
						INNER JOIN #sLocCompList mc ON d.wCompNo = mc.wCompNo AND mc.wCageCodeIn = d.wCageCodeIn
					Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0
					--Order by wSettleRID;		
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo='' 
										And wActionType ='ADJ' And wItemGrp='DRINK';
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eBFTranSettle'
				END				
					
				--- Create eBFTranSettle Record
				Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				--EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTranSettle',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wCurrCode, wFxRate, wAmountHKD)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							(CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as wCompNo, 
							cg.wCageCodeIn, wBFDrinkRID, wSettleRID, 
							(wBFDrinkShareSettle + wBFDrinkNonShareSettle) as wAmount,
							@pUpdBy, @sCurDateTime, d.wCurrCode, d.wFxRate,
							((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wFxRate) as wAmountHKD
					From #sBFDrinkList d Left Join 
						(SELECT wCompNo, max(wCageCodeIn) AS wCageCodeIn FROM dbo.mCage Group by wCompNo) cg on cg.wCompNo = (CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END)
					Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				--- Update Header base on wBFExpRID
				Update e Set wTotSetAmt = wTotSetAmt + (b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle), 
							 wTotSetAmtHKD = (wTotSetAmt + (b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle)) * e.wFxRate, 
							 wLastSettleDate = @sSettleDate,  
							 wStatus = (CASE WHEN wTotSetAmt + (b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) = wInAmt THEN 'C' ELSE 'O' END)
					From eBFTran e Left Join #sBFDrinkList b on b.wBFDrinkRID = e.RowID 
					Where b.wBFDrinkRID is not null And (b.wBFDrinkShareSettle >0 or b.wBFDrinkNonShareSettle > 0);						

				/***************************************************************************/
				--- Create Penalty Settle (eIOUPenalty)
				Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
				--EXEC spaGetRowID @sCompNoMain, 'eIOUPenalty', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eIOUPenalty',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				Update s set wSettleRID = s1.wRecRID
					From #sPenaltyList s Left Join 
						(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
						 From #sPenaltyList Where wPenaltySettle > 0) as s1 on s1.wRID = s.wRID;
		--select 'PENALTY', @sRecCount, @sRID, @sStartRID		 
				-----
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'INSERT eIOUPenalty'
					PRINT GETDATE()
					
					PRINT 'START eIOUPenalty'
				END
					
				Insert into eIOUPenalty
					(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode, wFxRate, 
					 wInAmt, wInAmtHKD, wOutAmt, wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD, wItemType, wRemark, wActionType, wLastSettleDate, 
					 wUpdBy, wUpdDt, wRefNo, wIOURid, wCreateDate, wAmount, wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain, wBFRemainHKD, wRtnAmt, wRtnAmtHKD,
					 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurPenaltyHKD, wRemainAmt, wRemainAmtHKD, wDisable_Permanent, wDisable_Current, 
					 wPenaltyRID, wSystem, wMType, wStatus, wSettleType)
					Select wSettleRID, d.wCompNo,ISNULL( d.wCageCodeIn, ''), @sSettleDate, '3', @sCurDateTime, 
							CAST(d.wCompNo as varchar(2)) +'_' + @pYearMth + '_001', '' as wTranNo, wAgentCodeIn, d.wCurrCode, wFxRateCurrToHKD_Pen_OrgTran,
							0 as wInAmt, 0 as wInAmtHKD, 
							round(wPenaltySettle , 0, 1) as wOutAmt,
							(round(wPenaltySettle, 0, 1) * wFxRateCurrToHKD_Pen_OrgTran) as wOutAmtHKD,
							cg.wSettleTranNo, 0 as wTotSettleAmt, 0 as wTotSettleAmtHKD, '' as wItemType, 
							(@pYearMth + N'月結' +
								N'(扣: ' + ccc.wCurrCode + ' ' + CAST(CONVERT(float, wPenaltySettle) AS VARCHAR(50)) +
										(CASE WHEN d.wCurrCode <> ccc.wCurrCode THEN
											N', 兌'+ d.wCurrCode + N'匯率:'+ CAST(CONVERT(float, round((1/ isnull(d.wFxRateCurrToLocal,1)) * isnull(d.wFxRateDivideCurrToLocal,1),4)) AS VARCHAR(50)) 
										  ELSE '' END)	+') '
							 ) as wRemark, 'ADJ', null as wLastSettleDate, @pUpdBy, @sCurDateTime, '', d.wRID, 
							null as wCreateDate, 0 as wAmount, 0 as wAmountHKD, 0 as wCreditDays, null as wPenaltyStartDate, 0 as wBFRemain, 0 as wBFRemainHKD, 
							0 as wRtnAmt, 0 as wRtnAmtHKD, null as wRtnDate, 
							0 as wPenaltyDays, 0 as wPenaltyRate, 0 as wCurPenalty, 0 as wCurPenaltyHKD, 0 as wRemainAmt, 0 as wRemainAmtHKD,
							0 as wDisable_Permanent, 0 as wDisable_Current, 0 as wPenaltyRID, 'Y', wMType, 'O', 'ME'
					From #sPenaltyList d 
					Left Join #sLocCompList cg on cg.wCageCodeIn = d.wCageCodeIn
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = d.wCompNo 
					--LEFT JOIN dbo.mCage mc ON d.wCompNo = mc.wCompNo AND mc.wCageCodeIn = d.wCageCodeIn
					Where wPenaltySettle > 0	
					--Order by wSettleRID
				--- Create eIOUPenaltySettle Record
				Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
				--EXEC spaGetRowID @sCompNoMain, 'eIOUPenaltySettle', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eIOUPenaltySettle',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eIOUPenaltySettle'	
				END
				
				Insert into eIOUPenaltySettle
						(RowID, wCompNo, wCageCodeIn, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wMType, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							d.wCompNo, ISNULL( d.wCageCodeIn, ''), wPenaltyRID, wSettleRID, d.wCurrCode, wFxRateCurrToHKD_Pen_OrgTran, 
							round(wPenaltySettle , 0, 1) as wAmount,
							(round(wPenaltySettle, 0, 1) * wFxRateCurrToHKD_Pen_OrgTran) as wOutAmtHKD,
							'ME', d.wMType,
							@pUpdBy, @sCurDateTime					
					From #sPenaltyList d Left Join #sLocCompList cg on cg.wCageCodeIn = d.wCageCodeIn
					--LEFT JOIN dbo.mCage mc ON d.wCompNo = mc.wCompNo 
					Where wPenaltySettle > 0;
				--- Update Header base on wPenaltyRID
				Update e Set wTotSettleAmt = wTotSettleAmt + 
											round(wPenaltySettle , 0, 1), 
						 	 wTotSettleAmtHKD = wTotSettleAmt + 								
											(round(wPenaltySettle , 0, 1) * b.wFxRateCurrToHKD_Pen_OrgTran),
							 wLastSettleDate = @sSettleDate,  
							 wStatus = (CASE WHEN (wTotSettleAmt + wPenaltySettle) = wInAmt THEN 'C' ELSE 'O' END)
					From eIOUPenalty e Left Join #sPenaltyList b on b.wPenaltyRID = e.RowID 
					Where b.wPenaltyRID is not null And wPenaltySettle > 0;
				
				/***************************************************************************/
				--- Create Bonus Points Settle (eBonusPointsSettle)
				Select @sRecCount = count(*)+1 From #sPointSummaryList Where wType='BONUS_POINT' And wDrinkMixSettle >0
				--EXEC spaGetRowID @sCompNoMain, 'eBonusPointsSettle', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBonusPointsSettle',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eBonusPointsSettle'
				END
					
				Insert into eBonusPointsSettle
						(RowID, wCompNo, wCageCodeIn, wBonusRID, wAmount, wSettleTranNo, wSettleInstantTranNo, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							d.wCompNo, cg.wCageCodeIn, d.wRecordRID, d.wDrinkMixSettle as wAmount, cg.wSettleTranNo, '',
							@pUpdBy, @sCurDateTime
					From #sPointSummaryList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo AND cg.wCageCodeIn = d.wCageCodeIn
					Where wDrinkMixSettle >0; 
				--- Update Header base on wRecordRID
				UPDATE e SET wSettlePoints = ISNULL(wSettlePoints,0) + ISNULL(b.wDrinkMixSettle,0)
					FROM #sPointSummaryList b INNER JOIN eBonusPoints e ON e.RowID = b.wRecordRID
					WHERE b.wType='BONUS_POINT' AND b.wDrinkMixSettle >0


				/***************************************************************************/
				--- Create Settle Tran BPointPay (eSettleTranBPointPay)
				Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BPOINT_EXP' And wExpShareSettle >0
				--EXEC spaGetRowID @sCompNoMain, 'eBonusPointsSettle', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranBPointPay',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranBPointPay'
				END
					
				Insert into dbo.eSettleTranBPointPay
					( RowID, wCurDateTime, wYearMth, wFromAgentCodeIn, wToAgentCodeIn, wCurrCode, wAmount, wStatus, wIsVoid, wGuid,	wSettleTranNo, wUpdBy, wUpdDt )					
				Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
						@sCurDateTime, @pYearMth, @sBPlayPointsCodeIn, d.wAgentCodeIn, d.wCurrCode, d.wExpShareSettle, 'O', 'N', '', cg.wSettleTranNo,
						@pUpdBy, @sCurDateTime
				From #sExpSummaryList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo AND cg.wCageCodeIn = d.wCageCodeIn
				WHERE d.wType = 'BPOINT_EXP' AND wExpShareSettle >0; 

					
				/***************************************************************************/
				--- Create queue process 回股東白卡
				SELECT @sRecCount = count(*)+1 FROM dbo.eSettleTranBPointPay estbpp WHERE estbpp.wYearMth = @pYearMth AND estbpp.wStatus = 'O'
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eQueProcs',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				INSERT INTO dbo.eQueProcs
				        ( RowID ,
				          wCompNo ,
				          wProcsType ,
				          wSpName ,
				          wSpParam ,
				          wStatus ,
				          wCrtDt ,
				          wCrtBy ,
				          wUpdDt ,
				          wUpdBy
				        )
				SELECT 
					@sStartRID + (ROW_NUMBER() OVER (ORDER BY estbpp.RowID)),
					@pCompNo,
					'MTHENDBPOINTPAY',
					'spa.SetProcessMthEndSettleBPoint',
					N'@pSettleTranBPointPayRid=N''' + CAST(estbpp.RowID AS NVARCHAR(14)) + '''',
					'O',
					GETDATE(),
					@pUpdBy,
					GETDATE(),
					NULL
				FROM dbo.eSettleTranBPointPay estbpp
				WHERE estbpp.wYearMth = @pYearMth
					AND estbpp.wStatus = 'O'
			END
			----------------------------------------------------------------------------------------
			ELSE IF (@pCreateRec = 'Y' AND @pTryRunMode != '0') 
			BEGIN
--select @sCurDateTime
				-- Delete record (refer to 'Del Record when TryRun, 不包括在 BeginTran 入面, try prevent deadlock 20160306')
				/***************************************************************************/
				
				--- Create eSettleTranDtl_TryRun
				Select @sRecCount = count(*) from #sMthEndLst;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtl_TryRun',@sRecCount, @pReturnRID = @sRID output;
		--		--SET @sLoopSeqNoStart = 1;
		--		--WHILE @sLoopSeqNoStart <= @sRecCount
		--		--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTranDtl_TryRun', @pReturnRID = @sRID output;
		--		--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
		--		--END 
		--		EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtl_TryRun', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		----select 'SETTLE', @sRecCount, @sRID, @sStartRID
				--- Clear All Old transaction
				--Delete From eSettleTranDtl_TryRun Where wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				---
				--SELECT * FROM #sMthEndLst ORDER BY wRowId RETURN	
					
				--Drink Not Rounding For App
				Update s Set 
					 wC_CommOrg=(CASE WHEN isnull(wC_Comm,0)<>0 THEN round(wC_CommRate * wC_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wC_DrinkOrg=(CASE WHEN isnull(wC_Drink,0)<>0 THEN wC_DrinkRate * wC_RollOrg ELSE 0 END),
					 wS_CommOrg=(CASE WHEN isnull(wS_Comm,0)<>0 THEN round(wS_CommRate * wS_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wS_DrinkOrg=(CASE WHEN isnull(wS_Drink,0)<>0 THEN wS_DrinkRate * wS_RollOrg ELSE 0 END),
					 wI_CommOrg=(CASE WHEN isnull(wI_Comm,0)<>0 THEN round(wI_CommRate * wI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wI_DrinkOrg=(CASE WHEN isnull(wI_Drink,0)<>0 THEN wI_DrinkRate * wI_RollOrg ELSE 0 END),
					 wCI_CommOrg=(CASE WHEN isnull(wCI_Comm,0)<>0 THEN round(wCI_CommRate * wCI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
					 wCI_DrinkOrg=(CASE WHEN isnull(wCI_Drink,0)<>0 THEN wCI_DrinkRate * wCI_RollOrg ELSE 0 END),
					 wMI_CommOrg=(CASE WHEN isnull(wMI_Comm,0)<>0 THEN round(wMI_CommRate * wMI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
					 wMI_DrinkOrg=(CASE WHEN isnull(wMI_Drink,0)<>0 THEN wMI_DrinkRate * wMI_RollOrg ELSE 0 END)
					from #sMthEndLst s 
					where wTranType='D' AND wShowType IN ('','E')
					
				------- Update Drink Group
				Update s Set s.wDrinkGrp=c.wDrinkGrp 
					From #sMthEndLst s 
					inner join mCompany c on c.wCompNo = s.wCompNo
					
				------- Update Level (99 - 其他戶口, 98-獎金)
				Update s Set s.wSettleLevel=0
					From #sMthEndLst s 
					WHERE wAgentCodeIn=wDnAgentCodeIn
							And wTranType='D'

				Update s Set s.wSettleLevel= lv.wAgentLevel
					FRom #sMthEndLst s 
					inner join 
						(SELECT wAgentCodeIn,
						 	wLvlAgentCodeIn,
						 	wAgentLevel
						 FROM eSettleItemSetLevel v
						 WHERE v.wEffectYearMth <= @pYearMth
						 	AND (v.wExpireYearMth = '' OR v.wExpireYearMth >= @pYearMth)
						 )as lv on lv.wLvlAgentCodeIn=s.wAgentCodeIn And lv.wAgentCodeIn=s.wDnAgentCodeIn
					Where s.wAgentCodeIn<>s.wDnAgentCodeIn
							And wTranType='D' 

				--- 獎金類: 轉C 及 獎金
				IF @sHaveBonusIOU = 'Y' begin			
					Update s Set wSettleLevel=98
						FRom #sMthEndLst s 
						Where wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
								
				END
						
				INSERT INTO #sSettleTranDtl_TryRun
					(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, 
						wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
						wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt, wPlayType,wChipCode,wCustType,wShowType,
						wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards)
				--SELECT CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTranDtl_TryRun1000], '0000000000')), 
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn)), 
						mc.wCompNoMain, mc.wSettleCageCodeIn, mc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3', 'M', e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, e.wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, 
						wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
						wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, (wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare), wDrinkRemain, 
						wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						wCommission, wCommissionCutoff, e.wDrinkGrp, e.wSettleLevel, 
						wTranType, 'O' AS wStatus, @pLineGrp AS wSettleLineGrp, wBonusType, wCondition, CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END AS wLocationGrp, 
						wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, @pUpdBy, @sCurDateTime AS wUpdDt, wPlayType,wChipCode,wCustType,wShowType,
						wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, ISNULL(wIsLocalCapital, ''), wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards
				FROM #sMthEndLst e WITH (NOLOCK)
					LEFT JOIN mAgent m ON m.wAgentCodeIn = e.wAgentCodeIn
					INNER JOIN #sLocCompList mc ON e.wCompNo = mc.wCompNo AND mc.wCageCodeIn = e.wCageCodeIn
				WHERE (m.wAgentCodeIn NOT IN 
					(SELECT wAgentCodeIn FROM #sAgentUnShowList) OR @pAgentCodeIn <> '')

				INSERT INTO eSettleTranDtl_TryRun
					(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, 
						wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
						wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt, wPlayType,wChipCode,wCustType,wShowType,
						wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, 
						wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, wIsRewards)
				SELECT RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wSettleCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, 
						wMI_RollOrg, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm, wMI_Drink, 
						wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt, wPlayType,wChipCode,wCustType,wShowType,
						wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg, wMI_CommOrg, wMI_DrinkOrg, 
						wIsLocalCapital, wIsTelbRolling, wIsSCGunner, wPointSettleType, ISNULL(wIsRewards, 'N')
				FROM #sSettleTranDtl_TryRun WITH (NOLOCK)
				-----
				--Update s Set 
				--	 wC_CommOrg=(CASE WHEN isnull(wC_Comm,0)<>0 THEN round(wC_CommRate * wC_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
				--	 wC_DrinkOrg=(CASE WHEN isnull(wC_Drink,0)<>0 THEN round(wC_DrinkRate * wC_RollOrg,0) ELSE 0 END),
				--	 wS_CommOrg=(CASE WHEN isnull(wS_Comm,0)<>0 THEN round(wS_CommRate * wS_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
				--	 wS_DrinkOrg=(CASE WHEN isnull(wS_Drink,0)<>0 THEN round(wS_DrinkRate * wS_RollOrg,0) ELSE 0 END),
				--	 wI_CommOrg=(CASE WHEN isnull(wI_Comm,0)<>0 THEN round(wI_CommRate * wI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
				--	 wI_DrinkOrg=(CASE WHEN isnull(wI_Drink,0)<>0 THEN round(wI_DrinkRate * wI_RollOrg,0) ELSE 0 END),
				--	 wCI_CommOrg=(CASE WHEN isnull(wCI_Comm,0)<>0 THEN round(wCI_CommRate * wCI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
				--	 wCI_DrinkOrg=(CASE WHEN isnull(wCI_Drink,0)<>0 THEN round(wCI_DrinkRate * wCI_RollOrg,0) ELSE 0 END)
				--	from eSettleTranDtl_TryRun s
				--	where s.wYearMth=@pYearMth And wTranType='D' And s.wSettleLineGrp=@pLineGrp
				--			And (@pAgentCodeIn='' Or s.wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
				--Drink Not Rounding For App
				/*
				Update s Set 
					 wC_CommOrg=(CASE WHEN isnull(wC_Comm,0)<>0 THEN round(wC_CommRate * wC_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wC_DrinkOrg=(CASE WHEN isnull(wC_Drink,0)<>0 THEN wC_DrinkRate * wC_RollOrg ELSE 0 END),
					 wS_CommOrg=(CASE WHEN isnull(wS_Comm,0)<>0 THEN round(wS_CommRate * wS_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wS_DrinkOrg=(CASE WHEN isnull(wS_Drink,0)<>0 THEN wS_DrinkRate * wS_RollOrg ELSE 0 END),
					 wI_CommOrg=(CASE WHEN isnull(wI_Comm,0)<>0 THEN round(wI_CommRate * wI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END),
					 wI_DrinkOrg=(CASE WHEN isnull(wI_Drink,0)<>0 THEN wI_DrinkRate * wI_RollOrg ELSE 0 END),
					 wCI_CommOrg=(CASE WHEN isnull(wCI_Comm,0)<>0 THEN round(wCI_CommRate * wCI_RollOrg/ (CASE WHEN s.wCustType ='Y' THEN 2 ELSE 1 END),0) ELSE 0 END), 
					 wCI_DrinkOrg=(CASE WHEN isnull(wCI_Drink,0)<>0 THEN wCI_DrinkRate * wCI_RollOrg ELSE 0 END)
					from eSettleTranDtl_TryRun s (ROWLOCK)
					where s.wSettleLineGrp=@pLineGrp And s.wYearMth=@pYearMth 
							And (@pAgentCodeIn='' Or s.wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
							And wTranType='D'
				
				------- Update Drink Group
				Update s Set wDrinkGrp=c.wDrinkGrp 
					From eSettleTranDtl_TryRun s (ROWLOCK)
					inner join mCompany c on c.wCompNo = s.wSettleCompNo
					Where s.wSettleLineGrp=@pLineGrp And s.wYearMth=@pYearMth
							And (@pAgentCodeIn='' Or wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
							And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				------- Update Level (99 - 其他戶口, 98-獎金)
				Update s Set wSettleLevel=0
					From eSettleTranDtl_TryRun s (ROWLOCK)
					Where s.wSettleLineGrp=@pLineGrp And s.wYearMth=@pYearMth
							And (@pAgentCodeIn='' Or wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
							And wAgentCodeIn=wDnAgentCodeIn
							And wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) 
							And wTranType='D'
							
				Update s Set wSettleLevel= lv.wAgentLevel
					FRom eSettleTranDtl_TryRun s (ROWLOCK)
					inner join 
						(Select wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel From eSettleItemSetLevel v Where
							v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
							as lv on lv.wLvlAgentCodeIn=s.wAgentCodeIn And lv.wAgentCodeIn=s.wDnAgentCodeIn
					Where s.wSettleLineGrp=@pLineGrp And s.wYearMth=@pYearMth
							And (@pAgentCodeIn='' Or s.wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
							And s.wAgentCodeIn<>s.wDnAgentCodeIn
							And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) 
							And wTranType='D' 
							
				--- 獎金類: 轉C 及 獎金
				IF @sHaveBonusIOU = 'Y' begin			
					Update s Set wSettleLevel=98
						FRom eSettleTranDtl_TryRun s (ROWLOCK)
						Where s.wSettleLineGrp=@pLineGrp And s.wYearMth=@pYearMth
								And (@pAgentCodeIn='' Or wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
								And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) 
								And wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
								
				END
				*/
				/***************************************************************************/
				--- Insert #sPointSummaryList in eSettleTranPointSum_TryRun
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranPointSum_TryRun'
				END

				SELECT @sRecCount = COUNT(*) FROM #sPointSummaryList estds 
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranPointSum_TryRun', @sRecCount, @pReturnRID = @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount)

				INSERT INTO eSettleTranPointSum_TryRun
					(RowID, wType, wRecordRID, wCompNo, wCageCodeIn,
					 wAgentCodeIn, wCurrCode, wSettleLineGrp, wSettleYearMth, wYearMth, wExpirePeriod,
					 wFxRateLocalToHKD_Point_OrgTran, wFxRateLocalToHKD_Point, wDrinkMix_Org, wDrinkShare_Org, wDrinkNonShare_Org,
					 wDrinkMix, wDrinkShare, wDrinkNonShare, wDrinkMixSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
					 wDrinkShareToCash_Point, wDrinkShareToCash, wDrinkShareToCashSettle, 
					 wDrinkNonShareToCash_Point, wDrinkNonShareToCash, wDrinkToCashRate,
					 wDrinkGrp, wIsDrinkToCash, wSettleRID, wAllowToDeductCardExp, wDrinkCurr, wLocationGrp
					 )
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY spsl.wAgentCodeIn)), spsl.wType, spsl.wRecordRID, spsl.wCompNo, spsl.wCageCodeIn,
					   spsl.wAgentCodeIn, spsl.wCurrCode, @pLineGrp, @pYearMth, spsl.wYearMth, spsl.wExpirePeriod, 
					   spsl.wFxRateLocalToHKD_Point_OrgTran, spsl.wFxRateLocalToHKD_Point, spsl.wDrinkMix_Org, spsl.wDrinkShare_Org, spsl.wDrinkNonShare_Org,
                       spsl.wDrinkMix, spsl.wDrinkShare, spsl.wDrinkNonShare, spsl.wDrinkMixSettle, spsl.wDrinkShareSettle, spsl.wDrinkNonShareSettle,
                       spsl.wDrinkShareToCash_Point, spsl.wDrinkShareToCash, spsl.wDrinkShareToCashSettle, 
					   spsl.wDrinkNonShareToCash_Point, spsl.wDrinkNonShareToCash, spsl.wDrinkToCashRate,
                       spsl.wDrinkGrp, spsl.wIsDrinkToCash, spsl.wSettleRID, spsl.wAllowToDeductCardExp, spsl.wDrinkCurr, spsl.wLocationGrp 
				FROM #sPointSummaryList spsl

				--- Add eSettleTranDtlSum And CommissionCutOff
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum_TryRun'
				END

				--SELECT @sRecCount = count(*)
				--	FROM #sRollCommissionDtlSum estds 
				--	Where wFinalResult='Y'
				--SET @sLoopSeqNoStart = 1;
				--WHILE @sLoopSeqNoStart <= @sRecCount
				--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @pReturnRID = @sRID output;
				--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
				--END 
				----EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				--SET @sStartRID = @sRID - (@sRecCount-1)	
			 SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wFinalResult='Y';
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)

				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wGuid,wFxRateType,wProcessType)
				--SELECT  CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTranDtlSum_TryRun1000], '0000000000')) as RowID,
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY estds.wAgentCodeIn))  as RowID, 
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, '' as wShowType, wRolling, 
						--ISNULL((CASE WHEN wTranType = 'H_Paid' And wSettleComm >0 THEN
						--		CASE WHEN wCurrCode ='AUD' THEN  -- (cut 10位)
						--			wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),1) as int)
						--		ELSE  -- (cut 50位)
						--			(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) < 50 
						--				THEN wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int)
						--				ELSE wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) +50
						--			END)
						--		END
						--	ELSE wSettleComm END),0), 
						wSettleComm,
						isnull(wPointRemain,0) as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix AS wGuid,wFxRateType,wProcessType
					FROM #sRollCommissionDtlSum estds 
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wFinalResult='Y'


				--------------------------------------------------------------------------
				/***************************************************************************/
				--- Add eSettleTranDtlSum And CommissionCutOff
				
				UPDATE Rolls SET wRelateKey = wAgentCodeIn +'_' + @pYearMth+ '_P' + CAST(wRelKey AS VARCHAR(5))
				FROM 
				(SELECT ROW_NUMBER() OVER(PARTITION BY wAgentCodeIn ORDER BY wRID) AS wRelKey,* FROM #sRollCommissionDtlSum WHERE wTranType = 'H_PointDePoint') Rolls

				UPDATE Rolls SET wRelateKey = wAgentCodeIn +'_' + @pYearMth+ '_C' + CAST(wRelKey AS VARCHAR(5))
				FROM 
				(SELECT ROW_NUMBER() OVER(PARTITION BY wAgentCodeIn ORDER BY wRID) AS wRelKey,* FROM #sRollCommissionDtlSum WHERE wTranType = 'H_CommDeExpComm' OR wTranType = 'H_CommDePenComm') Rolls

				UPDATE Rolls SET wRelateKey = er.wRelateKey
				FROM #sRollCommissionDtlSum Rolls INNER JOIN 
				  (SELECT wRelateKey,wRelateKeyTmp FROM #sRollCommissionDtlSum WHERE wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm')) er ON Rolls.wRelateKeyTmp = er.wRelatekeyTmp AND Rolls.wTranType IN ('H_CommDeExpExp','H_PointDeExp','H_CommDePenExp')
				--SELECT * FROM #sGuidAgent

				--SELECT @sRecCount = count(*)
				--	FROM #sRollCommissionDtlSum estds 
				--	Where wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm','H_CommDeExpExp','H_PointDeExp','H_CommDePenExp')
				
				--SET @sLoopSeqNoStart = 1;
				--WHILE @sLoopSeqNoStart <= @sRecCount
				--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @pReturnRID = @sRID output;
				--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
				--END 
				----EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;

				--SET @sStartRID = @sRID - (@sRecCount-1)	

				 SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm','H_CommDeExpExp','H_PointDeExp','H_CommDePenExp');
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum_TryRun'
				END
							
				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey,wFxRateType)
				--SELECT  CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTranDtlSum_TryRun1000], '0000000000')) as RowID,
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY estds.wAgentCodeIn)) AS RowID, 
						lc.wSettleTranNo, estds.wAgentCodeIn, 
						CASE WHEN wTranType = 'H_PointDePoint' THEN 'H_PointDeExp'  
								WHEN wTranType = 'H_CommDeExpExp' OR wTranType = 'H_CommDeExpComm' THEN 'H_CommDeExp'  
								WHEN wTranType  = 'H_CommDePenComm' OR wTranType = 'H_CommDePenExp' THEN 'H_CommDePen' ELSE wTranType END,
						wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, ISNULL(wCurrCode,'HKD'), '' as wShowType,ISNULL( wRolling,0), 
						CASE WHEN wTranType IN ('H_CommDeExpComm','H_CommDePenComm') THEN wSettleComm  ELSE 0 END, 
						CASE WHEN wTranType IN ('H_PointDePoint') THEN wSettleComm  ELSE 0 END as wPoint, 
						wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix,
						CASE WHEN wTranType IN ('H_PointDeExp','H_CommDeExpExp','H_CommDePenExp') THEN wSettleComm ELSE 0 END,
						wProcessType,wDrinkGrp,wRelatekey,CASE WHEN wTranType IN ('H_PointDeExp','H_CommDeExpExp','H_CommDePenExp') THEN 'D' ELSE (CASE WHEN wFxRateType IS NULL THEN 'M' ELSE wFxRateType END ) END
					FROM #sRollCommissionDtlSum estds 
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType IN ('H_PointDePoint','H_CommDeExpComm','H_CommDePenComm','H_CommDeExpExp','H_PointDeExp','H_CommDePenExp')

				
				--SELECT @sRecCount = count(*)
				--	FROM #sRollCommissionDtlSum estds 
				--	Where wTranType IN ('H_Comm','H_ExpRemain','H_DrinkToCash')
				----EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				--SET @sLoopSeqNoStart = 1;
				--WHILE @sLoopSeqNoStart <= @sRecCount
				--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @pReturnRID = @sRID output;
				--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
				--END 
				--SET @sStartRID = @sRID - (@sRecCount-1)	
				
				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wTranType IN ('H_Comm','H_ExpRemain','H_DrinkToCash','H_PointExpire')
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
						
				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp)
				--SELECT  CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTranDtlSum_TryRun1000], '0000000000')) as RowID,
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY estds.wAgentCodeIn)) AS RowID, 
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, ISNULL(wCurrCode,'HKD'), '' as wShowType,ISNULL( wRolling,0), 
						CASE WHEN wTranType != 'H_ExpRemain' THEN wSettleComm ELSE 0 END , 
						wPointRemain as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix,
						CASE WHEN wTranType = 'H_ExpRemain' THEN wSettleComm ELSE 0 END,
						wProcessType,wDrinkGrp
					FROM #sRollCommissionDtlSum estds 
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType IN ('H_Comm','H_ExpRemain','H_DrinkToCash','H_PointExpire')
				
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranDtlSum_TryRun'	
				END

				--SELECT @sRecCount = count(*) 
				--FROM
				--	(SELECT  wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType FROM #sPointSummaryList estds 
				--	GROUP BY wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType) a
				----EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				--SET @sLoopSeqNoStart = 1;
				--WHILE @sLoopSeqNoStart <= @sRecCount
				--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @pReturnRID = @sRID output;
				--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
				--END 
				--SET @sStartRID = @sRID - (@sRecCount-1)	
				
				
				SELECT @sRecCount = count(*) 
				FROM
					(SELECT  wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType FROM #sPointSummaryList estds 
					GROUP BY wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType) a


				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)

				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey)
				--SELECT  CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTranDtlSum_TryRun1000], '0000000000')) as RowID,
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY estds.wAgentCodeIn)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, 'H_PointExpDtl', 0, '', '','', '', ISNULL(wCurrCode,'HKD'), '' as wShowType,0, 
						0, 
						SUM(CASE WHEN wType = ('BONUS_POINT') THEN wDrinkMix  ELSE CASE WHEN wType IN ('MTHINT_POINT','BF_TELB_POINT','BF_POINT','CURRENT_POINT', 'CUR_TELB_POINT') THEN (CASE WHEN wDrinkGrp = 0  THEN wDrinkShare ELSE wDrinkNonShare END ) ELSE 0 END  END) as wPoint, wCurrCode,1, '' as wCustType, '', @sCurDateTime,
						ISNULL(lc.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix, 
						SUM(CASE WHEN wType IN ('FREE_POINT') THEN (CASE WHEN wDrinkGrp = 0  THEN wDrinkShare ELSE wDrinkNonShare END ) ELSE 0 END) * -1 AS wExpense
						 ,wType,wDrinkGrp,''
					FROM #sPointSummaryList estds 
					
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					GROUP BY estds.wLocationGrp,estds.wAgentCodeIn,estds.wCurrCode,estds.wDrinkGrp,estds.wType,lc.wSettleTranNo,ga.wGuid


				SELECT @sRecCount = count(*)
					FROM 
						(SELECT  wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType FROM #sExpSummaryList estds 
					GROUP BY wLocationGrp,wAgentCodeIn,wCurrCode,wDrinkGrp,wType,wExpGroup) a
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranDtlSum_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				----EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				--SET @sLoopSeqNoStart = 1;
				--WHILE @sLoopSeqNoStart <= @sRecCount
				--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @pReturnRID = @sRID output;
				--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
				--END 
				--SET @sStartRID = @sRID - (@sRecCount-1)	
				
				
				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid,wExpense,wProcessType,wDrinkGrp,wRelatekey)
				--SELECT  CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTranDtlSum_TryRun1000], '0000000000')) as RowID,
				SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY estds.wAgentCodeIn)) as RowID, 
						lc.wSettleTranNo, estds.wAgentCodeIn, 'H_PointExpDtl', 0, '', '','', '', ISNULL(wCurrCode,'HKD'), '' as wShowType,0, 
						0, 
						SUM(CASE WHEN wType IN ('NEGPOINT_EXP') THEN (CASE WHEN wDrinkGrp = 0  THEN wExpShare ELSE wExpNonShare END) ELSE  0 END) * -1
						as wPoint, wCurrCode,1, '' as wCustType, '', @sCurDateTime,
						ISNULL(lc.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix, SUM(CASE WHEN wType NOT IN ('NEGPOINT_EXP') THEN (CASE WHEN wDrinkGrp = 0  THEN wExpShare ELSE wExpNonShare END) ELSE  0 END) ,
						wType + CASE WHEN  estds.wExpGroup = 'UO' THEN '_CARD' ELSE '' END ,
						wDrinkGrp,''
					FROM #sExpSummaryList estds 
					
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					INNER JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					GROUP BY estds.wLocationGrp,estds.wAgentCodeIn,estds.wCurrCode,estds.wDrinkGrp,estds.wType,lc.wSettleTranNo,ga.wGuid,estds.wExpGroup

				/***************************************************************************/
									
				/***************************************************************************/
				--- Create eSettleTran_TryRun
				Select @sRecCount = count(distinct wAgentCodeIn+wLocationGrp)+1 From eSettleTranDtl_TryRun
									Where wTranType='H' And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
											And (@pAgentCodeIn='' Or wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst))
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTran_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				----EXEC spaGetRowID @sCompNoMain, 'eSettleTran_TryRun', @sRecCount, @rtn = @sRID output ;
				--SET @sLoopSeqNoStart = 1;
				--WHILE @sLoopSeqNoStart <= @sRecCount
				--BEGIN	
				--	EXEC spa.GetRowID @sCompNoMain, 'eSettleTran_TryRun', @pReturnRID = @sRID output;
				--	SET @sLoopSeqNoStart  = @sLoopSeqNoStart + 1
				--END 
				--SET @sStartRID = @sRID - (@sRecCount-1)
				---
				
				Insert into eSettleTran_TryRun
					( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, 
						wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
						wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink, 
						wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
						wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkToNextMonth, 
						wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						wBFExpRemain, wBFExpRemainFinal_Normal, wBFExpRemainFinal_Card, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
						wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wSettleLineGrp, wLocationGrp, 
						wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wCommissionCutoffHKD, wUpdBy, wUpdDt, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt,wGuid, wNeedGen)
				--SELECT  CONCAT(@sCompNoMain, FORMAT(NEXT  value for  [dbo].[seqeSettleTran_TryRun1000], '0000000000')), 
				SELECT  @sStartRID + (ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)),  
						lc.wCompNoMain, lc.wSettleCageCodeIn, lc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3','M',					
						sd.wAgentCodeIn, MAX(sd.wCurrCode), SUM(isnull(sd.wC_Roll,0)), SUM(isnull(sd.wC_Comm,0)), SUM(isnull(sd.wC_Drink,0)),
						SUM(isnull(sd.wS_Roll,0)), SUM(isnull(sd.wS_Comm,0)), SUM(isnull(sd.wS_Drink,0)),
						SUM(isnull(sd.wI_Roll,0)), SUM(isnull(sd.wI_Comm,0)), SUM(isnull(sd.wI_Drink,0)),
						SUM(isnull(sd.wCI_Roll,0)), SUM(isnull(sd.wCI_Comm,0)), SUM(isnull(sd.wCI_Drink,0)),
						SUM(isnull(sd.wMI_Roll,0)), SUM(isnull(sd.wMI_Comm,0)), SUM(isnull(sd.wMI_Drink,0)),
						SUM(isnull(sd.wBFDrink,0)), SUM(isnull(sd.wBFDrinkDeduct,0)), SUM(isnull(sd.wBFExp,0)), 
						SUM(isnull(sd.wBFExpDeduct,0)), SUM(isnull(sd.wPenalty,0)), SUM(isnull(sd.wPenaltyDeduct,0)), 
						SUM(isnull(sd.wCurTotComm,0)), SUM(isnull(sd.wCurTotDrink,0)), SUM(isnull(sd.wCurTotExp,0)), 
						SUM(isnull(sd.wCurTotExp_Card,0)), MAX(isnull(wDrinkShareExpirePeriod,'')), MAX(isnull(wDrinkNonShareExpirePeriod,'')), SUM(isnull(sd.wDrinkToNextMonth,0)),
						SUM(isnull(sd.wDrinkToCash,0)), Max(isnull(sd.wDrinkToCashRate,0)), SUM(isnull(sd.wCurTotDrinkRemain,0)), SUM(isnull(sd.wDrinkRemain,0)), 
						SUM(isnull(sd.wBFExpRemain,0)), SUM(isnull(sd.wBFExpRemainFinal_Normal,0)), SUM(isnull(sd.wBFExpRemainFinal_Card,0)), 
						SUM(isnull(sd.wExpRemain,0)), SUM(isnull(sd.wExpRemainFinal_Normal,0)), SUM(isnull(sd.wExpRemainFinal_Card,0)), 
						SUM(isnull(sd.wCommission,0)), SUM(isnull(sd.wCommissionCutoff,0)), 'O' as wStatus, null as wPaidCompNo, null as wPaidDate, '' as wPaidShift, 
						null as wPaidBy, null as wPaidDt, @pLineGrp as wSettleLineGrp,  sd.wLocationGrp , 
						SUM(isnull(sd.wCurTotExp_Org,0)), SUM(isnull(sd.wCurTotExp_CardOrg,0)), MAX(isnull(sd.wCurTotExpFxRate,0)), 
						SUM(isnull(sd.wGlobalPoint_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InForeignCurr,0)), max(cug.wGlobalPointFxRate) as wGlobalPointFxRateToLocal,
						SUM(sd.wCommissionCutoffHKD), MAX(sd.wUpdBy), MAX(sd.wUpdDt), null as wCentralUpdBy, null as wAuthBy, null as wIVRAuthBy, null as wIVRAuthDt,
						CAST (wGuid AS VARCHAR(17)) + @sGuid_Suffix AS wGuid, (CASE WHEN sngal.wAgentCodeIn IS NULL THEN '' ELSE 'Y' END)
					From #sSettleTranDtl_TryRun sd
						Left Join #sCurrList cug on cug.wCurr='HKD' And cug.wToCurr=sd.wCurrCodeLocal
						INNER JOIN (SELECT wCompNoMain, wSettleCageCodeIn,wSettleTranNo  FROM #sLocCompList GROUP BY wCompNoMain, wSettleCageCodeIn,wSettleTranNo ) lc ON  sd.wSettleTranNo = lc.wSettleTranNo
						LEFT JOIN #sGuidAgent ga ON sd.wAgentCodeIn = ga.wAgentCodeIn
						LEFT JOIN #sNeedGenAgentList sngal ON sngal.wAgentCodeIn = sd.wAgentCodeIn
					Where (@pAgentCodeIn='' Or sd.wAgentCodeIn In (Select wAgentCodeIn From #sMthEndLst)) And wTranType='H' 							
					Group by sd.wAgentCodeIn,lc.wCompNoMain, lc.wSettleCageCodeIn, lc.wSettleTranNo,sd.wLocationGrp  ,ga.wGuid, sngal.wAgentCodeIn
					

				/***************************************************************************/
				--- Create Settle Tran BPointPay_TryRun (eSettleTranBPointPay)
				Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BPOINT_EXP' And wExpShareSettle >0
				--EXEC spaGetRowID @sCompNoMain, 'eBonusPointsSettle', @sRecCount, @rtn = @sRID output;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranBPointPay_TryRun',@sRecCount, @pReturnRID = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				IF @sTryRunDeveloperTestMode = 'Y'
				BEGIN 
					PRINT 'START eSettleTranBPointPay_TryRun'
				END
					
				Insert into dbo.eSettleTranBPointPay_TryRun
						( RowID, wCurDateTime, wYearMth, wFromAgentCodeIn, wToAgentCodeIn, wCurrCode, wAmount, wStatus, wIsVoid, wGuid,	wSettleTranNo, wUpdBy, wUpdDt )					
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							@sCurDateTime, @pYearMth, @sBPlayPointsCodeIn, d.wAgentCodeIn, d.wCurrCode, d.wExpShareSettle, 'O', 'N', '', cg.wSettleTranNo,
							@pUpdBy, @sCurDateTime
					From #sExpSummaryList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo AND cg.wCageCodeIn = d.wCageCodeIn
					WHERE d.wType = 'BPOINT_EXP' AND wExpShareSettle >0; 
			END	
--select @sBeginTranCount
--Select 'A', * from eSettleTranDtlSum_TryRun where wAgentCodeIn='8600020313'
			--------------------------------------------------------------
			IF (@pCreateRec = 'Y' AND @pTryRunMode = '0') 
			BEGIN
				-- Add queue process for recal "SettleIOUPenaltyAgentDtlTran"
				BEGIN TRY
					DECLARE db_cursor CURSOR
					FOR
					SELECT wSettleTranNo
					FROM #sLocCompList 
					GROUP BY wSettleTranNo

					OPEN db_cursor

					FETCH NEXT
					FROM db_cursor
					INTO @sSettleTranNo

					WHILE @@FETCH_STATUS = 0
					BEGIN
						SELECT @vXML = (
								SELECT @sSettleTranNo AS pSettleTranNo
								FOR XML RAW('Record'),
									ROOT('DataSet')
								)

						EXEC [spa].[SetQueProcs] 'RECALSETTLEIOUPENALTYAGENTDTLTRAN', @vXML, @pErrCode OUTPUT, @pErrMsg OUTPUT

						FETCH NEXT
						FROM db_cursor
						INTO @sSettleTranNo
					END

					CLOSE db_cursor

					DEALLOCATE db_cursor	
				END TRY
				BEGIN CATCH
				END CATCH	

			END
			--------------------------------------------------------------------
			-- Add Log when update
			declare @sOldAgentRid BIGINT,
					@sAgentCodeIn VARCHAR(20),
					@sContentNew NVARCHAR(1000),
					@sUpdDt DATETIME2(7),
					@sLogRtnCode NVARCHAR(1000),
					@sLogErrMsg NVARCHAR(1000)
			SET @sContentNew = 'pCompNo:' + fns.ToString(@pCompNo) + ','  + 
												'pYearMth:' + fns.ToString(@pYearMth) + ','  + 
												'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn)  + ',' +
												'pLineGrp:' + fns.ToString(@pLineGrp) + ','  + 
												'pTranType: ' + fns.ToString(@pTranType) + ',' +
												'pIsSummary:' + fns.ToString (@pIsSummary)  + ',' +								
												'pCreateRec:' + fns.ToString(@pCreateRec) + ',' +
												'pTryRunMode:' + fns.ToString(@pTryRunMode) + ',' +
												'pLocationGrp:' + fns.ToString(@pLocationGrp) + ',' +
												'pUpdBy:' + fns.ToString(@pUpdBy)
			SET @sUpdDt = GETDATE()
			IF (@pAgentCodeIn != '') BEGIN
				Select @sOldAgentRid = RowId From mAgent Where wAgentCodeIn=@pAgentCodeIn
			END
			--
			IF @sTryRunDeveloperTestMode='N' BEGIN
				BEGIN TRY
					exec spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'spa.SetMthEndInfo', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
													@sLogRtnCode output, @sLogErrMsg output
				END TRY
				BEGIN CATCH
				END CATCH
			END


			IF @sTryRunDeveloperTestMode = 'Y'
			BEGIN 
				Print '13-END-BeforeCommit'
				Print convert(varchar(30), getdate(),121);
			END
			-------------------------------------------------------------------------------------	
			-- Commit
			set @pRtnCode = 0
			set @pErrMessage = 'OK'
			IF (@sBeginTranCount = 0) 
				COMMIT;
				--ROLLBACK

		END TRY
		BEGIN CATCH
			DECLARE @error int, @message nvarchar(4000), @xstate int;
			SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
--select 6, @error, @message    

			IF @xstate = -1 BEGIN
				IF @sBeginTranCount = 0
					ROLLBACK;
				ELSE
					RAISERROR (@message, 11, 1)
			END

			IF @xstate = 1 AND @sBeginTranCount = 0 BEGIN
				ROLLBACK
			END

			set @pRtnCode = 1
			set @pErrMessage = @message

			print @message
			IF @sTryRunDeveloperTestMode = 'Y'
			BEGIN 
				print @message
			END
			
			GOTO SPReturn;
		END CATCH						
	END

	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print '13-END'
		Print convert(varchar(30), getdate(),121);
	END
	/** End of Create Record to DB *************************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 14  -> Display Process Result
	****************************************************/
	IF (@pTryRunMode = '0') BEGIN
		IF (@pTranType = 'H' And @pIsSummary='Y')
		BEGIN
			Select '' as wCompCName, m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
					'' as wDnAgentCode, '' as wDnAgentCName, '' as wDnAgentCode_Display, '' as wDnAgentCName, 0 as wCompNo, e.wAgentCodeIn, '' as wDnAgentCodeIn, 
					MAX(e.wCurrCode) as wCurrCode, MAX(e.wCurrCodeLocal) as wCurrCodeLocal, 
					MAX(e.wFxRateCurrToLocal) AS wFxRateCurrToLocal, MAX(e.wFxRateDivideCurrToLocal) AS wFxRateDivideCurrToLocal,  
					SUM(e.wC_RollOrg) as wC_RollOrg, SUM(e.wC_Roll) as wC_Roll, SUM(e.wC_Comm) as wC_Comm , SUM(e.wC_Drink) as wC_Drink , 
					SUM(e.wS_RollOrg) as wS_RollOrg, SUM(e.wS_Roll) as wS_Roll, SUM(e.wS_Comm) as wS_Comm , SUM(e.wS_Drink) as wS_Drink , 
					SUM(e.wI_RollOrg) as wI_RollOrg, SUM(e.wI_Roll) as wI_Roll, SUM(e.wI_Comm) as wI_Comm , SUM(e.wI_Drink) as wI_Drink , 
					SUM(e.wCI_RollOrg) as wCI_RollOrg, SUM(e.wCI_Roll) as wCI_Roll, SUM(e.wCI_Comm) as wCI_Comm , SUM(e.wCI_Drink) as wCI_Drink , 
					SUM(e.wMI_RollOrg) as wMI_RollOrg, SUM(e.wMI_Roll) as wMI_Roll, SUM(e.wMI_Comm) as wMI_Comm , SUM(e.wMI_Drink) as wMI_Drink , 
					SUM(e.wBFDrink) as wBFDrink, SUM(e.wBFExp) as wBFExp , SUM(e.wBFExpDeduct) as wBFExpDeduct, SUM(e.wPenaltyDeduct) as wPenaltyDeduct,	
					SUM(e.wPenalty) as wPenalty, SUM(e.wBFPenalty) as wBFPenalty, SUM(e.wCurTotComm) as wCurTotComm , 
					SUM(e.wCurTotDrink) as wCurTotDrink , SUM(e.wCurTotExp_Org) as wCurTotExp_Org, SUM(e.wCurTotExp) as wCurTotExp, SUM(e.wCurTotExp_CardOrg) as wCurTotExp_CardOrg,
					SUM(e.wCurTotExp_Card) as wCurTotExp_Card, MAX(e.wCurTotExpFxRate) as wCurTotExpFxRate, 
					SUM(e.wCurTotDrinkRemain_Share) as wCurTotDrinkRemain_Share, SUM(e.wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain_NonShare, 
					SUM(e.wDrinkRemain) as wDrinkRemain, SUM(e.wDrinkToNextMonth) as wDrinkToNextMonth , SUM(e.wDrinkToCash) as wDrinkToCash, 
					SUM(e.wExpRemain) as wExpRemain, SUM(e.wExpRemainFinal_Normal) as wExpRemainFinal_Normal, SUM(e.wExpRemainFinal_Card) as wExpRemainFinal_Card, SUM(e.wCommission) as wCommission , 
					SUM(wCommissionCutoff) as wCommissionCutOff, MAX(e.wDrinkToCashRate) as wDrinkToCashRate, c.wLocationGrp as wLocationGrp, 
					SUM(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD, SUM(e.wGlobalPointUse_InHKD) as wGlobalPointUse_InHKD, SUM(e.wGlobalPointUse_InForeignCurr) as wGlobalPointUse_InForeignCurr, 
					MAX(e.wGlobalPointFxRateToLocal) as wGlobalPointFxRateToLocal, 
					MAX(e.wFxRateCurrToHKD) as wFxRateCurrToHKD, MAX(e.wFxRateDivideCurrToHKD) as wFxRateDivideCurrToHKD, MAX(e.wCommissionCutoffHKD) as wCommissionCutoffHKD,
					'H' as wTranType,MAX(e.wShowType) AS wShowType,MAX(e.wPlayType) AS wPlayType,MAX(e.wChipCode) AS wChipCode,MAX(e.wCustType) AS wCustType
			from #sLocCompList c
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn
			Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
			Where c.wStatus ='A' and e.wTranType = 'H'
				And m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList)			
			Group by m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, e.wAgentCodeIn,c.wLocationGrp
				Having (SUM(e.wC_Roll)<>0 Or SUM(e.wS_Roll)<>0 or SUM(e.wI_Roll)<>0 or SUM(e.wCI_Roll)<>0 or SUM(e.wMI_Roll)<>0 or 
						SUM(e.wBFDrink)<>0 Or
						SUM(e.wCurTotComm)<>0 or SUM(e.wCurTotDrink)<>0 or SUM(e.wBFExpDeduct)<>0 or 
						SUM(e.wPenaltyDeduct)<>0 or SUM(e.wCurTotDrinkRemain_Share+e.wCurTotDrinkRemain_NonShare)<>0 or
						SUM(wCommissionCutoff)<>0)
			Order by m.wSort1, m.wSort2, m.wSort3
		END
		ELSE
		BEGIN
			Select c.wCName as wCompCName, 
					m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
					m1.wAgentCode as wDnAgentCode, m1.wAgentCode_Display as wDnAgentCode_Display, m1.wCName as wDnAgentCName, 
					e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
					e.wC_RollOrg, e.wC_Roll, e.wC_Comm , e.wC_Drink,
					e.wS_RollOrg, e.wS_Roll, e.wS_Comm , e.wS_Drink, 
					e.wI_RollOrg, e.wI_Roll, e.wI_Comm , e.wI_Drink , 
					e.wCI_RollOrg, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, 
					e.wMI_RollOrg, e.wMI_Roll, e.wMI_Comm, e.wMI_Drink, 
					e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
					e.wCurTotComm , e.wCurTotDrink , e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate,
					e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth , 
					e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission , wCommissionCutoff, 
					e.wDrinkToCashRate, c.wLocationGrp as wLocationGrp, 
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal,
					e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
					isnull(e.wTranType, 'H') as wTranType,e.wShowType,e.wPlayType,e.wChipCode,e.wCustType
			from #sLocCompList c
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn
			Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
			Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
			Where c.wStatus ='A' and (@pTranType = '' Or e.wTranType = @pTranType)
				And m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList)
				--And m.wAgentCodeIn='2100012549'
			Order by e.wTranType desc, e.wBonusType, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, c.wDrinkGrp, c.wSortSeq 
		END
	END
	ELSE BEGIN
		Select top 1 '' as wCompCName, m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
					'' as wDnAgentCode, '' as wDnAgentCName, '' as wDnAgentCode_Display, '' as wDnAgentCName, 0 as wCompNo, e.wAgentCodeIn, '' as wDnAgentCodeIn, 
					MAX(e.wCurrCode) as wCurrCode, MAX(e.wCurrCodeLocal) as wCurrCodeLocal, 
					MAX(e.wFxRateCurrToLocal) AS wFxRateCurrToLocal, MAX(e.wFxRateDivideCurrToLocal) AS wFxRateDivideCurrToLocal,  					
					SUM(e.wC_RollOrg) as wC_RollOrg, SUM(e.wC_Roll) as wC_Roll, SUM(e.wC_Comm) as wC_Comm, SUM(e.wC_Drink) as wC_Drink, 
					SUM(e.wS_RollOrg) as wS_RollOrg, SUM(e.wS_Roll) as wS_Roll, SUM(e.wS_Comm) as wS_Comm, SUM(e.wS_Drink) as wS_Drink, 
					SUM(e.wI_RollOrg) as wI_RollOrg, SUM(e.wI_Roll) as wI_Roll, SUM(e.wI_Comm) as wI_Comm, SUM(e.wI_Drink) as wI_Drink, 
					SUM(e.wCI_RollOrg) as wCI_RollOrg, SUM(e.wCI_Roll) as wCI_Roll, SUM(e.wCI_Comm) as wCI_Comm, SUM(e.wCI_Drink) as wCI_Drink, 
					SUM(e.wMI_RollOrg) as wMI_RollOrg, SUM(e.wMI_Roll) as wMI_Roll, SUM(e.wMI_Comm) as wMI_Comm, SUM(e.wMI_Drink) as wMI_Drink, 
					SUM(e.wBFDrink) as wBFDrink, SUM(e.wBFExp) as wBFExp , SUM(e.wBFExpDeduct) as wBFExpDeduct, SUM(e.wPenaltyDeduct) as wPenaltyDeduct,	
					SUM(e.wPenalty) as wPenalty, SUM(e.wBFPenalty) as wBFPenalty, SUM(e.wCurTotComm) as wCurTotComm , 
					SUM(e.wCurTotDrink) as wCurTotDrink, SUM(e.wCurTotExp_Org) as wCurTotExp_Org , SUM(e.wCurTotExp) as wCurTotExp, SUM(e.wCurTotExp_CardOrg) as wCurTotExp_CardOrg,
					SUM(e.wCurTotExp_Card) as wCurTotExp_Card, MAX(e.wCurTotExpFxRate) as wCurTotExpFxRate,
					SUM(e.wCurTotDrinkRemain_Share) as wCurTotDrinkRemain_Share, SUM(e.wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain_NonShare, 
					SUM(e.wDrinkRemain) as wDrinkRemain, SUM(e.wDrinkToNextMonth) as wDrinkToNextMonth , SUM(e.wDrinkToCash) as wDrinkToCash, 
					SUM(e.wExpRemain) as wExpRemain, SUM(e.wExpRemainFinal_Normal) as wExpRemainFinal_Normal, SUM(e.wExpRemainFinal_Card) as wExpRemainFinal_Card , SUM(e.wCommission) as wCommission , 
					SUM(wCommissionCutoff) as wCommissionCutOff, MAX(e.wDrinkToCashRate) as wDrinkToCashRate, @pLocationGrp as wLocationGrp,
					SUM(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD, SUM(e.wGlobalPointUse_InHKD) as wGlobalPointUse_InHKD, SUM(e.wGlobalPointUse_InForeignCurr) as wGlobalPointUse_InForeignCurr, 
					MAX(e.wGlobalPointFxRateToLocal) as wGlobalPointFxRateToLocal, 
					MAX(e.wFxRateCurrToHKD) as wFxRateCurrToHKD, MAX(e.wFxRateDivideCurrToHKD) as wFxRateDivideCurrToHKD, MAX(e.wCommissionCutoffHKD) as wCommissionCutoffHKD,
					'H' as wTranType,MAX(e.wShowType) AS wShowType,MAX(e.wPlayType) AS wPlayType,MAX(e.wChipCode) AS wChipCode,MAX(e.wCustType) AS wCustType
			from #sLocCompList c
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn
			Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
			Where c.wStatus ='A' and e.wTranType = 'H'
				And (m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList) OR @pAgentCodeIn <> '')			
			Group by m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, e.wAgentCodeIn
				Having (SUM(e.wC_Roll)<>0 Or SUM(e.wS_Roll)<>0 or SUM(e.wI_Roll)<>0 or SUM(e.wCI_Roll)<>0 or SUM(e.wMI_Roll)<>0 or
						SUM(e.wBFDrink)<>0 Or
						SUM(e.wCurTotComm)<>0 or SUM(e.wCurTotDrink)<>0 or SUM(e.wBFExpDeduct)<>0 or 
						SUM(e.wPenaltyDeduct)<>0 or SUM(e.wCurTotDrinkRemain_Share+e.wCurTotDrinkRemain_NonShare)<>0 or
						SUM(wCommissionCutoff)<>0)
			Order by m.wSort1, m.wSort2, m.wSort3
	END

	--SELECT * FROM #sCommListDtl
	--SELECT * FROM #sCommList
	----
	set @pRtnCode = 0
	set @pErrMessage = 'OK'

	--------------------------------------------------------------------------------------
SPReturn:
	/** End of Display Process Result *************************/
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'ALL-END'
		Print convert(varchar(30), getdate(),121);
	END

	--- Update Service Log when finish
	--/*
	--IF @pCreateRec = 'Y' BEGIN
	--SELECT @sCurDateTime
	IF (@pCreateRec = 'Y' AND @sServiceLogCnt = 0)
	BEGIN 
		IF (@pRtnCode != 0)
		BEGIN
			  -- Write Log
  			EXEC spa.WriteErrorLog 95, 95, 'spa.SetMthEndInfo', @pErrMessage, 0,''
		END 

		UPDATE esl
		SET esl.wEndDateTime = (CASE WHEN @pRtnCode != '0' THEN '1900/01/01' ELSE GETDATE() END)
		FROM dbo.eServiceLog esl
		WHERE esl.wProcessName = 'spa.SetMthEndInfo'
			AND esl.wAgentCodeIn = @pAgentCodeIn
			AND esl.wLocationGrp = @pLocationGrp
			AND esl.wYearMth = @pYearMth
			AND esl.wTryRun = @pTryRunMode
			AND esl.wLineGrp = @pLineGrp
			AND esl.wEndDateTime IS NULL
	END 
	--END 
	--*/

	--Select @pRtnCode, @pErrMessage	--- for sp test

	IF OBJECT_ID('tempdb..#sAllCompAgent') IS NOT NULL
		DROP TABLE #sAllCompAgent
	IF OBJECT_ID('tempdb..#sAgentUnShowList') IS NOT NULL
		DROP TABLE #sAgentUnShowList
	IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
		DROP TABLE #sRateList
	IF OBJECT_ID('tempdb..#sIOUBonus') IS NOT NULL
		DROP TABLE #sIOUBonus
	IF OBJECT_ID('tempdb..#sRollList_bonus') IS NOT NULL
		DROP TABLE #sRollList_bonus
	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList
	IF OBJECT_ID('tempdb..#sCommList') IS NOT NULL
		DROP TABLE #sCommList
	IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
		DROP TABLE #sCommListDtl
	IF OBJECT_ID('tempdb..#sPenaltyList') IS NOT NULL
		DROP TABLE #sPenaltyList
	IF OBJECT_ID('tempdb..#sExpSummaryList') IS NOT NULL
		DROP TABLE #sExpSummaryList
	IF OBJECT_ID('tempdb..#sPointSummaryList') IS NOT NULL
		DROP TABLE #sPointSummaryList
	IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL
		DROP TABLE #sBFDrinkList
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sSettleSet') IS NOT NULL
		DROP TABLE #sSettleSet
	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst
	IF OBJECT_ID('tempdb..#sMthEndLst_Bonus') IS NOT NULL
		DROP TABLE #sMthEndLst_Bonus
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList
	IF OBJECT_ID('tempdb..#sDrinkCompareList') IS NOT NULL
		DROP TABLE #sDrinkCompareList
	--IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
	--	DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sSpecialSetting') IS NOT NULL
		DROP TABLE #sSpecialSetting
	IF OBJECT_ID('tempdb..#sAgentSettleAtMacauList') IS NOT NULL
		DROP TABLE #sAgentSettleAtMacauList
	IF OBJECT_ID('tempdb..#sRollCommissionDtlSum') IS NOT NULL
		DROP TABLE #sRollCommissionDtlSum
	IF OBJECT_ID('tempdb..#sRollExpenseSum') IS NOT NULL
		DROP TABLE #sRollExpenseSum
	IF OBJECT_ID('tempdb..#sCompCurrCode') IS NOT NULL
		DROP TABLE #sCompCurrCode
	IF OBJECT_ID('tempdb..#sLocationGrpPriorityList') IS NOT NULL
		DROP TABLE #sLocationGrpPriorityList
	IF OBJECT_ID('tempdb..#sSettleCurrPriorityList') IS NOT NULL
		DROP TABLE #sSettleCurrPriorityList
	IF OBJECT_ID('tempdb..#sPoint_CardExpCompareList') IS NOT NULL
		DROP TABLE #sPoint_CardExpCompareList
	IF OBJECT_ID('tempdb..#sSettleTranBPointPay_TryRun_RowIDList') IS NOT NULL
		DROP TABLE #sSettleTranBPointPay_TryRun_RowIDList
	IF OBJECT_ID('tempdb..#sSettleTranPointSum_TryRun_RowIDList') IS NOT NULL
		DROP TABLE #sSettleTranPointSum_TryRun_RowIDList
	IF OBJECT_ID('tempdb..#sSettleTranDtlSum_TryRun_RowIDList') IS NOT NULL
		DROP TABLE #sSettleTranDtlSum_TryRun_RowIDList
	IF OBJECT_ID('tempdb..#sSettleTranDtl_TryRun_RowIDList') IS NOT NULL
		DROP TABLE #sSettleTranDtl_TryRun_RowIDList
	IF OBJECT_ID('tempdb..#sSettleTran_TryRun_RowIDList') IS NOT NULL
		DROP TABLE #sSettleTran_TryRun_RowIDList
	IF OBJECT_ID('tempdb..#sOrgNeedGenAgentList') IS NOT NULL
		DROP TABLE #sOrgNeedGenAgentList
	IF OBJECT_ID('tempdb..#sNeedGenAgentList') IS NOT NULL
		DROP TABLE #sNeedGenAgentList
	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
	IF OBJECT_ID('tempdb..#sSettleTranDtl_TryRun') IS NOT NULL
		DROP TABLE #sSettleTranDtl_TryRun
	IF OBJECT_ID('tempdb..#sAgentSettleLevelList') IS NOT NULL
		DROP TABLE #sAgentSettleLevelList
	IF OBJECT_ID('tempdb..#sDeduct_ExpCompareList') IS NOT NULL
		DROP TABLE #sDeduct_ExpCompareList
	IF OBJECT_ID('tempdb..#sExcludeRollingCurr') IS NOT NULL
		DROP TABLE #sExcludeRollingCurr		
	IF OBJECT_ID('tempdb..#sLoopPointComm') IS NOT NULL
		DROP TABLE #sLoopPointComm		
	IF OBJECT_ID('tempdb..#sLoopExpDtl') IS NOT NULL
		DROP TABLE #sLoopExpDtl
	IF OBJECT_ID('tempdb..#sGuidAgent') IS NOT NULL
		DROP TABLE #sGuidAgent		
	IF OBJECT_ID('tempdb..#sCompExcludeDrinkToCash') IS NOT NULL
		DROP TABLE #sCompExcludeDrinkToCash		
	IF OBJECT_ID('tempdb..#sMthEnd_BPlayList') IS NOT NULL
		DROP TABLE #sMthEnd_BPlayList		
	IF OBJECT_ID('tempdb..#sExcludeAgentLst') IS NOT NULL
		DROP TABLE #sExcludeAgentLst		
				
END
SET ANSI_NULLS ON



/*

--select * from eSettleTran_TryRun where wyearmth='201405' and wAgentCodeIn='1000010180' and wLocationGrp='mac01'
--select * from eSettleTranDtl_TryRun where wyearmth='201405' and wAgentCodeIn='1000010180' and wLocationGrp='mac01'
--select * from eSettleTran where wyearmth='201405' 
--select * from magent where wagentcodein='2100011064'

 exec dbo.spqGetMthEndInfo_New 10, '201405', '', '', '', 'Y', 'Y', 1, 'mac01', 0, 0, null, 1000000000, 0, ''

 -- select * from eBonusPoints order by wCurDateTime desc
 -- select * from msystable where witemcode like '%mth%'

 		--exec util.spzDelMthEndInfo null, null, 10, '201405', '', '', 'mac01', 'N'

		--select wLocationGrp, wSettleLineGrp, max(wyearmth) from eSettleTran group by wLocationGrp, wSettleLineGrp
 -- select * from esettletran where wLocationGrp='mac01' and wSettleLineGrp='' and wYearMth='201405' and wStatus='C'
 -- delete  from esettletran where wLocationGrp='mac01' and wSettleLineGrp='' and wYearMth='201405' and wStatus='C'

 -- select * from mcompany
*/
GO
