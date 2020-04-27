SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetMthEndInfo_201509Ver]
(
	/*
		exec dbo.spqGetCommRate 0, '201208', '1000010180', '', 'Y', 0, ''
		exec dbo.spqGetMthEndInfo 10, '201404', '', '', '', 'N', 'N', 0, 'mac01', null, null, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '20141
		exec dbo.spqGetMthEndInfo 10, '201506', '', '', '', 'N', 'Y', 0, 'all', 1, 0, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '201506', '', '', '', 'N', 'Y', 1, 'all', 1, 0, null, 1000000000, 0, ''

		exec dbo.spqGetMthEndInfo 10, '201507', '', '', '', 'N', 'Y', 0, 'all', 0, 0, null, 1000000000, 0, ''

		exec test.spqGetMthEndInfo_Thomas 31, '201507', '7000029954', '', '', 'N', 'Y', 1, 'aust01', 0, 0, null, 1000000000, 0, ''
		
		exec test.spqGetMthEndInfo_Thomas 33, '201508', '8500020186', '', '', 'N', 'Y', 1, 'philip02', 0, 0, null, 1000000000, 0, ''
		
		exec test.spqGetMthEndInfo_Thomas 24, '201505', '', 'Q', '', 'N', 'Y', 1, 'mac01', 0, 0, null, 1000000000, 0, ''

		exec dbo.spqGetMthEndInfo 10, '201410', '1000010180', '', 'H', 'N', 'N', 1, 'mac01', 0, 0, null, 1000000000, 0, ''


		exec dbo.spqGetMthEndInfo 19, '201406', '', '', 'H', 'Y', 'N', 1, 'aust01', 1,0, null, 1000000000, 0, ''


		exec dbo.spqGetMthEndInfo 10, '201410', '1000010180', '', 'H', 'N', 'N', 1, 'aust01', 0, 0, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '201410', '1000010180', '', 'H', 'N', 'N', 1, '', 0, 0, null, 1000000000, 0, ''
	*/
	/* @pTryRunMode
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
		Current MonthEnd gei Location:
		mac01
		aust01
		philip01 (only PHP Rolling)
		-----------------------------------------
		Card Expense Compare Rule:
			*** total 積分= 前累積分+Free Expense+當月積分+匯入澳門積分			
			if total 積分 < bf card expense, then (total drink * 0.8)
			if total 積分 >= bf card expense, then (card expense / 0.8)
		Other Remark:
			-- 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
			-- 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
			-- 扣佣金Priority: 1 Commission (Other than @sLocationCurrCode) > 2 Commission (Is @sLocationCurrCode) > 3 commission (using DailyRate and 出糧 at Macau)
		-----------------------------------------
		deduct flow:
		step 01  -> 積分表- Get All Points (贈送積分, Free Expense, 前累積分, 當月積分, Import 馬尼拉,澳門積分[for oversea])
					** 扣積分Priority: 贈送積分> Free Expense> 前累積分> 當月積分> Import 馬尼拉,澳門積分
					** 扣消費Priority: 負積分> 前欠消費> 前欠卡消費> 本月消費> 本月卡消費
					** 贈送積分在海外1對1扣, Import 馬尼拉,澳門積分在海外8拆使用
		-------
		step 02  -> Add Record which have (BF Drink, Current Exp, Bonus Points) but no Rolling
					Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
				    Update 'Allow to Use' base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) For Card Expense
		-------
		step 03  -> negative Card Expense Deduct positive card Expense
		step 04  -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
		-------
		step 05  -> Update DeductPriority of Negative Drink base on compare of 積分表 [exclude 贈送積分] - Current Negative Drink
				 -> 贈送積分 - Current Negative Drink (base on wDeductPriority)
				 -> 積分表 [exclude 贈送積分] - Current Negative Drink (can use all type of points)
		-------
		step 05A -> Update DeductPriority of BF expense base on compare of 積分表 [exclude 贈送積分] - BF expense
				 -> 贈送積分 - BF expense (base on wDeductPriority)
				 -> 積分表 [exclude 贈送積分] - BF expense (DrinkGroup must be zero)
		-------
		step 05B -> Create DrinkCompare List base on BF Card Expense Compare Rule (must have share drink or BFCardExp)
				 -> 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List)
		-------
		step 05C -> Update DeductPriority of Current expense base on compare of 積分表 [exclude 贈送積分] - Current expense
				 -> 贈送積分 - Current expense (base on wDeductPriority)
				 -> 積分表 [exclude 贈送積分] - Current expense (DrinkGroup must be zero)
		-------
		step 05D -> Create DrinkCompare List base on Current Card Expense Compare Rule (must have share drink or CardExp)
				 -> 積分表(共用)- Current Card expense (Apply Point or Expense deduct base on Deduct List)
		-------
		step 05E -> 積分表(共用)- Current expense (不共用消費)  [永利用大左, 永利積分唔夠扣, 而通用積分有淨, 就可以用通用積分黎扣永利消費, 單向)
		------- 	
		
		step 06   -> Use Global Point to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty 用 日RATE 化做 HKD再　日Rate　化做當地貨幣
		step 07  -> Update Expense Remain And Negative Drink Remain	(未扣佣金前)	

		step 07a  -> Use Commission to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty
		step 07b  -> Use Gobal Commission to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty 
		跟Commition Rate 化做 HKD再　日Rate　化做當地貨幣 消費化做當地貨幣時做月Rate
		step 08  -> Update Expense Remain And Negative Drink Remain	(未扣佣金後)	
		step 09  -> Check BF remain, Current Drink Remain (Expire)
				    remain drink which is expire at current period will Change Drink to Cash
		step 10  -> BF Drink (Expire), 共用 Cur Drink (Expire) Change to DrinkToCash And Deduct Remain IOU Penalty after Commission Deduct
				 -> can only use DrinkGrp=0 gei DrinkToCash (wDrinkShareToCash)
		-------
		step 11  -> Create MthEndLst, MthEndLst_Bonus
				 -> update BF drink, BF Remain to Next Month, BF Drink to Cash, Drink Remain, Global Point, Free Drink, DrinkRemain, BF Exp, BF Penalty, 
					Expense, Card Expense, Commission to MthEndLst					
		step 12 -> Create RollCommissionDtlSum
		-------
		step 13  -> Create Record to DB
		step 14  -> Display Process Result
		-------
		--Insert Into eSettleTranDtlSum ------------------
			--不包括wCommExpSettle, 要用ExpRemain 先岩, 因為wCommExpSettle 係扣左幾多Expense, 但未扣果D唔知, 同如果澳門出, DrinkToCash 同 ExpRemain 都要用日rate to HKD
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
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
-- added by clifford
	Create table #sAllCompAgent
    (	
        wRowId int identity(1,1) primary key,
        wCompNo int,        
        wAgentCodeIn varchar(14) ,
        UNIQUE Clustered (wCompNo,wAgentCodeIn)
    )
--    	
	Create table #sAgentUnShowList
    (	
        wAgentCodeIn varchar(14) 
    );

    Create table #sRateList
    (
		wRowId int identity(1,1) primary key,
		wCompNo int,
    	wRollTypeCode varchar(10) ,
		wPlayType varchar (10) ,
		wChipCode varchar (10) ,
		wCurrCode varchar (3) ,
		wAgentCodeIn varchar(14) ,
		wLvlAgentCodeIn varchar(14) ,
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wType varchar(1)  default '',  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );
    
    Create table #sIOUBonus
    (	            
		wRid bigint not null,
        wRollTranNo varchar(10) , 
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
        wRollTranNo varchar(10) ,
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
		wShowType varchar(3)
    );   
    
    Create table #sCommList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL primary key,
		wCompNo int,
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
		wAllowToUse varchar(1) ,
		wSettleCurrCode varchar(3)  default '', 
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),		
		wShowType varchar(3),
		wCommDeductPriority smallint null,
		wDrinkDeductPriority smallint null	,
		wLocationGrp VARCHAR(15),
		wFxRateType CHAR(1)		
    	UNIQUE Clustered (wAgentCodeIn, wDrinkGrp, wRID,wLocationGrp)
    );
	CREATE NONCLUSTERED INDEX IDX_COMMLIST2 ON #sCommList (wRID)

    Create table #sCommListDtl
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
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
		wCommDeductPriority smallint null,
		wIsLocalCapital char(1),		-- for oversea
		wShowType varchar(3),
    );  

    Create table #sPenaltyList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPenaltyRID bigint,
		wYearMth varchar(6) ,
		wCompNo int,       
        wAgentCodeIn varchar(14) ,
		wCurrCode varchar(3) ,
		wCurrCodeLocal varchar(3)  default '',   
		wFxRateCurrToLocal NUMERIC(12,6) default 0,
		wFxRateDivideCurrToLocal NUMERIC(12,6) default 0,
		wFxRateCurrToHKD NUMERIC(12,6) default 0,
		wPenaltyOrg NUMERIC(18,4) default 0,
        wPenalty NUMERIC(18,4) default 0,
        wPenaltySettle NUMERIC(18,4) default 0,
        wSettleRID bigint,
		wMType varchar(10),
		wDeductSeq int
    );    

	Create table #sExpSummaryList
    (
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType char(20),		-- BF_EXP, CUR_EXP
		wRecordRID bigint null,
		wCompNo int null,      
        wAgentCodeIn varchar(14) ,  
		wAgentCode nvarchar(20) ,
		wCurrCode varchar(3) ,
		wFxRate NUMERIC(12,6) default 0,       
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
        wFreeExp varchar(1) ,
		wFxRateRMB NUMERIC(12,6) default 0,
		wFxRateHKD NUMERIC(12,6) default 0,
		wSettleCurrCode varchar(3) ,
		wSettleRID bigint,
		wDeductPriority smallint NULL,
		wLocationGrp VARCHAR(15)

		UNIQUE Clustered (wType, wAgentCodeIn, wRID)	
    );

	Create table #sPointSummaryList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType char(20),		-- BONUS_POINT, FREE_POINT, BF_POINT, CURRENT_POINT, IMPORT_POINT
		wRecordRID bigint null,
		wCompNo int null,      
        wAgentCodeIn varchar(14) ,  
		wCurrCode nvarchar(5) ,
		wFxRate NUMERIC(12,6) default 0,       
        wExpirePeriod varchar(6),
		wDrinkGlobal_Org NUMERIC(18,4) default 0,
		wDrinkShare_Org NUMERIC(18,4) default 0,
        wDrinkNonShare_Org NUMERIC(18,4) default 0,
		-----
		wDrinkGlobal NUMERIC(18,4) default 0,
        wDrinkShare NUMERIC(18,4) default 0,
        wDrinkNonShare NUMERIC(18,4) default 0,
		wDrinkGlobalSettle NUMERIC(18,4) default 0,
        wDrinkShareSettle NUMERIC(18,4) default 0,
        wDrinkNonShareSettle NUMERIC(18,4) default 0,
		-----
        wDrinkShareToCash NUMERIC(18,4) default 0,
        wDrinkShareToCashSettle NUMERIC(18,4) default 0,
		wDrinkNonShareToCash NUMERIC(18,4) default 0,		
		wDrinkToCashRate NUMERIC(18,4) default 0,
        wDrinkGrp INT  null,
        wSettleRID bigint,
		wAllowToUse varchar(1) , 		
		wDrinkCurr varchar(3) ,
		wGlobalUse smallint,
		wPointFxRate NUMERIC(12,6) default 0,		
		wDeductRatio NUMERIC(18,4) default 0,		--- 1.25 Ratio			
		wLocationGrp VARCHAR(15),
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)	
    );    
	CREATE NONCLUSTERED INDEX IDX_POINTSUM2 ON #sPointSummaryList (wType, wRecordRID)

    Create table #sBFDrinkList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wType char(20),
		wBFDrinkRID bigint,
		wCompNo int,      
        wAgentCodeIn varchar(14) ,  
		wCurrCode varchar(3) ,
		wFxRate NUMERIC(12,6) default 0,       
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
		wAllowToUse varchar(1) , 		
		wDrinkCurr varchar(3) ,
		wGlobalUse smallint,
		wPointFxRate NUMERIC(12,6) default 0,		
		wDeductRatio NUMERIC(18,4) default 0,		--- 1.25 Ratio		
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

    Create table #sSettleSet
    (
		wCompNo int,
        wAgentCodeIn varchar(14) ,
        wDrinkPeriod int,
        wDrinkStatus varchar(5) 
		unique clustered (wCompNo, wAgentCodeIn)
    );

    Create table #sMthEndLst
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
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
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	    	
		wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
		wI_RollOrg NUMERIC(22,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
		wCI_RollOrg NUMERIC(22,4) default 0,
		wCI_Roll NUMERIC(22,4) default 0,   
    	wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,   	    	 	
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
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
    	wDrinkNonShareExpirePeriod varchar(6) ,
		wDrinkToCash NUMERIC(18,4) default 0,
		wDrinkToCashSettle NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0, -- Total ExpRemain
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
		wCommissionHKD NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4),
    	wBonusType varchar(10)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5)  default '',  -- KEEP
    	wRollTranNo varchar(14)  default '', 
		wShowType VARCHAR(3),		
		wTranType varchar(3)  --H: header, --D: Detail,		
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
    );	  

	Create table #sMthEndLst_Bonus
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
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
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_RollOrg NUMERIC(22,4) default 0, 
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	wI_RollOrg NUMERIC(22,4) default 0, 
		wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,    	
		wCI_RollOrg NUMERIC(22,4) default 0, 
		wCI_Roll NUMERIC(22,4) default 0,    
		wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,    		
    	wCI_Comm NUMERIC(18,4) default 0,
    	wCI_Drink NUMERIC(18,4) default 0,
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
		wExpRemain NUMERIC(18,4) default 0,
		wExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wExpRemainFinal_Card NUMERIC(18,4) default 0, 
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,	
		wFxRateCurrToHKD NUMERIC(12,6),
		wFxRateDivideCurrToHKD NUMERIC(12,6),
		wCommissionCutoffHKD NUMERIC(18,4),
    	wBonusType varchar(10)  default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5)  default '',  -- KEEP
    	wRollTranNo varchar(14)  default '',    	
		wTranType varchar(3)  --H: header, --D: Detail,
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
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
		wSettleTranNo VARCHAR(15),
		wSettleCageCodeIn varchar(14) ,
		wMainCompNo_Share int,
		wMainCompNo_NonShare int,
		wLastCompNo_Share int,
		wLastCompNo_NonShare INT,
		wLocationGrp VARCHAR(15)
    ); 

    Create table #sShareList
    (	
		wAgentCodeIn varchar(14)  primary key
    ); 

    Create table #sDrinkCompareList
    (	
		wLocationGrp VARCHAR(15),
		wAgentCodeIn varchar(14) ,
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
		--wFxRate NUMERIC(18,4) default 0,
		--wFxRateDivide numeric(18,4) default 0,
		--wFxRateDaily NUMERIC(18,4) default 0,
		--wFxRateDivideDaily numeric(18,4) default 0,
		--wToCurr nvarchar(10) 		
  --  );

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

	--Create table #sExcludeRollingCurr
 --   (	
 --       wCurrCode nvarchar(10) 
 --   );

 Create table #sExcludeRollingCurr
    (	
		wCompNo INT,
        wCurrCode VARCHAR(3) 
    );


	Create table #sRollCommissionDtlSum
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wTranType varchar(10) ,
        wAgentCodeIn varchar(18) ,
		wSettleCompNo int,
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
		wFxRateType CHAR(1)
		unique clustered (wAgentCodeIn, wCommDeductPriority, wRID)
    );
	
	Create table #sRollCommissionDiffDtlSum
    (	
		RowID bigint,
		wSettleTranNo VARCHAR(15),
        wAgentCodeIn varchar(18) ,
		wTranType varchar(10) ,
		wSettleCompNo int,
		wRollType VARCHAR(5) ,
		wPlayType VARCHAR(10) ,
		wChipCode VARCHAR(10) ,
		wCurrCode VARCHAR(10) ,
		wShowType varchar(3),
		wRolling NUMERIC(18,4),
		wComm NUMERIC(18,4) default 0,
		wPoint NUMERIC(18,4) default 0,
		wSettleCurrCode VARCHAR(10) ,
		wFxRate NUMERIC(12,6) default 1,
		wCustType char(1),
		wRemark NVARCHAR(100) ,
		wRelateSettleTranNo VARCHAR(15),
		wGuid varchar(19),
		wFxRateType CHAR(1),
		wMthComm NUMERIC(18,4) default 0
		unique clustered (wAgentCodeIn, RowID)
    );
	

	Create table #sGlobalPointLocationGrpList
    (	
		wLocationGrp	VARCHAR(15) 
    );

	Create table #sCompCurrCode
    (	
		wCompNo int,
		wCurrCode varchar(3)
    );

	CREATE TABLE #sLoopAgent
	(
		wRowID BIGINT,
		wRID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wDrinkGrp INT,
		wExpShare NUMERIC(18,4),
		wNonExpShare NUMERIC(18,4),
		wDrinkGlobal NUMERIC(18,4),
		wDrinkDeduct	NUMERIC(18,4),
		wCardExpDeduct NUMERIC(18,4),
		wComm NUMERIC(18,4),
		wPenaltyDeductLimitOn CHAR(1)

	);

	CREATE TABLE #sLoopDtl
	(
		wRowID BIGINT,
		wRID BIGINT,
		wCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wExpShare NUMERIC(18,4),
		wNonExpShare NUMERIC(18,4),
		wDrinkGrp INT,
		wExpGroup VARCHAR(10),
		wLocationGrp VARCHAR(15)
	);

	CREATE TABLE #sGuidAgent
	(
		wGuid BIGINT,
		wAgentCodeIn VARCHAR(14)
	);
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
			wCustType char(1)

		) 
	/*  for edmx generate
		Select c.wCName as wCompCName, 
				m.wAgentCode as wAgentCode, 
				m.wAgentCode_Display as wAgentCode_Display, 
				m.wCName as wAgentCName,
				m.wAgentCode as wDnAgentCode,
				m.wAgentCode_Display as wDnAgentCode_Display,
				m.wCName as wDnAgentCName,
				e.wCompNo, e.wAgentCodeIn, 
				m.wAgentCodeIn as wDnAgentCodeIn, 
				e.wCurrCode, 
				e.wCurrCode as wCurrCodeLocal, 
				convert(NUMERIC(18,4), 0) AS wFxRateCurrToLocal, 
				convert(NUMERIC(18,4), 0) AS wFxRateDivideCurrToLocal,  
				e.wC_Roll as wC_RollOrg, 
				e.wC_Roll, 
				e.wC_Comm , 
				e.wC_Drink,  
				e.wS_Roll as wS_RollOrg, 
				e.wS_Roll , 
				e.wS_Comm , 
				e.wS_Drink , 
				e.wI_Roll as wI_RollOrg, 
				e.wI_Roll, 
				e.wI_Comm , 
				e.wI_Drink, 
				e.wCI_Roll as wCI_RollOrg, 
				e.wCI_Roll , 
				e.wCI_Comm ,
				e.wCI_Drink , 
				e.wBFDrink , 
				e.wBFExp , 
				e.wBFExpDeduct, 
				e.wPenaltyDeduct,	
				e.wPenalty , 
				e.wPenalty as wBFPenalty,
    			e.wCurTotComm , 
				e.wCurTotDrink, 
				e.wCurTotExp_Org, 
				e.wCurTotExp, 
				e.wCurTotExp_CardOrg, 
				e.wCurTotExp_Card, 
				e.wCurTotExpFxRate, 
				convert(NUMERIC(18,4), 0) AS wCurTotDrinkRemain_Share, 
				convert(NUMERIC(18,4), 0) AS wCurTotDrinkRemain_NonShare, 
				e.wDrinkRemain, 
				e.wDrinkToNextMonth, 
				e.wDrinkToCash, 
				e.wExpRemain, 
				e.wExpRemainFinal_Normal, 
				e.wExpRemainFinal_Card, 
				e.wCommission , 
				e.wCommissionCutoff, 
				e.wDrinkToCashRate, 
				e.wLocationGrp, 
				e.wGlobalPoint_InHKD, 
				e.wGlobalPointUse_InHKD, 
				e.wGlobalPointUse_InForeignCurr, 
				e.wGlobalPointFxRateToLocal, 
				convert(NUMERIC(18,4), 0) as wFxRateCurrToHKD, 
				convert(NUMERIC(18,4), 0) as wFxRateDivideCurrToHKD, 
				e.wCommissionCutoffHKD,
				'H' as wTranType,
				estd.wShowType,
				estd.wPlayType,
				estd.wChipCode,
				estd.wCustType
		from mCompany c
		Left Join eSettleTran e on c.wCompNo = e.wCompNo
		Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn		
		LEFT JOIN dbo.eSettleTranDtl estd ON c.wCompNo = estd.wSettleCompNo
		Where c.wStatus ='-';
		return;
	*/
--select getdate(), 1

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
		wFxRateCurrToLocal NUMERIC(18,4) default 0,
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,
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
		wCurTotExpFxRate NUMERIC(18,4) default 0,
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
		wGlobalPointFxRateToLocal NUMERIC(18,4) default 0,
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4),
		wCommissionCutoffHKD NUMERIC(18,4),
		wTranType varchar(3), --H: header, --D: Detail
		wShowType VARCHAR(3),
		wCustType VARChar(1)
	)
	select * from @Tmp;return;
	*/
	--------------------------------------------------------------------------------------
	IF (@pLocationGrp = 'philip01')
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
	DECLARE @sGuid BIGINT = FORMAT(DATEADD(HOUR, 8, GETUTCDATE()), 'yyyyMMddHHmmssfff')
	--------------------------------------------------------------------------------------
	Declare @sTryRunDeveloperTestMode varchar(1) = 'Y'
	-- set to Y when testing the TryRun when develop (for code testing) 
	SET @sTryRunDeveloperTestMode = 'N'
	--------------------------------------------------------------------------------------
	--For Agent summary get comm drink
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


	--------------------------------------------------------------------------------------
	--- Add Service Log when start and CreateRec  = Y
	--/*	
	IF @pCreateRec = 'Y' BEGIN	
		Declare @sCurrDateTime datetime2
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
		IF (@pTryRunMode = 1) BEGIN
			Update eServiceLog Set wEndDateTime='1900/01/01' Where wEndDateTime is null -- For testing
		END
		ELSE BEGIN
			Update eServiceLog Set wEndDateTime='1900/01/01' Where wEndDateTime is null And DATEDIFF(MINUTE, wStartDateTime, GetDATE()) > 30
		END
		---
		if (Select count(*) from eServiceLog Where wProcessName = 'spqGetMthEndInfo' And wLocationGrp = @pLocationGrp And wTryRun = @pTryRunMode
					  And wLineGrp = @pLineGrp And wYearMth = @pYearMth And wEndDateTime is null) > 0 begin
			set @pRtnCode = 1
			set @pErrMessage = 'Service Already existed'
			GOTO SPReturn;
		end
		else begin		
			SET @sCurrDateTime = getdate();
			Insert into eServiceLog
					(wProcessName, wLocationGrp, wTryRun, wLineGrp, wYearMth, wStartDateTime, wEndDateTime, wUpdBy)
				Select 'spqGetMthEndInfo', @pLocationGrp, @pTryRunMode, @pLineGrp, @pYearMth, @sCurrDateTime, null, @pUpdBy
		end
	END	
    --*/

	--------------------------------------------------------------------------------------
	--SET @pCreateRec ='N'; -- for testing
    --------------------------------------------------------------------------------------		
    Declare @sYear varchar(4), @sMonth varchar(2), @sEndDateStr varchar(8), @sBase int    
	DECLARE @sNextYearMth varchar(6), @sDeductCardExpRatio NUMERIC(18,4), @sDefaultMainCompNo int, @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
	DECLARE @sCompNoMain int, @sCageCodeIn nvarchar(10), @sCurDateTime datetime, @sSettleDate datetime, @sSettleTranNo varchar(15), @sSettleDateTime datetime
	--DECLARE  @sCurDateTime datetime, @sSettleDate datetime, @sSettleDateTime datetime
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Declare @sIsOversea varchar(2), @sLocationCurrCode varchar(3), @sMissCurrFxRate nvarchar(10)
	Declare @sCompanyCodeIn varchar(14), @sLocationName nvarchar(50)
	Declare @sDrinkNormalDeduct NUMERIC(18,4), @sDrinkGlobalDeduct NUMERIC(18,4), @sCommDeduct NUMERIC(18,4)

	DECLARE @sDebtAgentCodeIn AS VARCHAR(14)
	DECLARE @sDebtTtlExpense AS numeric(18,4)
	DECLARE @sDebtAAgentCodeIn AS NVARCHAR(20)
	DECLARE @sDebtASettleCompNo AS INT
	DECLARE @sDebtARollType AS VARCHAR(10)
	DECLARE @sDebtAPlayType AS VARCHAR(10)
	DECLARE @sDebtAChipCode AS VARCHAR(10)
	DECLARE @sDebtACurrCode AS VARCHAR(3)
	DECLARE @sDebtAComm AS numeric(18,4)

	----
	SET @sLocationName = isnull((Select wTitle from vwCountry Where wLocationGrp = @pLocationGrp),'')
	SET @sCompanyCodeIn = '1000000000'
	SET @sBase = 10000;
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp);
	IF (@pLocationGrp = 'all') BEGIN
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, 'mac01');
	END
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);		
	SET @sNextYearMth= Convert(varchar(6),DATEADD(month, 1, 
							CONVERT(dateTime, Left(@pYearMth,4)+'/'+Right(@pYearMth,2)+'/01')), 112)
	Set @sDeductCardExpRatio =0.8;
	SET @sDefaultKeeperCodeIn = '1000000003';	-- 月結獎金暫存卡 
	Select @sEndDateStr= Convert(varchar(8), wEndDate, 112) From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And wYear + wMonth = @pYearMth	
	----
	Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from mCompany Where wCompNo=@sDefaultMainCompNo), '')
	INSERT INTO #sCompCurrCode
	(
	    dbo.#sCompCurrCode.wCompNo,
	    dbo.#sCompCurrCode.wCurrCode
	)
	SELECT mc.wCompNo, mc.wCurrCode FROM dbo.mCompany mc WHERE mc.wStatus = 'A'

	/***** IF 卡卡灣, exclude all PHP Rolling *****/
	--IF (@pLocationGrp = 'philip02') BEGIN	
		--Insert into #sExcludeRollingCurr (wCurrCode)
		--	Select 'PHP'
		Insert into #sExcludeRollingCurr (wCompNo,wCurrCode)
			Select 30,'PHP'
	--END

	/***** Set Global Point LocationGrp List *****/

		INSERT INTO #sGlobalPointLocationGrpList
			SELECT 'mac01' 
			UNION ALL
			SELECT 'philip02'
			UNION ALL
			SELECT 'philip01'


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
	IF (@pCurrFxRateLst is not null) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrFxRateLst
		Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
		SELECT	*
			FROM OPENXML (@sDocHandleCurrtLst, '/ArrayOfSettlementCurrList/SettlementCurrList', 2)
			WITH (
				wTableType varchar(10), wCurr varchar(3), wFxRate numeric(12,6), wFxRateDivide numeric(12,6), 
				wFxRateDaily numeric(12,6), wFxRateDivideDaily numeric(12,6), wToCurr varchar(3)
			)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
	END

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
			INSERT INTO #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr)
			EXEC dbo.spqGetSettlementCurrList @pLocationGrp, @pYearMth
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
		--IF (@pCurrFxRateLst is null) BEGIN
		--	Update #sCurrList Set wFxRate=1, wFxRateDaily=1 Where wCurr In ('HKD','CNY')
		--	Update #sCurrList Set wFxRateDivide=1, wFxRateDivideDaily=1 Where wCurr Not In ('HKD','CNY')
		--END

	----	
	--SET @pGlobalPointFxRate = (CASE WHEN isnull(@pGlobalPointFxRate, 1) In (1, 0) And @sIsOversea = 'N' then null ELSE isnull(@pGlobalPointFxRate,0) END)
	--IF @pGlobalPointFxRate = 0 BEGIN
	Declare @sMissGlobalPointFxRateCurrStr varchar(100)
	SET @sMissGlobalPointFxRateCurrStr = isnull((Select Substring((select ','+ wCurr as 'data()' from #sCurrList 
				where wToCurr IN (SELECT wCurrCode FROM #sCompCurrCode) --@sLocationCurrCode 
					AND wCurr != wToCurr
					And ((isnull(wFxRateDaily,1)=1 And isnull(wFxRateDivideDaily,1)=1) Or (wFxRateDaily=0 Or wFxRateDivideDaily=0))
				FOR XML PATH('')),2,100)),'')

	--SELECT @sMissGlobalPointFxRateCurrStr return;
	IF (LEN(@sMissGlobalPointFxRateCurrStr)) > 0 BEGIN
		--SELECT @sMissGlobalPointFxRateCurrStr return;
		set @pRtnCode = 1
		set @pErrMessage = N'Missing (當日) Exchange Rate of Currency: From ' + @sMissGlobalPointFxRateCurrStr + ' To ' + @sLocationCurrCode
		--RAISERROR (@pErrMessage, 11, 1)
		GOTO SPReturn;
	END
	--- Set Global Point Rate
	Update #sCurrList Set wGlobalPointFxRate=(CASE WHEN wFxRateDaily=1 THEN 1/wFxRateDivideDaily ELSE wFxRateDaily END)

--Select * from #sCurrList;goto spreturn;
	--------------------------------------------------------------------------------------
	Declare @sMainCompNo_Share int, @sMainCompNo_NonShare int, @sLastCompNo_Share int, @sLastCompNo_NonShare int 
	-- Get Company List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling,wLocationGrp)
	SELECT m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling,wLocationGrp
	FROM mCompany m
	LEFT JOIN (
		SELECT wCompNo,
			MAX(wCageCodeIn) AS wCageCodeIn
		FROM mCage
		GROUP BY wCompNo
		) AS cg
		ON m.wCompNo = cg.wCompNo
	WHERE m.wNotForRolling = 0
		AND (
			@pLocationGrp = ''
			OR
			@pLocationGrp = 'All'
			OR 
			(@pLocationGrp Not In ('philip01','philip02') And m.wLocationGrp = @pLocationGrp)
			OR
			(@pLocationGrp In ('philip01','philip02') And (m.wLocationGrp = 'philip01' Or m.wLocationGrp = 'philip02'))
			)
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王


		UPDATE lc SET wCompNoMain = 33,wLocationGrp = 'philip02'
			FROM #sLocCompList lc WHERE wLocationGrp = 'philip01'
		UPDATE lc SET wCompNoMain = mc.wCompNo,wMainCompNo_Share = mc.wCompNo
			FROM #sLocCompList lc INNER JOIN (SELECT wLocationGrp,MIN(wCompNo) AS wCompNo FROM dbo.mCompany  GROUP BY wLocationGrp ) mc ON lc.wLocationGrp = mc.wLocationGrp		
		UPDATE #sLocCompList SET wMainCompNo_NonShare = CASE WHEN wDrinkGrp = 1 THEN 60 ELSE 0 END 
		
		UPDATE lc SET wLastCompNo_Share = ISNULL(mc.wCompNo,0)
			FROM #sLocCompList lc LEFT JOIN  (Select lca.wLocationGrp,MIN(wCompNo) AS wCompNo  From #sLocCompList lca
			INNER JOIN  (Select wLocationGrp,MAX(wSortSeq) AS  wSortSeq from #sLocCompList Where wStatus='A' And wDrinkGrp=0 And wNotForRolling=0 GROUP BY wLocationGrp)
			lcb ON lca.wLocationGrp = lcb.wLocationGrp AND lca.wSortSeq = lcb.wSortSeq GROUP BY lca.wLocationGrp) 
			 mc ON lc.wLocationGrp = mc.wLocationGrp 

		UPDATE lc SET wLastCompNo_NonShare = ISNULL(mc.wCompNo,0)
			FROM #sLocCompList lc LEFT JOIN  (Select lca.wLocationGrp,MIN(wCompNo) AS wCompNo  From #sLocCompList lca
			INNER JOIN  (Select wLocationGrp,MAX(wSortSeq) AS  wSortSeq from #sLocCompList Where wStatus='A' And wDrinkGrp=1 And wNotForRolling=0 GROUP BY wLocationGrp)
			lcb ON lca.wLocationGrp = lcb.wLocationGrp AND lca.wSortSeq = lcb.wSortSeq GROUP BY lca.wLocationGrp) 
			 mc ON lc.wLocationGrp = mc.wLocationGrp 

		UPDATE #sLocCompList SET wSettleTranNo =  CAST(wCompNoMain  as varchar(2)) + '_' + @pYearMth + '_M' + @pLineGrp 
		UPDATE #sLocCompList SET wSettleCageCodeIn =  CAST(wCompNoMain  as varchar(2)) + '00000001'
	--TEST #sLocCompList RETURN;
	--SELECT wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share,wLastCompNo_NonShare RETURN;
	--- Get Other Setting
	IF ((Select wLocationGrp From mCompany where wCompNo=@pCompNo) != @pLocationGrp) BEGIN
		SET @sCompNoMain = @sDefaultMainCompNo
	END 
	ELSE BEGIN
		SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
	END
	Select @sSettleDate = wEndDate from mSettlePeriod Where wCompNo=@sCompNoMain And wYear+wMonth = @pYearMth	
	Select @sCageCodeIn = wCageCodeIn From #sLocCompList Where wCompNo= @sCompNoMain;
	--PRINT @sCageCodeIn RETURN
	--- Get ShareDrink Comp And Non-ShareDrink Comp
	SET @sMainCompNo_Share = (Select wCompNo From #sLocCompList Where wDrinkGrp=0 And wMain =1 And wStatus='A' And wNotForRolling=0);
	if (@sMainCompNo_Share is null) begin
		SET @sMainCompNo_Share = (Select top 1 wCompNo From #sLocCompList Where wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 Order by wSortSeq);
	end
	IF @sIsOversea = 'N' BEGIN
		SET @sMainCompNo_NonShare = 60;	 	
	end
	else begin
		SET @sMainCompNo_NonShare = (Select top 1 wCompNo From #sLocCompList Where wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 Order by wSortSeq);
	end
	---	
	SET @sLastCompNo_Share = (Select min(wCompNo) From #sLocCompList Where wSortSeq = (Select MAX(wSortSeq) from #sLocCompList Where wStatus='A' And wDrinkGrp=0 And wNotForRolling=0))
	SET @sLastCompNo_NonShare = (Select min(wCompNo) From #sLocCompList Where wSortSeq = (Select MAX(wSortSeq) from #sLocCompList Where wStatus='A' And wDrinkGrp=1 And wNotForRolling=0))
	IF @sLastCompNo_Share is null BEGIN
		SET @sLastCompNo_Share =0
	END
	IF @sLastCompNo_NonShare is null BEGIN
		SET @sLastCompNo_NonShare =0
	END
	 --SELECT * FROM #sCurrList cu WHERE cu.wToCurr = 'HKD' RETURN
	--------------------------------------------------------------------------------------	
	-- for suncity only
	if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin 
		--- SunCity Unshow List (Need not MonthEnd of 外團卡)
		--- Clear ZZ2000 at 2015/04/22 (嘉茵)
		Insert into #sAgentUnShowList
			select wAgentCodeIn from mAgent Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944','ZZ2992')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2447','ZZ2944','ZZ2992')
				)
				And wType='AGENT'
		
		---- Other Special Setting
		-- CM_DePenLimit- 佣金扣罰息上限, DK_NoDeCardExp- 不用食津扣卡消費
		Insert into #sSpecialSetting
			Select s.wAgentCodeIn, s.wSetCode, max(s.wValue), 0 as wDeductValue
					From eSettleItemSetOther s
					inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
				Where wYearMth = @pYearMth
				Group by wAgentCodeIn, wSetCode
	end

	--------------------------------------------------------------------------------------
	Declare @sMthEndCount int
	--- Check if month end exist
	Select @sMthEndCount=COUNT(*), @sSettleTranNo = max(wSettleTranNo), @sSettleDateTime = max(wCurDateTime)
			From eSettleTran s 
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp =  @pLocationGrp

	-- For Try Test Test Mode
	IF @sTryRunDeveloperTestMode ='Y' BEGIN 
		Set @sMthEndCount = 0
	END
	IF (@pLocationGrp = '')
	BEGIN
		Set @sMthEndCount = 0
	END
	---------------------------------------------------------------
	-- if already MonthEnd, then copy record to TryRun Table
	Declare @sSettleDateTime_TryRun datetime
	Select @sSettleDateTime_TryRun = max(wCurDateTime) From eSettleTran_TryRun s 
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp = CASE WHEN @pLocationGrp = 'All' THEN 'mac01' ELSE @pLocationGrp END

	if (@sMthEndCount > 0 And @sSettleDateTime <> isnull(@sSettleDateTime_TryRun, GETDATE())) BEGIN
		DELETE ds FROM eSettleTranDtlSum_TryRun ds inner join eSettleTran_TryRun t on t.wSettleTranNo =ds.wSettleTranNo WHERE ds.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)  And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
		Delete From eSettleTranDtl_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And (wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
		Delete From eSettleTran_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And (wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
		---
		Select @sRecCount = count(*)+1 From eSettleTran s Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo);
		EXEC spaGetRowID @sCompNoMain, 'eSettleTran_TryRun', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into eSettleTran_TryRun
				(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, 
				wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card,
				wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, 
				wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark, wRemarkCancel, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wDrinkToCashRate, wLocationGrp,
				wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt)
			Select @sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID, 
				wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, 
				wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card,
				wCommission, wCommissionCutoff, wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, 
				wSettleLineGrp, wCurTotDrinkRemain, wRecBy, wRemark, wRemarkCancel, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wCommissionCutoffHKD, wDrinkToCashRate, wLocationGrp,
				wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt
			From eSettleTran s 
			Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
		---
		Select @sRecCount = count(*)+1 From eSettleTranDTl s Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo);
		EXEC spaGetRowID @sCompNoMain, 'eSettleTranDTl_TryRun', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into eSettleTranDtl_TryRun
				(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
				wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
				wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_CommRate, 
				wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
				wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, 
				wDrinkToCashRate, wLocationGrp,wPlayType,wChipCode,wCustType,wShowType, wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg)
			Select @sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID, 
				wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
				wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
				wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_RollOrg, wI_Roll, wI_CommRate, 
				wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_RollOrg, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
				wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, 
				wDrinkToCashRate, wLocationGrp,wPlayType,wChipCode,wCustType,wShowType, wC_CommOrg, wC_DrinkOrg, wS_CommOrg, wS_DrinkOrg, wI_CommOrg, wI_DrinkOrg, wCI_CommOrg, wCI_DrinkOrg
			From eSettleTranDTl s 
			Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
		---
		Select @sRecCount = count(*)+1 From eSettleTranDtlSum s Where s.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo);
		EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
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
				wFxRateType
			)
			SELECT 
				@sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID,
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
				wFxRateType
			FROM dbo.eSettleTranDtlSum esttr WHERE esttr.wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
	end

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
		else begin
			if (@pCreateRec = 'Y') begin
				SET @sMthEndCount =0;	--- No MonthEnd, can CreateRec again
			end
			else begin
				--- No MonthEnd, Show Only
				Select @sMthEndCount=COUNT(*), @sSettleTranNo = max(wSettleTranNo), @sSettleDateTime = max(wCurDateTime)
					From eSettleTran_TryRun s 
					Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And (s.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
			end
		end
	end

	IF (@pLocationGrp = '')
	BEGIN
		Set @sMthEndCount = 0
	END
	
	---------------------------------------------------------------
	IF (@pCreateRec = 'Y')
	BEGIN
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		IF @sMthEndCount > 0 GOTO SPReturn;
	END
	ELSE
	BEGIN	
		IF @sMthEndCount > 0 AND @sTryRunDeveloperTestMode='N' BEGIN
			--- eSettleTran = eSettleTran_TryRun if monthend Existed
			IF (@pTranType = 'H' And @pIsSummary='Y')
			BEGIN
				;WITH cteSettleTranDtl AS (
					SELECT sd.wAgentCodeIn,
						ISNULL(SUM((CASE WHEN lc.wDrinkGrp=0 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
						ISNULL(SUM((CASE WHEN lc.wDrinkGrp=1 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare
					FROM dbo.eSettleTranDtl_TryRun sd 
						Left Join #sLocCompList lc ON lc.wCompNo=sd.wSettleCompNo
					WHERE sd.wTranType ='H' AND sd.wYearMth=@pYearMth And (sd.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
					GROUP BY sd.wAgentCodeIn
				)
				Select lc.wCName as wCompCName, 
						m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
						'' as wDnAgentCode, '' as wDnAgentCode_Display, '' as wDnAgentCName,
						e.wCompNo, e.wAgentCodeIn, '' as wDnAgentCodeIn, e.wCurrCode, e.wCurrCode as wCurrCodeLocal, null as wFxRateCurrToLocal, null as wFxRateDivideCurrToLocal,
						e.wC_Roll as wC_RollOrg, e.wC_Roll, e.wC_Comm , e.wC_Drink, e.wS_Roll as wS_RollOrg, e.wS_Roll , e.wS_Comm , e.wS_Drink , 
						e.wI_Roll as wI_RollOrg, e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll as wCI_RollOrg, e.wCI_Roll , e.wCI_Comm ,
    					e.wCI_Drink , e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty as wBFPenalty,
    					e.wCurTotComm , e.wCurTotDrink, e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate,  
						ISNULL(sd.wCurTotDrinkRemain_Share,0) AS wCurTotDrinkRemain_Share, ISNULL(sd.wCurTotDrinkRemain_NonShare,0) AS wCurTotDrinkRemain_NonShare, 
						e.wDrinkRemain , e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission, wCommissionCutoff,  
						e.wDrinkToCashRate, e.wLocationGrp, 
						e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
						'H' as wTranType,'' as wShowType,'' as wPlayType,'' as wChipCode,'' as wCustType
				From eSettleTran_TryRun e
					Left Join mCompany lc on lc.wCompNo = e.wCompNo
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					LEFT JOIN cteSettleTranDtl sd ON sd.wAgentCodeIn=e.wAgentCodeIn				
				Where lc.wStatus ='A' And e.wYearMth=@pYearMth And wSettleLineGrp = @pLineGrp And (e.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
					And m.wAgentCodeIn Not In 
						(select wAgentCodeIn from #sAgentUnShowList)
					And (@pAgentCodeIn ='' Or m.wAgentCodeIn = @pAgentCodeIn) And e.wStatus In ('C','O')				
					And (e.wC_Roll<>0 or e.wS_Roll<>0 or e.wI_Roll<>0 or e.wCI_Roll<>0
						 or e.wBFDrink<>0
						 or e.wCurTotComm<>0 or e.wCurTotDrink<>0 or e.wBFExpDeduct<>0 or e.wPenaltyDeduct<>0 
						 or sd.wCurTotDrinkRemain_Share <>0 or sd.wCurTotDrinkRemain_NonShare <>0
						 or e.wCommissionCutoff<>0)
				Order by m.wSort1, m.wSort2, m.wSort3
			END
			ELSE
			BEGIN			
				Select lc.wCName as wCompCName, 
						m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
						m1.wAgentCode as wDnAgentCode, m1.wAgentCode_Display as wDnAgentCode_Display, m1.wCName as wDnAgentCName,
						e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
						e.wC_RollOrg, e.wC_Roll, e.wC_Comm, e.wC_Drink, e.wS_RollOrg, e.wS_Roll, e.wS_Comm, e.wS_Drink, 
						e.wI_RollOrg, e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_RollOrg, e.wCI_Roll, e.wCI_Comm, 
    					e.wCI_Drink , e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty as wBFPenalty,
    					e.wCurTotComm , e.wCurTotDrink, wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate, 
						ISNULL((CASE WHEN cp.wDrinkGrp=0 THEN e.wCurTotDrinkRemain ELSE 0 END),0) AS wCurTotDrinkRemain_Share,
						ISNULL((CASE WHEN cp.wDrinkGrp=1 THEN e.wCurTotDrinkRemain ELSE 0 END),0) AS wCurTotDrinkRemain_NonShare,
						e.wDrinkRemain, e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission, wCommissionCutoff,
						e.wDrinkToCashRate, e.wLocationGrp, 
						e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
						isnull(e.wTranType, 'H') as wTranType,'' as wShowType,'' as wPlayType,'' as wChipCode,'' as wCustType
				from eSettleTranDtl_TryRun e
					Left Join mCompany lc on lc.wCompNo = e.wCompNo
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
					Left JOIN #sLocCompList cp ON cp.wCompNo=e.wSettleCompNo
				Where lc.wStatus ='A' And (e.wLocationGrp = @pLocationGrp OR @pLocationGrp = 'All')
					And (@pTranType = '' Or e.wTranType = @pTranType)
					And m.wAgentCodeIn Not In 
						(select wAgentCodeIn from #sAgentUnShowList)		
					And (@pAgentCodeIn ='' Or m.wAgentCodeIn = @pAgentCodeIn) And wYearMth =@pYearMth
					And wSettleLineGrp = @pLineGrp
				Order by e.wTranType desc, e.wCompNo, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, lc.wDrinkGrp, lc.wSortSeq 
			END
			set @pRtnCode = 0
			set @pErrMessage = 'OK'
			GOTO SPReturn;
		END		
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
 --select * from #sLineGrpLst	
/********************/

-- select getdate(), 2
	--------------------------------------------------------------------------------------
	-- BF Expense (only have DrinkGrp=0)
	--- 當哂BFExp 無 Card Exp
	Insert into #sExpSummaryList 
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpGroup, wSettleRID, wDrinkGrp, wDeductPriority,wLocationGrp)
		Select 1, 'BF_EXP', e.RowID, e.wCompNo, e.wAgentCodeIn, e.wCurrCode, e.wFxRate, 
				(e.wInAmt - isnull(e.wTotSetAmt,0)) as wExpShare_Org, 0 as wExpNonShare_Org,
				(e.wInAmt - isnull(e.wTotSetAmt,0)) as wExpShare, 0 as wExpNonShare, 0 as wExpShareSettle, 0 as wExpNonShareSettle, 
				'' as wExpGroup, 0 as wSettleRID, 0 as wDrinkGrp, null as wDeductPriority ,
				(CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END) 
			From eBFTran e 
				inner join #sLocCompList lc on lc.wCompNo= e.wCompNo
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
				And e.wActionType ='' And e.wItemGrp = 'BFEXP' And e.wStatus = 'O'
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)

-- select getdate(), 3
 --SELECT * from #sExpSummaryList Where wType='BF_EXP'; return;
/********************/

	-- Expense List
	-- wDeductType = 'X' means use Cash and need not deduct the Drink Quota
	Insert into #sExpSummaryList
			(wPriority, wType, wCompNo, wAgentCodeIn, wAgentCode, wCurrCode, wExpShare_Org, wExpNonShare_Org, wExpShare, wExpNonShare,
			 wExpShareSettle, wExpNonShareSettle, wExpShareRemain, wExpNonShareRemain, wExpShareRemain_Final, wExpNonShareRemain_Final,
			 wDrinkGrp, wExpGroup, wSubCard, wFreeExp, wFxRateRMB, wFxRateHKD, wSettleCurrCode, wDeductPriority,wLocationGrp)
		Select 2, 'CUR_EXP', e.wCompNo, e.wAgentCodeIn, a.wAgentCode, lc.wCurr,
				round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare_Org,
				round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare_Org, 
				round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare,
				round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare, 
				0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wExpShareRemain, 0 as wExpNonShareRemain, 0 as wExpShareRemain_Final, 0 as wExpNonShareRemain_Final,
				lc.wDrinkGrp, (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END) as wExpGroup, 
				'N' as wSubCard, 'N' as wFreeExp, e.wFxRateRMB, e.wFxRateHKD, 
				null as wSettleCurrCode, null as wDeductPriority,CASE WHEN lc.wLocationGrp = 'philip01' THEN 'philip02' ELSE lc.wLocationGrp END
			From mSettlePeriod s
				inner Join eExpTran e on e.wCompNo = s.wCompNo And e.wPeriodCodeIn = s.wPeriodCodeIn
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				
			Where  s.wYear = @sYear And s.wMonth = @sMonth	And isnull(e.wDeductType, '') !='X' 
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)	
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))			
			Group by e.wCompNo, e.wAgentCodeIn, a.wAgentCode, lc.wCurr, lc.wDrinkGrp, e.wFxRateRMB, e.wFxRateHKD,
					 (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END),CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END

	--- Find Free Expense
	Update #sExpSummaryList set wFreeExp='Y' 
		Where wType='CUR_EXP' And wExpGroup != 'UO' And (wExpShare <0 Or wExpNonShare <0)
	--- Find SubCard and Change to MainCard AgentCodeIn
	Update #sExpSummaryList set wSubCard='Y' 
		Where wType='CUR_EXP' And right(wAgentCode,1) between 'a' and 'z'
	Update #sExpSummaryList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
		Where wType='CUR_EXP' And wSubCard='Y'
	Update #sExpSummaryList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
		Where wType='CUR_EXP' And wSubCard='Y' and right(wAgentCode,1) between 'a' and 'z'
	Update e set wAgentCodeIn=m.wAgentCodeIn 
		From #sExpSummaryList e
			inner join mAgent m on m.wAgentCode=e.wAgentCode And m.wType='AGENT'
		Where e.wType='CUR_EXP' And wSubCard='Y'

--select getdate(), 4
--Select * from #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='Y' Order by wAgentCodeIn, wDrinkGrp; goto SPReturn;
--Select * from #sExpSummaryList Where wType='CUR_EXP' Order by wAgentCodeIn, wDrinkGrp; return;
/********************/

	---------------------------------------------------------------------------------
	-- BF Drink
	Insert into #sBFDrinkList
			(wType, wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle,
			 wBFDRinkShareToCash, wBFDRinkShareToCashSettle, wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
			 wBFDrinkShare_Org, wBFDrinkNonShare_Org,wLocationGrp)
		Select 'BF_POINT', e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN lc.wMainCompNo_Share ELSE lc.wMainCompNo_NonShare END) as wCompNo, 
				e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare, 
				0 as wBFDrinkShareSettle, 0 as wBFDrinkShareSettle, 0 as wBFDRinkShareToCash, 0 as wBFDRinkShareToCashSettle, 0 as wBFDRinkNonShareToCash, lc.wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, lc.wCurr as wDrinkCurr, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio, 
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END
			From eBFTran e
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo	
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
				And e.wExpirePeriod >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	

--select getdate(), 5
--Select * from #sBFDrinkList; return;
/********************/	

	-- Penalty List (Get Normarl IOU Penalty Only)
	Insert into #sPenaltyList	
		Select e.RowID, m.wYear+m.wMonth, e.wCompNo, e.wAgentCodeIn, e.wCurrCode, ccc.wCurrCode,--@sLocationCurrCode,
				isnull((CASE WHEN e.wCurrCode=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0) as wFxRateCurrToLocal,
				isnull((CASE WHEN e.wCurrCode=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0) as wFxRateDivideCurrToLocal,
				e.wFxRate as wFxRateCurrToHKD, (e.wInAmt - e.wTotSettleAmt) as wPenaltyOrg, 
			   round((e.wInAmt - e.wTotSettleAmt) * isnull(cu.wFxRate,1) / isnull(cu.wFxRateDivide,1),0) as wPenalty, 	
			   0 as wPenaltySettle, 0 as wSettleRID, wMType,
			   (CASE WHEN wMType = 'IOU' THEN 0 ELSE 1 END) as wDeductSeq
			From eIOUPenalty e
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = e.wCompNo
				Left Join #sCurrList cu on cu.wCurr = e.wCurrCode And cu.wToCurr = ccc.wCurrCode
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
				And e.wItemType ='' And e.wActionType ='' And e.wStatus = 'O'
				And e.wMType = 'IOU'
				And e.wDisable_Permanent != 1 And e.wDisable_Current != 1
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn);	

--select getdate(), 6
--Select * from #sPenaltyList ; return;		
/********************/	

	---------------------------------------------------------------------------------	
	-- Get Commission Rate of Rolling
    Insert into #sRateList (wCompNo, wRollTypeCode, wPlayType, wChipCode, wCurrCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)
		exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, '', @sLocationGrp, 'N';

--select getdate(), 7
--SELECT * from #sRateList Order by wAgentCodeIn, wCompNo;goto spReturn;
/********************/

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
			IF @sHaveBonusIOU is null begin
				SET @sHaveBonusIOU = 'N'
			END
		end	
		--
		IF @sHaveBonusIOU = 'Y' begin
			-- Get IOU Bonus Tran (A數 Only)
			Insert into #sIOUBonus (wRid, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wBonusRate, wDrinkGrp)
				Select b.RowID, b.wRollTranNo, b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt, lc.wDrinkGrp
					From eIOUBonus b
						inner join eRollTran rt on rt.wTranNo = b.wRollTranNo
						inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
					Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) or b.wStatus = 'P')
							-- 不包括海外團 轉碼數
							And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
							And ISNULL(rt.wShowType,'')=''
							--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
							AND er.wCompNo IS NULL
					
			--------------------------------------------------------------------------------------------------------------
			-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
			-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
			Insert into #sRollList_Bonus (wCompNo, wRollTranNo, wYearMth, wAgentCodeIn, wCardCode, wRollTypeCode, wTableType, wPlayType, wChipCode, wCurr, wCustType,
										  wRolling, wBonusType, wBonusStatus, 
										  wRollStatus, wBonusRid, wHoldAgentCodeIn, wPartialPercentage, wBonusRate, wBonusRate_ToHolder, wBonusRate_ToRollAgent,
										  wDrinkGrp, wShowType)
				Select rt.wCompNo, rt.wTranNo, max(rd.wYear+rd.wMonth), rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), 			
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
					LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
				Where rd.wYear+rd.wMonth = @pYearMth
					-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					-- 不包括海外團 轉碼數
					And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)
					--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
					AND er.wCompNo IS NULL
				Group by rt.wCompNo, rt.wTranNo, rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, 
						 isnull(rt.wCustType,'N'), ib.wStatus, rt.wStatus, ib.wDrinkGrp
				Having SUM(rr.wRollRatio) > 0			

			-- if 日結M, set Percentage to 100 because the rollType already change to Cash base on percentage when input 月M管理, and no need to change again		
			-- BonusRate set to zero becuase no bonus for 日結
			Update #sRollList_Bonus Set wPartialPercentage = 100, wBonusRate = 0 Where wBonusType ='NORMAL' And wRollTypeCode ='C'
				--Delete #sRollList_Bonus Where wBonusType ='NORMAL' And wRollTypeCode !='C'
			-- if 月結M, set Percentage to 100 and Bonus Rate to 0.02% (default setting) if IOU Bonus is 'P' 
			Update #sRollList_Bonus Set wHoldAgentCodeIn = null, wPartialPercentage = 100, 
										wBonusRate = (CASE WHEN wBonusRid is null THEN 200/@sBase ELSE wBonusRate END)  
				Where wBonusType ='MONTHLY' And wBonusStatus='P' -- And wRollStatus='O'
			-- Split the Bonus Rate base on Percentage (eg. if wPartialPercentage is 70%, means 70% to holder And 30% to Rolling Agent)

			Update #sRollList_Bonus Set wBonusRate_ToHolder = ROUND(wBonusRate * (wPartialPercentage/100),5),
					wBonusRate_ToRollAgent = wBonusRate - ROUND(wBonusRate * (wPartialPercentage/100),5)
				Where wBonusRate > 0
--select * from  #sRollList_Bonus;return

			--------------------------------------------------------------------------------------------------------------
			-- Get Commission Rate of Bonus Rolling
				--Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)		
				--	exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, @pLocationGrp, 'B';	
				--Update #sRateList Set wType ='B'

			-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
			-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
			-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
			--
			IF (@pLocationGrp = '')
			BEGIN
				Insert into #sCommListDtl
					Select r.wCompNo, ra.wLvlAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode,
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
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
							round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkShare,
							round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkNonShare,	
							r.wDrinkGrp, 'Y' as wIsBonus,
							(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE' ELSE 'UPLINE' END) as wType,
							'' as wCondition, r.wRollTranNo,
							null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
							1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
						From #sRollList_Bonus r
							INNER JOIN #sRateList ra
								ON r.wCompNo = ra.wCompNo
									AND r.wRollTypeCode = ra.wRollTypeCode
									AND (
										(
											(
												r.wPlayType = ra.wPlayType
												AND r.wChipCode = ra.wChipCode
												AND r.wCurr = ra.wCurrCode
												)
											AND r.wCompNo IN (
												SELECT mc.wCompNo
												FROM dbo.mCompany mc
												WHERE mc.wLocationGrp IN ('philip01', 'philip02') /*是馬尼拉區的CompNo*/
												)
											)
										OR r.wCompNo IN (
											SELECT mc.wCompNo
											FROM dbo.mCompany mc
											WHERE mc.wLocationGrp NOT IN ('philip01', 'philip02') /*不是馬尼拉區的CompNo*/
											)
										)
									AND r.wAgentCodeIn = ra.wAgentCodeIn --And ra.wType='B'

							LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
							Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
						Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
			END
			ELSE BEGIN
				Insert into #sCommListDtl
					Select r.wCompNo, ra.wLvlAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode,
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
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
							round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkShare,
							round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkNonShare,	
							r.wDrinkGrp, 'Y' as wIsBonus,
							(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE' ELSE 'UPLINE' END) as wType,
							'' as wCondition, r.wRollTranNo,
							null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
							1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
						From #sRollList_Bonus r
							inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn --And ra.wType='B'
							INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
							LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
							Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
						WHERE 
							wLocationGrp NOT IN ('philip01','philip02')
						Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr,
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
			

				Insert into #sCommListDtl
					Select r.wCompNo, ra.wLvlAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode,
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
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
							round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkShare,
							round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)
									) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkNonShare,	
							r.wDrinkGrp, 'Y' as wIsBonus,
							(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN 'BASE' ELSE 'UPLINE' END) as wType,
							'' as wCondition, r.wRollTranNo,
							null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
							1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType
							-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
						From #sRollList_Bonus r
							inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
									And r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurr=ra.wCurrCode
									And r.wAgentCodeIn=ra.wAgentCodeIn --And ra.wType='B'
							INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
							LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
							Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
						WHERE 
							wLocationGrp IN ('philip01','philip02')
						Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
			END
				
			-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
			Insert into #sCommListDtl
				Select r.wCompNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) as wAgentCodeIn, 
						r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode,r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						max(isnull(r.wBonusRate_ToHolder,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) as wRollingOrg, 
						sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0) as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
						round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 				
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
					Where r.wBonusRate_ToHolder >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
						  And (@pAgentCodeIn = '' Or
								  (@pAgentCodeIn !='' And (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) = @pAgentCodeIn))
					Group by r.wCompNo, r.wAgentCodeIn, r.wRollTranNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END), 
							 r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus, r.wRollTranNo

			-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
			Insert into #sCommListDtl
				Select r.wCompNo, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, 
						r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						max(isnull(r.wBonusRate_ToRollAgent,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) as wRollingOrg, 
						sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0) as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,				
						round(sum(r.wRolling) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wRolling, 
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
					Where r.wBonusRate_ToRollAgent >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
							And (@pAgentCodeIn = '' Or (@pAgentCodeIn !='' And r.wAgentCodeIn = @pAgentCodeIn))
					Group by r.wCompNo, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, 
							 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wBonusStatus, r.wRollTranNo	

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
				select wRollTranNo, wYearMth_Create as wYearMth, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wAgentCodeIn_Gain, 
					   wFxRateCurrToLocal, wFxRateDivideCurrToLocal
					From eioubonusDtl Where wStatus='KEEP'
			)
			,TmpBonusRtn as (
				Select rt.wCompNo, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,'') as wTableType,rt.wPlayType,rt.wChipCode,rt.wCustType,
						sum(rr.wRollRatio * rd.wFxRateChip) as wRollingOrg,
						round(sum(wRollRatio) * isnull(max(bd.wFxRateCurrToLocal),1) / isnull(max(bd.wFxRateDivideCurrToLocal),1),0) as wRolling,
						sum((CASE WHEN wRollTypeCode = 'C' THEN wCommGain_Cash 
								  WHEN wRollTypeCode = 'I' THEN wCommGain_IOU
								  WHEN wRollTypeCode = 'S' THEN wCommGain_Share 
								  WHEN wRollTypeCode = 'CI' THEN wCommGain_CIOU
							ELSE 0 END)) as wTotCommGain, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn as wAgentCodeIn_Roll, b.wPartialPercentage,
						bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
					From TmpBonusKeepDtl bd 
						inner join eIOUBonus b on b.wRollTranNo = bd.wRollTranNo
						inner join eRollTranDtl rd on rd.wTranNo = bd.wRollTranNo And rd.wYear+rd.wMonth = bd.wYearMth
						inner join eRolltranDtlRatio rr on rr.wReferRID = rd.RowID
						inner join eRollTran rt on rt.wTranNo = rd.wTranNo
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
					Where b.wCompleteYear + b.wCompleteMonth = @pYearMth
							-- 不包括海外團 轉碼數
							And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)  
							And ISNULL(rt.wShowType,'')=''
							--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
							AND er.wCompNo IS NULL
					Group by rt.wCompNo, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,''),rt.wPlayType,rt.wChipCode,rt.wCustType,
							 b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
			)
			, TmpBonusRtnFinal as (
				Select wCompNo, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType,wPlayType,wChipCode,wCustType, wRollingOrg, wRolling, wTotCommGain, wAgentCodeIn_Gain as wAgentcodeIn, wPartialPercentage, 
					isnull(round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgent_GainComm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal
					From TmpBonusRtn
				union all
				Select wCompNo, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType,wPlayType,wChipCode,wCustType, wRollingOrg, wRolling, wTotCommGain, wAgentCodeIn_Roll, 100- wPartialPercentage, 
					isnull(wTotCommGain - round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgentRoll_Comm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal 
					From TmpBonusRtn Where wPartialPercentage !=100
			)
			Insert into #sCommListDtl
				Select r.wCompNo, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,
						r.wCurrCode, r.wCustType, ccc.wCurrCode, max(wFxRateCurrToLocal), max(wFxRateDivideCurrToLocal),
						0 as wCommRate, 0 as wDrinkRate,
						sum(r.wRollingOrg) as wRollingOrg, 
						sum(isnull(r.wTotCommGain,0)) as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,		
						sum(r.wRolling) as wRolling, 		
						sum(isnull(r.wAgent_GainComm, 0)) as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare, 			
						lc.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType, '' as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType
					From TmpBonusRtnFinal r
						inner join #sLocCompList lc on lc.wCompNo= r.wCompNo
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = lc.wCompNo
					Group by r.wCompNo, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurrCode, r.wCustType, ccc.wCurrCode, lc.wDrinkGrp, r.wRollTranNo	

--select * from #sCommListDtl;return;
			---
			Delete from #sCommListDtl Where wComm =0 And wDrinkShare = 0 And wDrinkNonShare = 0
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

--select getdate(), 8
	----------------------------------------------------------------------------------------------
    -- Rolling (A數)
    Insert into #sRollList
		Select rd.wCompNo, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode,
			rt.wCurrCode as wCurr, isnull(rt.wCustType,'N') as wCustType, sum(isnull(rr.wRollRatio,0) * isnull(rd.wFxRateChip,1)) as wRoll, lc.wDrinkGrp, isnull(rd.wIsLocalCapital,'N'), 
			null as wCommRate, null as wComm, isnull(rt.wShowType, '')
		From eRollTranDtl rd
			inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo
			Left Join eRollTran rt on rt.wCompNo=rd.wCompNo And rt.wTranNo=rd.wTranNo
			Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
			Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn
			Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)		
			LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
		Where rd.wYear = @sYear And rd.wMonth = @sMonth
				And (@pAgentCodeIn = '' Or rt.wAgentCodeIn In 
					(Select v.wAgentCodeIn From eSettleItemSetLevel v Where v.wLvlAgentCodeIn = @pAgentCodeIn
					And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)))
				--And rr.wRollRatio > 0 -- adjust 會負, so can't use
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				And rt.wTranNo Not In (Select wRollTranNo From #sRollList_Bonus)
				-- 不包括海外團 轉碼數
				And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
				And ISNULL(rt.wShowType,'')=''
				--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
				AND er.wCompNo IS NULL
		Group by rd.wCompNo, rt.wAgentCodeIn, rr.wRollTypeCode, isnull(rt.wTableType,''), isnull(rt.wPlayType,''), rt.wChipCode, rt.wCurrCode, isnull(rt.wCustType,'N'), lc.wDrinkGrp, 
				 isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, '')
			Having sum(isnull(rr.wRollRatio,0)) <>0
	
	-----
	-- Rolling (B/BX數)
	/*
	IF (@pLocationGrp = 'philip02') BEGIN	
	;With cteBPlayComm as (
		Select bpd.wCompNo, bpd.wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END) as wRollTypeCode, 
			isnull(rt.wTableType,'') as wTableType, isnull(rt.wCustType,'N') as wCustType,isnull(rt.wPlayType,'') as wPlayType, rt.wChipCode, bpd.wCapitalCurrCode as wCurr, rd.wFxRateChip, 
			bps.wCommRate, sum(isnull(bps.wCapitalCommission,0)) as wComm, lc.wDrinkGrp, 
			isnull(rd.wIsLocalCapital,'N') as wIsLocalCapital, isnull(rt.wShowType, '') as wShowType, bpd.wBPlayTranRID
			From eBPlayTranSettle bps
				inner join eRollTranDtlBPlay rbp on rbp.wReferRID = bps.wRollTranDtlRID And rbp.wBPlayTranRefNo = bps.wRefNo
				inner join eBPlayTranDtl bpd on bpd.RowID = rbp.wBPlayTranDtlRID			
				inner join eRollTranDtl rd on rd.RowID = bps.wRollTranDtlRID
				inner join eRollTran rt on rt.wTranNo = rd.wTranNo
				inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
				Left Join mAgent m on m.wAgentCodeIn = rt.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp In (m.wLineGrp, m.wViewGrp)
			Where bps.wRollTranYearMth = @sYear + @sMonth 
					And ((ISNULL(rt.wShowType,'')='B' And bps.wCapitalCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
					And (@pAgentCodeIn = '' Or rt.wAgentCodeIn = @pAgentCodeIn)
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					And ((ISNULL(rt.wShowType,'')='B' And bps.wType='MTHCOMM') Or
						 (ISNULL(rt.wShowType,'')='BX' And bps.wType In ('CUST','MTHCOMM')))
					And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
			Group by bpd.wCompNo, bpd.wAgentCodeIn, (CASE WHEN isnull(bpd.wCapitalType,'') In ('C','CM') THEN 'C' ELSE bpd.wCapitalType END),
						isnull(rt.wTableType,''), isnull(rt.wCustType,'N'), rt.wChipCode, isnull(rt.wPlayType,'') , bpd.wCapitalCurrCode, rd.wFxRateChip, bps.wCommRate, lc.wDrinkGrp, 
						isnull(rd.wIsLocalCapital,'N'), isnull(rt.wShowType, ''), bpd.wBPlayTranRID
	)
	Insert into #sRollList
		Select bpc.wCompNo, bpc.wAgentCodeIn, bpc.wRollTypeCode, bpc.wTableType,wPlayType,wChipCode, bpc.wCurr, bpc.wCustType, (bp.wRolling * bpc.wFxRateChip) as wRolling, bpc.wDrinkGrp, bpc.wIsLocalCapital, 
				bpc.wCommRate, bpc.wComm, bpc.wShowType
			from cteBPlayComm bpc
			inner join eBPlayTran bp on bp.RowID = bpc.wBPlayTranRID
	END
	*/
			
	--SELECT * FROM #sRollList RETURN		
				
	-- Delete #sRollList Where wRolling =0;	
/********************/	
--Select * from #sCommListDtl;
--Select * from #sRollList; goto SPReturn;
--select getdate(), 9;

	---------------------------------------------------------------------------------
	--- if Oversea
	Declare @sDeductRatio numeric(18,4) = 1;
	--IF @sIsOversea = 'Y' BEGIN
		-- Find Settle List which is settle at HKD
		;With cteAgentList as (
			Select distinct wAgentCodeIn,wLocationGrp From #sRollList rl
			INNER JOIN #sLocCompList lc ON rl.wCompNo = lc.wCompNo
		    union all
			Select distinct wAgentCodeIn,wLocationGrp From #sRollList_Bonus rb
			INNER JOIN #sLocCompList lc ON rb.wCompNo = lc.wCompNo
			union all
			Select distinct wAgentCodeIn,wLocationGrp From #sBFDrinkList 
		    union all
			Select distinct wAgentCodeIn,wLocationGrp From #sExpSummaryList Where wType = 'CUR_EXP'
		)
		Insert into #sAgentSettleAtMacauList
			Select c.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
				From (Select distinct wAgentCodeIn,wLocationGrp From cteAgentList) c
				inner join
					(Select wLocationGrp,v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
					INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNoMain AND lc.wLocationGrp !='mac01'
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wRollTypeCode = 'C'
							  And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
				Group by c.wAgentCodeIn, v.wSettleCurrCode,c.wLocationGrp
		--- Add Upper which have no transaction
		Insert into #sAgentSettleAtMacauList
			Select v.wLocationGrp,c.wAgentCodeIn, v.wSettleCurrCode
				From 
					(Select wLvlAgentCodeIn as wAgentCodeIn,wLocationGrp From mAgentLevel v
							inner Join #sAgentSettleAtMacauList sh on sh.wAgentCodeIn = v.wAgentCodeIn
						Where v.wAgentCodeIn != v.wLvlAgentCodeIn 
							  And v.wLvlAgentCodeIn Not In (Select wAgentCodeIn From #sAgentSettleAtMacauList)
						Group by v.wLvlAgentCodeIn,wLocationGrp) c
					inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode,lc.wLocationGrp From eSettleItemSet v 
						INNER JOIN #sLocCompList lc ON v.wCompNo = lc.wCompNoMain AND lc.wLocationGrp !='mac01'
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wRollTypeCode = 'C'
							  And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn AND v.wLocationGrp = c.wLocationGrp
				Group by c.wAgentCodeIn, v.wSettleCurrCode,v.wLocationGrp	
		--------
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
		
		---------------------------	
		-- if oversea, need to find the Real Expense base on Settle CurrCode (no use now, all expense need not calculate using currency ratio)
		--Update e Set wSettleCurrCode = v.wSettleCurrCode,
		--			 wExpShare = e.wExpShare,
		--			 wExpNonShare = e.wExpNonShare
		--			 --wExpShare = (CASE WHEN v.wSettleCurrCode is null THEN e.wExpShare
		--				--			   WHEN v.wSettleCurrCode = 'HKD' THEN round(e.wExpShare * isnull(e.wFxRateHKD,1) / isnull(@sFxRate_ForeignToHKD,1), 0)
		--				--			   WHEN v.wSettleCurrCode = 'RMB' THEN round(e.wExpShare * isnull(e.wFxRateRMB,1) / isnull(@sFxRate_ForeignToRMB,1), 0)
		--				--		  ELSE e.wExpShare END),
		--			 --wExpNonShare = (CASE WHEN v.wSettleCurrCode is null THEN e.wExpNonShare
		--				--			   WHEN v.wSettleCurrCode = 'HKD' THEN round(e.wExpNonShare * isnull(e.wFxRateHKD,1) / isnull(@sFxRate_ForeignToHKD,1), 0)
		--				--			   WHEN v.wSettleCurrCode = 'RMB' THEN round(e.wExpNonShare * isnull(e.wFxRateRMB,1) / isnull(@sFxRate_ForeignToRMB,1), 0)
		--				--		     ELSE e.wExpNonShare END)
		--	From #sExpSummaryList e
		--		inner join
		--			(Select v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
		--				Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
		--					  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo And v.wRollTypeCode = 'C'
		--					  And wSettleCurrCode is not null) v
		--			on e.wAgentCodeIn = v.wagentCodeIn
		--	Where e.wType='CUR_EXP'
	--END		
		
	-- Import 馬尼拉,澳門積分[for oversea], if oversea is Y, then Add Macau 共用 drink to list
	--IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
	--	SET @sDeductRatio =(1/1.25);	
	--	--- (wCurrCode is HKD, and wFxRate is 1 - the original Tran Setting)
	--	Insert into #sBFDrinkList
	--			(wType, wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle,
	--				wBFDRinkShareToCash, wBFDRinkShareToCashSettle, wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
	--				wBFDrinkShare_Org, wBFDrinkNonShare_Org, wImportCompNo, wImportCageCodeIn)
	--		Select 'IMPORT_POINT', e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo, 
	--				e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
	--				round((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END) * cug.wGlobalPointFxRate * @sDeductRatio, 0,1) as wBFDrinkShare,	-- 8拆左之後
	--				round((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END) * cug.wGlobalPointFxRate * @sDeductRatio, 0,1) as wBFDrinkNonShare,	-- 8拆左之後 
	--				0 as wBFDrinkShareSettle, 0 as wBFDrinkNonShareSettle, 0 as wBFDRinkShareToCash, 0 as wBFDRinkShareToCashSettle, 0 as wBFDRinkNonShareToCash, lc.wDrinkGrp, 0 as wSettleRID, '' as wAllowToUse, 
	--				lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse, cug.wGlobalPointFxRate as wPointFxRate, @sDeductRatio as wDeductRatio, 
	--				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
	--				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org,
	--				e.wCompNo as wImportCompNo, e.wCageCodeIn as wImportCageCodeIn
	--			From eBFTran e
	--				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
	--				inner Join 
	--					(Select * from mCompany Where wLocationGrp In (Select wLocationGrp From #sGlobalPointLocationGrpList)) lc on lc.wCompNo = e.wCompNo	
	--				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
	--				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
	--				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = lc.wCompNo
	--				Left Join #sCurrList cug on cug.wCurr=e.wCurrCode And cug.wToCurr= ccc.wCurrCode--@sLocationCurrCode
	--			Where lc.wDrinkGrp = 0
	--				And (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
	--				And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
	--				And e.wExpirePeriod >= @sYear+@sMonth
	--				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
	--				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))		
	--				And (lc.wDrinkGrp != 0 Or (lc.wDrinkGrp = 0 And e.wExpirePeriod <> @sYear+@sMonth))  -- 因為 current period expire 共用積分會折現	
	--END
--Select * from #sAgentSettleAtMacauList;
--Select * from #sBFDrinkList order by wGlobalUse;goto spreturn;
	
--select getdate(), 10
--SELECT * FROM #sAgentSettleAtMacauList RETURN
	---------------------------------------------------------------------------------
	-- Commission List Dtl of Normal Rolling
	IF (@pLocationGrp = '')
	BEGIN
		Insert into #sCommListDtl
			Select r.wCompNo, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) as wFxRateCurrToLocal,
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) as wFxRateDivideCurrToLocal,	
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wCommRate ELSE r.wCommRate END),0)), 
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wDrinkRate ELSE 0 END),0)),
					sum(r.wRolling) as wRollingOrg,
					(CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 					
						sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) as wCommOrg,
					sum((CASE WHEN r.wDrinkGrp = 0 And r.wShowType='' THEN 
							isnull(ra.wDrinkRate,0) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
					sum((CASE WHEN r.wDrinkGrp = 1 And r.wShowType='' THEN 
							isnull(ra.wDrinkRate,0) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,
					round(sum(r.wRolling)
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wRolling,
					round((CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 
								sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
							/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,0) as wComm,
					round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END))  
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull(ra.wDrinkRate,0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wDrinkShare,
					round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) 
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull(ra.wDrinkRate,0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wDrinkNonShare,				 			
					r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
					null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
					1 as wCommDeductPriority, r.wIsLocalCapital, r.wShowType
				From #sRollList r
					INNER JOIN #sRateList ra
						ON r.wCompNo = ra.wCompNo
							AND r.wRollTypeCode = ra.wRollTypeCode
							AND (
								(
									(
										r.wPlayType = ra.wPlayType
										AND r.wChipCode = ra.wChipCode
										AND r.wCurr = ra.wCurrCode
										)
									AND r.wCompNo IN (
										SELECT mc.wCompNo
										FROM dbo.mCompany mc
										WHERE mc.wLocationGrp IN ('philip01', 'philip02') /*是馬尼拉區的CompNo*/
										)
									)
								OR r.wCompNo IN (
									SELECT mc.wCompNo
									FROM dbo.mCompany mc
									WHERE mc.wLocationGrp NOT IN ('philip01', 'philip02') /*不是馬尼拉區的CompNo*/
									)
								)
							AND r.wAgentCodeIn = ra.wAgentCodeIn
							And isnull(ra.wType,'')=''
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
					Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
				Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType
	END
	ELSE BEGIN
		Insert into #sCommListDtl
			Select r.wCompNo, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) as wFxRateCurrToLocal,
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) as wFxRateDivideCurrToLocal,	
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wCommRate ELSE r.wCommRate END),0)), 
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wDrinkRate ELSE 0 END),0)),
					sum(r.wRolling) as wRollingOrg,
					(CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 					
						sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) as wCommOrg,
					sum((CASE WHEN r.wDrinkGrp = 0 And r.wShowType='' THEN 
							isnull(ra.wDrinkRate,0) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
					sum((CASE WHEN r.wDrinkGrp = 1 And r.wShowType='' THEN 
							isnull(ra.wDrinkRate,0) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,
					round(sum(r.wRolling)
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wRolling,
					round((CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 
								sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
							/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,0) as wComm,
					round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END))  
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull(ra.wDrinkRate,0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wDrinkShare,
					round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) 
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull(ra.wDrinkRate,0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wDrinkNonShare,				 			
					r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
					null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
					1 as wCommDeductPriority, r.wIsLocalCapital, r.wShowType
				From #sRollList r
					inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''
					INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
					Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
				WHERE 
					wLocationGrp NOT IN ('philip01','philip02')
				Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType

		--SELECT * FROM #sCommListDtl
	
		Insert into #sCommListDtl
			Select r.wCompNo, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,  r.wPlayType,r.wChipCode,r.wCurr, r.wCustType, ccc.wCurrCode as wCurrCodeLocal, 
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END) END),0)) as wFxRateCurrToLocal,
					max(isnull((CASE WHEN r.wCurr=ccc.wCurrCode THEN 1 ELSE 
						(CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END) END),0)) as wFxRateDivideCurrToLocal,	
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wCommRate ELSE r.wCommRate END),0)), 
					max(isnull((CASE WHEN r.wShowType='' THEN ra.wDrinkRate ELSE 0 END),0)),
					sum(r.wRolling) as wRollingOrg,
					(CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 					
						sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) as wCommOrg,
					sum((CASE WHEN r.wDrinkGrp = 0 And r.wShowType='' THEN 
							isnull(ra.wDrinkRate,0) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
					sum((CASE WHEN r.wDrinkGrp = 1 And r.wShowType='' THEN 
							isnull(ra.wDrinkRate,0) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,
					round(sum(r.wRolling)
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wRolling,
					round((CASE WHEN r.wShowType ='' THEN sum(r.wRolling) * isnull(max(ra.wCommRate),0) ELSE 
								sum((CASE WHEN ra.wLvlAgentCodeIn = r.wAgentCodeIn THEN r.wComm ELSE 0 END)) END) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
							/ (CASE WHEN r.wCustType ='Y' THEN 2 ELSE 1 END) ---- 韓國華克-雙重身份 (佣金 除 2)
						,0) as wComm,
					round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END))  
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull(ra.wDrinkRate,0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wDrinkShare,
					round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) 
							* isnull(max((CASE WHEN r.wShowType='' THEN isnull(ra.wDrinkRate,0) ELSE 0 END)),0)) 
							* isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDaily ELSE cu.wFxRate END)),1)
							/ isnull(max((CASE WHEN r.wIsLocalCapital='Y' Or r.wCurr!=ccc.wCurrCode THEN cu.wFxRateDivideDaily ELSE cu.wFxRateDivide END)),1)
						,0) as wDrinkNonShare,				 			
					r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
					null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD,
					1 as wCommDeductPriority, r.wIsLocalCapital, r.wShowType
				From #sRollList r
					INNER Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode 
								And r.wPlayType=ra.wPlayType And r.wChipCode=ra.wChipCode And r.wCurr=ra.wCurrCode
								And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''
					INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
					Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = ccc.wCurrCode--@sLocationCurrCode
				WHERE 
							wLocationGrp IN ('philip01','philip02')
				Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr,r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType

	END

	-- Update HKD Settle's FxRate
	
	--Remark By Thomas  For 綜合糧單 --------------------------
	--IF @sIsOversea = 'Y' BEGIN

		-- ** 如海外, 當地現金Rolling (eRollTranDtl-wIsLocalCapital='Y'), commission 用當地rate, 同時要扣澳門Rate佣金先
		Update cd Set wSettleCurrCode='HKD', 
					  wFxRateCurrToHKD=(CASE WHEN wIsLocalCapital='Y' THEN isnull(cu.wFxRateDaily,1) ELSE isnull(cu.wFxRate, 1) END), 
					  wFxRateDivideCurrToHKD=(CASE WHEN wIsLocalCapital='Y' THEN isnull(cu.wFxRateDivideDaily, 1) ELSE isnull(cu.wFxRateDivide, 1) END)
			From #sCommListDtl cd
				LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo
				Inner Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = cd.wAgentCodeIn  AND lc.wLocationGrp = s.wLocationGrp
				Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD' 
				
		-- Update wFxRateCurrToHKD using currenct Location FxRate if upper settle Currency is HKD but downline settle currency is local currency (for oversea)
		-- ** 如海外, eg. 澳洲佣金, 如上線出港幣而下線出澳幣, 果部份Commission 要用當地rate to hkd, 同時要扣澳門Rate佣金先 (wCommDeductPriority default is 1)
		-- Problem: if not Local Cash, but settle CurrCode is not hkd, (use suncity rate [RMB to PHP], if upper is hkd and downline is settle at php, then to settle curr use 當日 rate ??)
		Update cd Set wCommDeductPriority=3, wFxRateCurrToHKD=isnull(cug.wGlobalPointFxRate, 1), wFxRateDivideCurrToHKD=1
			From #sCommListDtl cd
				LEFT JOIN #sLocCompList lc ON cd.wCompNo = lc.wCompNo
				Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = cd.wDnAgentCodeIn AND lc.wLocationGrp = s.wLocationGrp
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = cd.wCompNo
				Left Join #sCurrList cug on cug.wCurr=ccc.wCurrCode And cug.wToCurr=cd.wSettleCurrCode
			Where cd.wSettleCurrCode='HKD' And s.wAgentCodeIn is null
	--END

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
		IF ((SELECT COUNT(*) FROM eAgentCommDrinkDtl WHERE wAgentCodeIn = @pAgentCodeIn AND wYearMth = @sYear+@sMonth) > 0)
		BEGIN
			DELETE eAgentCommDrinkDtl
			WHERE wAgentCodeIn = @pAgentCodeIn AND wYearMth = @pYearMth
		END 
		INSERT INTO dbo.eAgentCommDrinkDtl (
			wCompNo,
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
			wShowType
			)
		SELECT --wRID,
			cld.wCompNo,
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
			cld.wShowType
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

		goto SPReturn
	END
--select 1,* from #sCommListDtl order by wAgentCodeIn; goto spreturn;
-- select c.wDnAgentCodeIn, m.wAgentCode, m.wCName  from @CommListDtl c Left Join mAgent m on m.wAgentCodeIn=c.wDnAgentCodeIn
--		Where c.wAgentCodeIn is null Group by c.wDnAgentCodeIn, m.wAgentCode, m.wCName
-- return;
/********************/

	-- Commission List
	Insert into #sCommList
		Select r.wCompNo, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wCurrCodeLocal, 
				r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal,
				sum((CASE WHEN r.wBonusType != 'BONUS' THEN r.wRollingOrg ELSE 0 END)) as wRollingOrg,
				sum(r.wCommOrg) as wCommOrg,
				sum(r.wDrinkShareOrg) as wDrinkShareOrg,
				sum(r.wDrinkNonShareOrg) as wDrinkNonShareOrg,
				sum((CASE WHEN r.wBonusType != 'BONUS' THEN r.wRolling ELSE 0 END)) as wRolling,
				round(sum(r.wComm),0) as wComm,
				round(sum(r.wDrinkShare),0) as wDrinkShare,
				round(sum(r.wDrinkNonShare),0) as wDrinkNonShare,
				0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 0 as wCommExternalExpSettle,
				0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
				0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
				0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
				r.wDrinkGrp, '' as wAllowToUse, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, r.wShowType,
				r.wCommDeductPriority, null as wDrinkDeductPriority,CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END,CASE WHEN r.wIsLocalCapital='Y' THEN 'D' ELSE 'M' END
			From #sCommListDtl r
			INNER JOIN dbo.mCompany mc ON r.wCompNo  = mc.wCompNo
			Where r.wAgentCodeIn is not null
			Group by r.wCompNo, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wCurrCodeLocal, 
					 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, wShowType, wCommDeductPriority,CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END,r.wIsLocalCapital
	
--SELECT * from #sCommListDtl;
--SELECT * from #sCommList;return;	
--select * from #sCommList where wDrinkShare <0 or wDrinkNonShare<0 order by wAgentCodeIn
/********************/
--SELECT * FROM #sCommListDtl RETURN
	--------------------------------------------------------------------------------------
	/***************************************************
	step 01  -> 積分表- Get All Points (贈送積分, Free Expense, 前累積分, 當月積分, Import 馬尼拉,澳門積分[for oversea])
				** 扣積分Priority: 贈送積分> Free Expense> 前累積分> 當月積分> Import 馬尼拉,澳門積分
				** 扣消費Priority: 前欠消費> 前欠卡消費> 本月消費> 本月卡消費
				** 贈送積分在海外1對1扣, Import 馬尼拉,澳門積分在海外8拆使用
	****************************************************/
	-- Get 贈送積分 (暫時只有澳門有)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,wLocationGrp)
		Select 1 as wPriority, 'BONUS_POINT', bp.RowID as wRecordRID, bp.wCompNo as wCompNo, 
				bp.wAgentCodeIn, lc.wCurrCode as wCurrCode, 1 as wFxRate, @sYear+@sMonth as wExpirePeriod,
				bp.wPoints as wDrinkGlobal_Org, 0 as wDrinkShare_Org, 0 as wDrinkNonShare_Org,
				(bp.wPoints * (CASE WHEN ccc.wCurrCode != 'mac01' THEN cug.wGlobalPointFxRate ELSE 1 END)) as wDrinkGlobal, 
				0 as wDrinkShare, 0 as wDrinkNonShare,
				0 as wDrinkGlobalSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, 0 as wDrinkToCashRate, null as wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse, 
				(CASE WHEN @pLocationGrp != 'mac01' THEN cug.wGlobalPointFxRate ELSE 1 END) as wPointFxRate, 1 as wDeductRatio,CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END
			From eBonusPoints bp
				inner Join (Select * from mCompany Where wLocationGrp='mac01') lc on lc.wCompNo = bp.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = bp.wAgentCodeIn
				
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = bp.wCompNo
				Left Join #sCurrList cug on cug.wCurr=lc.wCurrCode And cug.wToCurr=ccc.wCurrCode
			WHERE  bp.wYearMth >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or bp.wAgentCodeIn=@pAgentCodeIn)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			
	-- Get Free Expense (Get from #sExpSummaryList)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,wLocationGrp)
		Select 2 as wPriority, 'FREE_POINT', e.wRID as wRecordRID, e.wCompNo as wCompNo, 
				e.wAgentCodeIn, lc.wCurr as wCurrCode, isnull(wFxRateHKD, 1) as wFxRate, null as wExpirePeriod,
				0 as wDrinkGlobal_Org, wExpShare_Org * -1 as wDrinkShare_Org, wExpNonShare_Org * -1 as wDrinkNonShare_Org,
				0 as wDrinkGlobal, wExpShare * -1 as wDrinkShare, wExpNonShare * -1 as wDrinkNonShare,
				0 as wDrinkGlobalSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, 0 as wDrinkToCashRate, lc.wDrinkGrp as wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, lc.wCurr as wDrinkCurr, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio,e.wLocationGrp
			From #sExpSummaryList e
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				
				Left Join #sLineGrpLst g on g.wLineGrp In (a.wLineGrp, a.wViewGrp)
			WHERE e.wType='CUR_EXP' And e.wFreeExp = 'Y'

	-- 前累積分 And Import 馬尼拉,澳門積分[for oversea], if oversea is Y, then Add Macau 共用 drink to list (Get From #sBFDrinkList)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,wLocationGrp)
		Select (CASE WHEN wType = 'BF_POINT' THEN 3 ELSE 5 END) as wPriority,  --- BF_POINT, IMPORT_POINT
				wType, b.wRID, b.wCompNo as wCompNo, b.wAgentCodeIn, b.wCurrCode, b.wFxRate, b.wExpirePeriod, 
				0 AS wDrinkGlobal_Org, b.wBFDrinkShare_Org as wDrinkShare_Org, b.wBFDrinkNonShare_Org as wDrinkNonShare_Org,
				0 as wDrinkGlobal, b.wBFDrinkShare as wDrinkShare, b.wBFDrinkNonShare as wDrinkNonShare, 
				0 as wDrinkGlobalSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, 0 as wDrinkToCashRate, b.wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, b.wDrinkCurr as wDrinkCurr, wGlobalUse as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio,b.wLocationGrp
			From #sBFDrinkList b

	-- 當月積分
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkToCashRate, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,wLocationGrp)
		SELECT 4 as wPriority, 'CURRENT_POINT', b.wRID, b.wCompNo, b.wAgentCodeIn, b.wCurrCodeLocal, b.wFxRateCurrToHKD, 
				(CASE WHEN b.wDrinkGrp = 0 THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod,
				0 as wDrinkGlobal_Org, b.wDrinkShareOrg as wDrinkShare_Org, b.wDrinkNonShareOrg as wDrinkNonShare_Org,
				0 as wDrinkGlobal, b.wDrinkShare, b.wDrinkNonShare, 0 as wDrinkGlobalSettle, b.wDrinkShareSettle, b.wDrinkNonShareSettle,
				(CASE WHEN b.wDrinkGrp = 0 THEN wDrinkToCash ELSE 0 END) as wDrinkShareToCash,
				(CASE WHEN b.wDrinkGrp = 1 THEN wDrinkToCash ELSE 0 END) as wDrinkNonShareToCash,
				0 as wDrinkToCashRate,
				b.wDrinkGrp, null as wSettleRID, b.wAllowToUse, b.wCurrCodeLocal, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio,wLocationGrp
			From #sCommList b			
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0,1)>0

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
	-- Add Record which have (BF Drink, Current Exp, Bonus Points) but no Rolling
	
	Insert into #sCommList
		Select b.wCompNo, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType,'' AS wTableType,'' AS wChipCode, ccc.wCurrCode as wCurrCode, '' as wCustType,
			ccc.wCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, 
			0 as wRollingOrg, 0 as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
			0 as wRolling, 0 as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare,
			0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 0 as wCommExternalExpSettle,
			0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
			0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
			0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
			0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
			0 as wDrinkGrp, '' as wAllowToUse, 
			(CASE WHEN s.wAgentCodeIn is not null THEN 'HKD' ELSE null END) as wSettleCurrCode,
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRate ELSE null END) as wFxRateCurrToHKD, 
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRateDivide ELSE null END) as wFxRateDivideCurrToHKD, '' as wShowType,
			1 as wCommDeductPriority, null as wDrinkDeductPriority,b.wLocationGrp,'M'
		From 
			(Select distinct wLocationGrp,wCompNo, wAgentCodeIn From #sBFDrinkList
				union
				Select distinct wLocationGrp,wCompNo, wAgentCodeIn From #sExpSummaryList Where wType='CUR_EXP'
				union
				Select distinct wLocationGrp,wCompNo, wAgentCodeIn From #sPointSummaryList Where wType='BONUS_POINT') as b
			Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = b.wAgentCodeIn AND s.wLocationGrp = b.wLocationGrp
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = b.wCompNo
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'
			Left Join #sCommList r on r.wAgentCodeIn=b.wAgentCodeIn AND r.wLocationGrp = b.wLocationGrp
		Where r.wAgentCodeIn is null
--Select * from #sCommList;return;
--select getdate(), 12

	---------------------------------------------------------------------------------
	/*
		1. Current Drink to Next Month (base on Drink Period Setting)
		2. if have free expense then change to drink
	*/
	--- Get Drink Period Setting
	Insert into #sSettleSet
		Select s.wCompNo, s.wAgentCodeIn, max(s.wDrinkPeriod), max(s.wDrinkStatus)
			From #sCommList c 
				inner join eSettleItemSet s on s.wCompNo=c.wCompNo And s.wAgentCodeIn=c.wAgentCodeIn
			Where s.wRollTypeCode ='C' And s.wType='I' And s.wDrinkStatus ='C'
				And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
			Group by s.wCompNo, s.wAgentCodeIn
		Union All
		Select s.wCompNo, '', max(wDrinkPeriod), 'O' 
			From eSettleItemSet s
				inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			Where s.wRollTypeCode ='C' And s.wType='D'
				And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
				And wLineGrp=@pLineGrp					
			Group by s.wCompNo

	---	Apply Individual Setting (for free Expense, Current Drink)
	Update p Set wExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
		From #sPointSummaryList p
			inner join #sSettleSet s on s.wCompNo = p.wCompNo And p.wAgentCodeIn = s.wAgentCodeIn
		Where s.wAgentCodeIn !='' And p.wType In ('FREE_POINT', 'CURRENT_POINT')

	---	Apply Default Setting which have no individual Setting (for free Expense, Current Drink)
	Update p Set wExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112) 
		From #sPointSummaryList p
			inner join #sSettleSet s on s.wCompNo = p.wCompNo
		Where s.wAgentCodeIn ='' And isnull(p.wExpirePeriod,'')='' And p.wType In ('FREE_POINT', 'CURRENT_POINT')	

	---------------------------------------------------------------------------------	
	--- Update Allow to Use base on Settlement Other Setting 
	--  (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth, but current Expire can deduct) 
	Update p Set wAllowToUse = 'Y' From #sPointSummaryList p
	Update p Set wAllowToUse = (CASE WHEN isnull(ss.wValue,0) = 0 Or (isnull(ss.wValue,0) = 1 And p.wExpirePeriod = @pYearMth) THEN 'Y' ELSE 'N' END)
		From #sPointSummaryList p Left Join #sSpecialSetting ss on ss.wAgentCodeIn=p.wAgentCodeIn And ss.wSetCode='DK_NoDeCardExp'
/*	
	Select * from #sSettleSet;
	Select * from #sPointSummaryList Where isnull(wExpirePeriod,'')=''; goto SPReturn;
*/
--select getdate(), 13;

	UPDATE #sExpSummaryList SET wLocationGrp = 'philip02' WHERE wLocationGrp  = 'philip01'
	UPDATE #sPointSummaryList SET wLocationGrp = 'philip02' WHERE wLocationGrp  = 'philip01'
	UPDATE #sBFDrinkList SET wLocationGrp = 'philip02' WHERE wLocationGrp  = 'philip01'
	
	DECLARE @sLoopCount INT ,@sLoopStart INT ,@sLoopDtlCount INT,@sLoopDtlStart INT, @sLoopDeductPriority INT

	--------------------------------------------------------------------------------------	
	/***************************************************
	Step 03 -> negative Card Expense Clear positive card Expense 
			   (no need to round point)
	****************************************************/
	-- Process negative Card Expense Clear positive card Expense
	Declare @sGExpRid bigint, @sGExpCompNo int, @sGExpAgentCodeIn varchar(14), @sGExpShare NUMERIC(18,4), @sGExpNonShare NUMERIC(18,4)
	Declare @sExpRid bigint, @sExpCompNo int, @sExpAgentCodeIn varchar(14), @sExpShare NUMERIC(18,4)
	Declare @sExpNonShare NUMERIC(18,4), @sExpDrinkGrp int
	Declare @sGExpShareRemain NUMERIC(18,4), @sGExpNonShareRemain NUMERIC(18,4), @sGExpDrinkGrp INT,@sGExpLocationGrp VARCHAR(15)
	---
	
		;WITH cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp ,wLocationGrp
				From #sExpSummaryList esl

			Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp,wLocationGrp
		)		
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wExpShare,wNonExpShare)
		SELECT ROW_NUMBER() OVER(ORDER BY wRid),b.wRID, b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp , (b.wExpShare - b.wExpShareSettle), 
				(b.wExpNonShare - b.wExpNonShareSettle)
			From #sExpSummaryList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp AND b.wLocationGrp = e.wLocationGrp
			Where b.wType='CUR_EXP' And b.wFreeExp='N' And wExpGroup = 'UO' And (b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle)<0
		SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
		SET @sLoopStart = 1
		SET @sLoopDtlCount = 0
		SET @sLoopDtlStart = 1

--OPEN gexp_cursor;
--	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp,@sGExpLocationGrp
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sGExpRid = wRID,  @sGExpAgentCodeIn = wAgentCodeIn, 
				@sGExpShare = wExpShare, @sGExpNonShare = wNonExpShare, @sGExpDrinkGrp = wDrinkGrp ,@sGExpLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart

		Set @sGExpShareRemain = @sGExpShare * -1;
		Set @sGExpNonShareRemain = @sGExpNonShare * -1;
		-----				
		--DECLARE exp_cursor CURSOR FOR
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wRid), wRID, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpSummaryList e
				Where e.wAgentCodeIn = @sGExpAgentCodeIn And e.wDrinkGrp = @sGExpDrinkGrp 
					  And e.wType='CUR_EXP' And e.wFreeExp='N' And e.wExpGroup = 'UO'
					  AND wLocationGrp  = @sGExpLocationGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		--OPEN exp_cursor;
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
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
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;

	END;
	
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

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
	
		;WITH cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp ,wLocationGrp
				From #sExpSummaryList 
			Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp,wLocationGrp
		)		
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wExpShare,wNonExpShare)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wPriority, b.wExpirePeriod),b.wRID, b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp , (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp AND b.wLocationGrp  = e.wLocationGrp
			Where b.wType = 'FREE_POINT' And (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle) > 0
			Order by b.wPriority, b.wExpirePeriod
	
	--FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp,@sGExpLocationGrp
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1
	--WHILE @@FETCH_STATUS = 0
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT @sGExpRid = wRID,  @sGExpAgentCodeIn = wAgentCodeIn, @sGExpShare = wExpShare, @sGExpNonShare = wNonExpShare, 
			@sGExpDrinkGrp = wDrinkGrp ,@sGExpLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sGExpShareRemain = @sGExpShare;
		Set @sGExpNonShareRemain = @sGExpNonShare;
		-----				
		
			TRUNCATE TABLE #sLoopDtl
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpSummaryList e
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
					AND wLocationGrp  = @sGExpLocationGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl

		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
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
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
Select * from #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0)  Order by wAgentCodeIn;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 ;-- goto SPReturn;
********************/
--select getdate(), 15;

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05  -> Update DeductPriority of Negative Drink base on compare of 積分表 [exclude 贈送積分] - Current Negative Drink
			 -> 贈送積分 - Current Negative Drink (base on wDeductPriority)
			 -> 積分表 [exclude 贈送積分] - Current Negative Drink (can use all type of points)
				* Free Expense, 前累積分, 當月積分, Import 馬尼拉,澳門積分 
				(no need to round point)
	****************************************************/
	-- Process BF Drink Deduct (deduct 飛房first)
	Declare @sBFDrinkRid bigint, @sBFDrinkCompNo int, @sBFDrinkAgentCodeIn varchar(18), @sBFDrinkGlobal NUMERIC(18,4), @sBFDrinkShare NUMERIC(18,4), @sBFDrinkNonShare NUMERIC(18,4)
	Declare @sBFDrinkGlobalRemain NUMERIC(18,4), @sBFDrinkShareRemain NUMERIC(18,4), @sBFDrinkNonShareRemain NUMERIC(18,4), @sBFDrinkGrp INT,@sBFDrinkLocationGrp VARCHAR(15)

	-----------------------------------------------------------------
	-- Update DeductPriority of Negative Drink base on Compare List of 積分表 [exclude 贈送積分] - Current Negative Drink
	-- and find which negative drink remains more, Then bonus point will deduct that type of drink first	
	;With cteCompare as (
		Select e.wAgentCodeIn,e.wLocationGrp, (isnull(e.wExpShare,0) - isnull(p.wDrinkShare,0)) as wOSShare, (isnull(e.wExpNonShare,0) - isnull(p.wDrinkNonShare,0)) as wOSNonShare
			From 
				(Select b.wAgentCodeIn,b.wLocationGrp, sum(b.wDrinkShare- b.wDrinkShareSettle)* -1 as wExpShare, 
						sum(b.wDrinkNonShare - b.wDrinkNonShareSettle)* -1 as wExpNonShare
				 From #sCommList b
				 
				 Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
				 Group by wAgentCodeIn,wLocationGrp) e
			inner join
				(Select wAgentCodeIn,wLocationGrp, Sum(wDrinkShare- wDrinkShareSettle) as wDrinkShare, 
						Sum(wDrinkNonShare- wDrinkNonShareSettle) as wDrinkNonShare	
				 From #sPointSummaryList
				 Where wType In ('FREE_POINT', 'BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT')
					   --And wAgentCodeIn In (Select wAgentCodeIn From #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0)
				 Group by wAgentCodeIn,wLocationGrp) p on p.wAgentCodeIn=e.wAgentCodeIn AND p.wLocationGrp  = e.wLocationGrp
	)
	Update b set wDrinkDeductPriority=(CASE WHEN b.wDrinkGrp = f.wPriorityDrinkGrp THEN 0 ELSE 1 END)
		From #sCommList b
			INNER JOIN dbo.mCompany mc ON b.wCompNo = mc.wCompNo
			Left Join
			(Select *, (CASE WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)<0 THEN 
								(CASE WHEN isnull(wOSShare,0) >= isnull(wOSNonShare,0) THEN 0 ELSE 1 END)	-- if share <0 and non-share <0 and share > non-share [-10 >-20], then share drink first
							WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)>=0 THEN 0					-- if share <0 and non-share >=0, then share drink first
							WHEN isnull(wOSShare,0)>=0 And isnull(wOSNonShare,0)<0 THEN 1					-- if share >=0 and non-share <0, then Non-share drink first	
							ELSE 0 END) as wPriorityDrinkGrp   												-- else share drink first	
				From cteCompare) as f on f.wAgentCodeIn = b.wAgentCodeIn AND f.wLocationGrp  = b.wLocationGrp
		Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0

	-----------------------------------------------------------------

	
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	-- 贈送積分 - Current Negative Drink (base on wDeductPriority)
	
		;WITH cteExp as (
			SELECT wAgentCodeIn,wLocationGrp
			From #sCommList b
			Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
			Group by wAgentCodeIn,wLocationGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,wExpShare)
		SELECT 	ROW_NUMBER() OVER(ORDER BY b.wLocationGrp,b.wPriority, b.wExpirePeriod),b.wRID,  b.wAgentCodeIn,b.wLocationGrp, (b.wDrinkGlobal - b.wDrinkGlobalSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn AND e.wLocationGrp  = b.wLocationGrp
			Where wType = 'BONUS_POINT'
					And (b.wDrinkGlobal - b.wDrinkGlobalSettle) >0
			Order by b.wLocationGrp,b.wPriority, b.wExpirePeriod
	--OPEN bfdk_cursor;
	--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo,@sBFDrinkLocationGrp, @sBFDrinkAgentCodeIn, @sBFDrinkGlobal
	--WHILE @@FETCH_STATUS = 0
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sBFDrinkRid = wRID,  @sBFDrinkAgentCodeIn = wAgentCodeIn, @sBFDrinkGlobal = wExpShare,  
			@sBFDrinkGlobal = wDrinkGrp ,@sBFDrinkLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart

		Set @sBFDrinkGlobalRemain = @sBFDrinkGlobal;

		TRUNCATE TABLE #sLoopDtl
		
		SET @sLoopDtlStart = 1
		-----
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wLocationGrp,wDrinkDeductPriority),wRID, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp 
				From #sCommList e
				Where e.wAgentCodeIn = @sBFDrinkAgentCodeIn
						AND wLocationGrp = @sBFDrinkLocationGrp
					  And (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle)< 0
				Order by wLocationGrp,wDrinkDeductPriority
		--	OPEN exp_cursor;
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		--WHILE @@FETCH_STATUS = 0
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
		SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain= 0) BREAK;	
			IF (@sBFDrinkGlobalRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkGlobalRemain >= @sExpShare) THEN @sExpShare ELSE @sBFDrinkGlobalRemain END);
				Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sDrinkGlobalDeduct * -1) Where wRID = @sExpRid;					
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			---
			ELSE IF (@sBFDrinkGlobalRemain > 0 And @sExpNonShare > 0) 
			BEGIN				
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkGlobalRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sBFDrinkGlobalRemain END);
				Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkGlobalDeduct * -1) Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
Select * from #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare,0)< 0;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wagentcodein ; goto SPReturn;			
*/
--select getdate(), 16;

	
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1
	-----------------------------------------------------------------
	-- 積分表 [exclude 贈送積分] - Current Negative Drink (can use all type of points)
	
		;WITH cteExp as (
			SELECT wAgentCodeIn, b.wDrinkGrp,wLocationGrp
			From #sCommList b
			Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
			Group by wAgentCodeIn, b.wDrinkGrp,wLocationGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wExpShare,wNonExpShare,wDrinkGlobal)
		SELECT 	ROW_NUMBER() OVER(ORDER BY b.wLocationGrp,b.wDrinkGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod),b.wRID, b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp, (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle) , (b.wDrinkGlobal - b.wDrinkGlobalSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp AND e.wLocationGrp  = b.wLocationGrp
			Where wType != 'BONUS_POINT'
					And (b.wDrinkGlobal + b.wDrinkShare + b.wDrinkNonShare - b.wDrinkGlobalSettle - b.wDrinkShareSettle - b.wDrinkNonShareSettle) >0
			Order by b.wLocationGrp,b.wDrinkGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod
		SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
		SET @sLoopStart = 1
		
	--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkAgentCodeIn,@sBFDrinkLocationGrp, @sBFDrinkGlobal, @sBFDrinkShare, @sBFDrinkNonShare, @sBFDrinkGrp
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT @sBFDrinkRid = wRID,  @sBFDrinkAgentCodeIn = wAgentCodeIn, @sBFDrinkShare = wExpShare, @sBFDrinkNonShare = wNonExpShare, 
			@sBFDrinkGrp = wDrinkGrp ,@sBFDrinkLocationGrp = wLocationGrp,@sBFDrinkGlobal = wDrinkGlobal FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sBFDrinkGlobalRemain = @sBFDrinkGlobal;
		Set @sBFDrinkShareRemain = @sBFDrinkShare;
		Set @sBFDrinkNonShareRemain = @sBFDrinkNonShare;
		-----
--		DECLARE exp_cursor CURSOR FOR
	TRUNCATE TABLE #sLoopDtl
	INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT 	ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp 
				From #sCommList e
				Where e.wAgentCodeIn = @sBFDrinkAgentCodeIn And e.wDrinkGrp = @sBFDrinkGrp AND wLocationGrp = @sBFDrinkLocationGrp
					  And (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle) < 0
		--OPEN exp_cursor;
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		
		--WHILE @@FETCH_STATUS = 0
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain + @sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF ((@sBFDrinkShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpShare > 0)
			BEGIN
				-- Only one Drink exist of each process (Share, NonShare or Global)
				-- (if Expense 50, Drink Share 100, Drink Global 0) --> @sDrinkNormalDeduct=50 , @sDrinkGlobalDeduct=0
				-- (if Expense 120, Drink Share 100, Drink Global 0) --> @sDrinkNormalDeduct=100 , @sDrinkGlobalDeduct=0
				-- (if Expense 50, Drink Share 0, Drink Global 100) --> @sDrinkNormalDeduct=0 , @sDrinkGlobalDeduct=50
				-- (if Expense 120, Drink Share 0, Drink Global 100) --> @sDrinkNormalDeduct=0 , @sDrinkGlobalDeduct=100
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sExpShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sExpShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
				---
				Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + ((@sDrinkNormalDeduct + @sDrinkGlobalDeduct) * -1) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkShareRemain = @sBFDrinkShareRemain - @sDrinkNormalDeduct;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;	
			END
			---
			ELSE IF ((@sBFDrinkNonShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare)
												THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sExpNonShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sBFDrinkNonShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare) 
												THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sExpNonShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
				---
				Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + ((@sDrinkNormalDeduct + @sDrinkGlobalDeduct) * -1) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sDrinkNormalDeduct;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
	Select * from #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare,0)< 0;	
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wAgentCodeIn; goto SPReturn;
*/	
--select getdate(), 17;

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05A -> Update DeductPriority of BF expense base on compare of 積分表 [exclude 贈送積分] - BF expense
			 -> 贈送積分 - BF expense (base on wDeductPriority)
			 -> 積分表 [exclude 贈送積分] - BF expense (DrinkGroup must be zero)
			 (need to round point)
	****************************************************/
	-- Update DeductPriority of BF expense base on Compare of 積分表 [exclude 贈送積分] - BF expense
	-- and find which BF expense remains more, Then bonus point will deduct that type of drink first
	;With cteCompare as (
		Select e.wAgentCodeIn,e.wLocationGrp, (isnull(e.wExpShare,0) - isnull(p.wDrinkShare,0)) as wOSShare, (isnull(e.wExpNonShare,0) - isnull(p.wDrinkNonShare,0)) as wOSNonShare
			From 
				(Select wAgentCodeIn,wLocationGrp, sum(wExpShare - wExpShareSettle) as wExpShare, 0 as wExpNonShare
				 From #sExpSummaryList
				 Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup != 'UO'
				 Group by wAgentCodeIn,wLocationGrp) e
			inner join
				(Select wAgentCodeIn,wLocationGrp, Sum(wDrinkShare- wDrinkShareSettle) as wDrinkShare, Sum(wDrinkNonShare- wDrinkNonShareSettle) as wDrinkNonShare	
				 From #sPointSummaryList
				 Where wType In ('FREE_POINT', 'BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT')
				 Group by wAgentCodeIn,wLocationGrp) p on p.wAgentCodeIn=e.wAgentCodeIn AND p.wLocationGrp = e.wLocationGrp
	)
	Update b set wDeductPriority=(CASE WHEN isnull(f.wOSShare,0)<=0 And isnull(f.wOSNonShare,0)<=0 THEN wDrinkGrp			-- eg. <-10 and < -20
									   WHEN	isnull(f.wOSShare,0)> isnull(f.wOSNonShare,0) THEN 0							-- eg. 10 > -20 or 10 > 3
									   WHEN	isnull(f.wOSNonShare,0)> isnull(f.wOSShare,0) THEN 0							-- eg. 10 > -20 or 10 > 3
								  ELSE b.wDrinkGrp END)
		From #sExpSummaryList b
			Left Join
			(Select *, (CASE WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)<0 THEN 
								(CASE WHEN isnull(wOSShare,0) >= isnull(wOSNonShare,0) THEN 0 ELSE 1 END)	-- if share <0 and non-share <0 and share > non-share [-10 >-20], then share drink first
							WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)>=0 THEN 0					-- if share <0 and non-share >=0, then share drink first
							WHEN isnull(wOSShare,0)>=0 And isnull(wOSNonShare,0)<0 THEN 1					-- if share >=0 and non-share <0, then Non-share drink first	
							ELSE 0 END) as wPriorityDrinkGrp   												-- else share drink first	
				From cteCompare) as f on f.wAgentCodeIn = b.wAgentCodeIn AND f.wLocationGrp = b.wLocationGrp			
		Where b.wType='BF_EXP' And (b.wExpShare - b.wExpShareSettle) > 0 And b.wExpGroup != 'UO'

	---------------------------------------------------------------------------------
	
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1
	-- 贈送積分 - BF expense (base on wDeductPriority)
	
		;WITH cteExp as (
			SELECT wAgentCodeIn,wLocationGrp, 0 as wDrinkGrp
				From #sExpSummaryList e
				Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup != 'UO'
			Group by wAgentCodeIn,wLocationGrp
		)
		
	INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGlobal)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wPriority, b.wExpirePeriod),b.wRID, b.wAgentCodeIn,b.wLocationGrp, (b.wDrinkGlobal - b.wDrinkGlobalSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn AND e.wLocationGrp  = b.wLocationGrp
			Where wType = 'BONUS_POINT'
					And (b.wDrinkGlobal - b.wDrinkGlobalSettle) >0
			Order by b.wPriority, b.wExpirePeriod
	
	--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo,@sBFDrinkLocationGrp, @sBFDrinkAgentCodeIn, @sBFDrinkGlobal
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT @sBFDrinkRid = wRID,  @sBFDrinkAgentCodeIn = wAgentCodeIn, @sBFDrinkGlobal = wDrinkGlobal,@sBFDrinkLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sBFDrinkGlobalRemain = @sBFDrinkGlobal;
		-----				
		--DECLARE exp_cursor CURSOR FOR
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID ,wExpShare,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wDeductPriority),wRID, (wExpShare - wExpShareSettle), 0 as wExpNonShare, 0 as wDrinkGrp
				From #sExpSummaryList e
				Where wAgentCodeIn = @sBFDrinkAgentCodeIn AND wLocationGrp  = @sBFDrinkLocationGrp
						And wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup != 'UO'
				Order by wDeductPriority
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
		SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain= 0) BREAK;	
			IF (@sBFDrinkGlobalRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkGlobalRemain >= @sExpShare) THEN @sExpShare ELSE @sBFDrinkGlobalRemain END);
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sDrinkGlobalDeduct Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			---
			--ELSE IF (@sBFDrinkGlobalRemain > 0 And @sExpNonShare > 0) 
			--BEGIN			
			--	SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkGlobalRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sBFDrinkGlobalRemain END);
			--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkGlobalDeduct Where wRID = @sExpRid;
			--	Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
			--	SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			--END
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
Select * from #sExpSummaryList b Where wType='BF_EXP' And wExpShare >0 And wExpShareSettle <>0;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;			
*/

	---------------------------------------------------------------------------------
	-- 積分表 [exclude 贈送積分] - BF expense (DrinkGroup must be zero)
	--DECLARE bfdk_cursor CURSOR FOR
		;WITH cteExp as (
			SELECT wAgentCodeIn,wLocationGrp
				From #sExpSummaryList e
				Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup != 'UO'
			Group by wAgentCodeIn,wLocationGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp,wDrinkGlobal ,wExpShare,wNonExpShare)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wDrinkGrp,b.wLocationGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod),b.wRID, b.wAgentCodeIn, b.wLocationGrp, b.wDrinkGrp ,(b.wDrinkGlobal - b.wDrinkGlobalSettle), (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle)
			From #sPointSummaryList b
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn AND e.wLocationGrp  = b.wLocationGrp
			Where b.wDrinkGrp = 0 And wType != 'BONUS_POINT'
					And (b.wDrinkGlobal + b.wDrinkShare + b.wDrinkNonShare - b.wDrinkGlobalSettle - b.wDrinkShareSettle - b.wDrinkNonShareSettle) >0
			Order by b.wDrinkGrp,b.wLocationGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod
	
	--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkAgentCodeIn,@sBFDrinkLocationGrp, @sBFDrinkGlobal, @sBFDrinkShare, @sBFDrinkNonShare, @sBFDrinkGrp
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sBFDrinkRid = wRID,  @sBFDrinkAgentCodeIn = wAgentCodeIn, @sBFDrinkGlobal = wDrinkGlobal,@sBFDrinkShare = wExpShare, 
				@sBFDrinkNonShare = wNonExpShare, @sBFDrinkGrp = wDrinkGrp ,@sBFDrinkLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sBFDrinkGlobalRemain = @sBFDrinkGlobal;
		Set @sBFDrinkShareRemain = @sBFDrinkShare;
		Set @sBFDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		TRUNCATE TABLE #sLoopDtl
	INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wRid), wRID, (wExpShare - wExpShareSettle), 0 as wExpNonShare, 0 as wDrinkGrp
				From #sExpSummaryList e
				Where wAgentCodeIn = @sBFDrinkAgentCodeIn AND e.wLocationGrp  = @sBFDrinkLocationGrp
					And wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup != 'UO'
		--OPEN exp_cursor;
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
		SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain + @sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF ((@sBFDrinkShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sExpShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sExpShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
				---
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct + @sDrinkGlobalDeduct) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkShareRemain = @sBFDrinkShareRemain - @sDrinkNormalDeduct;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;	
			END	
			---
			--ELSE IF ((@sBFDrinkNonShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpNonShare > 0) 
			--BEGIN
			--	SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare)
			--									THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sExpNonShare ELSE 0 END) --- use Drink Share Deduct
			--									ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sBFDrinkNonShareRemain ELSE 0 END) END);
			--	SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare) 
			--									THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sExpNonShare END) --- use Drink Global Deduct
			--									ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
			--	---
			--	Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct + @sDrinkGlobalDeduct) Where wRID = @sExpRid;				
			--	Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
			--	Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
			--	SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sDrinkNormalDeduct;
			--	SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			--END
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
	Select * from #sExpSummaryList b --Where wType='BF_EXP' And wExpShare >0 And wExpShareSettle <>0;
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;	
*/	

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05B -> Create DrinkCompare List base on BF Card Expense Compare Rule (must have share drink or BFCardExp)
			 -> 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List)
			 (need to round point)
	****************************************************/
	Declare @sDrinkRid bigint, @sDrinkCompNo int, @sDrinkAgentCodeIn varchar(14), @sDrinkGlobal NUMERIC(18,4), @sDrinkShare NUMERIC(18,4), @sDrinkNonShare NUMERIC(18,4)
	Declare @sDrinkShareRemain NUMERIC(18,4), @sDrinkNonShareRemain NUMERIC(18,4), @sDrinkGrp INT,@sDrinkLocationGrp VARCHAR(15)
	-----------------------------------------------------------------
	-- Create DrinkCompare List base on Card Expense Compare Rule (must have share drink or BFCardExp)
	;With ctePoint as (
		Select wAgentCodeIn,wLocationGrp, SUM(wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) as wOutstandDrink
			From #sPointSummaryList
			Where (wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) >0 
					And wAllowToUse='Y' And (wDrinkGrp is null or wDrinkGrp= 0)
			Group by wAgentCodeIn,wLocationGrp
	)
	, cteBFCardExp as (
		Select wAgentCodeIn,wLocationGrp, SUM(wExpShare - wExpShareSettle) as wBFCardExp 
			From #sExpSummaryList
			Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup = 'UO'
			Group by wAgentCodeIn,wLocationGrp
	)
	Insert into #sDrinkCompareList 
			(wLocationGrp,wAgentCodeIn, wTotDrink, wCardExp, wDrinkConvert, wCardExpConvert, wConvertDiff, wIsCardExpRule, wDrinkDeduct, wCardExpDeduct)
		Select c.wLocationGrp,c.wAgentCodeIn, isnull(p.wOutstandDrink,0) as wTotDrink, isnull(e.wBFCardExp,0) as wCardExp,
				---
				round((isnull(p.wOutstandDrink,0) *
						(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wBFCardExp ,0) THEN 1 ELSE @sDeductCardExpRatio END)),0,1) as wDrinkConvert,
				---
				round((isnull(wBFCardExp ,0)/
						(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wBFCardExp ,0) THEN @sDeductCardExpRatio ELSE 1 END)),0,1) as wCardExpConvert, 
				---
				0 as wConvertDiff, 
				(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wBFCardExp ,0) THEN 'Y' ELSE 'N' END) as wIsCardExpRule,
				0 as wDrinkDeduct, 0 as wCardExpDeduct
			From
				(Select wAgentCodeIn,wLocationGrp From #sCommList e  Group by wAgentCodeIn,wLocationGrp) as c  -- use CommList join other tran because it include all agent (have rolling and no rolling)
				Left join ctePoint p on p.wAgentCodeIn=c.wAgentCodeIn AND p.wLocationGrp = c.wLocationGrp
				Left join cteBFCardExp e on e.wAgentCodeIn=c.wAgentCodeIn AND  e.wLocationGrp = c.wLocationGrp
			Where p.wAgentCodeIn is not null And e.wAgentCodeIn is not null

	-- Use Converted Drink - Converted Card Exp, if is Card Exp Rule='Y' (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
	Update #sDrinkCompareList Set wConvertDiff= wDrinkConvert-wCardExpConvert;
	Update #sDrinkCompareList Set wDrinkConvert= round(wTotDrink * @sDeductCardExpRatio,2) ,
			wCardExpConvert=wCardExp, wConvertDiff=round((wTotDrink * @sDeductCardExpRatio)-wCardExp,2),
			wIsCardExpRule=''
		Where wIsCardExpRule='Y' And wConvertDiff<0
	Update #sDrinkCompareList Set wDrinkDeduct=wTotDrink - wConvertDiff, wCardExpDeduct=wCardExp
		Where wConvertDiff >= 0 
	Update #sDrinkCompareList Set wDrinkDeduct=wTotDrink, wCardExpDeduct=wCardExp+wConvertDiff
		Where wConvertDiff < 0 
/*		
	select * from #sDrinkCompareList; goto SPReturn;
*/
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1
	---------------------------------------------------------------------------------
	-- 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List, use Share Drink Only)	
	Declare @sSpAgentCodeIn varchar(14), @sSpDrinkDeduct NUMERIC(18,4), @sSpCardExpDeduct NUMERIC(18,4), @sSpDrinkGrp int
	Declare @sSpDrinkDeductRemain NUMERIC(18,4), @sSpCardExpDeductRemain NUMERIC(18,4),@sSpLocationGrp VARCHAR(15)
	----------------------------------------------------------------
	--DECLARE sep_cursor CURSOR FOR
	INSERT INTO #sLoopAgent(wRowID ,wAgentCodeIn,wLocationGrp,wDrinkDeduct,wCardExpDeduct,wDrinkGrp )
		SELECT ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn),b.wAgentCodeIn,b.wLocationGrp, b.wDrinkDeduct, b.wCardExpDeduct, 0 as wDrinkGrp
			From #sDrinkCompareList b
			Where wDrinkDeduct >0 or wCardExp > 0
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1
	--FETCH NEXT FROM sep_cursor INTO @sSpAgentCodeIn,@sSpLocationGrp, @sSpDrinkDeduct, @sSpCardExpDeduct, @sSpDrinkGrp
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT  @sSpAgentCodeIn = wAgentCodeIn, @sSpDrinkDeduct = wDrinkDeduct, @sSpCardExpDeduct = wCardExpDeduct,@sSpLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sSpDrinkDeductRemain = @sSpDrinkDeduct;
		Set @sSpCardExpDeductRemain = @sSpCardExpDeduct;
-- Select @sSpDrinkDeductRemain,	@sSpCardExpDeductRemain
		----------------------------------------------------
		----- Deduct Point base on DrinkCompareList
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY b.wPriority, b.wExpirePeriod),wRID,(wDrinkGlobal - wDrinkGlobalSettle), (wDrinkShare - wDrinkShareSettle), wDrinkGrp
				From #sPointSummaryList b
				Where wAgentCodeIn = @sSpAgentCodeIn 
						AND wLocationGrp  = @sSpLocationGrp
						AND wAllowToUse ='Y' And (wDrinkGrp is null or wDrinkGrp= 0)
						And (wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) >0 
				Order by b.wPriority, b.wExpirePeriod
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		
		--FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkGlobal, @sDrinkShare, @sDrinkGrp
			
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN
		SELECT @sDrinkRid = wRID, @sDrinkGlobal = wExpShare, @sDrinkShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
--Select @sSpDrinkDeductRemain, @sDrinkGlobal, @sDrinkShare
			IF (@sSpDrinkDeductRemain = 0) BREAK;
			IF (@sSpDrinkDeductRemain > 0 And (@sDrinkGlobal >0 Or  @sDrinkShare >0))
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sSpDrinkDeductRemain >= @sDrinkGlobal + @sDrinkShare) 
												THEN (CASE WHEN (@sDrinkShare > 0) THEN @sDrinkShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sDrinkShare > 0) THEN @sSpDrinkDeductRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sSpDrinkDeductRemain >= @sDrinkGlobal + @sDrinkShare) 
												THEN (CASE WHEN (@sDrinkShare > 0) THEN 0 ELSE @sDrinkGlobal END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sDrinkShare > 0) THEN 0 ELSE @sSpDrinkDeductRemain END) END);
--select @sDrinkNormalDeduct, @sDrinkGlobalDeduct
				---		
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sDrinkRid;
				SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - @sDrinkNormalDeduct - @sDrinkGlobalDeduct;
			END						
			------
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		
		----------------------------------------------------
		----- Deduct Expense base on wCardExpDeduct of #sDrinkCompareList	
		--DECLARE exp_cursor CURSOR FOR
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare )
			SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wExpShare - wExpShareSettle)				
				From #sExpSummaryList
				Where wAgentCodeIn = @sSpAgentCodeIn AND wLocationGrp = @sDrinkLocationGrp
					  And wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0 And wExpGroup = 'UO'
		--OPEN exp_cursor;
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
--select @sSpCardExpDeductRemain
			IF (@sSpCardExpDeductRemain = 0) BREAK;	
			IF (@sSpCardExpDeductRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sSpCardExpDeductRemain >= @sExpShare) THEN @sExpShare ELSE @sSpCardExpDeductRemain END);	
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				SET @sSpCardExpDeductRemain = @sSpCardExpDeductRemain - @sDrinkNormalDeduct;	
			END						
			------
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;

/*
	Select * from #sPointSummaryList Where wDrinkShare<>0 And wDrinkShareSettle=0 Order by wagentcodein	
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wagentcodein	
	Select * From #sExpSummaryList Where wType='BF_EXP' And wExpGroup = 'UO' And wExpShareSettle > 0
	Select * from #sDrinkCompareList; goto SPReturn;
*/

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05C -> Update DeductPriority of Current expense base on compare of 積分表 [exclude 贈送積分] - Current expense
			 -> 贈送積分 - Current expense (base on wDeductPriority)
			 -> 積分表 [exclude 贈送積分] - Current expense (DrinkGroup must be zero)
	****************************************************/
	-- Update DeductPriority of Current expense base on Compare of 積分表 [exclude 贈送積分] - Current expense
	-- and find which Current expense remains more, Then bonus point will deduct that type of drink first
	;With cteCompare as (
		Select e.wAgentCodeIn,e.wLocationGrp, (isnull(e.wExpShare,0) - isnull(p.wDrinkShare,0)) as wOSShare, (isnull(e.wExpNonShare,0) - isnull(p.wDrinkNonShare,0)) as wOSNonShare
			From 
				(Select wAgentCodeIn,wLocationGrp, sum(wExpShare - wExpShareSettle) as wExpShare, sum(wExpNonShare - wExpNonShareSettle) as wExpNonShare
				 From #sExpSummaryList
				 Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO'
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
				 Group by wAgentCodeIn,wLocationGrp) e
			inner join
				(Select wAgentCodeIn,wLocationGrp, Sum(wDrinkShare- wDrinkShareSettle) as wDrinkShare, Sum(wDrinkNonShare- wDrinkNonShareSettle) as wDrinkNonShare	
				 From #sPointSummaryList
				 Where wType In ('FREE_POINT', 'BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT')
				 Group by wAgentCodeIn,wLocationGrp) p on p.wAgentCodeIn=e.wAgentCodeIn AND p.wLocationGrp = e.wLocationGrp 
	)
	Update b set wDeductPriority=(CASE WHEN isnull(f.wOSShare,0)<=0 And isnull(f.wOSNonShare,0)<=0 THEN wDrinkGrp			-- eg. <-10 and < -20
									   WHEN	isnull(f.wOSShare,0)> isnull(f.wOSNonShare,0) THEN 0							-- eg. 10 > -20 or 10 > 3
									   WHEN	isnull(f.wOSNonShare,0)> isnull(f.wOSShare,0) THEN 0							-- eg. 10 > -20 or 10 > 3
								  ELSE b.wDrinkGrp END)
		From #sExpSummaryList b
			Left Join
			(Select *, (CASE WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)<0 THEN 
								(CASE WHEN isnull(wOSShare,0) >= isnull(wOSNonShare,0) THEN 0 ELSE 1 END)	-- if share <0 and non-share <0 and share > non-share [-10 >-20], then share drink first
							WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)>=0 THEN 0					-- if share <0 and non-share >=0, then share drink first
							WHEN isnull(wOSShare,0)>=0 And isnull(wOSNonShare,0)<0 THEN 1					-- if share >=0 and non-share <0, then Non-share drink first	
							ELSE 0 END) as wPriorityDrinkGrp   												-- else share drink first	
				From cteCompare) as f on f.wAgentCodeIn = b.wAgentCodeIn AND f.wLocationGrp = b.wLocationGrp		
		Where b.wType='CUR_EXP' And b.wFreeExp='N' And b.wExpGroup != 'UO'
				And (b.wExpShare + b.wExpNonShare - b.wExpShareSettle - b.wExpNonShareSettle) > 0

	---------------------------------------------------------------------------------
	
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	-- 贈送積分 - Current expense (base on wDeductPriority)
	--DECLARE bfdk_cursor CURSOR FOR
		;WITH cteExp as (
			SELECT wAgentCodeIn,wLocationGrp
				From #sExpSummaryList
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO'
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn,wLocationGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGlobal )
		SELECT ROW_NUMBER() OVER(ORDER BY b.wLocationGrp,b.wPriority, b.wExpirePeriod),b.wRID,b.wAgentCodeIn,b.wLocationGrp, (b.wDrinkGlobal - b.wDrinkGlobalSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn AND b.wLocationGrp = e.wLocationGrp
			Where b.wType = 'BONUS_POINT'
					And (b.wDrinkGlobal - b.wDrinkGlobalSettle) >0
			Order by b.wLocationGrp,b.wPriority, b.wExpirePeriod
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1

	--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkAgentCodeIn,@sBFDrinkLocationGrp, @sBFDrinkGlobal
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sBFDrinkRid = wRID,  @sGExpAgentCodeIn = wAgentCodeIn, @sBFDrinkGlobal = wDrinkGlobal,@sBFDrinkLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sBFDrinkGlobalRemain = @sBFDrinkGlobal;
		-----				
		TRUNCATE TABLE #sLoopDtl
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wDeductPriority),wRID,  (wExpShare - wExpShareSettle) as wExpShare, (wExpNonShare - wExpNonShareSettle) as wExpNonShare, e.wDrinkGrp
				From #sExpSummaryList e
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sBFDrinkAgentCodeIn AND wLocationGrp = @sBFDrinkLocationGrp
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
				Order by wDeductPriority
		--OPEN exp_cursor;
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl	
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
		SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain= 0) BREAK;	
			IF (@sBFDrinkGlobalRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkGlobalRemain >= @sExpShare) THEN @sExpShare ELSE @sBFDrinkGlobalRemain END);
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sDrinkGlobalDeduct Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			---
			ELSE IF (@sBFDrinkGlobalRemain > 0 And @sExpNonShare > 0) 
			BEGIN			
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkGlobalRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sBFDrinkGlobalRemain END);
				Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkGlobalDeduct Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	

/*
Select * from #sExpSummaryList b Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And ((wExpShare >0 And wExpShareSettle <>0) Or (wExpNonShare >0 And wExpNonShareSettle <>0)) order by wAgentCodeIn;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;			
*/
/*
Select 1,* from #sExpSummaryList b Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And ((wExpShare - wExpShareSettle) <>0 Or (wExpNonShare - wExpNonShareSettle) <>0) order by wAgentCodeIn;
*/
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1
	---------------------------------------------------------------------------------
	-- 積分表 [exclude 贈送積分] - Current expense (DrinkGroup must be zero)
	
		;WITH cteExp as (
			SELECT wAgentCodeIn,wLocationGrp, wDrinkGrp
				From #sExpSummaryList
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO'
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wLocationGrp,wDrinkGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wDrinkGlobal,wExpShare,wNonExpShare)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wDrinkGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod),b.wRID,b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp,  (b.wDrinkGlobal - b.wDrinkGlobalSettle), (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp AND e.wLocationGrp  = b.wLocationGrp
			Where wType != 'BONUS_POINT'
					And (b.wDrinkGlobal + b.wDrinkShare + b.wDrinkNonShare - b.wDrinkGlobalSettle - b.wDrinkShareSettle - b.wDrinkNonShareSettle) >0
			Order by b.wDrinkGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod
	--OPEN bfdk_cursor;
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1

	--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkLocationGrp,@sBFDrinkAgentCodeIn, @sBFDrinkGlobal, @sBFDrinkShare, @sBFDrinkNonShare, @sBFDrinkGrp

	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT @sBFDrinkRid = wRID,  @sBFDrinkAgentCodeIn = wAgentCodeIn, @sBFDrinkGlobal =wDrinkGlobal ,@sBFDrinkShare = wExpShare, @sBFDrinkNonShare = wNonExpShare,
		 @sBFDrinkGrp = wDrinkGrp ,@sBFDrinkLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sBFDrinkGlobalRemain = @sBFDrinkGlobal;
		Set @sBFDrinkShareRemain = @sBFDrinkShare;
		Set @sBFDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wExpShare - wExpShareSettle) as wExpShare, (wExpNonShare - wExpNonShareSettle) as wExpNonShare, e.wDrinkGrp
				From #sExpSummaryList e
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sBFDrinkAgentCodeIn And wDrinkGrp = @sBFDrinkGrp AND wLocationGrp = @sBFDrinkLocationGrp
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
		SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain + @sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF ((@sBFDrinkShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sExpShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sExpShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
				---
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct + @sDrinkGlobalDeduct) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkShareRemain = @sBFDrinkShareRemain - @sDrinkNormalDeduct;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;	
			END	
			---
			ELSE IF ((@sBFDrinkNonShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare)
												THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sExpNonShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sBFDrinkNonShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare) 
												THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sExpNonShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
				---
				Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct + @sDrinkGlobalDeduct) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBFDrinkRid;
				SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sDrinkNormalDeduct;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
	Select * from #sExpSummaryList b Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And ((wExpShare >0 And wExpShareSettle <>0) Or (wExpNonShare >0 And wExpNonShareSettle <>0)) order by wAgentCodeIn;
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;	
*/	

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05D -> Create DrinkCompare List base on Current Card Expense Compare Rule (must have share drink or CardExp)
			 -> 積分表(共用)- Current Card expense (Apply Point or Expense deduct base on Deduct List)
			 (need to round point)
	****************************************************/
	-- Create DrinkCompare List base on Card Expense Compare Rule (must have share drink or BFCardExp)
	Truncate Table #sDrinkCompareList
	--
	;With ctePoint as (
		Select wAgentCodeIn, wLocationGrp,SUM(wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) as wOutstandDrink
			From #sPointSummaryList
			Where (wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) >0 
					And wAllowToUse='Y' And (wDrinkGrp is null or wDrinkGrp= 0)
			Group by wAgentCodeIn,wLocationGrp
	)
	, cteCardExp as (
		Select wAgentCodeIn, wLocationGrp,SUM(wExpShare - wExpShareSettle) as wCardExp
			From #sExpSummaryList
			Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' And (wExpShare - wExpShareSettle) > 0
			Group by wAgentCodeIn,wLocationGrp
	)
	Insert into #sDrinkCompareList 
			(wLocationGrp, wAgentCodeIn, wTotDrink, wCardExp, wDrinkConvert, wCardExpConvert, wConvertDiff, wIsCardExpRule, wDrinkDeduct, wCardExpDeduct)
		Select c.wLocationGrp, c.wAgentCodeIn, isnull(p.wOutstandDrink,0) as wTotDrink, isnull(e.wCardExp,0) as wCardExp,
				---
				round((isnull(p.wOutstandDrink,0) *
						(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wCardExp ,0) THEN 1 ELSE @sDeductCardExpRatio END)),0,1) as wDrinkConvert,
				---
				round((isnull(wCardExp ,0)/
						(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wCardExp ,0) THEN @sDeductCardExpRatio ELSE 1 END)),0,1) as wCardExpConvert, 
				---
				0 as wConvertDiff, 
				(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wCardExp ,0) THEN 'Y' ELSE 'N' END) as wIsCardExpRule,
				0 as wDrinkDeduct, 0 as wCardExpDeduct
			From
				(Select wAgentCodeIn,wLocationGrp From #sCommList c  Group by wAgentCodeIn,wLocationGrp) as c  -- use CommList join other tran because it include all agent (have rolling and no rolling)
				Left join ctePoint p on p.wAgentCodeIn=c.wAgentCodeIn AND p.wLocationGrp= c.wLocationGrp
				Left join cteCardExp e on e.wAgentCodeIn=c.wAgentCodeIn AND e.wLocationGrp =c.wLocationGrp 
			Where p.wAgentCodeIn is not null And e.wAgentCodeIn is not null

	-- Use Converted Drink - Converted Card Exp, if is Card Exp Rule='Y' (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
	Update #sDrinkCompareList Set wConvertDiff= wDrinkConvert-wCardExpConvert;
	Update #sDrinkCompareList Set wDrinkConvert= round(wTotDrink * @sDeductCardExpRatio,2) ,
			wCardExpConvert=wCardExp, wConvertDiff=round((wTotDrink * @sDeductCardExpRatio)-wCardExp,2),
			wIsCardExpRule=''
		Where wIsCardExpRule='Y' And wConvertDiff<0
	Update #sDrinkCompareList Set wDrinkDeduct=wTotDrink - wConvertDiff, wCardExpDeduct=wCardExp
		Where wConvertDiff >= 0 
	Update #sDrinkCompareList Set wDrinkDeduct=wTotDrink, wCardExpDeduct=wCardExp+wConvertDiff
		Where wConvertDiff < 0 
/*		
	select * from #sDrinkCompareList; goto SPReturn;
*/

	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	---------------------------------------------------------------------------------
	-- 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List, use Share Drink Only)	
	--DECLARE sep_cursor CURSOR FOR
	INSERT INTO #sLoopAgent(wRowID ,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wDrinkDeduct,wCardExpDeduct)
		SELECT ROW_NUMBER() OVER(ORDER BY wAgentCodeIn),b.wAgentCodeIn,b.wLocationGrp, 0 as wDrinkGrp, b.wDrinkDeduct, b.wCardExpDeduct
			From #sDrinkCompareList b
			Where wDrinkDeduct >0 or wCardExp > 0
	--OPEN sep_cursor;
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1

	--FETCH NEXT FROM sep_cursor INTO @sSpAgentCodeIn,@sSpLocationGrp, @sSpDrinkDeduct, @sSpCardExpDeduct, @sSpDrinkGrp

	
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT  @sSpAgentCodeIn = wAgentCodeIn, @sSpDrinkDeduct = wDrinkDeduct, @sSpCardExpDeduct = wCardExpDeduct, 
			@sSpDrinkGrp = wDrinkGrp ,@sSpLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart

		Set @sSpDrinkDeductRemain = @sSpDrinkDeduct;
		Set @sSpCardExpDeductRemain = @sSpCardExpDeduct;
-- Select @sSpDrinkDeductRemain,	@sSpCardExpDeductRemain
		----------------------------------------------------
		----- Deduct Point base on DrinkCompareList
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wDrinkGlobal - wDrinkGlobalSettle), (wDrinkShare - wDrinkShareSettle), wDrinkGrp
				From #sPointSummaryList b
				Where wAgentCodeIn = @sSpAgentCodeIn 
						AND wLocationGrp = @sSpLocationGrp
						AND wAllowToUse ='Y' And (wDrinkGrp is null or wDrinkGrp= 0)
						And (wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) >0 
				Order by b.wPriority, b.wExpirePeriod
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkGlobal, @sDrinkShare, @sDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
--Select @sSpDrinkDeductRemain, @sDrinkGlobal, @sDrinkShare
			IF (@sSpDrinkDeductRemain = 0) BREAK;
			IF (@sSpDrinkDeductRemain > 0 And (@sDrinkGlobal >0 Or  @sDrinkShare >0))
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sSpDrinkDeductRemain >= @sDrinkGlobal + @sDrinkShare) 
												THEN (CASE WHEN (@sDrinkShare > 0) THEN @sDrinkShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sDrinkShare > 0) THEN @sSpDrinkDeductRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sSpDrinkDeductRemain >= @sDrinkGlobal + @sDrinkShare) 
												THEN (CASE WHEN (@sDrinkShare > 0) THEN 0 ELSE @sDrinkGlobal END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sDrinkShare > 0) THEN 0 ELSE @sSpDrinkDeductRemain END) END);
--select @sDrinkNormalDeduct, @sDrinkGlobalDeduct
				---		
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sDrinkRid;
				SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - @sDrinkNormalDeduct - @sDrinkGlobalDeduct;
			END						
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkGlobal, @sDrinkShare, @sDrinkGrp
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		
		----------------------------------------------------
		----- Deduct Expense base on wCardExpDeduct of #sDrinkCompareList	
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare )
		SELECT 	ROW_NUMBER() OVER(ORDER BY wRid),wRID,(wExpShare - wExpShareSettle)				
				From #sExpSummaryList
				Where wAgentCodeIn = @sSpAgentCodeIn AND wLocationGrp  = @sSpLocationGrp
						And wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' 
						And (wExpShare - wExpShareSettle) > 0
		--OPEN exp_cursor;
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
--select @sSpCardExpDeductRemain
			IF (@sSpCardExpDeductRemain = 0) BREAK;	
			IF (@sSpCardExpDeductRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sSpCardExpDeductRemain >= @sExpShare) THEN @sExpShare ELSE @sSpCardExpDeductRemain END);	
				Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				SET @sSpCardExpDeductRemain = @sSpCardExpDeductRemain - @sDrinkNormalDeduct;	
			END						
			------
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
	Select * from #sPointSummaryList Where wDrinkShare<>0 And wDrinkShareSettle=0 Order by wagentcodein	
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wagentcodein	
	Select * From #sExpSummaryList Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup = 'UO' And wExpShareSettle > 0
	Select * from #sDrinkCompareList; goto SPReturn;
*/

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05E -> 積分表(共用)- Current expense (不共用消費)  [永利用大左, 永利積分唔夠扣, 而通用積分有淨, 就可以用通用積分黎扣永利消費, 單向)
	****************************************************/	
	-- 積分表 [共用] - Current expense (DrinkGroup=1 不共用)

	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	
		;WITH cteExp as (
			SELECT wAgentCodeIn,wLocationGrp, wDrinkGrp
				From #sExpSummaryList
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And wDrinkGrp=1
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wLocationGrp,wDrinkGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wDrinkGrp ,wDrinkGlobal,wExpShare)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wLocationGrp,b.wPriority, b.wAgentCodeIn, b.wExpirePeriod),b.wRID, b.wAgentCodeIn,b.wLocationGrp, b.wDrinkGrp, (b.wDrinkGlobal - b.wDrinkGlobalSettle), (b.wDrinkShare - b.wDrinkShareSettle)
			From #sPointSummaryList b
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn AND e.wLocationGrp = b.wLocationGrp
			Where b.wAllowToUse ='Y' And (b.wDrinkGrp is null or b.wDrinkGrp= 0)
					And (b.wDrinkGlobal + b.wDrinkShare - b.wDrinkGlobalSettle- b.wDrinkShareSettle) >0 
			Order by b.wLocationGrp,b.wPriority, b.wAgentCodeIn, b.wExpirePeriod
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1
	
	--FETCH NEXT FROM dk_cursor INTO @sDrinkLocationGrp, @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkGlobal, @sDrinkShare, @sDrinkGrp

	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sDrinkRid = wRID,  @sDrinkAgentCodeIn = wAgentCodeIn, @sDrinkShare = wExpShare, @sDrinkGlobal = wDrinkGlobal, 
			@sDrinkGrp = wDrinkGrp ,@sDrinkLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart

		Set @sBFDrinkGlobalRemain = @sDrinkGlobal;
		Set @sBFDrinkShareRemain = @sDrinkShare;
		--select @sBFDrinkGlobalRemain, @sBFDrinkGlobalRemain
		-----				
		
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
			SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wExpShare - wExpShareSettle) as wExpShare, (wExpNonShare - wExpNonShareSettle) as wExpNonShare, e.wDrinkGrp
				From #sExpSummaryList e
				Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' 
						AND wAgentCodeIn = @sDrinkAgentCodeIn And wDrinkGrp=1
						AND wLocationGrp  =@sDrinkLocationGrp
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN		
		SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare, @sExpDrinkGrp = wDrinkGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sBFDrinkGlobalRemain + @sBFDrinkShareRemain = 0) BREAK;	
			IF ((@sBFDrinkShareRemain > 0 or @sBFDrinkGlobalRemain > 0) And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare)
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sExpNonShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBFDrinkGlobalRemain >= @sExpNonShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sExpNonShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sBFDrinkGlobalRemain END) END);
				---
				--select @sDrinkNormalDeduct, @sDrinkRid
				Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct + @sDrinkGlobalDeduct) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sDrinkRid;
				SET @sBFDrinkShareRemain = @sBFDrinkShareRemain - @sDrinkNormalDeduct;
				SET @sBFDrinkGlobalRemain = @sBFDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
/*
	Select * from #sExpSummaryList b Where wType='CUR_EXP' And wFreeExp='N' And wExpGroup != 'UO' And wDrinkGrp=1
			And (wExpNonShare >0 Or wExpNonShareSettle <>0) order by wAgentCodeIn;
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;	
*/	

	--------------------------------------------------------------------------------------

/*					 
	Select * from #sCommList e Where (wDrinkShare+ wDrinkNonShare)<0 order by wAgentCodeIn; 
	Select * from #sExpSummaryList Where wType='CUR_EXP' And wExpShareRemain > 0 or wExpShareRemain >0; goto SPReturn;
*/



	---------------------------------------------------------------------------------
	
	Declare @sCommRid bigint, @sCommCompNo int, @sCommAgentCodeIn varchar(18), @sComm NUMERIC(18,4)
	Declare @sCommRemain NUMERIC(18,4), @sPenaltyDeductLimitOn varchar(1), @sPenaltyDeductLimitRemain numeric(18,6)
	Declare @sDeductPenalty numeric(18,6), @sShowCount INT,@sCommLocationGrp VARCHAR(15)
	set @sShowCount=0
	
	/***************************************************
	step 07 -> Update Expense Remain And Negative Drink Remain	(未扣佣金前)	
	****************************************************/
	-- Expense Remain (未扣佣金前)
	Update #sExpSummaryList Set wExpShareRemain = wExpShare - wExpShareSettle,
								wExpNonShareRemain = wExpNonShare - wExpNonShareSettle	
			Where wType='CUR_EXP' And wFreeExp='N'

	-- Negative Drink Remain (未扣佣金前)
	Update #sCommList Set wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
			Where (wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle) < 0
			
	/***************************************************
	step 06   -> Use Global Point to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty
	****************************************************/			
	Declare @sGlobalPointRatio NUMERIC(18,4)
	Declare @sGlobalPointRatioApply NUMERIC(18,4)
	Set @sGlobalPointRatio =0.8;
/*----------------------------
	用Global 積分扣 消費
*/----------------------------
	DECLARE @sLoopAgentCurrCode VARCHAR(3)
	DECLARE @sLoopAgentFxRate NUMERIC(12,6)
	DECLARE @sLoopDtlCurrCode VARCHAR(3)
	DECLARE @sLoopDtlFxRate NUMERIC(12,6)
	DECLARE @sLoopDtlLocationGrp VARCHAR(15)	
	DECLARE @sLoopDtlExpGroup VARCHAR(10)

	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	--- Start Loop
	SET @sLoopDeductPriority = 1	-- 1 - mac and philip02, 2 - Others	
	WHILE @sLoopDeductPriority <= 2
	BEGIN
		TRUNCATE TABLE #sLoopAgent
		;WITH cteExp as (
				Select wAgentCodeIn
				From (
					-- Negative Commission
					SELECT distinct wAgentCodeIn
						From #sCommList b
						Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)< 0
					UNION ALL
					-- Remain Negative Drink
					SELECT distinct wAgentCodeIn
						From #sCommList b
						Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
					UNION ALL
					-- Remain Expense
					SELECT distinct wAgentCodeIn
						From #sExpSummaryList e
						Where wType='CUR_EXP' And wFreeExp='N' And (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
					UNION ALL
					-- Remain BF Expense
					SELECT distinct wAgentCodeIn
						From #sExpSummaryList e
						Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0
					UNION ALL
					-- Penalty
					SELECT distinct wAgentCodeIn
						From #sPenaltyList e
						INNER JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
						Where (wPenalty - wPenaltySettle) >0) as a
				Group by wAgentCodeIn
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wExpShare ,wCurrCode,wFxRate)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wExpirePeriod,b.wLocationGrp,b.wAgentCodeIn),b.wRID, b.wAgentCodeIn,b.wLocationGrp, (wDrinkShare - wDrinkShareSettle),
			b.wCurrCode,isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
				LEFT JOIN #sCurrList cl ON b.wCurrCode = cl.wCurr AND wToCurr = 'HKD'
			Where (wDrinkShare - wDrinkShareSettle)> 0
				AND  b.wType In ('BF_POINT', 'CURRENT_POINT')
				AND b.wLocationGrp IN ('philip02','mac01')
			Order by b.wExpirePeriod, b.wLocationGrp,wAgentCodeIn

		--OPEN dk_cursor;
		SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
		SET @sLoopStart = 1

	--	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommLocationGrp,@sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
		WHILE @sLoopStart <= @sLoopCount  AND @sLoopCount != 0
		BEGIN
			SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wExpShare, 
					@sCommLocationGrp = wLocationGrp ,
					@sLoopAgentCurrCode = wCurrCode ,@sLoopAgentFxRate = wFxRate 
					FROM #sLoopAgent WHERE wRowID = @sLoopStart
			Set @sCommRemain = @sComm;
					
			-----------------------------------------------------
			----- Process Deduct Negative Drink (Use Global Drink)
			IF (@sCommRemain <> 0) BEGIN
				TRUNCATE TABLE #sLoopDtl
					
				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wCurrCode,wFxRate,wLocationGrp)					 
					SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp),wRID, (wDrinkShare - wDrinkShareSettle)* -1, 
							(wDrinkNonShare - wDrinkNonShareSettle) * -1 ,e.wCurr,isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1),wLocationGrp
						From #sCommList e
						LEFT JOIN #sCurrList cl ON e.wCurr = cl.wCurr AND wToCurr = 'HKD'
						Where e.wAgentCodeIn = @sCommAgentCodeIn AND e.wLocationGrp != @sCommLocationGrp
							  AND (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle)< 0
							  AND ((@sLoopDeductPriority =1 And e.wLocationGrp In ('mac01','philip02')) 
									Or (@sLoopDeductPriority =2 And e.wLocationGrp Not In ('mac01','philip02'))
								  )
				SET @sLoopDtlStart = 1
				SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
				--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
				WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
				BEGIN				
					SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare,@sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp = wLocationGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
					SET @sGlobalPointRatioApply = (CASE WHEN @sLoopDtlLocationGrp IN ('mac01','philip02') THEN 1 ELSE @sGlobalPointRatio END)
					---
					IF (@sCommRemain = 0) BREAK;	
					IF (@sCommRemain > 0 And @sExpShare > 0) 
					BEGIN
						SET @sCommRemain = @sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate * @sGlobalPointRatioApply
						SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,0,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,0,1) END);
						Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
						Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1) Where wRID = @sCommRid;
						---
						SET @sCommRemain = @sCommRemain - @sCommDeduct;
						SET @sCommRemain = @sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1) /ISNULL(@sGlobalPointRatioApply,1),0,1)
							WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ExpPoint',@sCommAgentCodeIn,@sLoopAgentCurrCode,  Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1)/ISNULL(@sGlobalPointRatioApply,1),0,1)
							 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
						END

						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint') = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  (ISNULL(@sCommDeduct,0))
							WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint'
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ImpPoint',@sCommAgentCodeIn,@sLoopDtlCurrCode,  (ISNULL(@sCommDeduct,0)),@sLoopDtlLocationGrp,@sCommLocationGrp)
						END
					END		
					----	
					IF (@sCommRemain > 0 And @sExpNonShare > 0) 
					BEGIN
						SET @sCommRemain = @sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate * @sGlobalPointRatioApply
						SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,0,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sCommRemain,0,1) END);
						Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
						Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1) Where wRID = @sCommRid;
						---
						SET @sCommRemain = @sCommRemain - @sCommDeduct;
						SET @sCommRemain = @sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) =1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1)
							WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ExpPoint',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1)* ISNULL(@sLoopDtlFxRate,1)/ISNULL(@sGlobalPointRatioApply,1),0,1)
							 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
						END

						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint') = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
							WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint'
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ImpPoint',@sCommAgentCodeIn,@sLoopDtlCurrCode,  (ISNULL(@sCommDeduct,0)),@sLoopDtlLocationGrp,@sCommLocationGrp)
						END
					END	
					SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
				END;
			
			END
	/********************
	Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn
	Select * from #sCommList Where wComm >0 And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0);return;
	********************/
	
			-----------------------------------------------------
			----- Process Deduct Expense (Use Global Drink)
			-- deduct card expense first
			IF (@sCommRemain <> 0) BEGIN
				TRUNCATE TABLE #sLoopDtl
				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wCurrCode,wFxRate,wExpGroup,wLocationGrp)
					SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp,isnull(wExpGroup, '') desc),wRID, (wExpShare-wExpShareSettle), (wExpNonShare-wExpNonShareSettle),e.wCurrCode,
							isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1),e.wExpGroup, e.wLocationGrp
						From #sExpSummaryList e 
						INNER JOIN #sCurrList cl ON e.wCurrCode = cl.wCurr AND wToCurr= 'HKD'
						Where wType='CUR_EXP' And wFreeExp='N' And wAgentCodeIn = @sCommAgentCodeIn 
								AND e.wLocationGrp != @sCommLocationGrp
								AND (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
								AND ((@sLoopDeductPriority =1 And e.wLocationGrp In ('mac01','philip02')) 
									Or (@sLoopDeductPriority =2 And e.wLocationGrp Not In ('mac01','philip02'))
								    )
						Order by isnull(wExpGroup, '') desc
				SET @sLoopDtlStart = 1
				SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
				--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
				WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
				BEGIN				
					SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare,@sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,
						   @sLoopDtlLocationGrp = wLocationGrp, @sLoopDtlExpGroup = isnull(wExpGroup,'') 
							FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
					SET @sGlobalPointRatioApply = (CASE WHEN @sLoopDtlLocationGrp IN ('mac01','philip02') AND @sLoopDtlExpGroup ='' THEN 1 ELSE @sGlobalPointRatio END)
					---
					IF (@sCommRemain = 0) BREAK;	
					IF (@sCommRemain > 0 And @sExpShare > 0) 
					BEGIN
						SET @sCommRemain = @sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate * @sGlobalPointRatioApply
						SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,0,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,0,1) END);
						Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;					
						Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1) Where wRID = @sCommRid;
						---
						SET @sCommRemain = @sCommRemain - @sCommDeduct;		
						SET @sCommRemain = @sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1) /ISNULL(@sGlobalPointRatioApply,1),0,1)
							 WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ExpPoint',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1) /ISNULL(@sGlobalPointRatioApply,1),0,1)
							 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
						END
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint') = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  (ISNULL(@sCommDeduct,0))
							WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint'
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ImpPoint',@sCommAgentCodeIn,@sLoopDtlCurrCode,  (ISNULL(@sCommDeduct,0)),@sLoopDtlLocationGrp,@sCommLocationGrp)
						END
					END		
					----	
					IF (@sCommRemain > 0 And @sExpNonShare > 0) 
					BEGIN
						SET @sCommRemain = @sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate * @sGlobalPointRatioApply
						SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,0,1) >= @sExpNonShare) THEN @sExpNonShare ELSE Round(@sCommRemain,0,1) END);
						Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sCommDeduct Where wRID = @sExpRid;					
						Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1) Where wRID = @sCommRid;
						---
						SET @sCommRemain = @sCommRemain - @sCommDeduct;	
						SET @sCommRemain = @sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1)
							WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
						END
						ELSE BEGIN						
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ExpPoint',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1) /ISNULL(@sGlobalPointRatioApply,1),0,1)
							 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
						END

						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint') = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
							WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint'
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ImpPoint',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
						END
					END	

					SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
				END;
			END
	/********************	
	Select * from #sExpSummaryList --Where wExpNonShareSettle > 0 or wExpShareSettle >0	
	Select * from #sCommList --Where wCommExpSettle <>0 
	********************/
		
			TRUNCATE TABLE #sLoopDtl
	
			SET @sLoopDtlCount = 0
			SET @sLoopDtlStart = 1

			-----------------------------------------------------
			----- Process Deduct BF Expense (Use Global Drink)
			IF (@sCommRemain <> 0) BEGIN
				--DECLARE exp_cursor CURSOR FOR
				TRUNCATE TABLE #sLoopDtl
				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wCurrCode,wFxRate,wLocationGrp)
					SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp),wRID, (wExpShare - wExpShareSettle),e.wCurrCode,isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1),e.wLocationGrp
						From #sExpSummaryList e
						INNER JOIN #sCurrList cl ON e.wCurrCode = cl.wCurr AND wToCurr= 'HKD'
						Where wAgentCodeIn = @sCommAgentCodeIn AND wLocationGrp != @sCommLocationGrp
							  AND wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0	
							  AND ((@sLoopDeductPriority =1 And e.wLocationGrp In ('mac01','philip02')) 
									Or (@sLoopDeductPriority =2 And e.wLocationGrp Not In ('mac01','philip02'))
								  )
				SET @sLoopDtlStart = 1
				SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
				--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
				WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
				BEGIN				
					SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp = wLocationGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
					SET @sGlobalPointRatioApply = (CASE WHEN @sLoopDtlLocationGrp IN ('mac01','philip02') THEN 1 ELSE @sGlobalPointRatio END)
					---
					IF (@sCommRemain = 0) BREAK;
					IF (@sCommRemain > 0 And @sExpShare > 0) 
					BEGIN
						SET @sCommRemain = @sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate * @sGlobalPointRatioApply
						SET @sCommDeduct = (CASE WHEN (Round(@sCommRemain,0,1) >= @sExpShare) THEN @sExpShare ELSE Round(@sCommRemain,0,1) END);
						Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;					
						Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply,0,1) Where wRID = @sCommRid;
						---
						SET @sCommRemain = @sCommRemain - @sCommDeduct;
						SET @sCommRemain = @sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate /@sGlobalPointRatioApply
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint'  AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1) /ISNULL(@sGlobalPointRatioApply,1),0,1)
							WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpPoint'  AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ExpPoint',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1) /ISNULL(@sGlobalPointRatioApply,1),0,1)
							 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
						END
						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint') = 1 BEGIN 
							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
							WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpPoint'
						END
						ELSE BEGIN
							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
							VALUES
							('H_ImpPoint',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
						END
					END										
					SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
				END;
			END
	/********************	
	--Select * from #sCommList --Where wCommBFExpSettle <>0 	
	********************/	
		
			-----------------------------------------------------
			SET  @sLoopStart =  @sLoopStart + 1;
		END;
		SET  @sLoopDeductPriority =  @sLoopDeductPriority + 1;
	END;


/*----------------------------
step 07a  -> Use Commission to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty
*/----------------------------
	-----------------------------------------------------
	-- Process Commission to deduct Negative Commission> emain Negative Drink> Remain Expense> Remain BF Expense> Penalty

	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1
		
		;WITH cteExp as (
			Select wAgentCodeIn, wLocationGrp
				From (
					-- Negative Commission
					SELECT distinct wAgentCodeIn ,wLocationGrp
						From #sCommList b
						Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)< 0
					UNION ALL
					-- Remain Negative Drink
					SELECT distinct wAgentCodeIn,wLocationGrp
						From #sCommList b
						Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
					UNION ALL
					-- Remain Expense
					SELECT distinct wAgentCodeIn,wLocationGrp
						From #sExpSummaryList e
						Where wType='CUR_EXP' And wFreeExp='N' And (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
					UNION ALL
					-- Remain BF Expense
					SELECT distinct wAgentCodeIn,wLocationGrp
						From #sExpSummaryList e
						Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0
					UNION ALL
					-- Penalty
					SELECT distinct wAgentCodeIn ,wLocationGrp
						From #sPenaltyList e
						INNER JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
						Where (wPenalty - wPenaltySettle) >0
						) as a
				Group by wAgentCodeIn,wLocationGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wComm ,wPenaltyDeductLimitOn)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wAgentCodeIn, b.wCommDeductPriority),b.wRID, b.wAgentCodeIn,b.wLocationGrp, (b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle),
				(CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn 
			From #sCommList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn AND e.wLocationGrp = b.wLocationGrp
				Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn
				 And ss.wSetCode='CM_DePenLimit'
			Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle- wCommExternalExpSettle)> 0
			Order by wAgentCodeIn, wCommDeductPriority
	--OPEN dk_cursor;
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1

--	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommLocationGrp,@sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wComm, 
				@sPenaltyDeductLimitOn = wPenaltyDeductLimitOn,@sCommLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sCommRemain = @sComm;
		-----------------------------------------------------
		----- Process Deduct Negative Commission (Use Comm)
		IF (@sCommRemain <> 0) BEGIN
				TRUNCATE TABLE #sLoopDtl
				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare )
				SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID,  (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle) * -1
					From #sCommList e
					Where e.wAgentCodeIn = @sCommAgentCodeIn AND e.wLocationGrp = @sCommLocationGrp
						  And (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)< 0
			--OPEN exp_cursor;
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			WHILE @sLoopDtlStart <= @sLoopDtlCount 
			BEGIN
			SELECT @sExpRid = wRID, @sExpShare = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;	
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN 
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sCommList Set wCommExpSettle = wCommExpSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommDeduct Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
				END	
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
			
		END
		
		-----------------------------------------------------
		----- Process Deduct Negative Drink (Use Comm)
		IF (@sCommRemain <> 0) BEGIN
			TRUNCATE TABLE #sLoopDtl
					
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare)					 
				SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, (wDrinkShare - wDrinkShareSettle)* -1, 
						(wDrinkNonShare - wDrinkNonShareSettle) * -1 
					From #sCommList e
					Where e.wAgentCodeIn = @sCommAgentCodeIn AND e.wLocationGrp = @sCommLocationGrp
						  And (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle)< 0
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
			WHILE @sLoopDtlStart <= @sLoopDtlCount 
			BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;	
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommDeduct Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
				END		
				----	
				IF (@sCommRemain > 0 And @sExpNonShare > 0) 
				BEGIN
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sCommRemain END);
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommDeduct Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
				END	
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
			
		END
/********************
Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn
Select * from #sCommList Where wComm >0 And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0);return;
********************/
	
		-----------------------------------------------------
		----- Process Deduct Expense (Use Comm)
		-- deduct card expense first
		IF (@sCommRemain <> 0) BEGIN
			TRUNCATE TABLE #sLoopDtl
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare)
				SELECT ROW_NUMBER() OVER(ORDER BY isnull(wExpGroup, '') desc),wRID, (wExpShare-wExpShareSettle), (wExpNonShare-wExpNonShareSettle)
					From #sExpSummaryList e 
					Where wType='CUR_EXP' And wFreeExp='N' And wAgentCodeIn = @sCommAgentCodeIn 
							AND e.wLocationGrp = @sCommLocationGrp
							AND (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
					Order by isnull(wExpGroup, '') desc
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
			WHILE @sLoopDtlStart <= @sLoopDtlCount 
			BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;	
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommDeduct Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sCommDeduct;		
				END		
				----	
				IF (@sCommRemain > 0 And @sExpNonShare > 0) 
				BEGIN
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sCommRemain END);
					Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sCommDeduct Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommDeduct Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sCommDeduct;	
				END	

				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
		END
/********************	
Select * from #sExpSummaryList --Where wExpNonShareSettle > 0 or wExpShareSettle >0	
Select * from #sCommList --Where wCommExpSettle <>0 
********************/
	
		-----------------------------------------------------
		----- Process Deduct BF Expense (Use Comm)
		IF (@sCommRemain <> 0) BEGIN
			--DECLARE exp_cursor CURSOR FOR
			TRUNCATE TABLE #sLoopDtl
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wDrinkGrp)
				SELECT ROW_NUMBER() OVER(ORDER BY wRid),wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)
					From #sExpSummaryList e
					Where wAgentCodeIn = @sCommAgentCodeIn AND wLocationGrp = @sCommLocationGrp
						  And wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0	
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
			WHILE @sLoopDtlStart <= @sLoopDtlCount 
			BEGIN				
				SELECT @sExpRid = wRID, @sExpShare = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;					
					Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + @sCommDeduct Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
				END										
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
		END
/********************	
--Select * from #sCommList --Where wCommBFExpSettle <>0 	
********************/

		-----------------------------------------------------
		----- Process Deduct Penalty (Use Comm)
		IF (@sCommRemain <> 0) BEGIN
			-- Check if penalty deduct limit on
			IF (@sPenaltyDeductLimitOn ='Y') BEGIN
				Select @sPenaltyDeductLimitRemain = isnull(wValue,0)-isnull(wDeductValue,0) From #sSpecialSetting Where wAgentCodeIn = @sCommAgentCodeIn;
				IF @sPenaltyDeductLimitRemain < @sCommRemain BEGIN
					Set @sCommRemain = @sPenaltyDeductLimitRemain;
				END
			END
			--				
			IF (@sCommRemain <> 0) BEGIN
				TRUNCATE TABLE #sLoopDtl
				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare)
					SELECT ROW_NUMBER() OVER(ORDER BY wDeductSeq, wMType),wRID,  (wPenalty - wPenaltySettle)
						From #sPenaltyList e INNER JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
						Where wAgentCodeIn = @sCommAgentCodeIn AND wLocationGrp =@sCommLocationGrp And (wPenalty - wPenaltySettle) >0
						Order by wDeductSeq, wMType
				SET @sLoopDtlStart = 1
				SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
				--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
				WHILE @sLoopDtlStart <= @sLoopDtlCount 
				BEGIN							
				SELECT @sExpRid = wRID, @sExpShare = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
					IF (@sCommRemain = 0) BREAK;
					IF (@sCommRemain > 0 And @sExpShare > 0) 
					BEGIN
						SET @sDeductPenalty = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);;
						SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
						Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sCommDeduct Where wRID = @sExpRid;					
						Update #sCommList Set wCommPenaltySettle = wCommPenaltySettle + @sCommDeduct Where wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - @sCommDeduct;

						--- Check if penalty deduct limit on
						IF (@sPenaltyDeductLimitOn ='Y') BEGIN
							Update #sSpecialSetting Set wDeductValue = wDeductValue + @sDeductPenalty Where wAgentCodeIn = @sExpAgentCodeIn;
						END
					END			
--IF (@sShowCount <5) BEGIN
--	select @sCommDeduct
--	SET @sShowCount = @sShowCount +1
--END
					SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
				END;
				
			END
		END
/********************	
--Select * from #sPenaltyList		
--Select * from #sCommList Where wCommPenaltySettle <>0 
********************/
		
		-----------------------------------------------------
		SET  @sLoopStart =  @sLoopStart + 1;
	END;

--SELECT * from #sCommListDtl Order by wAgentCodeIn;RETURN; 
	
/*
	Select * from #sCommList Order by wAgentCodeIn;goto SPReturn; 
*/


/*----------------------------
	step 07b  -> Use Gobal Commission to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty
	減其他 地區消費 用 佣金 及積分
*/----------------------------

	--SELECT * FROM #sRollCommissionDtlSum RETURN
	
	/*
	用Commission 扣其他地區消費
	*/

	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	
		;WITH cteExp as (
			Select wAgentCodeIn
				From (
					-- Negative Commission
					SELECT distinct wAgentCodeIn
						From #sCommList b
						Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)< 0
					UNION ALL
					-- Remain Negative Drink
					SELECT distinct wAgentCodeIn
						From #sCommList b
						Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
					UNION ALL
					-- Remain Expense
					SELECT distinct wAgentCodeIn
						From #sExpSummaryList e
						Where wType='CUR_EXP' And wFreeExp='N' And (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
					UNION ALL
					-- Remain BF Expense
					SELECT distinct wAgentCodeIn
						From #sExpSummaryList e
						Where wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0
					UNION ALL
					-- Penalty
					SELECT distinct wAgentCodeIn
						From #sPenaltyList e
						INNER JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
						Where (wPenalty - wPenaltySettle) >0) as a
				Group by wAgentCodeIn
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wComm ,wPenaltyDeductLimitOn,wCurrCode,wFxRate)
		SELECT ROW_NUMBER() OVER(ORDER BY b.wLocationGrp,b.wAgentCodeIn, b.wCommDeductPriority),b.wRID, b.wAgentCodeIn,b.wLocationGrp, (b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle - b.wCommExternalExpSettle),
				(CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn ,b.wCurr,
				(CASE WHEN wFxRateType = 'M' THEN ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ELSE isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1) END)
			From #sCommList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn 
				LEFT  JOIN #sCurrList cl ON b.wCurr = cl.wCurr AND wToCurr = 'HKD'
				Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn
				 And ss.wSetCode='CM_DePenLimit'
			Where (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)> 0
			Order by b.wAgentCodeIn, 
				(CASE	WHEN b.wLocationGrp='mac01' THEN 1 
						WHEN b.wLocationGrp='philip02' THEN 2 ELSE 3 END),
					b.wLocationGrp, b.wCommDeductPriority
	--OPEN dk_cursor;
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1

--	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommLocationGrp,@sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
	WHILE @sLoopStart <= @sLoopCount AND @sLoopCount != 0
	BEGIN
		SELECT @sCommRid = wRID,  @sCommAgentCodeIn = wAgentCodeIn, @sComm = wComm, 
				@sPenaltyDeductLimitOn = wPenaltyDeductLimitOn,@sCommLocationGrp = wLocationGrp ,
				@sLoopAgentCurrCode = wCurrCode ,@sLoopAgentFxRate = wFxRate 
				FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sCommRemain = @sComm;
		-----------------------------------------------------
		----- Process Deduct Negative Commission (Use Gobal Comm)
		IF (@sCommRemain <> 0) BEGIN
				TRUNCATE TABLE #sLoopDtl
				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare,wCurrCode,wFxRate,wLocationGrp )
				SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp),wRID,  (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle) * -1,
						e.wCurr,isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1),e.wLocationGrp
					From #sCommList e
					LEFT JOIN #sCurrList cl ON e.wCurr = cl.wCurr AND wToCurr = 'HKD'
					Where e.wAgentCodeIn = @sCommAgentCodeIn AND e.wLocationGrp != @sCommLocationGrp
						  And (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle - wCommExternalExpSettle)< 0
			--OPEN exp_cursor;
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
			BEGIN
				SELECT @sExpRid = wRID, @sExpShare = wExpShare,@sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp = wLocationGrp  FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;	
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN 
					SET @sCommRemain = Round(@sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate,0,1)
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sCommList Set wCommExternalExpSettle = wCommExternalExpSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wCommExternalExpSettle = wCommExternalExpSettle +  Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate ,0,1) Where wRID = @sCommRid;
					---
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
					SET @sCommRemain = Round(@sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate,0,1)
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
					END
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode,  (ISNULL(@sCommDeduct,0)),@sLoopDtlLocationGrp,@sCommLocationGrp)
					END
				END	
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;			
		END
		
		-----------------------------------------------------
		----- Process Deduct Negative Drink (Use Gobal Comm)
		IF (@sCommRemain <> 0) BEGIN
			TRUNCATE TABLE #sLoopDtl
					
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wCurrCode,wFxRate,wLocationGrp)					 
				SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp),wRID, (wDrinkShare - wDrinkShareSettle)* -1, 
						(wDrinkNonShare - wDrinkNonShareSettle) * -1 ,e.wCurr,isnull(cl.wFxRateDaily,1) / isnull(cl.wFxRateDivideDaily,1),e.wLocationGrp
					From #sCommList e
					LEFT JOIN #sCurrList cl ON e.wCurr = cl.wCurr AND wToCurr = 'HKD'
					Where e.wAgentCodeIn = @sCommAgentCodeIn AND e.wLocationGrp != @sCommLocationGrp
						  And (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle)< 0
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
			WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
			BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare,@sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp=wLocationGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;	
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN
					SET @sCommRemain = Round(@sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate,0,1)
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wCommExternalExpSettle = wCommExternalExpSettle + Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate ,0,1) Where wRID = @sCommRid;
					---
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
					SET @sCommRemain = Round(@sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate,0,1)
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) > 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
					END
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
					END
					ELSE BEGIN

						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
					END
				END		
				----	
				IF (@sCommRemain > 0 And @sExpNonShare > 0) 
				BEGIN
					SET @sCommRemain = Round(@sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate,0,1)
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sCommRemain END);
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sCommDeduct * -1) Where wRID = @sExpRid;					
					Update #sCommList Set wCommExternalExpSettle = wCommExternalExpSettle + @sCommDeduct Where wRID = @sCommRid;
					---
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
					SET @sCommRemain = Round(@sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate,0,1)
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate * ISNULL(@sLoopDtlFxRate,1),1),0,1)
						WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
					END

					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
					END
				END	
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
			
		END
/********************
Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn
Select * from #sCommList Where wComm >0 And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0);return;
********************/
	
		-----------------------------------------------------
		----- Process Deduct Expense (Use Gobal Comm)
		-- deduct card expense first
		IF (@sCommRemain <> 0) BEGIN
			TRUNCATE TABLE #sLoopDtl
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wNonExpShare,wCurrCode,wFxRate,wLocationGrp)
				SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp,isnull(wExpGroup, '') Desc),wRID, (wExpShare-wExpShareSettle), (wExpNonShare-wExpNonShareSettle),e.wCurrCode,isnull(c.wFxRateDaily,1) / isnull(c.wFxRateDivideDaily,1),e.wLocationGrp
					From #sExpSummaryList e 
					INNER JOIN #sCurrList c ON e.wCurrCode = c.wCurr AND wToCurr= 'HKD'
					Where wType='CUR_EXP' And wFreeExp='N' And wAgentCodeIn = @sCommAgentCodeIn 
							AND e.wLocationGrp != @sCommLocationGrp
							AND (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
					Order by isnull(wExpGroup, '') desc
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
			WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
			BEGIN				
			SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sExpNonShare = wNonExpShare,@sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp = wLocationGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;	
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN
					SET @sCommRemain = Round(@sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate,0,1)
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;					
					Update #sCommList Set wCommExternalExpSettle = wCommExternalExpSettle + Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate ,0,1) Where wRID = @sCommRid;
					---
					SET @sCommRemain = @sCommRemain - @sCommDeduct;		
					SET @sCommRemain = Round(@sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate,0,1)
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm'AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
					END

					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode, ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
					END
				END		
				----	
				IF (@sCommRemain > 0 And @sExpNonShare > 0) 
				BEGIN
					SET @sCommRemain = Round(@sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate,0,1)
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sCommRemain END);
					Update #sExpSummaryList Set wExpNonShareSettle = wExpNonShareSettle + @sCommDeduct Where wRID = @sExpRid;					
					Update #sCommList Set wCommExternalExpSettle = wCommExternalExpSettle + Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate ,0,1) Where wRID = @sCommRid;
					----
					SET @sCommRemain = @sCommRemain - @sCommDeduct;	
					SET @sCommRemain = Round(@sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate,0,1)
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
					END
					ELSE BEGIN

						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
					END

					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
					END
					ELSE BEGIN

						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
					END
				END	

				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
		END
/********************	
Select * from #sExpSummaryList --Where wExpNonShareSettle > 0 or wExpShareSettle >0	
Select * from #sCommList --Where wCommExpSettle <>0 
********************/
		
		TRUNCATE TABLE #sLoopDtl
		
		SET @sLoopDtlCount = 0
		SET @sLoopDtlStart = 1

		-----------------------------------------------------
		----- Process Deduct BF Expense (Use Gobal Comm)
		IF (@sCommRemain <> 0) BEGIN
			--DECLARE exp_cursor CURSOR FOR
			TRUNCATE TABLE #sLoopDtl
			INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare ,wCurrCode,wFxRate,wLocationGrp)
				SELECT ROW_NUMBER() OVER(ORDER BY e.wLocationGrp),wRID, (wExpShare - wExpShareSettle),e.wCurrCode,isnull(c.wFxRateDaily,1) / isnull(c.wFxRateDivideDaily,1),e.wLocationGrp
					From #sExpSummaryList e
					INNER JOIN #sCurrList c ON e.wCurrCode = c.wCurr AND wToCurr= 'HKD'
					Where wAgentCodeIn = @sCommAgentCodeIn AND wLocationGrp != @sCommLocationGrp
						  And wType='BF_EXP' And (wExpShare - wExpShareSettle) > 0	
			SET @sLoopDtlStart = 1
			SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
			--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
			WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
			BEGIN				
				SELECT @sExpRid = wRID, @sExpShare = wExpShare, @sLoopDtlCurrCode = wCurrCode, @sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp = wLocationGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
				IF (@sCommRemain = 0) BREAK;
				IF (@sCommRemain > 0 And @sExpShare > 0) 
				BEGIN
					SET @sCommRemain = Round(@sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate,0,1)
					SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
					Update #sExpSummaryList Set wExpShareSettle = wExpShareSettle + @sCommDeduct Where wRID = @sExpRid;					
					Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + Round(@sCommDeduct / @sLoopAgentFxRate * @sLoopDtlFxRate ,0,1) Where wRID = @sCommRid;
					---
					SET @sCommRemain = @sCommRemain - @sCommDeduct;
					SET @sCommRemain = Round(@sCommRemain / @sLoopAgentFxRate * @sLoopDtlFxRate,0,1)
					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
					END
					ELSE BEGIN
						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode, Round(ISNULL(@sCommDeduct,0) / ISNULL(@sLoopAgentFxRate,1) * ISNULL(@sLoopDtlFxRate,1),0,1)
						 ,@sCommLocationGrp,@sLoopDtlLocationGrp)
					END

					IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
					END
					ELSE BEGIN

						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
						VALUES
						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
					END
				END										
				SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
			END;
		END
/********************	
--Select * from #sCommList --Where wCommBFExpSettle <>0 	
********************/

		-----------------------------------------------------
		----- Process Deduct Penalty (Use Global Comm)

		--Remark Not Global Commission 還罸息
--		IF (@sCommRemain <> 0) BEGIN
--			-- Check if penalty deduct limit on
--			IF (@sPenaltyDeductLimitOn ='Y') BEGIN
--				Select @sPenaltyDeductLimitRemain = isnull(wValue,0)-isnull(wDeductValue,0) From #sSpecialSetting Where wAgentCodeIn = @sCommAgentCodeIn;
--				IF @sPenaltyDeductLimitRemain < @sCommRemain BEGIN
--					Set @sCommRemain = @sPenaltyDeductLimitRemain;
--				END
--			END
--			--				
--			IF (@sCommRemain <> 0) BEGIN
--				DELETE FROM #sLoopDtl
--				INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare,wCurrCode,wFxRate,wLocationGrp)
--					SELECT ROW_NUMBER() OVER(ORDER BY wLocationGrp),wRID,  (wPenalty - wPenaltySettle),e.wCurrCode,ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1) ,mc.wLocationGrp
--						From #sPenaltyList e INNER JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
--						LEFT JOIN #sCurrList cl ON e.wCurrCodeLocal = cl.wCurr AND wToCurr = 'HKD'
--						Where wAgentCodeIn = @sCommAgentCodeIn AND wLocationGrp !=@sCommLocationGrp And (wPenalty - wPenaltySettle) >0
--						Order by wDeductSeq, wMType
--				SET @sLoopDtlStart = 0
--				SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
--				--FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
--				WHILE @sLoopDtlStart <= @sLoopDtlCount AND @sLoopDtlCount != 0
--				BEGIN							
--				SELECT @sExpRid = wRID, @sExpShare = wExpShare,@sLoopDtlCurrCode = wCurrCode,@sLoopDtlFxRate = wFxRate,@sLoopDtlLocationGrp = wLocationGrp FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
--					IF (@sCommRemain = 0) BREAK;
--					IF (@sCommRemain > 0 And @sExpShare > 0) 
--					BEGIN
--						SET @sCommRemain = @sCommRemain * @sLoopAgentFxRate / @sLoopDtlFxRate
--						SET @sDeductPenalty = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);;
--						SET @sCommDeduct = (CASE WHEN (@sCommRemain >= @sExpShare) THEN @sExpShare ELSE @sCommRemain END);
--						Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sCommDeduct Where wRID = @sExpRid;					
--						Update #sCommList Set wCommPenaltySettle = wCommPenaltySettle + @sCommDeduct Where wRID = @sCommRid;
--						SET @sCommRemain = @sCommRemain - @sCommDeduct;
--						SET @sCommRemain = @sCommRemain *  @sLoopDtlFxRate / @sLoopAgentFxRate

--						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp) = 1 BEGIN 
--							UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm + (ISNULL(@sCommDeduct,0) *  ISNULL(@sLoopDtlFxRate,1) / ISNULL(@sLoopAgentFxRate,1))
--							WHERE wLocationGrp = @sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ExpComm' AND wRelateSettleLocationGrp = @sLoopDtlLocationGrp
--						END
--						ELSE BEGIN
--							INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) VALUES('H_ExpComm',@sCommAgentCodeIn,@sLoopAgentCurrCode,(ISNULL(@sCommDeduct,0) *  ISNULL(@sLoopDtlFxRate,1) / ISNULL(@sLoopAgentFxRate,1)),@sCommLocationGrp,@sLoopDtlLocationGrp)
--						END

--						IF (SELECT COUNT(*) FROM #sRollCommissionDtlSum WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm') = 1 BEGIN 
--						UPDATE #sRollCommissionDtlSum SET wSettleComm = wSettleComm +  ISNULL(@sCommDeduct,0)
--						WHERE wLocationGrp = @sLoopDtlLocationGrp AND wRelateSettleLocationGrp =@sCommLocationGrp AND wAgentCodeIn = @sCommAgentCodeIn AND wTranType = 'H_ImpComm'
--					END
--					ELSE BEGIN

--						INSERT INTO #sRollCommissionDtlSum (wTranType,wAgentCodeIn,wSettleCurrCode,wSettleComm,wLocationGrp,wRelateSettleLocationGrp) 
--						VALUES
--						('H_ImpComm',@sCommAgentCodeIn,@sLoopDtlCurrCode,  ISNULL(@sCommDeduct,0),@sLoopDtlLocationGrp,@sCommLocationGrp)
--					END
--						--- Check if penalty deduct limit on
--						IF (@sPenaltyDeductLimitOn ='Y') BEGIN
--							Update #sSpecialSetting Set wDeductValue = wDeductValue + @sDeductPenalty Where wAgentCodeIn = @sExpAgentCodeIn;
--						END
--					END			
----IF (@sShowCount <5) BEGIN
----	select @sCommDeduct
----	SET @sShowCount = @sShowCount +1
----END
--					SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
--				END;
				
--			END
--		END

------------------------------------------------------------------------------------------------
/********************	
--Select * from #sPenaltyList		
--Select * from #sCommList Where wCommPenaltySettle <>0 
********************/
		
		-----------------------------------------------------
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
	/*
	end
	*/	
	
	---------------------------------------------------------------------------------
	/***************************************************
	step 08  -> Update Expense Remain And Negative Drink Remain	(未扣佣金後)	
	****************************************************/	
	-- Expense Remain (扣佣金後)
	Update #sExpSummaryList Set wExpShareRemain_Final = wExpShare - wExpShareSettle,
								wExpNonShareRemain_Final = wExpNonShare - wExpNonShareSettle	
			Where wType='CUR_EXP' And wFreeExp='N' 
	-- Negative Drink Remain (扣佣金後)
	-- 有可能重有drinktoCash 未扣, 因為宜家果扣消費有分共用,不共用積分, 錦扣哂同drinkgrp 積分同佣金後, 有可能再有用剩gei共用or 不共用積分 drinktoCash, 再扣 (refer ---- Current Drink List)
	Update #sCommList Set wDrinkShare_NegativeRemain_Final = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain_Final = wDrinkNonShare - wDrinkNonShareSettle
			Where round(wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle,0)< 0
/********************	
Select * from #sExpSummaryList Where wType='CUR_EXP' And (wExpShareRemain <> wExpShareRemain_Final) Or (wExpNonShareRemain <> wExpNonShareRemain_Final)
Select * from #sCommList Where (wDrinkShare_NegativeRemain <> wDrinkShare_NegativeRemain_Final) or (wDrinkNonShare_NegativeRemain <> wDrinkNonShare_NegativeRemain_Final); goto SPReturn;   
********************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 09 -> Check BF remain, Current Drink Remain (Expire)
			   remain drink which is expire at current period will Change Drink to Cash
	****************************************************/	
	----- BF Drink to Cash (Get Setting) (Only Share Drink (共用) can change to cash)
	Declare @sDrinkToCashRate NUMERIC(18,4), @sDrinkToCashRate_Share NUMERIC(18,4)
	Select top 1 @sDrinkToCashRate = isnull(s.wDrinkToCashRate,0)/100 , 
				 @sDrinkToCashRate_Share = isnull(s.wDrinkToCashRate_Share,0)/100 
		From eSettleItemSet s
			inner join #sLocCompList lc on lc.wCompNo= s.wCompNo And wDrinkGrp=0
		Where s.wRollTypeCode ='C' And s.wType='D' And (s.wDrinkToCashRate <>0 Or s.wDrinkToCashRate_Share <>0)
			And (s.wEffectYearMth <= @pYearMth And (s.wExpireYearMth = '' Or s.wExpireYearMth >= @pYearMth)) 
			And s.wLineGrp=@pLineGrp
--Select @sDrinkToCashRate, @sDrinkToCashRate_Share

	---- Get Share List
	Insert into #sShareList
		SELECT e.wAgentCodeIn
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

		--Select e.wAgentCodeIn From eCreditTran e 
		--	inner join
		--		(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
		--			Where convert(nvarchar(8), wCurDateTime, 112) <=@sEndDateStr
		--		 Group by wAgentCodeIn) as c
		--		 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
		--	Where e.wCapitalAmt > 0 And Convert(nvarchar(8),e.wCurDateTime, 112) <= @sEndDateStr

	--- Add AgentLevel 1 and (AgentLevel =0 And wagentcode='COMPANY') to Share List
	Insert into #sShareList 	
		Select e.wAgentCodeIn from mAgent e
			Where wAgentLevel=1 And wType ='AGENT' And wAgentCode between 'A' And 'Z' And len(wAgentCode)=1
		Union All
		Select e.wAgentCodeIn from mAgent e
			Where wAgentLevel=0 And wType ='SYS' And wAgentCode='COMPANY'

	----- BF Drink, Current Drink to Cash (Only Share Drink (共用) can change to cash if Expire)
	Update p Set wDrinkShareToCash= (CASE WHEN p.wDrinkGrp =0 And p.wExpirePeriod = @pYearMth
										THEN isnull((wDrinkShare - wDrinkShareSettle) * CASE WHEN wCompNo = 31 THEN 0 ELSE (CASE WHEN s.wAgentCodeIn is not null THEN @sDrinkToCashRate_Share ELSE @sDrinkToCashRate END) END ,0)
										ELSE 0 END),
				 wDrinkToCashRate= CASE WHEN wCompNo = 31 THEN 0 ELSE (CASE WHEN s.wAgentCodeIn is not null THEN @sDrinkToCashRate_Share ELSE @sDrinkToCashRate END) END 
		From #sPointSummaryList p
			Left join #sShareList s on s.wAgentCodeIn=p.wAgentCodeIn
		Where p.wType In ('BF_POINT', 'CURRENT_POINT')

/************
Select * from #sPointSummaryList
Select * from #sPointSummaryList Where wDrinkShareToCash <> 0; goto SPReturn;
*************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 10  -> BF Drink (Expire), 共用 Cur Drink (Expire) Change to DrinkToCash (wDrinkShareToCash) And Deduct Remain IOU Penalty after Commission Deduct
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
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1
	--DECLARE pen_cursor CURSOR FOR
		;WITH cteDrink as (
			SELECT b.wAgentCodeIn,wLocationGrp
				From #sPointSummaryList b
				Where b.wType In ('BF_POINT', 'CURRENT_POINT')
						And b.wDrinkGrp= 0
						And (b.wDrinkShareToCash - b.wDrinkShareToCashSettle) >0
						And wExpirePeriod = @pYearMth
				GROUP by b.wAgentCodeIn,b.wLocationGrp
		)
		INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,	wExpShare)
		SELECT ROW_NUMBER() OVER(ORDER BY wDeductSeq, wMType),e.wRID, e.wAgentCodeIn, mc.wLocationGrp, round(e.wPenalty - e.wPenaltySettle, 0)
			From #sPenaltyList e 
			INNER JOIN dbo.mCompany mc ON e.wCompNo = mc.wCompNo
			inner join cteDrink d on d.wAgentCodeIn = e.wAgentCodeIn AND d.wLocationGrp = mc.wLocationGrp

			Where (e.wPenalty - e.wPenaltySettle) >0
			Order by wDeductSeq, wMType
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1
	--FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
	SELECT @sPenRid = wRID,  @sPenAgentCodeIn = wAgentCodeIn, @sPenalty = wExpShare, @sPenLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sPenRemain = @sPenalty;
		----------------------------------------------------
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare)
			SELECT ROW_NUMBER() OVER(ORDER BY  b.wPriority, b.wExpirePeriod),b.wRID, (b.wDrinkShareToCash - b.wDrinkShareToCashSettle)
				From #sPointSummaryList b 
				Where b.wType In ('BF_POINT', 'CURRENT_POINT') 
						And b.wDrinkGrp= 0 And b.wAgentCodeIn = @sPenAgentCodeIn AND b.wLocationGrp = @sPenLocationGrp
						And (b.wDrinkShareToCash - b.wDrinkShareToCashSettle) >0
						And wExpirePeriod = @pYearMth
				Order by b.wPriority, b.wExpirePeriod
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkAgentCodeIn, @sBFDrinkToCash
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN				
			SELECT @sBFDrinkRid = wRID, @sBFDrinkToCash = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sPenRemain = 0) BREAK;
			IF (@sPenRemain > 0 And @sBFDrinkToCash > 0)
			BEGIN
				SET @sDrinkShareToCashDeduct = (CASE WHEN (@sPenRemain >= @sBFDrinkToCash) THEN @sBFDrinkToCash ELSE @sPenRemain END);							
				Update #sPointSummaryList Set wDrinkShareToCashSettle = wDrinkShareToCashSettle + @sDrinkShareToCashDeduct Where wRID = @sBFDrinkRid;
				Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sDrinkShareToCashDeduct Where wRID = @sPenRid;	
				SET @sPenRemain = @sPenRemain - @sDrinkShareToCashDeduct;
			END						
			------
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		END;
		SET  @sLoopStart =  @sLoopStart + 1;
	END;
	
	--SELECT * FROM #sRollCommissionDtlSum RETURN
	----------------------	
	/* Old Mehtod
	-- Process Deduct Penalty (Use BF Drink (Expire), Cur Drink (Expire), 共用 Import 馬尼拉,澳門 Drink[if oversea] (Expire))	
	Declare @sPenRid bigint, @sPenCompNo int, @sPenAgentCodeIn varchar(18), @sPenalty NUMERIC(18,4)
	Declare @sPenRemain NUMERIC(18,4)
	--
	DECLARE pen_cursor CURSOR FOR
		with cteDrink as (
			SELECT b.wAgentCodeIn
				From #sPointSummaryList b
				Where b.wType In ('BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT')
						And b.wDrinkGrp= 0
						And (b.wDrinkShare - b.wDrinkShareSettle) >0
						And wExpirePeriod = @pYearMth
				GROUP by b.wAgentCodeIn
		)
		SELECT e.wRID, e.wCompNo, e.wAgentCodeIn, round(e.wPenalty - e.wPenaltySettle, 0)
			From #sPenaltyList e 
				inner join cteDrink d on d.wAgentCodeIn = e.wAgentCodeIn
			Where (e.wPenalty - e.wPenaltySettle) >0
			Order by wDeductSeq, wMType
	OPEN pen_cursor;
	FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sPenRemain = @sPenalty;
		----------------------------------------------------
		DECLARE bfdk_cursor CURSOR FOR
			SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkShare - b.wDrinkShareSettle)
				From #sPointSummaryList b 
				Where b.wType In ('BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT') 
						And b.wDrinkGrp= 0 And b.wAgentCodeIn = @sPenAgentCodeIn
						And (b.wDrinkShare - b.wDrinkShareSettle) >0
						And wExpirePeriod = @pYearMth
				Order by b.wPriority, b.wExpirePeriod
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkAgentCodeIn, @sBFDrinkShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sPenRemain = 0) BREAK;
			IF (@sPenRemain > 0 And @sBFDrinkShare > 0)
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sPenRemain >= @sBFDrinkShare) THEN @sBFDrinkShare ELSE @sPenRemain END);							
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sBFDrinkRid;
				Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sDrinkNormalDeduct Where wRID = @sPenRid;	
				SET @sPenRemain = @sPenRemain - @sDrinkNormalDeduct;
			END						
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBFDrinkRid, @sBFDrinkCompNo, @sBFDrinkAgentCodeIn, @sBFDrinkShare
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;		
		----------------------------------------------------
		FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	END;
	CLOSE pen_cursor;
	DEALLOCATE pen_cursor;
	*/

Step_DrinkToCash:
	
	---------------------------------------------------------------------------------
	/***************************************************
	step 11  -> Create MthEndLst, MthEndLst_Bonus
			 -> update BF drink, BF Remain to Next Month, BF Drink to Cash, Drink Remain, Global Point, Free Drink, DrinkRemain, BF Exp, BF Penalty, 
				Expense, Card Expense, Commission to MthEndLst
	****************************************************/
	-- Update Temp Table From #sPointSummaryList
	/*
		#sPointSummaryList - wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShareToCash, wDrinkToCashRate, wExpirePeriod, wAllowToUse
		#sExpSummaryList (wFreeExp='Y') - wDrinkShareSettle, wDrinkNonShareSettle
		#sBFDrinkList (wType In BF_POINT, IMPORT_POINT) - wDrinkShareSettle, wDrinkNonShareSettle, wExpirePeriod,  wBFDrinkShareToCash, wBFDRinkNonShareToCash, wAllowToUse
		#sCommList - wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkToCash, wDrinkToCashRate, wAllowToUse
	*/
	-- Free Expense List
	Update e Set wExpShareSettle = p.wDrinkShareSettle *-1, 
				 wExpNonShareSettle = p.wDrinkNonShareSettle *-1
		From #sExpSummaryList e
			Inner Join #sPointSummaryList p on p.wRecordRID = e.wRID
		Where e.wType='CUR_EXP' And e.wFreeExp = 'Y' And p.wType = 'FREE_POINT'

	-- BF Drink, Import 馬尼拉,澳門 Drink List
	Update e Set wBFDrinkShareSettle = p.wDrinkShareSettle, 
				 wBFDrinkNonShareSettle = p.wDrinkNonShareSettle,
				 wExpirePeriod = p.wExpirePeriod,
				 wBFDrinkShareToCash = p.wDrinkShareToCash,
				 wBFDRinkShareToCashSettle = p.wDrinkShareToCashSettle,
				 wBFDrinkNonShareToCash = p.wDrinkNonShareToCash,
				 wAllowToUse = p.wAllowToUse
		From #sBFDrinkList e
			Inner Join #sPointSummaryList p on p.wRecordRID = e.wRID
	  Where p.wType In ('BF_POINT', 'IMPORT_POINT')

	---- Current Drink List
	Update e Set wDrinkShareSettle = p.wDrinkShareSettle, 
				 wDrinkNonShareSettle = p.wDrinkNonShareSettle,
				 wDrinkShareExpirePeriod = (CASE WHEN e.wDrinkShare <>0 THEN p.wExpirePeriod ELSE '' END),
				 wDrinkNonShareExpirePeriod = (CASE WHEN e.wDrinkNonShare <>0 THEN p.wExpirePeriod ELSE '' END), 
				 wDrinkToCash = (CASE WHEN e.wDrinkShare <>0 THEN p.wDrinkShareToCash ELSE p.wDrinkNonShareToCash END), 
				 wDrinkToCashSettle = p.wDrinkShareToCashSettle,
				 wDrinkToCashRate = p.wDrinkToCashRate,
				 wAllowToUse = p.wAllowToUse
		From #sCommList e
			Inner Join #sPointSummaryList p on p.wRecordRID = e.wRID
		 Where p.wType = 'CURRENT_POINT'
	----
	Update e Set wDrinkToCashRate = CASE WHEN wCompNo = 31 THEN 0 ELSE (CASE WHEN s.wAgentCodeIn is not null THEN @sDrinkToCashRate_Share ELSE @sDrinkToCashRate END) END 
		From #sCommList e
			Left join #sShareList s on s.wAgentCodeIn=e.wAgentCodeIn
	  Where e.wDrinkToCashRate = 0

/*
Select * from #sBFDrinkList Order by wAgentCodeIn;
Select * from #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0,1)a>0 Order by wAgentCodeIn; 
Select * from #sCommList b Where b.wCommExpSettle<>0 Or b.wCommBFExpSettle<>0 Or b.wCommPenaltySettle<>0 Order by wAgentCodeIn; 
goto SPReturn;
*/

	-- Add Header
	Insert into #sAllCompAgent (wCompNo, wAgentCodeIn )
		Select distinct c.wCompNo, p.wAgentCodeIn from #sLocCompList c cross join #sCommList p
				 Where c.wStatus ='A'
	-- 	
	Insert into #sMthEndLst (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType, wPlayType,wChipCode,
			wCurrCode, wCustType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty,
    		wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate, 
			wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth,
    		wDrinkToCash, wDrinkToCashSettle, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff,
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wShowType, wTranType)
		Select p.wCompNo, p.wAgentCodeIn, '' as wDnAgentCodeIn, '' as wTableType, '' AS  wPlayType,'' AS  wChipCode,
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
			0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,			
			-- exclude wCommExpSettle, 之後 wCommission 會加番 [未扣佣金前 gei wExpRemain], 加左先係 真正 wCommission
			-- 如果只加 wCommExpSettle, 扣唔哂gei Expense 無反映出來 
			-- eg. ExpRemain =100 if Comm 只有80, 錦 Comm[80] - CommExpSettle[80]=0, 其實真正 wCommission係 Comm[80]-ExpRemain[100]=-20 (refer to 'Add wExpRemain to Commission')
			round(SUM(wComm - wCommBFExpSettle-wCommPenaltySettle),0) as wCommission, 
			0 as wCommissionCutoff,	
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN s.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRate,1) ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(s.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRateDivide,1) ELSE null END)) as wFxRateDivideCurrToHKD,
			-- Revert the AUD currency to Rolling Currency then change to HKD
			(CASE WHEN max(isnull(s.wSettleCurrCode, ''))<>'' THEN 
					round(SUM((wComm - wCommBFExpSettle-wCommPenaltySettle) 
								* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
								* c.wFxRateCurrToHKD / c.wFxRateDivideCurrToHKD)
							,0)
				ELSE null END) 
				as wCommissionHKD,	-- exclude wCommExpSettle, wCommExternalExpSettle
			--
			null as wCommissionCutoffHKD, '' as wBonusType, '' as wCondition, '' as wRollTranNo, '' as wShowType, 'H'   
		From #sAllCompAgent	as p -- modified by Clifford
			LEFT JOIN (SELECT wCompNoMain,wLocationGrp FROM #sLocCompList GROUP BY wCompNoMain,wLocationGrp) lc ON p.wCompNo = lc.wCompNoMain
			Left Join #sCommList c on c.wCompNo = p.wCompNo And c.wAgentCodeIn = p.wAgentCodeIn
			Left Join #sAgentSettleAtMacauList s on s.wAgentCodeIn = p.wAgentCodeIn AND s.wLocationGrp  = lc.wLocationGrp
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = p.wCompNo
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'	-- LocationCurrCode to HKD Fxate (For Drink To Cash)
				-- wAgentCodeIn != '1000000000'
			Group by p.wCompNo, p.wAgentCodeIn, ccc.wCurrCode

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
					 ----
					 wGlobalPoint_InHKD = isnull(b.wGlobalPoint_InHKD,0),
					 wGlobalPointUse_InHKD= isnull(b.wGlobalPointUse_InHKD,0),
					 wGlobalPointUse_InForeignCurr= isnull(b.wGlobalPointUse_InForeignCurr,0),
					 wGlobalPointFxRateToLocal=0
			From #sMthEndLst m Left Join 
				  (Select (CASE WHEN wGlobalUse = 1 THEN @sMainCompNo_Share ELSE wCompNo END) as wCompNo, 
							wAgentCodeIn, 
							---- BF Drink
							SUM((CASE WHEN wGlobalUse = 0 THEN wBFDrinkShare+wBFDrinkNonShare ELSE 0 END)) as wBFDrink,
							SUM((CASE WHEN wGlobalUse = 0 THEN wBFDrinkShareSettle+wBFDrinkNonShareSettle ELSE 0 END)) as wBFDrinkDeduct,
							SUM((CASE WHEN wGlobalUse = 0 THEN wBFDrinkShareToCash+wBFDRinkNonShareToCash ELSE 0 END)) as wBFDrinkToCash,
							SUM((CASE WHEN wGlobalUse = 0 THEN wBFDrinkShareToCashSettle ELSE 0 END)) as wBFDrinkToCashSettle,
							SUM((CASE WHEN wGlobalUse = 0 And wExpirePeriod > @pYearMth 
									THEN wBFDrinkShare + wBFDrinkNonShare - wBFDrinkShareSettle - wBFDrinkNonShareSettle ELSE 0 END)) as wDrinkRemain,
							---- GlobalPoint Use (Import 馬尼拉,澳門 Drink)
							--SUM((CASE WHEN wGlobalUse = 1 THEN round((wBFDrinkShare + wBFDrinkNonShare) * wPointFxRate, 0, 1) ELSE 0 END)) as wGlobalPoint_InHKD,	--- 8拆左之後
							--SUM((CASE WHEN wGlobalUse = 1 THEN round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * wPointFxRate, 0, 1) ELSE 0 END)) as wGlobalPointUse_InHKD,	--- 8拆左之後
							--SUM((CASE WHEN wGlobalUse = 1 THEN round((wBFDrinkShareSettle + wBFDrinkNonShareSettle), 0, 1) ELSE 0 END)) as wGlobalPointUse_InForeignCurr
							SUM(0) as wGlobalPoint_InHKD,	--- 8拆左之後
							SUM(0) as wGlobalPointUse_InHKD,	--- 8拆左之後
							SUM(0) as wGlobalPointUse_InForeignCurr
							----
						From #sBFDrinkList
						Group by (CASE WHEN wGlobalUse = 1 THEN @sMainCompNo_Share ELSE wCompNo END), 
								  wAgentCodeIn) as b 
				   on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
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
						SUM((CASE WHEN wFreeExp='Y' And (wExpShare-wExpShareSettle) < 0 THEN (wExpShare-wExpShareSettle) * -1 ELSE 0 END)) as wFreeExp,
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
			Left JOIN #sLocCompList cp ON cp.wCompNo=m.wCompNo
			Where b.wCompNo is not null

		---- update Drink Remain to zero if Negative
		Update #sMthEndLst Set wDrinkRemain = 0 Where wDrinkRemain < 0

		---- update BF Exp
		Update m set wBFExp=b.wBFExp, wBFExpDeduct=b.wBFExpSettle
			From #sMthEndLst m 
				Left Join 
					(Select wCompNo, wAgentCodeIn, SUM(wExpShare) as wBFExp, SUM(wExpShareSettle) as wBFExpSettle
						From #sExpSummaryList
						Where wType='BF_EXP' 
						Group by wCompNo, wAgentCodeIn) as b
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null

		---- update BF Penalty		
		--Select * from @sPenaltyList Where wAgentCodeIn='1000010266'					
		Update m set wBFPenalty=b.wPenalty, wPenaltyDeduct=b.wPenaltySettle
			From #sMthEndLst m Left Join 
				(Select wCompNo, wAgentCodeIn, SUM(wPenalty) as wPenalty, 
					round(SUM(wPenaltySettle),2) as wPenaltySettle
					From #sPenaltyList Group by wCompNo, wAgentCodeIn) 
				as b on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
				Where b.wCompNo is not null
--Select *	From #sPenaltyList Where wAgentCodeIn='1000010266'		
--select 1,* from #sMthEndLst;return;		

		--- update ExpRemain (Share, Share-Card, NonShare, NonShare-Card)
		-- 有可能重有drinktoCash 未扣, 因為宜家果扣消費有分共用,不共用積分, 錦扣哂同drinkgrp 積分同佣金後, 有可能再有用剩gei共用or 不共用積分 drinktoCash, 再扣 (refer ---- Current Drink List)
		-- 所以 wExpRemainFinal_Normal & wExpRemainFinal_Card 要再deduct drinktocash
		Update m set wExpRemain= round(isnull(b.wExpRemain_Normal,0) + ISNULL(c.wDrink_NegativeRemain_Normal,0),0) +
								 round(isnull(b.wExpRemain_Card,0) + ISNULL(c.wDrink_NegativeRemain_Card,0),0),
					 wExpRemainFinal_Normal = round(ISNULL(b.wExpRemainFinal_Normal,0) + ISNULL(c.wDrink_NegativeRemainFinal_Normal,0) +
													ISNULL(ncomm.wComm_NegativeRemainFinal_Normal, 0),0),
					 wExpRemainFinal_Card= round(isnull(b.wExpRemainFinal_Card,0) + ISNULL(c.wDrink_NegativeRemainFinal_Card,0),0)
			From #sMthEndLst m 
			Left Join 
				(Select lc.wLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Card,
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Card
					From #sExpSummaryList e
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_Share FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_Share)
					lc ON e.wLocationGrp = lc.wLocationGrp
					 Where wType='CUR_EXP' And wFreeExp='N' And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn,lc.wLastCompNo_Share
				 union all
				 Select lc.wLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Card,
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Card
					From #sExpSummaryList e 
					INNER JOIN (SELECT wLocationGrp,wLastCompNo_NonShare FROM 	#sLocCompList GROUP BY wLocationGrp,wLastCompNo_NonShare)
					lc ON e.wLocationGrp = lc.wLocationGrp
					Where wType='CUR_EXP' And wFreeExp='N' And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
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
								((isnull(e.wDrinkToCash,0) - isnull(e.wDrinkToCashSettle,0)) * cug.wGlobalPointFxRate) END) -- LocationCurr to HKD
		From #sMthEndLst e 
			Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
		Where e.wTranType ='H'

	-- Add ExpRemain to Commission (total of Normal and card expremain)
	Update e Set 
			wCommission= isnull(wCommission,0) + (isnull(e.wExpRemain,0) * -1),
			wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
								isnull(wCommissionHKD,0) + 
								(isnull(e.wExpRemain,0) * -1 * cug.wGlobalPointFxRate) END)	-- LocationCurr to HKD
		From #sMthEndLst e 
			Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
		Where e.wTranType ='H' And (e.wExpRemain > 0)   /**** wExpRemain > 0 ******/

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
			INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo 
			LEFT Join
			(Select wAgentCodeIn,lc.wLocationGrp, SUM(wCommission) as wComm, SUM(wCommissionHKD) as wCommHKD,MAX(wSettleCurrCode) AS wSettleCurrCode From #sMthEndLst me
			--WHERE wTranType = 'H' And wCompNo != @sDefaultMainCompNo Group by wAgentCodeIn) as f		--- exclude default MainCompNo
			INNER JOIN #sLocCompList lc ON lc.wCompNo = me.wCompNo 
			WHERE wTranType = 'H' And me.wCompNo NOT IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain) Group by wAgentCodeIn,lc.wLocationGrp) as f		--- exclude default MainCompNo
				on f.wAgentCodeIn=e.wAgentCodeIn AND f.wLocationGrp = lc.wLocationGrp
			
		Where e.wTranType = 'H'	And e.wCompNo IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain)
	--------------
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
		Update e Set wCommissionCutOff =
					(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),2) as int) < 50 
						THEN wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),2) as int)
						ELSE wCommissionCutoff - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOff AS bigint)),2) as int) +50
						END),
					wCommissionCutOffHKD =
					(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) < 50 
						THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int)
						ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) +50
						END)
		From #sMthEndLst e  
		Where wCommissionCutOff >0 and wTranType ='H'
	END
--Select 1,* from #sMthEndLst;return;

	------------------------------------------------------------------------------------			
	-- Add Detail
	Insert into #sMthEndLst 
		(wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType,  wPlayType,wChipCode,
			wCurrCode, wCustType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty ,
    		wCurTotComm , wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth , 
			wDrinkToCash, wDrinkToCashSettle, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wShowType, wTranType)
		Select cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType,  wPlayType, wChipCode,
			cd.wCurr, cd.wCustType, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRollingOrg ELSE 0 END)) as wC_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			max((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRollingOrg ELSE 0 END)) as wS_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			max((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRollingOrg ELSE 0 END)) as wI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRollingOrg ELSE 0 END)) as wCI_RollOrg,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			max((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			max((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(cd.wComm),2), round(SUM(cd.wDrinkShare+cd.wDrinkNonShare),2),0 as wCurTotExp_Org, 0 as wCurTotExp, 0 as wCurTotDrinkRemain_Share, 0 AS wCurTotDrinkRemain_NonShare, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod, 
			0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cd.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRate ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivide ELSE null END)) as wFxRateDivideCurrToHKD,
			null as wCommissionHKD, null as wCommissionCutoffHKD, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END) as wBonusType, cd.wCondition, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END) as wRollTranNo, 
			cd.wShowType, 'D'
		From #sCommListDtl cd
			 Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Group by cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, wPlayType,wChipCode, cd.wCurr, cd.wCustType, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END), cd.wCondition, 
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END),
				cu.wFxRate, cu.wFxRateDivide, cd.wShowType

		-----
		--SELECT *  
		--From #sCommListDtl cd
		--	 Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		--RETURN
		----

	------------------------------------------------------------------------------------
	-- Add Detail (BASE, UPLINE, Bonus)
	Insert into #sMthEndLst_Bonus (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wPlayType,wChipCode, wCurrCode, wCustType, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_RollOrg, wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty,
    		wCurTotComm , wCurTotDrink, wCurTotExp, wDrinkRemain, wDrinkToNextMonth, 
			wDrinkPeriod, wDrinkToCash, wDrinkToCashSettle, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
			wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType
		)		
		Select cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn,  wPlayType,wChipCode,cd.wCurr,cd.wCustType, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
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
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(cd.wComm),2) as wCurTotComm, round(SUM(cd.wDrinkShare+cd.wDrinkNonShare),2) as wCurTotDrink, 0 as wCurTotExp, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkPeriod, 0 as wDrinkToCash, 0 AS wDrinkToCashSettle, 0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRate ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivide ELSE null END)) as wFxRateDivideCurrToHKD,
			null as wCommissionCutoffHKD, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END) as wBonusType, cd.wCondition, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END) as wRollTranNo, 'D'
		From #sCommListDtl cd
			Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Where cd.wBonusType != ''
		Group by cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn , wPlayType,wChipCode, cd.wCurr, cd.wCustType, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				 cd.wBonusType, cd.wCondition, cd.wRollTranNo, cu.wFxRate, cu.wFxRateDivide
		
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

	---------------------------------------------------------------------------------
	/***************************************************
	step 12 -> Create RollCommissionDtlSum
	****************************************************/
	/*
		--不包括wCommExpSettle, 要用ExpRemain 先岩, 因為wCommExpSettle 係扣左幾多Expense, 但未扣果D唔知, 同如果澳門出, DrinkToCash 同 ExpRemain 都要用日rate to HKD
		--如果有人民幣,港幣 gei 澳幣佣金可直扣 澳幣超額消費, 因為大家都係日rate(日月一樣)
		--得韓幣同澳幣 gei 澳幣佣金 唔可以直接扣 
		--如果係本地出 就分開每種出佣貨幣出佣
		--如果係澳門出 HKD同人民幣就照出 其他貨幣就用番港幣出
		--Refer 'Revert the AUD currency to Rolling Currency then change to HKD', 'Add Drink to Cash to Commission', 'Add ExpRemain to Commission'
	*/

	--- Add Normal Comm (exclude wCommExternalExpSettle) 
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType)
		SELECT 'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, estd.wCurr AS wCurrCode, wCurrCodeLocal,
				estd.wFxRateCurrToLocal, estd.wFxRateDivideCurrToLocal, round(estd.wFxRateCurrToHKD / estd.wFxRateDivideCurrToHKD,4) as wFxRateCurrToHKD,
				SUM(estd.wRollingOrg), SUM(wComm - wCommBFExpSettle-wCommPenaltySettle) AS wCommLocal,
				estd.wCurr as wSettleCurrCodeOrg,
				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurr ELSE 
					(CASE WHEN estd.wCurr IN ('HKD','CNY') THEN estd.wCurr ELSE 'HKD' END) END) AS wSettleCurrCode,
				NULL AS wSettleComm,
				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE 
					(CASE WHEN estd.wCurr IN ('HKD','CNY') THEN 1 ELSE round(estd.wFxRateCurrToHKD / estd.wFxRateDivideCurrToHKD,4) END) END) AS wFxRateCurrToSettle,
				'Normal', 
				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType
		FROM #sCommList estd
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = estd.wCurr And cu.wToCurr = estd.wCurrCodeLocal
		Where not (estd.wRollingOrg = 0 And (wComm - wCommBFExpSettle-wCommPenaltySettle)=0)
		GROUP BY estd.wAgentCodeIn, estd.wCurr, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, 
			wSettleCurrCode, estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType
		--HAVING SUM(wComm - wCommBFExpSettle-wCommPenaltySettle) <>0

	--- Add ExpRemain Deduct 
	--INSERT INTO #sRollCommissionDtlSum
	--		(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
	--			wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType)
	--	SELECT 'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, estd.wCurrCodeLocal AS wCurrCode, wCurrCodeLocal,
	--			1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, round(cuhk.wFxRateDaily / cuhk.wFxRateDivideDaily,4) as wFxRateCurrToHKD,
	--			0 as wRollingOrg, SUM(wCommExpSettle) AS wCommLocal,
	--			wCurrCodeLocal as wSettleCurrCodeOrg,
	--			wCurrCodeLocal as wSettleCurrCode,
	--			NULL AS wSettleComm,
	--			1 AS wFxRateCurrToSettle,
	--			'ExpRemain_Deduct', 
	--			'N' as wSettleAtMacau, estd.wCommDeductPriority,estd.wLocationGrp, 
	--			'M' as wFxRateType
	--	FROM #sCommList estd
	--		Left Join #sCurrList cuhk on cuhk.wTableType = '' And cuhk.wCurr = wCurrCodeLocal And cuhk.wToCurr = 'HKD'
	--	Where estd.wRollingOrg <> 0 And wCommExpSettle<>0
	--	GROUP BY estd.wAgentCodeIn,wCurrCodeLocal, cuhk.wFxRateDaily, cuhk.wFxRateDivideDaily, 
	--			estd.wCommDeductPriority,estd.wLocationGrp,wFxRateType
	--	Having SUM(wCommExpSettle)<>0

	--- Add Drink To Cash (wCommDeductPriority set to 4, the last deduct priority)
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType)	
		SELECT  'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, 				
				estd.wCurrCodeLocal, estd.wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
				--ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
				0 AS wRolling, 
				SUM(isnull(estd.wDrinkToCash,0)-isnull(estd.wDrinkToCashSettle,0)) AS wCommLocal, 
				estd.wCurrCodeLocal as wSettleCurrCodeOrg,
				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurrCodeLocal ELSE 'HKD' END) AS wSettleCurrCode,
				NULL AS wSettleComm,
				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE cu.wGlobalPointFxRate END) AS wFxRateCurrToSettle,
				'DrinkToCash', 
				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, 4 AS wCommDeductPriority,lc.wLocationGrp,'M'
		From #sMthEndLst estd 
			Left Join #sCurrList cu on cu.wCurr = estd.wCurrCodeLocal And cu.wToCurr = 'HKD'
			LEFT JOIN #sLocCompList lc ON estd.wCompNo = lc.wCompNo 
		Where estd.wTranType ='H' AND (isnull(estd.wDrinkToCash,0)-isnull(estd.wDrinkToCashSettle,0)) <> 0
		GROUP BY estd.wAgentCodeIn, estd.wCurrCodeLocal, cu.wGlobalPointFxRate, wSettleCurrCode,lc.wLocationGrp
		HAVING SUM((isnull(estd.wDrinkToCash,0)-isnull(estd.wDrinkToCashSettle,0))) <>0

	--- Update CashToDrink Remain Point
	;With cteDrinkToCash as (
		Select wLocationGrp, wCurrCode, wAgentCodeIn, sum(wDrinkShare - wDrinkShareSettle) as wDrinkRemain 
		From #sPointSummaryList p		
		Where p.wType In ('BF_POINT', 'CURRENT_POINT') And p.wDrinkGrp=0 And p.wExpirePeriod=@pYearMth
		Group by wLocationGrp, wCurrCode, wAgentCodeIn 
	)
	Update ds Set wPointRemain = dc.wDrinkRemain
		From #sRollCommissionDtlSum ds
		inner join cteDrinkToCash dc on dc.wLocationGrp=ds.wLocationGrp And dc.wCurrCode=ds.wCurrCode and dc.wAgentCodeIn=ds.wAgentCodeIn
		Where ds.wTranType='H_OrgPre' And ds.wRemark='DrinkToCash'
				
	--- Add ExpRemain to Commission
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD, 
				wRolling, wCommLocal, wSettleCurrCodeOrg, wSettleCurrCode, wSettleComm, wFxRateCurrToSettle, wRemark, wSettleAtMacau, wCommDeductPriority,wLocationGrp,wFxRateType)	
		SELECT  'H_OrgPre', estd.wAgentCodeIn, 0 AS wSettleCompNo, '' AS wRollType, '' AS wPlayType,'' AS wChipCode, 
				estd.wCurrCodeLocal, estd.wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
				--ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), ISNULL(estd.wCurrCodeLocal,@sLocationCurrCode), 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, cu.wGlobalPointFxRate as wFxRateCurrToHKD,
				0 AS wRolling, 
				SUM(isnull(estd.wExpRemain,0) * -1) AS wCommLocal, 
				estd.wCurrCodeLocal as wSettleCurrCodeOrg,
				(CASE WHEN wSettleCurrCode IS NULL THEN estd.wCurrCodeLocal ELSE 'HKD' END) AS wSettleCurrCode,
				NULL AS wSettleComm,
				(CASE WHEN wSettleCurrCode IS NULL THEN 1 ELSE cu.wGlobalPointFxRate END) AS wFxRateCurrToSettle,
				'ExpRemain', 
				(CASE WHEN wSettleCurrCode IS NULL THEN 'N' ELSE 'Y' END) as wSettleAtMacau, NULL AS wCommDeductPriority
				,lc.wLocationGrp,'M'
		From #sMthEndLst estd 
			Left Join #sCurrList cu on cu.wCurr = estd.wCurrCodeLocal And cu.wToCurr = 'HKD'
			--Left Join #sCurrList cu on cu.wCurr = isnull(estd.wCurrCodeLocal, @sLocationCurrCode) And cu.wToCurr = 'HKD'
			LEFT JOIN #sLocCompList lc ON estd.wCompNo = lc.wCompNo 
		Where estd.wTranType ='H' AND (isnull(estd.wExpRemain,0) * -1) <> 0
		GROUP BY estd.wAgentCodeIn, estd.wCurrCodeLocal, cu.wGlobalPointFxRate, wSettleCurrCode,lc.wLocationGrp
		HAVING SUM(isnull(estd.wExpRemain,0) * -1) <>0
	
	UPDATE upd SET wCommLocal = wCommLocal + wImpPoint
	FROM #sRollCommissionDtlSum upd  INNER JOIN 
	(SELECT wLocationGrp,wAgentCodeIn,SUM(wSettleComm) AS wImpPoint FROM #sRollCommissionDtlSum WHERE wTranType IN ('H_ImpPoint','H_ImpComm') GROUP BY wLocationGrp,wAgentCodeIn)
	upl ON upd.wLocationGrp = upl.wLocationGrp AND upd.wAgentCodeIn = upl.wAgentCodeIn
	WHERE wRemark = 'ExpRemain'
	-----------------------------------------------------------------
	TRUNCATE TABLE #sLoopDtl
	TRUNCATE TABLE #sLoopAgent
	SET @sLoopCount = 0
	SET @sLoopStart = 1
	SET @sLoopDtlCount = 0
	SET @sLoopDtlStart = 1

	-- Deduct ExpRemain which settle at current location and not macau (wSettleAtMacau='N' And 'Y')
	DECLARE @sSCommExpRid bigint, @sSCommExpAgentCodeIn varchar(14), @sSCommExp NUMERIC(18,4), @sGSCommExpRemain NUMERIC(18,4) 
	DECLARE @sSCommRid bigint, @sSCommLocal NUMERIC(18,4), @sGSCommLocalRemain NUMERIC(18,4), @sGSCommLocalDeduct NUMERIC(18,4),@sGSCommLocationGrp VARCHAR(15)
	INSERT INTO #sLoopAgent(wRowID ,wRID,wAgentCodeIn,wLocationGrp,wExpShare)
		Select ROW_NUMBER() OVER(ORDER BY r.wAgentCodeIn),r.wRID, r.wAgentCodeIn,r.wLocationGrp, (r.wCommLocal * -1)
			From #sRollCommissionDtlSum r			
			--WHERE wCommLocal < 0
			Where r.wSettleAtMacau='N' And wCommLocal < 0 AND NOT wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
			Order by r.wAgentCodeIn
	SELECT @sLoopCount =  COUNT(*) FROM #sLoopAgent
	SET @sLoopStart = 1
	--FETCH NEXT FROM rec_cursor INTO @sSCommExpRid, @sSCommExpAgentCodeIn, @sSCommExp
	WHILE @sLoopStart <= @sLoopCount 
	BEGIN
		SELECT @sSCommExpRid = wRID,  @sSCommExpAgentCodeIn = wAgentCodeIn, @sSCommExp = wExpShare,@sGSCommLocationGrp = wLocationGrp FROM #sLoopAgent WHERE wRowID = @sLoopStart
		Set @sGSCommExpRemain = @sSCommExp;
		-----				
		TRUNCATE TABLE #sLoopDtl
		INSERT INTO #sLoopDtl(wRowID ,wRID,wExpShare )
			Select ROW_NUMBER() OVER(ORDER BY r.wAgentCodeIn, wCommDeductPriority),r.wRID, r.wCommLocal
				From #sRollCommissionDtlSum r
				Where wCommLocal > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn AND wLocationGrp = @sGSCommLocationGrp
				--Where r.wSettleAtMacau='N' And wCommLocal > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn				
				Order by r.wAgentCodeIn, wCommDeductPriority
		SET @sLoopDtlStart = 1
		SELECT @sLoopDtlCount = COUNT(*) FROM #sLoopDtl
		--FETCH NEXT FROM recdu_cursor INTO @sSCommRid, @sSCommLocal
		WHILE @sLoopDtlStart <= @sLoopDtlCount 
		BEGIN				
			SELECT @sSCommRid = wRID, @sSCommLocal = wExpShare FROM #sLoopDtl WHERE wRowID = @sLoopDtlStart
			IF (@sGSCommExpRemain = 0) BREAK;
			IF (@sGSCommExpRemain > 0) 
			BEGIN
				SET @sGSCommLocalDeduct = (CASE WHEN (@sGSCommExpRemain >= @sSCommLocal) THEN @sSCommLocal ELSE @sGSCommExpRemain END);	
				Update #sRollCommissionDtlSum Set wCommLocalSettle = wCommLocalSettle + @sGSCommLocalDeduct Where wRID = @sSCommRid;					
				Update #sRollCommissionDtlSum Set wCommLocalSettle = wCommLocalSettle + (@sGSCommLocalDeduct * -1) Where wRID = @sSCommExpRid;
				--select 1, @sSCommRid, @sSCommLocal, @sGSCommExpRemain, @sGSCommLocalDeduct
				SET @sGSCommExpRemain = @sGSCommExpRemain - @sGSCommLocalDeduct;
			END
			
			SET  @sLoopDtlStart =  @sLoopDtlStart + 1;
		
	END;
	
	--DECLARE @sSCommLocationGrp VARCHAR(15)
	-----------------------------------------------------------------
	-- revert from Location Currency to Org Rolling Currency, then change to HKD
	--Update r Set wCommHKD = (r.wCommLocal * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) * wFxRateCurrToHKD
	--	From #sRollCommissionDtlSum r
	--	Where wSettleAtMacau='Y'

	---- Deduct ExpRemain which settle at macau (wSettleAtMacau ='Y')	
	--DECLARE rec_cursor CURSOR FOR		
	--	Select r.wRID, r.wAgentCodeIn, (r.wCommHKD * -1),r.wLocationGrp
	--		From #sRollCommissionDtlSum r
	--		Where r.wSettleAtMacau='Y' And wCommHKD < 0
	--		AND wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
	--		Order by r.wAgentCodeIn
	--OPEN rec_cursor;
	--FETCH NEXT FROM rec_cursor INTO @sSCommExpRid, @sSCommExpAgentCodeIn, @sSCommExp,@sSCommLocationGrp
	--WHILE @@FETCH_STATUS = 0
	--BEGIN
	--	Set @sGSCommExpRemain = @sSCommExp;
	--	-----				
	--	DECLARE recdu_cursor CURSOR FOR
	--		Select r.wRID, r.wCommHKD
	--			From #sRollCommissionDtlSum r
	--			Where r.wSettleAtMacau='Y' And wCommHKD > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn AND r.wLocationGrp = @sSCommLocationGrp
	--			AND wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
	--			Order by r.wAgentCodeIn, wCommDeductPriority
	--	OPEN recdu_cursor;
	--	FETCH NEXT FROM recdu_cursor INTO @sSCommRid, @sSCommLocal
	--	WHILE @@FETCH_STATUS = 0
	--	BEGIN				
	--		IF (@sGSCommExpRemain = 0) BREAK;
	--		IF (@sGSCommExpRemain > 0) 
	--		BEGIN
	--			SET @sGSCommLocalDeduct = (CASE WHEN (@sGSCommExpRemain >= @sSCommLocal) THEN @sSCommLocal ELSE @sGSCommExpRemain END);	
	--			Update #sRollCommissionDtlSum Set wCommHKDSettle = wCommHKDSettle + @sGSCommLocalDeduct Where wRID = @sSCommRid;					
	--			Update #sRollCommissionDtlSum Set wCommHKDSettle = wCommHKDSettle + (@sGSCommLocalDeduct * -1) Where wRID = @sSCommExpRid;
	--			-- select 1, @sSCommRid, @sSCommExpRid, @sSCommLocal, @sGSCommExpRemain, @sGSCommLocalDeduct
	--			SET @sGSCommExpRemain = @sGSCommExpRemain - @sGSCommLocalDeduct;				
	--		END
			
	--		FETCH NEXT FROM recdu_cursor INTO @sSCommRid, @sSCommLocal
	--	END;
	SET  @sLoopStart =  @sLoopStart + 1;
	END;
	Update r Set wCommHKD = (r.wCommLocal * wFxRateDivideCurrToLocal / wFxRateCurrToLocal) * wFxRateCurrToHKD
		From #sRollCommissionDtlSum r
		Where wSettleAtMacau='Y'

	DECLARE @sSCommLocationGrp VARCHAR(15)
	-- Deduct ExpRemain which settle at macau (wSettleAtMacau ='Y')	
	DECLARE rec_cursor CURSOR FOR		
		Select  r.wRID, r.wAgentCodeIn, (r.wCommHKD * -1),r.wLocationGrp
			From #sRollCommissionDtlSum r
			Where r.wSettleAtMacau='Y' And wCommHKD > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn AND r.wLocationGrp = @sSCommLocationGrp
				AND wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
			Order by r.wAgentCodeIn
	OPEN rec_cursor;
	FETCH NEXT FROM rec_cursor INTO @sSCommExpRid, @sSCommExpAgentCodeIn, @sSCommExp,@sSCommLocationGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sGSCommExpRemain = @sSCommExp;
		-----				
		DECLARE recdu_cursor CURSOR FOR
			Select r.wRID, r.wCommHKD
				From #sRollCommissionDtlSum r
				Where r.wSettleAtMacau='Y' And wCommHKD > 0 And r.wAgentCodeIn=@sSCommExpAgentCodeIn AND r.wLocationGrp = @sSCommLocationGrp
				Order by r.wAgentCodeIn, wCommDeductPriority
		OPEN recdu_cursor;
		FETCH NEXT FROM recdu_cursor INTO @sSCommRid, @sSCommLocal
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sGSCommExpRemain = 0) BREAK;
			IF (@sGSCommExpRemain > 0) 
			BEGIN
				SET @sGSCommLocalDeduct = (CASE WHEN (@sGSCommExpRemain >= @sSCommLocal) THEN @sSCommLocal ELSE @sGSCommExpRemain END);	
				Update #sRollCommissionDtlSum Set wCommHKDSettle = wCommHKDSettle + @sGSCommLocalDeduct Where wRID = @sSCommRid;					
				Update #sRollCommissionDtlSum Set wCommHKDSettle = wCommHKDSettle + (@sGSCommLocalDeduct * -1) Where wRID = @sSCommExpRid;
				-- select 1, @sSCommRid, @sSCommExpRid, @sSCommLocal, @sGSCommExpRemain, @sGSCommLocalDeduct
				SET @sGSCommExpRemain = @sGSCommExpRemain - @sGSCommLocalDeduct;				
			END
			
			FETCH NEXT FROM recdu_cursor INTO @sSCommRid, @sSCommLocal
		END;
		CLOSE recdu_cursor;
		DEALLOCATE recdu_cursor;		
		------
		FETCH NEXT FROM rec_cursor INTO @sSCommExpRid, @sSCommExpAgentCodeIn, @sSCommExp,@sSCommLocationGrp
	END;
	CLOSE rec_cursor;
	DEALLOCATE rec_cursor;

	-----------------------------------------------------------------
	-- if wSettleATMacau='N', revert from Location Currency to Org Rolling Currency, then Change to Settle Commission using Settle FxRate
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
	From #sRollCommissionDtlSum r	 WHERE wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')


	--- 'H_OrgPre' (revert to Org Rolling Currency)
	INSERT INTO #sRollCommissionDtlSum
			(wTranType, wAgentCodeIn, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wRolling, wSettleComm, wPointRemain, wSettleCurrCode, wFxRateCurrToSettle, wRemark, wFinalResult,wLocationGrp,wFxRateType)	
		Select wTranType, wAgentCodeIn, 0 as wSettleCompNo, '' as wRollType, '' as wPlayType, '' as wChipCode, wCurrCode, 
				round(wRolling,0), round((wCommLocal * wFxRateDivideCurrToLocal / wFxRateCurrToLocal),0) as wComm,  
				round(isnull(wPointRemain * wFxRateDivideCurrToLocal / wFxRateCurrToLocal,0),0) as wPointRemain, 
				wSettleCurrCode, wFxRateCurrToSettle,
				wRemark + (CASE WHEN wCurrCode!=wCurrCodeLocal THEN N', '+ wCurrCode + N'->'+ wCurrCodeLocal + N' (' + 
					convert(varchar(20), convert(numeric(18,4), (wFxRateCurrToLocal/wFxRateDivideCurrToLocal))) +N')' ELSE '' END) as wRemark, 'Y' AS wFinalResult,wLocationGrp,wFxRateType
			From #sRollCommissionDtlSum WHERE wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
		Union all
		Select 'H_Org', wAgentCodeIn, 0 as wSettleCompNo, '' as wRollType, '' as wPlayType, '' as wChipCode,  wSettleCurrCodeOrg,
				round(sum(wRolling * wFxRateCurrToSettle),0), round(sum(wSettleCommOrg),0) as wComm, 0 as wPointRemain, wSettleCurrCode, wFxRateCurrToSettle,
				'' as wRemark, 'Y' AS wFinalResult,wLocationGrp,wFxRateType
			From #sRollCommissionDtlSum WHERE wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
			Group by wAgentCodeIn, wSettleCurrCodeOrg, wSettleCurrCode, wFxRateCurrToSettle,wSettleAtMacau,wLocationGrp,wFxRateType
		Union all
		Select 'H_Paid', wAgentCodeIn, 0 as wSettleCompNo, '' as wRollType, '' as wPlayType, '' as wChipCode, wSettleCurrCode,
				round(sum(wRolling),0), Round(sum(wSettleComm),0) as wComm, 0 as wPointRemain, wSettleCurrCode, wFxRateCurrToSettle, 
				'' as wRemark, 'Y' AS wFinalResult,wLocationGrp,wFxRateType
			From #sRollCommissionDtlSum WHERE wTranType NOT IN('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
			Group by wAgentCodeIn, wSettleCurrCode, wSettleCurrCode, wFxRateCurrToSettle,wSettleAtMacau,wLocationGrp,wFxRateType
		Order by wAgentCodeIn
	
/*
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='N' and wCommLocalSettle<>0 order by wagentcodein, wRID
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='N' order by wagentcodein, wRID
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='Y' and wCommLocalSettle<>0 order by wagentcodein, wRID
--Select 'A', * from #sRollCommissionDtlSum Where wSettleAtMacau='Y' order by wagentcodein, wRID; goto spreturn	
Select 'A', * from #sRollCommissionDtlSum Where wFinalResult='Y' order by wagentcodein, wRID; goto spreturn	
*/
--SELECT * FROM #sRollCommissionDtlSum RETURN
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

		-- Skip all trigger
		declare @sContext_info varbinary(128)
		set @sContext_info = cast('skipTableLog' as varbinary(128))
		set Context_info @sContext_info		
	
		-- Keep the Last Trancount
		SET @sBeginTranCount = @@trancount
		---------------------------------
		BEGIN TRY
			IF @sBeginTranCount = 0
    			BEGIN transaction monthEnd;
			ELSE
    			SAVE transaction monthEnd;
			
			----------------------------------------------------------------------------------------
			IF (@pCreateRec = 'Y' And @pTryRunMode = '0')
			BEGIN			
				/***************************************************************************/
				--- Create eSettleTranDtl
				Select @sRecCount = count(*)+1 from #sMthEndLst;
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtl', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'SETTLE', @sRecCount, @sRID, @sStartRID
				---

				Insert into eSettleTranDtl
						(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
						 wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						 wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						 wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						 wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						 wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						 wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						 wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt, wPlayType,wChipCode,wCustType, wShowType)
					Select @sStartRID +wRowId, 
						 mc.wCompNoMain, mc.wSettleCageCodeIn, mc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3', 'M', e.wCompNo, e.wAgentCodeIn, wDnAgentCodeIn, 
						 wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						 wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						 wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						 wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						 wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
						 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, 
						 (wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						 wCommission, wCommissionCutoff, 0 as wDrinkGrp, null as wSettleLevel, 
						 wTranType, 'O' as wStatus, @pLineGrp as wSettleLineGrp, wBonusType, wCondition, mc.wLocationGrp as wLocationGrp, 
						 wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, @pUpdBy, @sCurDateTime as wUpdDt,wPlayType,wChipCode,wCustType,wShowType
					From #sMthEndLst e
						Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
						INNER JOIN #sLocCompList mc ON e.wCompNo = mc.wCompNo
					Where m.wAgentCodeIn Not In 
						(select wAgentCodeIn from #sAgentUnShowList)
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
				/*Set Guid*/
					DELETE FROM #sGuidAgent
					INSERT INTO #sGuidAgent(wGuid,wAgentCodeIn)
					SELECT @sGuid +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)) AS wGuid,wAgentCodeIn AS wAgentCodeIn
					From dbo.eSettleTranDtl sd						
					Where sd.wTranType='H'
					Group by sd.wAgentCodeIn
				/***************************************************************************/
				--- Add eSettleTranDtlSum And CommissionCutOff
				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wFinalResult='Y' 
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				PRINT 'START eSettleTranDtlSum'			
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wGuid,wFxRateType)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, '' as wShowType,ISNULL( wRolling,0), 
						ISNULL((CASE WHEN wTranType = 'H_Paid' And wSettleComm >0 THEN
								CASE WHEN wCurrCode ='AUD' THEN  -- (cut 10位)
									wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),1) as int)
								ELSE  -- (cut 50位)
									(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) < 50 
										THEN wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int)
										ELSE wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) +50
									END)
								END
							ELSE wSettleComm END),0), 
						isnull(wPointRemain,0) as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						CAST (wGuid AS VARCHAR(17)) + @pLineGrp AS wGuid,wFxRateType
					FROM #sRollCommissionDtlSum estds 
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wFinalResult='Y'

						/***************************************************************************/
				--- Add eSettleTranDtlSum And CommissionCutOff
				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wTranType IN ('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				PRINT 'START eSettleTranDtlSum'			
				INSERT INTO eSettleTranDtlSum
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, ISNULL(wCurrCode,'HKD'), '' as wShowType,ISNULL( wRolling,0), 
						CASE WHEN wTranType IN ('H_ExpComm','H_ImpComm') THEN wSettleComm ELSE 0 END, 
						CASE WHEN wTranType IN ('H_ExpPoint','H_ImpPoint') THEN wSettleComm ELSE 0 END as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @pLineGrp
					FROM #sRollCommissionDtlSum estds 
					INNER JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
					LEFT JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType IN ('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
				
				/***************************************************************************/


				--- Create eSettleTran 	
				Select @sRecCount = count(distinct wAgentCodeIn+wLocationGrp)+1 From eSettleTranDtl
									Where wTranType='H' And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				EXEC spaGetRowID @sCompNoMain, 'eSettleTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)		
				---
				PRINT 'START eSettleTran'			
				Insert into eSettleTran
					( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, 
					  wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
					  wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
					  wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, 
					  wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
					  wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wSettleLineGrp, wLocationGrp, 
					  wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, 
					  wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
					  wCommissionCutoffHKD, wUpdBy, wUpdDt, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt,wGuid)
					select @sStartRID +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)), 
							mc.wCompNoMain, mc.wSettleCageCodeIn, mc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3','M',					
							sd.wAgentCodeIn, MAX(sd.wCurrCode), SUM(isnull(sd.wC_Roll,0)), SUM(isnull(sd.wC_Comm,0)), SUM(isnull(sd.wC_Drink,0)),
							SUM(isnull(sd.wS_Roll,0)), SUM(isnull(sd.wS_Comm,0)), SUM(isnull(sd.wS_Drink,0)),
							SUM(isnull(sd.wI_Roll,0)), SUM(isnull(sd.wI_Comm,0)), SUM(isnull(sd.wI_Drink,0)),
							SUM(isnull(sd.wCI_Roll,0)), SUM(isnull(sd.wCI_Comm,0)), SUM(isnull(sd.wCI_Drink,0)),
							SUM(isnull(sd.wBFDrink,0)), SUM(isnull(sd.wBFDrinkDeduct,0)), SUM(isnull(sd.wBFExp,0)), 
							SUM(isnull(sd.wBFExpDeduct,0)), SUM(isnull(sd.wPenalty,0)), SUM(isnull(sd.wPenaltyDeduct,0)), 
							SUM(isnull(sd.wCurTotComm,0)), SUM(isnull(sd.wCurTotDrink,0)), SUM(isnull(sd.wCurTotExp,0)), 
							SUM(isnull(sd.wCurTotExp_Card,0)), SUM(isnull(sd.wDrinkToNextMonth,0)), 
							SUM(isnull(sd.wDrinkToCash,0)), Max(isnull(sd.wDrinkToCashRate,0)), SUM(isnull(wCurTotDrinkRemain,0)), 
							SUM(isnull(sd.wDrinkRemain,0)), SUM(isnull(sd.wExpRemain,0)), SUM(isnull(sd.wExpRemainFinal_Normal,0)), SUM(isnull(sd.wExpRemainFinal_Card,0)), 
							SUM(isnull(sd.wCommission,0)), SUM(isnull(sd.wCommissionCutoff,0)), 'O', null as wPaidCompNo, null as wPaidDate, '' as wPaidShift, 
							null as wPaidBy, null as wPaidDt, @pLineGrp as wSettleLineGrp, sd.wLocationGrp , 
							SUM(isnull(sd.wCurTotExp_Org,0)), SUM(isnull(sd.wCurTotExp_CardOrg,0)), MAX(isnull(sd.wCurTotExpFxRate,0)), 
							SUM(isnull(sd.wGlobalPoint_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InHKD,0)), 
							SUM(isnull(sd.wGlobalPointUse_InForeignCurr,0)), max(cug.wGlobalPointFxRate) as wGlobalPointFxRateToLocal,
							SUM(sd.wCommissionCutoffHKD), MAX(sd.wUpdBy), MAX(sd.wUpdDt), null as wCentralUpdBy, null as wAuthBy, null as wIVRAuthBy, null as wIVRAuthDt,
							CAST (wGuid AS VARCHAR(17)) + @pLineGrp AS wGuid
						From eSettleTranDtl sd						
							Left Join #sCurrList cug on cug.wCurr='HKD' And cug.wToCurr=sd.wCurrCodeLocal
						INNER JOIN (SELECT wCompNoMain, wSettleCageCodeIn,wSettleTranNo  FROM #sLocCompList GROUP BY wCompNoMain, wSettleCageCodeIn,wSettleTranNo ) mc ON  sd.wSettleTranNo = mc.wSettleTranNo
						LEFT JOIN #sGuidAgent ga ON sd.wAgentCodeIn = ga.wAgentCodeIn
						Where sd.wTranType='H'
						Group by sd.wAgentCodeIn,mc.wCompNoMain, mc.wSettleCageCodeIn, mc.wSettleTranNo,sd.wLocationGrp ,ga.wGuid
						
				/***************************************************************************/
				--- Create IOU Bonus (eIOUBonusDtl)
				-- Keep - 扣起 Bonus, PayBack - 補回上月扣起之Bonus

				IF @sHaveBonusIOU = 'Y' begin
					-- Add Bonus to IOUBonus Table (include the bonus keep before and get at this month)
					Insert into eIOUBonusDtl
							(wCompNo, wRollTranNo, wYearMth_Create, wAgentCodeIn_Gain, wRollingOrg, wRolling, wComm_Cash, wComm_IOU, wComm_Share, wComm_CIOU, 
							  wPartialPercentage, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wYearMth_Complete, wSettleTranNo, 
							  wType, wStatus, wCurrCode, wFxRate, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wUpdBy, wUpdDt)
						Select mc.wCompNoMain, m.wRollTranNo, @pYearMth, m.wAgentCodeIn , 
								(m.wC_RollOrg+m.wS_RollOrg+m.wI_RollOrg+m.wCI_RollOrg) as wRollingOrg,
								(m.wC_Roll+m.wS_Roll+m.wI_Roll+m.wCI_Roll) as wRolling, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm, 
								b.wPartialPercentage, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm,  
								(CASE WHEN m.wCondition = 'KEEP' THEN '' ELSE @pYearMth END) as wYearMth_Complete, mc.wSettleTranNo,
								m.wBonusType, (CASE WHEN m.wCondition = 'KEEP' or m.wCondition='PAYBACK' THEN m.wCondition ELSE 'C' END) as wStatus,
								'HKD', isnull(wFxRateCurrToHKD,1), wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
								@pUpdBy, @sCurDateTime					
						From #sMthEndLst_Bonus m
							Left Join
								(Select wRollTranNo, min(wPartialPercentage) as wPartialPercentage From #sRollList_Bonus Group by wRollTranNo) b 
							on b.wRollTranNo = m.wRollTranNo
							INNER JOIN #sLocCompList mc ON m.wCompNo = mc.wCompNo
						Where m.wBonusType != ''
					-- Set BonusDtl status from 'KEEP' to 'KEEP_C' if the keep bonus get at this month
					Update bd Set wStatus = 'KEEP_C' 
						From eIOUBonusDtl bd inner join eIOUBonus b on b.wRollTranNo = bd.wRollTranNo
					Where bd.wStatus='KEEP' And b.wCompleteYear + b.wCompleteMonth = @pYearMth
				end

				/***************************************************************************/
				--- Create BF Expense (eBFTran - wItemGrp='BFEXP')
				--- Add BF Normal Expense
				SELECT @sRecCount =  COUNT(*) FROM  (Select  wagentcodein,lc.wCompNoMain From #sMthEndLst e INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
								  Where wExpRemainFinal_Normal > 0 GROUP BY wagentcodein,lc.wCompNoMain) A
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---
				PRINT 'START eBFTran'		
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn)), 
							lc.wCompNoMain, lc.wSettleCageCodeIn, CAST(lc.wCompNoMain as nvarchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', e.wAgentCodeIn, '', ccc.wCurrCode, 
							max((CASE WHEN cug.wGlobalPointFxRate is null THEN isnull(e.wFxRateCurrToHKD,1) ELSE cug.wGlobalPointFxRate END)) as wFxRate, 
							ROUND(sum(e.wExpRemainFinal_Normal),0) as wInAmt, 0 as wOutAmt, '' as wExpirePeriod, '' as wActionType, 'BFEXP', @pYearMth + '月結' as wRemark, 
							lc.wSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(@sCompNoMain as varchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							max((CASE WHEN cug.wGlobalPointFxRate is null THEN isnull(e.wFxRateCurrToHKD,1) ELSE cug.wGlobalPointFxRate END)) * ROUND(sum(e.wExpRemainFinal_Normal),0) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, '', @pUpdBy, @sCurDateTime
					From #sMthEndLst e
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = e.wCompNo
						Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
						INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
					Where wExpRemainFinal_Normal > 0 --And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList)
					Group by wAgentCodeIn, ccc.wCurrCode,lc.wCompNoMain, lc.wSettleCageCodeIn,lc.wSettleTranNo

				/***************************************************************************/
				--- Add BF Card Expense	
				SELECT @sRecCount =  COUNT(*) FROM  (Select  wagentcodein,lc.wCompNoMain From #sMthEndLst e INNER JOIN #sLocCompList lc ON lc.wCompNo = e.wCompNo
								  Where wExpRemainFinal_Card > 0 GROUP BY wagentcodein,lc.wCompNoMain) A
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY e.wAgentCodeIn)), 
							lc.wCompNoMain, lc.wCageCodeIn, CAST(lc.wCompNoMain as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', e.wAgentCodeIn, '', ccc.wCurrCode, 
							max((CASE WHEN cug.wGlobalPointFxRate is null THEN isnull(e.wFxRateCurrToHKD,1) ELSE cug.wGlobalPointFxRate END)) as wFxRate, 
							ROUND(sum(e.wExpRemainFinal_Card),0) as wInAmt, 0 as wOutAmt, '' as wExpirePeriod, '' as wActionType, 'BFEXP', @pYearMth + N'月結' as wRemark, 
							lc.wSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(@sCompNoMain as nvarchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							max((CASE WHEN cug.wGlobalPointFxRate is null THEN isnull(e.wFxRateCurrToHKD,1) ELSE cug.wGlobalPointFxRate END)) * ROUND(sum(e.wExpRemainFinal_Card),0) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, 'UO', @pUpdBy, @sCurDateTime
					From #sMthEndLst e
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = e.wCompNo
						Left Join #sCurrList cug on cug.wCurr=e.wCurrCodeLocal And cug.wToCurr='HKD'
						INNER JOIN #sLocCompList lc ON e.wCompNo = lc.wCompNo
					Where wExpRemainFinal_Card > 0 --And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList)
					Group by wAgentCodeIn, ccc.wCurrCode,lc.wCompNoMain, lc.wCageCodeIn,lc.wSettleTranNo

				---
				Update eBFTran set wTranNo = RowID Where wCompNo IN ( SELECT wCompNoMain FROM #sLocCompList GROUP BY wCompNoMain) And SUBSTRING(wPeriodCodeIn,4,6)= @pYearMth 
								And wTranNo='' And wActionType ='' And wItemGrp='BFEXP' ;		
				
				/***************************************************************************/
				--- Create BF Expense Settle (eBFTran - wItemGrp='BFEXP')			
				Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BF_EXP' And wExpShareSettle >0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;		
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
							e.wCompNo, cg.wCageCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', wCurrCode, wFxRate, 0 as wInAmt, wExpShareSettle as wOutAmt,
							'' as wExpirePeriod, 'ADJ' as wActionType, 'BFEXP', @pYearMth + N'月結佣回' as wRemark, cg.wSettleTranNo,
							0 as wTotSetAmt, null as wLastSettleDate, CAST(e.wCompNo as varchar(2)) +'_' + @pYearMth + '_00',
							'O', 0 as wInAmtHKD, (wExpShareSettle * wFxRate) as wOutAmtHKD, 0 as wTotSetAmtHKD, @pUpdBy, @sCurDateTime										
					From #sExpSummaryList e 
						Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo
					Where e.wType='BF_EXP' And e.wExpShareSettle >0;
					--Order by wSettleRID
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo=''	
									And wActionType ='ADJ' And wItemGrp='BFEXP';				
				--- Create eBFTranSettle Record
				Select @sRecCount = count(*)+1 From #sExpSummaryList Where wType='BF_EXP' And wExpShareSettle >0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wCurrCode, wFxRate, wAmountHKD)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							e.wCompNo, cg.wCageCodeIn, e.wRecordRID, e.wSettleRID, e.wExpShareSettle, @pUpdBy, @sCurDateTime,
							e.wCurrCode, e.wFxRate, (e.wExpShareSettle * e.wFxRate) as wAmountHKD					
					From #sExpSummaryList e
						Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo 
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
				Select @sRecCount = count(*)+1 From 
								(Select distinct wCompNo, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
								  From #sCommList 
								 Where (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
									And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0) a;						 
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'BFDRINK', @sRecCount, @sRID, @sStartRID
				PRINT 'Star eBFTran A'
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', ccc.wCurrCode as wCurrCode, max(isnull(wFxRateCurrToHKD,1)) as wFxRate,
							ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) as wInAmt, 0 as wOutAmt,
							(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod, 
							'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, cg.wSettleTranNo AS wSettleTranNo, 0,
							null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * max(isnull(wFxRateCurrToHKD,1)) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
							@pUpdBy, @sCurDateTime
					From #sCommList c 
					Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = c.wCompNo
					Where (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
						  And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0
					Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, ccc.wCurrCode,cg.wSettleTranNo
					--Order by wAgentCodeIn
				---
				PRINT 'Start eBFTran A'
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo='' 
											And wActionType ='' And wItemGrp='DRINK';
				
				/***************************************************************************/
				--- Create BF Drink (Free Expense) (eBFTran - wItemGrp='DRINK')
				Select @sRecCount = count(*)+1 From 
								(Select distinct wCompNo, wAgentCodeIn, wExpirePeriod
								  From #sPointSummaryList 
								  Where wType ='FREE_POINT' And round(wDrinkShare - wDrinkShareSettle,0) > 0 And wExpirePeriod > @pYearMth) a;						 
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--select 'BFDRINK', @sRecCount, @sRID, @sStartRID				
				---	
				PRINT 'Star eBFTran B'
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', c.wAgentCodeIn, '', ccc.wCurrCode as wCurrCode, max(isnull(cu.wFxRate,1)) as wFxRate,
							ROUND(sum(wDrinkShare - wDrinkShareSettle),0) as wInAmt, 0 as wOutAmt,
							wExpirePeriod as wExpirePeriod, 
							'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, cg.wSettleTranNo, 0 as wTotSetAmt,
							null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							ROUND(sum(wDrinkShare - wDrinkShareSettle),0) * max(isnull(cu.wFxRate,1)) as wInAmt, 
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, @pUpdBy, @sCurDateTime
					From #sPointSummaryList c
						Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo 
						LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = c.wCompNo
						Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = ccc.wCurrCode And cu.wToCurr = 'HKD'
					Where c.wType ='FREE_POINT' And round(c.wDrinkShare - c.wDrinkShareSettle,0) > 0 And c.wExpirePeriod > @pYearMth
					Group by c.wCompNo, cg.wCageCodeIn, c.wAgentCodeIn, c.wExpirePeriod, ccc.wCurrCode,cg.wSettleTranNo
					--Order by wAgentCodeIn
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo='' 
													And wActionType ='' And wItemGrp='DRINK';
				
				/***************************************************************************/
				--- Create BF Drink Settle (eBFTran - wItemGrp='DRINK')
				Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				Update s set wSettleRID = s1.wRecRID
					From #sBFDrinkList s Left Join 
						(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
						 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0) as s1 on s1.wRID = s.wRID; 
		--select 'BFDRINKSET', @sRecCount, @sRID, @sStartRID						
				---
				PRINT 'Star eBFTran C'
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select wSettleRID, 
							(CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as wCompNo, 
							cg.wCageCodeIn, CAST((CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '' as wTranNo, wAgentCodeIn, '' as wFrAgentCodeIn, 
							-- (CASE WHEN wGlobalUse = 1 THEN 'HKD' ELSE @sLocationCurrCode END) as wCurrCode, 
							d.wCurrCode, d.wFxRate, 0 as wInAmt, 
							round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1) as wOutAmt,
							'' as wExpirePeriod, 'ADJ' as wActionType, 'DRINK', 
							@pYearMth + N'月結' +
								(CASE WHEN wGlobalUse = 1 THEN ' ('+@sLocationName + 
									N'使用:'+CAST(CONVERT(float, round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate, 0, 1)) AS VARCHAR(50)) +
									N', 實扣:'+CAST(CONVERT(float, round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1)) AS VARCHAR(50)) +') '
								ELSE '' END) as wRemark, 
							mc.wSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, 
							CAST((CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as nvarchar(2)) +'_' + @pYearMth + '_00', 'O', 
							0 as wInAmtHKD, (round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1) * d.wFxRate) as wOutAmt,
							0 as wTotSetAmtHKD,	@pUpdBy, @sCurDateTime
					From #sBFDrinkList d Left Join 
						(SELECT wCompNo, max(wCageCodeIn) AS wCageCodeIn FROM dbo.mCage Group by wCompNo) cg on cg.wCompNo = (CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END)
						INNER JOIN #sLocCompList mc ON d.wCompNo = mc.wCompNo
					Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0
					--Order by wSettleRID;		
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranNo='' 
										And wActionType ='ADJ' And wItemGrp='DRINK';				
				PRINT 'START eBFTranSettle'	
				--- Create eBFTranSettle Record
				Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wCurrCode, wFxRate, wAmountHKD)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							(CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END) as wCompNo, 
							cg.wCageCodeIn, wBFDrinkRID, wSettleRID, 
							round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * isnull(d.wPointFxRate,1) / d.wDeductRatio, 0, 1) as wAmount,
							@pUpdBy, @sCurDateTime, d.wCurrCode, d.wFxRate,
							(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1) * d.wFxRate) as wAmountHKD
					From #sBFDrinkList d Left Join 
						(SELECT wCompNo, max(wCageCodeIn) AS wCageCodeIn FROM dbo.mCage Group by wCompNo) cg on cg.wCompNo = (CASE WHEN d.wImportCompNo is null THEN d.wCompNo ELSE d.wImportCompNo END)
					Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				--- Update Header base on wBFExpRID
				Update e Set wTotSetAmt = wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wPointFxRate / b.wDeductRatio, 0, 1)), 
							 wTotSetAmtHKD = (wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wPointFxRate / b.wDeductRatio, 0, 1))) * e.wFxRate, 
							 wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt + 
									round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wPointFxRate / b.wDeductRatio, 0, 1) = wInAmt THEN 'C' ELSE 'O' END)
					From eBFTran e Left Join #sBFDrinkList b on b.wBFDrinkRID = e.RowID 
					Where b.wBFDrinkRID is not null And (b.wBFDrinkShareSettle >0 or b.wBFDrinkNonShareSettle > 0);		
				
				--- Create eBFTranSettle Record
				--Select top 1 @sRecCount = count(*) OVER() + 1 
				--		From #sBFDrinkList d
				--			Left Join #sLocCompList cg on cg.wCompNo = d.wImportCompNo
				--		WHERE d.wImportCompNo is not null And (d.wBFDrinkShareSettle >0 or d.wBFDrinkNonShareSettle > 0)
				--		Group by d.wImportCompNo, d.wCurrCode, d.wAgentCodeIn
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum', @sRecCount, @rtn = @sRID output;
				--SET @sStartRID = @sRID - (@sRecCount-1)
				----- 
				--PRINT 'START eSettleTranDtlSum'	
				--INSERT INTO eSettleTranDtlSum
				--		(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
				--		 wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime)
				--	SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY d.wImportCompNo, d.wCurrCode, d.wAgentCodeIn)),
				--			@sSettleTranNo, d.wAgentCodeIn, 'H_ImpPoint', d.wImportCompNo, '', '' ,'' as wChipCode, d.wCurrCode, '' as wShowType, 
				--			0 as wRolling, 0 as wComm, 
				--			Sum(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1)) as wPoint,
				--			'' AS wSettleCurrCode, max(ISNULL(d.wPointFxRate,1)), '' AS wCustType, '' AS wRemark, @sCurDateTime
				--		FROM #sBFDrinkList d
				--			Left Join #sLocCompList cg on cg.wCompNo = d.wImportCompNo
				--		WHERE d.wImportCompNo is not null And (d.wBFDrinkShareSettle >0 or d.wBFDrinkNonShareSettle > 0)
				--		Group by d.wImportCompNo, d.wCurrCode, d.wAgentCodeIn						

				/***************************************************************************/
				--- Create Penalty Settle (eIOUPenalty)
				Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
				EXEC spaGetRowID @sCompNoMain, 'eIOUPenalty', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				Update s set wSettleRID = s1.wRecRID
					From #sPenaltyList s Left Join 
						(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
						 From #sPenaltyList Where wPenaltySettle > 0) as s1 on s1.wRID = s.wRID;
		--select 'PENALTY', @sRecCount, @sRID, @sStartRID		 
				-----
				PRINT 'START eIOUPenalty'	
				Insert into eIOUPenalty
					(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode, wFxRate, 
					 wInAmt, wInAmtHKD, wOutAmt, wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD, wItemType, wRemark, wActionType, wLastSettleDate, 
					 wUpdBy, wUpdDt, wRefNo, wIOURid, wCreateDate, wAmount, wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain, wBFRemainHKD, wRtnAmt, wRtnAmtHKD,
					 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurPenaltyHKD, wRemainAmt, wRemainAmtHKD, wDisable_Permanent, wDisable_Current, 
					 wPenaltyRID, wSystem, wMType, wStatus, wSettleType)
					Select wSettleRID, d.wCompNo, cg.wCageCodeIn, @sSettleDate, '3', @sCurDateTime, 
							CAST(d.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', '' as wTranNo, wAgentCodeIn, d.wCurrCode, wFxRateCurrToHKD,
							0 as wInAmt, 0 as wInAmtHKD, 
							round(wPenaltySettle / isnull(d.wFxRateCurrToLocal,1) * isnull(d.wFxRateDivideCurrToLocal,1), 0, 1) as wOutAmt,
							(round(wPenaltySettle / isnull(d.wFxRateCurrToLocal,1) * isnull(d.wFxRateDivideCurrToLocal,1), 0, 1) * wFxRateCurrToHKD) as wOutAmtHKD,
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
					Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo 
					LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = d.wCompNo 
					Where wPenaltySettle > 0	
					--Order by wSettleRID
				--- Create eIOUPenaltySettle Record
				Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
				EXEC spaGetRowID @sCompNoMain, 'eIOUPenaltySettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				PRINT 'START eIOUPenaltySettle'	
				Insert into eIOUPenaltySettle
						(RowID, wCompNo, wCageCodeIn, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wMType, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							d.wCompNo, cg.wCageCodeIn, wPenaltyRID, wSettleRID, d.wCurrCode, wFxRateCurrToHKD, 
							round(wPenaltySettle / isnull(d.wFxRateCurrToLocal,1) * isnull(d.wFxRateDivideCurrToLocal,1), 0, 1) as wAmount,
							(round(wPenaltySettle / isnull(d.wFxRateCurrToLocal,1) * isnull(d.wFxRateDivideCurrToLocal,1), 0, 1) * wFxRateCurrToHKD) as wOutAmtHKD,
							'ME', d.wMType,
							@pUpdBy, @sCurDateTime					
					From #sPenaltyList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo  
					Where wPenaltySettle > 0;
				--- Update Header base on wPenaltyRID
				Update e Set wTotSettleAmt = wTotSettleAmt + 
											round(wPenaltySettle / isnull(b.wFxRateCurrToLocal,1) * isnull(b.wFxRateDivideCurrToLocal,1), 0, 1), 
						 	 wTotSettleAmtHKD = wTotSettleAmt + 								
											(round(wPenaltySettle / isnull(b.wFxRateCurrToLocal,1) * isnull(b.wFxRateDivideCurrToLocal,1), 0, 1) * b.wFxRateCurrToHKD),
							 wLastSettleDate = @sSettleDate,  
							 wStatus = (CASE WHEN (wTotSettleAmt + wPenaltySettle) = wInAmt THEN 'C' ELSE 'O' END)
					From eIOUPenalty e Left Join #sPenaltyList b on b.wPenaltyRID = e.RowID 
					Where b.wPenaltyRID is not null And wPenaltySettle > 0;
				
				/***************************************************************************/
				--- Create Bonus Points Settle (eBonusPointsSettle)
				Select @sRecCount = count(*)+1 From #sPointSummaryList Where wType='BONUS_POINT' And wDrinkGlobalSettle >0
				EXEC spaGetRowID @sCompNoMain, 'eBonusPointsSettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				PRINT 'START eBonusPointsSettle'	
				Insert into eBonusPointsSettle
						(RowID, wCompNo, wCageCodeIn, wBonusRID, wAmount, wSettleTranNo, wSettleInstantTranNo, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							d.wCompNo, cg.wCageCodeIn, d.wRecordRID, d.wDrinkGlobalSettle as wAmount, cg.wSettleTranNo, '',
							@pUpdBy, @sCurDateTime
					From #sPointSummaryList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo
					Where wDrinkGlobalSettle >0; 
				--- Update Header base on wRecordRID
				Update e Set wSettlePoints = isnull(wSettlePoints,0) + isnull(b.wDrinkGlobalSettle,0)
					From #sPointSummaryList b Inner Join eBonusPoints e on e.RowID = b.wRecordRID
					Where b.wType='BONUS_POINT' And b.wDrinkGlobalSettle >0

			END
			----------------------------------------------------------------------------------------
			ELSE IF (@pCreateRec = 'Y' And @pTryRunMode != '0') BEGIN
--select @sCurDateTime
				DELETE ds FROM eSettleTranDtlSum_TryRun ds inner join eSettleTran_TryRun t on t.wSettleTranNo =ds.wSettleTranNo WHERE ds.wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)  And (t.wLocationGrp = @pLocationGrp OR @pLocationGrp= 'all')
				Delete From eSettleTranDtl_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)  And (wLocationGrp = @pLocationGrp OR @pLocationGrp= 'all')
				Delete From eSettleTran_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)  And (wLocationGrp = @pLocationGrp OR @pLocationGrp= 'all')
				/***************************************************************************/				

				--- Create eSettleTranDtl_TryRun
				Select @sRecCount = count(*) from #sMthEndLst;
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtl_TryRun', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'SETTLE', @sRecCount, @sRID, @sStartRID
				--- Clear All Old transaction
				Delete From eSettleTranDtl_TryRun Where wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				---
				--SELECT * FROM #sMthEndLst ORDER BY wRowId RETURN
				PRINT '(0)'
				Insert into eSettleTranDtl_TryRun
					(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt, wPlayType,wChipCode,wCustType,wShowType)
				Select @sStartRID +wRowId, 
						mc.wCompNoMain, mc.wSettleCageCodeIn, mc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3', 'M', e.wCompNo, e.wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, e.wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_RollOrg, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, 
						wS_RollOrg, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, 
						wI_RollOrg, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink, 
						wCI_RollOrg, wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, (wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare), wDrinkRemain, 
						wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 0, null as wSettleLevel, 
						wTranType, 'O' as wStatus, @pLineGrp as wSettleLineGrp, wBonusType, wCondition, CASE WHEN wLocationGrp = 'philip01' THEN 'philip02' ELSE wLocationGrp END as wLocationGrp, 
						wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, @pUpdBy, @sCurDateTime as wUpdDt, wPlayType,wChipCode,wCustType,wShowType
				From #sMthEndLst e
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					INNER JOIN #sLocCompList mc ON e.wCompNo = mc.wCompNo
				Where m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList)

				PRINT '(1)'
				------- Update Drink Group
				Update eSettleTranDtl_TryRun Set wDrinkGrp=c.wDrinkGrp From eSettleTranDtl_TryRun s
					inner join mCompany c on c.wCompNo = s.wSettleCompNo
					Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				------- Update Level (99 - 其他戶口, 98-獎金)
				Update eSettleTranDtl_TryRun Set wSettleLevel=0
					Where wSettleTranNo  IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranType='D' And wAgentCodeIn=wDnAgentCodeIn
				Update s Set wSettleLevel= lv.wAgentLevel
					FRom eSettleTranDtl_TryRun s
					inner join 
						(Select wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel From eSettleItemSetLevel v Where
							v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
							as lv on lv.wLvlAgentCodeIn=s.wAgentCodeIn And lv.wAgentCodeIn=s.wDnAgentCodeIn
					Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranType='D' And s.wAgentCodeIn<>s.wDnAgentCodeIn
				--- 獎金類: 轉C 及 獎金
				IF @sHaveBonusIOU = 'Y' begin			
					Update eSettleTranDtl_TryRun Set wSettleLevel=98
						Where wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo) And wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
				END
			
				/***************************************************************************/

				/*Set Guid*/
					
					DELETE FROM #sGuidAgent
					INSERT INTO #sGuidAgent(wGuid,wAgentCodeIn)
					SELECT @sGuid +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)) AS wGuid,wAgentCodeIn AS wAgentCodeIn
					From dbo.eSettleTranDtl_TryRun sd						
					Where sd.wTranType='H'
					Group by sd.wAgentCodeIn

				--- Add eSettleTranDtlSum And CommissionCutOff
				SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wFinalResult='Y'
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
							
				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wGuid,wFxRateType)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, '' as wShowType, wRolling, 
						ISNULL((CASE WHEN wTranType = 'H_Paid' And wSettleComm >0 THEN
								CASE WHEN wCurrCode ='AUD' THEN  -- (cut 10位)
									wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),1) as int)
								ELSE  -- (cut 50位)
									(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) < 50 
										THEN wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int)
										ELSE wSettleComm - CAST(RIGHT(CONVERT(nvarchar(20), CAST(wSettleComm AS bigint)),2) as int) +50
									END)
								END
							ELSE wSettleComm END),0), 
						isnull(wPointRemain,0) as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						CAST (wGuid AS VARCHAR(17)) + @pLineGrp AS wGuid,wFxRateType
					FROM #sRollCommissionDtlSum estds 
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wFinalResult='Y'

					SELECT @sRecCount = count(*)
					FROM #sRollCommissionDtlSum estds 
					Where wTranType IN ('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)	
				PRINT 'START eSettleTranDtlSum_TryRun'			
				INSERT INTO eSettleTranDtlSum_TryRun
					(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
                     wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime,wRelateSettleTranNo,wGuid)
				SELECT  @sStartRID + (ROW_NUMBER() over (order by estds.wRID)) as RowID,
						lc.wSettleTranNo, estds.wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, '' as wShowType,ISNULL( wRolling,0), 
						CASE WHEN  wTranType IN ('H_ExpComm','H_ImpComm') THEN wSettleComm ELSE 0 END, 
						CASE WHEN wTranType IN ('H_ImpPoint','H_ExpPoint') THEN wSettleComm ELSE 0 END as wPoint, wSettleCurrCode, ISNULL(wFxRateCurrToSettle,1), '' as wCustType, wRemark, @sCurDateTime,
						ISNULL(lc2.wSettleTranNo,''),CAST (wGuid AS VARCHAR(17)) + @pLineGrp
					FROM #sRollCommissionDtlSum estds 
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc ON estds.wLocationGrp = lc.wLocationGrp
					LEFT JOIN (SELECT wLocationGrp,wSettleTranNo FROM #sLocCompList GROUP BY wLocationGrp,wSettleTranNo) AS lc2 ON estds.wRelateSettleLocationGrp = lc2.wLocationGrp
					LEFT JOIN #sGuidAgent ga ON estds.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType IN ('H_ExpPoint','H_ImpPoint','H_ExpComm','H_ImpComm')


				-----------H_SupComm Remark---------------
				--INSERT INTO #sRollCommissionDiffDtlSum(RowID,wSettleTranNo,wAgentCodeIn,wTranType,wSettleCompNo,wRollType,
				--	wPlayType,wChipCode,wCurrCode,wShowType,wRolling,wComm,	wPoint,	wSettleCurrCode,wFxRate,wCustType,wRemark,
				--	wRelateSettleTranNo,wGuid,wFxRateType)
				--SELECT RowID,wSettleTranNo,wAgentCodeIn,wTranType,wSettleCompNo,wRollType,
				--	wPlayType,wChipCode,wCurrCode,wShowType,wRolling,wComm,	wPoint,	wSettleCurrCode,wFxRate,wCustType,wRemark,
				--	wRelateSettleTranNo,wGuid,wFxRateType FROM eSettleTranDtlSum_TryRun WHERE wSettleTranNo IN (SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				--	AND wTranType = 'H_Paid' AND wFxRateType = 'M'
				
				--UPDATE rdd SET wMthComm = wComm * (ISNULL(cl.wFxRate,1) / isnull(cl.wFxRateDivide,1))/ (ISNULL(cl.wFxRateDaily,1) / ISNULL(cl.wFxRateDivideDaily,1) )
				--FROM #sRollCommissionDiffDtlSum rdd 
				--LEFT JOIN #sCurrList cl ON rdd.wCurrCode = cl.wCurr AND wToCurr = 'HKD'
                
				--UPDATE estd SET wComm = rdd.wMthComm
				--FROM  eSettleTranDtlSum_TryRun estd INNER JOIN #sRollCommissionDiffDtlSum rdd ON estd.RowID = rdd.RowID

				--SELECT @sRecCount = count(*)
				--	FROM #sRollCommissionDiffDtlSum estds 
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				--SET @sStartRID = @sRID - (@sRecCount-1)	

				-----------------------------------------------------------------------------------

				--- Create eBFTranSettle_TryRun Record
				--Select top 1 @sRecCount = count(*) OVER() + 1 
				--		FROM #sBFDrinkList d
				--			Left Join #sLocCompList cg on cg.wCompNo = d.wImportCompNo
				--		WHERE d.wImportCompNo is not null And (d.wBFDrinkShareSettle >0 or d.wBFDrinkNonShareSettle > 0)
				--		Group by d.wImportCompNo, d.wCurrCode, d.wAgentCodeIn	
				--EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtlSum_TryRun', @sRecCount, @rtn = @sRID output;
				--SET @sStartRID = @sRID - (@sRecCount-1)
				----- 
				--INSERT INTO eSettleTranDtlSum_TryRun
				--		(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType, wChipCode, wCurrCode, wShowType, wRolling, wComm, 
				--		 wPoint, wSettleCurrCode, wFxRate, wCustType, wRemark, wCurDateTime)
				--	SELECT @sStartRID + (ROW_NUMBER() OVER (ORDER BY d.wImportCompNo, d.wCurrCode, d.wAgentCodeIn)),
				--			@sSettleTranNo, d.wAgentCodeIn, 'H_ImpPoint', d.wImportCompNo, '', '' ,'' as wChipCode, d.wCurrCode, '' as wShowType, 
				--			0 as wRolling, 0 as wComm, 
				--			Sum(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1)) as wPoint,
				--			'' AS wSettleCurrCode, max(ISNULL(d.wPointFxRate,1)), '' AS wCustType, '' AS wRemark, @sCurDateTime
				--		FROM #sBFDrinkList d
				--			Left Join #sLocCompList cg on cg.wCompNo = d.wImportCompNo
				--		WHERE d.wImportCompNo is not null And (d.wBFDrinkShareSettle >0 or d.wBFDrinkNonShareSettle > 0)
				--		Group by d.wImportCompNo, d.wCurrCode, d.wAgentCodeIn					
				
				/***************************************************************************/
				--- Create eSettleTran_TryRun
				PRINT '(2)'

				Select @sRecCount = count(distinct wAgentCodeIn+wLocationGrp)+1 From eSettleTranDtl_TryRun
									Where wTranType='H' And wSettleTranNo IN ( SELECT wSettleTranNo FROM #sLocCompList GROUP BY wSettleTranNo)
				EXEC spaGetRowID @sCompNoMain, 'eSettleTran_TryRun', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---
				
				Insert into eSettleTran_TryRun
					( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, 
						wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
						wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
						wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkToNextMonth, 
						wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
						wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wSettleLineGrp, wLocationGrp, 
						wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wCommissionCutoffHKD, wUpdBy, wUpdDt, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt,wGuid)
				select @sStartRID +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)), 
						lc.wCompNoMain, lc.wSettleCageCodeIn, lc.wSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3','M',					
						sd.wAgentCodeIn, MAX(sd.wCurrCode), SUM(isnull(sd.wC_Roll,0)), SUM(isnull(sd.wC_Comm,0)), SUM(isnull(sd.wC_Drink,0)),
						SUM(isnull(sd.wS_Roll,0)), SUM(isnull(sd.wS_Comm,0)), SUM(isnull(sd.wS_Drink,0)),
						SUM(isnull(sd.wI_Roll,0)), SUM(isnull(sd.wI_Comm,0)), SUM(isnull(sd.wI_Drink,0)),
						SUM(isnull(sd.wCI_Roll,0)), SUM(isnull(sd.wCI_Comm,0)), SUM(isnull(sd.wCI_Drink,0)),
						SUM(isnull(sd.wBFDrink,0)), SUM(isnull(sd.wBFDrinkDeduct,0)), SUM(isnull(sd.wBFExp,0)), 
						SUM(isnull(sd.wBFExpDeduct,0)), SUM(isnull(sd.wPenalty,0)), SUM(isnull(sd.wPenaltyDeduct,0)), 
						SUM(isnull(sd.wCurTotComm,0)), SUM(isnull(sd.wCurTotDrink,0)), SUM(isnull(sd.wCurTotExp,0)), 
						SUM(isnull(sd.wCurTotExp_Card,0)), MAX(isnull(wDrinkShareExpirePeriod,'')), MAX(isnull(wDrinkNonShareExpirePeriod,'')), SUM(isnull(sd.wDrinkToNextMonth,0)),
						SUM(isnull(sd.wDrinkToCash,0)), Max(isnull(sd.wDrinkToCashRate,0)), SUM(isnull(sd.wCurTotDrinkRemain,0)), SUM(isnull(sd.wDrinkRemain,0)), 
						SUM(isnull(sd.wExpRemain,0)), SUM(isnull(sd.wExpRemainFinal_Normal,0)), SUM(isnull(sd.wExpRemainFinal_Card,0)), 
						SUM(isnull(sd.wCommission,0)), SUM(isnull(sd.wCommissionCutoff,0)), 'O' as wStatus, null as wPaidCompNo, null as wPaidDate, '' as wPaidShift, 
						null as wPaidBy, null as wPaidDt, @pLineGrp as wSettleLineGrp,  sd.wLocationGrp , 
						SUM(isnull(sd.wCurTotExp_Org,0)), SUM(isnull(sd.wCurTotExp_CardOrg,0)), MAX(isnull(sd.wCurTotExpFxRate,0)), 
						SUM(isnull(sd.wGlobalPoint_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InForeignCurr,0)), max(cug.wGlobalPointFxRate) as wGlobalPointFxRateToLocal,
						SUM(sd.wCommissionCutoffHKD), MAX(sd.wUpdBy), MAX(sd.wUpdDt), null as wCentralUpdBy, null as wAuthBy, null as wIVRAuthBy, null as wIVRAuthDt,
						CAST (wGuid AS VARCHAR(17)) + @pLineGrp AS wGuid
					From eSettleTranDtl_TryRun sd
						Left Join #sCurrList cug on cug.wCurr='HKD' And cug.wToCurr=sd.wCurrCodeLocal
						INNER JOIN (SELECT wCompNoMain, wSettleCageCodeIn,wSettleTranNo  FROM #sLocCompList GROUP BY wCompNoMain, wSettleCageCodeIn,wSettleTranNo ) lc ON  sd.wSettleTranNo = lc.wSettleTranNo
						LEFT JOIN #sGuidAgent ga ON sd.wAgentCodeIn = ga.wAgentCodeIn
					Where wTranType='H' 
					Group by sd.wAgentCodeIn,lc.wCompNoMain, lc.wSettleCageCodeIn, lc.wSettleTranNo,sd.wLocationGrp  ,ga.wGuid
					PRINT '(3)'
			END	
--select @sBeginTranCount
	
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
					exec spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'spqGetMthEndInfo', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
													@sLogRtnCode output, @sLogErrMsg output
				END TRY
				BEGIN CATCH
				END CATCH
			END
			-------------------------------------------------------------------------------------	
			set @pRtnCode = 0
			set @pErrMessage = 'OK'
			IF (@sBeginTranCount = 0) 
				COMMIT;
				--ROLLBACK

		END TRY
		BEGIN CATCH
			DECLARE @error int, @message varchar(4000), @xstate int;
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
			GOTO SPReturn;
		END CATCH						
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
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo
			Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
			Where c.wStatus ='A' and e.wTranType = 'H'
				And m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList)			
			Group by m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, e.wAgentCodeIn,c.wLocationGrp
				Having (SUM(e.wC_Roll)<>0 Or SUM(e.wS_Roll)<>0 or SUM(e.wI_Roll)<>0 or SUM(e.wCI_Roll)<>0 or 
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
					e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
					e.wCurTotComm , e.wCurTotDrink , e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate,
					e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth , 
					e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission , wCommissionCutoff, 
					e.wDrinkToCashRate, c.wLocationGrp as wLocationGrp, 
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal,
					e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
					isnull(e.wTranType, 'H') as wTranType,e.wShowType,e.wPlayType,e.wChipCode,e.wCustType
			from #sLocCompList c
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo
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
			Left Join #sMthEndLst e on c.wCompNo = e.wCompNo
			Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
			Where c.wStatus ='A' and e.wTranType = 'H'
				And m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList)			
			Group by m.wAgentCode, m.wAgentCode_Display, m.wCName, m.wSort1, m.wSort2, m.wSort3, e.wAgentCodeIn
				Having (SUM(e.wC_Roll)<>0 Or SUM(e.wS_Roll)<>0 or SUM(e.wI_Roll)<>0 or SUM(e.wCI_Roll)<>0 or 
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
	/** End of Display Process Result *************************/

	--------------------------------------------------------------------------------------
SPReturn:
	--- Update Service Log when finish
	--/*
	--IF @pCreateRec = 'Y' BEGIN
	--SELECT @sCurDateTime
		Update eServiceLog Set wEndDateTime=(CASE WHEN @pRtnCode!='0' THEN '1900/01/01' ELSE getdate() END)
			Where wProcessName='spqGetMthEndInfo' And wLocationGrp=@pLocationGrp And wLineGrp=@pLineGrp And wTryRun=@pTryRunMode
				   And wStartDateTime=@sCurrDateTime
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
