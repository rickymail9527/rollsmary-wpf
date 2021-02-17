SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [dbo].[spqGetMthEndInfo_New]
(
	/*
		exec dbo.spqGetCommRate 0, '201208', '1000010180', '', 'Y', 0, ''
		exec dbo.spqGetMthEndInfo 10, '201404', '', '', '', 'N', 'N', 0, 'mac01', null, null, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '201404', '', '', 'H', 'Y', 'N', 0, 'mac01', null, null, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 31, '201404', '', '', 'H', 'Y', 'N', 0, 'aust01', 0.125, null, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '201301', '1000010180', '', '', 'N', 'N', 0, 'mac01', null, null, null, 1000000000, 0, ''
		-- Create
		exec dbo.spqGetMthEndInfo 10, '201301', '1000010180', '', '', 'N', 'Y', 0, 'mac01', null, null, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '201405', '', '', '', 'N', 'Y', 0, 'mac01', 0, 0, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 10, '201405', '', '', '', 'N', 'Y', 1, 'mac01', 0, 0, null, 1000000000, 0, ''
		--
		exec dbo.spqGetMthEndInfo 31, '201405', '', '', '', 'N', 'Y', 0, 'aust01', 7.4319, 0, null, 1000000000, 0, ''
		exec dbo.spqGetMthEndInfo 31, '201405', '', '', '', 'N', 'Y', 1, 'aust01', 7.4319, 0, null, 1000000000, 0, ''
	*/
	/* @pTryRunMode
		0 - Normal (No need to save data to eSettleTran_TryRun Table)
		1 - 有轉碼/有消費 (save to TryRun Table)
	*/
	@pCompNo int,
    @pYearMth varchar(6),
	@pAgentCodeIn varchar(14),
	@pLineGrp nvarchar(10),
	@pTranType varchar(1),			-- '', H, D
	@pIsSummary varchar(1),		-- Y/N (for pTranType='H')
	@pCreateRec varchar(1),		-- Y/N (Y-Save to Table, N-Preview)
	@pTryRunMode varchar(2)='0',	-- 0 - Normal, 1 - Try Run (For 消費SMS)
	@pLocationGrp varchar(15) = '',
	@pGlobalPointFxRate numeric(18,4),			-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency (eg. AUD to HKD 8, Foreign to HKD)
	@pFxRate_ForeignToHKD numeric(18,4),		-- no use
	@pCurrFxRateLst xml,
	@pUpdBy bigint,	
	@pRtnCode int output,
	@pErrMessage nvarchar(2000) output
	
	/** 
		-----------------------------------------
		Card Expense Compare Rule:
			*** total 積分= 前累積分+Free Expense+當月積分+匯入澳門積分			
			if total 積分 < bf card expense, then (total drink * 0.8)
			if total 積分 >= bf card expense, then (card expense / 0.8)
		-----------------------------------------
		deduct flow:
		step 01  -> 積分表- Get All Points (贈送積分, Free Expense, 前累積分, 當月積分, Import 澳門積分[for oversea])
					** 扣積分Priority: 贈送積分> Free Expense> 前累積分> 當月積分> Import 澳門積分
					** 扣消費Priority: 前欠消費> 前欠卡消費> 本月消費> 本月卡消費
					** 贈送積分在海外1對1扣, Import 澳門積分在海外8拆使用
		-------
		step 02  -> Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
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
		------- ***
		step 05B -> Create DrinkCompare List base on Card Expense Compare Rule (must have share drink or BFCardExp)
				 -> 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List)
		-------
		step 05C -> 積分表- Current expense
		-------
		step 05D -> Create DrinkCompare List base on Card Expense Compare Rule (must have share drink or CardExp)
				 -> 積分表(共用)- Current Card expense (Apply Point or Expense deduct base on Deduct List)
		------- 			
		step 06  -> Use Commission to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty
		step 07  -> Use 共用 BF Drink (Expire), 共用 Cur Drink (Expire), 共用 Import Macau Drink[if oversea] (Expire) to Deduct Remain IOU Penalty after Commission Deduct
				 -> can only use 共用 BF Drink, 共用 Cur Drink which is expire at current period And DrinkGrp = 0 to deduct iou penalty
				 -> remain drink will change to cash
		step 08  -> Check BF remain, Current Drink Remain
				    Change Drink to Cash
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
        wAgentCodeIn varchar(14),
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
    	wRollTypeCode varchar(5),
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wCommRate NUMERIC(18,6) default 0,
		wDrinkRate NUMERIC(18,6) default 0,
		wType varchar(1) default '',  -- B-Bonus, '' -Normal
		UNIQUE Clustered (wAgentCodeIn, wLvlAgentCodeIn, wRowId)
    );
    
    Create table #sIOUBonus
    (	            
		wRid bigint not null,
        wRollTranNo varchar(14), 
        wHoldAgentCodeIn varchar(14), 
        wStatus varchar(2),
        wPartialPercentage numeric(16,6) null default 0,
        wBonusRate numeric(18,6) null default 0,
		wDrinkGrp int
        UNIQUE Clustered (wRollTranNo)
    );
    
    Create table #sRollList_Bonus
    (	
        wCompNo int,    
        wRollTranNo varchar(14),
		wYearMth varchar(6),
        wAgentCodeIn varchar(14),
        wCardCode nvarchar(5),
        wRollTypeCode varchar(5),
		wTableType varchar(10),
        wCurr nvarchar(10),
        wRolling NUMERIC(22,4) default 0,        
        wBonusType varchar(10), -- NORMAL, MONTHLY (月結M)
		wBonusStatus varchar(1), -- Status 'A'[未處理], Status 'P'[待處理], 'H'[待付款], 'C'[完成], 'I'[完成轉C]
        wRollStatus varchar(1), -- O - 未離場, C - 離場		
        wBonusRid bigint null,
        wHoldAgentCodeIn varchar(14), 
        wPartialPercentage numeric(16,6) null default 0,        
        wBonusRate numeric(18,6) null default 0,
        wBonusRate_ToHolder numeric(18,6) null default 0,
        wBonusRate_ToRollAgent numeric(18,6) null default 0,
		wDrinkGrp int
    );
     
	Create table #sRollList
    (	
        wCompNo int,        
        wAgentCodeIn varchar(14),
        wRollTypeCode varchar(5),
		wTableType varchar(10),
        wCurr varchar(3),
        wRolling NUMERIC(22,4) default 0,
		wDrinkGrp int
    );   
    
    Create table #sCommList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL primary key,
		wCompNo int,
    	wAgentCodeIn varchar(14),    	
    	wRollTypeCode varchar(5),
		wTableType varchar(10),
    	wCurr varchar(3),
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(18,4) default 0,
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,
    	wRolling NUMERIC(22,4) default 0,
    	wCommOrg NUMERIC(18,4) default 0,    	
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wCommExpSettle NUMERIC(18,4) default 0,
    	wCommBFExpSettle NUMERIC(18,4) default 0,
    	wCommPenaltySettle NUMERIC(18,4) default 0,
    	wDrinkShareSettle NUMERIC(18,4) default 0,
    	wDrinkNonShareSettle NUMERIC(18,4) default 0,
    	wDrinkShare_NegativeRemain NUMERIC(18,4) default 0,
        wDrinkNonShare_NegativeRemain NUMERIC(18,4) default 0,
		wDrinkShare_NegativeRemain_Final NUMERIC(18,4) default 0,
        wDrinkNonShare_NegativeRemain_Final NUMERIC(18,4) default 0,
    	wDrinkToCash NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
    	wDrinkShareExpirePeriod varchar(6),
    	wDrinkNonShareExpirePeriod varchar(6),
    	wDrinkGrp int,
		wAllowToUse varchar(1),
		wSettleCurrCode varchar(3) default '', 
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4),
		wDeductPriority smallint null
    	UNIQUE Clustered (wAgentCodeIn, wDrinkGrp, wRID)
    );
	CREATE NONCLUSTERED INDEX IDX_COMMLIST2 ON #sCommList (wRID)

    Create table #sCommListDtl
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,
    	wAgentCodeIn varchar(14),
    	wDnAgentCodeIn varchar(14),
    	wRollTypeCode varchar(5),
		wTableType varchar(10),
    	wCurr varchar(3),
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(18,4) default 0,
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,
    	wRolling NUMERIC(22,4) default 0,
    	wCommRate NUMERIC(18,6) default 0,
    	wDrinkRate NUMERIC(18,6) default 0,
    	wCommOrg NUMERIC(18,4) default 0,    	
    	wDrinkShareOrg NUMERIC(18,4) default 0,
    	wDrinkNonShareOrg NUMERIC(18,4) default 0,
    	wComm NUMERIC(18,4) default 0,
    	wDrinkShare NUMERIC(18,4) default 0,
    	wDrinkNonShare NUMERIC(18,4) default 0,    	
    	wDrinkGrp int,
    	wIsBonus varchar(1) default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wBonusType varchar(10) default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal    	
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo varchar(14),
		wSettleCurrCode varchar(3) default '', 
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4)
    );  
    
    Create table #sExpList -- include UO Exp
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wCompNo int,       
        wAgentCodeIn varchar(14),
        wAgentCode nvarchar(20),
		wExpShare_Org NUMERIC(18,4) default 0,
        wExpNonShare_Org NUMERIC(18,4) default 0,
        wExpShare NUMERIC(18,4) default 0,
        wExpNonShare NUMERIC(18,4) default 0,
        wExpShareSettle NUMERIC(18,4) default 0,
        wExpNonShareSettle NUMERIC(18,4) default 0,
        wExpShareRemain NUMERIC(18,4) default 0,
        wExpNonShareRemain NUMERIC(18,4) default 0,
		wExpShareRemain_Final NUMERIC(18,4) default 0,
        wExpNonShareRemain_Final NUMERIC(18,4) default 0,
        wDrinkGrp int,
        wExpGroup varchar(10), 
        wSubCard varchar(1),
        wFreeExp varchar(1),
        wDrinkShareExpirePeriod varchar(6),
    	wDrinkNonShareExpirePeriod varchar(6),
		wAllowToUse varchar(1),
		wFxRateRMB NUMERIC(18,4) default 0,
		wFxRateHKD NUMERIC(18,4) default 0,
		wSettleCurrCode varchar(3),
		UNIQUE Clustered (wAgentCodeIn, wDrinkGrp, wRID)
    );
	CREATE NONCLUSTERED INDEX IDX_ExpLst2 ON #sExpList (wRID)

    Create table #sPenaltyList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPenaltyRID bigint,
		wYearMth varchar(6),
		wCompNo int,       
        wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wFxRate NUMERIC(18,4) default 0, 
        wPenalty NUMERIC(18,4) default 0,
        wPenaltySettle NUMERIC(18,4) default 0,
        wSettleRID bigint,
		wMType varchar(10),
		wDeductSeq int
    );    

	-- update field wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShareToCash, wDrinkNonShareToCash, wExpirePeriod
	Create table #sPointSummaryList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wPriority smallint,
		wType char(20),		-- BONUS_POINT, FREE_POINT, BF_POINT, CURRENT_POINT, IMPORT_POINT
		wRecordRID bigint null,
		wCompNo int null,      
        wAgentCodeIn varchar(14),  
		wCurrCode varchar(3),
		wFxRate NUMERIC(18,4) default 0,       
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
        wDrinkNonShareToCash NUMERIC(18,4) default 0 ,
        wDrinkGrp int null,
        wSettleRID bigint,
		wAllowToUse varchar(1), 		
		wDrinkCurr varchar(3),
		wGlobalUse smallint,
		wPointFxRate NUMERIC(18,4) default 0,		
		wDeductRatio NUMERIC(18,4) default 0,		--- 1.25 Ratio			
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)	
    );    
	CREATE NONCLUSTERED INDEX IDX_POINTSUM2 ON #sPointSummaryList (wType, wRecordRID)

    Create table #sBFDrinkList
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wType char(20),
		wBFDrinkRID bigint,
		wCompNo int,      
        wAgentCodeIn varchar(14),  
		wCurrCode varchar(3),
		wFxRate NUMERIC(18,4) default 0,       
        wExpirePeriod varchar(6),
        wBFDrinkShare NUMERIC(18,4) default 0,
        wBFDrinkNonShare NUMERIC(18,4) default 0,
        wBFDrinkShareSettle NUMERIC(18,4) default 0,
        wBFDrinkNonShareSettle NUMERIC(18,4) default 0,
        wBFDRinkShareToCash NUMERIC(18,4) default 0,
        wBFDRinkNonShareToCash NUMERIC(18,4) default 0 ,
        wDrinkGrp int,
        wSettleRID bigint,
		wAllowToUse varchar(1), 		
		wDrinkCurr varchar(3),
		wGlobalUse smallint,
		wPointFxRate NUMERIC(18,4) default 0,		
		wDeductRatio NUMERIC(18,4) default 0,		--- 1.25 Ratio		
		wBFDrinkShare_Org NUMERIC(18,4) default 0,
        wBFDrinkNonShare_Org NUMERIC(18,4) default 0
		UNIQUE Clustered (wType, wAgentCodeIn, wDrinkGrp, wRID)
    );    
	CREATE NONCLUSTERED INDEX IDX_BFDrink2 ON #sBFDrinkList (wRID)

    Create table #sBFExp
    (	
		wRID bigint IDENTITY(1,1) NOT NULL,
		wBFExpRID bigint,
		wCompNo int,        
        wAgentCodeIn varchar(14),
		wCurrCode varchar(3),
		wFxRate NUMERIC(18,4) default 0, 
        wBFExp NUMERIC(18,4) default 0,
        wBFExpSettle NUMERIC(18,4) default 0,
		wExpGroup varchar(10),
        wSettleRID bigint,
		wDrinkGrp int,
		wDeductPriority smallint null
    );    

    Create table #sLineGrpLst
    (
        wLineGrp nvarchar(10)
    );

    Create table #sSettleSet
    (
		wCompNo int,
        wAgentCodeIn varchar(14),
        wDrinkPeriod int,
        wDrinkStatus varchar(5)
		unique clustered (wCompNo, wAgentCodeIn)
    );

    Create table #sMthEndLst
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
    	wAgentCodeIn varchar(14) default '',
    	wDnAgentCodeIn varchar(14) default '',
		wTableType varchar(10),
    	wCurrCode varchar(3) default '',
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(18,4) default 0,
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,6) default 0,
    	wC_DrinkRate NUMERIC(18,6) default 0,   	
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,   	
    	wCI_Roll NUMERIC(22,4) default 0,    	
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
		wCurTotExpFxRate NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_Share NUMERIC(18,4) default 0,
		wCurTotDrinkRemain_NonShare NUMERIC(18,4) default 0,
		wDrinkRemain NUMERIC(18,4) default 0,
		wDrinkToNextMonth NUMERIC(18,4) default 0,
		wDrinkShareExpirePeriod nvarchar(6),
    	wDrinkNonShareExpirePeriod nvarchar(6),
		wDrinkToCash NUMERIC(18,4) default 0,
		wDrinkToCashRate NUMERIC(18,4) default 0,
		wExpRemain NUMERIC(18,4) default 0, -- Total ExpRemain
		wExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wExpRemainFinal_Card NUMERIC(18,4) default 0,
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,	
		wGlobalPoint_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InHKD NUMERIC(18,4) default 0,	
		wGlobalPointUse_InForeignCurr NUMERIC(18,4) default 0,	
		wGlobalPointFxRateToLocal NUMERIC(18,4) default 0,
		wSettleCurrCode varchar(3) default '',
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4),
		wCommissionHKD NUMERIC(18,4) default 0,
		wCommissionCutoffHKD NUMERIC(18,4),
    	wBonusType varchar(10) default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo varchar(14) default '',    	
		wTranType varchar(3) --H: header, --D: Detail,
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
    );	  

	Create table #sMthEndLst_Bonus
    (
		wRowId int identity(1,1) primary key,
    	wCompNo int,
    	wAgentCodeIn varchar(14) default '',
    	wDnAgentCodeIn varchar(14) default '',
    	wCurrCode varchar(3) default '',  
		wCurrCodeLocal varchar(3) default '',   
		wFxRateCurrToLocal NUMERIC(18,4) default 0, 
		wFxRateDivideCurrToLocal NUMERIC(18,4) default 0,  	
    	wC_Roll NUMERIC(22,4) default 0, 
    	wC_CommRate NUMERIC(18,6) default 0,
    	wC_DrinkRate NUMERIC(18,6) default 0,   	
    	wC_Comm NUMERIC(18,4) default 0,
    	wC_Drink NUMERIC(18,4) default 0,
		wS_Roll NUMERIC(22,4) default 0,    	
    	wS_CommRate NUMERIC(18,6) default 0,
    	wS_DrinkRate NUMERIC(18,6) default 0,   	
    	wS_Comm NUMERIC(18,4) default 0,
    	wS_Drink NUMERIC(18,4) default 0,
    	wI_Roll NUMERIC(22,4) default 0,    	
    	wI_CommRate NUMERIC(18,6) default 0,
    	wI_DrinkRate NUMERIC(18,6) default 0,   	
    	wI_Comm NUMERIC(18,4) default 0,
    	wI_Drink NUMERIC(18,4) default 0,
    	wCI_CommRate NUMERIC(18,6) default 0,
    	wCI_DrinkRate NUMERIC(18,6) default 0,   	
    	wCI_Roll NUMERIC(22,4) default 0,    	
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
		wExpRemain NUMERIC(18,4) default 0,
		wExpRemainFinal_Normal NUMERIC(18,4) default 0,
		wExpRemainFinal_Card NUMERIC(18,4) default 0, 
		wCommission NUMERIC(18,4) default 0,
		wCommissionCutoff NUMERIC(18,4) default 0,	
		wFxRateCurrToHKD NUMERIC(18,4),
		wFxRateDivideCurrToHKD NUMERIC(18,4),
		wCommissionCutoffHKD NUMERIC(18,4),
    	wBonusType varchar(10) default '',	  -- BONUS (獎金), UPLINE (上線), BASE-自己, ''-Normal
    	wCondition varchar(5) default '',  -- KEEP
    	wRollTranNo varchar(14) default '',    	
		wTranType varchar(3) --H: header, --D: Detail,
		unique clustered (wAgentCodeIn, wCompNo, wRowId)
    );	  

    Create table #sLocCompList
    (	
        wCompNo int,        
        wCageCodeIn varchar(14),
        wCName nvarchar(30),
		wCurr varchar(3),
        wDrinkGrp int,
        wSortSeq int,
        wStatus varchar(2),		
		wMain smallint,
		wNotForRolling smallint	
    ); 

    Create table #sShareList
    (	
		wAgentCodeIn varchar(14) primary key
    ); 

    Create table #sDrinkCompareList
    (	
		wAgentCodeIn varchar(14) primary key,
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

    Create table #sCurrListTemp
    (	
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(18,4) default 0,
		wFxRateDivide numeric(18,4) default 0,
		wToCurr varchar(3)		
    );

	Create table #sCurrList
    (	
		wTableType varchar(10),
		wCurr varchar(3),
		wCName nvarchar(20),
		wEName nvarchar(20),
		wFxRate NUMERIC(18,4) default 0,
		wFxRateDivide numeric(18,4) default 0,
		wToCurr varchar(3)		
    );

	Create table #sSpecialSetting
    (	
        wAgentCodeIn varchar(14),
		wSetCode varchar(15),
		wValue numeric(18,6),
		wDeductValue numeric(18,6)
    );

	Create table #sAgentSettleAtHKDList
    (
        wAgentCodeIn varchar(14),
		wSettleCurrCode varchar(3)
    );
	--------------------------------------------------------------------------------------	
	/*  for edmx generate
		Select c.wCName as wCompCName, 
				m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
				m.wAgentCode as wDnAgentCode, m.wAgentCode_Display as wDnAgentCode_Display, m.wCName as wDnAgentCName,
				e.wCompNo, e.wAgentCodeIn, m.wAgentCodeIn as wDnAgentCodeIn, e.wCurrCode, 
				e.wCurrCode as wCurrCodeLocal, convert(NUMERIC(18,4), 0) AS wFxRateCurrToLocal, convert(NUMERIC(18,4), 0) AS wFxRateDivideCurrToLocal,  
				e.wC_Roll, e.wC_Comm , e.wC_Drink, e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll , e.wCI_Comm ,
    			e.wCI_Drink , e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty as wBFPenalty,
    			e.wCurTotComm , e.wCurTotDrink, e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate, 
				convert(NUMERIC(18,4), 0) AS wCurTotDrinkRemain_Share, convert(NUMERIC(18,4), 0) AS wCurTotDrinkRemain_NonShare, 
				e.wDrinkRemain, e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission , wCommissionCutoff, e.wDrinkToCashRate, e.wLocationGrp, 
				e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, 
				convert(NUMERIC(18,4), 0) as wFxRateCurrToHKD, convert(NUMERIC(18,4), 0) as wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
				'H' as wTranType
		from mCompany c
		Left Join eSettleTran e on c.wCompNo = e.wCompNo
		Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn		
		Where c.wStatus ='-';
		return;
	*/

	--------------------------------------------------------------------------------------
	--- Add Service Log when start and CreateRec  = Y
	--/*
	IF @pCreateRec = 'Y' BEGIN
		Declare @sCurrDateTime datetime2
		--- Not Macau Settle And Not a Try Run
		if (@pLocationGrp != 'mac01' And @pLineGrp = '' And @pTryRunMode = '0') begin
			if (Select count(*) from eSettleTran Where wLocationGrp = 'mac01' And wSettleLineGrp = @pLineGrp And wYearMth = @pYearMth) = 0 begin
				set @pRtnCode = 1
				set @pErrMessage = 'Macau Location Need to Settle First'
				GOTO SPReturn;
			end
		end

		--- Update eServiceLog		
		Update eServiceLog Set wEndDateTime='1900/01/01' Where wEndDateTime is null --And DATEDIFF(MINUTE, wStartDateTime, GetDATE()) > 30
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
    Declare @sNextYearMth varchar(6), @sConvertRatio NUMERIC(18,4), @sDefaultMainCompNo int, @sDefaultKeeperCodeIn varchar(14), @sCompGrpID nvarchar(50)
	Declare @sCompNoMain int, @sCageCodeIn varchar(14), @sCurDateTime datetime, @sSettleDate datetime, @sSettleTranNo varchar(14), @sSettleDateTime datetime
	Declare @sRecCount int, @sRID bigint, @sStartRID bigint
	Declare @sIsOversea varchar(2), @sLocationCurrCode varchar(3), @sMissCurrFxRate varchar(3)
	Declare @sCompanyCodeIn varchar(14), @sLocationName nvarchar(50)
	Declare @sDrinkNormalDeduct NUMERIC(18,4), @sDrinkGlobalDeduct NUMERIC(18,4)
	----
	SET @sLocationName = isnull((Select wTitle from vwCountry Where wLocationGrp = @pLocationGrp),'')
	SET @sCompanyCodeIn = '1000000000'
	SET @sBase = 10000;
	SET @sIsOversea = dbo.fnIsOverseaLocation(null, @pLocationGrp);
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(null, @pLocationGrp);
	SET @sCompGrpID = (Select wValue from mSysTable Where wItemCode = 'COMPANY_GROUP_ID')
	SET @sYear = left(@pYearMth ,4);
	SET @sMonth = substring(@pYearMth,5,2);		
	SET @sNextYearMth= Convert(varchar(6),DATEADD(month, 1, 
							CONVERT(dateTime, Left(@pYearMth,4)+'/'+Right(@pYearMth,2)+'/01')), 112)
	Set @sConvertRatio =0.8;
	SET @sDefaultKeeperCodeIn = '1000000003';	-- 月結獎金暫存卡 
	Select @sEndDateStr= Convert(varchar(8), wEndDate, 112) From mSettlePeriod 
			Where wCompNo=@sDefaultMainCompNo And wYear + wMonth = @pYearMth	
	----
	Set @sLocationCurrCode = isnull((Select top 1 wCurrCode from mCompany Where wCompNo=@sDefaultMainCompNo), '')	
	SET @pGlobalPointFxRate = (CASE WHEN isnull(@pGlobalPointFxRate, 1) In (1, 0) then null ELSE @pGlobalPointFxRate END)

	--------------------------------------------------------------------------------------
	---- Get FxRate of selected Period (for Settle and Rolling From Other Currency to Default Currency eg. RMB to HKD at Macau)
	--- GET From XML
	DECLARE @sDocHandleCurrtLst INT
--	set @pCurrFxRateLst = '
--<ArrayOfSettlementCurrList>\r\n  
--<SettlementCurrList>\r\n    
--<wTableType />\r\n    <wCurr>RMB</wCurr>\r\n    <wFxRate>1.0000</wFxRate>\r\n    <wFxRateDivide>0.8070</wFxRateDivide>\r\n    <wToCurr>HKD</wToCurr>\r\n  
--</SettlementCurrList>\r\n  
--<SettlementCurrList>\r\n    <wTableType>HKD</wTableType>\r\n    <wCurr>RMB</wCurr>\r\n    <wFxRate>1.0000</wFxRate>\r\n    <wFxRateDivide>0.8070</wFxRateDivide>\r\n    <wToCurr>HKD</wToCurr>\r\n  
--</SettlementCurrList>\r\n
--</ArrayOfSettlementCurrList>'

	IF (@pCurrFxRateLst is not null) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrFxRateLst
		Insert into #sCurrList (wTableType, wCurr, wFxRate, wFxRateDivide, wToCurr)
		SELECT	*
			FROM OPENXML (@sDocHandleCurrtLst, '/ArrayOfSettlementCurrList/SettlementCurrList', 2)
			WITH (
				wTableType varchar(10), wCurr varchar(3), wFxRate numeric(18,4), wFxRateDivide numeric(18,4), wToCurr varchar(3)
			)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
	END

	--- IF XML string Not Found, Get From System
	IF ((Select count(*) from #sCurrList) = 0) BEGIN
		Insert into #sCurrListTemp (wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr)
			EXEC dbo.spqGetCurrList '', '', @pYearMth, '';
		Insert into #sCurrList
			Select '', wCurr, wCName, wEName, wFxRate, wFxRateDivide, wToCurr from #sCurrListTemp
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

	--- if RMB Use wFxRateDivide, others use wFxRate
	Update #sCurrList Set wFxRate=isnull(wFxRate, 1), wFxRateDivide=isnull(wFxRateDivide, 1)
	Update #sCurrList Set wFxRate=1 Where wCurr In ('HKD','CNY')
	Update #sCurrList Set wFxRateDivide=1 Where wCurr Not In ('HKD','CNY')
--Select * from #sCurrList;return;

	--------------------------------------------------------------------------------------
	Declare @sMainCompNo_Share int, @sMainCompNo_NonShare int, @sLastCompNo_Share int, @sLastCompNo_NonShare int 
	-- Get Company List
	Insert into #sLocCompList (wCompNo, wCageCodeIn, wCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling)
		Select m.wCompNo, cg.wCageCodeIn, m.wCName, m.wCurrCode, m.wDrinkGrp, m.wSortSeq, m.wStatus, m.wMain, m.wNotForRolling	
			From mCompany m 
			Left Join 
				(Select wCompNo, MAX(wCageCodeIn) as wCageCodeIn from mCage Group by wCompNo) as cg on m.wCompNo = cg.wCompNo
		Where wNotForRolling=0 And (@pLocationGrp = '' Or wLocationGrp=@pLocationGrp)

	--- Get Other Setting
	IF ((Select wLocationGrp From mCompany where wCompNo=@pCompNo) != @pLocationGrp) BEGIN
		SET @sCompNoMain = @sDefaultMainCompNo
	END 
	ELSE BEGIN
		SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END)
	END
	Select @sSettleDate = wEndDate from mSettlePeriod Where wCompNo=@sCompNoMain And wYear+wMonth = @pYearMth	
	Select @sCageCodeIn = wCageCodeIn From #sLocCompList Where wCompNo= @sCompNoMain;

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

	--------------------------------------------------------------------------------------	
	-- for suncity only
	if (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') begin 
		--- SunCity Unshow List (Need not MonthEnd of 外團卡)
		Insert into #sAgentUnShowList
			select wAgentCodeIn from mAgent Where 
				(wAgentCode In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
				 or wAgentCode_Old In ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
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
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp = @pLocationGrp
SET @sMthEndCount = 0
	---------------------------------------------------------------
	-- if already MonthEnd, then copy record to TryRun Table
	Declare @sSettleDateTime_TryRun datetime
	Select @sSettleDateTime_TryRun = max(wCurDateTime) From eSettleTran_TryRun s 
		Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp = @pLocationGrp

	if (@sMthEndCount > 0 And @sSettleDateTime <> isnull(@sSettleDateTime_TryRun, GETDATE())) begin
		Delete From eSettleTran_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And wLocationGrp = @pLocationGrp
		Delete From eSettleTranDtl_TryRun Where wYearMth = @pYearMth And wSettleLineGrp=@pLineGrp And wLocationGrp = @pLocationGrp
		---
		Select @sRecCount = count(*)+1 From eSettleTran s Where s.wSettleTranNo = @sSettleTranNo;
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
			Where s.wSettleTranNo = @sSettleTranNo
		---
		Select @sRecCount = count(*)+1 From eSettleTranDTl s Where s.wSettleTranNo = @sSettleTranNo;
		EXEC spaGetRowID @sCompNoMain, 'eSettleTranDTl_TryRun', @sRecCount, @rtn = @sRID output;
		SET @sStartRID = @sRID - (@sRecCount-1)
		Insert into eSettleTranDtl_TryRun
				(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
				wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, 
				wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, 
				wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
				wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wDrinkToCashRate, wLocationGrp)
			Select @sStartRID + (ROW_NUMBER() over (order by RowID)) as RowID, 
				wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
				wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
				wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, 
				wI_DrinkRate, wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate,
				wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, 
				wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain, 
				wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wDrinkToCashRate, wLocationGrp
			From eSettleTranDTl s 
			Where s.wSettleTranNo = @sSettleTranNo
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
					Where s.wYearMth = @pYearMth And s.wSettleLineGrp=@pLineGrp And s.wLocationGrp = @pLocationGrp
			end
		end
	end

	---------------------------------------------------------------
	IF (@pCreateRec = 'Y')
	BEGIN
		set @pRtnCode = 0
		set @pErrMessage = 'OK'
		IF @sMthEndCount > 0 GOTO SPReturn;
	END
	ELSE
	BEGIN	
		IF @sMthEndCount > 0  BEGIN
			--- eSettleTran = eSettleTran_TryRun if monthend Existed
			IF (@pTranType = 'H' And @pIsSummary='Y')
			BEGIN
				;WITH cteSettleTranDtl AS (
					SELECT sd.wAgentCodeIn,
						ISNULL(SUM((CASE WHEN lc.wDrinkGrp=0 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
						ISNULL(SUM((CASE WHEN lc.wDrinkGrp=1 THEN sd.wCurTotDrinkRemain ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare
					FROM dbo.eSettleTranDtl_TryRun sd 
						Left Join #sLocCompList lc ON lc.wCompNo=sd.wSettleCompNo
					WHERE sd.wTranType ='H' AND sd.wYearMth=@pYearMth And sd.wLocationGrp = @pLocationGrp
					GROUP BY sd.wAgentCodeIn
				)
				Select lc.wCName as wCompCName, 
						m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
						'' as wDnAgentCode, '' as wDnAgentCode_Display, '' as wDnAgentCName,
						e.wCompNo, e.wAgentCodeIn, '' as wDnAgentCodeIn, e.wCurrCode, e.wCurrCode as wCurrCodeLocal, null as wFxRateCurrToLocal, null as wFxRateDivideCurrToLocal,
						e.wC_Roll, e.wC_Comm , e.wC_Drink, e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll , e.wCI_Comm ,
    					e.wCI_Drink , e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty as wBFPenalty,
    					e.wCurTotComm , e.wCurTotDrink, e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate,  
						ISNULL(sd.wCurTotDrinkRemain_Share,0) AS wCurTotDrinkRemain_Share, ISNULL(sd.wCurTotDrinkRemain_NonShare,0) AS wCurTotDrinkRemain_NonShare, 
						e.wDrinkRemain , e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission, wCommissionCutoff,  
						e.wDrinkToCashRate, e.wLocationGrp, 
						e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
						'H' as wTranType
				From eSettleTran_TryRun e
					Left Join mCompany lc on lc.wCompNo = e.wCompNo
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					LEFT JOIN cteSettleTranDtl sd ON sd.wAgentCodeIn=e.wAgentCodeIn				
				Where lc.wStatus ='A' And e.wYearMth=@pYearMth And wSettleLineGrp = @pLineGrp And e.wLocationGrp = @pLocationGrp
					And m.wAgentCodeIn Not In 
						(select wAgentCodeIn from #sAgentUnShowList)
					And (@pAgentCodeIn ='' Or m.wAgentCodeIn = @pAgentCodeIn) And e.wStatus In ('C','O')				
					And (e.wC_Roll<>0 or e.wS_Roll<>0 or e.wI_Roll<>0 or e.wCI_Roll<>0 or  
						 e.wBFDrink<>0 or
						 e.wCurTotComm<>0 or e.wCurTotDrink<>0 or e.wBFExpDeduct<>0 or e.wPenaltyDeduct<>0 or 
						 sd.wCurTotDrinkRemain_Share <>0 or sd.wCurTotDrinkRemain_NonShare <>0 or 
						 e.wCommissionCutoff<>0)
				Order by m.wSort1, m.wSort2, m.wSort3
			END
			ELSE
			BEGIN			
				Select lc.wCName as wCompCName, 
						m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
						m1.wAgentCode as wDnAgentCode, m1.wAgentCode_Display as wDnAgentCode_Display, m1.wCName as wDnAgentCName,
						e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
						e.wC_Roll, e.wC_Comm, e.wC_Drink, e.wS_Roll, e.wS_Comm, e.wS_Drink, e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, 
    					e.wCI_Drink , e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wPenalty as wBFPenalty,
    					e.wCurTotComm , e.wCurTotDrink, wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate, 
						ISNULL((CASE WHEN cp.wDrinkGrp=0 THEN e.wCurTotDrinkRemain ELSE 0 END),0) AS wCurTotDrinkRemain_Share,
						ISNULL((CASE WHEN cp.wDrinkGrp=1 THEN e.wCurTotDrinkRemain ELSE 0 END),0) AS wCurTotDrinkRemain_NonShare,
						e.wDrinkRemain, e.wDrinkToNextMonth, e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission, wCommissionCutoff,
						e.wDrinkToCashRate, e.wLocationGrp, 
						e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal, e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
						isnull(e.wTranType, 'H') as wTranType
				from eSettleTranDtl_TryRun e
					Left Join mCompany lc on lc.wCompNo = e.wCompNo
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Left Join mAgent m1 on m1.wAgentCodeIn = e.wDnAgentCodeIn 
					Left JOIN #sLocCompList cp ON cp.wCompNo=e.wSettleCompNo
				Where lc.wStatus ='A' And e.wLocationGrp = @pLocationGrp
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
			Select wLineGrp from dbo.fnSettleExcludeLineGrp('', @pYearMth, @pLocationGrp) Where wLineGrp != '';
	END
	ELSE
	BEGIN
		SET @sInclude = 1;
		INSERT INTO #sLineGrpLst SELECT @pLineGrp
	END
 --select * from #sLineGrpLst	
/********************/

	--------------------------------------------------------------------------------------
	-- BF Expense (only have DrinkGrp=0)
	Insert into #sBFExp
		Select e.RowID, e.wCompNo, e.wAgentCodeIn, e.wCurrCode, e.wFxRate, 
				(e.wInAmt - isnull(e.wTotSetAmt,0)) as wBFExp, 0 as wBFExpSettle, isnull(wExpGroup, '') as wExpGroup, 0 as wSettleRID, 
				0 as wDrinkGrp, null as wDeductPriority
			From eBFTran e 
				inner join #sLocCompList lc on lc.wCompNo= e.wCompNo
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
				And e.wActionType ='' And e.wItemGrp = 'BFEXP' And e.wStatus = 'O'
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)	

 --Select * from #sBFExp; return;
/********************/

	-- Expense List
	-- wDeductType = 'X' means use Cash and need not deduct the Drink Quota
	Insert into #sExpList
		Select e.wCompNo, e.wAgentCodeIn, a.wAgentCode,
				round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare_Org,
				round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare_Org, 
				round(sum((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpShare,
				round(sum((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wAmount,0) ELSE 0 END)),2) as wExpNonShare, 
				0 as wExpShareSettle, 0 as wExpNonShareSettle, 0 as wExpShareRemain, 0 as wExpNonShareRemain, 0 as wExpShareRemain_Final, 0 as wExpNonShareRemain_Final,
				lc.wDrinkGrp, (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END) as wExpGroup, 
				'N' as wSubCard, 'N' as wFreeExp, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod, '' as wAllowToUse, e.wFxRateRMB, 
				e.wFxRateHKD, null as wSettleCurrCode
			From mSettlePeriod s
				inner Join eExpTran e on e.wCompNo = s.wCompNo And e.wPeriodCodeIn = s.wPeriodCodeIn
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
			Where  s.wYear = @sYear And s.wMonth = @sMonth	And isnull(e.wDeductType, '') !='X' 
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)	
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))			
			Group by e.wCompNo, e.wAgentCodeIn, a.wAgentCode, lc.wDrinkGrp, e.wFxRateRMB, e.wFxRateHKD,
					 (CASE WHEN e.wExpGroup = 'UO' And e.wExpType In ('E') THEN 'UO' ELSE '' END)

	--- Find Free Expense
	Update #sExpList set wFreeExp='Y' Where wExpGroup != 'UO' And (wExpShare <0 Or wExpNonShare <0)
	--- Find SubCard and Change to MainCard AgentCodeIn
	Update #sExpList set wSubCard='Y' Where right(wAgentCode,1) between 'a' and 'z'
	Update #sExpList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) Where wSubCard='Y'
	Update #sExpList set wAgentCode=LEFT(wAgentCode, len(wAgentCode)-1) 
		Where wSubCard='Y' and right(wAgentCode,1) between 'a' and 'z'
	Update e set wAgentCodeIn=m.wAgentCodeIn 
		From #sExpList e
			inner join mAgent m on m.wAgentCode=e.wAgentCode And m.wType='AGENT'
		Where wSubCard='Y'

--Select * from #sExpList Where wFreeExp='Y' Order by wAgentCodeIn, wDrinkGrp; goto SPReturn;
--Select * from #sExpList Order by wAgentCodeIn, wDrinkGrp; return;
/********************/

	---------------------------------------------------------------------------------
	-- BF Drink
	Insert into #sBFDrinkList
			(wType, wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle,
			 wBFDRinkShareToCash, wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
			 wBFDrinkShare_Org, wBFDrinkNonShare_Org)
		Select 'BF_POINT', e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo, 
				e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare, 
				0 as wBFDrinkShareSettle, 0 as wBFDrinkShareSettle, 0 as wBFDRinkShareToCash, 0 as wBFDRinkNonShareToCash, lc.wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, lc.wCurr as wDrinkCurr, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio, 
				((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
				((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org
			From eBFTran e
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo	
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp	
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
				And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
				And e.wExpirePeriod >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))	

--Select * from #sBFDrinkList; return;
/********************/	

	-- Penalty List (Get Normarl IOU Penalty Only)
	Insert into #sPenaltyList	
		Select e.RowID, m.wYear+m.wMonth, e.wCompNo, e.wAgentCodeIn, wCurrCode, wFxRate,
			   (e.wInAmt - e.wTotSettleAmt), 0 , 0 as wSettleRID, wMType,
			   (CASE WHEN wMType = 'IOU' THEN 0 ELSE 1 END) as wDeductSeq
			From eIOUPenalty e
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo
				inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
			Where (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth)) 
				And e.wItemType ='' And e.wActionType ='' And e.wStatus = 'O'
				And e.wMType = 'IOU'
				And e.wDisable_Permanent != 1 And e.wDisable_Current != 1
				And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn);	

--Select * from #sPenaltyList ; return;		
/********************/	

	---------------------------------------------------------------------------------	
	-- Get Commission Rate of Rolling
    Insert into #sRateList (wCompNo, wRollTypeCode, wAgentCodeIn, wLvlAgentCodeIn, wCommRate, wDrinkRate)
		exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, '', 'N', '';

-- select * from #sRateList Order by wAgentCodeIn, wCompNo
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
			-- Get IOU Bonus Tran
			Insert into #sIOUBonus (wRid, wRollTranNo, wHoldAgentCodeIn, wStatus, wPartialPercentage, wBonusRate, wDrinkGrp)
				Select b.RowID, b.wRollTranNo, b.wHoldAgentCodeIn, b.wStatus, b.wPartialPercentage, b.wDiffAmt, lc.wDrinkGrp
					From eIOUBonus b
						inner join eRollTran rt on rt.wTranNo = b.wRollTranNo
						inner join #sLocCompList lc on lc.wCompNo= rt.wCompNo
					Where ((b.wStatus In ('C', 'I') and b.wCompleteYear = @sYear and b.wCompleteMonth = @sMonth) or b.wStatus = 'P')
							-- 不包括海外 團 轉碼數
							And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
					
			--------------------------------------------------------------------------------------------------------------
			-- Get Rolling Tran (not Cash Type) (日結M 及 月結M)
			-- 日結M only have 'Gain 現金佣', 月結 have 'Gain 獎金' and 'Gain 現金佣'
			Insert into #sRollList_Bonus (wCompNo, wRollTranNo, wYearMth, wAgentCodeIn, wCardCode, wRollTypeCode, wTableType, wCurr, wRolling, wBonusType, wBonusStatus, 
										  wRollStatus, wBonusRid, wHoldAgentCodeIn, wPartialPercentage, wBonusRate, wBonusRate_ToHolder, wBonusRate_ToRollAgent,
										  wDrinkGrp)
				Select rt.wCompNo, rt.wTranNo, rd.wYear+rd.wMonth, rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''),
					   rt.wCurrCode as wCurr, SUM(rr.wRollRatio) as wRolling, 
					   (CASE WHEN rt.wCardCode like N'%Z%' THEN 'MONTHLY' ELSE 'NORMAL' END) as wBonusType, ib.wStatus as wBonusStatus, rt.wStatus as wRollStatus,
					   max(ib.wRid) as wBonusRid, MAX(ib.wHoldAgentCodeIn), max(ib.wPartialPercentage),(max(ib.wBonusRate)/@sBase) as wBonusRate, 0 as wBonusRate_ToHolder, 
					   0 as wBonusRate_ToRollAgent, ib.wDrinkGrp
				From #sIOUBonus ib
					inner join eRollTran rt on rt.wTranNo = ib.wRollTranNo
					inner join eRollTranDtl rd on rd.wTranNo = rt.wTranNo
					inner join eRollTranDtlRatio rr on rr.wReferRID=rd.RowID
					inner Join mAgent a on a.wAgentCodeIn = rt.wAgentCodeIn
					Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
				Where rd.wYear+rd.wMonth = @pYearMth
					-- And ((rt.wStatus ='O' And rr.wRollTypeCode != 'C') Or ib.wRollTranNo is not null)
					And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
					-- 不包括海外 團 轉碼數
					And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 			
				Group by rt.wCompNo, rt.wTranNo, rd.wYear, rd.wMonth, rt.wAgentCodeIn, rt.wCardCode, rr.wRollTypeCode, isnull(rt.wTableType,''), rt.wCurrCode, ib.wStatus, rt.wStatus, ib.wDrinkGrp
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
				--	exec dbo.spqGetCommRate 0, @pYearMth, @pAgentCodeIn, 'B';	
				--Update #sRateList Set wType ='B'

			-- Commission List Dtl of Bonus Tran's Commission (if Rolling status is 'O', then store upper line Commission to 月結獎金暫存卡)
			-- Cut the wBonusRate at wCommRate From Rolling Agent (eg. wBonusRate is 20 And CommRate is 90, means the CommRate is (90-20)=70)
			-- the BonusRate is zero if status is 'I'[完成轉C] (包括日結,月結), if 月結, Bonus Rate also belong to Rolling Agent, so set to zero
			Insert into #sCommListDtl
				Select r.wCompNo, ra.wLvlAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType,
						r.wCurr, @sLocationCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						sum(r.wRolling) as wRolling, max(isnull(ra.wCommRate,0)) as wCommRate, max(isnull(ra.wDrinkRate,0)) as wDrinkRate,
						sum(r.wRolling) * 
								(isnull(max(ra.wCommRate),0)-(CASE WHEN r.wAgentCodeIn = ra.wLvlAgentCodeIn THEN max(isnull(r.wBonusRate,0)) ELSE 0 END)) as wCommOrg,
						sum((CASE WHEN r.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
						sum((CASE WHEN r.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,				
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
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD
						-- (CASE WHEN r.wAgentCodeIn != ra.wLvlAgentCodeIn And r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo -- 扣起上線佣
					From #sRollList_Bonus r
						inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn --And ra.wType='B'
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = @sLocationCurrCode
					Group by r.wCompNo, r.wAgentCodeIn, ra.wLvlAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr,
							 r.wDrinkGrp, r.wRollStatus, r.wRollTranNo
				
			-- Commission List Dtl of Bonus Tran's Bonus to Holder (if Bonus Status is 'P', then store Holer's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn
			Insert into #sCommListDtl
				Select r.wCompNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END) as wAgentCodeIn, 
						r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, @sLocationCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						sum(r.wRolling) as wRolling, max(isnull(r.wBonusRate_ToHolder,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0) as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,				
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToHolder),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						--inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn --And ra.wType='B'
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = @sLocationCurrCode
					Where r.wBonusRate_ToHolder >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
					Group by r.wCompNo, r.wAgentCodeIn, r.wRollTranNo, (CASE WHEN r.wHoldAgentCodeIn is null THEN @sDefaultKeeperCodeIn ELSE r.wHoldAgentCodeIn END), 
							 r.wRollTypeCode, r.wTableType, r.wCurr, r.wDrinkGrp, r.wBonusStatus, r.wRollTranNo

			-- Commission List Dtl of Bonus Tran's Bonus to Rolling Agent (if Bonus Status is 'P', then store Rolling Agent's bonus to 月結獎金暫存卡)
			-- if iouBonus's wStatus = 'P', Set to @sDefaultKeeperCodeIn And wCondition to 'KEEP'
			Insert into #sCommListDtl
				Select r.wCompNo, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, @sLocationCurrCode as wCurrCodeLocal, 
						max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
						max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
						sum(r.wRolling) as wRolling, max(isnull(r.wBonusRate_ToRollAgent,0)) as wCommRate, 0 as wDrinkRate,
						sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0) as wCommOrg,
						0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,				
						round((sum(r.wRolling) * isnull(max(r.wBonusRate_ToRollAgent),0)) * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
						0 as wDrinkShare, 0 as wDrinkNonShare, 			
						r.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType,
						(CASE WHEN r.wBonusStatus='P' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD
						-- (CASE WHEN r.wRollStatus='O' THEN 'KEEP' ELSE '' END) as wCondition, r.wRollTranNo
					From #sRollList_Bonus r
						--inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn --And ra.wType='B'
						Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = @sLocationCurrCode
					Where r.wBonusRate_ToRollAgent >0 --And ra.wAgentCodeIn = ra.wLvlAgentCodeIn
					Group by r.wCompNo, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType, r.wCurr, 
							 r.wDrinkGrp, r.wBonusStatus, r.wRollTranNo	
			
			-- Check if any Currcode fxrate Missing
			SET @sMissCurrFxRate = isnull((Select wCurr from #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0), '')
			IF @sMissCurrFxRate != '' BEGIN
				set @pRtnCode = 1
				set @pErrMessage = 'Missing Exchange Rate of Currency ' + @sMissCurrFxRate
				--RAISERROR (@pErrMessage, 11, 1)
				GOTO SPReturn;
			END

			--- Get PayBack Bonus which is 扣起at Previous Month
			;With TmpBonusKeepDtl as (
				select wRollTranNo, wYearMth_Create as wYearMth, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wAgentCodeIn_Gain, 
					   wFxRateCurrToLocal, wFxRateDivideCurrToLocal
					From eioubonusDtl Where wStatus='KEEP'
			)
			,TmpBonusRtn as (
				Select rt.wCompNo, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,'') as wTableType, sum(wRollRatio) as wRolling,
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
					Where b.wCompleteYear + b.wCompleteMonth = @pYearMth
							-- 不包括海外 團 轉碼數
							And rt.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign)  
					Group by rt.wCompNo, bd.wRollTranNo, rt.wCurrCode, bd.wYearMth, rr.wRollTypeCode, isnull(rt.wTableType,''), b.wPartialPercentage, bd.wAgentCodeIn_Gain, rt.wAgentCodeIn, 
							 bd.wFxRateCurrToLocal, bd.wFxRateDivideCurrToLocal
			)
			, TmpBonusRtnFinal as (
				Select wCompNo, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType, wRolling, wTotCommGain, wAgentCodeIn_Gain as wAgentcodeIn, wPartialPercentage, 
					isnull(round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgent_GainComm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal
					From TmpBonusRtn
				union all
				Select wCompNo, wRollTranNo, wCurrCode, wYearMth, wRollTypeCode, wTableType, wRolling, wTotCommGain, wAgentCodeIn_Roll, 100- wPartialPercentage, 
					isnull(wTotCommGain - round(wTotCommGain * (wPartialPercentage/100),0), 0) as wAgentRoll_Comm, wFxRateCurrToLocal, wFxRateDivideCurrToLocal 
					From TmpBonusRtn Where wPartialPercentage !=100
			)
			Insert into #sCommListDtl
				Select r.wCompNo, r.wAgentCodeIn as wAgentCodeIn, r.wAgentCodeIn as wDnAgentCodeIn, r.wRollTypeCode, r.wTableType, 
						r.wCurrCode, @sLocationCurrCode, max(wFxRateCurrToLocal), max(wFxRateDivideCurrToLocal),
						sum(r.wRolling) as wRolling, 0 as wCommRate, 0 as wDrinkRate,
						sum(isnull(r.wTotCommGain,0)) as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,				
						sum(isnull(r.wAgent_GainComm, 0)) as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare, 			
						lc.wDrinkGrp, 'Y' as wIsBonus, 'BONUS' as wType, '' as wCondition, r.wRollTranNo,
						null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD
					From TmpBonusRtnFinal r
						inner join #sLocCompList lc on lc.wCompNo= r.wCompNo
					Group by r.wCompNo, r.wAgentCodeIn, r.wRollTranNo, r.wRollTypeCode, r.wTableType, r.wCurrCode, lc.wDrinkGrp, r.wRollTranNo	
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

	----------------------------------------------------------------------------------------------
    -- Rolling
    Insert into #sRollList
		Select rd.wCompNo, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''),
				t.wCurrCode as wCurr,
				sum(isnull(rr.wRollRatio,0)) as wRoll, lc.wDrinkGrp
			From eRollTranDtl rd
				inner join #sLocCompList lc on lc.wCompNo= rd.wCompNo
				Left Join eRollTran t on t.wCompNo=rd.wCompNo And t.wTranNo=rd.wTranNo
				--inner Join #sTmpLevelList v on v.wAgentCodeIn = t.wAgentCodeIn
				Left Join eRollTranDtlRatio rr on rr.wReferRID = rd.RowID	
				Left Join mAgent m on m.wAgentCodeIn = t.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp = m.wLineGrp			
			Where rd.wYear = @sYear And rd.wMonth = @sMonth
				  And (@pAgentCodeIn = '' Or t.wAgentCodeIn In 
						(Select v.wAgentCodeIn From eSettleItemSetLevel v Where v.wLvlAgentCodeIn = @pAgentCodeIn
						And v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)))
				  --And rr.wRollRatio > 0 -- adjust 會負, so can't use
				  And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
				  And t.wTranNo Not In (Select wRollTranNo From #sRollList_Bonus)
				    -- 不包括海外 團 轉碼數
				  And rd.wTranNo Not in (Select distinct wTranNo from eRollTranDtlForeign) 
			Group by rd.wCompNo, rd.wYear, rd.wMonth, t.wAgentCodeIn, rr.wRollTypeCode, isnull(t.wTableType,''), t.wCurrCode, t.wCardCode, lc.wDrinkGrp
				Having sum(isnull(rr.wRollRatio,0)) <>0
	---
	-- Delete #sRollList Where wRolling =0;	
/********************/	
--Select * from #sCommListDtl;
--Select * from #sRollList;return;

	---------------------------------------------------------------------------------
	--- if Oversea
	Declare @sDeductRatio numeric(18,4) = 1;
	IF @sIsOversea = 'Y' BEGIN
		-- Find Settle List which is settle at HKD
		;With cteAgentList as (
			Select distinct wAgentCodeIn From #sRollList
		    union all
			Select distinct wAgentCodeIn From #sRollList_Bonus
			union all
			Select distinct wAgentCodeIn From #sBFDrinkList
		    union all
			Select distinct wAgentCodeIn From #sExpList
		)
		Insert into #sAgentSettleAtHKDList
			Select c.wAgentCodeIn, v.wSettleCurrCode
				From (Select distinct wAgentCodeIn From cteAgentList) c
				inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo And v.wRollTypeCode = 'C'
							  And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn
				Group by c.wAgentCodeIn, v.wSettleCurrCode	
		--- Add Upper
		Insert into #sAgentSettleAtHKDList
			Select c.wAgentCodeIn, v.wSettleCurrCode
				From 
					(Select wLvlAgentCodeIn as wAgentCodeIn From mAgentLevel v
							inner Join #sAgentSettleAtHKDList sh on sh.wAgentCodeIn = v.wAgentCodeIn
						Where v.wAgentCodeIn != v.wLvlAgentCodeIn 
							  And v.wLvlAgentCodeIn Not In (Select wAgentCodeIn From #sAgentSettleAtHKDList)
						Group by v.wLvlAgentCodeIn) c
					inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo And v.wRollTypeCode = 'C'
							  And isnull(wSettleCurrCode,'')= 'HKD') v on v.wAgentCodeIn = c.wAgentCodeIn
				Group by c.wAgentCodeIn, v.wSettleCurrCode	
		--------
		-- Level 1 AgentCodeIn
		Insert into #sAgentSettleAtHKDList
			Select wAgentCodeIn, 'HKD' From mAgent
				Where wAgentLevel =1 And wType ='AGENT'
		--------
		-- CompanyCodeIn
		Insert into #sAgentSettleAtHKDList
			Select @sCompanyCodeIn, 'HKD'
		
		---------------------------	
		-- if oversea, need to find the Real Expense base on Settle CurrCode (no use now, all expense need not calculate using currency ratio)
		Update e Set wSettleCurrCode = v.wSettleCurrCode,
					 wExpShare = e.wExpShare,
					 wExpNonShare = e.wExpNonShare
					 --wExpShare = (CASE WHEN v.wSettleCurrCode is null THEN e.wExpShare
						--			   WHEN v.wSettleCurrCode = 'HKD' THEN round(e.wExpShare * isnull(e.wFxRateHKD,1) / isnull(@sFxRate_ForeignToHKD,1), 0)
						--			   WHEN v.wSettleCurrCode = 'RMB' THEN round(e.wExpShare * isnull(e.wFxRateRMB,1) / isnull(@sFxRate_ForeignToRMB,1), 0)
						--		  ELSE e.wExpShare END),
					 --wExpNonShare = (CASE WHEN v.wSettleCurrCode is null THEN e.wExpNonShare
						--			   WHEN v.wSettleCurrCode = 'HKD' THEN round(e.wExpNonShare * isnull(e.wFxRateHKD,1) / isnull(@sFxRate_ForeignToHKD,1), 0)
						--			   WHEN v.wSettleCurrCode = 'RMB' THEN round(e.wExpNonShare * isnull(e.wFxRateRMB,1) / isnull(@sFxRate_ForeignToRMB,1), 0)
						--		     ELSE e.wExpNonShare END)
			From #sExpList e
				inner join
					(Select v.wAgentCodeIn, v.wSettleCurrCode From eSettleItemSet v 
						Where v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth)
							  And v.wType = 'I' And v.wCompNo = @sDefaultMainCompNo And v.wRollTypeCode = 'C'
							  And wSettleCurrCode is not null) v
					on e.wAgentCodeIn = v.wagentCodeIn

		-- Import 澳門積分[for oversea], if oversea is Y, then Add Macau 共用 drink to list
		IF (@sIsOversea = 'Y' And @sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
			SET @sDeductRatio =(1/1.25);	
			--- (wCurrCode is HKD, and wFxRate is 1 - the original Tran Setting)
			Insert into #sBFDrinkList
					(wType, wBFDrinkRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle,
						wBFDRinkShareToCash, wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
						wBFDrinkShare_Org, wBFDrinkNonShare_Org)
				Select 'IMPORT_POINT', e.RowID, (CASE WHEN lc.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) as wCompNo, 
						e.wAgentCodeIn, e.wCurrCode, e.wFxRate, e.wExpirePeriod,
						round((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END) / @pGlobalPointFxRate * @sDeductRatio, 0,1) as wBFDrinkShare,	-- 8拆左之後
						round((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END) / @pGlobalPointFxRate * @sDeductRatio, 0,1) as wBFDrinkNonShare,	-- 8拆左之後 
						0 as wBFDrinkShareSettle, 0 as wBFDrinkNonShareSettle, 0 as wBFDRinkShareToCash, 0 as wBFDRinkNonShareToCash, lc.wDrinkGrp, 0 as wSettleRID, '' as wAllowToUse, 
						lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse, @pGlobalPointFxRate as wPointFxRate, @sDeductRatio as wDeductRatio, 
						((CASE WHEN lc.wDrinkGrp = 0 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkShare_Org,
						((CASE WHEN lc.wDrinkGrp = 1 THEN isnull(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) as wBFDrinkNonShare_Org
					From eBFTran e
						inner join mSettlePeriod m on m.wPeriodCodeIn=e.wPeriodCodeIn
						inner Join (Select * from mCompany Where wLocationGrp='mac01') lc on lc.wCompNo = e.wCompNo	
						inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
						Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp	
					Where lc.wDrinkGrp = 0
						And (m.wYear < @sYear Or (m.wYear = @sYear And m.wMonth<=@sMonth))
						And e.wActionType = '' And e.wItemGrp = 'DRINK' And e.wStatus = 'O'
						And e.wExpirePeriod >= @sYear+@sMonth
						And (@pAgentCodeIn = '' Or e.wAgentCodeIn=@pAgentCodeIn)
						And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))		
						And (lc.wDrinkGrp != 0 Or (lc.wDrinkGrp = 0 And e.wExpirePeriod <> @sYear+@sMonth))  -- 因為 current period expire 共用積分會扣現	
		END
--Select * from #sAgentSettleAtHKDList;
--Select * from #sBFDrinkList order by wGlobalUse;return;
	END

	---------------------------------------------------------------------------------
	-- Commission List Dtl of Normal Rolling
	Insert into #sCommListDtl
		Select r.wCompNo, ra.wLvlAgentCodeIn,  r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, @sLocationCurrCode as wCurrCodeLocal, 
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRate END),0)) as wFxRateCurrToLocal,
				max(isnull((CASE WHEN r.wCurr=@sLocationCurrCode THEN 1 ELSE cu.wFxRateDivide END),0)) as wFxRateDivideCurrToLocal,
				sum(r.wRolling), max(isnull(ra.wCommRate,0)), max(isnull(ra.wDrinkRate,0)),
				sum(r.wRolling) * isnull(max(ra.wCommRate),0) as wCommOrg,
				sum((CASE WHEN r.wDrinkGrp = 0 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkShareOrg,
				sum((CASE WHEN r.wDrinkGrp = 1 THEN (isnull(ra.wDrinkRate,0)) * r.wRolling ELSE 0 END)) as wDrinkNonShareOrg,				
				round((sum(r.wRolling) * isnull(max(ra.wCommRate),0)) / isnull(max(cu.wFxRateDivide),1),0) as wComm,
				round((sum((CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0)) 
						 * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkShare,
				round((sum((CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling ELSE 0 END)) * isnull(max(ra.wDrinkRate),0))
						 * isnull(max(cu.wFxRate),1) / isnull(max(cu.wFxRateDivide),1),0) as wDrinkNonShare,				 			
				r.wDrinkGrp, 'N' as wIsBonus, '' as wType, '' as wCondition, '' as wRollTranNo,
				null as wSettleCurrCode, null as wFxRateCurrToHKD, null as wFxRateDivideCurrToHKD
			From #sRollList r
				inner Join #sRateList ra on r.wCompNo=ra.wCompNo And r.wRollTypeCode=ra.wRollTypeCode And r.wAgentCodeIn=ra.wAgentCodeIn And isnull(ra.wType,'')=''
				Left Join #sCurrList cu on cu.wTableType = r.wTableType And cu.wCurr = r.wCurr And cu.wToCurr = @sLocationCurrCode
			--Where ra.wAgentCodeIn is not null
			Group by r.wCompNo, ra.wLvlAgentCodeIn, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wDrinkGrp

	-- Update HKD Settle's FxRate
	Update cd Set wSettleCurrCode='HKD', wFxRateCurrToHKD=isnull(cu.wFxRate, 1), wFxRateDivideCurrToHKD=isnull(cu.wFxRateDivide, 1)
		From #sCommListDtl cd
			Inner Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = cd.wAgentCodeIn
			Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'

	-- Check if any Currcode fxrate Missing
	SET @sMissCurrFxRate = isnull((Select top 1 wCurr from #sCommListDtl Where wFxRateCurrToLocal=0 or wFxRateDivideCurrToLocal=0), '')
	IF @sMissCurrFxRate != '' BEGIN
		set @pRtnCode = 1
		set @pErrMessage = 'Missing Exchange Rate of Currency ' + @sMissCurrFxRate
		--RAISERROR (@pErrMessage, 11, 1)
		GOTO SPReturn;
	END

--select 1,* from #sCommListDtl order by wAgentCodeIn; return;
-- select c.wDnAgentCodeIn, m.wAgentCode, m.wCName  from @CommListDtl c Left Join mAgent m on m.wAgentCodeIn=c.wDnAgentCodeIn
--		Where c.wAgentCodeIn is null Group by c.wDnAgentCodeIn, m.wAgentCode, m.wCName
-- return;
/********************/

	-- Commission List
	Insert into #sCommList
		Select r.wCompNo, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wCurrCodeLocal, 
				r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal,
				sum((CASE WHEN r.wBonusType != 'BONUS' THEN r.wRolling ELSE 0 END)) as wRolling,
				sum(r.wCommOrg) as wCommOrg,
				sum(r.wDrinkShareOrg) as wDrinkShareOrg,
				sum(r.wDrinkNonShareOrg) as wDrinkNonShareOrg,
				round(sum(r.wComm),0) as wComm,
				round(sum(r.wDrinkShare),0) as wDrinkShare,
				round(sum(r.wDrinkNonShare),0) as wDrinkNonShare,
				0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 
				0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
				0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
				0 as wDrinkToCash, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
				r.wDrinkGrp, '' as wAllowToUse, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD, 
				null as wDeductPriority
			From #sCommListDtl r
			Where r.wAgentCodeIn is not null
			Group by r.wCompNo, r.wDrinkGrp, r.wAgentCodeIn, r.wRollTypeCode, r.wTableType, r.wCurr, r.wCurrCodeLocal, 
					 r.wFxRateCurrToLocal, r.wFxRateDivideCurrToLocal, r.wSettleCurrCode, r.wFxRateCurrToHKD, r.wFxRateDivideCurrToHKD
	
--Select * from #sCommListDtl;
--Select * from #sCommList;return;	
--select * from #sCommList where wDrinkShare <0 or wDrinkNonShare<0 order by wAgentCodeIn
/********************/

	---------------------------------------------------------------------------------
	-- Add Record which have (BF Drink, Exp) but no Rolling
	Insert into #sCommList
		Select b.wCompNo, b.wAgentCodeIn , 'C' as wRollTypeCode, '' as wTableType, @sLocationCurrCode as wCurrCode, 
			@sLocationCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal, 
			0 as wRolling, 0 as wCommOrg, 0 as wDrinkShareOrg, 0 as wDrinkNonShareOrg,
			0 as wComm, 0 as wDrinkShare, 0 as wDrinkNonShare,
			0 as wCommExpSettle, 0 as wCommBFExpSettle, 0 as wCommPenaltySettle, 
			0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
			0 as wDrinkShare_NegativeRemain, 0 as wDrinkNonShare_NegativeRemain,
			0 as wDrinkShare_NegativeRemain_Final, 0 as wDrinkNonShare_NegativeRemain_Final,
			0 as wDrinkToCash, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod,    			
			0 as wDrinkGrp, '' as wAllowToUse, 
			(CASE WHEN s.wAgentCodeIn is not null THEN 'HKD' ELSE null END) as wSettleCurrCode,
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRate ELSE null END) as wFxRateCurrToHKD, 
			(CASE WHEN s.wAgentCodeIn is not null THEN cu.wFxRateDivide ELSE null END) as wFxRateDivideCurrToHKD,
			null as wDeductPriority
		From 
			(Select distinct wCompNo, wAgentCodeIn From #sBFDrinkList
				union all
				Select distinct wCompNo, wAgentCodeIn From #sExpList) as b
			Left Join #sAgentSettleAtHKDList s on s.wAgentCodeIn = b.wAgentCodeIn
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
			Left Join #sCommList r on r.wAgentCodeIn=b.wAgentCodeIn
		Where r.wAgentCodeIn is null
--Select * from #sCommList;return;

	--------------------------------------------------------------------------------------
	/***************************************************
	step 01  -> 積分表- Get All Points (贈送積分, Free Expense, 前累積分, 當月積分, Import 澳門積分[for oversea])
				** 扣積分Priority: 贈送積分> Free Expense> 前累積分> 當月積分> Import 澳門積分
				** 扣消費Priority: 前欠消費> 前欠卡消費> 本月消費> 本月卡消費
				** 贈送積分在海外1對1扣, Import 澳門積分在海外8拆使用
	****************************************************/
	-- Get 贈送積分
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio)
		Select 1 as wPriority, 'BONUS_POINT', null as wRecordRID, bp.wCompNo as wCompNo, 
				bp.wAgentCodeIn, lc.wCurrCode as wCurrCode, 1 as wFxRate, @sYear+@sMonth as wExpirePeriod,
				Sum(bp.wPoints) as wDrinkGlobal_Org, 0 as wDrinkShare_Org, 0 as wDrinkNonShare_Org,
				(Sum(bp.wPoints)/ (CASE WHEN @pLocationGrp != 'mac01' THEN @pGlobalPointFxRate ELSE 1 END)) as wDrinkGlobal, 
				0 as wDrinkShare, 0 as wDrinkNonShare,
				0 as wDrinkGlobalSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, null as wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, lc.wCurrCode as wDrinkCurr, 1 as wGlobalUse, 
				(CASE WHEN @pLocationGrp != 'mac01' THEN @pGlobalPointFxRate ELSE 1 END) as wPointFxRate, 1 as wDeductRatio
			From eBonusPoints bp
				inner Join (Select * from mCompany Where wLocationGrp='mac01') lc on lc.wCompNo = bp.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = bp.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
			WHERE  bp.wYearMth >= @sYear+@sMonth
				And (@pAgentCodeIn = '' Or bp.wAgentCodeIn=@pAgentCodeIn)
				And ((@sInclude=0 And g.wLineGrp is null) or (@sInclude=1 And g.wLineGrp is not null))
			Group by bp.wAgentCodeIn, lc.wCurrCode, bp.wCompNo

	-- Get Free Expense (Get from #sExpList)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio)
		Select 2 as wPriority, 'FREE_POINT', null as wRecordRID, e.wCompNo as wCompNo, 
				e.wAgentCodeIn, lc.wCurr as wCurrCode, isnull(wFxRateHKD, 1) as wFxRate, null as wExpirePeriod,
				0 as wDrinkGlobal_Org, wExpShare_Org * -1 as wDrinkShare_Org, wExpNonShare_Org * -1 as wDrinkNonShare_Org,
				0 as wDrinkGlobal, wExpShare * -1 as wDrinkShare, wExpNonShare * -1 as wDrinkNonShare,
				0 as wDrinkGlobalSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, lc.wDrinkGrp as wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, lc.wCurr as wDrinkCurr, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio
			From #sExpList e
				inner Join #sLocCompList lc on lc.wCompNo = e.wCompNo
				inner Join mAgent a on a.wAgentCodeIn = e.wAgentCodeIn
				Left Join #sLineGrpLst g on g.wLineGrp = a.wLineGrp
			WHERE e.wFreeExp = 'Y'

	-- 前累積分 And Import 澳門積分[for oversea], if oversea is Y, then Add Macau 共用 drink to list (Get From #sBFDrinkList)
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio)
		Select (CASE WHEN wType = 'BF_POINT' THEN 3 ELSE 5 END) as wPriority,
				wType, b.wRID, b.wCompNo as wCompNo, b.wAgentCodeIn, b.wCurrCode, b.wFxRate, b.wExpirePeriod, 
				0 AS wDrinkGlobal_Org, b.wBFDrinkShare_Org as wDrinkShare_Org, b.wBFDrinkNonShare_Org as wDrinkNonShare_Org,
				0 as wDrinkGlobal, b.wBFDrinkShare as wDrinkShare, b.wBFDrinkNonShare as wDrinkNonShare, 
				0 as wDrinkGlobalSettle, 0 as wDrinkShareSettle, 0 as wDrinkNonShareSettle, 
				0 as wDrinkShareToCash, 0 as wDrinkNonShareToCash, b.wDrinkGrp, 0 as wSettleRID, 
				'' as wAllowToUse, b.wDrinkCurr as wDrinkCurr, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio
			From #sBFDrinkList b

	-- 當月積分
	Insert into #sPointSummaryList
			(wPriority, wType, wRecordRID, wCompNo, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wDrinkGlobal_Org, wDrinkShare_Org, wDrinkNonShare_Org,			
			 wDrinkGlobal, wDrinkShare, wDrinkNonShare, wDrinkGlobalSettle, wDrinkShareSettle, wDrinkNonShareSettle, 
			 wDrinkShareToCash, wDrinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio)
		SELECT 4 as wPriority, 'CURRENT_POINT', b.wRID, b.wCompNo, b.wAgentCodeIn, b.wCurrCodeLocal, b.wFxRateCurrToHKD, 
				(CASE WHEN b.wDrinkGrp = 0 THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod,
				0 as wDrinkGlobal_Org, b.wDrinkShareOrg as wDrinkShare_Org, b.wDrinkNonShareOrg as wDrinkNonShare_Org,
				0 as wDrinkGlobal, b.wDrinkShare, b.wDrinkNonShare, 0 as wDrinkGlobalSettle, b.wDrinkShareSettle, b.wDrinkNonShareSettle,
				(CASE WHEN b.wDrinkGrp = 0 THEN wDrinkToCash ELSE 0 END) as wDrinkShareToCash,
				(CASE WHEN b.wDrinkGrp = 1 THEN wDrinkToCash ELSE 0 END) as wDrinkNonShareToCash,
				b.wDrinkGrp, null as wSettleRID, b.wAllowToUse, b.wCurrCodeLocal, 0 as wGlobalUse, 1 as wPointFxRate, 1 as wDeductRatio
			From #sCommList b			
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0,1)>0

--Select * from #sPointSummaryList; return;
/********************/	

	--------------------------------------------------------------------------------------
	/***************************************************
	step 02  -> Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
			    Update 'Allow to Use' base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) For Card Expense
	****************************************************/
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
		Select s.wCompNo, '', wDrinkPeriod, 'O' 
			From eSettleItemSet s
				inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			Where s.wRollTypeCode ='C' And s.wType='D'
				And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
				And wLineGrp=@pLineGrp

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

	--------------------------------------------------------------------------------------	
	/***************************************************
	Step 03 -> negative Card Expense Clear positive card Expense 
			   (no need to round point)
	****************************************************/
	-- Process negative Card Expense Clear positive card Expense
	Declare @sGExpRid bigint, @sGExpCompNo int, @sGExpAgentCodeIn varchar(14), @sGExpShare NUMERIC(18,4), @sGExpNonShare NUMERIC(18,4)
	Declare @sExpRid bigint, @sExpCompNo int, @sExpAgentCodeIn varchar(14), @sExpShare NUMERIC(18,4)
	Declare @sExpNonShare NUMERIC(18,4), @sExpDrinkGrp int
	Declare @sGExpShareRemain NUMERIC(18,4), @sGExpNonShareRemain NUMERIC(18,4), @sGExpDrinkGrp int
	---
	DECLARE gexp_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And wExpGroup = 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)		
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wExpShare - b.wExpShareSettle), 
				(b.wExpNonShare - b.wExpNonShareSettle), b.wDrinkGrp 
			From #sExpList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp
			Where b.wFreeExp='N' And wExpGroup = 'UO' And (b.wExpShare+ b.wExpNonShare- b.wExpShareSettle- b.wExpNonShareSettle)<0
	OPEN gexp_cursor;
	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sGExpShareRemain = @sGExpShare * -1;
		Set @sGExpNonShareRemain = @sGExpNonShare * -1;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpList e
				Where wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp And wFreeExp='N' And wExpGroup = 'UO'
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;
			IF (@sGExpShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpShareRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpShareRemain END);	
				Update #sExpList Set wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;					
				Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sDrinkNormalDeduct * -1) Where wRID = @sGExpRid;
				--select 1, @sDrinkNormalDeduct, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
				SET @sGExpShareRemain = @sGExpShareRemain - @sDrinkNormalDeduct;
			END
			---
			IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpNonShareRemain END);
				Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + (@sDrinkNormalDeduct * -1) Where wRID = @sGExpRid;
				--Select 2, @sDrinkNormalDeduct, @sGExpCompNo
				SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sDrinkNormalDeduct;
			END
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	END;
	CLOSE gexp_cursor;
	DEALLOCATE gexp_cursor;
--Select * from #sExpList where wFreeExp='N' And wExpGroup = 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0) Order by wAgentCodeIn; goto SPReturn;
/********************/

	--------------------------------------------------------------------------------------
	/***************************************************
	Step 04 -> free expense (same as Drink) - normal expense (if free expense remain, then change to drink)
			   (no need to round point)
	****************************************************/
	-- Process Free Expense (送Expense)	(Settle use negative value)
	-- use negative deduct ExpGroup='' (deduct 飛房)
	---
	DECLARE gexp_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And wExpGroup != 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)		
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp 
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn And e.wDrinkGrp = b.wDrinkGrp
			Where b.wType = 'FREE_POINT' And (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle) > 0
	OPEN gexp_cursor;
	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sGExpShareRemain = @sGExpShare;
		Set @sGExpNonShareRemain = @sGExpNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle), e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sGExpAgentCodeIn And wDrinkGrp = @sGExpDrinkGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0 
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) BREAK;
			IF (@sGExpShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpShareRemain >= @sExpShare) THEN @sExpShare ELSE @sGExpShareRemain END);
				Update #sExpList Set wExpShareSettle = wExpShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;					
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sGExpRid;
				--select 1, @sDrinkNormalDeduct, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
				SET @sGExpShareRemain = @sGExpShareRemain - @sDrinkNormalDeduct;
			END
			---
			IF (@sGExpNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sGExpNonShareRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sGExpNonShareRemain END);
				Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sGExpRid;
				--Select 2, @sDrinkNormalDeduct, @sGExpCompNo
				SET @sGExpNonShareRemain = @sGExpNonShareRemain - @sDrinkNormalDeduct;
			END		
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp
	END;
	CLOSE gexp_cursor;
	DEALLOCATE gexp_cursor;
--Select * from #sExpList Where wFreeExp='N' And wExpGroup != 'UO' And (wExpShareSettle<>0 or wExpNonShareSettle<>0)  Order by wAgentCodeIn;
--Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 ; goto SPReturn;
/********************/

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05  -> Update DeductPriority of Negative Drink base on compare of 積分表 [exclude 贈送積分] - Current Negative Drink
			 -> 贈送積分 - Current Negative Drink (base on wDeductPriority)
			 -> 積分表 [exclude 贈送積分] - Current Negative Drink (can use all type of points)
				* Free Expense, 前累積分, 當月積分, Import 澳門積分 
				(no need to round point)
	****************************************************/
	-- Process BF Drink Deduct (deduct 飛房first)
	Declare @sBfDrinkRid bigint, @sBfDrinkCompNo int, @sBfDrinkAgentCodeIn varchar(14), @sBfDrinkGlobal NUMERIC(18,4), @sBfDrinkShare NUMERIC(18,4), @sBfDrinkNonShare NUMERIC(18,4)
	Declare @sBfDrinkGlobalRemain NUMERIC(18,4), @sBfDrinkShareRemain NUMERIC(18,4), @sBFDrinkNonShareRemain NUMERIC(18,4), @sBfDrinkGrp int	

	-----------------------------------------------------------------
	-- Update DeductPriority of Negative Drink base on Compare List of 積分表 [exclude 贈送積分] - Current Negative Drink
	-- and find which negative drink remains more, Then bonus point will deduct that type of drink first	
	;With cteCompare as (
		Select e.wAgentCodeIn, (isnull(e.wExpShare,0) - isnull(p.wDrinkShare,0)) as wOSShare, (isnull(e.wExpNonShare,0) - isnull(p.wDrinkNonShare,0)) as wOSNonShare
			From 
				(Select b.wAgentCodeIn, sum(b.wDrinkShare- b.wDrinkShareSettle)* -1 as wExpShare, 
						sum(b.wDrinkNonShare - b.wDrinkNonShareSettle)* -1 as wExpNonShare
				 From #sCommList b
				 Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
				 Group by wAgentCodeIn) e
			inner join
				(Select wAgentCodeIn, Sum(wDrinkShare- wDrinkShareSettle) as wDrinkShare, 
						Sum(wDrinkNonShare- wDrinkNonShareSettle) as wDrinkNonShare	
				 From #sPointSummaryList
				 Where wType In ('FREE_POINT', 'BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT')
					   --And wAgentCodeIn In (Select wAgentCodeIn From #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0)
				 Group by wAgentCodeIn) p on p.wAgentCodeIn=e.wAgentCodeIn
	)
	Update b set wDeductPriority=(CASE WHEN b.wDrinkGrp = f.wPriorityDrinkGrp THEN 0 ELSE 1 END)
		From #sCommList b
			Left Join
			(Select *, (CASE WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)<0 THEN 
								(CASE WHEN isnull(wOSShare,0) >= isnull(wOSNonShare,0) THEN 0 ELSE 1 END)	-- if share <0 and non-share <0 and share > non-share [-10 >-20], then share drink first
							WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)>=0 THEN 0					-- if share <0 and non-share >=0, then share drink first
							WHEN isnull(wOSShare,0)>=0 And isnull(wOSNonShare,0)<0 THEN 1					-- if share >=0 and non-share <0, then Non-share drink first	
							ELSE 0 END) as wPriorityDrinkGrp   												-- else share drink first	
				From cteCompare) as f on f.wAgentCodeIn = b.wAgentCodeIn		
		Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0

	-----------------------------------------------------------------
	-- 贈送積分 - Current Negative Drink (base on wDeductPriority)
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn
			From #sCommList b
			Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
			Group by wAgentCodeIn
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkGlobal - b.wDrinkGlobalSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn
			Where wType = 'BONUS_POINT'
					And (b.wDrinkGlobal - b.wDrinkGlobalSettle) >0
			Order by b.wPriority, b.wExpirePeriod
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkGlobalRemain = @sBfDrinkGlobal;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp 
				From #sCommList e
				Where e.wAgentCodeIn = @sBfDrinkAgentCodeIn
					  And (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle)< 0
				Order by wDeductPriority
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			IF (@sBfDrinkGlobalRemain= 0) BREAK;	
			IF (@sBfDrinkGlobalRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBfDrinkGlobalRemain >= @sExpShare) THEN @sExpShare ELSE @sBfDrinkGlobalRemain END);
				Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sDrinkGlobalDeduct * -1) Where wRID = @sExpRid;					
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
				SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			---
			ELSE IF (@sBfDrinkGlobalRemain > 0 And @sExpNonShare > 0) 
			BEGIN				
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBfDrinkGlobalRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sBfDrinkGlobalRemain END);
				Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkGlobalDeduct * -1) Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
				SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;	
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;
/*
Select * from #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare,0)< 0;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wagentcodein ; goto SPReturn;			
*/

	-----------------------------------------------------------------
	-- 積分表 [exclude 贈送積分] - Current Negative Drink (can use all type of points)
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp
			From #sCommList b
			Where (b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle)< 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkGlobal - b.wDrinkGlobalSettle), (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp 
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where wType != 'BONUS_POINT'
					And (b.wDrinkGlobal + b.wDrinkShare + b.wDrinkNonShare - b.wDrinkGlobalSettle - b.wDrinkShareSettle - b.wDrinkNonShareSettle) >0
			Order by b.wDrinkGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkGlobalRemain = @sBfDrinkGlobal;
		Set @sBfDrinkShareRemain = @sBFDrinkShare;
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1, e.wDrinkGrp 
				From #sCommList e
				Where e.wAgentCodeIn = @sBfDrinkAgentCodeIn And e.wDrinkGrp = @sBfDrinkGrp
					  And (e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle) < 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			IF (@sBfDrinkGlobalRemain + @sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF ((@sBFDrinkShareRemain > 0 or @sBfDrinkGlobalRemain > 0) And @sExpShare > 0)
			BEGIN
				-- Only one Drink exist of each process (Share, NonShare or Global)
				-- (if Expense 50, Drink Share 100, Drink Global 0) --> @sDrinkNormalDeduct=50 , @sDrinkGlobalDeduct=0
				-- (if Expense 120, Drink Share 100, Drink Global 0) --> @sDrinkNormalDeduct=100 , @sDrinkGlobalDeduct=0
				-- (if Expense 50, Drink Share 0, Drink Global 100) --> @sDrinkNormalDeduct=0 , @sDrinkGlobalDeduct=50
				-- (if Expense 120, Drink Share 0, Drink Global 100) --> @sDrinkNormalDeduct=0 , @sDrinkGlobalDeduct=100
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBfDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sExpShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBfDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sExpShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sBfDrinkGlobalRemain END) END);
				---
				Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + ((@sDrinkNormalDeduct + @sDrinkGlobalDeduct) * -1) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sBfDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
				SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - @sDrinkNormalDeduct;
				SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;	
			END
			---
			ELSE IF ((@sBFDrinkNonShareRemain > 0 or @sBfDrinkGlobalRemain > 0) And @sExpNonShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBfDrinkGlobalRemain >= @sExpNonShare)
												THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sExpNonShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sBFDrinkNonShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBfDrinkGlobalRemain >= @sExpNonShare) 
												THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sExpNonShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sBfDrinkGlobalRemain END) END);
				---
				Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + ((@sDrinkNormalDeduct + @sDrinkGlobalDeduct) * -1) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sBfDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
				SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sDrinkNormalDeduct;
				SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;	
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;
/*
	Select * from #sCommList b Where round(b.wDrinkShare+ b.wDrinkNonShare,0)< 0;	
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wAgentCodeIn; goto SPReturn;
*/	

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
		Select e.wAgentCodeIn, (isnull(e.wExpShare,0) - isnull(p.wDrinkShare,0)) as wOSShare, (isnull(e.wExpNonShare,0) - isnull(p.wDrinkNonShare,0)) as wOSNonShare
			From 
				(Select wAgentCodeIn, sum(wBFExp- wBFExpSettle) as wExpShare, 0 as wExpNonShare
				 From #sBFExp
				 Where (wBFExp - wBFExpSettle) > 0 And wExpGroup != 'UO'
				 Group by wAgentCodeIn) e
			inner join
				(Select wAgentCodeIn, Sum(wDrinkShare- wDrinkShareSettle) as wDrinkShare, Sum(wDrinkNonShare- wDrinkNonShareSettle) as wDrinkNonShare	
				 From #sPointSummaryList
				 Where wType In ('FREE_POINT', 'BF_POINT', 'CURRENT_POINT', 'IMPORT_POINT')
				 Group by wAgentCodeIn) p on p.wAgentCodeIn=e.wAgentCodeIn
	)
	Update b set wDeductPriority=(CASE WHEN isnull(f.wOSShare,0)<=0 And isnull(f.wOSNonShare,0)<=0 THEN wDrinkGrp			-- eg. <-10 and < -20
									   WHEN	isnull(f.wOSShare,0)> isnull(f.wOSNonShare,0) THEN 0							-- eg. 10 > -20 or 10 > 3
									   WHEN	isnull(f.wOSNonShare,0)> isnull(f.wOSShare,0) THEN 0							-- eg. 10 > -20 or 10 > 3
								  ELSE b.wDrinkGrp END)
		From #sBFExp b
			Left Join
			(Select *, (CASE WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)<0 THEN 
								(CASE WHEN isnull(wOSShare,0) >= isnull(wOSNonShare,0) THEN 0 ELSE 1 END)	-- if share <0 and non-share <0 and share > non-share [-10 >-20], then share drink first
							WHEN isnull(wOSShare,0)<0 And isnull(wOSNonShare,0)>=0 THEN 0					-- if share <0 and non-share >=0, then share drink first
							WHEN isnull(wOSShare,0)>=0 And isnull(wOSNonShare,0)<0 THEN 1					-- if share >=0 and non-share <0, then Non-share drink first	
							ELSE 0 END) as wPriorityDrinkGrp   												-- else share drink first	
				From cteCompare) as f on f.wAgentCodeIn = b.wAgentCodeIn			
		Where (wBFExp - wBFExpSettle) > 0 And wExpGroup != 'UO'

	---------------------------------------------------------------------------------
	-- 贈送積分 - BF expense (base on wDeductPriority)
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, 0 as wDrinkGrp
				From #sBFExp e
				Where (wBFExp - wBFExpSettle) > 0 And wExpGroup != 'UO'
			Group by wAgentCodeIn
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkGlobal - b.wDrinkGlobalSettle)
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn
			Where wType = 'BONUS_POINT'
					And (b.wDrinkGlobal - b.wDrinkGlobalSettle) >0
			Order by b.wPriority, b.wExpirePeriod
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkGlobalRemain = @sBfDrinkGlobal;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wBFExp - wBFExpSettle), 0 as wExpNonShare, 0 as wDrinkGrp
				From #sBFExp e
				Where wAgentCodeIn = @sBfDrinkAgentCodeIn 
						And (wBFExp - wBFExpSettle) > 0 And wExpGroup != 'UO'
				Order by wDeductPriority
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			IF (@sBfDrinkGlobalRemain= 0) BREAK;	
			IF (@sBfDrinkGlobalRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBfDrinkGlobalRemain >= @sExpShare) THEN @sExpShare ELSE @sBfDrinkGlobalRemain END);
				Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sDrinkGlobalDeduct Where wRID = @sExpRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
				SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;
			END
			---
			--ELSE IF (@sBfDrinkGlobalRemain > 0 And @sExpNonShare > 0) 
			--BEGIN			
			--	SET @sDrinkGlobalDeduct = (CASE WHEN (@sBfDrinkGlobalRemain >= @sExpNonShare) THEN @sExpNonShare ELSE @sBfDrinkGlobalRemain END);
			--	Update #sBFExp Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkGlobalDeduct Where wRID = @sExpRid;
			--	Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
			--	SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;
			--END
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;
/*
Select * from #sBFExp b Where wBFExp >0 And wBFExpSettle <>0;
Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;			
*/

	---------------------------------------------------------------------------------
	-- 積分表 [exclude 贈送積分] - BF expense (DrinkGroup must be zero)
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, 0 as wDrinkGrp
				From #sBFExp e
				Where (wBFExp - wBFExpSettle) > 0 And wExpGroup != 'UO'
			Group by wAgentCodeIn
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkGlobal - b.wDrinkGlobalSettle), (b.wDrinkShare - b.wDrinkShareSettle), 
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp 
			From #sPointSummaryList b 
				inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where wType != 'BONUS_POINT'
					And (b.wDrinkGlobal + b.wDrinkShare + b.wDrinkNonShare - b.wDrinkGlobalSettle - b.wDrinkShareSettle - b.wDrinkNonShareSettle) >0
			Order by b.wDrinkGrp, b.wPriority, b.wAgentCodeIn, b.wExpirePeriod
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkGlobalRemain = @sBfDrinkGlobal;
		Set @sBfDrinkShareRemain = @sBFDrinkShare;
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wBFExp - wBFExpSettle), 0 as wExpNonShare, 0 as wDrinkGrp
				From #sBFExp e
				Where wAgentCodeIn = @sBfDrinkAgentCodeIn 
					And (wBFExp - wBFExpSettle) > 0 And wExpGroup != 'UO'
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			IF (@sBfDrinkGlobalRemain + @sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF ((@sBFDrinkShareRemain > 0 or @sBfDrinkGlobalRemain > 0) And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBfDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sExpShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkShareRemain + @sBfDrinkGlobalRemain >= @sExpShare) 
												THEN (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sExpShare END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sBFDrinkShareRemain > 0) THEN 0 ELSE @sBfDrinkGlobalRemain END) END);
				---
				Update #sBFExp Set wBFExpSettle = wBFExpSettle + ((@sDrinkNormalDeduct + @sDrinkGlobalDeduct) * -1) Where wRID = @sExpRid;				
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sBfDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
				SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - @sDrinkNormalDeduct;
				SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;	
			END	
			---
			--ELSE IF ((@sBFDrinkNonShareRemain > 0 or @sBfDrinkGlobalRemain > 0) And @sExpNonShare > 0) 
			--BEGIN
			--	SET @sDrinkNormalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBfDrinkGlobalRemain >= @sExpNonShare)
			--									THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sExpNonShare ELSE 0 END) --- use Drink Share Deduct
			--									ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN @sBFDrinkNonShareRemain ELSE 0 END) END);
			--	SET @sDrinkGlobalDeduct = (CASE WHEN (@sBFDrinkNonShareRemain + @sBfDrinkGlobalRemain >= @sExpNonShare) 
			--									THEN (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sExpNonShare END) --- use Drink Global Deduct
			--									ELSE (CASE WHEN (@sBFDrinkNonShareRemain > 0) THEN 0 ELSE @sBfDrinkGlobalRemain END) END);
			--	---
			--	Update #sBFExp Set w = w + ((@sDrinkNormalDeduct + @sDrinkGlobalDeduct) * -1) Where wRID = @sExpRid;				
			--	Update #sPointSummaryList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNormalDeduct Where wRID = @sBfDrinkRid;
			--	Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sBfDrinkRid;
			--	SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sDrinkNormalDeduct;
			--	SET @sBfDrinkGlobalRemain = @sBfDrinkGlobalRemain - @sDrinkGlobalDeduct;
			--END
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkGlobal, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;
/*
	Select * from #sBFExp b Where wBFExp >0 And wBFExpSettle <>0;
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 order by wAgentCodeIn ; goto SPReturn;	
*/	

	--------------------------------------------------------------------------------------
	/***************************************************
	step 05B -> Create DrinkCompare List base on Card Expense Compare Rule (must have share drink or BFCardExp)
			 -> 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List)
			 (need to round point)
	****************************************************/
	Declare @sDrinkRid bigint, @sDrinkCompNo int, @sDrinkAgentCodeIn varchar(14), @sDrinkGlobal NUMERIC(18,4), @sDrinkShare NUMERIC(18,4), @sDrinkNonShare NUMERIC(18,4)
	Declare @sDrinkShareRemain NUMERIC(18,4), @sDrinkNonShareRemain NUMERIC(18,4), @sDrinkGrp int
	-----------------------------------------------------------------
	-- Create DrinkCompare List base on Card Expense Compare Rule (must have drink or BFCardExp)
	;With ctePoint as (
		Select wAgentCodeIn, SUM(wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) as wOutstandDrink
			From #sPointSummaryList
			Where (wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) >0 
					And wAllowToUse='Y'
			Group by wAgentCodeIn
	)
	, cteBFCardExp as (
		Select wAgentCodeIn, SUM(wBFExp-wBFExpSettle) as wBFCardExp 
			From #sBFExp
			Where wExpGroup = 'UO' And (wBFExp-wBFExpSettle) >0
			Group by wAgentCodeIn
	)
	Insert into #sDrinkCompareList 
			(wAgentCodeIn, wTotDrink, wCardExp, wDrinkConvert, wCardExpConvert, wConvertDiff, wIsCardExpRule, wDrinkDeduct, wCardExpDeduct)
		Select c.wAgentCodeIn, isnull(p.wOutstandDrink,0) as wTotDrink, isnull(e.wBFCardExp,0) as wCardExp,
				---
				round((isnull(p.wOutstandDrink,0) *
						(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wBFCardExp ,0) THEN 1 ELSE @sConvertRatio END)),0,1) as wDrinkConvert,
				---
				round((isnull(wBFCardExp ,0)/
						(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wBFCardExp ,0) THEN @sConvertRatio ELSE 1 END)),0,1) as wCardExpConvert, 
				---
				0 as wConvertDiff, 
				(CASE WHEN isnull(p.wOutstandDrink,0)>=isnull(wBFCardExp ,0) THEN 'Y' ELSE 'N' END) as wIsCardExpRule,
				0 as wDrinkDeduct, 0 as wCardExpDeduct
			From
				(Select wAgentCodeIn From #sCommList c Group by wAgentCodeIn) as c  -- use CommList join other tran because it include all agent (have rolling and no rolling)
				Left join ctePoint p on p.wAgentCodeIn=c.wAgentCodeIn
				Left join cteBFCardExp e on e.wAgentCodeIn=c.wAgentCodeIn
			Where p.wAgentCodeIn is not null And e.wAgentCodeIn is not null

	-- Use Converted Drink - Converted Card Exp, if is Card Exp Rule='Y' (card expense 乘大1.25) and (drink - Card) <0, then revert to rule (drink * 0.8)
	Update #sDrinkCompareList Set wConvertDiff= wDrinkConvert-wCardExpConvert;
	Update #sDrinkCompareList Set wDrinkConvert= round(wTotDrink * @sConvertRatio,2) ,
			wCardExpConvert=wCardExp, wConvertDiff=round((wTotDrink * @sConvertRatio)-wCardExp,2),
			wIsCardExpRule=''
		Where wIsCardExpRule='Y' And wConvertDiff<0
	Update #sDrinkCompareList Set wDrinkDeduct=wTotDrink - wConvertDiff, wCardExpDeduct=wCardExp
		Where wConvertDiff >= 0 
	Update #sDrinkCompareList Set wDrinkDeduct=wTotDrink, wCardExpDeduct=wCardExp+wConvertDiff
		Where wConvertDiff < 0 
/*		
	select * from #sDrinkCompareList; goto SPReturn;
*/

	---------------------------------------------------------------------------------
	-- 積分表(共用)- BF Card expense (Apply Point or Expense deduct base on Deduct List, use Share Drink Only)	
	Declare @sSpAgentCodeIn varchar(14), @sSpDrinkDeduct NUMERIC(18,4), @sSpCardExpDeduct NUMERIC(18,4), @sSpDrinkGrp int
	Declare @sSpDrinkDeductRemain NUMERIC(18,4), @sSpCardExpDeductRemain NUMERIC(18,4)
	----------------------------------------------------------------
	DECLARE sep_cursor CURSOR FOR
		SELECT b.wAgentCodeIn, b.wDrinkDeduct, b.wCardExpDeduct, 0 as wDrinkGrp
			From #sDrinkCompareList b
			Where wDrinkDeduct >0 or wCardExp > 0	
	OPEN sep_cursor;
	FETCH NEXT FROM sep_cursor INTO @sSpAgentCodeIn, @sSpDrinkDeduct, @sSpCardExpDeduct, @sSpDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sSpDrinkDeductRemain = @sSpDrinkDeduct;
		Set @sSpCardExpDeductRemain = @sSpCardExpDeduct;
-- Select @sSpDrinkDeductRemain,	@sSpCardExpDeductRemain
		----------------------------------------------------
		----- Deduct Point base on DrinkCompareList
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wDrinkGlobal - wDrinkGlobalSettle), (wDrinkShare - wDrinkShareSettle), wDrinkGrp
				From #sPointSummaryList b
				Where wAgentCodeIn = @sSpAgentCodeIn And (wDrinkGlobal + wDrinkShare - wDrinkGlobalSettle- wDrinkShareSettle) >0 And wAllowToUse ='Y'
				Order by b.wPriority 
		OPEN dk_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkGlobal, @sDrinkShare, @sDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
Select @sSpDrinkDeductRemain
			IF (@sSpDrinkDeductRemain = 0) BREAK;
			IF (@sSpDrinkDeductRemain > 0 And (@sDrinkGlobal >0 Or  @sDrinkShare >0))
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sSpDrinkDeductRemain >= @sDrinkGlobal + @sDrinkShare) 
												THEN (CASE WHEN (@sDrinkShare > 0) THEN @sDrinkShare ELSE 0 END) --- use Drink Share Deduct
												ELSE (CASE WHEN (@sDrinkShare > 0) THEN @sBFDrinkShareRemain ELSE 0 END) END);
				SET @sDrinkGlobalDeduct = (CASE WHEN (@sSpDrinkDeductRemain >= @sDrinkGlobal + @sDrinkShare) 
												THEN (CASE WHEN (@sDrinkShare > 0) THEN 0 ELSE @sDrinkGlobal END) --- use Drink Global Deduct
												ELSE (CASE WHEN (@sDrinkShare > 0) THEN 0 ELSE @sBfDrinkGlobalRemain END) END);
				---		
				Update #sPointSummaryList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkNormalDeduct Where wRID = @sDrinkRid;
				Update #sPointSummaryList Set wDrinkGlobalSettle = wDrinkGlobalSettle + @sDrinkGlobalDeduct Where wRID = @sDrinkRid;
				SET @sSpDrinkDeductRemain = @sSpDrinkDeductRemain - @sDrinkNormalDeduct - @sDrinkGlobalDeduct;
			END						
			------
			FETCH NEXT FROM gexp_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkGlobal, @sDrinkShare, @sDrinkGrp
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		
		----------------------------------------------------
		----- Deduct Expense base on wCardExpDeduct of #sDrinkCompareList	
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, wCompNo, wAgentCodeIn, (wBFExp - wBFExpSettle)				
				From #sBFExp
				Where wAgentCodeIn = @sSpAgentCodeIn And wExpGroup = 'UO'
						And (wBFExp-wBFExpSettle) >0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
select @sSpCardExpDeductRemain
			IF (@sSpCardExpDeductRemain = 0) BREAK;	
			IF (@sSpCardExpDeductRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDrinkNormalDeduct = (CASE WHEN (@sSpCardExpDeductRemain >= @sExpShare) THEN @sExpShare ELSE @sSpCardExpDeductRemain END);	
				Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sDrinkNormalDeduct Where wRID = @sExpRid;
				SET @sSpCardExpDeductRemain = @sSpCardExpDeductRemain - @sDrinkNormalDeduct;	
			END						
			------
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		----------------------------------------------------		
		FETCH NEXT FROM sep_cursor INTO @sSpAgentCodeIn, @sSpDrinkDeduct, @sSpCardExpDeduct, @sSpDrinkGrp
	END;
	CLOSE sep_cursor;
	DEALLOCATE sep_cursor;	
--/*
	Select * from #sPointSummaryList Where wDrinkShareSettle<>0 or wDrinkNonShareSettle<>0 or wDrinkGlobalSettle <>0 Order by wagentcodein	
	Select * From #sBFExp Where wExpGroup = 'UO' And wBFExpSettle > 0
	Select * from #sDrinkCompareList; goto SPReturn;
--*/

	---------------------------------------------------------------------------------
	-- Expense Remain (未扣佣金前)
	Update #sExpList Set wExpShareRemain = wExpShare - wExpShareSettle,
						 wExpNonShareRemain = wExpNonShare - wExpNonShareSettle	
			Where wFreeExp='N' 
	-- Negative Drink Remain (未扣佣金前)
	Update #sCommList Set wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
			Where round(wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle,0)< 0
					 
--Select * from #sCommList e order by wAgentCodeIn; 
--Select * from #sExpList Where wExpNonShareSettle > 0 or wExpShareSettle >0
--Select * from #sBFDrinkList Where  wAgentCodeIn In (Select wAgentCodeIn From #sExpList);return;


--------------------------------------------------------------------------------------------------------------------------------------------
--------------------------------------------------------------------------------------------------------------------------------------------	
--------------------------------------------------------------------------------------------------------------------------------------------
	---------------------------------------------------------------------------------
	-- Process BF Drink Deduct (deduct 飛房first)	
	DECLARE bfdk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And wExpGroup != 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn,(b.wBFDrinkShare - b.wBFDrinkShareSettle), 
				(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp 
			From #sBFDrinkList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
				  And b.wGlobalUse = 0
			Order by b.wGlobalUse, b.wExpirePeriod 
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBfDrinkShareRemain = @sBFDrinkShare;
		Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
				   e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
					  And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0	
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN		
			--select @sBFDrinkShareRemain, @sBfDrinkNonShareRemain, @sExpShare		
			IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) BREAK;	
			IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sBfDrinkShareRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpShare Where wRID = @sBfDrinkRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sBfDrinkShareRemain Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain Where wRID = @sBfDrinkRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sBfDrinkShareRemain = 0;					
				END				
			END
			---
			IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sBFDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sExpNonShare Where wRID = @sBfDrinkRid;
					--Select 3, @sBfDrinkShareRemain, @sBfDrinkCompNo
					SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sExpRid;
					Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain Where wRID = @sBfDrinkRid;
					--Select 4, @sBfDrinkShareRemain, @sBfDrinkCompNo
					SET @sBFDrinkNonShareRemain = 0;
				END	
			END
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;

--Select * from #sBFDrinkList;
--Select * from #sCommList;
--Select * from #sExpList; return
/********************/

	---------------------------------------------------------------------------------	
	/***************************************************
	step 04 -> Current Drink - Current Negative Drink 
			-> Current Drink - normal expense 
	****************************************************/		

	---------------------------------------------------------------------------------
	-- Process Cur Drink Deduct (deduct 飛房first)	
	
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn, wDrinkGrp 
				From #sExpList 
			Where wFreeExp='N' And wExpGroup != 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			Group by wAgentCodeIn, wDrinkGrp
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, (b.wDrinkShare -b.wDrinkShareSettle),
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), b.wDrinkGrp
			From #sCommList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)>0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sDrinkShareRemain = @sDrinkShare;
		Set @sDrinkNonShareRemain = @sDrinkNonShare;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
				   e.wDrinkGrp 
				From #sExpList e
				Where wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sDrinkAgentCodeIn And wDrinkGrp = @sDrinkGrp
					And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) BREAK;	
			IF (@sDrinkShareRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sDrinkShareRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sExpShare Where wRID = @sDrinkRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sDrinkShareRemain = @sDrinkShareRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sDrinkShareRemain Where wRID = @sExpRid;
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain Where wRID = @sDrinkRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sDrinkShareRemain = 0;					
				END				
			END
			---
			IF (@sDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sExpNonShare Where wRID = @sDrinkRid;
					--Select 3, @sBfDrinkShareRemain, @sBfDrinkCompNo
					SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNonShareRemain Where wRID = @sExpRid;
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNonShareRemain Where wRID = @sDrinkRid;
					--Select 4, @sBfDrinkShareRemain, @sBfDrinkCompNo
					SET @sDrinkNonShareRemain = 0;
				END	
			END		
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
--Select * from #sExpList --Where wExpNonShareSettle > 0 or wExpShareSettle >0
--Select * from #sCommList Where wDrinkNonShareSettle <>0 or wDrinkShareSettle <> 0
/********************/

	---------------------------------------------------------------------------------	
	/***************************************************
	step 04A -> if Oversea,
			 -> Import Macau Drink - Current Negative Drink 
		  	 -> Import Macau Drink - normal expense 
	****************************************************/
	IF @sIsOversea = 'Y' BEGIN
		---------------------------------------------------------------------------------
		-- Process Import Macau Drink (deduct 飛房first)	
		DECLARE dk_cursor CURSOR FOR
			with cteExp as (
				SELECT wAgentCodeIn, wDrinkGrp 
					From #sExpList 
				Where wFreeExp='N' And wExpGroup != 'UO' And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
				Group by wAgentCodeIn, wDrinkGrp
			)
			SELECT b.wRID, b.wCompNo, b.wAgentCodeIn,(b.wBFDrinkShare - b.wBFDrinkShareSettle), 
					(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), b.wDrinkGrp 
				From #sBFDrinkList b inner join cteExp e on e.wAgentCodeIn=b.wAgentCodeIn And e.wDrinkGrp=b.wDrinkGrp
				Where round(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) >0
					  And b.wGlobalUse = 1
				Order by b.wGlobalUse, b.wExpirePeriod 
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare;
			Set @sDrinkNonShareRemain = @sDrinkNonShare;
			-----				
			DECLARE exp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle), (wExpNonShare - wExpNonShareSettle),
					   e.wDrinkGrp 
					From #sExpList e
					Where wFreeExp='N' And wExpGroup != 'UO' And wAgentCodeIn = @sDrinkAgentCodeIn And wDrinkGrp = @sDrinkGrp
						And (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN				
				IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) BREAK;	
				IF (@sDrinkShareRemain > 0 And @sExpShare > 0) 
				BEGIN
					IF (@sDrinkShareRemain >= @sExpShare)
					BEGIN
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpShare Where wRID = @sDrinkRid;
						--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
						SET @sDrinkShareRemain = @sDrinkShareRemain - @sExpShare;					
					END
					ELSE
					BEGIN				
						Update #sExpList Set wExpShareSettle = wExpShareSettle + @sDrinkShareRemain Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sDrinkShareRemain Where wRID = @sDrinkRid;
						--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
						SET @sDrinkShareRemain = 0;					
					END				
				END
				---
				IF (@sDrinkNonShareRemain > 0 And @sExpNonShare > 0) 
				BEGIN
					IF (@sDrinkNonShareRemain >= @sExpNonShare)
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sExpNonShare Where wRID = @sDrinkRid;
						--Select 3, @sBfDrinkShareRemain, @sBfDrinkCompNo
						SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - @sExpNonShare;
					END
					ELSE
					BEGIN
						Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sDrinkNonShareRemain Where wRID = @sExpRid;
						Update #sBFDrinkList Set wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sDrinkNonShareRemain Where wRID = @sDrinkRid;
						--Select 4, @sBfDrinkShareRemain, @sBfDrinkCompNo
						SET @sDrinkNonShareRemain = 0;
					END	
				END		
			
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;		
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
	--Select * from #sExpList --Where wExpNonShareSettle > 0 or wExpShareSettle >0
	--Select * from #sBFDrinkList Where wGlobalUse =1 And (wDrinkNonShareSettle <>0 or wDrinkShareSettle <> 0)
	/********************/
	END

	---------------------------------------------------------------------------------
	/***************************************************
	step 05 -> Update Drink Expired Period (if free expense remain will change to BF Drink, so also need to update Expire Period same as Current Drink)
			   Update Allow to Use base on Settlement Other Setting (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth) 
	****************************************************/		
	----- Current Drink to Next Month (Get Drink Period Setting)
	----- if have free expense then change to drink
	Insert into #sSettleSet
		Select s.wCompNo, s.wAgentCodeIn, s.wDrinkPeriod, s.wDrinkStatus 
			From #sCommList c inner join eSettleItemSet s on s.wCompNo=c.wCompNo And s.wAgentCodeIn=c.wAgentCodeIn
			Where s.wRollTypeCode ='C' And s.wType='I' And s.wDrinkStatus ='C'
			And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
		Union All
		Select s.wCompNo, '', wDrinkPeriod, 'O' 
			From eSettleItemSet s
				inner join #sLocCompList lc on lc.wCompNo= s.wCompNo
			Where s.wRollTypeCode ='C' And s.wType='D'
				And (wEffectYearMth <= @pYearMth And (wExpireYearMth = '' Or wExpireYearMth >= @pYearMth)) 
				And wLineGrp=@pLineGrp

	---	Apply Individual Setting (for free Expense)
	Update c Set wDrinkShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112) 
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
			Where c.wFreeExp='Y' And (c.wExpShare - c.wExpShareSettle) < 0
	Update c Set wDrinkNonShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112) 
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
			Where c.wFreeExp='Y' And (c.wExpNonShare - c.wExpNonShareSettle) < 0
	---	Apply Individual Setting (for Current Month Drink)
	Update c Set wDrinkShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112) 
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
			Where c.wDrinkShare > 0
	Update c Set wDrinkNonShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo And c.wAgentCodeIn = s.wAgentCodeIn
			Where c.wDrinkNonShare > 0
	---	Apply Default Setting which have no individual Setting (for free Expense)
	Update c Set wDrinkShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo
			Where c.wFreeExp='Y' And c.wDrinkShareExpirePeriod='' And (c.wExpShare - c.wExpShareSettle) < 0	
	Update c Set wDrinkNonShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sExpList c on c.wCompNo=s.wCompNo
			Where c.wFreeExp='Y' And c.wDrinkNonShareExpirePeriod='' And (c.wExpNonShare - c.wExpNonShareSettle) < 0
	---	Apply Default Setting which have no individual Setting (for Current Month Drink)
	Update c Set wDrinkShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo
			Where s.wDrinkStatus = 'O' And c.wAgentCodeIn is not null And c.wDrinkShareExpirePeriod=''
				 And c.wDrinkShare > 0
	Update c Set wDrinkNonShareExpirePeriod = Convert(varchar(6), DATEADD(month, 
				(CASE When s.wDrinkPeriod In (0) THEN 0 ELSE s.wDrinkPeriod END), 
				CONVERT(datetime, @sYear+@sMonth+'01')),112)
			From #sSettleSet s inner Join #sCommList c on c.wCompNo=s.wCompNo
			Where s.wDrinkStatus = 'O' And c.wAgentCodeIn is not null And c.wDrinkNonShareExpirePeriod='' 
				And c.wDrinkNonShare > 0

	---------------------------------------------------------------------------------	
	--- Update Allow to Use base on Settlement Other Setting 
	--  (wSetCode='DK_NoDeCardExp' And wValue=1, then not allow to use ExpirePeriod>@pYearMth, but current Expire can deduct) 
	Update c Set wAllowToUse = 'Y' From #sCommList c
	Update c Set wAllowToUse = (CASE WHEN isnull(ss.wValue,0) = 0 Or (isnull(ss.wValue,0) = 1 And c.wDrinkShareExpirePeriod = @pYearMth) THEN 'Y' ELSE 'N' END)
		From #sCommList c Left Join #sSpecialSetting ss on ss.wAgentCodeIn=c.wAgentCodeIn And ss.wSetCode='DK_NoDeCardExp'
		Where round(c.wDrinkShare - c.wDrinkShareSettle,0) > 0
	---
	Update c Set wAllowToUse = 'Y' From #sExpList c
	Update c Set wAllowToUse = (CASE WHEN isnull(ss.wValue,0) = 0 Or (isnull(ss.wValue,0) = 1 And c.wDrinkShareExpirePeriod = @pYearMth) THEN 'Y' ELSE 'N' END)
		From #sExpList c Left Join #sSpecialSetting ss on ss.wAgentCodeIn=c.wAgentCodeIn And ss.wSetCode='DK_NoDeCardExp'
		Where c.wFreeExp='Y' And (round(c.wExpShare- c.wExpShareSettle,0) * -1) >0				
	---
	Update c Set wAllowToUse = 'Y' From #sBFDrinkList c
	Update c Set wAllowToUse = (CASE WHEN isnull(ss.wValue,0) = 0 Or (isnull(ss.wValue,0) = 1 And c.wExpirePeriod = @pYearMth) THEN 'Y' ELSE 'N' END)
		From #sBFDrinkList c Left Join #sSpecialSetting ss on ss.wAgentCodeIn=c.wAgentCodeIn And ss.wSetCode='DK_NoDeCardExp' 
		Where (c.wBFDrinkShare - c.wBFDrinkShareSettle) >0 

--/********************			
--select * from #sSettleSet;
--select * from #sCommList;
--select * from #sExpList;
--select * from #sBFDrinkList;return;	
--Select * from #sCommList Where wDrinkShare >0 or wDrinkNonShare >0; return;
--Select * from #sCommList Where wDrinkShareExpirePeriod != '' or wDrinkNonShareExpirePeriod !=''	
--********************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 08 -> Use Commission to deduct Negative Commission> Remain Negative Drink> Remain Expense> BF Expense> Penalty
	****************************************************/			
	Declare @sCommRid bigint, @sCommCompNo int, @sCommAgentCodeIn varchar(14), @sComm NUMERIC(18,4)
	Declare @sCommRemain NUMERIC(18,4), @sPenaltyDeductLimitOn varchar(1), @sPenaltyDeductLimitRemain numeric(18,6)
	
	---------------------------------------------------------------------------------
	-- Process Deduct Negative Comm (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn 
			From #sCommList b
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0)< 0
			Group by wAgentCodeIn		
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR							 
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle) * -1
				From #sCommList e
				Where e.wAgentCodeIn = @sCommAgentCodeIn 
					  And round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;	
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sCommList Set wCommExpSettle = wCommExpSettle + (@sExpShare * -1) Where wRID = @sExpRid;	
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpShare Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wCommExpSettle = wCommExpSettle + (@sCommRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					SET @sCommRemain = 0;					
				END				
			END	
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
--Select * from #sCommList;goto SPReturn; 

	---------------------------------------------------------------------------------
	-- Process Deduct Negative Drink (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn 
			From #sCommList b
			Where round(b.wDrinkShare+ b.wDrinkNonShare- b.wDrinkShareSettle- b.wDrinkNonShareSettle,0)< 0
			Group by wAgentCodeIn		
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR							 
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wDrinkShare - wDrinkShareSettle)* -1, 
					(wDrinkNonShare - wDrinkNonShareSettle) * -1 
				From #sCommList e
				Where e.wAgentCodeIn = @sCommAgentCodeIn 
					  And round(e.wDrinkShare+ e.wDrinkNonShare- e.wDrinkShareSettle- e.wDrinkNonShareSettle,0)< 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;	
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) Where wRID = @sExpRid;	
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpShare Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + (@sCommRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					SET @sCommRemain = 0;					
				END				
			END		
			----	
			IF (@sCommRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpNonShare)
				BEGIN
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) Where wRID = @sExpRid;		
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpNonShare Where wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpNonShare;					
				END
				ELSE
				BEGIN		
					Update #sCommList Set wDrinkNonShareSettle = wDrinkNonShareSettle + (@sCommRemain * -1) Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					SET @sCommRemain = 0;
				END				
			END	
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;

/********************	
Select * from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0 order by wAgentCodeIn
Select * from #sCommList Where wComm >0 And wAgentCodeIn In (Select wAgentCodeIn from #sCommList e Where e.wDrinkShare+ e.wDrinkNonShare < 0);return;
********************/
	---------------------------------------------------------------------------------
	-- Process Deduct Expense (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn
				From #sExpList e
				Where wFreeExp='N' And (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
				Group by wAgentCodeIn
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn
			Where round(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		----- deduct card expense first
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wExpShare-wExpShareSettle), (wExpNonShare-wExpNonShareSettle)
				From #sExpList e 
				Where wFreeExp='N' And wAgentCodeIn = @sCommAgentCodeIn And 
					 (wExpShare + wExpNonShare -wExpShareSettle - wExpNonShareSettle) > 0
				Order by isnull(wExpGroup, '') desc
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;	
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpShareSettle = wExpShareSettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;					
				END				
			END		
			----	
			IF (@sCommRemain > 0 And @sExpNonShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpNonShare)
				BEGIN
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare Where wRID = @sExpRid;					
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sExpNonShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpNonShare;					
				END
				ELSE
				BEGIN				
					Update #sExpList Set wExpNonShareSettle = wExpNonShareSettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommExpSettle = wCommExpSettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;
				END				
			END	
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;	

/********************	
Select * from #sExpList --Where wExpNonShareSettle > 0 or wExpShareSettle >0	
Select * from #sCommList --Where wCommExpSettle <>0 
********************/
	---------------------------------------------------------------------------------
	-- Process Deduct BF Expense (Use Comm)
	DECLARE dk_cursor CURSOR FOR
		with cteExp as (
			SELECT wAgentCodeIn From #sBFExp e
				Group by wAgentCodeIn			
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) 
			From #sCommList b inner join cteExp e on e.wAgentCodeIn = b.wAgentCodeIn 
			Where round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wBFExp - wBFExpSettle)
				From #sBFExp e
				Where wAgentCodeIn = @sCommAgentCodeIn And (wBFExp - wBFExpSettle) > 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sCommRemain = 0) BREAK;
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + @sExpShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpShare;					
				END
				ELSE
				BEGIN				
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommBFExpSettle = wCommBFExpSettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;					
				END				
			END			
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
/********************	
--Select * from #sCommList --Where wCommBFExpSettle <>0 	
********************/
	---------------------------------------------------------------------------------
	-- Process Deduct Penalty (Use Comm)
	Declare @sDeductPenalty numeric(18,6)
	DECLARE dk_cursor CURSOR FOR
		with ctePenalty as (
			SELECT wAgentCodeIn From #sPenaltyList e 
				Group by wAgentCodeIn			
		)
		SELECT b.wRID, b.wCompNo, b.wAgentCodeIn, round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0,1), 
			   (CASE WHEN ss.wAgentCodeIn is null THEN 'N' ELSE 'Y' END) as wPenaltyDeductLimitOn
		From #sCommList b inner join ctePenalty p on p.wAgentCodeIn = b.wAgentCodeIn 
		Left Join #sSpecialSetting ss on ss.wAgentCodeIn=b.wAgentCodeIn And ss.wSetCode='CM_DePenLimit'
		Where round(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle,0) >0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sCommRemain = @sComm;
		--- Check if penalty deduct limit on
		IF (@sPenaltyDeductLimitOn ='Y') BEGIN
			Select @sPenaltyDeductLimitRemain = isnull(wValue,0)-isnull(wDeductValue,0) From #sSpecialSetting Where wAgentCodeIn = @sCommAgentCodeIn;
			IF @sPenaltyDeductLimitRemain < @sCommRemain BEGIN
				Set @sCommRemain = @sPenaltyDeductLimitRemain;

			END
		END
		-----				
		DECLARE exp_cursor CURSOR FOR
			SELECT wRID, e.wCompNo, wAgentCodeIn, (wPenalty - wPenaltySettle)
				From #sPenaltyList e
				Where wAgentCodeIn = @sCommAgentCodeIn And (wPenalty - wPenaltySettle) >0
				Order by wDeductSeq, wMType
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		WHILE @@FETCH_STATUS = 0
		BEGIN							
			IF (@sCommRemain = 0) BREAK;
			IF (@sCommRemain > 0 And @sExpShare > 0) 
			BEGIN
				SET @sDeductPenalty = 0;
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					SET @sDeductPenalty = @sExpShare;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sExpShare Where wRID = @sExpRid;					
					Update #sCommList Set wCommPenaltySettle = wCommPenaltySettle + @sExpShare Where wRID = @sCommRid;
					--select 1, @sExpShare, @sBfDrinkRid, @sBfDrinkGrp, @sBfDrinkCompNo
					SET @sCommRemain = @sCommRemain - @sExpShare;								
				END
				ELSE
				BEGIN				
					SET @sDeductPenalty = @sCommRemain;	
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sCommRemain Where wRID = @sExpRid;
					Update #sCommList Set wCommPenaltySettle = wCommPenaltySettle + @sCommRemain Where wRID = @sCommRid;
					--select 2, @sBfDrinkShareRemain, @sBfDrinkRid, @sExpDrinkGrp,@sBfDrinkCompNo
					SET @sCommRemain = 0;					

				END
				--- Check if penalty deduct limit on
				IF (@sPenaltyDeductLimitOn ='Y') BEGIN
					Update #sSpecialSetting Set wDeductValue = wDeductValue + @sDeductPenalty Where wAgentCodeIn = @sExpAgentCodeIn;
				END
			END			
			
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpAgentCodeIn, @sExpShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;		
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommAgentCodeIn, @sComm, @sPenaltyDeductLimitOn
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;
/********************	
--Select * from #sPenaltyList		
--Select * from #sCommList Where wCommPenaltySettle <>0 
********************/

	---------------------------------------------------------------------------------
	-- Expense Remain (扣佣金後)
	Update #sExpList Set wExpShareRemain_Final = wExpShare - wExpShareSettle,
						 wExpNonShareRemain_Final = wExpNonShare - wExpNonShareSettle	
			Where wFreeExp='N' 
	-- Negative Drink Remain (扣佣金後)
	Update #sCommList Set wDrinkShare_NegativeRemain_Final = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain_Final = wDrinkNonShare - wDrinkNonShareSettle
			Where round(wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle,0)< 0

--/********************	
--Select * from #sExpList Where (wExpShareRemain <> wExpShareRemain_Final) Or (wExpNonShareRemain <> wExpNonShareRemain_Final)
--Select * from #sCommList Where (wDrinkShare_NegativeRemain <> wDrinkShare_NegativeRemain_Final) or (wDrinkNonShare_NegativeRemain <> wDrinkNonShare_NegativeRemain_Final);  
--********************/

	---------------------------------------------------------------------------------
	/***************************************************
	step 09 -> Use BF Drink, Cur Drink to Deduct Remain BF Exp after Commission Deduct
	****************************************************/	
	-- Process Deduct BF Exp (Use BF Drink, Cur Drink)
	Declare @sBFExpRid bigint, @sBFExpCompNo int, @sBFExpAgentCodeIn varchar(14), @sBFExp NUMERIC(18,4)	
	Declare @sBFExpRemain NUMERIC(18,4)
	--
	DECLARE bfexp_cursor CURSOR FOR
		with cteDrink as (
			SELECT wAgentCodeIn
				From #sBFDrinkList b
				Where wDrinkGrp = 0 And (wBFDrinkShare - wBFDrinkShareSettle) >0
				GROUP by wAgentCodeIn
			UNION
			SELECT wAgentCodeIn
				From #sCommList b
				Where wDrinkGrp = 0 And (wDrinkShare- wDrinkShareSettle)>0
		)
		SELECT e.wRID, e.wCompNo, e.wAgentCodeIn, round(e.wBFExp - e.wBFExpSettle,0)
				From #sBFExp e inner join cteDrink d on d.wAgentCodeIn = e.wAgentCodeIn
			Where round(e.wBFExp - e.wBFExpSettle,0) >0
	OPEN bfexp_cursor;
	FETCH NEXT FROM bfexp_cursor INTO @sBFExpRid, @sBFExpCompNo, @sBFExpAgentCodeIn, @sBFExp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sBFExpRemain = @sBFExp;
		----------------------------------------------------
		----- Deduct Remain Free Expense if IOU Penalty remain
			--DECLARE gexp_cursor CURSOR FOR
			--	SELECT wRID, b.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)* -1, wDrinkGrp 
			--		From #sExpList b
			--		Where wAgentCodeIn = @sBFExpAgentCodeIn And wFreeExp='Y' And (round(wExpShare- wExpShareSettle,0) * -1) >0
			--OPEN gexp_cursor;
			--FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp
			--WHILE @@FETCH_STATUS = 0
			--BEGIN
			--	IF (@sBFExpRemain = 0) BREAK;
			--	IF (@sBFExpRemain > 0 And @sGExpShare > 0)
			--	BEGIN
			--		IF (@sBFExpRemain >= @sGExpShare)
			--		BEGIN							
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare* -1) Where wRID = @sGExpRid;
			--			Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sGExpShare Where wRID = @sBFExpRid;	
			--			SET @sBFExpRemain = @sBFExpRemain - @sGExpShare;					
			--		END
			--		ELSE
			--		BEGIN				
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sBFExpRemain  * -1)
			--					Where wRID = @sGExpRid;
			--			Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;	
			--			SET @sBFExpRemain = 0;					
			--		END				
			--	END						
			--	------
			--	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp	
			--END;
			--CLOSE gexp_cursor;
			--DEALLOCATE gexp_cursor;
		----------------------------------------------------
		----- Deduct Remain BF Drink if BF Exp remain
		DECLARE bfdk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wBFDrinkShare - wBFDrinkShareSettle) 
				From #sBFDrinkList b 
				Where wAgentCodeIn = @sBFExpAgentCodeIn And wDrinkGrp = 0
						And (wBFDrinkShare - wBFDrinkShareSettle) >0 And b.wGlobalUse = 0
				Order by b.wGlobalUse, b.wExpirePeriod
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sBFExpRemain = 0) BREAK;
			IF (@sBFExpRemain > 0 And @sBfDrinkShare > 0)
			BEGIN
				IF (@sBFExpRemain >= @sBfDrinkShare)
				BEGIN							
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBfDrinkShare Where wRID = @sBFExpRid;	
					SET @sBFExpRemain = @sBFExpRemain - @sBfDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFExpRemain 
							Where wRID = @sBfDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;	
					SET @sBFExpRemain = 0;					
				END				
			END						
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		----------------------------------------------------
		----- Deduct Remain Current Drink if BF Exp remain
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, (wDrinkShare -wDrinkShareSettle)
				From #sCommList b
				Where wAgentCodeIn = @sBFExpAgentCodeIn And wDrinkGrp = 0
						And (wDrinkShare- wDrinkShareSettle)>0
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare  
		WHILE @@FETCH_STATUS = 0
		BEGIN				
--select 'SpDrinkDeductRemain', @sSpDrinkDeductRemain, @sDrinkShare		
			IF (@sBFExpRemain = 0) BREAK;	
			IF (@sBFExpRemain > 0 And @sDrinkShare > 0) 
			BEGIN
				IF (@sBFExpRemain >= @sDrinkShare)
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShare Where wRID = @sDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sDrinkShare Where wRID = @sBFExpRid;
					SET @sBFExpRemain = @sBFExpRemain - @sDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sBFExpRemain 					
							Where wRID = @sDrinkRid;
					Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;
					SET @sBFExpRemain = 0;					
				END				
			END			
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		----------------------------------------------------
		----- Deduct Remain Import Macau Drink if BF Exp remain
		IF @sIsOverSea ='Y' BEGIN
			DECLARE bfdk_cursor CURSOR FOR
				SELECT wRID, b.wCompNo, wAgentCodeIn, (wBFDrinkShare - wBFDrinkShareSettle) 
					From #sBFDrinkList b 
					Where wAgentCodeIn = @sBFExpAgentCodeIn And wDrinkGrp = 0
							And (wBFDrinkShare - wBFDrinkShareSettle) >0 And b.wGlobalUse = 1
					Order by b.wGlobalUse, b.wExpirePeriod
			OPEN bfdk_cursor;
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
			WHILE @@FETCH_STATUS = 0
			BEGIN				
				IF (@sBFExpRemain = 0) BREAK;
				IF (@sBFExpRemain > 0 And @sBfDrinkShare > 0)
				BEGIN
					IF (@sBFExpRemain >= @sBfDrinkShare)
					BEGIN							
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
						Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBfDrinkShare Where wRID = @sBFExpRid;	
						SET @sBFExpRemain = @sBFExpRemain - @sBfDrinkShare;					
					END
					ELSE
					BEGIN				
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFExpRemain 
								Where wRID = @sBfDrinkRid;
						Update #sBFExp Set wBFExpSettle = wBFExpSettle + @sBFExpRemain Where wRID = @sBFExpRid;	
						SET @sBFExpRemain = 0;					
					END				
				END						
				------
				FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
			END;
			CLOSE bfdk_cursor;
			DEALLOCATE bfdk_cursor;
		END
		----------------------------------------------------
		FETCH NEXT FROM bfexp_cursor INTO @sBFExpRid, @sBFExpCompNo, @sBFExpAgentCodeIn, @sBFExp
	END;
	CLOSE bfexp_cursor;
	DEALLOCATE bfexp_cursor;

	---------------------------------------------------------------------------------
	/***************************************************
	step 10 -> Use 共用 BF Drink (Expire), 共用 Cur Drink (Expire) to Deduct Remain IOU Penalty after Commission Deduct
			-> can only use 共用 BF Drink, Cur Drink which is expire at current period And DrinkGrp = 0 to deduct iou penalty
			-> remain drink will change to cash
	****************************************************/	
	-- Skip BF Drink (Expire), Cur Drink (Expire), 共用 Import Macau Drink[if oversea] (Expire) to Deduct Remain IOU Penalty when find at exlcude setting (eg. N Line)
	Declare @sExpireDrinkDeductPenalty_Exclude nvarchar(50)
	select @sExpireDrinkDeductPenalty_Exclude=wValue from mSysTable where wItemCode ='MthEnd_ExpireDrinkDeductPenalty_Exclude'
	if isnull(@sExpireDrinkDeductPenalty_Exclude,'') !='' BEGIN
		IF PATINDEX('%|'+ @pLineGrp +'|%', @sExpireDrinkDeductPenalty_Exclude) > 0 Begin -- LineGrp find at string
			GOTO Step_DrinkToCash;
		end
	END
	----------------------
	-- Process Deduct Penalty (Use BF Drink (Expire), Cur Drink (Expire), 共用 Import Macau Drink[if oversea] (Expire))
	Declare @sPenRid bigint, @sPenCompNo int, @sPenAgentCodeIn varchar(14), @sPenalty NUMERIC(18,4)
	Declare @sPenRemain NUMERIC(18,4)
	--
--SELECT * From #sBFDrinkList b Where wDrinkGrp = 0 And (wBFDrinkShare - wBFDrinkShareSettle) >0 Order by wExpirePeriod
--SELECT * From #sCommList b Where wDrinkGrp = 0 And (wDrinkShare- wDrinkShareSettle)>0;return;
	DECLARE pen_cursor CURSOR FOR
		with cteDrink as (
			SELECT wAgentCodeIn
				From #sBFDrinkList b
				Where wDrinkGrp = 0 And (wBFDrinkShare - wBFDrinkShareSettle) >0
				GROUP by wAgentCodeIn
			UNION
			SELECT wAgentCodeIn
				From #sCommList b
				Where wDrinkGrp = 0 And (wDrinkShare- wDrinkShareSettle)>0
		)
		SELECT e.wRID, e.wCompNo, e.wAgentCodeIn, round(e.wPenalty - e.wPenaltySettle, 0)
			From #sPenaltyList e inner join cteDrink d on d.wAgentCodeIn = e.wAgentCodeIn
			Where round(e.wPenalty - e.wPenaltySettle,0) >0
			Order by wDeductSeq, wMType
	OPEN pen_cursor;
	FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	WHILE @@FETCH_STATUS = 0
	BEGIN
		Set @sPenRemain = @sPenalty;
		----------------------------------------------------
		----- Deduct Remain Free Expense if IOU Penalty remain
			--DECLARE gexp_cursor CURSOR FOR
			--	SELECT wRID, b.wCompNo, wAgentCodeIn, (wExpShare - wExpShareSettle)* -1, wDrinkGrp 
			--		From #sExpList b
			--		Where wAgentCodeIn = @sPenAgentCodeIn And wFreeExp='Y' And (round(wExpShare- wExpShareSettle,0) * -1) >0
			--OPEN gexp_cursor;
			--FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp
			--WHILE @@FETCH_STATUS = 0
			--BEGIN
			--	IF (@sPenRemain = 0) BREAK;
			--	IF (@sPenRemain > 0 And @sGExpShare > 0)
			--	BEGIN
			--		IF (@sPenRemain >= @sGExpShare)
			--		BEGIN							
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sGExpShare* -1) Where wRID = @sGExpRid;
			--			Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sGExpShare Where wRID = @sPenRid;
			--			SET @sPenRemain = @sPenRemain - @sGExpShare;					
			--		END
			--		ELSE
			--		BEGIN				
			--			Update #sExpList Set wExpShareSettle = wExpShareSettle + (@sPenRemain  * -1)
			--					Where wRID = @sGExpRid;
			--			Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
			--			SET @sPenRemain = 0;					
			--		END				
			--	END						
			--	------
			--	FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpAgentCodeIn, @sGExpShare, @sGExpDrinkGrp	
			--END;
			--CLOSE gexp_cursor;
			--DEALLOCATE gexp_cursor;
		----------------------------------------------------
		----- Deduct Remain BF Drink (Expire) if IOU Penalty remain
		DECLARE bfdk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, round(wBFDrinkShare - wBFDrinkShareSettle, 0, 1) 
				From #sBFDrinkList b 
				Where wAgentCodeIn = @sPenAgentCodeIn And wDrinkGrp = 0
						And (wBFDrinkShare - wBFDrinkShareSettle) >0 And wExpirePeriod = @pYearMth And b.wGlobalUse = 0
				Order by b.wGlobalUse, b.wExpirePeriod
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		WHILE @@FETCH_STATUS = 0
		BEGIN				
			IF (@sPenRemain = 0) BREAK;
			IF (@sPenRemain > 0 And @sBfDrinkShare > 0)
			BEGIN
				IF (@sPenRemain >= @sBfDrinkShare)
				BEGIN							
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sBfDrinkShare Where wRID = @sPenRid;
					SET @sPenRemain = @sPenRemain - @sBfDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sPenRemain 
							Where wRID = @sBfDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
					SET @sPenRemain = 0;					
				END				
			END						
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		----------------------------------------------------
		----- Deduct Remain Current Drink (Expire) if IOU Penalty remain
		DECLARE dk_cursor CURSOR FOR
			SELECT wRID, b.wCompNo, wAgentCodeIn, round((wDrinkShare -wDrinkShareSettle),0, 1)
				From #sCommList b
				Where wAgentCodeIn = @sPenAgentCodeIn And wDrinkGrp = 0
						And (wDrinkShare- wDrinkShareSettle)>0 And b.wDrinkShareExpirePeriod = @pYearMth
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare  
		WHILE @@FETCH_STATUS = 0
		BEGIN				
--select 'SpDrinkDeductRemain', @sSpDrinkDeductRemain, @sDrinkShare		
			IF (@sPenRemain = 0) BREAK;	
			IF (@sPenRemain > 0 And @sDrinkShare > 0) 
			BEGIN
				IF (@sPenRemain >= @sDrinkShare)
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sDrinkShare Where wRID = @sDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sDrinkShare Where wRID = @sPenRid;
					SET @sPenRemain = @sPenRemain - @sDrinkShare;					
				END
				ELSE
				BEGIN				
					Update #sCommList Set wDrinkShareSettle = wDrinkShareSettle + @sPenRemain 					
							Where wRID = @sDrinkRid;
					Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
					SET @sPenRemain = 0;					
				END				
			END			
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkAgentCodeIn, @sDrinkShare
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		----------------------------------------------------
		----- Deduct Remain Import Macau Drink (Expire) if IOU Penalty remain
		IF (@sIsOverSea = 'Y') BEGIN
			DECLARE bfdk_cursor CURSOR FOR
				SELECT wRID, b.wCompNo, wAgentCodeIn, round(wBFDrinkShare - wBFDrinkShareSettle, 0, 1) 
					From #sBFDrinkList b 
					Where wAgentCodeIn = @sPenAgentCodeIn And wDrinkGrp = 0
							And (wBFDrinkShare - wBFDrinkShareSettle) >0 And wExpirePeriod = @pYearMth And b.wGlobalUse = 0
					Order by b.wGlobalUse, b.wExpirePeriod
			OPEN bfdk_cursor;
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
			WHILE @@FETCH_STATUS = 0
			BEGIN				
				IF (@sPenRemain = 0) BREAK;
				IF (@sPenRemain > 0 And @sBfDrinkShare > 0)
				BEGIN
					IF (@sPenRemain >= @sBfDrinkShare)
					BEGIN							
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShare Where wRID = @sBfDrinkRid;
						Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sBfDrinkShare Where wRID = @sPenRid;
						SET @sPenRemain = @sPenRemain - @sBfDrinkShare;					
					END
					ELSE
					BEGIN				
						Update #sBFDrinkList Set wBFDrinkShareSettle = wBFDrinkShareSettle + @sPenRemain 
								Where wRID = @sBfDrinkRid;
						Update #sPenaltyList Set wPenaltySettle = wPenaltySettle + @sPenRemain Where wRID = @sPenRid;
						SET @sPenRemain = 0;					
					END				
				END						
				------
				FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkAgentCodeIn, @sBfDrinkShare
			END;
			CLOSE bfdk_cursor;
			DEALLOCATE bfdk_cursor;
		END
		----------------------------------------------------
		FETCH NEXT FROM pen_cursor INTO @sPenRid, @sPenCompNo, @sPenAgentCodeIn, @sPenalty
	END;
	CLOSE pen_cursor;
	DEALLOCATE pen_cursor;

Step_DrinkToCash:
	---------------------------------------------------------------------------------
	/***************************************************
	step 11 -> Check BF remain, Current Drink Remain
			   Change Drink to Cash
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
		Select e.wAgentCodeIn From eCreditTran e 
			inner join
				(Select wAgentCodeIn, MAX(wCurDateTime) as wInputDateTime from eCreditTran 
					Where convert(varchar(8), wCurDateTime, 112) <=@sEndDateStr
				 Group by wAgentCodeIn) as c
				 on e.wAgentCodeIn=c.wAgentCodeIn And e.wCurDateTime=c.wInputDateTime
			Where e.wCapitalAmt > 0 And Convert(varchar(8),e.wCurDateTime, 112) <= @sEndDateStr

	--- Add AgentLevel 1 and (AgentLevel =0 And wagentcode='COMPANY') to Share List
	Insert into #sShareList 	
		Select e.wAgentCodeIn from mAgent e
			Where wAgentLevel=1 And wType ='AGENT' And wAgentCode between 'A' And 'Z' And len(wAgentCode)=1
		Union All
		Select e.wAgentCodeIn from mAgent e
			Where wAgentLevel=0 And wType ='SYS' And wAgentCode='COMPANY'

	---- Apply Setting
	Update b Set wBFDrinkShareToCash= (wBFDrinkShare - wBFDrinkShareSettle) * @sDrinkToCashRate_Share
		From #sBFDrinkList b inner join #sShareList s on s.wAgentCodeIn=b.wAgentCodeIn
		Where b.wExpirePeriod = @pYearMth And b.wDrinkGrp =0 And b.wGlobalUse = 0
	Update b Set wBFDrinkShareToCash= (wBFDrinkShare - wBFDrinkShareSettle ) * @sDrinkToCashRate 
		From #sBFDrinkList b left join #sShareList s on s.wAgentCodeIn=b.wAgentCodeIn
		Where wExpirePeriod = @pYearMth And wDrinkGrp =0 And s.wAgentCodeIn is null And b.wGlobalUse = 0

--Select *, @sDrinkToCashRate_Share, @sDrinkToCashRate from #sBFDrinkList Where  wAgentCodeIn In (Select wAgentCodeIn From #sExpList);return;
/********************/

	---------------------------------------------------------------------------------
	----- Current Drink to Cash (Only Share Drink (共用) can change to cash if Expire or only use at current month)
	Update c Set wDrinkToCash= (CASE WHEN wDrinkGrp=0 And wDrinkShareExpirePeriod = @pYearMth 
									THEN (wDrinkShare - wDrinkShareSettle) * @sDrinkToCashRate_Share ELSE 0 END),
				 wDrinkToCashRate = @sDrinkToCashRate_Share 
		From #sCommList c inner join #sShareList s on s.wAgentCodeIn=c.wAgentCodeIn
	Update c Set wDrinkToCash= (CASE WHEN wDrinkGrp =0 And wDrinkShareExpirePeriod = @pYearMth 
									THEN (wDrinkShare - wDrinkShareSettle ) * @sDrinkToCashRate ELSE 0 END),
				 wDrinkToCashRate = @sDrinkToCashRate
		From #sCommList c Left join #sShareList s on s.wAgentCodeIn=c.wAgentCodeIn
		Where s.wAgentCodeIn is null
--select * from #sShareList Where wAgentCodeIn='1000013169'
--select * from #sCommList Where wagentcodeIn='1000013169';return;
	---------------------------------------------------------------------------------
	-- Add Header
	-- added by Clifford
	Insert into #sAllCompAgent (wCompNo, wAgentCodeIn )
		Select distinct c.wCompNo, p.wAgentCodeIn from #sLocCompList c cross join #sCommList p
				 Where c.wStatus ='A'
	--	
	Insert into #sMthEndLst (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType, 
			wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty,
    		wCurTotComm, wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotExp_CardOrg, wCurTotExp_Card, wCurTotExpFxRate, 
			wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth,
    		wDrinkToCash, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff,
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType)
		Select p.wCompNo, p.wAgentCodeIn, '' as wDnAgentCodeIn, '' as wTableType, 
			@sLocationCurrCode as wCurrCode, @sLocationCurrCode as wCurrCodeLocal, 1 as wFxRateCurrToLocal, 1 as wFxRateDivideCurrToLocal,
			sum((CASE WHEN wRollTypeCode ='C' THEN wRolling ELSE 0 END)) as wC_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='C' THEN wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN wRollTypeCode ='C' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN wRollTypeCode ='S' THEN wRolling ELSE 0 END)) as wS_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='S' THEN wComm ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN wRollTypeCode ='S' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN wRollTypeCode ='I' THEN wRolling ELSE 0 END)) as wI_Roll, 0, 0,
			sum((CASE WHEN wRollTypeCode ='I' THEN wComm ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN wRollTypeCode ='I' THEN wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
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
			Sum(c.wDrinkToCash) as wDrinkToCash, max(c.wDrinkToCashRate), 
			isnull(Max(wDrinkShareExpirePeriod),'') as wDrinkShareExpirePeriod, isnull(Max(wDrinkNonShareExpirePeriod),'') as wDrinkNonShareExpirePeriod, 
			0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,			
			-- exclude wCommExpSettle, 因為之後 wCommission 要加番 wExpRemain (未扣佣金前) 先係 Real wCommission
			round(SUM(wComm - wCommBFExpSettle-wCommPenaltySettle),0) as wCommission, 
			0 as wCommissionCutoff,	
			max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN c.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRate,1) ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(c.wSettleCurrCode, '')<>'' THEN isnull(cu.wFxRateDivide,1) ELSE null END)) as wFxRateDivideCurrToHKD,
			-- Revert the AUD currency to Rolling Currency then change to HKD
			(CASE WHEN max(isnull(c.wSettleCurrCode, ''))<>'' THEN 
					round(SUM((wComm - wCommBFExpSettle-wCommPenaltySettle) 
								* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
								* c.wFxRateCurrToHKD / c.wFxRateDivideCurrToHKD),0)
				ELSE null END) 
				as wCommissionHKD,	-- exclude wCommExpSettle
			--
			null as wCommissionCutoffHKD, '' as wBonusType, '' as wCondition, '' as wRollTranNo, 'H'   
		From #sAllCompAgent	as p -- modified by Clifford
			Left Join #sCommList c on c.wCompNo = p.wCompNo And c.wAgentCodeIn = p.wAgentCodeIn
			Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'	-- LocationCurrCode to HKD Fxate (For Drink To Cash)
				-- wAgentCodeIn != '1000000000'
			Group by p.wCompNo, p.wAgentCodeIn
		  
--/********************			
--select wCompNo, wAgentCodeIn, sum(wComm - wCommBFExpSettle-wCommPenaltySettle), sum(wComm), sum(wCommBFExpSettle), sum(wCommPenaltySettle), sum(wCommExpSettle) 
--	from #sCommList Group by wCompNo, wAgentCodeIn;
--select wcommission, wExpRemain, * from #sMthEndLst;return;
--********************/		

		---------------------------------------------------------------------------------	
		---- update BF drink, BF Remain to Next Month, BF Drink to Cash
		Update m set wBFDrink=isnull(b.wBFDrink,0), wBFDrinkDeduct = isnull(b.wBFDrinkDeduct,0),
					 wDrinkToCash = round(isnull(wDrinkToCash,0) + isnull(b.wBFDrinkToCash,0),0)
			From #sMthEndLst m Left Join 
				  (Select wCompNo, wAgentCodeIn, 
						SUM(wBFDrinkShare+wBFDrinkNonShare) as wBFDrink,
						SUM(wBFDrinkShareSettle+wBFDrinkNonShareSettle) as wBFDrinkDeduct,
						SUM(wBFDrinkShareToCash+wBFDRinkNonShareToCash) as wBFDrinkToCash
					From #sBFDrinkList Where wGlobalUse = 0 Group by wCompNo, wAgentCodeIn) as b 
					on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

		---- update Drink Remain
		Update m set wDrinkRemain= wDrinkRemain + b.wBFDrink,
					 wDrinkToNextMonth= wDrinkToNextMonth + b.wBFDrink
			From #sMthEndLst m 
				Left Join 
					(Select wCompNo, wAgentCodeIn, SUM(wBFDrinkShare + wBFDrinkNonShare - wBFDrinkShareSettle - wBFDrinkNonShareSettle) as wBFDrink
						From #sBFDrinkList Where wExpirePeriod > @pYearMth And wGlobalUse = 0 
						Group by wCompNo, wAgentCodeIn) as b 
					on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

		---- update GlobalPoint Use
		Update m set wGlobalPoint_InHKD = b.wGlobalPoint_InHKD,
					 wGlobalPointUse_InHKD= b.wGlobalPointUse_InHKD,
					 wGlobalPointUse_InForeignCurr= b.wGlobalPointUse_InForeignCurr,
					 wGlobalPointFxRateToLocal=0
			From #sMthEndLst m 
				Left Join 
					(Select @sMainCompNo_Share as wCompNo, wAgentCodeIn, 
							SUM(round((wBFDrinkShare + wBFDrinkNonShare) * wPointFxRate, 0, 1)) as wGlobalPoint_InHKD,	--- 8拆左之後
							SUM(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * wPointFxRate, 0, 1)) as wGlobalPointUse_InHKD,	--- 8拆左之後
							SUM(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle), 0, 1)) as wGlobalPointUse_InForeignCurr,
							@pGlobalPointFxRate as wGlobalPointFxRateToLocal
						From #sBFDrinkList Where wGlobalUse = 1 Group by wAgentCodeIn) as b 
					on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

		---- update Free Expense to Drink
		Update m set wCurTotDrinkRemain_Share = wCurTotDrinkRemain_Share + (CASE WHEN cp.wDrinkGrp=0 THEN b.wFreeExp ELSE 0 END),
					 wCurTotDrinkRemain_NonShare = wCurTotDrinkRemain_NonShare + (CASE WHEN cp.wDrinkGrp=1 THEN b.wFreeExp ELSE 0 END),
					 wDrinkRemain= wDrinkRemain + b.wFreeExp,
					 wDrinkToNextMonth= wDrinkToNextMonth + b.wFreeExp
			From #sMthEndLst m 
			Left Join 
				(Select wCompNo, wAgentCodeIn, SUM((wExpShare-wExpShareSettle) * -1) as wFreeExp
					From #sExpList Where wFreeExp='Y' And (wExpShare-wExpShareSettle) < 0
					Group by wCompNo, wAgentCodeIn) 
				as b on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Left JOIN #sLocCompList cp ON cp.wCompNo=m.wCompNo
			Where b.wCompNo is not null	

		---- update Drink Remain to zero if Negative
		Update #sMthEndLst Set wDrinkRemain = 0 Where wDrinkRemain < 0

		---- update BF Exp
		Update m set wBFExp=b.wBFExp, wBFExpDeduct=b.wBFExpSettle
			From #sMthEndLst m Left Join (Select wCompNo, wAgentCodeIn, SUM(wBFExp) as wBFExp, 
					SUM(wBFExpSettle) as wBFExpSettle
				From #sBFExp Group by wCompNo, wAgentCodeIn) as b 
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

		---- update Total Normal Expense
		Update m set wCurTotExp_Org=b.wExp_Org, wCurTotExp=b.wExp, wCurTotExpFxRate=b.wExpFxRate
			From #sMthEndLst m Left Join 
				(Select wCompNo, wAgentCodeIn, 
					round(SUM(wExpShare_Org+wExpNonShare_Org),2) as wExp_Org,
					round(SUM(wExpShare+wExpNonShare),2) as wExp,
					null as wExpFxRate
					--max((CASE WHEN wSettleCurrCode = 'HKD' THEN wFxRateHKD ELSE wFxRateRMB END)) as wExpFxRate
				From #sExpList Where not (wFreeExp='N' And wExpGroup='UO') Group by wCompNo, wAgentCodeIn) as b 
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null

		--- update Total Card Expense
		Update m set wCurTotExp_CardOrg=b.wExp_Org, wCurTotExp_Card=b.wExp, wCurTotExpFxRate=b.wExpFxRate
			From #sMthEndLst m Left Join 
				(Select wAgentCodeIn, 
					round(SUM(wExpShare_Org+wExpNonShare_Org),2) as wExp_Org,
					round(SUM(wExpShare+wExpNonShare),2) as wExp,
					null as wExpFxRate
					--max((CASE WHEN wSettleCurrCode = 'HKD' THEN wFxRateHKD ELSE wFxRateRMB END)) as wExpFxRate
				From #sExpList Where wFreeExp='N' And wExpGroup='UO' Group by wAgentCodeIn) as b 
				on m.wCompNo=@sMainCompNo_Share And b.wAgentCodeIn=m.wAgentCodeIn

		--- update ExpRemain (Share, Share-Card, NonShare, NonShare-Card)
		Update m set wExpRemain= round(isnull(b.wExpRemain_Normal,0) + ISNULL(c.wDrink_NegativeRemain_Normal,0),0) +
								 round(isnull(b.wExpRemain_Card,0) + ISNULL(c.wDrink_NegativeRemain_Card,0),0),
					 wExpRemainFinal_Normal = round(ISNULL(b.wExpRemainFinal_Normal,0) + ISNULL(c.wDrink_NegativeRemainFinal_Normal,0) +
													ISNULL(ncomm.wComm_NegativeRemainFinal_Normal, 0),0),
					 wExpRemainFinal_Card= round(isnull(b.wExpRemainFinal_Card,0) + ISNULL(c.wDrink_NegativeRemainFinal_Card,0),0)
			From #sMthEndLst m 
			Left Join 
				(Select @sLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Card,
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Card
					From #sExpList Where wFreeExp='N' And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn
				 union all
				 Select @sLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain+ wExpNonShareRemain ELSE 0 END)),2) as wExpRemain_Card,
						round(SUM((CASE WHEN wExpGroup != 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Normal,
						round(SUM((CASE WHEN wExpGroup = 'UO' THEN wExpShareRemain_Final+ wExpNonShareRemain_Final ELSE 0 END)),2) as wExpRemainFinal_Card
					From #sExpList Where wFreeExp='N' And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
					Group by wAgentCodeIn
				) as b
				on b.wCompNo=m.wCompNo And b.wAgentCodeIn=m.wAgentCodeIn
			Left Join 
				(Select @sLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM(wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain),2) * -1 as wDrink_NegativeRemain_Normal,
						round(SUM(wDrinkShare_NegativeRemain_Final + wDrinkNonShare_NegativeRemain_Final),2) * -1 as wDrink_NegativeRemainFinal_Normal,
						0 as wDrink_NegativeRemain_Card, 0 as wDrink_NegativeRemainFinal_Card
					From #sCommList Where wDrinkShare+ wDrinkNonShare < 0 
						And wCompNo Not In (Select wCompNo From #sLocCompList Where wDrinkGrp=1) 
					Group by wAgentCodeIn
				 union all
				 Select @sLastCompNo_NonShare as wCompNo, wAgentCodeIn, 
						round(SUM(wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain),2) * -1 as wDrink_NegativeRemain_Normal,
						round(SUM(wDrinkShare_NegativeRemain_Final + wDrinkNonShare_NegativeRemain_Final),2) * -1 as wDrink_NegativeRemainFinal_Normal,
						0 as wDrink_NegativeRemain_Card, 0 as wDrink_NegativeRemainFinal_Card
					From #sCommList Where wDrinkShare+ wDrinkNonShare < 0 
						And wCompNo In (Select wCompNo From #sLocCompList Where wDrinkGrp=1)
					Group by wAgentCodeIn
				) as c 
				on c.wCompNo=m.wCompNo And c.wAgentCodeIn=m.wAgentCodeIn
			Left Join 
				(Select @sLastCompNo_Share as wCompNo, wAgentCodeIn, 
						round(SUM(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle),2) * -1 as wComm_NegativeRemainFinal_Normal
					From #sCommList b 
					Group by wAgentCodeIn Having round(sum(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle),2)<0
				) as ncomm
				on ncomm.wCompNo=m.wCompNo And ncomm.wAgentCodeIn=m.wAgentCodeIn
			Where b.wCompNo is not null or c.wCompNo is not null or ncomm.wCompNo is not null

--Select * from #sMthEndLst;return;
	--------------------------------------------------------------------------------- 	
	-- Add Drink to Cash to Commission
	Update e Set 
			wCommission= isnull(wCommission,0) + isnull(e.wDrinkToCash,0),
			wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
								isnull(wCommissionHKD,0) + (isnull(e.wDrinkToCash,0) * @pGlobalPointFxRate) END) -- LocationCurr to HKD
		From #sMthEndLst e 
		Where e.wTranType ='H'

	-- Show wExpRemain (total of Normal and card expremain)
	Update e Set 
			wCommission= isnull(wCommission,0) + (isnull(e.wExpRemain,0) * -1),
			wCommissionHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
								isnull(wCommissionHKD,0) + (isnull(e.wExpRemain,0) * -1 * @pGlobalPointFxRate) END)	-- LocationCurr to HKD
		From #sMthEndLst e 
		Where e.wTranType ='H' And (e.wExpRemain > 0)   /**** wExpRemain > 0 ******/

	/*-----------------------------------------------------------------------------------
	If Not Oversea, Sum all commission and use 50 rule (if >50 then 50, if <50 the 0), 
	If Oversea, 本地Currency cut 個位, HKD use 50 rule
	-----------------------------------------------------------------------------------*/
	Update e Set 
			wCommissionCutoff= round(isnull(wCommission,0) + isnull(f.wComm ,0),0),		-- default MainCompNo + non-default MainCompNo
			wCommissionCutoffHKD= (CASE WHEN wSettleCurrCode is null THEN null ELSE
										round(isnull(wCommissionHKD,0) + isnull(f.wCommHKD,0),0) END)
		From #sMthEndLst e Left Join
			(Select wAgentCodeIn, SUM(wCommission) as wComm, SUM(wCommissionHKD) as wCommHKD From #sMthEndLst
			Where wTranType = 'H' And wCompNo != @sDefaultMainCompNo Group by wAgentCodeIn) as f		--- exclude default MainCompNo
				on f.wAgentCodeIn=e.wAgentCodeIn
		Where e.wTranType = 'H'	And e.wCompNo = @sDefaultMainCompNo
	--------------
	IF (@sIsOversea ='Y') BEGIN
		Update e Set wCommissionCutOff = wCommissionCutoff - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOff AS bigint)),1) as int),
					 wCommissionCutOffHKD =
						(CASE WHEN CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) < 50 
							THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int)
							ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) +50
						 END)
			From #sMthEndLst e  
			Where (wCommissionCutOff >0 or wCommissionCutOffHKD > 0) and wTranType ='H'
	END
	ELSE BEGIN
		Update e Set wCommissionCutOff =
					(CASE WHEN CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOff AS bigint)),2) as int) < 50 
						THEN wCommissionCutoff - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOff AS bigint)),2) as int)
						ELSE wCommissionCutoff - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOff AS bigint)),2) as int) +50
						END),
					wCommissionCutOffHKD =
					(CASE WHEN CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) < 50 
						THEN wCommissionCutOffHKD - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int)
						ELSE wCommissionCutOffHKD - CAST(RIGHT(CONVERT(varchar(20), CAST(wCommissionCutOffHKD AS bigint)),2) as int) +50
						END)
		From #sMthEndLst e  
		Where wCommissionCutOff >0 and wTranType ='H'
	END
--Select 1,* from #sMthEndLst;return;
	------------------------------------------------------------------------------------			
	-- Add Detail
	Insert into #sMthEndLst 
		(wCompNo, wAgentCodeIn, wDnAgentCodeIn, wTableType, 
			wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct,	wPenalty , wBFPenalty ,
    		wCurTotComm , wCurTotDrink, wCurTotExp_Org, wCurTotExp, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth , 
			wDrinkToCash, wDrinkToCashRate, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType)
		Select cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, 
			cd.wCurr, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(cd.wComm),2), round(SUM(cd.wDrinkShare+cd.wDrinkNonShare),2),0 as wCurTotExp_Org, 0 as wCurTotExp, 0 as wCurTotDrinkRemain_Share, 0 AS wCurTotDrinkRemain_NonShare, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkToCash, 0 as wDrinkToCashRate, '' as wDrinkShareExpirePeriod, '' as wDrinkNonShareExpirePeriod, 
			0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cd.wSettleCurrCode ELSE null END)) as wSettleCurrCode,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRate ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivide ELSE null END)) as wFxRateDivideCurrToHKD,
			null as wCommissionHKD, null as wCommissionCutoffHKD, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END) as wBonusType, cd.wCondition, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END) as wRollTranNo, 'D'
		From #sCommListDtl cd
			 Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Group by cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wTableType, cd.wCurr, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END), cd.wCondition, 
				(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END),
				cu.wFxRate, cu.wFxRateDivide
	------------------------------------------------------------------------------------
	-- Add Detail (BASE, UPLINE, Bonus)
	Insert into #sMthEndLst_Bonus (wCompNo, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm , wC_Drink , 
			wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm , wS_Drink , 
			wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm , wI_Drink , 
			wCI_Roll , wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink , 
			wBFDrink , wBFExp , wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty,
    		wCurTotComm , wCurTotDrink, wCurTotExp, wDrinkRemain, wDrinkToNextMonth, 
			wDrinkPeriod, wDrinkToCash, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
			wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD,
			wBonusType, wCondition, wRollTranNo, wTranType
			)		
		Select cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn, cd.wCurr, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wRolling ELSE 0 END)) as wC_Roll, 
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wCommRate ELSE 0 END)) as wC_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkRate ELSE 0 END)) as wC_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wComm ELSE 0 END)) as wC_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='C' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wC_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wRolling ELSE 0 END)) as wS_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wCommRate ELSE 0 END)) as wS_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkRate ELSE 0 END)) as wS_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wComm ELSE 0 END)) as wS_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='S' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wS_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wRolling ELSE 0 END)) as wI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wCommRate ELSE 0 END)) as wI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkRate ELSE 0 END)) as wI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wComm ELSE 0 END)) as wI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='I' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wI_Drink,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wRolling ELSE 0 END)) as wCI_Roll,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wCommRate ELSE 0 END)) as wCI_CommRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkRate ELSE 0 END)) as wCI_DrinkRate,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wComm ELSE 0 END)) as wCI_Comm,
			sum((CASE WHEN cd.wRollTypeCode ='CI' THEN cd.wDrinkShare+cd.wDrinkNonShare ELSE 0 END)) as wCI_Drink,
			0 as wBFDrink, 0 as wBFExp, 0 as wBFExpDeduct, 0 as wPenaltyDeduct, 0 as Penalty, 0 as wBFPenalty,
			round(SUM(cd.wComm),2) as wCurTotComm, round(SUM(cd.wDrinkShare+cd.wDrinkNonShare),2) as wCurTotDrink, 0 as wCurTotExp, 
			0 as wDrinkRemain, 0 as wDrinkToNextMonth, 0 as wDrinkPeriod, 0 as wDrinkToCash, 0 as wExpRemain, 0 as wExpRemainFinal_Normal, 0 as wExpRemainFinal_Card,
			0 as wCommission, 0 as wCommissionCutoff, 
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRate ELSE null END)) as wFxRateCurrToHKD,
			max((CASE WHEN isnull(cd.wSettleCurrCode, '')<>'' THEN cu.wFxRateDivide ELSE null END)) as wFxRateDivideCurrToHKD,
			null as wCommissionCutoffHKD, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wBonusType ELSE '' END) as wBonusType, cd.wCondition, 
			(CASE WHEN cd.wBonusType = 'BONUS' THEN cd.wRollTranNo ELSE '' END) as wRollTranNo, 'D'
		From #sCommListDtl cd
			Left Join #sCurrList cu on cu.wTableType = cd.wTableType And cu.wCurr = cd.wCurr And cu.wToCurr = 'HKD'
		Where cd.wBonusType != ''
		Group by cd.wCompNo, cd.wAgentCodeIn, cd.wDnAgentCodeIn , cd.wCurr, cd.wCurrCodeLocal, cd.wFxRateCurrToLocal, cd.wFxRateDivideCurrToLocal,
				 cd.wBonusType, cd.wCondition, cd.wRollTranNo, cu.wFxRate, cu.wFxRateDivide
		
--select * from #sCommListDtl order by wBonusType
--select * from #sMthEndLst order by wTranType, wBonusType;return;
--Select * From #sExpList c Where wFreeExp='Y' And round(c.wExpShare - c.wExpShareSettle,0) < 0
--		And wAgentCodeIn='1000010299'
--Select * From #sCommList c Where wAgentCodeIn='1000010299' 
/********************/
--return

    ---------------------------------------------------------------------------------	
	SET @sCurDateTime = getdate();
	Set @sSettleTranNo = CAST(@sCompNoMain as nvarchar(2)) + '_' + @pYearMth + '_M' + @pLineGrp; 

	---------------------------------
    -- Create Record or Preview
	DECLARE @sBeginTranCount INT
	if (@pCreateRec = 'Y') begin				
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
				--- Create eSettleTranDtl
				Select @sRecCount = count(*)+1 from #sMthEndLst;
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtl', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'SETTLE', @sRecCount, @sRID, @sStartRID
				---
				Insert into eSettleTranDtl
						(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
						 wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						 wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, 
						 wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						 wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						 wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt)
					Select @sStartRID +wRowId, 
						 @sCompNoMain, @sCageCodeIn, @sSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3', 'M', e.wCompNo, e.wAgentCodeIn, wDnAgentCodeIn, 
						 wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						 wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, 
						 wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
						 wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, 
						 (wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, 
						 wCommission, wCommissionCutoff, 0 as wDrinkGrp, null as wSettleLevel, 
						 wTranType, 'O' as wStatus, @pLineGrp as wSettleLineGrp, wBonusType, wCondition, @pLocationGrp as wLocationGrp, 
						 wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						 wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, @pUpdBy, @sCurDateTime as wUpdDt
					From #sMthEndLst e
						Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
					Where m.wAgentCodeIn Not In 
						(select wAgentCodeIn from #sAgentUnShowList)
					--Order by wRowId
					--Update eSettleTranDtl set wSettleTranNo=RowID Where wCompNo=@sCompNoMain And wYearMth= @pYearMth And wSettleTranNo='';		
				------- Update Drink Group
				Update eSettleTranDtl Set wDrinkGrp=c.wDrinkGrp From eSettleTranDtl s
					inner join mCompany c on c.wCompNo = s.wSettleCompNo
					Where wSettleTranNo = @sSettleTranNo
				------- Update Level (99 - 其他戶口, 98-獎金)
				Update eSettleTranDtl Set wSettleLevel=0
					Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wAgentCodeIn=wDnAgentCodeIn
				Update s Set wSettleLevel= lv.wAgentLevel
					FRom eSettleTranDtl s
					inner join 
						(Select wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel From eSettleItemSetLevel v Where
							v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
						 as lv on lv.wLvlAgentCodeIn=s.wAgentCodeIn And lv.wAgentCodeIn=s.wDnAgentCodeIn
					Where wSettleTranNo = @sSettleTranNo And wTranType='D' And s.wAgentCodeIn<>s.wDnAgentCodeIn
				--- 獎金類: 轉C 及 獎金
				IF @sHaveBonusIOU = 'Y' begin			
					Update eSettleTranDtl Set wSettleLevel=98
						Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
				end
				-------------------------------------------------------------------------------------
				--- Create eSettleTran 	
				Select @sRecCount = count(distinct wAgentCodeIn)+1 From eSettleTranDtl
									Where wTranType='H' And wSettleTranNo=@sSettleTranNo;	
				EXEC spaGetRowID @sCompNoMain, 'eSettleTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)		
				---
				Insert into eSettleTran
					( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, 
					  wAgentCodeIn, wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, 
					  wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, 
					  wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, 
					  wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 
					  wStatus, wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wSettleLineGrp, wLocationGrp, 
					  wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
					  wCommissionCutoffHKD, wUpdBy, wUpdDt, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt)
					select @sStartRID +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)), 
							@sCompNoMain, @sCageCodeIn, @sSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3','M',					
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
							null as wPaidBy, null as wPaidDt, @pLineGrp as wSettleLineGrp, @pLocationGrp, 
							SUM(isnull(sd.wCurTotExp_Org,0)), SUM(isnull(sd.wCurTotExp_CardOrg,0)), MAX(isnull(sd.wCurTotExpFxRate,0)), 
							SUM(isnull(sd.wGlobalPoint_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InForeignCurr,0)), @pGlobalPointFxRate as wGlobalPointFxRateToLocal,
							SUM(sd.wCommissionCutoffHKD), MAX(sd.wUpdBy), MAX(sd.wUpdDt), null as wCentralUpdBy, null as wAuthBy, null as wIVRAuthBy, null as wIVRAuthDt
						From eSettleTranDtl sd
						Where sd.wTranType='H' And sd.wSettleTranNo=@sSettleTranNo
						Group by sd.wAgentCodeIn

				-------------------------------------------------------------------------------------
				--- Create IOU Bonus (eIOUBonusDtl)
				-- Keep - 扣起 Bonus, PayBack - 補回上月扣起之Bonus
				IF @sHaveBonusIOU = 'Y' begin
					-- Add Bonus to IOUBonus Table (include the bonus keep before and get at this month)
					Insert into eIOUBonusDtl
							(wCompNo, wRollTranNo, wYearMth_Create, wAgentCodeIn_Gain, wRolling, wComm_Cash, wComm_IOU, wComm_Share, wComm_CIOU, 
							  wPartialPercentage, wCommGain_Cash, wCommGain_IOU, wCommGain_Share, wCommGain_CIOU, wYearMth_Complete, wSettleTranNo, 
							  wType, wStatus, wCurrCode, wFxRate, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wUpdBy, wUpdDt)
						Select @sCompNoMain, m.wRollTranNo, @pYearMth, m.wAgentCodeIn , 
								(m.wC_Roll+m.wS_Roll+m.wI_Roll+m.wCI_Roll) as wRolling, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm, 
								b.wPartialPercentage, m.wC_Comm, m.wI_Comm, m.wS_Comm, m.wCI_Comm,  
								(CASE WHEN m.wCondition = 'KEEP' THEN '' ELSE @pYearMth END) as wYearMth_Complete, @sSettleTranNo,
								m.wBonusType, (CASE WHEN m.wCondition = 'KEEP' or m.wCondition='PAYBACK' THEN m.wCondition ELSE 'C' END) as wStatus,
								'HKD', isnull(wFxRateCurrToHKD,1), wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
								@pUpdBy, @sCurDateTime					
						From #sMthEndLst_Bonus m
							Left Join
								(Select wRollTranNo, min(wPartialPercentage) as wPartialPercentage From #sRollList_Bonus Group by wRollTranNo) b 
							on b.wRollTranNo = m.wRollTranNo
						Where m.wBonusType != ''
					-- Set BonusDtl status from 'KEEP' to 'KEEP_C' if the keep bonus get at this month
					Update bd Set wStatus = 'KEEP_C' 
						From eIOUBonusDtl bd inner join eIOUBonus b on b.wRollTranNo = bd.wRollTranNo
					Where bd.wStatus='KEEP' And b.wCompleteYear + b.wCompleteMonth = @pYearMth
				end
				-------------------------------------------------------------------------------------
				--- Create BF Expense (eBFTran - wItemGrp='BFEXP')
				--- Add BF Normal Expense
				SET @sRecCount = (Select distinct count(wagentcodein) From #sMthEndLst 
								  Where wExpRemainFinal_Normal > 0) -- And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList))				
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							@sCompNoMain, @sCageCodeIn, CAST(@sCompNoMain as nvarchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', @sLocationCurrCode, 
							max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) as wFxRate, 
							ROUND(sum(wExpRemainFinal_Normal),0) as wInAmt, 0 as wOutAmt, '' as wExpirePeriod, '' as wActionType, 'BFEXP', @pYearMth + N'月結' as wRemark, 
							@sSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(@sCompNoMain as nvarchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) * ROUND(sum(wExpRemainFinal_Normal),0) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, '', @pUpdBy, @sCurDateTime
					From #sMthEndLst 
					Where wExpRemainFinal_Normal > 0 --And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList)
					Group by wAgentCodeIn

				--- Add BF Card Expense	
				Select @sRecCount = (Select distinct count(wagentcodein) From #sMthEndLst 
									 Where wExpRemainFinal_Card > 0) -- And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList))
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							@sCompNoMain, @sCageCodeIn, CAST(@sCompNoMain as nvarchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', @sLocationCurrCode, 
							max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) as wFxRate, 
							ROUND(sum(wExpRemainFinal_Card),0) as wInAmt, 0 as wOutAmt, '' as wExpirePeriod, '' as wActionType, 'BFEXP', @pYearMth + N'月結' as wRemark, 
							@sSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(@sCompNoMain as nvarchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							max((CASE WHEN @pGlobalPointFxRate is null THEN isnull(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) * ROUND(sum(wExpRemainFinal_Card),0) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, 'UO', @pUpdBy, @sCurDateTime
					From #sMthEndLst 
					Where wExpRemainFinal_Card > 0 --And wAgentCodeIn Not In (select wAgentCodeIn from #sAgentUnShowList)
					Group by wAgentCodeIn

				---
				Update eBFTran set wTranNo = RowID Where wCompNo=@sCompNoMain And SUBSTRING(wPeriodCodeIn,4,6)= @pYearMth 
								And wTranNo='' And wActionType ='' And wItemGrp='BFEXP' ;		
				-------------------------------------------------------------------------------------		
				--- Create BF Expense Settle (eBFTran - wItemGrp='BFEXP')			
				Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output;		
				SET @sStartRID = @sRID - (@sRecCount-1)	
		--select @sRecCount, @sRID, @sStartRID
				Update s  set wSettleRID = s1.wRecRID
					From #sBFExp s Left Join 
						(Select wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) as wRecRID
						 From #sBFExp Where wBFExpSettle >0) as s1 on s1.wRID = s.wRID; 
		--select 'BFEXPSET', @sRecCount, @sRID, @sStartRID
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select wSettleRID, 
							e.wCompNo, cg.wCageCodeIn, CAST(e.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', wCurrCode, wFxRate, 0 as wInAmt, wBFExpSettle as wOutAmt,
							'' as wExpirePeriod, 'ADJ' as wActionType, 'BFEXP', @pYearMth + N'月結佣回' as wRemark, @sSettleTranNo,
							0 as wTotSetAmt, null as wLastSettleDate, CAST(e.wCompNo as nvarchar(2)) +'_' + @pYearMth + '_00',
							'O', 0 as wInAmtHKD, (wBFExpSettle * wFxRate) as wOutAmtHKD, 0 as wTotSetAmtHKD, @pUpdBy, @sCurDateTime										
					From #sBFExp e Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo
					Where wBFExpSettle >0
					--Order by wSettleRID
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo=@sSettleTranNo And wTranNo=''	
									And wActionType ='ADJ' And wItemGrp='BFEXP';				
				--- Create eBFTranSettle Record
				Select @sRecCount = count(*)+1 From #sBFExp Where wBFExpSettle >0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wCurrCode, wFxRate, wAmountHKD)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							e.wCompNo, cg.wCageCodeIn, e.wBFExpRID, e.wSettleRID, e.wBFExpSettle, @pUpdBy, @sCurDateTime,
							e.wCurrCode, e.wFxRate, (e.wBFExpSettle * e.wFxRate) as wAmountHKD					
					From #sBFExp e Left Join #sLocCompList cg on cg.wCompNo = e.wCompNo 
					Where wBFExpSettle >0;
				--- Update Header base on wBFExpRID
				Update e Set wTotSetAmt = wTotSetAmt + b.wBFExpSettle, wLastSettleDate = @sSettleDate,
							 wTotSetAmtHKD = (wTotSetAmt + b.wBFExpSettle) * e.wFxRate,
							 wStatus = (CASE WHEN wTotSetAmt + b.wBFExpSettle = wInAmt THEN 'C' ELSE 'O' END)
					From eBFTran e Left Join #sBFExp b on b.wBFExpRID = e.RowID 
					Where b.wBFExpRID is not null					
				-------------------------------------------------------------------------------------		
				--- Create BF Drink (eBFTran - wItemGrp='DRINK')
				Select @sRecCount = count(*)+1 From 
								(Select distinct wCompNo, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
								  From #sCommList 
								 Where (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
									And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0) a;						 
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'BFDRINK', @sRecCount, @sRID, @sStartRID
				---
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', wAgentCodeIn, '', @sLocationCurrCode as wCurrCode, max(isnull(wFxRateCurrToHKD,1)) as wFxRate,
							ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) as wInAmt, 0 as wOutAmt,
							(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod, 
							'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, @sSettleTranNo, 0,
							null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							ROUND(sum(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * max(isnull(wFxRateCurrToHKD,1)) as wInAmtHKD,
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD,
							@pUpdBy, @sCurDateTime
					From #sCommList c Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo
					Where (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
						  And round(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0
					Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
					--Order by wAgentCodeIn
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo=@sSettleTranNo And wTranNo='' 
											And wActionType ='' And wItemGrp='DRINK';
				-------------------------------------------------------------------------------------		
				--- Create BF Drink (Free Expense) (eBFTran - wItemGrp='DRINK')
				Select @sRecCount = count(*)+1 From 
								(Select distinct wCompNo, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
								  From #sExpList Where wFreeExp='Y' And round(wExpShare - wExpShareSettle,0) < 0
										And (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)) a;						 
				EXEC spaGetRowID @sCompNoMain, 'eBFTran', @sRecCount, @rtn = @sRID output ;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--select 'BFDRINK', @sRecCount, @sRID, @sStartRID				
				---	
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), 
							c.wCompNo, cg.wCageCodeIn, CAST(c.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
							@sCurDateTime, '', c.wAgentCodeIn, '', @sLocationCurrCode as wCurrCode, max(isnull(cu.wFxRate,1)) as wFxRate,
							ROUND(sum(wExpShare - wExpShareSettle)* -1,0) as wInAmt, 0 as wOutAmt,
							(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) as wExpirePeriod, 
							'' as wActionType, 'DRINK', @pYearMth + N'月結' as wRemark, @sSettleTranNo, 0 as wTotSetAmt,
							null as wLastSettleDate,  CAST(c.wCompNo as varchar(2)) +'_' + @sNextYearMth + '_00', 'O' as wStatus, 
							ROUND(sum(wExpShare - wExpShareSettle)* -1,0) * max(isnull(cu.wFxRate,1)) as wInAmt, 
							0 as wOutAmtHKD, 0 as wTotSetAmtHKD, @pUpdBy, @sCurDateTime
					From #sExpList c Left Join #sLocCompList cg on cg.wCompNo = c.wCompNo 
						Left Join #sCurrList cu on cu.wTableType = '' And cu.wCurr = @sLocationCurrCode And cu.wToCurr = 'HKD'
					Where wFreeExp='Y' And round(c.wExpShare - c.wExpShareSettle,0) < 0
						And (wDrinkShareExpirePeriod > @pYearMth or wDrinkNonShareExpirePeriod > @pYearMth)
					Group by c.wCompNo, cg.wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
					--Order by wAgentCodeIn
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo=@sSettleTranNo And wTranNo='' 
													And wActionType ='' And wItemGrp='DRINK';
				-------------------------------------------------------------------------------------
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
				Insert into eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, 
						  wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, 
						  wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, 
						  wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
					Select wSettleRID, 
							d.wCompNo, cg.wCageCodeIn, CAST(d.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', @sSettleDate, '3',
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
							@sSettleTranNo, 0 as wTotSetAmt, null as wLastSettleDate, CAST(d.wCompNo as varchar(2)) +'_' + @pYearMth + '_00', 'O', 
							0 as wInAmtHKD, (round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1) * d.wFxRate) as wOutAmt,
							0 as wTotSetAmtHKD,	@pUpdBy, @sCurDateTime
					From #sBFDrinkList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo
					Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0
					--Order by wSettleRID;		
				---
				Update eBFTran set wTranNo = RowID Where wSettleTranNo=@sSettleTranNo And wTranNo='' 
										And wActionType ='ADJ' And wItemGrp='DRINK';				
				--- Create eBFTranSettle Record
				Select @sRecCount = count(*)+1 From #sBFDrinkList Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				EXEC spaGetRowID @sCompNoMain, 'eBFTranSettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wCurrCode, wFxRate, wAmountHKD)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							d.wCompNo, cg.wCageCodeIn, wBFDrinkRID, wSettleRID, 
							round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * isnull(d.wPointFxRate,1) / d.wDeductRatio, 0, 1) as wAmount,
							@pUpdBy, @sCurDateTime, d.wCurrCode, d.wFxRate,
							(round((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wPointFxRate / d.wDeductRatio, 0, 1) * d.wFxRate) as wAmountHKD
					From #sBFDrinkList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo
					Where wBFDrinkShareSettle >0 or wBFDrinkNonShareSettle > 0;
				--- Update Header base on wBFExpRID
				Update e Set wTotSetAmt = wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wPointFxRate / b.wDeductRatio, 0, 1)), 
							 wTotSetAmtHKD = (wTotSetAmt + (round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wPointFxRate / b.wDeductRatio, 0, 1))) * e.wFxRate, 
							 wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt + 
									round((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wPointFxRate / b.wDeductRatio, 0, 1) = wInAmt THEN 'C' ELSE 'O' END)
					From eBFTran e Left Join #sBFDrinkList b on b.wBFDrinkRID = e.RowID 
					Where b.wBFDrinkRID is not null				
				-------------------------------------------------------------------------------------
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
				Insert into eIOUPenalty
					(RowID, wCompNo, wCageCodeIn, wDate, wShift, wCurDateTime, wPeriodCodeIn, wTranNo, wAgentCodeIn, wCurrCode, wFxRate, 
					 wInAmt, wInAmtHKD, wOutAmt, wOutAmtHKD, wSettleTranNo, wTotSettleAmt, wTotSettleAmtHKD, wItemType, wRemark, wActionType, wLastSettleDate, 
					 wUpdBy, wUpdDt, wRefNo, wIOURid, wCreateDate, wAmount, wAmountHKD, wCreditDays, wPenaltyStartDate, wBFRemain, wBFRemainHKD, wRtnAmt, wRtnAmtHKD,
					 wRtnDate, wPenaltyDays, wPenaltyRate, wCurPenalty, wCurPenaltyHKD, wRemainAmt, wRemainAmtHKD, wDisable_Permanent, wDisable_Current, 
					 wPenaltyRID, wSystem, wMType, wStatus, wSettleType)
					Select wSettleRID, d.wCompNo, cg.wCageCodeIn, @sSettleDate, '3', @sCurDateTime, 
							CAST(d.wCompNo as nvarchar(2)) +'_' + @pYearMth + '_00', '' as wTranNo, wAgentCodeIn, wCurrCode, wFxRate,
							0 as wInAmt, 0 as wInAmtHKD, wPenaltySettle as wOutAmt, (wPenaltySettle * wFxRate) as wOutAmtHKD,
							@sSettleTranNo, 0 as wTotSettleAmt, 0 as wTotSettleAmtHKD, '' as wItemType, 
							@pYearMth + N'月結' as wRemark, 'ADJ', null as wLastSettleDate, @pUpdBy, @sCurDateTime, '', d.wRID, 
							null as wCreateDate, 0 as wAmount, 0 as wAmountHKD, 0 as wCreditDays, null as wPenaltyStartDate, 0 as wBFRemain, 0 as wBFRemainHKD, 
							0 as wRtnAmt, 0 as wRtnAmtHKD, null as wRtnDate, 
							0 as wPenaltyDays, 0 as wPenaltyRate, 0 as wCurPenalty, 0 as wCurPenaltyHKD, 0 as wRemainAmt, 0 as wRemainAmtHKD,
							0 as wDisable_Permanent, 0 as wDisable_Current, 0 as wPenaltyRID, 'Y', wMType, 'O', 'ME'
					From #sPenaltyList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo 
					Where wPenaltySettle > 0	
					--Order by wSettleRID
				--- Create eIOUPenaltySettle Record
				Select @sRecCount = count(*)+1 From #sPenaltyList Where wPenaltySettle > 0
				EXEC spaGetRowID @sCompNoMain, 'eIOUPenaltySettle', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
				--- 
				Insert into eIOUPenaltySettle
						(RowID, wCompNo, wCageCodeIn, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wAmount, wAmountHKD, wType, wMType, wUpdBy, wUpdDt)
					Select @sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
							d.wCompNo, cg.wCageCodeIn, wPenaltyRID, wSettleRID, wCurrCode, wFxRate, wPenaltySettle, (wPenaltySettle * wFxRate), 'ME', d.wMType,
							@pUpdBy, @sCurDateTime					
					From #sPenaltyList d Left Join #sLocCompList cg on cg.wCompNo = d.wCompNo  
					Where wPenaltySettle > 0;
				--- Update Header base on wBFExpRID
				Update e Set wTotSettleAmt = wTotSettleAmt + wPenaltySettle, 
						 	 wTotSettleAmtHKD = (wTotSettleAmt + wPenaltySettle) * e.wFxRate, 
							 wLastSettleDate = @sSettleDate,  
							 wStatus = (CASE WHEN (wTotSettleAmt + wPenaltySettle) = wInAmt THEN 'C' ELSE 'O' END)
					From eIOUPenalty e Left Join #sPenaltyList b on b.wPenaltyRID = e.RowID 
					Where b.wPenaltyRID is not null			
			END
			----------------------------------------------------------------------------------------
			ELSE IF (@pCreateRec = 'Y' And @pTryRunMode != '0') BEGIN
--select @sCurDateTime
				Delete From eSettleTran_TryRun Where wSettleTranNo = @sSettleTranNo
				Delete From eSettleTranDtl_TryRun Where wSettleTranNo = @sSettleTranNo
				--- Create eSettleTranDtl_TryRun
				Select @sRecCount = count(*)+1 from #sMthEndLst;
				EXEC spaGetRowID @sCompNoMain, 'eSettleTranDtl_TryRun', @sRecCount, @rtn = @sRID output;
				SET @sStartRID = @sRID - (@sRecCount-1)
		--select 'SETTLE', @sRecCount, @sRID, @sStartRID
				--- Clear All Old transaction
				Delete From eSettleTranDtl_TryRun Where wSettleTranNo = @sSettleTranNo
				---
				Insert into eSettleTranDtl_TryRun
					(RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo, wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, 
						wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod,
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, wCurTotDrinkRemain, wDrinkRemain, 
						wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, wDrinkGrp, wSettleLevel, wTranType, wStatus, wSettleLineGrp, wBonusType, wCondition, 
						wLocationGrp, wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, wUpdBy, wUpdDt)
				Select @sStartRID +wRowId, 
						@sCompNoMain, @sCageCodeIn, @sSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3', 'M', e.wCompNo, e.wAgentCodeIn, wDnAgentCodeIn, 
						wTableType, wCurrCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
						wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll, wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, 
						wI_Comm, wI_Drink, wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wBFPenalty, 
						wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, 
						wDrinkToNextMonth, wDrinkToCash, wDrinkToCashRate, (wCurTotDrinkRemain_Share + wCurTotDrinkRemain_NonShare), wDrinkRemain, 
						wExpRemain, wExpRemainFinal_Normal, wExpRemainFinal_Card, wCommission, wCommissionCutoff, 0, null as wSettleLevel, 
						wTranType, 'O' as wStatus, @pLineGrp as wSettleLineGrp, wBonusType, wCondition, @pLocationGrp as wLocationGrp, 
						wCurTotExp_Org, wCurTotExp_CardOrg, wCurTotExpFxRate, wGlobalPoint_InHKD, wGlobalPointUse_InHKD, wGlobalPointUse_InForeignCurr, wGlobalPointFxRateToLocal,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommissionCutoffHKD, @pUpdBy, @sCurDateTime as wUpdDt
				From #sMthEndLst e
					Left Join mAgent m on m.wAgentCodeIn = e.wAgentCodeIn
				Where m.wAgentCodeIn Not In 
					(select wAgentCodeIn from #sAgentUnShowList)

				------- Update Drink Group
				Update eSettleTranDtl_TryRun Set wDrinkGrp=c.wDrinkGrp From eSettleTranDtl_TryRun s
					inner join mCompany c on c.wCompNo = s.wSettleCompNo
					Where wSettleTranNo = @sSettleTranNo
				------- Update Level (99 - 其他戶口, 98-獎金)
				Update eSettleTranDtl_TryRun Set wSettleLevel=0
					Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wAgentCodeIn=wDnAgentCodeIn
				Update s Set wSettleLevel= lv.wAgentLevel
					FRom eSettleTranDtl_TryRun s
					inner join 
						(Select wAgentCodeIn, wLvlAgentCodeIn, wAgentLevel From eSettleItemSetLevel v Where
							v.wEffectYearMth <= @pYearMth And (v.wExpireYearMth='' or v.wExpireYearMth>= @pYearMth))
							as lv on lv.wLvlAgentCodeIn=s.wAgentCodeIn And lv.wAgentCodeIn=s.wDnAgentCodeIn
					Where wSettleTranNo = @sSettleTranNo And wTranType='D' And s.wAgentCodeIn<>s.wDnAgentCodeIn
				--- 獎金類: 轉C 及 獎金
				IF @sHaveBonusIOU = 'Y' begin			
					Update eSettleTranDtl_TryRun Set wSettleLevel=98
						Where wSettleTranNo = @sSettleTranNo And wTranType='D' And wBonusType != '' And (wBonusType In ('BONUS') Or wC_Roll<>0)
				end
				-------------------------------------------------------------------------------------
				--- Create eSettleTran_TryRun
				Select @sRecCount = count(distinct wAgentCodeIn)+1 From eSettleTranDtl_TryRun
									Where wTranType='H' And wSettleTranNo=@sSettleTranNo;	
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
						wCommissionCutoffHKD, wUpdBy, wUpdDt, wCentralUpdBy, wAuthBy, wIVRAuthBy, wIVRAuthDt)
				select @sStartRID +(ROW_NUMBER() OVER (ORDER BY sd.wAgentCodeIn)), 
						@sCompNoMain, @sCageCodeIn, @sSettleTranNo, @pYearMth, @sSettleDate, @sCurDateTime, '3','M',					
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
						null as wPaidBy, null as wPaidDt, @pLineGrp as wSettleLineGrp, @pLocationGrp, 
						SUM(isnull(sd.wCurTotExp_Org,0)), SUM(isnull(sd.wCurTotExp_CardOrg,0)), MAX(isnull(sd.wCurTotExpFxRate,0)), 
						SUM(isnull(sd.wGlobalPoint_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InHKD,0)), SUM(isnull(sd.wGlobalPointUse_InForeignCurr,0)), @pGlobalPointFxRate as wGlobalPointFxRateToLocal,
						SUM(sd.wCommissionCutoffHKD), MAX(sd.wUpdBy), MAX(sd.wUpdDt), null as wCentralUpdBy, null as wAuthBy, null as wIVRAuthBy, null as wIVRAuthDt
					From eSettleTranDtl_TryRun sd
					Where wTranType='H' And wSettleTranNo=@sSettleTranNo
					Group by wAgentCodeIn
			END	
--select @sBeginTranCount
			--------------------------------------------------------------------
	-- Add Log when update
	declare @sOldAgentRid BIGINT,
			@sAgentCodeIn varchar(14),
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
	exec spa.WriteTableLog 10, '1000000001', @pAgentCodeIn, @sOldAgentRid, 'spqGetMthEndInfo', null, @sContentNew, 'u', 1000000000, @sUpdDt, 
								   @sLogRtnCode output, @sLogErrMsg output
		-------------------------------------------------------------------------------------	
			set @pRtnCode = 0
			set @pErrMessage = 'OK'
			IF (@sBeginTranCount = 0) 
				COMMIT;
				--ROLLBACK

		END TRY
		BEGIN CATCH
			DECLARE @error int, @message nvarchar(4000), @xstate int;
			SELECT @error = ERROR_NUMBER(), @message = ERROR_MESSAGE(), @xstate = XACT_STATE();
-- select 6, @error, @message    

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

	---------------------------------------------------------------------------------
	IF (@pTryRunMode = '0') BEGIN
		IF (@pTranType = 'H' And @pIsSummary='Y')
		BEGIN
			Select '' as wCompCName, m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
					'' as wDnAgentCode, '' as wDnAgentCName, '' as wDnAgentCode_Display, '' as wDnAgentCName, 0 as wCompNo, e.wAgentCodeIn, '' as wDnAgentCodeIn, 
					MAX(e.wCurrCode) as wCurrCode, MAX(e.wCurrCodeLocal) as wCurrCodeLocal, 
					MAX(e.wFxRateCurrToLocal) AS wFxRateCurrToLocal, MAX(e.wFxRateDivideCurrToLocal) AS wFxRateDivideCurrToLocal,  
					SUM(e.wC_Roll) as wC_Roll, SUM(e.wC_Comm) as wC_Comm , SUM(e.wC_Drink) as wC_Drink , 
					SUM(e.wS_Roll) as wS_Roll, SUM(e.wS_Comm) as wS_Comm , SUM(e.wS_Drink) as wS_Drink , 
					SUM(e.wI_Roll) as wI_Roll, SUM(e.wI_Comm) as wI_Comm , SUM(e.wI_Drink) as wI_Drink , 
					SUM(e.wCI_Roll) as wCI_Roll, SUM(e.wCI_Comm) as wCI_Comm , SUM(e.wCI_Drink) as wCI_Drink , 
					SUM(e.wBFDrink) as wBFDrink, SUM(e.wBFExp) as wBFExp , SUM(e.wBFExpDeduct) as wBFExpDeduct, SUM(e.wPenaltyDeduct) as wPenaltyDeduct,	
					SUM(e.wPenalty) as wPenalty, SUM(e.wBFPenalty) as wBFPenalty, SUM(e.wCurTotComm) as wCurTotComm , 
					SUM(e.wCurTotDrink) as wCurTotDrink , SUM(e.wCurTotExp_Org) as wCurTotExp_Org, SUM(e.wCurTotExp) as wCurTotExp, SUM(e.wCurTotExp_CardOrg) as wCurTotExp_CardOrg,
					SUM(e.wCurTotExp_Card) as wCurTotExp_Card, MAX(e.wCurTotExpFxRate) as wCurTotExpFxRate, 
					SUM(e.wCurTotDrinkRemain_Share) as wCurTotDrinkRemain_Share, SUM(e.wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain_NonShare, 
					SUM(e.wDrinkRemain) as wDrinkRemain, SUM(e.wDrinkToNextMonth) as wDrinkToNextMonth , SUM(e.wDrinkToCash) as wDrinkToCash, 
					SUM(e.wExpRemain) as wExpRemain, SUM(e.wExpRemainFinal_Normal) as wExpRemainFinal_Normal, SUM(e.wExpRemainFinal_Card) as wExpRemainFinal_Card, SUM(e.wCommission) as wCommission , 
					SUM(wCommissionCutoff) as wCommissionCutOff, MAX(e.wDrinkToCashRate) as wDrinkToCashRate, @pLocationGrp as wLocationGrp, 
					SUM(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD, SUM(e.wGlobalPointUse_InHKD) as wGlobalPointUse_InHKD, SUM(e.wGlobalPointUse_InForeignCurr) as wGlobalPointUse_InForeignCurr, 
					MAX(e.wGlobalPointFxRateToLocal) as wGlobalPointFxRateToLocal, 
					MAX(e.wFxRateCurrToHKD) as wFxRateCurrToHKD, MAX(e.wFxRateDivideCurrToHKD) as wFxRateDivideCurrToHKD, MAX(e.wCommissionCutoffHKD) as wCommissionCutoffHKD,
					'H' as wTranType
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
		ELSE
		BEGIN
			Select c.wCName as wCompCName, 
					m.wAgentCode as wAgentCode, m.wAgentCode_Display as wAgentCode_Display, m.wCName as wAgentCName,
					m1.wAgentCode as wDnAgentCode, m1.wAgentCode_Display as wDnAgentCode_Display, m1.wCName as wDnAgentCName, 
					e.wCompNo, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal,
					e.wC_Roll, e.wC_Comm , e.wC_Drink ,
					e.wS_Roll , e.wS_Comm , e.wS_Drink , e.wI_Roll , e.wI_Comm , e.wI_Drink , e.wCI_Roll , e.wCI_Comm ,
					e.wCI_Drink , e.wBFDrink , e.wBFExp , e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty , e.wBFPenalty ,
					e.wCurTotComm , e.wCurTotDrink , e.wCurTotExp_Org, e.wCurTotExp, e.wCurTotExp_CardOrg, e.wCurTotExp_Card, e.wCurTotExpFxRate,
					e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth , 
					e.wDrinkToCash, e.wExpRemain, e.wExpRemainFinal_Normal, e.wExpRemainFinal_Card, e.wCommission , wCommissionCutoff, 
					e.wDrinkToCashRate, @pLocationGrp as wLocationGrp, 
					e.wGlobalPoint_InHKD, e.wGlobalPointUse_InHKD, e.wGlobalPointUse_InForeignCurr, e.wGlobalPointFxRateToLocal,
					e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, e.wCommissionCutoffHKD,
					isnull(e.wTranType, 'H') as wTranType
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
					SUM(e.wC_Roll) as wC_Roll, 
					SUM(e.wC_Comm) as wC_Comm , SUM(e.wC_Drink) as wC_Drink , SUM(e.wS_Roll) as wS_Roll , 
					SUM(e.wS_Comm) as wS_Comm , SUM(e.wS_Drink) as wS_Drink , SUM(e.wI_Roll) as wI_Roll , 
					SUM(e.wI_Comm) as wI_Comm , SUM(e.wI_Drink) as wI_Drink , SUM(e.wCI_Roll) as wCI_Roll , 
					SUM(e.wCI_Comm) as wCI_Comm , SUM(e.wCI_Drink) as wCI_Drink , SUM(e.wBFDrink) as wBFDrink , 
					SUM(e.wBFExp) as wBFExp , SUM(e.wBFExpDeduct) as wBFExpDeduct, SUM(e.wPenaltyDeduct) as wPenaltyDeduct,	
					SUM(e.wPenalty) as wPenalty , SUM(e.wBFPenalty) as wBFPenalty, SUM(e.wCurTotComm) as wCurTotComm , 
					SUM(e.wCurTotDrink) as wCurTotDrink, SUM(e.wCurTotExp_Org) as wCurTotExp_Org , SUM(e.wCurTotExp) as wCurTotExp, SUM(e.wCurTotExp_CardOrg) as wCurTotExp_CardOrg,
					SUM(e.wCurTotExp_Card) as wCurTotExp_Card, MAX(e.wCurTotExpFxRate) as wCurTotExpFxRate,
					SUM(e.wCurTotDrinkRemain_Share) as wCurTotDrinkRemain_Share, SUM(e.wCurTotDrinkRemain_NonShare) as wCurTotDrinkRemain_NonShare, 
					SUM(e.wDrinkRemain) as wDrinkRemain, SUM(e.wDrinkToNextMonth) as wDrinkToNextMonth , SUM(e.wDrinkToCash) as wDrinkToCash, 
					SUM(e.wExpRemain) as wExpRemain, SUM(e.wExpRemainFinal_Normal) as wExpRemainFinal_Normal, SUM(e.wExpRemainFinal_Card) as wExpRemainFinal_Card , SUM(e.wCommission) as wCommission , 
					SUM(wCommissionCutoff) as wCommissionCutOff, MAX(e.wDrinkToCashRate) as wDrinkToCashRate, @pLocationGrp as wLocationGrp,
					SUM(e.wGlobalPoint_InHKD) as wGlobalPoint_InHKD, SUM(e.wGlobalPointUse_InHKD) as wGlobalPointUse_InHKD, SUM(e.wGlobalPointUse_InForeignCurr) as wGlobalPointUse_InForeignCurr, 
					MAX(e.wGlobalPointFxRateToLocal) as wGlobalPointFxRateToLocal, 
					MAX(e.wFxRateCurrToHKD) as wFxRateCurrToHKD, MAX(e.wFxRateDivideCurrToHKD) as wFxRateDivideCurrToHKD, MAX(e.wCommissionCutoffHKD) as wCommissionCutoffHKD,
					'H' as wTranType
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
	----
	set @pRtnCode = 0
	set @pErrMessage = 'OK'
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

	IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
		DROP TABLE #sCommListDtl
	IF OBJECT_ID('tempdb..#sExpList') IS NOT NULL
		DROP TABLE #sExpList
	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList
	IF OBJECT_ID('tempdb..#sShareList') IS NOT NULL
		DROP TABLE #sShareList
	IF OBJECT_ID('tempdb..#sDrinkCompareList') IS NOT NULL
		DROP TABLE #sDrinkCompareList
	IF OBJECT_ID('tempdb..#sCurrListTemp') IS NOT NULL
		DROP TABLE #sCurrListTemp
	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sSpecialSetting') IS NOT NULL
		DROP TABLE #sSpecialSetting
	IF OBJECT_ID('tempdb..#sAgentSettleAtHKDList') IS NOT NULL
		DROP TABLE #sAgentSettleAtHKDList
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
	IF OBJECT_ID('tempdb..#sPenaltyList') IS NOT NULL
		DROP TABLE #sPenaltyList
	IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL
		DROP TABLE #sBFDrinkList
	IF OBJECT_ID('tempdb..#sBFExp') IS NOT NULL
		DROP TABLE #sBFExp
	IF OBJECT_ID('tempdb..#sLineGrpLst') IS NOT NULL
		DROP TABLE #sLineGrpLst
	IF OBJECT_ID('tempdb..#sSettleSet') IS NOT NULL
		DROP TABLE #sSettleSet
	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst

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
