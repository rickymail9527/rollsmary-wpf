SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentPointExp_V2]
(
	/*
		EXEC [spq].[GetAgentPointExp_V2]
			@pYearMth = '201802', -- varchar(6)
			@pAgentCodeIn = '4000029818', -- varchar(14)
			@pLineGrp = N'', -- nvarchar(10)
			@pRtnCode = 0, -- int
			@pErrMessage = N'' -- nvarchar(2000)
	*/	
    @pYearMth VARCHAR(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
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
	**/
)
AS
BEGIN
	SET NOCOUNT ON
    SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	SET XACT_ABORT ON  --  automatically rolls back the current transaction when a Transact-SQL statement raises a run-time error
-- added by clifford
--    	

	-- HotFix 2018-04-18 by Nick
	SET @pLineGrp = ''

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
		wIsRewards VARCHAR(1) default 'N',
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
		wPointSettleType VARCHAR(10)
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
		wPointSettleType VARCHAR(10)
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
	
    Create table #sSettleSet
    (
		wCompNo int,
		wCageCodeIn VARCHAR(14),
        wAgentCodeIn varchar(14) ,
        wDrinkPeriod int,
        wDrinkStatus varchar(5) 
		unique clustered (wCompNo, wCageCodeIn, wAgentCodeIn)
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
		wFxRateType CHAR(1) DEFAULT NULL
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

	CREATE TABLE #rtnTable (
	   wAgentCodeIn	  VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wCName			  NVARCHAR(30),
	   wType			  VARCHAR(20),
	   wLocationGrp	  VARCHAR(15),
	   wCurrCode		  VARCHAR(3),
	   wAmount_Share	  DECIMAL(18, 4),
	   wAmount_NonShare	  DECIMAL(18, 4)
    );

    CREATE NONCLUSTERED INDEX idx_agentCodeIn
    ON #rtnTable
    (
	   wAgentCodeIn,
	   wType,
	   wLocationGrp,
	   wCurrCode
    );
	--------------------------------------------------------------------------------------
	DECLARE @sLocationGrp VARCHAR(15) = ''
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
	IF @sTryRunDeveloperTestMode = 'Y'
	BEGIN 
		Print 'P-01a'
		Print convert(varchar(30), getdate(),121);
	END

	DECLARE @sMthEndCount INT
    --- Check if month end exist
    ;WITH cteAllSettleTran AS
    (
	   SELECT est.wYearMth, est.wSettleLineGrp, est.wAgentCodeIn FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT vst.wYearMth, vst.wSettleLineGrp, vst.wAgentCodeIn FROM arch.vwSettleTran AS vst
    )
    SELECT @sMthEndCount = COUNT(*)
    FROM cteAllSettleTran s
    WHERE s.wYearMth = @pYearMth
		AND s.wSettleLineGrp = @pLineGrp
		AND s.wAgentCodeIn = @pAgentCodeIn;
	--------------------------------------------------------------------------------------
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
	
	--------------------------------------------------------------------------------------	
	DECLARE @sCompNoMain INT, @sCageCodeInMain VARCHAR(14), @sDefaultMainCompNo int, @sDefaultMainCageCodeIn VARCHAR(14)

	-- Get Company List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp)
	SELECT m.wCompNo, mc.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling, wLocationGrp
	FROM mCompany m
	INNER JOIN dbo.mCage mc
		ON mc.wCompNo = m.wCompNo
	WHERE m.wNotForRolling = 0
		AND m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王

	--- Set CompNoMain (use when create eSettleTran, eSettleTranDtl, eIOUBonusDtl, eBFTran - wCompNo)
	--- set wMainCompNo_NonShare, wLastCompNo_Share (use when create BFDrink Settle - wCompNo)
	UPDATE lc SET wCompNoMain = 33,wLocationGrp = 'philip02'
	FROM #sLocCompList lc WHERE wLocationGrp = 'philip01'
	--UPDATE lc SET wCompNoMain = mc.wCompNo, wMainCompNo_Share = mc.wCompNo
	UPDATE lc
	SET lc.wCompNoMain = mc.wCompNo ,
		lc.wCageCodeInMain = mc.wCageCodeIn,
		lc.wMainCompNo_Share = mc.wCompNo,
		lc.wMainCageCodeIn_Share = mc.wCageCodeIn
	FROM #sLocCompList lc
	INNER JOIN (
		SELECT wLocationGrp,
			MIN(m.wCompNo) AS wCompNo,
			MIN(mc.wCageCodeIn) AS wCageCodeIn
		FROM dbo.mCompany m
		INNER JOIN mCage mc
			ON mc.wCompNo = m.wCompNo
		GROUP BY wLocationGrp
		) mc
		ON lc.wLocationGrp = mc.wLocationGrp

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
	SET @sCompNoMain = @sDefaultMainCompNo
	SET @sCageCodeInMain = @sDefaultMainCageCodeIn
	
	-- Select @sCompNoMain, @sSettleDate, @sCageCodeIn; goto spreturn
		
	---------------------------------------------------------------------------------	
	DECLARE @sAgentCodeIn VARCHAR(14) = ''
	DECLARE @sAgentCode_Display NVARCHAR(30)= N''
	DECLARE @sCName NVARCHAR(30) = N''

	SELECT 
		@sAgentCodeIn = ma.wAgentCodeIn,
		@sAgentCode_Display = ma.wAgentCode_Display,
		@sCName = ma.wCName
	FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @pAgentCodeIn
	---------------------------------------------------------------------------------	
	IF (@sMthEndCount <> 0)
	BEGIN
	   PRINT '@sMthEndCount <> 0';
	   ;WITH cteAllSettleTranDtlSum AS
	   (
		  SELECT
			 estds.RowID, estds.wProcessType, estds.wCurrCode, estds.wDrinkGrp, estds.wPoint, estds.wExpense, estds.wGuid, estds.wAgentCodeIn, estds.wSettleTranNo, estds.wTranType
		  FROM dbo.eSettleTranDtlSum AS estds WITH (NOLOCK)
		  UNION ALL
		  SELECT
			 vstds.RowID, vstds.wProcessType, vstds.wCurrCode, vstds.wDrinkGrp, vstds.wPoint, vstds.wExpense, vstds.wGuid, vstds.wAgentCodeIn, vstds.wSettleTranNo, vstds.wTranType
		  FROM arch.vwSettleTranDtlSum AS vstds WITH (NOLOCK)
	   )
	   INSERT INTO #rtnTable (wAgentCodeIn, wType, wLocationGrp, wCurrCode, wAmount_Share, wAmount_NonShare)
	   SELECT
		  esttr.wAgentCodeIn, estds.wProcessType AS wType, esttr.wLocationGrp, estds.wCurrCode,
		  SUM(   (CASE
				    WHEN estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					    AND estds.wDrinkGrp = '0' THEN estds.wPoint
				    ELSE 0
			    END
			    ) + (CASE
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '0'
						    AND estds.wPoint = 0 THEN estds.wExpense
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '0'
						    AND estds.wPoint < 0 THEN estds.wPoint * -1
					    ELSE 0
				    END
				   )
			) AS wAmount_Share,
		  SUM(   (CASE
				    WHEN estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					    AND estds.wDrinkGrp = '1' THEN estds.wPoint
				    ELSE 0
			    END
			    ) + (CASE
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '1'
						    AND estds.wPoint = 0 THEN estds.wExpense
					    WHEN estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
						    AND estds.wDrinkGrp = '1'
						    AND estds.wPoint < 0 THEN estds.wPoint * -1
					    ELSE 0
				    END
				   )
			) AS wAmount_NonShare
	   FROM dbo.eSettleTran esttr WITH (NOLOCK)
	   INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
													AND estds.wAgentCodeIn = esttr.wAgentCodeIn
													AND estds.wSettleTranNo = esttr.wSettleTranNo
	   WHERE esttr.wYearMth = @pYearMth
		    AND (	  esttr.wAgentCodeIn = @pAgentCodeIn
				  OR @pAgentCodeIn = ''
			   )
		    AND esttr.wSettleLineGrp = @pLineGrp
		    AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'BF_EXP',
								 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP'
								)
		    AND estds.wTranType = 'H_PointExpDtl'
	   GROUP BY estds.wProcessType, esttr.wLocationGrp, estds.wCurrCode, esttr.wAgentCodeIn;
    END
	ELSE
	BEGIN
		--------------------------------------------------------------------------------------		
		Declare @sYear varchar(4), @sMonth varchar(2), @sBase int    
		DECLARE @sDeductCardExpRatio NUMERIC(18,4), @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
		Declare @sLocationCurrCode varchar(3), @sMissCurrFxRate nvarchar(10)
		Declare @sCompanyCodeIn varchar(14)
		Declare @sDrinkNormalDeduct NUMERIC(18,4)
	
		DECLARE @sLoopPointCommCount INT ,@sLoopPointCommStart INT ,@sLoopExpDtlCount INT,@sLoopExpDtlStart BIGINT,@sLoopSeqNoStart BIGINT
		DECLARE @sLoopComboCount INT, @sLoopComboStart INT, @sLoopPointTypeCount INT, @sLoopComboType VARCHAR(10), @sLoopIsGlobalDeduct VARCHAR(1)
		DECLARE @sLoopComboLocationGrp varchar(15), @sLoopComboDecLocationGrp varchar(15), @sLoopComboPointDeductRatio NUMERIC(18,4), @sLoopComboCommDeductRatio NUMERIC(18,4)
		DECLARE @sLoopExpTypeStart INT
		DECLARE @sShowConfirmedSetting VARCHAR(1) = 'Y'

		-- Add queue process use
		DECLARE @vXML XML,
				@pErrCode INT = 0,
				@pErrMsg NVARCHAR(200)
		----
		SET @sCompanyCodeIn = '1000000000'
		SET @sBase = 10000;
		SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, 'mac01');
		SET @sDefaultMainCageCodeIn = dbo.fnGetMainCompCage(@sDefaultMainCompNo);
		SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
		SET @sYear = left(@pYearMth ,4);
		SET @sMonth = substring(@pYearMth,5,2);		
		Set @sDeductCardExpRatio =0.8;
		SET @sDefaultKeeperCodeIn = '1000000003';	-- 月結獎金暫存卡 	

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
		Update gp Set wLocPointDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 5 WHEN wLocationGrp='philip02' THEN 4
													WHEN wLocationGrp='viet01' THEN 2 WHEN wLocationGrp='aust01' THEN 3 
													WHEN wLocationGrp='kor01' THEN 1 ELSE wLocPointDeductPriority END)	
					  ,wLocExpDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 5 WHEN wLocationGrp='philip02' THEN 4
										  		   WHEN wLocationGrp='viet01' THEN 2 WHEN wLocationGrp='aust01' THEN 3 
												   WHEN wLocationGrp='kor01' THEN 1 ELSE wLocExpDeductPriority END)	
					  ,wLocCommDeductPriority=(CASE WHEN wLocationGrp='mac01' THEN 5 WHEN wLocationGrp='philip02' THEN 4
										  			WHEN wLocationGrp='viet01' THEN 2 WHEN wLocationGrp='aust01' THEN 3 
													WHEN wLocationGrp='kor01' THEN 1 ELSE wLocCommDeductPriority END)	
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
			--GOTO SPReturn;

			RETURN;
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
		
		--------------------------------------------------------------------------------------	
		INSERT INTO #sSpecialSetting
		SELECT s.wAgentCodeIn,
			s.wSetCode,
			MAX(s.wValue),
			0 AS wDeductValue
		FROM eSettleItemSetOther s
		--inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
		WHERE wYearMth = @pYearMth
		GROUP BY wAgentCodeIn,
			wSetCode

		--------------------------------------------------------------------------------------
		-- calculate B數 股東佣差
		--EXEC spa.SetBPlaySettle_MthComm @pYearMth, '', @pErrCode, @pErrMsg	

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
		
		Where  s.wYear = @sYear And s.wMonth = @sMonth	And isnull(e.wDeductType, '') !='X' 
			And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)	
		Group by e.wCompNo, e.wCageCodeIn, e.wAgentCodeIn, a.wAgentCode, lc.wCurr, lc.wDrinkGrp, e.wFxRateRMB, e.wFxRateHKD, cl.wFxRateDaily, cl.wFxRateDivideDaily,
				 (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END), lc.wLocationGrp
		--Having sum(isnull(e.wAmount,0))<>0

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
			--LEFT Join dbo.eMonthlyInterest mi ON mi.wPointID = e.RowID
		Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
			AND (m2.wYear < @sYear Or (m2.wYear = @sYear And m2.wMonth<=@sMonth))
			And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
			And e.wExpirePeriod >= @sYear+@sMonth
			And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
	--select getdate(), 5
	--Select * from #sBFDrinkList; return;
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
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCageCodeIn = rt.wCageCodeIn AND er.wCurrCode = rt.wCurrCode
					Where rd.wYear+rd.wMonth = @pYearMth
						-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
						-- 不包括海外團 轉碼數
						-- Jay & Mark 海外團唔會有Rolling 數
						-- And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)
						--And rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
						AND er.wCompNo IS NULL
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
							1 AS wCommDeductPriority, 'N' AS wIsLocalCapital, '' AS wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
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
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
						ORDER BY r.wCompNo, r.wCageCodeIn, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr,
								 r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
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
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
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
						1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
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
					--GOTO SPReturn;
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
							1 as wCommDeductPriority, 'N' as wIsLocalCapital, '' as wShowType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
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
				LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode
				LEFT JOIN #sRollList_Bonus erb ON erb.wRollTranNo = rd.wTranNo AND erb.wRollTypeCode= rr.wRollTypeCode
			Where rd.wYear = @sYear And rd.wMonth = @sMonth
					--And (@pAgentCodeIn = '' Or rt.wAgentCodeIn In 
					--	(Select v.wAgentCodeIn From eSettleItemSetLevel v Where v.wLvlAgentCodeIn = @pAgentCodeIn
					--	And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)))
					--And rr.wRollRatio > 0 -- adjust 會負, so can't use
					And erb.wRollTranNo IS NULL
					-- 不包括海外團 轉碼數
					-- Jay & Mark 海外團唔會有Rolling 數
					--And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
					And ISNULL(rt.wShowType,'') IN ('', 'E')
					--AND rt.wCurrCode Not In (select wCurrCode From #sExcludeRollingCurr)
					AND er.wCompNo IS NULL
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
						LEFT JOIN #sExcludeRollingCurr er ON rt.wCompNo = er.wCompNo AND er.wCurrCode = rt.wCurrCode		-- 應該無PHP
						LEFT join cteTelebetB ctb ON bps.wRefNo = ctb.wBPlayRefNo
					Where bps.wRollTranYearMth = @sYear + @sMonth 
							And isnull(bps.wSettleInstantTranNo,'') =''
							AND bps.wType='MTHCOMM'
							And ((ISNULL(rt.wShowType,'') IN ('B','BG') And bps.wSettleCommission<>0) Or ISNULL(rt.wShowType,'')='BX')
							AND rt.wAgentCodeIn = bps.wBPlayAgentCodeIn
							And (@pAgentCodeIn = '' Or bps.wBPlayAgentCodeIn = @pAgentCodeIn)
							AND ctb.wBPlayRefNo IS NULL	-- 不要好E投B月結出數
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
				1 AS wCommDeductPriority, r.wIsLocalCapital, r.wShowType, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType
			FROM #sRollList r
				INNER JOIN #sRateList ra ON r.wCompNo=ra.wCompNo AND ra.wCageCodeIn = r.wCageCodeIn AND r.wRollTypeCode=ra.wRollTypeCode AND r.wAgentCodeIn=ra.wAgentCodeIn AND ISNULL(ra.wType,'')=''
								AND (ra.wPlayType = '' OR ra.wPlayType = r.wPlayType)
								AND (ra.wChipCode = '' OR ra.wChipCode = r.wChipCode ) 
								AND (ra.wCurrCode = '' OR ra.wCurrCode = r.wCurr)
				INNER JOIN dbo.mCompany mc ON ra.wCompNo = mc.wCompNo
				LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = r.wCompNo
				LEFT JOIN #sCurrList cu ON cu.wTableType = r.wTableType AND cu.wCurr = r.wCurr AND cu.wToCurr = ccc.wCurrCode --@sLocationCurrCode
		
			GROUP BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType
			ORDER BY r.wCompNo, r.wCageCodeIn, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, ccc.wCurrCode, r.wDrinkGrp, r.wIsLocalCapital, r.wShowType,r.wCommRate, r.wDrinkRate, ra.wDrinkRate,ra.wCommRate, r.wIsTelbRolling, r.wIsSCGunner, wPointSettleType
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
			WHERE ebpts.wType = 'MTHCOMMRTN'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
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
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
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
			   1, cbcr.wIsLocalCapital, cbcr.wShowType, 'N', 'N', ''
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
			WHERE ebpts.wType = 'MTHCOMM'
				AND ebpts.wRollTranYearMth = @pYearMth
				AND ebpt.wAgentCodeIn <> ebpts.wBPlayAgentCodeIn
				AND (ebpts.wBPlayAgentCodeIn = @pAgentCodeIn OR @pAgentCodeIn = '')
				AND ISNULL(ebpts.wSettleInstantTranNo, '') = ''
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
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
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
			   1, cbcr.wIsLocalCapital, cbcr.wShowType, 'N', 'N', ''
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
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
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
		1, '', 'BE', 'Y', 'Y', '' 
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
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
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
		1, '', 'BE', 'Y', 'Y', ''
	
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
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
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
			1, '', 'BE', 'Y', 'Y', ''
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
			wCommDeductPriority, wIsLocalCapital, wShowType, wIsTelbRolling, wIsSCGunner, wPointSettleType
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
			1, '', 'BE', 'Y', 'Y', ''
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
			--GOTO SPReturn;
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
		Select r.wCompNo, MIN(r.wCageCodeIn), r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wCurrCodeLocal, 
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
				lc.wLocationGrp, 'M', 
				r.wIsTelbRolling,
				r.wIsSCGunner,
				r.wPointSettleType
			From #sCommListDtl r
			INNER JOIN #sLocCompList lc ON lc.wCompNo = r.wCompNo AND lc.wCageCodeIn = r.wCageCodeIn
			--INNER JOIN dbo.mCompany mc ON r.wCompNo  = mc.wCompNo
			Where r.wAgentCodeIn is not null
			Group by --r.wCageCodeIn, r.wIsLocalCapital, 
					r.wCompNo, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType,r.wPlayType,r.wChipCode, r.wCurr, r.wCustType, r.wCurrCodeLocal, 
					 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, r.wFxRateLocalToHKD_Exp, wShowType, wCommDeductPriority,
					 lc.wLocationGrp, r.wIsTelbRolling, r.wIsSCGunner, r.wPointSettleType
			Order by r.wCompNo, r.wDrinkGrp, r.wAgentCodeIn, max(r.wRID) --, r.wCageCodeIn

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
	--SELECT * from #sCommList;goto spreturn;	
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
			LEFT JOIN #sCompCurrCode ccc ON ccc.wCompNo = bp.wCompNo
			Left Join #sCurrList cu on cu.wCurr=lc.wCurrCode And cu.wToCurr='HKD'
		WHERE  bp.wYearMth >= @sYear+@sMonth
			And (@pAgentCodeIn = '' Or bp.wAgentCodeIn=@pAgentCodeIn)
			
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
			Left Join #sCurrList cu on cu.wCurr=lc.wCurr And cu.wToCurr='HKD'
		WHERE e.wType='CUR_EXP' And e.wFreeExp = 'Y'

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
		WHERE p.wType = 'MTHINT_POINT'
			OR p.wType = 'BF_TELB_POINT'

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
		Select b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType,'' AS wTableType,'' AS wChipCode, ccc.wCurrCode as wCurrCode, '' as wCustType,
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
			1 as wCommDeductPriority, null as wDrinkDeductPriority,b.wLocationGrp,'M' AS wFxRateType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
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
			Select b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType,'' AS wTableType,'' AS wChipCode, ccc.wCurrCode as wCurrCode, '' as wCustType,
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
				1 as wCommDeductPriority, null as wDrinkDeductPriority,b.wLocationGrp,'M' AS wFxRateType, 'N' AS wIsTelbRolling, 'N' AS wIsSCGunner, '' AS wPointSettleType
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
		Declare @sExpNonShare NUMERIC(18,4), @sExpNonShare_Org NUMERIC(18, 4),@sExpDrinkGrp int, @sExpCurrCode VARCHAR(3),@sExpGroup VARCHAR(10)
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
		UPDATE #sExpSummaryList
		SET wExpShareRemain = wExpShare - wExpShareSettle,
			wExpNonShareRemain = wExpNonShare - wExpNonShareSettle
		WHERE wType IN ('BF_EXP', 'CUR_EXP', 'BPOINT_EXP')
			AND wFreeExp = 'N'

		-- Negative Drink Remain (未扣佣金前)
		UPDATE #sCommList
		SET wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
			wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
		WHERE (wDrinkShare + wDrinkNonShare - wDrinkShareSettle - wDrinkNonShareSettle) < 0

		IF @sTryRunDeveloperTestMode = 'Y'
		BEGIN 
			PRINT convert(varchar(30), getdate(),121);
		END
		
		---------------------------------------------------------------------------------	
		-- Org Point & Exp type balance
		INSERT INTO #rtnTable
		        ( wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT spsl.wType,
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare_Org),
			SUM(spsl.wDrinkNonShare_Org)
		FROM #sPointSummaryList spsl
		GROUP BY 
			spsl.wType,
			spsl.wLocationGrp,
			spsl.wCurrCode
	
		INSERT INTO #rtnTable
		        (
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			CASE WHEN (sesl.wExpGroup = 'UO' AND sesl.wType IN ('CUR_EXP', 'BF_EXP')) THEN sesl.wType + '_CARD' ELSE sesl.wType END ,
			sesl.wLocationGrp,
			sesl.wCurrCode,
			SUM(sesl.wExpShare_Org),
			SUM(sesl.wExpNonShare_Org)
		FROM #sExpSummaryList sesl
		GROUP BY 
			CASE WHEN (sesl.wExpGroup = 'UO' AND sesl.wType IN ('CUR_EXP', 'BF_EXP')) THEN sesl.wType + '_CARD' ELSE sesl.wType END ,
			sesl.wLocationGrp,
			sesl.wCurrCode

		---------------------------------------------------------------------------------	
		-- Point & Exp Remain balance
		-- Current month
		INSERT INTO #rtnTable
		        ( 
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'CUR_SHARE_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wExpirePeriod = @pYearMth
			AND spsl.wType NOT IN ('MTHINT_POINT', 'CUR_TELB_POINT', 'BF_TELB_POINT')
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode

		INSERT INTO #rtnTable
		        ( 
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'CUR_TELB_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wExpirePeriod = @pYearMth
			AND spsl.wType IN ('CUR_TELB_POINT', 'BF_TELB_POINT')
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode

		INSERT INTO #rtnTable
		        (
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT
			'CUR_MONTH_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wExpirePeriod = @pYearMth
			AND spsl.wType = 'MTHINT_POINT'
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode

		-- Not current month
		INSERT INTO #rtnTable
		        (
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'ACT_SHARE_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wExpirePeriod > @pYearMth
			AND spsl.wType NOT IN ('MTHINT_POINT', 'CUR_TELB_POINT', 'BF_TELB_POINT')
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode

		INSERT INTO #rtnTable
		        ( 
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'ACT_TELB_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wExpirePeriod > @pYearMth
			AND spsl.wType IN ('CUR_TELB_POINT', 'BF_TELB_POINT')
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY
			spsl.wLocationGrp,
			spsl.wCurrCode

		INSERT INTO #rtnTable
		        ( 
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'ACT_MONTH_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wExpirePeriod > @pYearMth
			AND spsl.wType = 'MTHINT_POINT'
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode

		-- Total Share point remain
		INSERT INTO #rtnTable
		        ( 
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'SHARE_POINT_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wDrinkGrp = 0
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode
		
		-- Total Non-Share point remain
		INSERT INTO #rtnTable
		        ( 
		          wType ,
		          wLocationGrp ,
		          wCurrCode ,
		          wAmount_Share ,
		          wAmount_NonShare
		        )
		SELECT 
			'NON_SHARE_REMAIN',
			spsl.wLocationGrp,
			spsl.wCurrCode,
			SUM(spsl.wDrinkShare - spsl.wDrinkShareSettle),
			SUM(spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle)
		FROM #sPointSummaryList spsl
		WHERE spsl.wDrinkGrp = 1
			AND (
				(spsl.wDrinkShare - spsl.wDrinkShareSettle) > 0
				OR (spsl.wDrinkNonShare - spsl.wDrinkNonShareSettle) > 0
				)
		GROUP BY 
			spsl.wLocationGrp,
			spsl.wCurrCode
	    ---------------------------------------------------------------------------------
		--Exp Remain balance
		IF (
				SELECT COUNT(1)
				FROM #sExpSummaryList sesl
				WHERE sesl.wDrinkGrp = 0
					AND (
						ROUND(sesl.wExpShareRemain, 0) <> 0
						OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
						)
				) > 0
		BEGIN
			DELETE s
			FROM #rtnTable s
			WHERE wType = 'SHARE_POINT_REMAIN'

			INSERT INTO #rtnTable (
				wType,
				wLocationGrp,
				wCurrCode,
				wAmount_Share,
				wAmount_NonShare
				)
			SELECT 
				'SHARE_POINT_REMAIN',
				sesl.wLocationGrp,
				sesl.wCurrCode,
				SUM(sesl.wExpShareRemain) * -1,
				SUM(sesl.wExpNonShareRemain) * -1
			FROM #sExpSummaryList sesl
			WHERE sesl.wDrinkGrp = 0
				AND (
						ROUND(sesl.wExpShareRemain, 0) <> 0
						OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
						)
			GROUP BY 
				sesl.wLocationGrp,
				sesl.wCurrCode

		END

		IF (
				SELECT COUNT(1)
				FROM #sExpSummaryList sesl
				WHERE sesl.wDrinkGrp = 1
					AND (
						ROUND(sesl.wExpShareRemain, 0) <> 0
						OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
						)
				) > 0
		BEGIN
			DELETE s
			FROM #rtnTable s
			WHERE wType = 'NON_SHARE_REMAIN'

			INSERT INTO #rtnTable
				( 
					wType ,
					wLocationGrp ,
					wCurrCode ,
					wAmount_Share ,
					wAmount_NonShare
				)
			SELECT
				'NON_SHARE_REMAIN',
				sesl.wLocationGrp,
				sesl.wCurrCode,
				SUM(sesl.wExpShareRemain) * -1,
				SUM(sesl.wExpNonShareRemain) * -1
			FROM #sExpSummaryList sesl
			WHERE sesl.wDrinkGrp = 1
				AND (
						ROUND(sesl.wExpShareRemain, 0) <> 0
						OR ROUND(sesl.wExpNonShareRemain, 0) <> 0
						)
			GROUP BY 
				sesl.wLocationGrp,
				sesl.wCurrCode
		END
	END
	----
	set @pRtnCode = 0
	set @pErrMessage = 'OK'
	
	---------------------------------------------------------------------------------	
	--Return result
	SELECT @sAgentCodeIn AS wAgentCodeIn ,
           @sAgentCode_Display AS wAgentCode_Display ,
           @sCName AS wCName ,
           rt.wType ,
           rt.wLocationGrp ,
           rt.wCurrCode,
           ISNULL(rt.wAmount_Share, 0) AS wAmount_Share,
           ISNULL(rt.wAmount_NonShare, 0) AS wAmount_NonShare 
	FROM #rtnTable rt
	ORDER BY rt.wType, rt.wLocationGrp, rt.wCurrCode
	/*
	;WITH cteAllTypeCombo AS (
		SELECT slcl.wLocationGrp, scl.wCurr, spt.wType
		FROM #sLocCompList slcl, #sCurrList scl, @sProcessType spt
		GROUP BY slcl.wLocationGrp, scl.wCurr, spt.wType
	)
	SELECT @sAgentCodeIn AS wAgentCodeIn ,
           @sAgentCode_Display AS wAgentCode_Display ,
           @sCName AS wCName ,
           catc.wType ,
           catc.wLocationGrp ,
           catc.wCurr AS wCurrCode ,
           ISNULL(wAmount_Share, 0) AS wAmount_Share,
           ISNULL(wAmount_NonShare, 0) AS wAmount_NonShare
	FROM cteAllTypeCombo catc
	LEFT JOIN #rtnTable rt
		ON rt.wLocationGrp = catc.wLocationGrp
		AND rt.wType = catc.wType
		AND catc.wCurr = rt.wCurrCode
	ORDER BY catc.wType, catc.wLocationGrp, wCurrCode
	*/
	--------------------------------------------------------------------------------------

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
	IF OBJECT_ID('tempdb..#sExpSummaryList') IS NOT NULL
		DROP TABLE #sExpSummaryList
	IF OBJECT_ID('tempdb..#sPointSummaryList') IS NOT NULL
		DROP TABLE #sPointSummaryList
	IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL
		DROP TABLE #sBFDrinkList
	IF OBJECT_ID('tempdb..#sSettleSet') IS NOT NULL
		DROP TABLE #sSettleSet
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sSpecialSetting') IS NOT NULL
		DROP TABLE #sSpecialSetting
	IF OBJECT_ID('tempdb..#sAgentSettleAtMacauList') IS NOT NULL
		DROP TABLE #sAgentSettleAtMacauList
	IF OBJECT_ID('tempdb..#sCompCurrCode') IS NOT NULL
		DROP TABLE #sCompCurrCode
	IF OBJECT_ID('tempdb..#sLocationGrpPriorityList') IS NOT NULL
		DROP TABLE #sLocationGrpPriorityList
	IF OBJECT_ID('tempdb..#sSettleCurrPriorityList') IS NOT NULL
		DROP TABLE #sSettleCurrPriorityList
	IF OBJECT_ID('tempdb..#sSettleCurrList') IS NOT NULL
		DROP TABLE #sSettleCurrList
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
	IF OBJECT_ID('tempdb..#sMthEnd_BPlayList') IS NOT NULL
		DROP TABLE #sMthEnd_BPlayList		
				
END
SET ANSI_NULLS ON


GO
