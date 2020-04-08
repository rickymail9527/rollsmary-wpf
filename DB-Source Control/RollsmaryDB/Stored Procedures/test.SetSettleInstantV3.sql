SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetSettleInstantV3]

	@pCompNo					INT,
 	@pCageCodeIn				VARCHAR(14),
	@pDate						DATETIME,
	@pShift						VARCHAR(1),
	@pYearMth					VARCHAR(6),
	@pAgentCodeIn				VARCHAR(14),
	@pLineGrp					NVARCHAR(10),
	@pShowType					VARCHAR(1),			-- Show (H)eader/(D)etails
	@pCreateRec					VARCHAR(1),			-- Y = (Yes) Write Trans to the Tables
	@pMode						NVARCHAR(1),		-- V = Preview, P = Print, X = Cancel Instant Transaction, C=Confirm Paid Commision, '' = Nothing  for Reporting
	@pSettleTranNo				VARCHAR(20),		-- if it has Settlement transaction
	@pUpdBy						BIGINT,
	@pDeductExpOpt				INT=3,				-- 0 = Deduct Share Expense, 1 = Deduct Non-Share Expense, 3 = Deduct All Type Expense, 9 = Do not Deduct any Type of Expense
	@pInstantCardCodeIn			VARCHAR(14)='',		-- ''= Run in Default Card , <>'' move Rolling to special AgentCodeIn	
	@pLocationGrp				VARCHAR(15) = '',	
	@pGlobalPointFxRate			NUMERIC(12,6)=0,	-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency
	@pCustomerRid				BIGINT,
	@pAuthBy					BIGINT,				-- 授權人RID	
	@pCounter					VARCHAR(2),
	@pRemark					NVARCHAR(100),
	@pSettleType				VARCHAR(2) = 'I',	-- I 即出 MI 月結即出 佣金不同
	@pHavePoint					VARCHAR(1),
	@pCurrLst					XML='',
	@pCommLst					XML=''	 			-- 指定場管, 可即出有關貨幣

	/*
		#1	Create Tmp Table
		#2	Insert Log Data
		#3	Convert XML to tmp table
		#4	Cancel Instant Transaction
		#5	Start 即出Process
		#6	Get ShareDrink Comp And Non-ShareDrink Comp
		#7	Set Deduct Priority Setting
		#8	Set Rules BY LocationGrp (Point, COMM)
		#9	BF Expense
		#10 Expense List
		#11 BF Drink
		#12 Get Rolling
		#13 Check B Play Instant Card
		#14 Set Comm Detail
		#15 地區扣減
			Step 01		-> negative Card Expense Clear positive card Expense
			Step 02		-> free expense (same AS Drink) - normal expense (if free expense remain, THEN change to drink)
			Step 02.1	-> Use BF Drink - 去扣 >> 前欠消費(Normal BF Expense)
			Step 03		-> BF Drink - Current Negative Drink
						-> BF Drink - normal expense
			Step 03.1	-> 用BF 積分扣 當月消費
			Step 03.2	-> deduct Non-Share Expense BY BF Share-Drink if nothing BF Non-Shrink
			Step 04		-> Now It will be SET to Zero (不可使用當月食津)
						-> Current Drink - Current Negative Drink
						-> Current Drink - normal expense
			Step 05		-> Clear Remain Free Drink
			Step 06		-> check (Free Expense + BF Drink + current) > card expense  OR NOT (Create Compare List)
			Step 07		-> Apply Deduct to Free Expense, BF Drink, Current Drink, Card expense base ON deduct List at step 06
			Step 08		-> Use Commission to deduct Remain Negative Drink, Remain Expense, BF Expense, Penalty
			Step 08.1	-> Process Deduct Expense (Use Comm)
			Step 08.2	-> Process Deduct BF Expense (Use Comm)  因直接用佣金扣減, 不理會(共用/不共用)
		#16 Insert MthEndList
		#17 Apply ExpSettle to detail of #sCommListDtlSum
		#18 Apply BFExpSettle to detail of #sCommListDtlSum
		#19 Update Commission Remain (ExpSettle, BFExpSettle)
		#20 Insert #sPointExpenseList

		-- Preview
	*/
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	--for dbml
	--/*
	--DECLARE @sRtn TABLE (
	--	wCompNoMain						INT,
	--	wYearMth						VARCHAR(6),
	--	wConfirm						INT,
	--	wCompCName						NVARCHAR(30),
	--	wAgentCode						NVARCHAR(20),
	--	wAgentCName						NVARCHAR(30),
	--	wDnAgentCode					NVARCHAR(20),
	--	wDnAgentCName					NVARCHAR(30),
	--	wCompNo							INT,
	--	wCageCodeIn						VARCHAR(14),
	--	wCageCName						NVARCHAR(30),
	--	wAgentCodeIn					VARCHAR(14),
	--	wDnAgentCodeIn					VARCHAR(14),
	--	wCurrCode						VARCHAR(3),
	--	w_TotalRoll						NUMERIC(18,4),
	--	wC_Roll							NUMERIC(18,4),
	--	wC_Comm							NUMERIC(18,4),
	--	wC_Drink						NUMERIC(18,4),
	--	wS_Roll							NUMERIC(18,4),
	--	wS_Comm							NUMERIC(18,4),
	--	wS_Drink						NUMERIC(18,4),
	--	wI_Roll							NUMERIC(18,4),
	--	wI_Comm							NUMERIC(18,4),
	--	wI_Drink						NUMERIC(18,4),
	--	wCI_Roll						NUMERIC(18,4),
	--	wCI_Comm						NUMERIC(18,4),
	--	wCI_Drink						NUMERIC(18,4),
	--	wMI_Roll						NUMERIC(18,4),
	--	wMI_Comm						NUMERIC(18,4),
	--	wMI_Drink						NUMERIC(18,4),
	--	wBFDrink						NUMERIC(18,4),
	--	wBFExp							NUMERIC(18,4),
	--	wBFExpDeduct					NUMERIC(18,4),
	--	wPenaltyDeduct					NUMERIC(18,4),
	--	wPenalty						NUMERIC(18,4),
	--	wBFPenalty						NUMERIC(18,4),
	--	wCurTotComm						NUMERIC(18,4),
	--	wCurTotDrink					NUMERIC(18,4),
	--	wCurTotExp						NUMERIC(18,4),
	--	wCurTotExp_Card					NUMERIC(18,4),
	--	wCurTotDrinkRemain_Share		NUMERIC(18,4),
	--	wCurTotDrinkRemain_NonShare		NUMERIC(18,4),
	--	wDrinkRemain					NUMERIC(18,4),
	--	wDrinkToNextMonth				NUMERIC(18,4),
	--	wDrinkToCash					NUMERIC(18,4),
	--	wDrinkPeriod					NUMERIC(18,4),
	--	wExpRemain						NUMERIC(18,4),
	--	wCommission						NUMERIC(18,4),
	--	wCommissionCutoff				NUMERIC(18,4),
	--	wTranType						VARCHAR(3),
	--	wCommRate						NUMERIC(18,6),
	--	wDrinkRate						NUMERIC(18,6),
	--	wInstCardCodeIn					VARCHAR(14),
	--	wInstCardCode					NVARCHAR(20),
	--	wInstCardCName					NVARCHAR(100),
	--	wExpCard2CodeIn					VARCHAR(14),
	--	wExpCard2Code					NVARCHAR(20),
	--	wExpCard2CName					NVARCHAR(100),
	--	wBFExpCardCodeIn				VARCHAR(14),
	--	wBFExpCardCode					NVARCHAR(20),
	--	wBFExpCardCName					NVARCHAR(100),
	--	wRtnStatus						NVARCHAR(MAX),
	--	wRtnSettleTran					NVARCHAR(100),
	--	wDrinkGrp						INT,
	--	wSettleLevel					INT,
	--	wCurDateTime					DATETIME2(7),
	--	wDeductExpOpt					INT,		
	--	wCurrCodeLocal					VARCHAR(3),
	--	wCommissionHKD					NUMERIC(18,4),
	--	wCommissionCutoffHKD			NUMERIC(18,4),
	--	wFxRateCurrToHKD				NUMERIC(12,6),
	--	wFxRateDivideCurrToHKD			NUMERIC(12,6),
	--	wGlobalPointFxRateToLocal		NUMERIC(12,6),
	--	wGlobalPoint_InHKD				NUMERIC(18,4),
	--	wGlobalPoint_InForeignCurr		NUMERIC(18,4),
	--	wLocationGrp					VARCHAR(15),
	--	wCustomerCName					NVARCHAR(30),
	--	wUpdDt							DATETIME2(7),
	--	wUpdBy							BIGINT,
	--	wCommDtl_Display				NVARCHAR(1000),
	--	wInstantCardCodeInBPlay			VARCHAR(14),
	--	wRpt_ItemCode					VARCHAR(20),
	--	wRpt_Macau_Share_HKD			NUMERIC(18,4),
	--	wRpt_Macau_Share_CNY			NUMERIC(18,4),
	--	wRpt_Macau_NonShare_HKD			NUMERIC(18,4),
	--	wRpt_Macau_NonShare_CNY			NUMERIC(18,4),
	--	wRpt_Philip_HKD					NUMERIC(18,4),
	--	wRpt_Philip_CNY					NUMERIC(18,4),
	--	wRpt_Philip_PHP					NUMERIC(18,4),
	--	wRpt_Philip_TWD					NUMERIC(18,4),
	--	wRpt_Aust_AUD					NUMERIC(18,4),
	--	wRpt_Aust_HKD					NUMERIC(18,4),
	--	wRpt_Aust_CNY					NUMERIC(18,4),
	--	wRpt_Korea_KRW					NUMERIC(18,4),
	--	wRpt_Korea_CNY					NUMERIC(18,4),		
	--	wRpt_Viet_HKD					NUMERIC(18,4),
	--	wRpt_Viet_CNY					NUMERIC(18,4),
	--	wCurrRateLst_Display			VARCHAR(1000),
	--	wHavePoint						VARCHAR(1)
	--)
	--SELECT * FROM @sRtn sr RETURN
	--*/

	-- #1 Create Tmp Table
	-- Curr table FROM XML
	CREATE TABLE #sCurrList
    (
		wCurr				VARCHAR(3),
		wFxRateDaily		NUMERIC(12,6) DEFAULT 0,
		wFxRateDivideDaily	NUMERIC(12,6) DEFAULT 0,
		wToCurr				VARCHAR(3)
    )

	-- Comm table FROM XML
	CREATE TABLE #sSettleCommLst
    (
		wCompNo				INT,
		wPlayType			VARCHAR(10),
		wChipCode			VARCHAR(10),
		wCurrCode			VARCHAR(3),
		wShowType			VARCHAR(10),
		wCommRate_C			NUMERIC(12,6) DEFAULT 0,
		wCommRate_S			NUMERIC(12,6) DEFAULT 0,
		wCommRate_I			NUMERIC(12,6) DEFAULT 0,
		wCommRate_CI		NUMERIC(12,6) DEFAULT 0,
		wCommRate_MI		NUMERIC(12,6) DEFAULT 0,
		wDrinkRate_C		NUMERIC(12,6) DEFAULT 0,
		wDrinkRate_S		NUMERIC(12,6) DEFAULT 0,
		wDrinkRate_I		NUMERIC(12,6) DEFAULT 0,
		wDrinkRate_CI		NUMERIC(12,6) DEFAULT 0,
		wDrinkRate_MI		NUMERIC(12,6) DEFAULT 0,		
		wDrinkGrp			INT,
		wSortSeq			INT
    )

	-- For agent lock use
	CREATE TABLE #sAgentLockLst
	(
		RowID				BIGINT,
		wAgentCodeIn		VARCHAR(14),
		wAgentCode_Display	NVARCHAR(60)
	)

	-- Current Still Running Rolling List, only void use
	CREATE TABLE #sRollTranOpenStatusList
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wAgentCodeIn		VARCHAR(14),
		wTranNo				VARCHAR(14),
		wRolling			NUMERIC(22,4),
		wType				VARCHAR(1),
		wRollingSettle		NUMERIC(22,4),		
		wChipCode			VARCHAR(10),
		wCurrCode			VARCHAR(3),
		wCardCode			NVARCHAR(5),
		wFxRate				NUMERIC(12,6),
		wShowType			VARCHAR(3),
		wPlayType			VARCHAR(10),
		wIsMthInterestRoll  CHAR(1),
		wIsLocalCapital		CHAR(1),
		wRefNoBPlay			VARCHAR(20),
		wRollTranDtlRID		BIGINT,
		wRoll_C				NUMERIC(22,4) default(0),
		wRoll_S				NUMERIC(22,4) default(0),
		wRoll_I				NUMERIC(22,4) default(0),
		wRoll_CI			NUMERIC(22,4) default(0),
		wRoll_MI			NUMERIC(22,4) default(0),
		wFxRateChip			NUMERIC(12,6) default(1),
		wTelbSessionID		VARCHAR(14) NULL
	)

	CREATE TABLE #sAgentRollLst
    (
        wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
        wAgentCodeIn			VARCHAR(14),
		wTranNo					VARCHAR(14),
		wChipCode				VARCHAR(10),
        wCurrCode				VARCHAR(3),
		wCardCode				NVARCHAR(5),
		wRollTypeCode			VARCHAR(5),
		wYearMth				VARCHAR(6),
        wRoll					NUMERIC(22,4) default 0,
		wCommRate				NUMERIC(12,6) default 0,
		wDrinkGrp				INT,
		wDrinkRate				NUMERIC(12,6) default 0,
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wRefNoBPlay				VARCHAR(20),
		wFxRate					NUMERIC(12,6),		
		wFxRateChip				NUMERIC(12,6) default 1,
		wTelbSessionID			VARCHAR(14) NULL,
		wIsEasyBet				VARCHAR(1)
    )

	-- Insert RollTran use
	CREATE TABLE #sRollTranDtl
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wTranNo				VARCHAR(14),
		wChipCode			VARCHAR(10),
		wCurrCode			VARCHAR(3),
		wCardCode			NVARCHAR(5),		
		wRolling			NUMERIC(22,4) default(0),
		wRoll_C				NUMERIC(22,4) default(0),
		wRoll_S				NUMERIC(22,4) default(0),
		wRoll_I				NUMERIC(22,4) default(0),
		wRoll_CI			NUMERIC(22,4) default(0),
		wRoll_MI			NUMERIC(22,4) default(0),
		wRemark				NVARCHAR(100),
		wSetType			NVARCHAR(5),
		wPeriodCodeIn		VARCHAR(20),
		wAgentCodeIn		VARCHAR(14),
		wCName				NVARCHAR(30),
		wLineGrp			NVARCHAR(10),
		wCageCName			NVARCHAR(30),
		wXML				NVARCHAR(2000),
		wFxRate				NUMERIC(12,6),
		wShowType			VARCHAR(3),
		wPlayType			VARCHAR(10),
		wIsMthInterestRoll	CHAR(1),
		wIsLocalCapital		CHAR(1),
		wFxRateRoll			NUMERIC(12,6),
		wRefNoBPlay			VARCHAR(20),
		wSortKey			INT default(99),		
		wGuidDateTime		DATETIME2(7) NULL,
		wGuid				VARCHAR(30) default(''),
		wFxRateChip			NUMERIC(12,6) default(1),
		wTelbSessionID		VARCHAR(14) NULL
	)

	-- Rolling List
	CREATE TABLE #sRollList
    (
        wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
        wAgentCodeIn			VARCHAR(14),
		wTranNo					VARCHAR(14),
		wChipCode				VARCHAR(10),
        wCurrCode				VARCHAR(3),
		wCardCode				NVARCHAR(5),
		wRollTypeCode			VARCHAR(5),
		wYearMth				VARCHAR(6),
        wRolling				NUMERIC(22,4) DEFAULT 0,
		wDrinkGrp				INT,
		wDrinkRate				NUMERIC(12,6) DEFAULT 0,
		wCommRate				NUMERIC(12,6) DEFAULT 0,	
    	wComm					NUMERIC(18,4) DEFAULT 0,
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wFxRate					NUMERIC(12,6),
		wRefNoBPlay				VARCHAR(20),		
		wFxRateChip				NUMERIC(12,6) DEFAULT 1,
		wTelbSessionID			VARCHAR(14) NULL,
		wIsEasyBet				VARCHAR(1)
    )

	-- For Checking
	CREATE TABLE #sTmpRollList
    (
        wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
        wAgentCodeIn			VARCHAR(14),
		wTranNo					VARCHAR(14),
		wChipCode				VARCHAR(10),
        wCurrCode				VARCHAR(3),
		wCardCode				NVARCHAR(5),
		wRollTypeCode			VARCHAR(5),
		wYearMth				VARCHAR(6),
        wRolling				NUMERIC(22,4) DEFAULT 0,
		wDrinkGrp				INT,
		wDrinkRate				NUMERIC(12,6) DEFAULT 0,
		wCommRate				NUMERIC(18,6) DEFAULT 0,
    	wComm					NUMERIC(18,4) DEFAULT 0,
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wFxRate					NUMERIC(12,6),
		wRefNoBPlay				VARCHAR(20),		
		wFxRateChip				NUMERIC(12,6) DEFAULT 1,
		wTelbSessionID			VARCHAR(14) NULL,
		wIsEasyBet				VARCHAR(1),
		wCommission_Agent  		NUMERIC(18,4),
		wCommission_Other  		NUMERIC(18,4),
		wAgentCodeIn_Share		VARCHAR(14),
		wSettleDrink			NUMERIC(18,4),
		wAgentCodeIn_Drink		VARCHAR(14)
    )

	-- Call SetRolling use
	CREATE TABLE #sRtnRollTranDtl
	(
		wRollTranDtlRid BIGINT
	)

	-- 好E投BE數舊Flow用
	CREATE TABLE #sEasyBetBPlayLst
	(
		RowID					BIGINT,
		wCompNo					INT,
		wRefNo					VARCHAR(20),
		wSessionID				BIGINT,
		wBPlayAgentCodeIn		VARCHAR(14),
		wCommRate				NUMERIC(18,6) default 0,
		wSettleCommission		NUMERIC(18,4) default 0
	)

	-- Comp List
	CREATE TABLE #sLocCompList
	(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wCName				NVARCHAR(30),
		wCageCName			NVARCHAR(30),
		wCurr				VARCHAR(3),
		wDrinkGrp			INT,
		wSortSeq			INT,
		wStatus				CHAR(1),
		wMain				SMALLINT,
		wNotForRolling		SMALLINT,
		wLocationGrp		VARCHAR(15),
		wLocationSet		VARCHAR(50)
	)

	-- UnShow Setting
	CREATE TABLE #sAgentUnShowList
    (
        wAgentCodeIn VARCHAR(14)
    )

	-- Deduct Priority Setting
	CREATE TABLE #sDeductPriorityList (
		wItemGrp			VARCHAR(10),
		wLocationGrp		VARCHAR(15),
		wDeductPriority		INT
	)

	-- Settle Priority - mSettleCurrPrioritySet
	CREATE TABLE #sSettleCurrPrioritySet
	(
		wType					VARCHAR(20),
		wLocationGrp_Source		VARCHAR(15),
		wLocationGrp_Target		VARCHAR(15),
		wCurrCode				VARCHAR(3),
		wPriority				INT DEFAULT 0,
		wPointRatio				NUMERIC(18, 4) DEFAULT 0
	)

	-- eBFTran Table - BFEXP
	CREATE TABLE #sBFExp
    (
		wRID					BIGINT IDENTITY(1,1) NOT NULL,
		wBFExpRID				BIGINT,
		wDrinkGrp				INT,
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
        wAgentCodeIn			VARCHAR(14),
		wCurrCode				NVARCHAR(5),
		wFxRate					NUMERIC(12,6) default 0,
        wBFExp					NUMERIC(18,4) default 0,
        wBFExpSettle			NUMERIC(18,4) default 0,
        wBFExpShare				NUMERIC(18,4) default 0,
        wBFExpNonShare			NUMERIC(18,4) default 0,
	    wBFExpShareSettle		NUMERIC(18,4) default 0,
        wBFExpNonShareSettle	NUMERIC(18,4) default 0,
        wSettleRID				BIGINT,
		wLocationGrp			VARCHAR(15),
		wDeductPriority			INT DEFAULT 0,
		wExpGroup				VARCHAR(10)	DEFAULT('')
    )

	-- eBFTran Table - Drink
	Create table #sBFDrinkList
    (
		wRID					BIGINT IDENTITY(1,1) NOT NULL,
		wBFDrinkRID				BIGINT,
		wLocationGrp			VARCHAR(15),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
        wAgentCodeIn			VARCHAR(14),
		wCurrCode				NVARCHAR(5),
		wFxRate					NUMERIC(12,6) default 0,
        wExpirePeriod			NVARCHAR(10),
        wBFDrinkShare			NUMERIC(18,4) default 0,
        wBFDrinkNonShare		NUMERIC(18,4) default 0,
        wBFDrinkShareSettle		NUMERIC(18,4) default 0,
        wBFDrinkNonShareSettle	NUMERIC(18,4) default 0,
        wBFDRinkShareToCash		NUMERIC(18,4) default 0,
        wBFDRinkNonShareToCash	NUMERIC(18,4) default 0 ,
        wDrinkGrp				NVARCHAR(10),
        wSettleRID				BIGINT,
		wAllowToUse				NVARCHAR(1),
		wDrinkCurr				NVARCHAR(10),
		wGlobalUse				SMALLINT,
		wPointFxRate			NUMERIC(12,6) default 0,
		wDeductRatio			NUMERIC(18,4) default 0,		--- 1.25 Ratio
		wBFDrinkShare_Org		NUMERIC(18,4) default 0,
        wBFDrinkNonShare_Org	NUMERIC(18,4) default 0,
		wSettleSeqNo			INT default 0,
		wCurFxRate				NUMERIC(12,6) default 0,
		wCurFxRateDivide		NUMERIC(12,6) default 0 ,
		wCurFxRate_InHKD		NUMERIC(12,6) default 0,
		wCurFxRateDivide_InHKD	NUMERIC(12,6) default 0,
		wPointType				VARCHAR(20) default(''),
		wPointTypeSeqNo			INT default(99)
    )

	-- eExpTran Table
	CREATE TABLE #sExpList -- include UO Exp
    (
		wRID						BIGINT IDENTITY(1,1) NOT NULL,
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
        wAgentCodeIn				VARCHAR(14),
        wAgentCode					NVARCHAR(20),
		wCardCodeIn					VARCHAR(14),
        wExpShare					NUMERIC(18,4) default 0,
        wExpNonShare				NUMERIC(18,4) default 0,
        wExpShareSettle				NUMERIC(18,4) default 0,
        wExpNonShareSettle			NUMERIC(18,4) default 0,
        wExpShareRemain				NUMERIC(18,4) default 0,
        wExpNonShareRemain			NUMERIC(18,4) default 0,
        wDrinkGrp					NVARCHAR(10),
        wExpGroup					NVARCHAR(10),
        wSubCard					NVARCHAR(1),
        wFreeExp					NVARCHAR(1),
        wDrinkShareExpirePeriod		NVARCHAR(6),
    	wDrinkNonShareExpirePeriod	NVARCHAR(6),
		wAllowToUse					NVARCHAR(1),
		wLocationGrp				VARCHAR(15),
		wCurrCode					VARCHAR(3),
		wSettleCurrCode				VARCHAR(3),
		wDeductPriority				INT default 0,
		wRequestAgentCodeIn			VARCHAR(14)
    )
	CREATE NONCLUSTERED INDEX IDX_EXPLIST_RID ON #sExpList (wRID)
	CREATE NONCLUSTERED INDEX IDX_EXPLIST_LOCGRP ON #sExpList (wLocationGrp)

	CREATE TABLE #sExpSettleDtlList
    (
		wRID					BIGINT IDENTITY(1,1) NOT NULL,
		wType					VARCHAR(20),
		wRefRID					BIGINT,
		wLocationGrp			VARCHAR(15),
		wLocationSet			VARCHAR(50) DEFAULT(''),
		wCurrCode				VARCHAR(3),
		wShareAmount			NUMERIC(18,4) DEFAULT(0),
		wNonShareAmount			NUMERIC(18,4) DEFAULT(0),
		wSettleRID				BIGINT,
		wSettleLocationGrp		VARCHAR(15),
		wSettleLocationSet		VARCHAR(50)	DEFAULT(''),
		wFxRateDaily			NUMERIC(12,6) DEFAULT(0),
		wDeductRatio			NUMERIC(18, 4) DEFAULT(0),
		wSettleCurrCode			VARCHAR(3),
		wShareSettleAmount		NUMERIC(18,4) DEFAULT(0),
		wNonShareSettleAmount	NUMERIC(18,4) DEFAULT(0)
    )

	-- 按金List
	CREATE TABLE #sExpDepositLst
	(
		RowID	BIGINT
	)

	CREATE TABLE #sDrinkCompareList
    (
		wAgentCodeIn	VARCHAR(14) PRIMARY KEY,
		wFreeExp		NUMERIC(18,4) DEFAULT 0,
		wBFDrink		NUMERIC(18,4) DEFAULT 0,
		wCurDrink		NUMERIC(18,4) DEFAULT 0,
		wCardExp		NUMERIC(18,4) DEFAULT 0,
		wDrinkConvert	NUMERIC(18,4) DEFAULT 0,
		wCardExpConvert NUMERIC(18,4) DEFAULT 0,
		wConvertDiff	NUMERIC(18,4) DEFAULT 0,
		wIsCardExpRule	VARCHAR(1),
		wDrinkDeduct	NUMERIC(18,4) DEFAULT 0,
		wCardExpDeduct	NUMERIC(18,4) DEFAULT 0,
		wLocationGrp	VARCHAR(15),
		wCurrCode		VARCHAR(3)
    )

	-- For INSERT / UPDATE table eSettleTranInstantDtlSum
	CREATE TABLE #uSettleTranInstantDtlSum
	(
		RowID						BIGINT, 
		wSettleTranNo				VARCHAR(20), 
		wAgentCodeIn				VARCHAR(14), 
		wTranType					VARCHAR(3), 
		wSettleCompNo				INT, 
		wRollType					VARCHAR(10), 
		wPlayType					VARCHAR(10), 
		wChipCode					VARCHAR(10), 
		wCurrCode					VARCHAR(3), 
		wCardCode					NVARCHAR(5), 
		wShowType					VARCHAR(10), 
		wRolling					NUMERIC(18,4), 
		wComm						NUMERIC(18,4), 
		wCommCutOff					NUMERIC(18,4), 
		wCommDiff					NUMERIC(18,4), 
		wExpDeduct					NUMERIC(18,4), 
		wBFExpDeduct				NUMERIC(18,4), 
		wReferRID					BIGINT, 
		wType						NVARCHAR(10), 
		wIsMthInterestRoll			CHAR(1), 
		wIsLocalCapital				CHAR(1), 
		wFxRate						NUMERIC(12,6), 
		wRefNoBPlay					VARCHAR(20), 
		wGuid						VARCHAR(30), 
		wItemCode					VARCHAR(20), 
		wRpt_Macau_Share_HKD		NUMERIC(18,4), 
		wRpt_Macau_Share_CNY		NUMERIC(18,4), 
		wRpt_Macau_NonShare_HKD		NUMERIC(18,4), 
		wRpt_Macau_NonShare_CNY		NUMERIC(18,4), 
		wRpt_Philip_HKD				NUMERIC(18,4), 
		wRpt_Philip_CNY				NUMERIC(18,4), 
		wRpt_Philip_PHP				NUMERIC(18,4), 
		wRpt_Aust_AUD				NUMERIC(18,4), 
		wRpt_Aust_HKD				NUMERIC(18,4), 
		wRpt_Aust_CNY				NUMERIC(18,4), 
		wRpt_Korea_KRW				NUMERIC(18,4), 
		wRpt_Korea_CNY				NUMERIC(18,4), 
		wPt_LocationGrp				VARCHAR(15), 
		wPt_CurrCode				VARCHAR(3), 
		wPt_ShareAmount				NUMERIC(18,4), 
		wPt_NonShareAmount			NUMERIC(18,4), 
		wPt_SettleLocationGrp		VARCHAR(15), 
		wPt_FxRateDaily				NUMERIC(12,6), 
		wPt_DeductRatio				NUMERIC(12,6), 
		wPt_SettleCurrCode			VARCHAR(3), 
		wPt_ShareSettleAmount		NUMERIC(18,4), 
		wPt_NonShareSettleAmount	NUMERIC(18,4), 
		wCC_ToAgentCodeIn			VARCHAR(14), 
		wCC_ToSettleCompNo			INT, 
		wCC_ToCurrCode				VARCHAR(3), 
		wCC_ToAmount				NUMERIC(18,4), 
		wCommOrg					NUMERIC(18,4), 
		wCommRate					NUMERIC(12,6), 
		wDrinkRate					NUMERIC(12,6), 
		wRpt_Viet_HKD				NUMERIC(18,4), 
		wRpt_Viet_CNY				NUMERIC(18,4), 
		wTelbSessionID				BIGINT, 
		wFxRateChip					NUMERIC(12,6), 
		wSettleCageCodeIn			VARCHAR(14), 
		wCC_ToSettleCageCodeIn		VARCHAR(14), 
		wRpt_Philip_TWD				NUMERIC(18,4)
	)

	CREATE TABLE #sCommList
    (
		wRID							BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
		wCompNo							INT,
		wCageCodeIn						VARCHAR(14),
    	wAgentCodeIn					VARCHAR(14),
		wChipCode						VARCHAR(10),
		wCurrCode						VARCHAR(3),
		wCardCode						VARCHAR(5),
		wRollTypeCode					VARCHAR(5),
		wCurrCodeLocal					VARCHAR(3) DEFAULT '',
		wFxRateCurrToLocal				NUMERIC(12,6) DEFAULT 0,
		wFxRateDivideCurrToLocal		NUMERIC(12,6) DEFAULT 0,
    	wRolling						NUMERIC(22,4) DEFAULT 0,
    	wCommOrg						NUMERIC(18,4) DEFAULT 0,
    	wDrinkShareOrg					NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShareOrg				NUMERIC(18,4) DEFAULT 0,
    	wComm							NUMERIC(18,4) DEFAULT 0,
    	wDrinkShare						NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShare					NUMERIC(18,4) DEFAULT 0,
    	wCommExpSettle					NUMERIC(18,4) DEFAULT 0,
    	wCommBFExpSettle				NUMERIC(18,4) DEFAULT 0,
    	wCommPenaltySettle				NUMERIC(18,4) DEFAULT 0,
    	wDrinkShareSettle				NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShareSettle			NUMERIC(18,4) DEFAULT 0,
    	wDrinkShare_NegativeRemain		NUMERIC(18,4) DEFAULT 0,
        wDrinkNonShare_NegativeRemain	NUMERIC(18,4) DEFAULT 0,
    	wDrinkToCash					NUMERIC(18,4) DEFAULT 0,
    	wDrinkShareExpirePeriod			VARCHAR(6),
    	wDrinkNonShareExpirePeriod		VARCHAR(6),
    	wDrinkGrp						INT,
		wAllowToUse						VARCHAR(1),
		wSettleCurrCode					VARCHAR(3) DEFAULT '',
		wFxRateCurrToHKD				NUMERIC(12,6),
		wFxRateDivideCurrToHKD			NUMERIC(12,6),
		wCommCurrToLocal_Org			NUMERIC(18,4) DEFAULT 0,
		wIsMthInterestRoll				CHAR(1),
		wIsLocalCapital					CHAR(1),
		wFxRateRoll						NUMERIC(12,6),
		wRefNoBPlay						VARCHAR(20),
		wLocationGrp					VARCHAR(15) DEFAULT(''),
		wSettleSeqNo					INT DEFAULT(99),
		wFxRateChip						NUMERIC(12,6) DEFAULT(1),
		wTelbSessionID					VARCHAR(14) NULL
    	UNIQUE Clustered (wCompNo, wAgentCodeIn, wRID)
    )
	CREATE NONCLUSTERED INDEX IDX_COMMLIST_LOCGRP ON #sCommList (wLocationGrp)

	CREATE TABLE #sCommListDtl
    (
		wRID						BIGINT IDENTITY(1,1) NOT NULL,
		wCompNo						INT,
		wCageCodeIn					VARCHAR(14),
    	wAgentCodeIn				VARCHAR(14),
    	wDnAgentCodeIn				VARCHAR(14),
		wChipCode					VARCHAR(10),
		wCurrCode					VARCHAR(3),
		wCardCode					NVARCHAR(5),
		wRollTypeCode				VARCHAR(5),
		wCurrCodeLocal				VARCHAR(3) DEFAULT '',
		wFxRateCurrToLocal			NUMERIC(12,6) DEFAULT 0,
		wFxRateDivideCurrToLocal	NUMERIC(12,6) DEFAULT 0,
    	wRolling					NUMERIC(22,4) DEFAULT 0,
    	wCommRate					NUMERIC(12,6) DEFAULT 0,		
    	wDrinkRate					NUMERIC(12,6) DEFAULT 0,		
    	wCommOrg					NUMERIC(18,4) DEFAULT 0,
    	wDrinkShareOrg				NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShareOrg			NUMERIC(18,4) DEFAULT 0,
    	wComm						NUMERIC(18,4) DEFAULT 0,
    	wDrinkShare					NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShare				NUMERIC(18,4) DEFAULT 0,
    	wDrinkGrp					INT,
		wSettleCurrCode				NVARCHAR(5) DEFAULT '',
		wFxRateCurrToHKD			NUMERIC(12,6),
		wFxRateDivideCurrToHKD		NUMERIC(12,6),
		wPlayType					VARCHAR(10),
		wShowType					VARCHAR(3),			
		wComm_A_Play				NUMERIC(18,4) DEFAULT 0,
		wComm_B_Play				NUMERIC(18,4) DEFAULT 0,
		wComm_BX_Play				NUMERIC(18,4) DEFAULT 0,
		wCommCurrToLocal_Org		NUMERIC(18,4) DEFAULT 0,
		wComm_A_Play_Org			NUMERIC(18,4) DEFAULT 0,
		wComm_B_Play_Org			NUMERIC(18,4) DEFAULT 0,
		wComm_BX_Play_Org			NUMERIC(18,4) DEFAULT 0,
		wIsMthInterestRoll			CHAR(1),
		wIsLocalCapital				CHAR(1),
		wFxRateRoll					NUMERIC(12,6),
		wRefNoBPlay					VARCHAR(20),		
		wFxRateChip					NUMERIC(12,6) DEFAULT 1,
		wTelbSessionID				VARCHAR(14) NULL
    )

	CREATE TABLE #sCommListDtlSum (
		wRID					INT	IDENTITY(1,1) NOT NULL,
		wAgentCodeIn			VARCHAR(14),
		wTranType				VARCHAR(3),
		wSettleCompNo			INT,
		wSettleCageCodeIn		VARCHAR(14),
		wRollType				VARCHAR(5),
		wPlayType				VARCHAR(10),
		wChipCode				VARCHAR(10),
		wCurrCode				VARCHAR(3),
		wCardCode				NVARCHAR(5),		-- 因有中文字 e.g. '組' 才用nvarchar
		wShowType				VARCHAR(3),
		wRolling				NUMERIC(18, 4) DEFAULT 0,
		wComm					NUMERIC(18, 4) DEFAULT 0,
		wCommCutOff				NUMERIC(18, 4) DEFAULT 0,
		wCommDiff				NUMERIC(18, 4) DEFAULT 0,
		wExpDeduct				NUMERIC(18, 4) DEFAULT 0,
		wBFExpDeduct			NUMERIC(18, 4) DEFAULT 0,
		wReferRID				BIGINT,
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wFxRateRoll				NUMERIC(12,6),
		wRefNoBPlay				VARCHAR(20),
		wCommOrg				NUMERIC(18, 4) DEFAULT 0,
		wGuid					VARCHAR(30) DEFAULT(''),
		wCommDtlOrg				NUMERIC(18, 4) DEFAULT 0,
		wCommRate				NUMERIC(12, 6) DEFAULT 0,
		wDrinkRate				NUMERIC(12, 6) DEFAULT 0,
		wFxRateChip				NUMERIC(12, 6) DEFAULT 1,
		wTelbSessionID			VARCHAR(14)
	)

	CREATE TABLE #sSettleSet
    (
		wCompNo			INT,
		wCageCodeIn		VARCHAR(14),
        wAgentCodeIn	VARCHAR(14),
        wDrinkPeriod	NUMERIC(18,4) DEFAULT 0,
        wDrinkStatus	VARCHAR(5)
    )

	CREATE TABLE #sMthEndLst
    (
		wRowId							INT IDENTITY(1,1) PRIMARY KEY,
    	wCompNo							INT,
		wCageCodeIn						VARCHAR(14),
    	wAgentCodeIn					VARCHAR(14) DEFAULT '',
    	wDnAgentCodeIn					VARCHAR(14) DEFAULT '',    	
		wChipCode						VARCHAR(10) DEFAULT '',
		wCurrCode						VARCHAR(3) DEFAULT '',
		wCardCode						NVARCHAR(5) DEFAULT '',
		wCurrCodeLocal					VARCHAR(3) DEFAULT '',
		wFxRateCurrToLocal				NUMERIC(12,6) DEFAULT 0,
		wFxRateDivideCurrToLocal		NUMERIC(12,6) DEFAULT 0,
    	wC_Roll							NUMERIC(22,4) DEFAULT 0,
    	wC_CommRate						NUMERIC(18,6) DEFAULT 0,
    	wC_DrinkRate					NUMERIC(18,6) DEFAULT 0,
    	wC_Comm							NUMERIC(18,4) DEFAULT 0,
    	wC_Drink						NUMERIC(18,4) DEFAULT 0,
		wS_Roll							NUMERIC(22,4) DEFAULT 0,
    	wS_CommRate						NUMERIC(18,6) DEFAULT 0,
    	wS_DrinkRate					NUMERIC(18,6) DEFAULT 0,
    	wS_Comm							NUMERIC(18,4) DEFAULT 0,
    	wS_Drink						NUMERIC(18,4) DEFAULT 0,
    	wI_Roll							NUMERIC(22,4) DEFAULT 0,
    	wI_CommRate						NUMERIC(18,6) DEFAULT 0,
    	wI_DrinkRate					NUMERIC(18,6) DEFAULT 0,
    	wI_Comm							NUMERIC(18,4) DEFAULT 0,
    	wI_Drink						NUMERIC(18,4) DEFAULT 0,
    	wCI_CommRate					NUMERIC(18,6) DEFAULT 0,
    	wCI_DrinkRate					NUMERIC(18,6) DEFAULT 0,
    	wCI_Roll						NUMERIC(22,4) DEFAULT 0,
    	wCI_Comm						NUMERIC(18,4) DEFAULT 0,
    	wCI_Drink						NUMERIC(18,4) DEFAULT 0,
		wMI_Roll						NUMERIC(22,4) DEFAULT 0,
    	wMI_CommRate					NUMERIC(12,6) DEFAULT 0,
    	wMI_DrinkRate					NUMERIC(12,6) DEFAULT 0,
    	wMI_Comm						NUMERIC(18,4) DEFAULT 0,
    	wMI_Drink						NUMERIC(18,4) DEFAULT 0,
    	wBFDrink						NUMERIC(18,4) DEFAULT 0,
    	wBFDrinkDeduct					NUMERIC(18,4) DEFAULT 0,
    	wBFExp							NUMERIC(18,4) DEFAULT 0,
        wBFExpDeduct					NUMERIC(18,4) DEFAULT 0,
        wPenaltyDeduct					NUMERIC(18,4) DEFAULT 0,
    	wPenalty						NUMERIC(18,4) DEFAULT 0,
        wBFPenalty						NUMERIC(18,4) DEFAULT 0,
    	wCurTotComm						NUMERIC(18,4) DEFAULT 0,
    	wCurTotDrink					NUMERIC(18,4) DEFAULT 0,
		wCurTotExp						NUMERIC(18,4) DEFAULT 0,
		wCurTotExp_Card					NUMERIC(18,4) DEFAULT 0,
		wCurTotDrinkRemain_Share		NUMERIC(18,4) DEFAULT 0,
		wCurTotDrinkRemain_NonShare		NUMERIC(18,4) DEFAULT 0,
		wDrinkRemain					NUMERIC(18,4) DEFAULT 0,
		wDrinkToNextMonth				NUMERIC(18,4) DEFAULT 0,
		wDrinkPeriod					NUMERIC(18,4) DEFAULT 0,
		wDrinkToCash					NUMERIC(18,4) DEFAULT 0,
		wExpRemain						NUMERIC(18,4) DEFAULT 0,
		wCommission						NUMERIC(18,4) DEFAULT 0,
		wCommissionCutoff				NUMERIC(18,4) DEFAULT 0,
		wGlobalPoint_InHKD				NUMERIC(18,4) DEFAULT 0,
		wGlobalPoint_InForeignCurr		NUMERIC(18,4) DEFAULT 0,
		wGlobalPointFxRateToLocal		NUMERIC(12,6) DEFAULT 0,
		wSettleCurrCode					VARCHAR(3) DEFAULT '',
		wFxRateCurrToHKD				NUMERIC(12,6),
		wFxRateDivideCurrToHKD			NUMERIC(12,6),
		wCommissionHKD					NUMERIC(12,6) DEFAULT 0,
		wCommissionCutoffHKD			NUMERIC(18,4) DEFAULT 0,
		wTranType						VARCHAR(3), --H: header, --D: Detail,
		wPlayType						VARCHAR(10),
		wCommission_Org					NUMERIC(18,4) DEFAULT 0,
		wIsMthInterestRoll				CHAR(1),
		wIsLocalCapital					CHAR(1),
		wFxRateRoll						NUMERIC(12,6),
		wRefNoBPlay						VARCHAR(20) NULL,
		wFxRateChip						NUMERIC(12,6) DEFAULT(1),
		wTelbSessionID					VARCHAR(14) NULL,
		wShowType						VARCHAR(10),
		UNIQUE CLUSTERED (wAgentCodeIn, wCompNo, wRowId)
    )

	CREATE TABLE #sPointExpenseList
	(
		wAgentCodeIn				VARCHAR(14),
		wRpt_ItemCode				VARCHAR(20) DEFAULT(''),
		wRpt_Macau_Share_HKD		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_Share_CNY		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_HKD		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_CNY		NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_HKD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_CNY				NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_PHP				NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_TWD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_AUD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_HKD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_CNY				NUMERIC(18,4) DEFAULT 0,
		wRpt_Korea_KRW				NUMERIC(18,4) DEFAULT 0,
		wRpt_Korea_CNY				NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_HKD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_CNY				NUMERIC(18,4) DEFAULT 0
	)


	CREATE TABLE #sInstantResult (
		wCompNoMain						INT,
		wYearMth						VARCHAR(6),
		wConfirm						INT,
		wCompCName						NVARCHAR(30),
		wAgentCode						NVARCHAR(20),
		wAgentCName						NVARCHAR(30),
		wDnAgentCode					NVARCHAR(20),
		wDnAgentCName					NVARCHAR(30),
		wCompNo							INT,
		wCageCodeIn						VARCHAR(14),
		wCageCName						NVARCHAR(30),
		wAgentCodeIn					VARCHAR(14),
		wDnAgentCodeIn					VARCHAR(14),
		wCurrCode						VARCHAR(3),
		w_TotalRoll						NUMERIC(18,4),
		wC_Roll							NUMERIC(18,4),
		wC_Comm							NUMERIC(18,4),
		wC_Drink						NUMERIC(18,4),
		wS_Roll							NUMERIC(18,4),
		wS_Comm							NUMERIC(18,4),
		wS_Drink						NUMERIC(18,4),
		wI_Roll							NUMERIC(18,4),
		wI_Comm							NUMERIC(18,4),
		wI_Drink						NUMERIC(18,4),
		wCI_Roll						NUMERIC(18,4),
		wCI_Comm						NUMERIC(18,4),
		wCI_Drink						NUMERIC(18,4),
		wMI_Roll						NUMERIC(18,4),
		wMI_Comm						NUMERIC(18,4),
		wMI_Drink						NUMERIC(18,4),
		wBFDrink						NUMERIC(18,4),
		wBFExp							NUMERIC(18,4),
		wBFExpDeduct					NUMERIC(18,4),
		wPenaltyDeduct					NUMERIC(18,4),
		wPenalty						NUMERIC(18,4),
		wBFPenalty						NUMERIC(18,4),
		wCurTotComm						NUMERIC(18,4),
		wCurTotDrink					NUMERIC(18,4),
		wCurTotExp						NUMERIC(18,4),
		wCurTotExp_Card					NUMERIC(18,4),
		wCurTotDrinkRemain_Share		NUMERIC(18,4),
		wCurTotDrinkRemain_NonShare		NUMERIC(18,4),
		wDrinkRemain					NUMERIC(18,4),
		wDrinkToNextMonth				NUMERIC(18,4),
		wDrinkToCash					NUMERIC(18,4),
		wDrinkPeriod					NUMERIC(18,4),
		wExpRemain						NUMERIC(18,4),
		wCommission						NUMERIC(18,4),
		wCommissionCutoff				NUMERIC(18,4),
		wTranType						VARCHAR(3),
		wCommRate						NUMERIC(18,6),
		wDrinkRate						NUMERIC(18,6),
		wInstCardCodeIn					VARCHAR(14),
		wInstCardCode					NVARCHAR(20),
		wInstCardCName					NVARCHAR(100),
		wExpCard2CodeIn					VARCHAR(14),
		wExpCard2Code					NVARCHAR(20),
		wExpCard2CName					NVARCHAR(100),
		wBFExpCardCodeIn				VARCHAR(14),
		wBFExpCardCode					NVARCHAR(20),
		wBFExpCardCName					NVARCHAR(100),
		wRtnStatus						NVARCHAR(MAX),
		wRtnSettleTran					NVARCHAR(100),
		wDrinkGrp						INT,
		wSettleLevel					INT,
		wCurDateTime					DATETIME2(7),
		wDeductExpOpt					INT,		
		wCurrCodeLocal					VARCHAR(3),
		wCommissionHKD					NUMERIC(18,4),
		wCommissionCutoffHKD			NUMERIC(18,4),
		wFxRateCurrToHKD				NUMERIC(12,6),
		wFxRateDivideCurrToHKD			NUMERIC(12,6),
		wGlobalPointFxRateToLocal		NUMERIC(12,6),
		wGlobalPoint_InHKD				NUMERIC(18,4),
		wGlobalPoint_InForeignCurr		NUMERIC(18,4),
		wLocationGrp					VARCHAR(15),
		wCustomerCName					NVARCHAR(30),
		wUpdDt							DATETIME2(7),
		wUpdBy							BIGINT,
		wCommDtl_Display				NVARCHAR(1000),
		wInstantCardCodeInBPlay			VARCHAR(14),
		wRpt_ItemCode					VARCHAR(20),
		wRpt_Macau_Share_HKD			NUMERIC(18,4),
		wRpt_Macau_Share_CNY			NUMERIC(18,4),
		wRpt_Macau_NonShare_HKD			NUMERIC(18,4),
		wRpt_Macau_NonShare_CNY			NUMERIC(18,4),
		wRpt_Philip_HKD					NUMERIC(18,4),
		wRpt_Philip_CNY					NUMERIC(18,4),
		wRpt_Philip_PHP					NUMERIC(18,4),
		wRpt_Philip_TWD					NUMERIC(18,4),
		wRpt_Aust_AUD					NUMERIC(18,4),
		wRpt_Aust_HKD					NUMERIC(18,4),
		wRpt_Aust_CNY					NUMERIC(18,4),
		wRpt_Korea_KRW					NUMERIC(18,4),
		wRpt_Korea_CNY					NUMERIC(18,4),		
		wRpt_Viet_HKD					NUMERIC(18,4),
		wRpt_Viet_CNY					NUMERIC(18,4),
		wCurrRateLst_Display			VARCHAR(1000),
		wHavePoint						VARCHAR(1)
	)
	
	DECLARE
		@sLogXML						XML,
		@sLock_XMLStr					XML,
		@sLock_ErrCode					INT,
		@sLock_ErrMsg					NVARCHAR(2000),
		@sLogProcessKey					NVARCHAR(128),
		@sBeginTranCount				INT,
		@sTestMode						VARCHAR(1) = 'I',
		@sRtnStatus						NVARCHAR(500) = '',
		@sMthEnd_ReadyPeriod			NVARCHAR(6),
		@sDocHandleCurrtLst				INT,
		@sDocHandleCommLst				INT,
		@sDefaultMainCompNo				INT,
		@sCompNoMain					INT,
		@sCageCodeInMain				VARCHAR(14),
		@sCompCName						NVARCHAR(30),
		@sCompCurrCode					VARCHAR(3),
		@sEnableSyncCRM					VARCHAR(1) = 'Y',
		@sIsOversea						VARCHAR(1),
		@sRollXMLDateTime				DATETIME2(7),
		@sAgentCode						NVARCHAR(20),
		@sAgentCName					NVARCHAR(30),
		@sUpLvlAgentCodeIn				VARCHAR(14),
		@sLineGrp						NVARCHAR(10),
		@sRollDtlRtnCode				INT,
		@sRollDtlErrMsg					NVARCHAR(2000),
		@sRollTranDtlRID				BIGINT,
		@sRollTranRID					BIGINT,
		@sRollDtlXML					XML,
		@cuXML							NVARCHAR(2000),
		@vSync_ErrCode					INT,
		@vSync_ErrMsg					NVARCHAR(200),
		@sSettleTranNo					VARCHAR(20),
		@sIsDeductExpByComm				VARCHAR(1),
		@sCheckAmt						NUMERIC(18,4),
		@sCurrRateLst					VARCHAR(1000),
		@sCommByCurrLst					VARCHAR(1000),
		@sMaxComm_CompNo				INT,
		@sCommission_Neg				NUMERIC(18,4),
		@sFirstCompNo_Share				INT,
		@sFirstCompNo_NonShare			INT,
		@sProcessType					NVARCHAR(100);

	
	SET @sLogProcessKey = CAST(newid() AS NVARCHAR(128));
	SET @sBeginTranCount = @@TRANCOUNT;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END);
	SET @sCageCodeInMain = (SELECT MIN(mc.wCageCodeIn) FROM dbo.mCage mc WHERE mc.wCompNo = @sCompNoMain);
	SET @sCompCName = (SELECT wCName FROM dbo.mCompany WHERE wCompNo=@sCompNoMain);
	SET @sCompCurrCode = (SELECT wCurrCode FROM dbo.mCompany WHERE wCompNo=@sCompNoMain);
	SET @sRollXMLDateTime = GETUTCDATE();
	SET @sIsOversea = dbo.fnIsOverseaLocation(NULL, @pLocationGrp);	-- if oversea, Rolling AND expense need NOT filter the yearMth

	-- Last Ready Period of Month End (綜合)
	SET @sMthEnd_ReadyPeriod = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'MTHEND_READYPERIOD' + (CASE WHEN @pLineGrp ='' THEN '' ELSE '_'+@pLineGrp END) AND wLocationGrp = 'ALL'), @pYearMth)

	-- Check 有冇消費, 要用佣金扣
	SET @sIsDeductExpByComm='N'

	-- Get Agent Info
	SELECT 
		@sLineGrp = wLineGrp, 
		@sAgentCode= wAgentCode, 
		@sAgentCName = wCName, 
		@sUpLvlAgentCodeIn = wUpLvlAgentCodeIn 
	FROM dbo.mAgent WITH (NOLOCK) 
	WHERE 
		wAgentCodeIn = @pAgentCodeIn 
		AND wType='AGENT'

	-- Get Comp List
	INSERT INTO #sLocCompList ( wCompNo, wCageCodeIn, wCName, wCageCName, wCurr, wDrinkGrp, wSortSeq, wStatus, wMain, wNotForRolling, wLocationGrp, wLocationSet )
	SELECT 
		m.wCompNo, 
		mc.wCageCodeIn, 
		m.wCName, 
		mc.wCName AS wCageCName,
		m.wCurrCode, 
		m.wDrinkGrp, 
		m.wSortSeq, 
		m.wStatus, 
		m.wMain, 
		m.wNotForRolling, 
		CASE WHEN m.wLocation = 'philip01' THEN 'philip02' ELSE m.wLocationGrp END, 
		CASE WHEN m.wLocation = 'philippines' THEN 'manila' ELSE m.wLocation END
	FROM dbo.mCompany m
	LEFT JOIN dbo.mCage mc 
		ON m.wCompNo = mc.wCompNo
	WHERE
		m.wCompNo NOT IN (62, 38) --撲克王, 晨麗撲克王
		AND m.wStatus = 'A'

	-- #2 Insert Log Data
	SELECT @sLogXML = (
		SELECT 
			@pCompNo AS wCompNo,
			@pCageCodeIn AS wCageCodeIn,
			'spa.SetSettleInstantV3' AS wPage,
			CONVERT(DATE, @pDate) AS wDate,
			dbo.fnUTC8Now() AS wCurDateTime,
			CONVERT(VARCHAR(1), @pShift) AS wShift,
			@pYearMth AS wYearMth,
			@pAgentCodeIn AS wAgentCodeIn,
			@pLineGrp AS wLineGrp,
			@pSettleType AS wSettleType,
			@pHavePoint AS wHavePoint,
			@pShowType AS wShowType,
			@pCreateRec AS wCreateRec,
			@pMode AS wMode,
			@pSettleTranNo AS wSettleTranNo,
			@pUpdBy AS wUpdBy,
			@pDeductExpOpt AS wDeductExpOpt,
			@pInstantCardCodeIn AS wInstantCardCodeIn,
			@pLocationGrp AS wLocationGrp,
			@pGlobalPointFxRate AS wGlobalPointFxRate,
			@pCustomerRid AS wCustomerRid,
			@pRemark AS wRemark,
			@pCounter AS wCounter,
			CAST(@pCurrLst AS NVARCHAR(MAX)) AS wCurrLst,
			CAST(@pCommLst AS NVARCHAR(MAX)) AS wCommLst,
			'' AS wTransferCentreDataSet	
	FOR XML RAW('Record'), ROOT('DataSet'));
	 
	IF (@sTestMode = 'N') BEGIN
		EXEC spa.SetSettleInstantLog @pXML = @sLogXML, @pActionType = 'I', @pMainCompNo = 10, @pNonceToken = NULL, @pErrCode = 0, @pErrMsg = N''
	END

	-- #3 Convert XML to tmp table
	IF (@pCurrLst IS NOT NULL) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrLst

		Insert INTO #sCurrList (wCurr, wFxRateDaily, wFxRateDivideDaily, wToCurr)
		SELECT	*
			FROM OPENXML (@sDocHandleCurrtLst,'CurrList/Curr', 2)
			WITH (
				wCurr VARCHAR(3), wFxRate NUMERIC(12,6), wFxRateDivide NUMERIC(12,6), wToCurr VARCHAR(3)
			)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
	END

	IF (@sTestMode = 'Y')
		SELECT '#sCurrList', * FROM #sCurrList scl

	IF (SELECT COUNT(*) FROM #sCurrList scl) = 0 BEGIN
		SET @sRtnStatus ='Missing Currency'
	END 


	IF (@pCommLst IS NOT NULL) AND cast(@pCommLst AS varchar(MAX))<>'' BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCommLst OUTPUT, @pCommLst

		Insert INTO #sSettleCommLst
				( wCompNo, wPlayType, wChipCode, wCurrCode, wShowType, wCommRate_C, wCommRate_S, wCommRate_I, wCommRate_CI,
					wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI, wDrinkRate_MI )			
		SELECT	wCompNo, wPlayType, wChipCode, wCurrCode, wShowType, ISNULL(wCommRate_C, 0), ISNULL(wCommRate_S, 0), ISNULL(wCommRate_I, 0), ISNULL(wCommRate_CI, 0),
				ISNULL(wCommRate_MI, 0), ISNULL(wDrinkRate_C, 0), ISNULL(wDrinkRate_S, 0), ISNULL(wDrinkRate_I, 0), ISNULL(wDrinkRate_CI, 0), ISNULL(wDrinkRate_MI, 0)
			FROM OPENXML (@sDocHandleCommLst, 'CommSetLst/CommSet', 2)
			WITH (
					wCompNo INT, wPlayType VARCHAR(10), wChipCode VARCHAR(10), wCurrCode VARCHAR(3), wShowType VARCHAR(10), 
					wCommRate_C NUMERIC(12,6), wCommRate_S NUMERIC(12,6), wCommRate_I NUMERIC(12,6), wCommRate_CI NUMERIC(12,6), wCommRate_MI numeric(12,6), 
					wDrinkRate_C NUMERIC(12,6), wDrinkRate_S NUMERIC(12,6), wDrinkRate_I NUMERIC(12,6), wDrinkRate_CI NUMERIC(12,6), wDrinkRate_MI NUMERIC(12,6)
			)
		EXEC sp_xml_removedocument @sDocHandleCommLst

		-- UPDATE showType A to ''
		UPDATE #sSettleCommLst
		SET wShowType = ''
		WHERE wShowType = 'A'

		-- UPDATE wDrinkGrp, wSortSeq
		UPDATE scl
		SET scl.wDrinkGrp = mc.wDrinkGrp, scl.wSortSeq = mc.wSortSeq
		FROM #sSettleCommLst scl
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = scl.wCompNo
		
	END

	SELECT * FROM #sSettleCommLst

	IF (@sTestMode = 'Y')
		SELECT '#sSettleCommLst', * FROM #sSettleCommLst scl


	-- Get Setting
	DECLARE 
		@sInstCardCodeIn				VARCHAR(14),
		@sInstCardCode					NVARCHAR(20),
		@sInstCardCName					NVARCHAR(100),
		@sExpCard2CodeIn				VARCHAR(14),
		@sExpCard2Code					NVARCHAR(20),
		@sExpCard2CName					NVARCHAR(100),
		@sBFExpCardCodeIn				VARCHAR(14),
		@sBFExpCardCode					NVARCHAR(20),
		@sBFExpCardCName				NVARCHAR(100),
		@pInstantCardCodeInBPlay		VARCHAR(14)


	-- #4 Cancel Instant Transaction
	IF @pMode ='X'		
	BEGIN
		DECLARE 
			@sVoidCurDateTime			DATETIME2(7),
			@sVoidSettleDate			DATETIME,
			@sVoidSettleSeqNo			NVARCHAR(6),
			@sVoidSettleTranNo			NVARCHAR(20),
			@sVoidYearMth				VARCHAR(6),
			@sVoidCompNoOrg				INT,
			@sVoidYearMthOrg			VARCHAR(6),
			@sVoidAgentCodeIn_Lock		VARCHAR(14),
			@sVoidToAgentCodeIn			VARCHAR(14),
			@sVoidToBPlayAgentCodeIn	VARCHAR(14),
			@sVoidCurrIsLocalCapital	VARCHAR(1),
			@sVoidIsLocalCapital		VARCHAR(1),
			@sVoidNewRollTranNo			VARCHAR(14),
			@sVoidNewRollRowID			BIGINT,
			@sVoidTmpKey				VARCHAR(50),
			@sVoidAgentCodeIn			VARCHAR(14),
			@sVoidRecCount				INT,
			@sVoidRID					BIGINT,
			@sVoidStartRID				BIGINT

		if ISNULL((SELECT COUNT(*) FROM dbo.eSettleTranInstant WITH (NOLOCK) WHERE wType='VOID' AND wSettleTranNo =@pSettleTranNo),0)>0
		BEGIN
			SET @sRtnStatus='FAIL'
			GOTO VoidErrorHandle
		END

		SET @sVoidCurDateTime =SYSDATETIME();
		SET @sVoidSettleDate = @pDate

		SELECT Top 1 @sVoidYearMth = SUBSTRING(wPeriodCodeIn,4,6) 
		FROM dbo.mSettlePeriod 
		WHERE 
			wCompNo=@sCompNoMain 
			AND wCageCodeIn = @sCageCodeInMain 
			AND (@pDate BETWEEN wStartDate AND wEndDate)

		EXEC spaGetInstantRefer @sCompNoMain, @rtn = @sVoidSettleSeqNo OUTPUT;
		SET @sVoidSettleTranNo = CAST(@sCompNoMain AS VARCHAR(2)) + '_' + CONVERT(NVARCHAR(8), @pDate,112) + '_' + @sVoidSettleSeqNo;
		

		SELECT	@sVoidCompNoOrg=wCompNo,
				@sVoidYearMthOrg=wYearMth,
				@sVoidAgentCodeIn_Lock=wAgentCodeIn,
				@sVoidToAgentCodein=wToAgentCodeIn,				
				@sVoidToBPlayAgentCodein=wToBPlayAgentCodeIn
		FROM dbo.eSettleTranInstant
		WHERE 
			wSettleTranNo = @pSettleTranNo
			AND wType = 'NORMAL'

		IF @sVoidYearMth<>@sVoidYearMthOrg
		BEGIN
			SET @sVoidYearMth=@sVoidYearMthOrg
			SELECT Top 1 @pDate=wEndDate FROM dbo.mSettlePeriod WHERE wCompNo = @sVoidCompNoOrg AND wYear + wMonth = @sVoidYearMth
			SET @pShift='3'
			SET @sVoidSettleDate = @pDate
		END

		INSERT INTO #sRollTranOpenStatusList
				( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRolling, wType, wRollingSettle, wChipCode, wCurrCode,
					wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wRollTranDtlRID,
					wRoll_C, wRoll_S, wRoll_I, wRoll_CI, wRoll_MI, wFxRateChip, wTelbSessionID )			
		SELECT 
			d.wCompNo, 
			d.wCageCodeIn, 
			d.wAgentCodeIn,
			d.wTranNo, 
			d.wRolling,
			'D' AS wType,
			d.wRolling AS wRollingSettle,
			h.wChipCode, 
			h.wCurrCode, 
			h.wCardCode, 
			d.wFxRate, 
			h.wShowType, 
			h.wPlayType, 
			d.wIsMthInterestRoll, 
			d.wIsLocalCapital, 
			h.wRefNoBPlay,
			d.RowID AS wRollTranDtlRID, 
			SUM(CASE WHEN ertdr.wRollTypeCode = 'C' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_C,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'S' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_S,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'I' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_I,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'CI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_CI,
			SUM(CASE WHEN ertdr.wRollTypeCode = 'MI' THEN ertdr.wRollRatio ELSE 0 END) AS wRoll_MI,			
			d.wFxRateChip, 
			h.wTelbSessionID
		FROM dbo.eRollTranDtl d WITH (NOLOCK)
		INNER JOIN eRollTran h WITH (NOLOCK) 
			ON h.wTranNo = d.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = d.RowID
		WHERE 
			d.wSettleInstantTranNo = @pSettleTranNo
			AND ertdr.wRollRatio <> 0
		GROUP BY
			d.wCompNo, 
			d.wCageCodeIn, 
			d.wAgentCodeIn,
			d.wTranNo, 
			d.wRolling,
			h.wChipCode, 
			h.wCurrCode, 
			h.wCardCode, 
			d.wFxRate, 
			h.wShowType, 
			h.wPlayType, 
			d.wIsMthInterestRoll, 
			d.wIsLocalCapital, 
			h.wRefNoBPlay,
			d.RowID,
			d.wFxRateChip, 
			h.wTelbSessionID

		;WITH cteRollTran AS (
			SELECT	
				ROW_NUMBER() OVER (ORDER BY wCompNo) AS wRowNo,
				r.wCompNo, r.wCageCodeIn, 
				CASE WHEN (r.wAgentCodein=@sVoidToAgentCodein AND ISNULL(wTelbSessionID, '')='')
					OR (r.wAgentCodein=@pAgentCodeIn AND ISNULL(r.wShowType,'')='' AND ISNULL(wTelbSessionID, '')='') THEN
					''
					ELSE 
					wTranNo END AS wTranNo,
				r.wRollingSettle*-1 AS wRolling,
				r.wRoll_C,
				r.wRoll_S,
				r.wRoll_I,
				r.wRoll_CI,
				r.wRoll_MI,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' AS wRemark,
				'KEY' AS wSetType,
				ISNULL(msp.wPeriodCodeIn, CAST(r.wCompNo AS varchar(2)) +'_' + @sVoidYearMth + mc.wCageCode) AS wPeriodCodeIn,
				r.wAgentCodeIn, ma.wCName, ma.wLineGrp,
				mc.wCName AS wCageCName,
				r.wChipCode, 
				r.wCurrCode, 
				r.wCardCode, 
				r.wFxRate, 
				r.wShowType, 
				r.wPlayType, 
				r.wIsMthInterestRoll, 
				r.wIsLocalCapital, 
				r.wRefNoBPlay, 
				r.wFxRateChip, 
				r.wTelbSessionID
			FROM #sRollTranOpenStatusList r
			INNER JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = r.wAgentCodeIn
			INNER JOIN dbo.mCage mc
				ON mc.wCageCodeIn = r.wCageCodeIn
			LEFT JOIN dbo.mSettlePeriod msp
				ON msp.wCompNo = r.wCompNo
				AND msp.wCageCodeIn = r.wCageCodeIn
				AND msp.wYear + msp.wMonth = @sVoidYearMth
			WHERE
				wRollingSettle <> 0
		)
		INSERT INTO #sRollTranDtl
					(wCompNo, wCageCodeIn, wTranNo, wRolling, wRoll_C, wRoll_S, wRoll_I, wRoll_CI, wRoll_MI, wRemark, wSetType,
					 wPeriodCodeIn, wAgentCodeIn, wCName, wLineGrp, wCageCName, wChipCode, 
					 wCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, 
					 wRefNoBPlay, wFxRateChip, wTelbSessionID, wGuidDateTime, wGuid)
		SELECT 
			cr.wCompNo, 
			cr.wCageCodeIn, 
			cr.wTranNo, 
			cr.wRolling,
			cr.wRoll_C,
			cr.wRoll_S,
			cr.wRoll_I,
			cr.wRoll_CI,
			cr.wRoll_MI,
			cr.wRemark, 
			cr.wSetType,
			cr.wPeriodCodeIn, 
			cr.wAgentCodeIn, 
			cr.wCName, 
			cr.wLineGrp, 
			cr.wCageCName, 
			cr.wChipCode,
			cr.wCurrCode, 
			cr.wCardCode, 
			cr.wFxRate, 
			cr.wShowType, 
			cr.wPlayType, 
			cr.wIsMthInterestRoll, 
			cr.wIsLocalCapital,
			cr.wRefNoBPlay, 
			cr.wFxRateChip, 
			cr.wTelbSessionID,
			DATEADD(ms, cr.wRowNo, @sRollXMLDateTime) AS wGuidDateTime,
			FORMAT(DATEADD(HOUR, 8, DATEADD(ms, cr.wRowNo, @sRollXMLDateTime)), 'yyyyMMddHHmmssfff') + '_' + CAST(@sCompNoMain AS VARCHAR(2)) + '00_INS' AS wGUID
		FROM cteRollTran cr

		-- 如果, 有Roling 未離場Status='O', 先處理相對同類先
		;WITH cteOpenRoll AS (
			SELECT
				d.wAgentCodeIn, 
				d.wCompNo, 
				d.wCageCodeIn, 
				h.wCardCode, 
				h.wChipCode, 
				d.wCurrCode, 
				ISNULL(h.wPlayType,'') AS wPlayType, 
				MAX(d.wIsLocalCapital) AS wIsLocalCapital
			FROM dbo.eRollTran h WITH (NOLOCK)
			INNER JOIN dbo.eRollTranDtl d WITH (NOLOCK) 
				ON d.wTranNo = h.wTranNo
			INNER JOIN #sRollTranDtl rt
				ON rt.wAgentCodeIn = d.wAgentCodeIn
			WHERE
				h.wStatus='O' 
				AND ISNULL(h.wShowType ,'') IN ('', 'E')				
				AND d.wYear +d.wMonth =@sVoidYearMth
			GROUP BY
				d.wAgentCodeIn, d.wCompNo, d.wCageCodeIn, h.wCardCode, h.wChipCode, d.wCurrCode, ISNULL(h.wPlayType,'')
		)
		UPDATE s
		SET s.wSortKey = 0
		FROM #sRollTranDtl s
		INNER JOIN cteOpenRoll r 
			ON r.wAgentCodeIn = s.wAgentCodeIn
			AND r.wCompNo = s.wCompNo 
			AND r.wCageCodeIn = s.wCageCodeIn 
			AND r.wCardCode =s.wCardCode
			AND r.wChipCode=s.wChipCode 
			AND r.wCurrCode=s.wCurrCode
			AND r.wPlayType=ISNULL(s.wPlayType,'') 
			AND r.wIsLocalCapital=s.wIsLocalCapital

		UPDATE #sRollTranDtl 
		SET wXML =	N'<DataSet><Record' +
					' RowID="0"' +
					' wCompNo=' + dbo.fnDq(wCompNo) +
					' wCageCodeIn=' + dbo.fnDq(wCageCodeIn) +
					' wTranNo=' + dbo.fnDq(wTranNo) +
					' wSeqNo="1"' +
					' wDate=' + dbo.fnDq(CONVERT(NVARCHAR(10), @sVoidSettleDate, 121)) +
					' wShift=' + dbo.fnDq(@pShift) +
					' wRollDateTime=' + dbo.fnDq(CONVERT(NVARCHAR(10), @sVoidCurDateTime, 121)) +
					' wCashType="N"' +
					' wChipCode=' + dbo.fnDq(wChipCode) +
					' wRolling=' + dbo.fnDq(wRolling) +
					' wDailyBal="0"' +
					' wMthBal="0"' +
					' wRemark=' + dbo.fnDq(wRemark) +
					' wSetType=' + dbo.fnDq(wSetType) +
					' wUpdBy=' + dbo.fnDq(@pUpdBy) +
					' wUpdDt=' + dbo.fnDq(CONVERT(NVARCHAR(10), @sVoidCurDateTime, 121)) +
					' wPrtPage="1"' +
					' wPrtRow="1"' +
					' wPeriodCodeIn=' + dbo.fnDq(wPeriodCodeIn) +
					' wCurrCode=' + dbo.fnDq(wCurrCode) +
					' wCardCode=' + dbo.fnDq(wCardCode) +
					' wFxRate=' + dbo.fnDq(wFxRate) +
					' wFxRateChip=' + dbo.fnDq(wFxRateChip) +
					' wCounter="1"' +
					' wAgentStaffName=""' +
					' wAgentCodeIn=' + dbo.fnDq(wAgentCodeIn) +
					' wCName=' + dbo.fnDq(wCName) +
					' wLineGrp=' + dbo.fnDq(wLineGrp) +
					' wCageCName=' + dbo.fnDq(wCageCName) +
					' wCashAmt=' + dbo.fnDq(wRoll_C) +
					' wCapitalAmt=' + dbo.fnDq(wRoll_S) +
					' wIOUAmt=' + dbo.fnDq(wRoll_I) +
					' wCIOUAmt=' + dbo.fnDq(wRoll_CI) +
					' wOperateRefNo=""' +
					' wSettleInstantTranNo=' + dbo.fnDq(@sVoidSettleTranNo) +
					' wRefNoBPlay=' + dbo.fnDq(wShowType) +
					' wPlayType=' + dbo.fnDq(wPlayType) +
					' wIsMthInterestRoll=' + dbo.fnDq(wIsMthInterestRoll) +
					' wIsLocalCapital=' + dbo.fnDq(wIsLocalCapital) +
					' wMIOUAmt=' + dbo.fnDq(wRoll_MI) +
					' wMIORatioAmt ="0"' +
					' wMIORatio ="0"' +
					' wRollSource ="" ' +
					' wGuid=' + dbo.fnDq(wGuid) +
					'/></DataSet>'
		
		IF (@sTestMode = 'N') BEGIN
		BEGIN TRY
			BEGIN TRAN VoidInstantTran
			/* Delete And Void Below Item:
				eSettleTranInstant Set to VOID Type
				IOU Penalty AND Settle (Delete Action)
				BF Tran AND Settle (Delete Action)
				Rolling Tran Detail (Void Action)
				Expense Trans.===> eExpTran (Void Action) + Void Expense Sync to CRM
				存卡 Trans ===> eChipTran (Void Action)  (Void 即出佣金, 找前消費, 消費, 即差咭)
			*/


			--------------------------------------------------------------------
			-- Create Agent Lock for preventing duplicated process By Same Agent
			------------------------------------------------------------
			IF EXISTS (SELECT *	FROM dbo.eAgentLock WITH (NOLOCK)
						WHERE
							wActionCode = 'INSTANT_PROCESS' 
							AND wStatus = 'O'
							AND wAgentCodeIn = @sVoidAgentCodeIn_Lock
					   )
			BEGIN
				SET @sRtnStatus= 'Duplicated Process By Same Agent'
				RAISERROR (@sRtnStatus, 11, 1)
			END

			SET @sLock_XMLStr=(
				SELECT
					RowID=0
					,wCompNo = @sCompNoMain
					,wCageCodeIn = @sCageCodeInMain
					,wCurDateTime = dbo.fnUTC8Now()
					,wAgentCodeIn = @sVoidAgentCodeIn_Lock
					,wActionCode='INSTANT_PROCESS'
					,wToken=lower(@sLogProcessKey)
					,wExt=0
					,wFailCnt=0
					,wStatus='O'
					,wReqLock=1
					,wUpdBy=@pUpdBy
					,wUpdDt=dbo.fnUTC8Now()
					,wHasIVR=0
					,wIVRInputPwd=NULL
					,wIVRAgentCodeIn=NULL
					,wMacAddr=NULL
					,wExpireDateTime=dateadd(minute, 5, dbo.fnUTC8Now())
					,wAuthID=NULL
					,wRemark=''
					,wMachineName=@@SERVERNAME
				 FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO #sAgentLockLst (RowID, wAgentCodeIn, wAgentCode_Display)
			EXEC spa.SetAgentLock @sLock_XMLStr, 'I', @sCompNoMain, '', @sLock_ErrCode OUTPUT, @sLock_ErrMsg OUTPUT

			IF NOT EXISTS (SELECT * FROM #sAgentLockLst) OR @sLock_ErrCode > 0
			BEGIN
				SET @sRtnStatus= 'Cannot Create Agent Lock Record'
				RAISERROR (@sRtnStatus, 11, 1)
			END

			------------------------------------------------
			-- *** 即出Tran Record, eSettleTranInstant Set to VOID Type ***
			UPDATE eSettleTranInstant 
			SET
				wType='VOID',
				wRefSettleTranNo = @sVoidSettleTranNo,
				wVoidCompNo = @sCompNoMain,
				wVoidDate = @sVoidSettleDate,
				wVoidShift = @pShift,
				wVoidDateTime = @sVoidCurDateTime,
				wVoidUpdBy = @pUpdby,
				wVoidUpdDt = @sVoidCurDateTime,
				wRemarkCancel = @pRemark,
				wVoidAuthBy = @pAuthBy
			WHERE 
				wSettleTranNo = @pSettleTranNo

			IF ISNULL((SELECT COUNT(*) FROM dbo.eSettleTranInstant WHERE wType='VOID'
						AND wSettleTranNo = @pSettleTranNo
						AND wRefSettleTranNo = @sVoidSettleTranNo),0) = 0 BEGIN
				SET @sRtnStatus = 'The Transaction has void before!'
				RAISERROR(@sRtnStatus, 11,1)
			END

			------------------------------------------------			
			-- *** BF Tran AND Settle (Delete Action) ***
			--- UPDATE Header base ON wSettleRID
			UPDATE e 
			SET 
				wTotSetAmt = wTotSetAmt - b.wAmount, 
				wLastSettleDate = NULL,
				wStatus = (CASE WHEN wTotSetAmt - b.wAmount = wInAmt THEN 'C' ELSE 'O' END)
			FROM dbo.eBFTran e 
			LEFT JOIN eBFTranSettle b 
				ON b.wBFRID = e.RowID
			WHERE 
				b.wSettleInstantTranNo = @pSettleTranNo

			DELETE FROM dbo.eBFTran WHERE wSettleInstantTranNo = @pSettleTranNo
			DELETE FROM dbo.eBFTranSettle WHERE wSettleInstantTranNo = @pSettleTranNo
						
			SET @sVoidCurrIsLocalCapital=''

			-- Loop for inserting eRollTranDtl
			DECLARE cuTran CURSOR local static read_only
			FOR
				SELECT
					wAgentCodeIn, wXML, wIsLocalCapital
				FROM
					#sRollTranDtl
				ORDER BY
					wAgentCodeIn, wCompNo, wCardCode, wChipCode, wCurrCode, wPlayType, wIsLocalCapital
			OPEN cuTran
			FETCH NEXT FROM cuTran INTO @sVoidAgentCodeIn, @cuXML, @sVoidIsLocalCapital
			WHILE (@@FETCH_STATUS = 0)
			BEGIN
				IF @sVoidCurrIsLocalCapital = ''
				BEGIN
					SET @sVoidCurrIsLocalCapital = @sVoidIsLocalCapital
				END
				-- Force to close
				ELSE 
				IF @sVoidCurrIsLocalCapital <> @sVoidIsLocalCapital AND ISNULL(@sVoidNewRollTranNo,'') <> ''
				BEGIN
					SET @sVoidCurrIsLocalCapital = @sVoidIsLocalCapital
					UPDATE e
					SET 
						e.wStatus = 'C',
						e.wOutDateTime = SYSDATETIME()
					FROM dbo.eRollTran e WITH (NOLOCK)
					WHERE
						e.wTranNo=@sVoidNewRollTranNo
				END

				SET @sRollDtlRtnCode = 0
				SET @sRollDtlErrMsg = ''
				SET @sRollTranDtlRID = 0
				SET @sRollTranRID = 0
				SET @sRollDtlXML = CONVERT(XML, @cuXML)
				--PRINT @cuXML;
				INSERT INTO #sRtnRollTranDtl ( wRollTranDtlRid )
				EXEC spa.SetRolling @sCompNoMain, @sRollDtlXML, NULL, @sRollDtlRtnCode OUTPUT, @sRollDtlErrMsg OUTPUT, @sRollTranDtlRID OUTPUT, @sRollTranRID OUTPUT
				
				IF (@sRollDtlErrMsg <> 'OK') BEGIN
					--ROLLBACK TRAN
					SET @sRtnStatus='Fail IN Insert eRollTranDtl (Void):'+ @sRollDtlErrMsg
					RAISERROR(@sRtnStatus, 11,1)
					--goto ErrorHandle
				END

				FETCH NEXT FROM cuTran INTO  @sVoidAgentCodeIn, @cuXML, @sVoidIsLocalCapital
			END
			CLOSE cuTran
			DEALLOCATE cuTran

			------------------------------------------------
			-- *** Expense Trans.===> eExpTran (Void Action) ***
			SELECT @sVoidRecCount = count(*)+1 FROM dbo.eExpTran WHERE wSettleInstantTranNo = @pSettleTranNo
			EXEC spaGetRowID @sCompNoMain, 'eExpTran', @sVoidRecCount, @rtn = @sVoidRID OUTPUT;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			INSERT INTO eExpTran(
					RowID, wCompNo,wCageCodeIn,wTranNo, wDate, wCurDateTime, wShift,
					wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
					wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wCurCode,
					wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wNight, wUnit,
					wPrice,	wRoomExpAmt, wAmount, wExpLocation,	wVoucherNo,	wVoucherDt,	wRemark,
					wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, wUpdBy, wUpdDt,
					wRefRid, wReferId, wExpSite, wReferUpdBy, wSettleInstantTranNo, wEliteCodeIn, wIsAdj, wRequestAgentCodeIn)
			SELECT @sVoidStartRID +(ROW_NUMBER() OVER (ORDER BY RowID)), wCompNo, wCageCodeIn, wTranNo,
				@sVoidSettleDate AS wDate, @sVoidCurDateTime AS wCurDateTime, @pShift AS wShift,
				wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
				wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wCurCode,
				wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wNight, wUnit,
				wPrice*-1, wRoomExpAmt, wAmount*-1, wExpLocation, wVoucherNo, @sVoidSettleDate AS wVoucherDt,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' AS wRemark,
				wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, @pUpdBy, @sVoidCurDateTime,
				wRefRid, wReferId, wExpSite, wReferUpdBy, @sVoidSettleTranNo , wEliteCodeIn, wIsAdj, wRequestAgentCodeIn
			FROM dbo.eExpTran
			WHERE wSettleInstantTranNo = @pSettleTranNo

			-- Sync Records WITH CRM System
			IF @sEnableSyncCRM='Y' BEGIN
				DECLARE @dSyncRefRowID bigint
				
				DECLARE Sync_cursor CURSOR FOR
					SELECT RowID FROM dbo.eExpTran
						WHERE wExpGroup<>'UO' AND wSettleInstantTranNo = @sVoidSettleTranNo
						order BY RowID
				OPEN Sync_cursor;
				FETCH NEXT FROM Sync_cursor INTO @dSyncRefRowID
				WHILE @@FETCH_STATUS = 0
				BEGIN
					EXEC [spa].[SynRecToOtherParties]
						@pCompMainNo = @pCompNo,
						@pActionName = N'EXPENSE_INSTANT',
						@pSyncRefRowID = @dSyncRefRowID,
						@pSyncData = NULL,
						@pActionType = N'I',
						@pErrCode = @vSync_ErrCode OUTPUT,
						@pErrMsg = @vSync_ErrMsg OUTPUT	
				FETCH NEXT FROM Sync_cursor INTO @dSyncRefRowID
				END;
				CLOSE Sync_cursor
				DEALLOCATE Sync_cursor;			
			END

			------------------------------------
			-- Void Transfer Centre Rollback
			-------------------------------------------
			IF EXISTS (SELECT * FROM dbo.eSettleTranInstantDtlSum WHERE wSettleTranNo = @pSettleTranNo AND wTranType = 'TC')
			BEGIN
				-- RollBack
				DECLARE @sVoidGuid		VARCHAR(30),
						@sVoidErrCode	INT,
						@sVoidErrMsg	NVARCHAR(2000),
						@sVoidRemark	NVARCHAR(500),
						@sVoidRtnGuid	VARCHAR(30)

				SET @sVoidRemark = N'取消 - ['+@sAgentCode+@sAgentCName+N'於'+@sCompCName+']' +N'即出時的即出咭轉帳'
				SELECT TOP 1
					@sVoidGuid = wGuid
				FROM dbo.eSettleTranInstantDtlSum
				WHERE
					wSettleTranNo=@pSettleTranNo 
					AND wTranType ='TC'

				IF (ISNULL(@sVoidGuid,'') != '')
				BEGIN
					EXEC spa.SetTransferCentreRollBack @sCompNoMain, @sCageCodeInMain, @pCounter, 'INSTANT', @sVoidRemark, @sVoidGuid, 'N','Y', @pUpdBy, 0,'','N', @sVoidErrCode OUTPUT, @sVoidErrMsg OUTPUT
				END
				IF @sVoidErrCode > 0
				BEGIN
					SET @sRtnStatus = @sVoidErrMsg
					RAISERROR(@sRtnStatus,11,1)
				END
				ELSE IF NOT EXISTS(SELECT * FROM dbo.eTransferCentre WHERE wGuid = @sVoidGuid)
				BEGIN
					SET @sRtnStatus = 'Missing return IN spa.SetTransferCentreRollBack'
					RAISERROR(@sRtnStatus,11,1)
				END
				-- Get Return Guid
				SELECT TOP 1 @sVoidRtnGuid = wRollBackGuid FROM dbo.eTransferCentre WHERE wGuid = @sVoidGuid

				-- add Void Dtl Sum ------------------------------------------------------------------
				INSERT INTO #uSettleTranInstantDtlSum 
					(wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType,
					wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID,
					wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid, wTelbSessionID)
				SELECT 
					@sVoidSettleTranNo AS wSettleTranNo, s.wAgentCodeIn, s.wTranType, s.wSettleCompNo, s.wRollType,
					wPlayType, s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, s.wRolling, s.wComm, s.wCommCutOff, s.wCommDiff, wReferRID,
					'VOID' AS wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay,
					@sVoidRtnGuid AS wGuid, wTelbSessionID
				FROM dbo.eSettleTranInstantDtlSum s
				WHERE
					s.wSettleTranNo = @pSettleTranNo AND s.wTranType='TC'
				--------------------------------------------------------------------------------
			END

			-------------------------------------------
			-- Void Chip Tran via Transfer Centre
			-------------------------------------------
			IF EXISTS (SELECT * FROM dbo.eSettleTranInstantDtlSum (NOLOCK) WHERE wSettleTranNo = @pSettleTranNo AND wTranType ='CC')
			BEGIN
				-- RollBack
				DECLARE @sVoidCC_RID		BIGINT,
						@sVoidCC_Guid		VARCHAR(30),
						@sVoidCC_ItemCode	VARCHAR(20),
						@sVoidCC_ErrCode	INT,
						@sVoidCC_ErrMsg		NVARCHAR(2000),
						@sVoidCC_Remark		NVARCHAR(500),
						@sVoidCC_RtnGuid	VARCHAR(30),
						@sVoidCC_Index		INT = 1,
						@sVoidCC_Count		INT

				SELECT 
					wRowNum = ROW_NUMBER() OVER (ORDER BY RowID),
					RowID,
					wGuid,
					wItemCode
				INTO #sVoidCCtb
				FROM dbo.eSettleTranInstantDtlSum (NOLOCK)
				WHERE
					wSettleTranNo=@pSettleTranNo 
					AND wTranType ='CC'

				SELECT
					@sVoidCC_Index = 1 ,
					@sVoidCC_Count = COUNT(*)
				FROM #sVoidCCtb

				WHILE @sVoidCC_Index <= @sVoidCC_Count
				BEGIN
					SELECT
						@sVoidCC_RID = RowID,
						@sVoidCC_Guid = wGuid,  
						@sVoidCC_ItemCode = wItemCode
					FROM #sVoidCCtb
					WHERE
						wRowNum = @sVoidCC_Index

					IF @sVoidCC_ItemCode='AP'
						SET @sVoidCC_Remark=N'即出咭'
					ELSE 
					IF @sVoidCC_ItemCode='BP'
						SET @sVoidCC_Remark=N'B佣咭'
					ELSE 
					IF @sVoidCC_ItemCode='BS'
						SET @sVoidCC_Remark=N'B數佣金差額數'
					ELSE 
					IF @sVoidCC_ItemCode='BE'
						SET @sVoidCC_Remark=N'前消費咭'
					ELSE 
					IF @sVoidCC_ItemCode='EX'
						SET @sVoidCC_Remark=N'消費咭'

					SET @sVoidCC_Remark = N'取消 - ['+@sAgentCode+@sAgentCName+N'於'+@sCompCName+']' + N'即出時的('+@sVoidCC_Remark+ N')轉帳'

					EXEC spa.SetTransferCentreRollBack @sCompNoMain, @sCageCodeInMain, @pCounter, 'INSTANT', @sVoidCC_Remark, @sVoidCC_Guid, 'N','Y', @pUpdBy, 0,'','N', @sVoidCC_ErrCode OUTPUT, @sVoidCC_ErrMsg OUTPUT

					IF @sVoidCC_ErrCode > 0
					BEGIN
						SET @sRtnStatus= @sVoidCC_ErrMsg
						RAISERROR (@sRtnStatus,11,1)
					END
					ELSE IF NOT EXISTS(SELECT * FROM dbo.eTransferCentre WHERE wGuid = @sVoidCC_Guid)
					BEGIN
						SET @sRtnStatus='Missing return IN spa.SetTransferCentreRollBack'
						RAISERROR (@sRtnStatus,11,1)
					END

					-- Get Return Guid
					SELECT TOP 1 @sVoidCC_RtnGuid = wRollBackGuid FROM dbo.eTransferCentre WHERE wGuid = @sVoidCC_Guid

					-- add Void Dtl Sum -------------------------------------------------------------------
					INSERT INTO #uSettleTranInstantDtlSum
						(wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType,
						wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID,
						wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid,
						wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToCurrCode, wCC_ToAmount)
					SELECT
						@sVoidSettleTranNo AS wSettleTranNo, s.wAgentCodeIn, s.wTranType, s.wSettleCompNo, s.wRollType,
						wPlayType, s.wChipCode, s.wCurrCode, s.wCardCode, s.wShowType, s.wRolling, s.wComm, s.wCommCutOff, s.wCommDiff, wReferRID,
						'VOID' AS wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay,
						@sVoidCC_RtnGuid AS wGuid,
						s.wCC_ToAgentCodeIn, s.wCC_ToSettleCompNo, s.wCC_ToCurrCode, s.wCC_ToAmount
					FROM dbo.eSettleTranInstantDtlSum s
					WHERE
						s.RowID = @sVoidCC_RID
						AND s.wSettleTranNo =@pSettleTranNo AND s.wTranType='CC'

					SET @sVoidCC_Index = @sVoidCC_Index + 1
				END
				--------------------------------------------------------------------------------
			END 

			INSERT INTO #uSettleTranInstantDtlSum 
				(wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType,
				wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wTelbSessionID)
			SELECT 
				@sVoidSettleTranNo AS wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wPlayType,
				wChipCode, wCurrCode, wCardCode, wShowType, (wRolling *-1), (wComm *-1) AS wComm, (wCommCutOff *-1), (wCommDiff *-1), NULL AS wReferRID,
				'VOID' AS wType, s.wIsMthInterestRoll, s.wIsLocalCapital, s.wFxRate, s.wRefNoBPlay, wTelbSessionID
			FROM dbo.eSettleTranInstantDtlSum s
			WHERE 
				s.wSettleTranNo = @pSettleTranNo 
				AND wTranType IN ('H','D')

			SELECT @sVoidRecCount = count(*)+1 FROM #uSettleTranInstantDtlSum s			
			EXEC spaGetRowID @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @rtn = @sVoidRID output ;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			INSERT INTO dbo.eSettleTranInstantDtlSum
					( RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, wChipCode,
						wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct,
						wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid, wItemCode,
						wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
						wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
						wRpt_Korea_KRW, wRpt_Korea_CNY, wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
						wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount,
						wPt_NonShareSettleAmount, wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToCurrCode, wCC_ToAmount, wCommOrg,
						wCommRate, wDrinkRate, wRpt_Viet_HKD, wRpt_Viet_CNY, wTelbSessionID, wFxRateChip, wSettleCageCodeIn,
						wCC_ToSettleCageCodeIn, wRpt_Philip_TWD )
			SELECT 
				@sVoidStartRID +(ROW_NUMBER() OVER (ORDER BY s.RowID)), ustids.wSettleTranNo, ustids.wAgentCodeIn, ustids.wTranType, ustids.wSettleCompNo,
				ustids.wRollType, '', ustids.wPlayType, ustids.wChipCode, ustids.wCurrCode, ustids.wCardCode,
				ustids.wShowType, ustids.wRolling, ustids.wComm, ustids.wCommCutOff, ustids.wCommDiff, ustids.wExpDeduct,
				ustids.wBFExpDeduct, ustids.wReferRID, ustids.wType, ustids.wIsMthInterestRoll, ustids.wIsLocalCapital,
				ustids.wFxRate, ustids.wRefNoBPlay, ustids.wGuid, ustids.wItemCode, ustids.wRpt_Macau_Share_HKD,
				ustids.wRpt_Macau_Share_CNY, ustids.wRpt_Macau_NonShare_HKD, ustids.wRpt_Macau_NonShare_CNY,
				ustids.wRpt_Philip_HKD, ustids.wRpt_Philip_CNY, ustids.wRpt_Philip_PHP, ustids.wRpt_Aust_AUD,
				ustids.wRpt_Aust_HKD, ustids.wRpt_Aust_CNY, ustids.wRpt_Korea_KRW, ustids.wRpt_Korea_CNY, ustids.wPt_LocationGrp,
				ustids.wPt_CurrCode, ustids.wPt_ShareAmount, ustids.wPt_NonShareAmount, ustids.wPt_SettleLocationGrp,
				ustids.wPt_FxRateDaily, ustids.wPt_DeductRatio, ustids.wPt_SettleCurrCode, ustids.wPt_ShareSettleAmount,
				ustids.wPt_NonShareSettleAmount, ustids.wCC_ToAgentCodeIn, ustids.wCC_ToSettleCompNo, ustids.wCC_ToCurrCode,
				ustids.wCC_ToAmount, ustids.wCommOrg, ustids.wCommRate, ustids.wDrinkRate, ustids.wRpt_Viet_HKD,
				ustids.wRpt_Viet_CNY, ustids.wTelbSessionID, ustids.wFxRateChip, ustids.wSettleCageCodeIn,
				ustids.wCC_ToSettleCageCodeIn, ustids.wRpt_Philip_TWD 
			FROM #uSettleTranInstantDtlSum ustids

			-- Void eBPlayTranSettle
			IF @sVoidToBPlayAgentCodein <> ''
			BEGIN
				UPDATE e SET wSettleInstantTranNo = NULL
				FROM dbo.eBPlayTranSettle e WHERE wSettleInstantTranNo = @pSettleTranNo
			END
			
			UPDATE etts SET etts.wSettleInstantTranNo = ''
			FROM dbo.eTelebetTranSettle etts WHERE etts.wSettleInstantTranNo = @pSettleTranNo

			-----------------------------------------------------------------------
			-- Reset Agent Lock
			------------------------------------------------------------------------
			SET @sLock_XMLStr=(
				SELECT
					RowID = (SELECT TOP 1 RowID FROM #sAgentLockLst)
					,wCompNo = @sCompNoMain
					,wCageCodeIn = @sCageCodeInMain
					,wCurDateTime = dbo.fnUTC8Now()
					,wAgentCodeIn = @sVoidAgentCodeIn_Lock
					,wActionCode = 'INSTANT_PROCESS'
					,wToken = LOWER(@sLogProcessKey)
					,wExt = 0
					,wFailCnt = 0
					,wStatus = 'C'
					,wReqLock = 0
					,wUpdBy = @pUpdBy
					,wUpdDt = dbo.fnUTC8Now()
					,wHasIVR = 0
					,wIVRInputPwd = NULL
					,wIVRAgentCodeIn = NULL
					,wMacAddr = NULL
					,wExpireDateTime = NULL
					,wAuthID = NULL
					,wRemark = ''
					,wMachineName = @@SERVERNAME
				FOR XML RAW('Record'), ROOT('DataSet'))

			INSERT INTO #sAgentLockLst (RowID, wAgentCodeIn, wAgentCode_Display)
			EXEC spa.SetAgentLock @sLock_XMLStr, 'U', @sCompNoMain, '',  @sLock_ErrCode Output, @sLock_ErrMsg Output

			IF NOT EXISTS (SELECT * FROM #sAgentLockLst) OR @sLock_ErrCode > 0
			BEGIN
				SET @sRtnStatus= 'Cannot UPDATE Agent Lock Record'
				RAISERROR (@sRtnStatus, 11, 1)
			END
			---------------------------------------------------------------------------------------------------------------------------------

			------------------------------------------------------------------------------------------------------------------------------------------
			IF @@error <> 0
			BEGIN
				--if @@trancount - @sBeginTranCount>0 ROLLBACK TRAN VoidInstantTran
				SET @sRtnStatus=@@error
				RAISERROR (@sRtnStatus,11,1)
			END
			ELSE
			BEGIN
				----------------------
				--IF XACT_STATE() = 1
				IF @sBeginTranCount = 0 AND @@trancount > 0
				BEGIN
					COMMIT TRAN VoidInstantTran
					SET @sRtnStatus='OK'
					/*
					Rollback TRANSACTION VoidInstantTran
					SET @sRtnStatus='Testing Rollback'
					*/

				END
				ELSE
					RAISERROR ('Unexpected Error', 11,1)
				------------------------------------------------
			END
		END TRY
		BEGIN CATCH
			IF @@trancount- @sBeginTranCount > 0 ROLLBACK TRAN VoidInstantTran
			SET @sRtnStatus='Unexpected Error In Void ' + ISNULL(@sRtnStatus,'')

			DECLARE
				@vVoidLogInfo 			nvarchar(MAX),
    			@vVoidApiRtnCode		INT,
				@vVoidApiLogRtnErrMsg	NVARCHAR(MAX)
			SET @vVoidLogInfo = cast(ERROR_NUMBER() AS nvarchar) +':'+ ERROR_MESSAGE()
			exec spa.WriteErrorLog @sCompNoMain, @pCompNo,N'spa.SetSettleInstantV3', @vVoidLogInfo, @vVoidApiRtnCode output, @vVoidApiLogRtnErrMsg output
			goto VoidErrorHandle
		END CATCH
		-- VoidErrorHandle:
		END

	END
	
	
	-- #5 Start 即出Process
	/***************************************************
	Mode V - 即出Process (Preview Mode can select create Record OR NOT)
	****************************************************/
	DECLARE
		@sCurDateTime				DATETIME2(7),
		@sCompGrpID					NVARCHAR(50),
		@sLocationCurrCode			VARCHAR(3),
		@sHaveMthEnd				VARCHAR(1),
		@sSettleYearMth				VARCHAR(6),
		@sConvertRatio				NUMERIC(18,4),
		@sYear						VARCHAR(4),
		@sMonth						VARCHAR(2),
		@sYearMthDay				NVARCHAR(8),
		@sMainCompNo_Share			INT,
		@sMainCompNo_NonShare		INT,
		@sMainCageCodeIn_Share		VARCHAR(14),
		@sMainCageCodeIn_NonShare	VARCHAR(14),
		@sLastCompNo_Share			INT,
		@sLastCompNo_NonShare		INT,
		@sLastCageCodeIn_Share		VARCHAR(14),
		@sLastCageCodeIn_NonShare	VARCHAR(14)



	
	SET @sConvertRatio = 0.8;
	SET @sYear = LEFT(@pYearMth ,4);
	SET @sMonth = SUBSTRING(@pYearMth,5,2);
	SET @sYearMthDay = CONVERT(NVARCHAR(8), @pDate,112)
	SET @sCompGrpID = (SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID');
	SET @sHaveMthEnd = (CASE WHEN (SELECT COUNT(*) FROM dbo.eSettleTran s WHERE s.wAgentCodeIn = @pAgentCodeIn AND s.wYearMth = @pYearMth AND s.wSettleType = 'M') > 0 THEN 'Y' ELSE 'N' END);
	Set @sLocationCurrCode = ISNULL((SELECT TOP 1 wCurrCode FROM dbo.mCompany WHERE wCompNo = @sDefaultMainCompNo), '');


	-- Adjust Actual transaction BY YearMth
	IF @pMode != 'V'
	BEGIN
		SELECT TOP 1 @sSettleYearMth=wYear+wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate

		IF ISNULL(@sSettleYearMth,'') = ''
		BEGIN
			SET @sRtnStatus ='Missing Settle Period Record for transaction Date: ' + CONVERT(VARCHAR(10), @pDate, 105) + ', CompNo=' + CAST(@pCompNo AS VARCHAR)
			GOTO ErrorHandle
		END
		ELSE if @sSettleYearMth <> @pYearMth
		BEGIN
			SELECT TOP 1 @pDate = wEndDate FROM dbo.mSettlePeriod WHERE wCompNo= @pCompNo AND wCageCodeIn = @pCageCodeIn AND wYear+wMonth = @pYearMth
			SET @pShift = '3'
		END
	END

	--------------------------------------------------------------------------------------
	-- #6 Get ShareDrink Comp And Non-ShareDrink Comp
	SELECT TOP 1 @sMainCompNo_Share = wCompNo, @sMainCageCodeIn_Share = wCageCodeIn FROM #sLocCompList WHERE wDrinkGrp=0 And wMain =1 And wStatus='A' And wNotForRolling=0 ORDER BY wCageCodeIn 
	if (@sMainCompNo_Share IS NULL) BEGIN		
		SELECT top 1 @sMainCompNo_Share = wCompNo, @sMainCageCodeIn_Share = wCageCodeIn FROM #sLocCompList WHERE wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 Order BY wSortSeq, wCageCodeIn 
	END
	IF (dbo.fnIsOverseaLocation(NULL, @pLocationGrp)) = 'N' BEGIN
		SET @sMainCompNo_NonShare = 60;
		SET @sMainCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = 60 ORDER BY mc.wCageCodeIn)
	END
	ELSE BEGIN		
		SELECT top 1 @sMainCompNo_NonShare = wCompNo, @sMainCageCodeIn_NonShare = wCageCodeIn FROM #sLocCompList WHERE wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 Order BY wSortSeq, wCageCodeIn 
	END
	---
	SET @sLastCompNo_Share = (SELECT min(wCompNo) FROM #sLocCompList WHERE wSortSeq = (SELECT MAX(wSortSeq) FROM #sLocCompList WHERE wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_Share ORDER BY mc.wCageCodeIn)

	SET @sLastCompNo_NonShare = (SELECT min(wCompNo) FROM #sLocCompList WHERE wSortSeq = (SELECT MAX(wSortSeq) FROM #sLocCompList WHERE wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_NonShare ORDER BY mc.wCageCodeIn)

	IF (SELECT count(*) FROM #sSettleCommLst WHERE wDrinkGrp = 0) >0 BEGIN
		SET @sLastCompNo_Share = (SELECT min(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =0 And wSortSeq = (SELECT MAX(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=0))
		SET @sLastCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_Share ORDER BY mc.wCageCodeIn)

		SET @sMainCompNo_Share = (SELECT min(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =0 And wSortSeq = (SELECT MIN(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=0))
		SET @sMainCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sMainCompNo_Share ORDER BY mc.wCageCodeIn)
	END
	IF (SELECT count(*) FROM #sSettleCommLst WHERE wDrinkGrp = 1) >0 BEGIN
		SET @sLastCompNo_NonShare = (SELECT min(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =1 And wSortSeq = (SELECT MAX(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=1))
		SET @sLastCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_NonShare ORDER BY mc.wCageCodeIn)

		SET @sMainCompNo_NonShare = (SELECT min(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =1 And wSortSeq = (SELECT MIN(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=1))
		SET @sMainCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sMainCompNo_NonShare ORDER BY mc.wCageCodeIn)
	END
	---
	IF @sLastCompNo_Share IS NULL BEGIN
		SET @sLastCompNo_Share = 0
		SET @sLastCageCodeIn_Share = ''
	END
	IF @sLastCompNo_NonShare IS NULL BEGIN
		SET @sLastCompNo_NonShare = 0
		SET @sLastCageCodeIn_NonShare = ''
	END

	--------------------------------------------------------------------------------------
	-- for suncity only
	IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
		--- SunCity Unshow List (Need NOT 即出 of 外團卡)
		Insert INTO #sAgentUnShowList ( wAgentCodeIn )
		SELECT wAgentCodeIn FROM dbo.mAgent WITH (NOLOCK) 
		WHERE
			(wAgentCode IN ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
			 OR wAgentCode_Old IN ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
			)
			AND wType='AGENT'
	END

	-- #7 Set Deduct Priority Setting
	INSERT INTO #sDeductPriorityList ( wItemGrp, wLocationGrp, wDeductPriority )
	VALUES
	-- 欠前消費扣減次序: By LocationGrp Macau > Philipines(Philip01,Philip02) > Australia > Korea
	( 'BF',		'mac01',		1),	
	( 'BF',		'philip02',		2),
	( 'BF',		'viet01',		3),
	( 'BF',		'aust01',		4),
	( 'BF',		'kor01',		5),
	
	-- 消費扣減次序: By LocationGrp Macau > Philipines(Philip01,Philip02) > Australia > Korea
	( 'EXP',	'mac01',		1),	
	( 'EXP',	'philip02',		2),
	( 'EXP',	'viet01',		3),
	( 'EXP',	'aust01',		4),
	( 'EXP',	'kor01',		5)


	-------------------------------------------------------
	-- #8 Set Rules BY LocationGrp (Point, COMM)
	-------------------------------------------------------
	INSERT INTO #sSettleCurrPrioritySet	( wType, wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wPointRatio )
	SELECT
		mscps.wType,
		mscps.wLocationGrp_Source,
		mscps.wLocationGrp_Target,
		mscps.wCurrCode,
		mscps.wPriority,
		1 AS wPointRatio
	FROM dbo.mSettleCurrPrioritySet mscps
	WHERE 
		mscps.wProcessName = 'INSTANT_SETTLE' 
	ORDER BY
		mscps.wType,
		mscps.wLocationGrp_Target, 
		mscps.wPriority

	IF (@sTestMode = 'Y')
		SELECT '#sSettleCurrPrioritySet', * FROM #sSettleCurrPrioritySet sscps


	-- #9 BF Expense
	Insert INTO #sBFExp	( wBFExpRID, wDrinkGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wBFExp, wBFExpSettle,
				wBFExpShare, wBFExpNonShare, wBFExpShareSettle, wBFExpNonShareSettle, wSettleRID, wLocationGrp,	wDeductPriority, wExpGroup )
	SELECT 
		e.RowID, 
		lc.wDrinkGrp, 
		e.wCompNo, 
		e.wCageCodeIn, 
		e.wAgentCodeIn,  
		e.wCurrCode, 
		e.wFxRate, 
		(e.wInAmt - ISNULL(e.wTotSetAmt,0)), 
		0 AS wBFExpSettle, 
		(CASE WHEN lc.wDrinkGrp = 0 THEN (e.wInAmt - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) AS wBFExpShare,
		(CASE WHEN lc.wDrinkGrp = 1 THEN (e.wInAmt - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) AS wBFExpNonShare,
		0 AS wBFExpShareSettle, 
		0 AS wBFExpNonShareSettle,
		0 AS wSettleRID, 
		lc.wLocationGrp,		 
		ISNULL(sdpl.wDeductPriority, 99), 
		ISNULL(wExpGroup,'')
	FROM dbo.eBFTran e
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo= e.wCompNo 
		AND lc.wCageCodeIn = e.wCageCodeIn
	INNER JOIN mSettlePeriod m 
		ON m.wPeriodCodeIn = e.wPeriodCodeIn
	LEFT JOIN #sDeductPriorityList sdpl
		ON sdpl.wLocationGrp = lc.wLocationGrp
		AND sdpl.wItemGrp = 'BF'
	WHERE 
		(m.wYear < @sYear OR (m.wYear = @sYear AND m.wMonth <= @sMonth))
		AND (ISNULL(e.wSettleTranNo,'') ='' OR (ISNULL(e.wSettleTranNo,'') !='' AND m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
		AND e.wActionType ='' 
		AND e.wItemGrp = 'BFEXP' 
		AND e.wStatus = 'O'
		AND e.wAgentCodeIn = @pAgentCodeIn
	
	IF (@sTestMode = 'Y')
		SELECT '#sBFExp', * FROM #sBFExp sbe

	-- #10 Expense List (Get All Share, NonShare Expense)
	-- wDeductType = 'X' means use Cash AND need NOT deduct the Drink Quota
	IF @sHaveMthEnd = 'N' BEGIN
		INSERT INTO #sExpList
				( wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCode, wCardCodeIn, wExpShare, wExpNonShare, wExpShareSettle,
					wExpNonShareSettle, wExpShareRemain, wExpNonShareRemain, wDrinkGrp, wExpGroup, wSubCard, wFreeExp,
					wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wAllowToUse, wLocationGrp, wCurrCode, wDeductPriority, wRequestAgentCodeIn )
		SELECT 
			e.wCompNo, 
			e.wCageCodeIn, 
			e.wAgentCodeIn, 
			a.wAgentCode, 
			e.wCardCodeIn,
			ROUND(SUM((CASE WHEN lc.wDrinkGrp = 0 AND @pDeductExpOpt IN (0,3) THEN ISNULL(e.wAmount,0) ELSE 0 END)),2) AS wExpShare,
			ROUND(SUM((CASE WHEN lc.wDrinkGrp = 1 AND @pDeductExpOpt IN (1,3) THEN ISNULL(e.wAmount,0) ELSE 0 END)),2) AS wExpNonShare,
			0 AS wExpShareSettle, 
			0 AS wExpNonShareSettle, 
			0 AS wExpShareRemain, 
			0 AS wExpNonShareRemain, 
			lc.wDrinkGrp,
			(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ wExpType ELSE '' END) AS wExpGroup,
			'N' AS wSubCard, 
			'N' AS wFreeExp, 
			'' AS wDrinkShareExpirePeriod, 
			'' AS wDrinkNonShareExpirePeriod,
			'' AS wAllowToUse,
			lc.wLocationGrp, 
			e.wCurCode, 
			ISNULL(sdpl.wDeductPriority, 99), 
			e.wRequestAgentCodeIn
		FROM dbo.eExpTran e
		INNER JOIN dbo.mSettlePeriod s 
			ON s.wCompNo = e.wCompNo 
			AND s.wPeriodCodeIn = e.wPeriodCodeIn
		INNER JOIN #sLocCompList lc 
			ON lc.wCompNo = e.wCompNo 
			AND lc.wCageCodeIn = e.wCageCodeIn
		INNER JOIN mAgent a WITH (NOLOCK) 
			ON a.wAgentCodeIn = e.wAgentCodeIn
		LEFT JOIN #sDeductPriorityList sdpl
			ON sdpl.wLocationGrp = lc.wLocationGrp
			AND sdpl.wItemGrp = 'EXP'
		WHERE 
			e.wAgentCodeIn = @pAgentCodeIn 
			AND ISNULL(e.wDeductType, '') !='X'
			AND s.wYear = @sYear 
			AND s.wMonth = @sMonth
		GROUP BY 
			e.wCompNo, 
			e.wCageCodeIn, 
			e.wAgentCodeIn, 
			a.wAgentCode, 
			e.wCardCodeIn, 
			lc.wDrinkGrp,
			(CASE WHEN e.wExpGroup = 'UO' THEN 'UO'+ wExpType ELSE '' END),
			lc.wLocationGrp, 
			e.wCurCode, 
			e.wRequestAgentCodeIn,
			ISNULL(sdpl.wDeductPriority, 99)

		INSERT INTO #sExpDepositLst	( RowID )
		SELECT e.RowID
		FROM dbo.eExpTran e
		INNER JOIN dbo.mSettlePeriod s 
			ON s.wCompNo = e.wCompNo 
			AND s.wPeriodCodeIn = e.wPeriodCodeIn
		INNER JOIN #sLocCompList m 
			ON m.wCompNo = e.wCompNo 
			AND m.wCageCodeIn = e.wCageCodeIn				
		WHERE 
			e.wAgentCodeIn = @pAgentCodeIn 
			AND ISNULL(e.wDeductType, '') !='X'
			AND s.wYear = @sYear 
			AND s.wMonth = @sMonth
			AND e.wIsDeposit = 'Y'
			AND e.wIsDepositDone = 'N'
			AND e.wIsDepositExposed = 'N'

		--- Find Free Expense
		UPDATE #sExpList 
		SET wFreeExp='Y' 
		WHERE wExpGroup != 'UO' AND (wExpShare < 0 OR wExpNonShare < 0)

		--- Find SubCard AND Change to MainCard AgentCodeIn
		UPDATE #sExpList SET wSubCard = 'Y' WHERE RIGHT(wAgentCode,1) BETWEEN 'a' AND 'z'
		UPDATE #sExpList SET wAgentCode = LEFT(wAgentCode, LEN(wAgentCode)-1) WHERE wSubCard = 'Y'
		UPDATE #sExpList SET wAgentCode = LEFT(wAgentCode, LEN(wAgentCode)-1)
			WHERE wSubCard='Y' AND RIGHT(wAgentCode,1) BETWEEN 'a' AND 'z'
		
		UPDATE e 
		SET wAgentCodeIn=m.wAgentCodeIn
		FROM #sExpList e
		INNER join mAgent m WITH (NOLOCK) 
			ON m.wAgentCode = e.wAgentCode AND m.wType = 'AGENT'
		WHERE wSubCard = 'Y'

		IF (@sTestMode = 'Y')
			SELECT '#sExpList', * FROM #sExpList sel
	END

	-- #11 BF Drink
	INSERT INTO #sBFDrinkList
			( wBFDrinkRID, wLocationGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod,
				wBFDrinkShare, wBFDrinkNonShare, wBFDrinkShareSettle, wBFDrinkNonShareSettle, wBFDRinkShareToCash,
				wBFDRinkNonShareToCash, wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate,
				wDeductRatio, wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide,
				wCurFxRate_InHKD, wCurFxRateDivide_InHKD, wPointType, wPointTypeSeqNo )
	SELECT 
		e.RowID, 
		c.wLocationGrp,
		(CASE WHEN c.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) AS wCompNo,
		(CASE WHEN c.wDrinkGrp = 0 THEN @sMainCageCodeIn_Share ELSE @sMainCageCodeIn_NonShare END) AS wCageCodeIn,
		e.wAgentCodeIn, 
		e.wCurrCode, 
		e.wFxRate, 
		e.wExpirePeriod,
		(((CASE WHEN c.wDrinkGrp = 0 THEN ISNULL(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) AS wBFDrinkShare,
		(((CASE WHEN c.wDrinkGrp = 1 THEN ISNULL(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) AS wBFDrinkNonShare,
		0 AS wBFDrinkShareSettle,
		0 AS wBFDrinkNonShareSettle, 
		0 AS wBFDRinkShareToCash,
		0 AS wBFDRinkNonShareToCash, 
		c.wDrinkGrp, 
		0 AS wSettleRID,
		'' AS wAllowToUse,
		c.wCurr AS wDrinkCurr,
		0 AS wGlobalUse, 
		1 AS wPointFxRate, 
		1 AS wDeductRatio,
		((CASE WHEN c.wDrinkGrp = 0 THEN ISNULL(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkShare_Org,
		((CASE WHEN c.wDrinkGrp = 1 THEN ISNULL(e.wInAmt,0)-ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkNonShare_Org,
		sscps.wPriority AS wSettleSeqNo,
		cu.wFxRateDaily, 
		cu.wFxRateDivideDaily, 
		1 AS wCurFxRate_InHKD,
		1 AS wCurFxRateDivide_InHKD,
		ISNULL(e.wPointType,'') AS wPointType,
		(CASE WHEN e.wPointType ='TELEBET_POINT' THEN
				1
			WHEN e.wPointType ='MTHINT_POINT' THEN
				2
			ELSE
				3
			END)
	FROM dbo.eBFTran e
	INNER JOIN dbo.mSettlePeriod m 
		ON m.wPeriodCodeIn = e.wPeriodCodeIn
	INNER JOIN #sLocCompList c 
		ON c.wCompNo = e.wCompNo	
		AND c.wCageCodeIn = e.wCageCodeIn
	INNER JOIN mAgent a WITH (NOLOCK) 
		ON a.wAgentCodeIn = e.wAgentCodeIn
	INNER JOIN #sSettleCurrPrioritySet sscps
		ON sscps.wType = 'POINT'
		AND sscps.wLocationGrp_Source = c.wLocationGrp
	INNER JOIN #sCurrList cu 
		ON cu.wCurr = e.wCurrCode 
		AND cu.wToCurr = @sCompCurrCode
	WHERE 
		(m.wYear < @sYear OR (m.wYear = @sYear AND m.wMonth <= @sMonth))
		AND (ISNULL(e.wSettleTranNo,'') = '' OR (ISNULL(e.wSettleTranNo,'') != '' AND m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
		AND e.wActionType = '' 
		AND e.wItemGrp = 'DRINK' 
		AND e.wStatus = 'O'
		AND e.wExpirePeriod >= @sYear+@sMonth
		AND e.wAgentCodeIn = @pAgentCodeIn
		AND c.wLocationGrp = @pLocationGrp

	/*---------------------------------------------
	  -- 用其他區 BF 積分 去扣減Expense, 但有條件
	*/------------------------------------------------------
	IF (@sCompGrpID = 'SUNCITY' And @pLineGrp = '') BEGIN
		INSERT INTO #sBFDrinkList (wBFDrinkRID, wLocationGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode, wFxRate, wExpirePeriod, wBFDrinkShare, wBFDrinkNonShare,
									wBFDrinkShareSettle, wBFDrinkNonShareSettle,  wBFDRinkShareToCash, wBFDRinkNonShareToCash,
									wDrinkGrp, wSettleRID, wAllowToUse, wDrinkCurr, wGlobalUse, wPointFxRate, wDeductRatio,
									wBFDrinkShare_Org, wBFDrinkNonShare_Org, wSettleSeqNo, wCurFxRate, wCurFxRateDivide, wPointType, wPointTypeSeqNo)
		SELECT 
			e.RowID, 
			c.wLocationGrp, 
			(CASE WHEN c.wDrinkGrp = 0 THEN @sMainCompNo_Share ELSE @sMainCompNo_NonShare END) AS wCompNo,
			(CASE WHEN c.wDrinkGrp = 0 THEN @sMainCageCodeIn_Share ELSE @sMainCageCodeIn_NonShare END) AS wCageCodeIn,
			e.wAgentCodeIn, 
			e.wCurrCode, 
			e.wFxRate, 
			e.wExpirePeriod,
			ROUND((CASE WHEN c.wDrinkGrp = 0 THEN (ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) AS wBFDrinkShare,
			ROUND((CASE WHEN c.wDrinkGrp = 1 THEN (ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) AS wBFDrinkNonShare,
			0 AS wBFDrinkShareSettle,
			0 AS wBFDrinkNonShareSettle, 
			0 AS wBFDRinkShareToCash,
			0 AS wBFDRinkNonShareToCash, 
			c.wDrinkGrp, 
			0 AS wSettleRID,
			'' AS wAllowToUse,
			sscps.wCurrCode AS wDrinkCurr, 
			1 AS wGlobalUse,
			curr.wFxRateDaily AS wPointFxRate, 
			sscps.wPointRatio AS wDeductRatio,
			((CASE WHEN c.wDrinkGrp = 0 THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkShare_Org,
			((CASE WHEN c.wDrinkGrp = 1 THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkNonShare_Org,
			sscps.wPriority AS wSettleSeqNo,
			1 AS wCurFxRate, 
			1 AS wCurFxRateDivide, 
			ISNULL(e.wPointType,''),
			(CASE WHEN e.wPointType = 'TELEBET_POINT' THEN
					1
				WHEN e.wPointType = 'MTHINT_POINT' THEN
					2
			    ELSE
					3
			    END)
		FROM dbo.eBFTran e
		INNER JOIN dbo.mSettlePeriod m 
			ON m.wPeriodCodeIn=e.wPeriodCodeIn					
		INNER JOIN dbo.mAgent a WITH (NOLOCK) 
			ON a.wAgentCodeIn = e.wAgentCodeIn
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode 
			AND curr.wToCurr=@sCompCurrCode
		INNER JOIN #sLocCompList c 
			ON c.wCompNo = e.wCompNo 
			AND c.wCageCodeIn = e.wCageCodeIn
		INNER JOIN #sSettleCurrPrioritySet sscps
				ON sscps.wType = 'POINT'
				AND sscps.wLocationGrp_Source = c.wLocationGrp
		WHERE 
			c.wDrinkGrp = 0
			AND (m.wYear < @sYear OR (m.wYear = @sYear AND m.wMonth <= @sMonth))
			AND (ISNULL(e.wSettleTranNo,'') ='' OR (ISNULL(e.wSettleTranNo,'') !='' AND m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
			AND e.wActionType = '' 
			AND e.wItemGrp = 'DRINK' 
			AND e.wStatus = 'O'
			AND e.wExpirePeriod >= @sYear+@sMonth
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND curr.wToCurr = @sCompCurrCode
			AND c.wLocationGrp != @pLocationGrp    -- 要其他區積分

		-- For To HKD Currency
		UPDATE bf SET
			bf.wCurFxRate_InHKD =curr.wFxRateDaily,
			bf.wCurFxRateDivide_InHKD=curr.wFxRateDivideDaily
		FROM
			#sBFDrinkList bf
		INNER join
			#sCurrList curr ON  curr.wCurr=bf.wCurrCode AND curr.wToCurr ='HKD'
		WHERE
			bf.wGlobalUse = 1 AND curr.wToCurr ='HKD'
	END

	IF (@sTestMode = 'Y')
		SELECT '#sBFDrinkList', * FROM #sBFDrinkList sbdl



	-- #12 Get Rolling
	-- Get Agent All Rolling
	;WITH cteEasyBet AS (
				SELECT DISTINCT ettieb.wSessionID FROM dbo.eTelebetTranInfo_EasyBet ettieb
				WHERE ettieb.wYearMth = @sYear + @sMonth
	)
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		rt.wCardCode,
		rr.wRollTypeCode,
		rd.wYear + rd.wMonth AS wYearMth,
		SUM(rr.wRollRatio) AS wRoll, 
		CASE rr.wRollTypeCode
			WHEN 'C' THEN scl.wCommRate_C
			WHEN 'S' THEN scl.wCommRate_S 
			WHEN 'I' THEN scl.wCommRate_I  
			WHEN 'CI' THEN scl.wCommRate_CI
			WHEN 'MI' THEN scl.wCommRate_MI 
			ELSE 0
		END AS wCommRate,			
		scl.wDrinkGrp,
		CASE rr.wRollTypeCode
			WHEN 'C' THEN scl.wDrinkRate_C
			WHEN 'S' THEN scl.wDrinkRate_S 
			WHEN 'I' THEN scl.wDrinkRate_I  
			WHEN 'CI' THEN scl.wDrinkRate_CI
			WHEN 'MI' THEN scl.wDrinkRate_MI 
			ELSE 0
		END AS wDrinkRate,
		ISNULL(rt.wShowType, '') AS wShowType, 
		ISNULL(rt.wPlayType,'') AS wPlayType,
		ISNULL(rd.wIsMthInterestRoll,'N') AS wIsMthInterestRoll,
		ISNULL(rd.wIsLocalCapital,'N') AS wIsLocalCapital,
		rt.wRefNoBPlay,
		rd.wFxRate,
		rd.wFxRateChip, 
		(CASE WHEN ISNULL(rt.wTelbSessionID,0) <= 0 THEN NULL ELSE rt.wTelbSessionID END) AS wTelbSessionID,
		CASE WHEN ce.wSessionID IS NULL THEN 'N' ELSE 'Y' END AS wIsEasyBet
	FROM dbo.eRollTranDtl rd WITH (NOLOCK)				
	INNER JOIN dbo.eRollTran rt WITH (NOLOCK)
		ON rt.wTranNo = rd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) 
		ON rr.wReferRID = rd.RowID
	INNER JOIN #sSettleCommLst scl 
		ON scl.wCompNo = rd.wCompNo 
		AND scl.wCurrCode = rd.wCurrCode 
		AND scl.wPlayType = ISNULL(rt.wPlayType,'') 
		AND scl.wChipCode = rt.wChipCode 
		AND scl.wShowType = rt.wShowType
	LEFT JOIN cteEasyBet ce
		ON ce.wSessionID = rt.wTelbSessionID
	WHERE 
		rd.wYear = @sYear 
		AND rd.wMonth = @sMonth
		AND rt.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND rd.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM dbo.eRollTranDtlForeign WITH (NOLOCK))
		AND ISNULL(rt.wShowType, '') IN ('', 'E', 'B', 'BX', 'BE')
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rt.wCardCode, 
		rr.wRollTypeCode,
		rd.wYear, 
		rd.wMonth,
		scl.wCommRate_C,
		scl.wCommRate_S,
		scl.wCommRate_I, 
		scl.wCommRate_CI,
		scl.wCommRate_MI,
		scl.wDrinkGrp, 
		scl.wDrinkRate_C,
		scl.wDrinkRate_S, 
		scl.wDrinkRate_I,  
		scl.wDrinkRate_CI,
		scl.wDrinkRate_MI,
		rt.wChipCode, 
		ISNULL(rt.wShowType, ''), 
		ISNULL(rt.wPlayType, ''), 
		ISNULL(rd.wIsMthInterestRoll,'N'), 
		ISNULL(rd.wIsLocalCapital,'N'),
		rt.wRefNoBPlay,
		rd.wFxRate, 		
		rd.wFxRateChip, 
		(CASE WHEN ISNULL(rt.wTelbSessionID,0) <= 0 THEN NULL ELSE rt.wTelbSessionID END),
		CASE WHEN ce.wSessionID IS NULL THEN 'N' ELSE 'Y' END
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0


	-- Play A for All Location Group
	IF (@sHaveMthEnd = 'N') BEGIN		
		INSERT INTO #sRollList
				( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
					wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
					wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )			
		SELECT 
			arl.wCompNo, 
			arl.wCageCodeIn, 
			arl.wAgentCodeIn, 
			arl.wTranNo, 
			arl.wChipCode,
			arl.wCurrCode,
			arl.wCardCode,
			arl.wRollTypeCode,
			arl.wYearMth,
			SUM(arl.wRoll), 
			arl.wDrinkGrp,
			arl.wDrinkRate,
			arl.wCommRate, 
			0 AS wComm, 
			arl.wShowType,
			arl.wPlayType,
			arl.wIsMthInterestRoll,
			arl.wIsLocalCapital,
			arl.wFxRate, 
			'' AS wRefNoBPlay,
			arl.wFxRateChip, 
			arl.wTelbSessionID,
			arl.wIsEasyBet
		FROM #sAgentRollLst arl WITH (NOLOCK)
		WHERE 
			ISNULL(arl.wShowType,'') IN ('','E')  -- A Play only
		GROUP BY 
			arl.wCompNo, 
			arl.wCageCodeIn, 
			arl.wAgentCodeIn, 
			arl.wTranNo, 
			arl.wChipCode,
			arl.wCurrCode,
			arl.wCardCode,
			arl.wRollTypeCode,
			arl.wYearMth,			
			arl.wDrinkGrp,
			arl.wDrinkRate,
			arl.wCommRate, 			
			arl.wShowType,
			arl.wPlayType,
			arl.wIsMthInterestRoll,
			arl.wIsLocalCapital,
			arl.wFxRate, 			
			arl.wFxRateChip, 
			arl.wTelbSessionID,
			arl.wIsEasyBet
		HAVING
			SUM(arl.wRoll) <> 0
	END

	-- Get 好E投 B Play List
	INSERT INTO #sEasyBetBPlayLst ( RowID, wCompNo, wRefNo, wSessionID, wBPlayAgentCodeIn, wCommRate, wSettleCommission )
	SELECT
		DISTINCT 
		bps.RowID, bps.wCompNo, bps.wRefNo, ett.wSessionID, bps.wBPlayAgentCodeIn, bps.wCommRate*100, bps.wSettleCommission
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
	WHERE 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND ISNULL(bps.wSettleInstantTranNo,'') = ''
		AND bps.wType = 'MTHCOMM_EB'
		AND ebpt.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND ISNULL(ebptd.wCapitalType,'') IN ('C','CM')) OR @pSettleType = 'MI')
		AND bps.wSettleCommission > 0


	-- 好E投Rolling List
	TRUNCATE TABLE #sTmpRollList
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet)		
	SELECT 
		arl.wCompNo, 
		arl.wCageCodeIn, 
		sebbpl.wBPlayAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling, 
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		sebbpl.wCommRate, 
		sebbpl.wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll, 
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		sebbpl.wRefNo, 		
		MAX(arl.wFxRateChip) AS wFxRateChip, 
		arl.wTelbSessionID, 
		'Y'
	FROM #sEasyBetBPlayLst sebbpl
	INNER JOIN #sAgentRollLst arl WITH (NOLOCK)
		ON arl.wTelbSessionID = sebbpl.wSessionID
		AND arl.wCompNo = sebbpl.wCompNo	
	WHERE 
		((ISNULL(arl.wShowType,'') IN ('B') AND sebbpl.wSettleCommission<>0) OR ISNULL(arl.wShowType,'')='BX')
		AND ((@pSettleType = 'I' AND arl.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
	GROUP BY
		arl.wCompNo, 
		arl.wCageCodeIn, 
		sebbpl.wBPlayAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		sebbpl.wCommRate, 
		sebbpl.wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll, 
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		sebbpl.wRefNo, 
		arl.wTelbSessionID
	HAVING SUM(arl.wRoll) <> 0

	-- Sum wCommission_Agent BY BPlayRefNo, 同一張B單同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wRefNoBPlay AS wRefNo,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	IF ISNULL((SELECT COUNT(*) FROM #sTmpRollList WHERE wCommission_Other < 0),0)>0
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wRefNoBPlay FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過好E投已結算B/BX數佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )			
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	


	-- 好E投新Flow Get Rolling (BE)
	TRUNCATE TABLE #sTmpRollList
	;WITH cteEasyBetNewFlowLst AS (
	SELECT e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission
	FROM eTelebetTranSettle e
	WHERE 
		e.wAgentCodeIn = @pAgentCodeIn
		AND e.wYearMth = @sYear + @sMonth
		AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
		AND ISNULL(e.wSettleInstantTranNo, '') = ''
		AND ((@pSettleType = 'I' AND e.wRollTypeCode In ('C', 'MI')) OR @pSettleType = 'MI')
	)
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet)
	SELECT 
		arl.wCompNo, 
		arl.wCageCodeIn, 
		ceb.wAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling, 
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		ceb.wCommRate, 
		ceb.wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll,
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		'' AS wRefNo, 
		MAX(arl.wFxRateChip) AS wFxRateChip, 
		ceb.wSessionID AS wTelbSessionID,
		'Y'
	FROM cteEasyBetNewFlowLst ceb
	INNER JOIN #sAgentRollLst arl
		ON arl.wTelbSessionID = ceb.wSessionID
		AND arl.wCompNo = ceb.wCompNo
		AND arl.wCageCodeIn = ceb.wCageCodeIn
		AND arl.wAgentCodeIn = ceb.wAgentCodeIn
	WHERE 
		(ISNULL(arl.wShowType,'') = 'BE' AND ceb.wSettleCommission <> 0)
		AND ((@pSettleType = 'I' AND arl.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')		
	GROUP BY
		arl.wCompNo, 
		arl.wCageCodeIn, 
		ceb.wAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		ceb.wCommRate, 
		ceb.wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll,
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		ceb.wSessionID
	Having SUM(ISNULL(arl.wRoll,0)) <>0
	
	
	-- Sum wCommission_Agent BY wTelbSessionID, 同一個電投no.同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wTelbSessionID AS wTelbSessionID,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wTelbSessionID,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wTelbSessionID = e.wTelbSessionID
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	IF ISNULL((SELECT COUNT(*) FROM #sTmpRollList WHERE wCommission_Other < 0),0)>0
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wTelbSessionID FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過好E投已結算佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END


	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	


	-- B Play / BX 偷食 Commission
	TRUNCATE TABLE #sTmpRollList
	;WITH cteBPlaySettle AS
	(
	    SELECT
			DISTINCT
			ebpt.RowID, 
			bps.wType,
			bps.wBPlayAgentCodeIn,
			ebpt.wCompCommRate,
			bps.wSettleCurrCode,
			bps.wSettleCommission,
			bps.wRefNo,
			bps.wRollTranYearMth,
			bps.wSettleInstantTranNo
		FROM eBPlayTranSettle bps WITH (NOLOCK)
		INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
			ON ebpt.wRefNo = bps.wRefNo
		INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
			ON ebpt.RowID = ebptd.wBPlayTranRID
		LEFT JOIN #sEasyBetBPlayLst sebbpl 
			ON sebbpl.wRefNo = bps.wRefNo
		WHERE 
			bps.wRollTranYearMth = @sYear + @sMonth
			AND ISNULL(bps.wSettleInstantTranNo,'') =''
			AND bps.wType IN ('MTHCOMM', 'POINTPAY')
			AND ebpt.wAgentCodeIn = @pAgentCodeIn
			AND sebbpl.wRefNo IS NULL
			AND ((@pSettleType = 'I' AND ISNULL(ebptd.wCapitalType,'') IN ('C','CM')) OR @pSettleType = 'MI')
			AND bps.wSettleCommission <> 0
	),
	cteBPlayPointPay AS (
		SELECT
			ebpts.wRefNo, ebpts.wBPlayAgentCodeIn, SUM(ebpts.wSettleDrink) AS wSettleDrink
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN cteBPlaySettle bps
			ON bps.RowID = ebpts.RowID
		WHERE
			bps.wType = 'POINTPAY'
		GROUP BY
			ebpts.wRefNo, ebpts.wBPlayAgentCodeIn
	),
	cteBPlayAgent AS (
		SELECT 
			cbs.wRefNo,
			ebpta.wAgentCodeIn 
		FROM cteBPlaySettle cbs
		INNER JOIN dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = cbs.RowID
		WHERE
			ISNULL(ebpta.wAgentCodeIn,'') <> ''
			AND ebpta.wAgentCodeIn <> cbs.wBPlayAgentCodeIn
	)
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet, wAgentCodeIn_Share, wSettleDrink, wAgentCodeIn_Drink )
	SELECT
		arl.wCompNo, 
		arl.wCageCodeIn, 
		bps.wBPlayAgentCodeIn,
		arl.wTranNo,
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wCardCode,
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling,
		arl.wDrinkGrp,
		arl.wDrinkRate,
		bps.wCompCommRate,
		bps.wSettleCommission,
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll,
		arl.wIsLocalCapital,
		arl.wFxRate,
		bps.wRefNo,
		MAX(arl.wFxRateChip) AS wFxRateChip,
		arl.wTelbSessionID,
		'N',
		CASE WHEN arl.wShowType = 'BX' THEN cba.wAgentCodeIn ELSE @pInstantCardCodeIn END,
		bpp.wSettleDrink,
		(CASE WHEN arl.wShowType='BX' AND ISNULL(bpp.wSettleDrink,0) > 0 THEN bpp.wBPlayAgentCodeIn ELSE NULL END)
	FROM cteBPlaySettle bps
	INNER JOIN #sAgentRollLst arl WITH (NOLOCK)
		ON arl.wRefNoBPlay = bps.wRefNo	
	LEFT JOIN cteBPlayPointPay bpp
		ON bpp.wRefNo = bps.wRefNo
	LEFT JOIN cteBPlayAgent cba
		ON cba.wRefNo = bps.wRefNo
	WHERE	
		bps.wType IN ('MTHCOMM')		
		AND arl.wShowType IN ('B', 'BX')
	GROUP BY
		arl.wCompNo, 
		arl.wCageCodeIn, 
		bps.wBPlayAgentCodeIn,
		arl.wTranNo,
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wCardCode,
		arl.wRollTypeCode,
		arl.wYearMth,
		arl.wDrinkGrp,
		arl.wDrinkRate,
		bps.wCompCommRate,
		bps.wSettleCommission,
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll,
		arl.wIsLocalCapital,
		arl.wFxRate,
		bps.wRefNo,
		arl.wTelbSessionID,
		cba.wAgentCodeIn,
		bpp.wSettleDrink,
		bpp.wBPlayAgentCodeIn
		
	-- Sum wCommission_Agent BY BPlayRefNo, 同一張B單同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wRefNoBPlay AS wRefNo,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	IF ISNULL((SELECT COUNT(*) FROM #sTmpRollList WHERE wCommission_Other < 0),0)>0
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wRefNoBPlay FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過已結算B/BX數佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	UPDATE strl
	SET strl.wComm = ROUND(strl.wComm, 0)
	FROM #sTmpRollList strl


	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	

	IF (@sTestMode = 'Y')
		SELECT '#sRollList', * FROM #sRollList srl


	-- #13 Check B Play Instant Card
	--IF @pCreateRec ='Y' AND ISNULL(@pInstantCardCodeInBPlay,'')=''
	--		AND ISNULL((SELECT COUNT(*) FROM #sRollList WHERE wShowType IN ('B', 'BX') AND wComm <> 0), 0) > 0
	--BEGIN
	--	SET @sRtnStatus = 'Missing  B Play Instant Card'
	--	GOTO ErrorHandle
	--END


	-- #14 Set Comm Detail List
	INSERT INTO #sCommListDtl
			( wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wChipCode, wCurrCode, wCardCode, wRollTypeCode,
				wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wRolling, wCommRate, wDrinkRate, wCommOrg,
				wDrinkShareOrg, wDrinkNonShareOrg, wComm, wDrinkShare, wDrinkNonShare, wDrinkGrp, wSettleCurrCode,
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wPlayType, wShowType, wComm_A_Play,
				wComm_B_Play, wComm_BX_Play, wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID )
	SELECT 
		r.wCompNo, 
		r.wCageCodeIn, 
		r.wAgentCodeIn, 
		r.wAgentCodeIn, 
		r.wChipCode, 
		r.wCurrCode, 
		r.wCardCode,
		r.wRollTypeCode,
		@sLocationCurrCode AS wCurrCodeLocal,
		MAX(ISNULL((CASE WHEN r.wCurrCode = @sLocationCurrCode THEN 1 ELSE cu.wFxRateDaily END),0)) AS wFxRateCurrToLocal,
		MAX(ISNULL((CASE WHEN r.wCurrCode = @sLocationCurrCode THEN 1 ELSE cu.wFxRateDivideDaily END),0)) AS wFxRateDivideCurrToLocal,
		SUM(r.wRolling), 
		MAX(ISNULL(r.wCommRate,0)) AS wCommRate, 		 
		MAX(ISNULL(r.wDrinkRate,0)) AS wDrinkRate,		
		SUM(CASE WHEN r.wShowType IN ('', 'E') THEN r.wRolling * r.wCommRate * r.wFxRateChip ELSE r.wComm END) AS wCommOrg,
		SUM(CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) AS wDrinkShareOrg,
		SUM(CASE WHEN r.wDrinkGrp = 1 THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) AS wDrinkNonShareOrg,
		ROUND(SUM((CASE WHEN r.wShowType IN ('', 'E') THEN (r.wRolling * r.wCommRate * r.wFxRateChip) ELSE r.wComm END)) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm,
		ROUND(SUM(CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) 
			* ISNULL(MAX(cu.wFxRateDaily), 1) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wDrinkShare,
		ROUND(SUM(CASE WHEN r.wDrinkGrp = 0 THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) 
			* ISNULL(MAX(cu.wFxRateDaily), 1) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wDrinkNonShare,
		r.wDrinkGrp,
		NULL AS wSettleCurrCode, 
		NULL AS wFxRateCurrToHKD, 
		NULL AS wFxRateDivideCurrToHKD, 
		r.wPlayType, 
		r.wShowType,

		ROUND(SUM(CASE WHEN r.wShowType IN ('', 'E') THEN r.wRolling * r.wCommRate * r.wFxRateChip ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm_A_Play,
		ROUND(SUM(CASE WHEN r.wShowType IN ('B', 'BE') THEN r.wComm ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm_B_Play,
		ROUND(SUM(CASE WHEN r.wShowType = 'BX' THEN r.wComm ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm_BX_Play,
		SUM(CASE WHEN r.wShowType IN ('', 'E') THEN r.wRolling * r.wCommRate * r.wFxRateChip ELSE r.wComm END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wCommCurrToLocal_Org,
		SUM(CASE WHEN r.wShowType IN ('', 'E') THEN r.wRolling * r.wCommRate * r.wFxRateChip ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wComm_A_Play_Org,
		SUM(CASE WHEN r.wShowType IN ('B', 'BE') THEN r.wComm ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wComm_B_Play_Org,
		SUM(CASE WHEN r.wShowType = 'BX' THEN r.wComm ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wComm_BX_Play_Org,
		r.wIsMthInterestRoll, 
		r.wIsLocalCapital, 
		r.wFxRate, 
		r.wRefNoBPlay,		
		r.wFxRateChip,
		r.wTelbSessionID
	FROM #sRollList r
	LEFT JOIN #sCurrList cu 
		ON cu.wCurr = r.wCurrCode 
		AND cu.wToCurr = @sLocationCurrCode
	GROUP BY 
		r.wCompNo, 
		r.wCageCodeIn, 
		r.wAgentCodeIn, 
		r.wCurrCode, 
		r.wCardCode, 
		r.wRollTypeCode,
		r.wDrinkGrp, 
		r.wChipCode,
		r.wIsMthInterestRoll, 
		r.wIsLocalCapital, 
		r.wFxRate, 
		r.wRefNoBPlay, 
		r.wPlayType, 
		r.wShowType, 
		r.wFxRateChip, 
		r.wTelbSessionID

	-- Comm Hdr
	INSERT INTO #sCommList
			(wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wCurrCode, wCardCode, wRollTypeCode, wRolling,
			wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wComm, wDrinkShare,wDrinkNonShare, wCommExpSettle,	
			wCommBFExpSettle, wCommPenaltySettle, wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
    		wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkGrp, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wSettleCurrCode, wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, 
			wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID, wLocationGrp)
		
	SELECT 
		r.wCompNo, 
		r.wCageCodeIn, 
		r.wAgentCodeIn, 
		r.wChipCode, 
		r.wCurrCode, 
		r.wCardCode,
		r.wRollTypeCode,
		SUM(r.wRolling) AS wRolling,
		SUM(r.wCommOrg) AS wCommOrg,
		SUM(r.wDrinkShareOrg) AS wDrinkShareOrg,
		SUM(r.wDrinkNonShareOrg) AS wDrinkNonShareOrg,
		ROUND(SUM(r.wComm), 0) AS wComm,
		ROUND(SUM(r.wDrinkShare), 0) AS wDrinkShare,
		ROUND(SUM(r.wDrinkNonShare), 0) AS wDrinkNonShare,
		0 AS wCommExpSettle, 
		0 AS wCommBFExpSettle, 
		0 AS wCommPenaltySettle,
		0 AS wDrinkShareSettle, 
		0 AS wDrinkNonShareSettle,
		0 AS wDrinkShare_NegativeRemain, 
		0 AS wDrinkNonShare_NegativeRemain,
		0 AS wDrinkToCash, 
		'' AS wDrinkShareExpirePeriod, 
		'' AS wDrinkNonShareExpirePeriod,
		r.wDrinkGrp,
		r.wCurrCodeLocal, 
		r.wFxRateCurrToLocal, 
		r.wFxRateDivideCurrToLocal,
		r.wSettleCurrCode, 
		r.wFxRateCurrToHKD, 
		r.wFxRateDivideCurrToHKD,
		SUM(r.wCommCurrToLocal_Org) AS wCommCurrToLocal_Org, 
		r.wIsMthInterestRoll, 
		r.wIsLocalCapital, 
		r.wFxRateRoll, 
		r.wRefNoBPlay,
		MAX(r.wFxRateChip) AS wFxRateChip,
		r.wTelbSessionID,
		slcl.wLocationGrp
	FROM #sCommListDtl r
	INNER JOIN #sLocCompList slcl
		ON slcl.wCompNo = r.wCompNo
		AND slcl.wCageCodeIn = r.wCageCodeIn
	GROUP BY 
		r.wCompNo, 
		r.wCageCodeIn, 
		r.wDrinkGrp, 
		r.wAgentCodeIn,
		r.wChipCode, 
		r.wCurrCode, 
		r.wCardCode, 
		r.wRollTypeCode,
		r.wCurrCodeLocal,
		r.wFxRateCurrToLocal, 
		r.wFxRateDivideCurrToLocal, 
		r.wSettleCurrCode, 
		r.wFxRateCurrToHKD, 
		r.wFxRateDivideCurrToHKD,
		r.wIsMthInterestRoll, 
		r.wIsLocalCapital, 
		r.wFxRateRoll, 
		r.wRefNoBPlay, 
		r.wTelbSessionID,
		slcl.wLocationGrp

	---------------------------------------------------------------------------------
	-- Add Record which have (BF Drink, Exp) but no Rolling
	IF (@pMode <>'')
	BEGIN
		;WITH cteAgent AS (
			SELECT 
				DISTINCT wCompNo, wCageCodeIn, wAgentCodeIn 
			FROM #sBFDrinkList
			UNION ALL
			SELECT 
				DISTINCT wCompNo, wCageCodeIn, wAgentCodeIn 
			FROM #sExpList
		)
		INSERT INTO #sCommList 
			(wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wCurrCode, wCardCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
			wRolling, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wComm, wDrinkShare,wDrinkNonShare, wCommExpSettle,	
			wCommBFExpSettle, wCommPenaltySettle, wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
    		wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkGrp, wAllowToUse,
			wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID)
		SELECT 
			b.wCompNo, 
			b.wCageCodeIn, 
			b.wAgentCodeIn, 
			'' AS wChipCode, 
			@sLocationCurrCode AS wCurrCode, 
			'' AS wCardCode,
			@sLocationCurrCode AS wCurrCodeLocal, 
			1 AS wFxRateCurrToLocal, 
			1 AS wFxRateDivideCurrToLocal,
			0 AS wRolling, 0 AS wCommOrg, 0 AS wDrinkShareOrg, 0 AS wDrinkNonShareOrg,
			0 AS wComm, 0 AS wDrinkShare, 0 AS wDrinkNonShare,
			0 AS wCommExpSettle, 0 AS wCommBFExpSettle, 0 AS wCommPenaltySettle,
			0 AS wDrinkShareSettle, 0 AS wDrinkNonShareSettle,
			0 AS wDrinkShare_NegativeRemain, 0 AS wDrinkNonShare_NegativeRemain,
			0 AS wDrinkToCash, 
			'' AS wDrinkShareExpirePeriod, 
			'' AS wDrinkNonShareExpirePeriod,
			0 AS wDrinkGrp, 
			'' AS wAllowToUse,
			0 AS wCommCurrToLocal_Org,
			'N' AS wIsMthInterestRoll,
			'N' AS wIsLocalCapital,
			0 AS wFxRateRoll,
			'' AS wRefNoBPlay,
			1 AS wFxRateChip,
			NULL AS wTelbSessionID
		FROM cteAgent b			
		INNER JOIN #sCommList r 
			ON r.wAgentCodeIn = b.wAgentCodeIn
	END

	----------------------------------------------------------
	-- #15 地區扣減先後次序:  Macau > Philiplines > Australia > Korea
	---------------------------------------------------------
	DECLARE 
		@slocLocationGrp_Source		VARCHAR(15), 
		@slocLocationGrp_Target		VARCHAR(15),
		@slocPriority				INT, 		
		@slocPointRatio				NUMERIC(18, 4)


	--------------------------------------------------------------------------------------
	/***************************************************
	Step 01 -> negative Card Expense Clear positive card Expense
	****************************************************/
	-- Process  negative Card Expense Clear positive card Expense
	Declare 
		@sGExpRid					BIGINT, 
		@sGExpCompNo				INT, 
		@sGExpCageCodeIn			VARCHAR(14), 
		@sGExpAgentCodeIn			VARCHAR(14), 
		@sGExpShare					NUMERIC(18,4), 
		@sGExpNonShare				NUMERIC(18,4),
		@sExpRid					BIGINT, 
		@sExpCompNo					INT, 
		@sExpCageCodeIn				VARCHAR(14), 
		@sExpAgentCodeIn			VARCHAR(14), 
		@sExpShare					NUMERIC(18,4),
		@sExpNonShare				NUMERIC(18,4), 
		@sExpDrinkGrp				INT,
		@sGExpShareRemain			NUMERIC(18,4), 
		@sGExpNonShareRemain		NUMERIC(18,4), 
		@sGExpDrinkGrp				INT,
		@sGLocationGrp				VARCHAR(15), 
		@sGCurrCode					VARCHAR(3), 
		@sGExpLocationGrp			VARCHAR(15), 
		@sGExpCurrCode				VARCHAR(3),
		@sGFxRate					NUMERIC(12,6), 
		@sGDeductRatio				NUMERIC(18, 4)


	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY
			wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE gexp_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT wAgentCodeIn, wDrinkGrp
					FROM #sExpList
				WHERE 
					wFreeExp = 'N' 
					AND wExpGroup = 'UOE' 
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY wAgentCodeIn, wDrinkGrp
			)
			SELECT 
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn, 
				(b.wExpShare - b.wExpShareSettle),
				(b.wExpNonShare - b.wExpNonShareSettle), 
				b.wDrinkGrp, 
				b.wLocationGrp, 
				b.wCurrCode
			FROM
				#sExpList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn 
				AND e.wDrinkGrp = b.wDrinkGrp
			WHERE 
				b.wFreeExp = 'N' 
				AND wExpGroup = 'UOE' 
				AND ROUND(b.wExpShare + b.wExpNonShare - b.wExpShareSettle - b.wExpNonShareSettle,0) < 0
				AND b.wLocationGrp = @slocLocationGrp_Source

		OPEN gexp_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sGExpShareRemain = @sGExpShare * -1;
			SET @sGExpNonShareRemain = @sGExpNonShare * -1;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT 
					wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpShare - e.wExpShareSettle),
					(e.wExpNonShare - e.wExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM #sExpList e
				WHERE 
					wFreeExp = 'N' 
					AND wExpGroup = 'UOE' 
					AND wAgentCodeIn = @sGExpAgentCodeIn 
					AND wDrinkGrp = @sGExpDrinkGrp
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) 
					BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				SELECT TOP 1 
					@sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sGExpShareRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sGExpShareRemain >= ((@sExpShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (((@sExpShare * -1) * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sGExpRid;
						--select 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = @sGExpShareRemain - ((@sExpShare * @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sGExpShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShareRemain * -1) WHERE wRID = @sGExpRid;
						--select 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = 0;
					END
				END
				---
				IF (@sGExpNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sGExpNonShareRemain >= ((@sExpNonShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (((@sExpNonShare * -1) * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sGExpRid;
						--SELECT 3, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = @sGExpNonShareRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sGExpNonShareRemain / @sGFxRate) * @sGDeductRatio)  WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (@sGExpNonShareRemain * -1) WHERE wRID = @sGExpRid;
						--SELECT 4, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = 0;
					END
				END

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE gexp_cursor;
		DEALLOCATE gexp_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	/********************/

	--------------------------------------------------------------------------------------
	/***************************************************
	Step 02 -> free expense (same AS Drink) - normal expense (if free expense remain, THEN change to drink)
	****************************************************/
	-- Process Free Expense (送Expense)	(Settle use negative value)
	-- use negative deduct ExpGroup='' (deduct 飛房)
	---
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE gexp_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT 
					wAgentCodeIn, wDrinkGrp
				FROM #sExpList
				WHERE 
					wFreeExp = 'N' 
					AND wExpGroup != 'UOE' 
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY wAgentCodeIn, wDrinkGrp
			)
			SELECT 
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn, 
				(b.wExpShare - b.wExpShareSettle),
				(b.wExpNonShare - b.wExpNonShareSettle), 
				b.wDrinkGrp, 
				b.wLocationGrp, 
				b.wCurrCode
			FROM
				#sExpList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn 
				AND e.wDrinkGrp = b.wDrinkGrp
			WHERE 
				b.wFreeExp = 'Y' 
				AND ROUND(b.wExpShare + b.wExpNonShare - b.wExpShareSettle - b.wExpNonShareSettle,0) < 0
				AND b.wLocationGrp = @slocLocationGrp_Source

		OPEN gexp_cursor;
		FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sGExpShareRemain = @sGExpShare * -1;
			SET @sGExpNonShareRemain = @sGExpNonShare * -1;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpShare - e.wExpShareSettle),
					(e.wExpNonShare - e.wExpNonShareSettle), 
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM #sExpList e
				WHERE 
					e.wFreeExp = 'N' 
					AND e.wExpGroup != 'UOE' 
					AND e.wAgentCodeIn = @sGExpAgentCodeIn 
					AND e.wDrinkGrp = @sGExpDrinkGrp
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY e.wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sGExpShareRemain + @sGExpNonShareRemain = 0) 
					BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 @sGFxRate = wFxRateDaily  
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sGExpShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF ( @sGExpShareRemain >= ( ( @sExpShare * @sGFxRate ) / @sGDeductRatio ) )
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare	WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sExpShare * -1 ) * @sGFxRate / @sGDeductRatio) WHERE	wRID = @sGExpRid;
						--select 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = @sGExpShareRemain - ( ( @sExpShare * @sGFxRate ) / @sGDeductRatio );
					END;
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sGExpShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShareRemain * -1) WHERE wRID = @sGExpRid;
						--select 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = 0;
					END;
				END
				---
				IF (@sGExpNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF ( @sGExpNonShareRemain >= ((@sExpNonShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (((@sExpNonShare * -1) * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sGExpRid;
						--SELECT 3, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = @sGExpNonShareRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
					END;
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sGExpNonShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (@sGExpNonShareRemain * -1) WHERE wRID = @sGExpRid;
						--SELECT 4, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = 0;
					END;
				END;

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpNonShare, @sGExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE gexp_cursor;
		DEALLOCATE gexp_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	/***************************************************
	-- Step 02.1 -> Use BF Drink - 去扣 >> 前欠消費(Normal BF Expense)
	****************************************************/
	declare 
		@sBfDrinkShareRemain				NUMERIC(18,4), 
		@sBFDrinkNonShareRemain				NUMERIC(18,4),
		@sBfDrinkShare						NUMERIC(18,4), 
		@sBfDrinkNonShare					NUMERIC(18,4),
		@sBfDrinkAgentCodeIn				VARCHAR(14),
		@sBfDrinkGrp						INT, 
		@sBfDrinkRid						BIGINT,
		@sBfDrinkCompNo						INT, 
		@sBfDrinkCageCodeIn					VARCHAR(14),
		@sBFDrinkFxRate						NUMERIC(12, 6), 
		@sBFDrinkDeductRatio				NUMERIC(18, 4)

	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
			WITH cteBFExp AS (
				SELECT
					wAgentCodeIn, wDrinkGrp
				FROM
					#sBFExp e
				WHERE
					ROUND(e.wBFExp - e.wBFExpSettle,0) > 0
					AND ISNULL(e.wExpGroup,'') = ''
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY wAgentCodeIn, wDrinkGrp
			)
			SELECT 
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn, 
				(b.wBFDrinkShare - b.wBFDrinkShareSettle),
				(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), 
				b.wDrinkGrp, 
				b.wPointFxRate, 
				b.wDeductRatio, 
				b.wLocationGrp, 
				b.wCurrCode
			FROM
				#sBFDrinkList b
			INNER JOIN cteBFExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn 
				AND e.wDrinkGrp = b.wDrinkGrp
			WHERE
				ROUND(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sBfDrinkShareRemain = @sBFDrinkShare;
			SET @sBFDrinkNonShareRemain = @sBFDrinkNonShare;

			DECLARE bfexp_cursor CURSOR FOR

				SELECT
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn,
					e.wAgentCodeIn,
					(e.wBFExpShare - e.wBFExpShareSettle),
					(e.wBFExpNonShare -e.wBFExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM
					#sBFExp e
				WHERE
					ROUND(e.wBFExp - e.wBFExpSettle,0) > 0
					AND ISNULL(e.wExpGroup,'') = ''
					AND e.wAgentCodeIn = @sBfDrinkAgentCodeIn And wDrinkGrp = @sBfDrinkGrp
				ORDER BY
					wDeductPriority
			OPEN bfexp_cursor;
			FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) 
					BREAK;

				-- Convert 欠前消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 @sGFxRate = wFxRateDaily
				FROM #sCurrList
				WHERE
					wCurr = @sGExpCurrCode
					AND wToCurr = @sGCurrCode;

				SET @sGDeductRatio = @slocPointRatio;


				IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sBfDrinkShareRemain >= ((@sExpShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;
						SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - ((@sExpShare *@sGFxRate) / @sGDeductRatio)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,	wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT 
							'BFExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare * @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,  
							@sExpShare,  
							0
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + ((@sBfDrinkShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT 
							'BFExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sBfDrinkShareRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							((@sBfDrinkShareRemain / @sGFxRate) * @sGDeductRatio),
							0

						SET @sBfDrinkShareRemain = 0;
					END
				END
				---
				IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN

					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare *@sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpNonShareSettle = wBFExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + ((@sExpNonShare *@sGFxRate)/@sGDeductRatio) WHERE wRID = @sBfDrinkRid;
						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'BFExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare * @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpNonShareSettle = wBFExpNonShareSettle + ((@sBFDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;
						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'BFExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							@sBFDrinkNonShareRemain,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							((@sBFDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio)
						
						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE bfexp_cursor;
			DEALLOCATE bfexp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	-- UPDATE Settled Expense
	UPDATE #sBFExp SET wBFExpSettle = (wBFExpShareSettle + wBFExpNonShareSettle)

	--------------------------------------------------------------------------------------
	/***************************************************
	Step 03 -> BF Drink - Current Negative Drink
			-> BF Drink - normal expense
	****************************************************/
	-- Process BF Drink Deduct (deduct 飛房first)


	-- Process BF Drink Deduct (deduct Current Negative Drink base ON Negative Rolling)
	DECLARE bfdk_cursor CURSOR FOR
		WITH cteExp AS (
			SELECT 
				wAgentCodeIn, wDrinkGrp
			FROM #sCommList b
			WHERE 
				ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle,0) < 0
			GROUP BY 
				wAgentCodeIn, wDrinkGrp
		)
		SELECT 
			b.wRID, 
			b.wCompNo, 
			b.wCageCodeIn, 
			b.wAgentCodeIn,
			(b.wBFDrinkShare - b.wBFDrinkShareSettle),
			(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), 
			b.wDrinkGrp
		FROM #sBFDrinkList b 
		INNER JOIN cteExp e 
			ON e.wAgentCodeIn = b.wAgentCodeIn 
			AND e.wDrinkGrp=b.wDrinkGrp
		WHERE 
			ROUND(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) > 0
		ORDER BY 
			b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sBfDrinkShareRemain = @sBFDrinkShare;
		SET @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT 
				wRID, 
				e.wCompNo, 
				e.wCageCodeIn, 
				e.wAgentCodeIn, 
				(e.wDrinkShare - e.wDrinkShareSettle) * -1,
				(e.wDrinkNonShare - e.wDrinkNonShareSettle) * -1, 
				e.wDrinkGrp
			FROM #sCommList e
			WHERE 
				e.wAgentCodeIn = @sBfDrinkAgentCodeIn
				AND ROUND(e.wDrinkShare + e.wDrinkNonShare - e.wDrinkShareSettle - e.wDrinkNonShareSettle,0) < 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) 
				BREAK;
			
			IF (@sBFDrinkShareRemain > 0 AND @sExpShare > 0)
			BEGIN
				IF (@sBfDrinkShareRemain >= @sExpShare)
				BEGIN
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpShare WHERE wRID = @sBfDrinkRid;
					SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - @sExpShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sBfDrinkShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain WHERE wRID = @sBfDrinkRid;
					SET @sBfDrinkShareRemain = 0;
				END
			END
			---
			IF (@sBFDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
			BEGIN
				IF (@sBFDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sExpNonShare WHERE wRID = @sBfDrinkRid;
					SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sBFDrinkNonShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;
					SET @sBFDrinkNonShareRemain = 0;
				END
			END

			-- 2016-07-14: e.g. 永利用大左, 永利積分唔夠扣, 而通用積分去扣
			IF (@sBfDrinkShareRemain > 0 AND @sExpShare = 0 AND @sBFDrinkNonShareRemain = 0 AND @sExpNonShare > 0)
			BEGIN
				IF (@sBFDrinkShareRemain >= @sExpNonShare)
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sExpNonShare WHERE wRID = @sBfDrinkRid;
					SET @sBFDrinkShareRemain = @sBFDrinkShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sBFDrinkShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkShareRemain WHERE wRID = @sBfDrinkRid;
					SET @sBFDrinkShareRemain = 0;
				END
			END

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp
	END;
	CLOSE bfdk_cursor;
	DEALLOCATE bfdk_cursor;

	---------------------------------------------------------------------------------
	--Step 03.1
	-- 用BF 積分扣 當月消費
	-- Process BF Drink Deduct (deduct 飛房first)
	------------------------------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT 
					wAgentCodeIn, wDrinkGrp
				FROM #sExpList
				WHERE 
					wFreeExp = 'N' 
					AND wExpGroup != 'UOE'
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY 
					wAgentCodeIn, wDrinkGrp
			)
			SELECT 
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn,
				(b.wBFDrinkShare - b.wBFDrinkShareSettle),
				(b.wBFDrinkNonShare - b.wBFDrinkNonShareSettle), 
				b.wDrinkGrp, 
				b.wPointFxRate, 
				b.wDeductRatio, 
				b.wLocationGrp, 
				b.wCurrCode
			FROM
				#sBFDrinkList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn 
				AND e.wDrinkGrp = b.wDrinkGrp
			WHERE 
				ROUND(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sBfDrinkShareRemain = @sBFDrinkShare;
			SET @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpShare - e.wExpShareSettle), 
					(e.wExpNonShare - e.wExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM
					#sExpList e
				WHERE
					e.wFreeExp='N' 
					AND wExpGroup != 'UOE'
					AND wAgentCodeIn = @sBfDrinkAgentCodeIn 
					AND wDrinkGrp = @sBfDrinkGrp
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sBFDrinkShareRemain + @sBFDrinkNonShareRemain = 0) 
					BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 
					@sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio=@slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);
				
				IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sBfDrinkShareRemain >= ((@sExpShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpShare *@sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;
						SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - ((@sExpShare *@sGFxRate) / @sGDeductRatio)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare * @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							@sExpShare,  
							0
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sBfDrinkShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT 
							'ExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sBfDrinkShareRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp,
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							((@sBfDrinkShareRemain / @sGFxRate) * @sGDeductRatio),  
							0

						SET @sBfDrinkShareRemain = 0;
					END
				END
				---
				IF (@sBFDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + ((@sExpNonShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare * @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare

						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sBFDrinkNonShareRemain/ @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID,wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,	wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							@sBFDrinkNonShareRemain,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							((@sBFDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio)

						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	----------------------------------------------
	-- Step 03.2 -> deduct Non-Share Expense BY BF Share-Drink if nothing BF Non-Shrink
	-- [如永利積分不足以支付, 永利消費, 會用BF 共用積分扣減 不共用消費]
	-----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT 
					wAgentCodeIn, wDrinkGrp
				FROM #sExpList
				WHERE	
					wFreeExp='N'
					AND wExpGroup != 'UOE'
					AND (wExpNonShare - wExpNonShareSettle) > 0
					AND wDrinkGrp = 1
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY 
					wAgentCodeIn, wDrinkGrp
			)
			SELECT 
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn,
				(b.wBFDrinkShare - b.wBFDrinkShareSettle),
				1 AS wDrinkGrp,
				b.wPointFxRate,
				b.wDeductRatio, 
				b.wLocationGrp, 
				b.wCurrCode
			FROM
				#sBFDrinkList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn
			WHERE
				ROUND(b.wBFDrinkShare - b.wBFDrinkShareSettle, 0) > 0
				AND b.wDrinkGrp = 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sBfDrinkNonShareRemain = @sBFDrinkNonShare;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpNonShare - e.wExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM #sExpList e
				WHERE 
					e.wFreeExp = 'N' 
					AND e.wExpGroup != 'UOE'
					AND e.wAgentCodeIn = @sBfDrinkAgentCodeIn 
					AND e.wDrinkGrp = @sBfDrinkGrp
					AND (e.wExpShare + e.wExpNonShare - e.wExpShareSettle - e.wExpNonShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sBFDrinkNonShareRemain = 0) 
					BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 @sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sBFDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpNonShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDedByBFShareDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpNonShare * @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare

						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sBFDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDedByBFShareDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sBFDrinkNonShareRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0,  
							((@sBFDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio)


						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	---------------------------------------------------------------------------------
	/***************************************************
	step 04
			-> Now It will be SET to Zero (不可使用當月食津)
			-> Current Drink - Current Negative Drink
			-> Current Drink - normal expense
	****************************************************/
	Declare 
		@sDrinkRid					BIGINT, 
		@sDrinkCompNo				INT, 
		@sDrinkCageCodeIn			VARCHAR(14), 
		@sDrinkAgentCodeIn			VARCHAR(14), 
		@sDrinkShare				NUMERIC(18,4), 
		@sDrinkNonShare				NUMERIC(18,4),
		@sDrinkShareRemain			NUMERIC(18,4), 
		@sDrinkNonShareRemain		NUMERIC(18,4), 
		@sDrinkGrp					INT

	-- Process Cur Drink Deduct (deduct Current Negative Drink base ON Negative Rolling)
	DECLARE dk_cursor CURSOR FOR
		WITH cteExp AS (
			SELECT 
				wAgentCodeIn, wDrinkGrp
			FROM #sCommList b
			WHERE 
				ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle, 0) < 0
			GROUP BY 
				wAgentCodeIn, wDrinkGrp
		)
		SELECT 
			b.wRID, 
			b.wCompNo, 
			b.wCageCodeIn, 
			b.wAgentCodeIn, 
			(b.wDrinkShare - b.wDrinkShareSettle),
			(b.wDrinkNonShare - b.wDrinkNonShareSettle), 
			b.wDrinkGrp
		FROM #sCommList b 
		INNER JOIN cteExp e 
			ON e.wAgentCodeIn = b.wAgentCodeIn 
			AND e.wDrinkGrp = b.wDrinkGrp
		WHERE 
			ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle,0) > 0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sDrinkShareRemain = @sDrinkShare;
		SET @sDrinkNonShareRemain = @sDrinkNonShare;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT 
				e.wRID, 
				e.wCompNo, 
				e.wCageCodeIn, 
				e.wAgentCodeIn, 
				(e.wDrinkShare - e.wDrinkShareSettle) * -1,
				(e.wDrinkNonShare - e.wDrinkNonShareSettle) * -1, 
				e.wDrinkGrp
			FROM #sCommList e
			WHERE 
				e.wAgentCodeIn = @sDrinkAgentCodeIn
				AND ROUND(e.wDrinkShare + e.wDrinkNonShare - e.wDrinkShareSettle - e.wDrinkNonShareSettle,0) < 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) 
				BREAK;

			IF (@sDrinkShareRemain > 0 AND @sExpShare > 0)
			BEGIN
				IF (@sDrinkShareRemain >= @sExpShare)
				BEGIN
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + @sExpShare WHERE wRID = @sDrinkRid;
					SET @sDrinkShareRemain = @sDrinkShareRemain - @sExpShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain WHERE wRID = @sDrinkRid;
					SET @sDrinkShareRemain = 0;
				END
			END
			---
			IF (@sDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
			BEGIN
				IF (@sDrinkNonShareRemain >= @sExpNonShare)
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + @sExpNonShare WHERE wRID = @sDrinkRid;
					SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sDrinkNonShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + @sDrinkNonShareRemain WHERE wRID = @sDrinkRid;
					SET @sDrinkNonShareRemain = 0;
				END
			END

			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;

	---------------------------------------------------------------------------------
	-- Process Cur Drink Deduct (deduct 飛房first)
	-- 因mAgent.wElitMember ='Royality' 會在澳門 得到積分
	------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE dk_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT 
					wAgentCodeIn, wDrinkGrp
				FROM #sExpList
				WHERE 
					wFreeExp='N' 
					AND wExpGroup != 'UOE' 
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY 
					wAgentCodeIn, wDrinkGrp
			)
			SELECT 
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn, 
				(b.wDrinkShare -b.wDrinkShareSettle),
				(b.wDrinkNonShare - b.wDrinkNonShareSettle), 
				b.wDrinkGrp, 
				b.wLocationGrp, 
				b.wCurrCode
			FROM #sCommList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn 
				AND e.wDrinkGrp = b.wDrinkGrp
			WHERE 
				ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle,0) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare;
			Set @sDrinkNonShareRemain = @sDrinkNonShare;
			-----
			DECLARE exp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(wExpShare - wExpShareSettle), 
					(wExpNonShare - wExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM #sExpList e
				WHERE 
					wFreeExp='N' 
					AND wExpGroup != 'UOE' 
					AND wAgentCodeIn = @sDrinkAgentCodeIn 
					AND wDrinkGrp = @sDrinkGrp
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND e.wLocationGrp=@slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain + @sDrinkNonShareRemain = 0) 
					BREAK;

				-- Convert 消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 @sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode

				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sDrinkShareRemain >= ((@sExpShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + ((@sExpShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sDrinkRid;
						SET @sDrinkShareRemain = @sDrinkShareRemain - ((@sExpShare * @sGFxRate) / @sGDeductRatio)

						-- add Detail Settlement List (Current Drink)
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare * @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							@sExpShare, 
							0
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain WHERE wRID = @sDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sBfDrinkShareRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							((@sDrinkShareRemain / @sGFxRate) * @sGDeductRatio), 
							0

						SET @sDrinkShareRemain = 0;
					END
				END
				---
				IF (@sDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sDrinkNonShareRemain >= (@sExpNonShare * @sGFxRate * @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + ((@sExpNonShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare * @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0,  
							@sExpNonShare

						SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle  + @sDrinkNonShareRemain WHERE wRID = @sDrinkRid;

						-- add Detail Settlement List (Curr Drink)
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID,wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							@sDrinkNonShareRemain,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							((@sDrinkNonShareRemain / @sGFxRate) * @sGDeductRatio)


						SET @sDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sDrinkRid, @sDrinkCompNo, @sDrinkCageCodeIn, @sDrinkAgentCodeIn, @sDrinkShare, @sDrinkNonShare, @sDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;
--SELECT * FROM #sExpList --WHERE wExpNonShareSettle > 0 OR wExpShareSettle >0
--SELECT * FROM #sCommList WHERE wDrinkNonShareSettle <>0 OR wDrinkShareSettle <> 0
/********************/
	
	---------------------------------------------------------------------------------
	/***************************************************
	step 05 -> Clear Remain Free Drink
	****************************************************/
	----- No Current Drink at Instant Settle
	----- if have free expense THEN clear (no remain free expense can change to drink at Instant Settle)
	INSERT INTO #sSettleSet	(wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkPeriod, wDrinkStatus)		
	SELECT wCompNo, s.wCageCodeIn, '', 0 AS wDrinkPeriod, 'O' 
	FROM dbo.eSettleItemSet s
	WHERE 
		s.wRollTypeCode ='C' 
		AND s.wType='D'
		AND (wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth))
		AND wLineGrp = @pLineGrp


	UPDATE c 
	SET wDrinkShareExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH,
				(CASE WHEN s.wDrinkPeriod IN (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
	FROM #sSettleSet s 
	INNER JOIN #sExpList c 
		ON c.wCompNo = s.wCompNo 
		AND c.wCageCodeIn = s.wCageCodeIn
	WHERE 
		c.wFreeExp = 'Y' 
		AND c.wDrinkShareExpirePeriod = '' 
		AND (c.wExpShare - c.wExpShareSettle) < 0

	UPDATE c 
	SET wDrinkNonShareExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH,
				(CASE WHEN s.wDrinkPeriod IN (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
	FROM #sSettleSet s 
	INNER JOIN #sExpList c 
	ON c.wCompNo = s.wCompNo
	WHERE 
		c.wFreeExp='Y' 
		AND c.wDrinkNonShareExpirePeriod = '' 
		AND (c.wExpNonShare - c.wExpNonShareSettle) < 0


	---	Apply Default Setting which have no individual Setting (for Current Month Drink)
	UPDATE c 
	SET wDrinkShareExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH,
				(CASE WHEN s.wDrinkPeriod IN (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
	FROM #sSettleSet s 
	INNER JOIN #sCommList c 
		ON c.wCompNo = s.wCompNo 
		AND c.wCageCodeIn = s.wCageCodeIn -- #1
	WHERE 
		s.wDrinkStatus = 'O' 
		AND c.wAgentCodeIn IS NOT NULL 
		AND c.wDrinkShareExpirePeriod = ''
		AND c.wDrinkShare > 0

	UPDATE c 
	SET wDrinkNonShareExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH,
				(CASE WHEN s.wDrinkPeriod IN (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
	FROM #sSettleSet s 
	INNER JOIN #sCommList c 
		ON c.wCompNo = s.wCompNo 
		AND c.wCageCodeIn = s.wCageCodeIn -- #1
	WHERE 
		s.wDrinkStatus = 'O' 
		AND c.wAgentCodeIn IS NOT NULL 
		AND c.wDrinkNonShareExpirePeriod = ''
		And c.wDrinkNonShare > 0

	---------------------------------------------------------------------------------
	/***************************************************
	step 06 -> check (Free Expense + BF Drink + current) > card expense  OR NOT (Create Compare List)
			  Rule 1: if total drink < card expense, THEN (total drink * 0.8)
			  Rule 2: if total drink >= card expense, THEN (card expense / 0.8)
			   Create Deduct List of Free Expense, BF Drink, Current Drink, Card expense base ON Compare

	--	Remark: card expense = [BF Card Expense + Current Card Expense]
	****************************************************/
	;WITH cteCurDrinkLst AS (
		SELECT 
			c.wAgentCodeIn, 
			SUM(c.wDrinkShare - c.wDrinkShareSettle) AS wCurDrink
		FROM #sCommList c
		GROUP BY c.wAgentCodeIn
	),
	cteFreeExpLst AS (
		SELECT 
			c.wAgentCodeIn, 
			ROUND(SUM((c.wExpShare - c.wExpShareSettle) * curr.wFxRateDaily * -1), 0) AS wFreeExp
		FROM #sExpList c
		INNER JOIN #sCurrList curr 
			ON curr.wCurr=c.wCurrCode
		WHERE 
			c.wFreeExp = 'Y' 
			AND (ROUND((c.wExpShare- c.wExpShareSettle) * curr.wFxRateDaily, 0) * -1) > 0 
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY c.wAgentCodeIn
	),
	cteBFDrinkLst AS (
		SELECT 
			c.wAgentCodeIn, 
			ROUND(SUM((c.wBFDrinkShare - c.wBFDrinkShareSettle) * curr.wFxRateDaily),4) AS wBFDrink
		FROM #sBFDrinkList c
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = c.wCurrCode
		WHERE 
			((c.wBFDrinkShare - c.wBFDrinkShareSettle) * curr.wFxRateDaily ) > 0 
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY c.wAgentCodeIn
	),
	cteExpLst AS (
		SELECT 
			e.wAgentCodeIn, 
			ROUND(SUM((e.wExpShare - e.wExpShareSettle) * curr.wFxRateDaily),4) AS wCardExp
		FROM #sExpList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		WHERE 
			e.wFreeExp = 'N' 
			AND e.wExpGroup = 'UOE' 
			AND (e.wExpShare - e.wExpShareSettle) > 0 
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY e.wAgentCodeIn
	),
	cteBFExpLst AS (
		SELECT 
			e.wAgentCodeIn, 
			ROUND(SUM((wBFExp - wBFExpSettle) * curr.wFxRateDaily),4) AS wCardBFExp
		FROM #sBFExp e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		WHERE 
			e.wExpGroup = 'UO' 
			AND (e.wBFExp - e.wBFExpSettle) >0 
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY wAgentCodeIn
	)
	INSERT INTO #sDrinkCompareList 
		(wAgentCodeIn, wFreeExp, wBFDrink, wCurDrink, wCardExp, wDrinkConvert,
		wCardExpConvert, wConvertDiff, wIsCardExpRule, wDrinkDeduct, wCardExpDeduct, wLocationGrp, wCurrCode)
	SELECT 
		bfd.wAgentCodeIn, 
		ISNULL(wFreeExp,0) AS wFreeExp, 
		ISNULL(wBFDrink,0) AS wBFDrink, 
		ISNULL(wCurDrink,0) AS wCurDrink, 
		(ISNULL(wCardExp ,0) + ISNULL(wCardBFExp ,0)) AS wCardExp,
		---
		ROUND((
			(ISNULL(wFreeExp,0) + ISNULL(wBFDrink,0) + ISNULL(wCurDrink,0)) *
			(CASE WHEN ISNULL(wFreeExp,0) + ISNULL(wBFDrink,0) + ISNULL(wCurDrink,0) >= (ISNULL(wCardExp ,0) + ISNULL(wCardBFExp ,0))
			THEN 1 
			ELSE @sConvertRatio 
			END)),0) AS wDrinkConvert,
		---
		ROUND((
			(ISNULL(wCardExp ,0) + ISNULL(wCardBFExp ,0)) /
			(CASE WHEN ISNULL(wFreeExp,0) + ISNULL(wBFDrink,0) + ISNULL(wCurDrink,0) >= (ISNULL(wCardExp ,0) + ISNULL(wCardBFExp ,0))
			THEN @sConvertRatio 
			ELSE 1 
			END)),0) AS wCardExpConvert,
		0 AS wConvertDiff,
		(CASE WHEN ISNULL(wFreeExp,0) + ISNULL(wBFDrink,0) + ISNULL(wCurDrink,0) >= (ISNULL(wCardExp ,0) + ISNULL(wCardBFExp ,0))
		THEN 'Y' 
		ELSE 'N' END) AS wIsCardExpRule,
		0 AS wDrinkDeduct, 
		0 AS wCardExpDeduct,	
		@pLocationGrp, 
		@sCompCurrCode
	FROM cteCurDrinkLst bfd
	LEFT JOIN cteFreeExpLst fp 
		ON fp.wAgentCodeIn = bfd.wAgentCodeIn
	LEFT JOIN cteBFDrinkLst cd 
		ON cd.wAgentCodeIn = bfd.wAgentCodeIn
	LEFT JOIN cteExpLst ex 
		ON ex.wAgentCodeIn = bfd.wAgentCodeIn
	LEFT JOIN cteBFExpLst bfexp 
		ON bfexp.wAgentCodeIn = bfd.wAgentCodeIn
	

	-- Delete if no Drink OR no Exp
	DELETE #sDrinkCompareList WHERE (wFreeExp = 0 AND wBFDrink = 0 AND wCurDrink = 0) OR wCardExp=0
	-- Use Converted Drink - Converted Card Exp, if IS Card Exp Rule AND Diff <0 THEN drink * 0.8
	UPDATE #sDrinkCompareList SET wConvertDiff = wDrinkConvert - wCardExpConvert;
	UPDATE #sDrinkCompareList 
	SET 
		wDrinkConvert = ROUND((wFreeExp + wBFDrink + wCurDrink) * @sConvertRatio, 2),
		wCardExpConvert = wCardExp, 
		wConvertDiff = ROUND(((wFreeExp + wBFDrink + wCurDrink) * @sConvertRatio) - wCardExp, 2),
		wIsCardExpRule = ''
	WHERE 
		wIsCardExpRule = 'Y' 
		AND wConvertDiff < 0

	UPDATE #sDrinkCompareList 
	SET 
		wDrinkDeduct = wFreeExp + wBFDrink + wCurDrink - CASE WHEN wConvertDiff >= 0 THEN wConvertDiff ELSE 0 END, 
		wCardExpDeduct = wCardExp + CASE WHEN wConvertDiff >= 0 THEN 0 ELSE wConvertDiff END


	DECLARE 
		@sDrinkRatio	NUMERIC(12,6), 
		@sCardExpRatio	NUMERIC(12,6)

	--Rule 2: if total drink >= card expense, THEN (card expense / 0.8)
	IF EXISTS(
		SELECT * FROM #sDrinkCompareList 
		WHERE 
			(wFreeExp + wBFDrink + wCurDrink) >= wCardExp 
			AND wCardExpConvert > wCardExp)
	BEGIN
		SET @sDrinkRatio = 1
		SET @sCardExpRatio = 1.25
	END
	ELSE
	BEGIN		
		SET @sDrinkRatio = 0.8
		SET @sCardExpRatio = 1
	END


	/***************************************************
	step 07 -> Apply Deduct to Free Expense, BF Drink, Current Drink, Card expense base ON deduct List at step 06
	****************************************************/
	Declare 
			@sSpType				VARCHAR(20),
			@sSpAgentCodeIn			VARCHAR(14), 
			@sSpDrinkDeduct			NUMERIC(18,4), 
			@sSpCardExpDeduct		NUMERIC(18,4), 
			@sSpDrinkGrp			INT,
			@sSpDrinkDeductRemain	NUMERIC(18,4), 
			@sSpCardExpDeductRemain NUMERIC(18,4)


	----------------------------------------------------
	----- 用 Free Card Expense 去扣減 Card BF Expense
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			WITH cteTran AS
			(
				SELECT 
					'FREECARDEXP' AS wType,
					1 AS wProcessPriority,  
					0 AS wGloablUse, 
					c.wDeductPriority AS wSettleSeqNo, 
					0 AS wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					((c.wExpShare - c.wExpShareSettle) * -1) AS wDrinkShare, 
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sExpList c
				WHERE
					c.wDrinkGrp = 0 
					AND c.wFreeExp='Y' 
					AND ((c.wExpShare- c.wExpShareSettle) * -1) > 0 
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
				union all
				SELECT
					'BFDRINK' AS wType,
					2 AS wProcessPriority, 
					c.wGlobalUse, 
					c.wSettleSeqNo, 
					c.wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) AS wDrinkShare,
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sBFDrinkList c
				WHERE
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) > 0 					
					AND c.wDrinkGrp = 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
			)
			SELECT
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			FROM
				cteTran
			ORDER BY
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wBFExpShare-wBFExpShareSettle), e.wLocationGrp, e.wCurrCode
				FROM #sBFExp e
				WHERE 
					wExpGroup = 'UO'
					AND (wBFExpShare - wBFExpShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) 
					BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				SELECT 
					TOP 1 
					@sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card BF Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								@sGExpShare, 
								0
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio)
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp,
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + (@sDrinkShareRemain) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								@sDrinkShareRemain, 
								0,
								@sExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	----------------------------------------------------
	----- 用 Free Card Expense 去扣減 Card BF Expense (Current Drink)
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			WITH cteTran AS
			(
				SELECT 
					'FREECARDEXP' AS wType,
					1 AS wProcessPriority, 
					0 AS wGloablUse, 
					c.wDeductPriority AS wSettleSeqNo, 
					0 AS wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					((c.wExpShare - c.wExpShareSettle)  * -1) AS wDrinkShare, 
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sExpList c
				WHERE
					c.wDrinkGrp = 0 
					AND c.wFreeExp = 'Y' 
					AND ((c.wExpShare - c.wExpShareSettle) * -1) > 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
				UNION ALL
				SELECT
					'BFDRINK' AS wType,
					2 AS wProcessPriority, 
					0 AS wGlobalUse,  
					0 AS wSettleSeqNo, 
					0 AS wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					(c.wDrinkShare - c.wDrinkShareSettle) AS wDrinkShare,
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sCommList c
				WHERE
					(c.wDrinkShare - c.wDrinkShareSettle) > 0 					
					AND c.wDrinkGrp = 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
			)
			SELECT
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			FROM
				cteTran
			ORDER BY
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				SELECT wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wBFExpShare - wBFExpShareSettle), e.wLocationGrp, e.wCurrCode
				FROM #sBFExp e
				WHERE 
					wExpGroup = 'UO'
					AND (wBFExpShare - wBFExpShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) 
					BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				SELECT 
					TOP 1 @sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card BF Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByCurDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio)

					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType='FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardBFExpByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	----------------------------------------------------
	----- 用 Free Card Expense 去扣減Card Expense
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			WITH cteTran AS
			(
				SELECT 
					'FREECARDEXP' AS wType,
					1 AS wProcessPriority,  
					0 AS wGloablUse, 
					c.wDeductPriority AS wSettleSeqNo, 
					0 AS wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					((c.wExpShare- c.wExpShareSettle)  * -1) AS wDrinkShare, 
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sExpList c
				WHERE
					c.wDrinkGrp = 0 
					AND c.wFreeExp='Y' 
					AND ((c.wExpShare - c.wExpShareSettle) * -1) > 0 
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
				UNION ALL
				SELECT
					'BFDRINK' AS wType,
					2 AS wProcessPriority, 
					c.wGlobalUse, 
					c.wSettleSeqNo, 
					c.wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) AS wDrinkShare,
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sBFDrinkList c
				WHERE
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) > 0 					
					AND c.wDrinkGrp = 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
			)
			SELECT
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			FROM
				cteTran
			ORDER BY
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpShare - e.wExpShareSettle), 
					e.wLocationGrp, 
					e.wCurrCode
				FROM #sExpList e
				WHERE 
					e.wDrinkGrp = 0 
					AND e.wFreeExp = 'N' 
					AND e.wExpGroup = 'UOE'
					AND (e.wExpShare - e.wExpShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) 
					BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				SELECT 
					TOP 1 
					@sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDedByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END

						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio)
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sDrinkShareRemain WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDedByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain), 0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								(@sDrinkShareRemain * @sDrinkRatio / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	----------------------------------------------------
	----- 用 Free Card Expense 去扣減Card Expense (Current Drink)
	----------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			WITH cteTran AS
			(
				SELECT 
					'FREECARDEXP' AS wType,
					1 AS wProcessPriority,  
					0 AS wGloablUse, 
					c.wDeductPriority AS wSettleSeqNo, 
					0 AS wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					((c.wExpShare- c.wExpShareSettle) * -1) AS wDrinkShare, 
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sExpList c
				WHERE
					c.wDrinkGrp = 0 
					AND c.wFreeExp = 'Y' 
					AND ((c.wExpShare - c.wExpShareSettle) * -1) > 0 
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
				UNION ALL
				SELECT
					'CURDRINK' AS wType,
					2 AS wProcessPriority, 
					0 AS wGlobalUse, 
					0 AS wSettleSeqNo, 
					0 AS wPointTypeSeqNo,
					c.wRID, 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					(c.wDrinkShare - c.wDrinkShareSettle) AS wDrinkShare,
					c.wLocationGrp, 
					c.wCurrCode
				FROM
					#sCommList c
				WHERE
					(c.wDrinkShare - c.wDrinkShareSettle) > 0 					
					AND c.wDrinkGrp = 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
			)
			SELECT
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode
			FROM
				cteTran
			ORDER BY
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sDrinkShareRemain = @sDrinkShare

			DECLARE gexp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpShare - e.wExpShareSettle), 
					e.wLocationGrp, 
					e.wCurrCode
				FROM #sExpList e
				WHERE 
					e.wDrinkGrp = 0 
					AND e.wFreeExp = 'N' 
					AND e.wExpGroup = 'UOE'
					AND (e.wExpShare - e.wExpShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
				ORDER BY
					wDeductPriority
			OPEN gexp_cursor;
			FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sDrinkShareRemain = 0) 
					BREAK;

				-- Get Convert 消費's CurrCode ----> 使用 貨幣 去比較 是否足夠扣
				SELECT 
					TOP 1 
					@sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDedByCurDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0
						END
						
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare * @sGFxRate * @sGDeductRatio * @sCardExpRatio)
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList Set wExpShareSettle = wExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
							SELECT  
								'CardExpDedByCurDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								@sDrinkShareRemain, 
								0,
								@sExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) / @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0
						END

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode
		END;
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	---------------------------------------------------------------------------------
	-- Expense Remain (未扣佣金前)
	UPDATE #sExpList 
	SET 
		wExpShareRemain = wExpShare - wExpShareSettle,
		wExpNonShareRemain = wExpNonShare - wExpNonShareSettle
	WHERE 
		wFreeExp = 'N'
	
	-- Negative Drink Remain (未扣佣金前)
	UPDATE #sCommList 
	SET 
		wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
		wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
	WHERE 
		ROUND(wDrinkShare + wDrinkNonShare - wDrinkShareSettle - wDrinkNonShareSettle, 0) < 0


	---------------------------------------------------------------------------------
	/***************************************************
	step 08 -> Use Commission to deduct Remain Negative Drink, Remain Expense, BF Expense, Penalty
	****************************************************/
	-- Process Deduct Negative Drink (Use Comm)
	DECLARE 
		@sCommRid					BIGINT, 
		@sCommCompNo				INT, 
		@sCommCageCodeIn			VARCHAR(14), 
		@sCommAgentCodeIn			VARCHAR(14), 
		@sComm						NUMERIC(18,4),
		@sCommRemain				NUMERIC(18,4)
	---------
	DECLARE dk_cursor CURSOR FOR
		WITH cteExp AS (
			SELECT 
				wAgentCodeIn
			FROM #sCommList b
			WHERE 
				ROUND(b.wDrinkShare + b.wDrinkNonShare - b.wDrinkShareSettle - b.wDrinkNonShareSettle, 0) < 0
			GROUP BY 
				wAgentCodeIn
		)
		SELECT 
			b.wRID, 
			b.wCompNo, 
			b.wCageCodeIn, 
			b.wAgentCodeIn, 
			ROUND(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle, 0)
		FROM #sCommList b 
		INNER JOIN cteExp e 
			ON e.wAgentCodeIn = b.wAgentCodeIn
		WHERE 
			ROUND(wComm - wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle, 0) > 0
	OPEN dk_cursor;
	FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sCommRemain = @sComm;
		-----
		DECLARE exp_cursor CURSOR FOR
			SELECT 
				e.wRID, 
				e.wCompNo, 
				e.wCageCodeIn, 
				e.wAgentCodeIn, 
				(e.wDrinkShare - e.wDrinkShareSettle) * -1,
				(e.wDrinkNonShare - e.wDrinkNonShareSettle) * -1
			FROM #sCommList e
			WHERE 
				e.wAgentCodeIn = @sCommAgentCodeIn
				AND ROUND(e.wDrinkShare + e.wDrinkNonShare - e.wDrinkShareSettle - e.wDrinkNonShareSettle, 0) < 0
		OPEN exp_cursor;
		FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sCommRemain = 0) 
				BREAK;

			IF (@sCommRemain > 0 AND @sExpShare > 0)
			BEGIN
				IF (@sCommRemain >= @sExpShare)
				BEGIN
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sExpShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sExpShare WHERE wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sBfDrinkShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sCommRemain WHERE wRID = @sCommRid;
					SET @sCommRemain = 0;
				END
			END
			----
			IF (@sCommRemain > 0 AND @sExpNonShare > 0)
			BEGIN
				IF (@sCommRemain >= @sExpNonShare)
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sExpNonShare * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sExpNonShare WHERE wRID = @sCommRid;
					SET @sCommRemain = @sCommRemain - @sExpNonShare;
				END
				ELSE
				BEGIN
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sBFDrinkNonShareRemain * -1) WHERE wRID = @sExpRid;
					UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sCommRemain WHERE wRID = @sCommRid;
					SET @sCommRemain = 0;
				END
			END
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare
		END;
		CLOSE exp_cursor;
		DEALLOCATE exp_cursor;
		------
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm
	END;
	CLOSE dk_cursor;
	DEALLOCATE dk_cursor;


	---------------------------------------
	-- UPDATE Settle Commission Priority No.
	---------------------------------------
	UPDATE e 
	SET
		e.wSettleSeqNo = cp.wPriority
	FROM #sCommList e
	INNER JOIN #sSettleCurrPrioritySet cp 
		ON cp.wLocationGrp_Source = e.wLocationGrp 
		AND cp.wCurrCode = e.wCurrCode 
		AND cp.wLocationGrp_Target = @pLocationGrp
	-----------------------------------------

	---------------------------------------------------------------------------------
	-- Step 08.1
	-- Process Deduct Expense (Use Comm)
	------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'COMM'
		ORDER BY wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE dk_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT 
					wAgentCodeIn
				FROM #sExpList e
				WHERE 
					wFreeExp = 'N' 
					AND (wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND wLocationGrp = @slocLocationGrp_Target
				GROUP BY wAgentCodeIn
			)
			SELECT
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn, 
				(b.wCommOrg - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle), 
				b.wCurrCode, 
				b.wLocationGrp				
			FROM
				#sCommList b 
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn			
			WHERE
				(wCommOrg- wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				wSettleSeqNo
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGCurrCode , @sGLocationGrp
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sCommRemain = @sComm;
			-----

			DECLARE exp_cursor CURSOR FOR
				SELECT 
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn, 
					e.wAgentCodeIn, 
					(e.wExpShare - e.wExpShareSettle), 
					(e.wExpNonShare - e.wExpNonShareSettle), 
					e.wCurrCode, 
					e.wLocationGrp
				FROM #sExpList e
				WHERE 
					wFreeExp = 'N' 
					AND wAgentCodeIn = @sCommAgentCodeIn 
					AND	(wExpShare + wExpNonShare - wExpShareSettle - wExpNonShareSettle) > 0
					AND e.wLocationGrp = @slocLocationGrp_Target
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sGExpCurrCode, @sGExpLocationGrp
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sCommRemain = 0) 
					BREAK;

				-- Convert 消費's CurrCode ----> Commission's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 @sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sCommRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + ((@sExpShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - ((@sExpShare * @sGFxRate) / @sGDeductRatio)
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare * @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							@sExpShare,  
							0
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sCommRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sCommRemain WHERE wRID = @sCommRid;
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGCurrCode,
							@sCommRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,  
							((@sCommRemain / @sGFxRate) * @sGDeductRatio),  
							0

						SET @sCommRemain = 0;
					END
				END
				----
				IF (@sCommRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpNonShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + ((@sExpNonShare *@sGFxRate)/@sGDeductRatio) WHERE wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - ((@sExpNonShare * @sGFxRate) / @sGDeductRatio);
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare * @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (@sCommRemain / @sGFxRate) * @sGDeductRatio WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sCommRemain WHERE wRID = @sCommRid;
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							@sCommRemain,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							((@sCommRemain/ @sGFxRate) * @sGDeductRatio)

						SET @sCommRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sGExpCurrCode, @sGExpLocationGrp
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGCurrCode, @sGLocationGrp
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	---------------------------------------------------------------------------------
	-- Step 08.2
	-- Process Deduct BF Expense (Use Comm)  因直接用佣金扣減, 不理會(共用/不共用)
	--------------------------------------------------------------
	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'COMM'
		ORDER BY
			wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE dk_cursor CURSOR FOR
			WITH cteExp AS (
				SELECT
					wAgentCodeIn
				FROM
					#sBFExp e
				WHERE
					e.wLocationGrp = @slocLocationGrp_Target
				GROUP BY
					wAgentCodeIn
			)
			SELECT
				b.wRID, b.wCompNo, b.wCageCodeIn, b.wAgentCodeIn, (b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle), b.wLocationGrp, b.wCurrCode
			FROM #sCommList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn			
			WHERE
				(b.wCommOrg - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				b.wSettleSeqNo
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			SET @sCommRemain = @sComm;
			-----
			DECLARE exp_cursor CURSOR FOR
					SELECT
						wRID, e.wCompNo, e.wCageCodeIn, wAgentCodeIn, (wBFExp - wBFExpSettle), wLocationGrp, wCurrCode
					FROM
						#sBFExp e
					WHERE
						wAgentCodeIn = @sCommAgentCodeIn 
						AND (wBFExp - wBFExpSettle) > 0
						AND e.wLocationGrp=@slocLocationGrp_Target
					ORDER BY
						e.wDeductPriority
			OPEN exp_cursor;
			FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sCommRemain = 0) 
					BREAK;
				-- Convert Bf Exp消費's CurrCode ----> Commission's CurrCode 去比較 是否足夠扣
				SELECT 
					TOP 1 
					@sGFxRate = wFxRateDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode

				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1)

				IF (@sCommRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpShare * @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpSettle = wBFExpSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommBFExpSettle = wCommBFExpSettle + ((@sExpShare * @sGFxRate) / @sGDeductRatio) WHERE wRID = @sCommRid;

						SET @sCommRemain = @sCommRemain - ((@sExpShare * @sGFxRate) / @sGDeductRatio)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'BFExpDeductByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare * @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,  
							@sExpShare,  
							0
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpSettle = wBFExpSettle + ((@sCommRemain / @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommBFExpSettle = wCommBFExpSettle + @sCommRemain WHERE wRID = @sCommRid;

						-- add Expense Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount)
						SELECT  
							'BFExpDeductByComm', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sCommRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,
							((@sCommRemain / @sGFxRate) * @sGDeductRatio),  
							0

						SET @sCommRemain = 0;
					END
				END

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	-- #16 Insert MthEndList
	---------------------------------------------------------------------------------
	INSERT INTO #sMthEndLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wChipCode, wCurrCode, wCardCode, wCurrCodeLocal,
				wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll,
				wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink,
				wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm,
				wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm,
				wCurTotDrink, wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare,
				wDrinkRemain, wDrinkToNextMonth, wDrinkPeriod, wDrinkToCash, wExpRemain, wCommission, wSettleCurrCode, wFxRateCurrToHKD,
				wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wTranType, wCommission_Org,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wTelbSessionID, wShowType )
	SELECT 
		c.wCompNo, 
		c.wCageCodeIn, 
		c.wAgentCodeIn, 
		'', 
		c.wChipCode,
		@sLocationCurrCode AS wCurrCode,
		'' AS wCardCode,
		@sLocationCurrCode AS wCurrCodeLocal, 
		1 AS wFxRateCurrToLocal, 
		1 AS wFxRateDivideCurrToLocal,
		SUM((CASE WHEN c.wRollTypeCode = 'C' THEN wRolling ELSE 0 END)) AS wC_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'C' THEN wComm ELSE 0 END)) AS wC_Comm,
		SUM((CASE WHEN c.wRollTypeCode = 'C' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wC_Drink,

		SUM((CASE WHEN c.wRollTypeCode = 'S' THEN wRolling ELSE 0 END)) AS wS_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'S' THEN wComm ELSE 0 END)) AS wS_Roll,
		SUM((CASE WHEN c.wRollTypeCode = 'S' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wS_Drink,

		SUM((CASE WHEN c.wRollTypeCode = 'I' THEN wRolling ELSE 0 END)) AS wI_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'I' THEN wComm ELSE 0 END)) AS wI_Roll,
		SUM((CASE WHEN c.wRollTypeCode = 'I' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wI_Drink,

		SUM((CASE WHEN c.wRollTypeCode = 'CI' THEN wRolling ELSE 0 END)) AS wCI_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'CI' THEN wComm ELSE 0 END)) AS wCI_Roll,
		SUM((CASE WHEN c.wRollTypeCode = 'CI' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wCI_Drink,

		SUM((CASE WHEN c.wRollTypeCode = 'MI' THEN wRolling ELSE 0 END)) AS wMI_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'MI' THEN wComm ELSE 0 END)) AS wMI_Comm,
		SUM((CASE WHEN c.wRollTypeCode = 'MI' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wMI_Drink,

		0 AS wBFDrink,
		0 AS wBFDrinkDeduct,
		0 AS wBFExp,
		0 AS wBFExpDeduct, 
		0 AS wPenaltyDeduct,
		0 AS Penalty, 
		0 AS wBFPenalty, 	
		SUM(wComm) AS wCurTotComm, 
		SUM(wDrinkShare + wDrinkNonShare) AS wCurTotDrink,
		0 AS wCurTotExp, 
		0 AS wCurTotExp_Card,
		ROUND(SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
		ROUND(SUM((CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare,
		ROUND(SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				(CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				),0) AS wDrinkRemain,
		SUM((CASE WHEN wDrinkShareExpirePeriod > @pYearMth THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				(CASE WHEN wDrinkNonShareExpirePeriod > @pYearMth THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				) AS wDrinkToNextMonth,
		Sum(c.wDrinkToCash) AS wDrinkToCash, 
		0 AS wDrinkPeriod, 
		0 AS wExpRemain,
		ROUND(SUM(wComm - wCommPenaltySettle),0) AS wCommission,
		MAX((CASE WHEN ISNULL(c.wSettleCurrCode, '') <> '' THEN c.wSettleCurrCode ELSE NULL END)) AS wSettleCurrCode,
		MAX((CASE WHEN ISNULL(c.wSettleCurrCode, '') <> '' THEN ISNULL(cu.wFxRateDaily,1) ELSE NULL END)) AS wFxRateCurrToHKD,
		MAX((CASE WHEN ISNULL(c.wSettleCurrCode, '') <> '' THEN ISNULL(cu.wFxRateDivideDaily,1) ELSE NULL END)) AS wFxRateDivideCurrToHKD,		
		(CASE WHEN MAX(ISNULL(c.wSettleCurrCode, '')) <> '' THEN
				ROUND(SUM((wComm - ISNULL(wCommBFExpSettle,0)-ISNULL(wCommPenaltySettle,0))
							* c.wFxRateDivideCurrToLocal / c.wFxRateCurrToLocal		--- reverse Location Currency to Rolling Currency
							* c.wFxRateCurrToHKD / c.wFxRateDivideCurrToHKD), 0)
			ELSE NULL END) AS wCommissionHKD,
		NULL AS wCommissionCutoffHKD,
		'H',   -- exclude wCommExpSettle
		SUM(wCommCurrToLocal_Org - wCommBFExpSettle-wCommPenaltySettle) AS wCommission_Org,
		'N' AS wIsMthInterestRoll, 
		'N' AS wIsLocalCapital, 
		0 AS wFxRateRoll, 
		'' AS wRefNoBPlay, 
		NULL AS wTelbSessionID, 
		'' AS wShowType
	FROM #sCommList c 
	LEFT JOIN #sCurrList cu 
		ON cu.wCurr = @sLocationCurrCode 
		AND cu.wToCurr = 'HKD'
	GROUP BY 
		c.wCompNo, 
		c.wCageCodeIn, 
		c.wAgentCodeIn,
		c.wChipCode


	---------------------------------------------------------------------------------
	---- UPDATE BF drink, BF Remain to Next Month, BF Drink to Cash
	;WITH cteBFDrinkLst AS (
		SELECT 
			wCompNo, 
			wCageCodeIn, 
			wAgentCodeIn,
			SUM(wBFDrinkShare + wBFDrinkNonShare) AS wBFDrink,
			SUM(wBFDrinkShareSettle + wBFDrinkNonShareSettle) AS wBFDrinkDeduct,
			SUM(wBFDrinkShareToCash + wBFDRinkNonShareToCash) AS wBFDrinkToCash
		FROM #sBFDrinkList 
		WHERE 
			wGlobalUse = 0 
		GROUP BY 
			wCompNo, wCageCodeIn, wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wBFDrink = ISNULL(b.wBFDrink, 0), 
		m.wBFDrinkDeduct = ISNULL(b.wBFDrinkDeduct, 0),
		m.wDrinkToCash = ROUND(ISNULL(wDrinkToCash, 0) + ISNULL(b.wBFDrinkToCash,0), 0)
	FROM #sMthEndLst m 
	LEFT JOIN cteBFDrinkLst b
		ON b.wCompNo = m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	WHERE 
		b.wCompNo IS NOT NULL
		

	-- UPDATE Drink Remain
	;WITH cteBFDrinkLst AS (
		SELECT 
			wCompNo, 
			wCageCodeIn, 
			wAgentCodeIn, 
			SUM(wBFDrinkShare + wBFDrinkNonShare - wBFDrinkShareSettle - wBFDrinkNonShareSettle) AS wBFDrink
		FROM
			#sBFDrinkList
		WHERE
			wExpirePeriod > @pYearMth 
			AND wGlobalUse = 0 
		GROUP BY wCompNo, wCageCodeIn, wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wDrinkRemain = m.wDrinkRemain + b.wBFDrink,
		m.wDrinkToNextMonth = m.wDrinkToNextMonth + b.wBFDrink
	FROM #sMthEndLst m
	LEFT JOIN cteBFDrinkLst b
		ON b.wCompNo = m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	WHERE 
		b.wCompNo IS NOT NULL


	-- UPDATE GlobalPoint Use
	;WITH cteBFDrinkLst AS (
		SELECT 
			@sMainCompNo_Share AS wCompNo, 
			@sMainCageCodeIn_Share AS wCageCodeIn, 
			wAgentCodeIn,
			SUM(ROUND((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * wCurFxRate_InHKD, 4, 1)) AS wGlobalPoint_InHKD,
			SUM(ROUND((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * wPointFxRate * wDeductRatio, 4, 1)) AS wGlobalPoint_InForeignCurr,
			@pGlobalPointFxRate AS wGlobalPointFxRateToLocal
		FROM #sBFDrinkList 
		WHERE 
			wGlobalUse = 1 
		GROUP BY 
			wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wGlobalPoint_InHKD = m.wDrinkRemain + b.wGlobalPoint_InHKD,
		m.wGlobalPoint_InForeignCurr = m.wDrinkToNextMonth + b.wGlobalPoint_InForeignCurr,
		m.wGlobalPointFxRateToLocal = 0
	FROM #sMthEndLst m
	LEFT JOIN cteBFDrinkLst b
		ON b.wCompNo= m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	WHERE 
		b.wCompNo IS NOT NULL
	
		
	-- UPDATE Free Expense to Drink
	;WITH cteExpLst AS (
		SELECT 
			wCompNo, 
			wCageCodeIn, 
			wAgentCodeIn, 
			SUM((wExpShare - wExpShareSettle) * -1) AS wFreeExp
		FROM #sExpList 
		WHERE 
			wFreeExp = 'Y' 
			AND (wExpShare-wExpShareSettle) < 0
		GROUP BY 
			wCompNo, wCageCodeIn, wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wCurTotDrinkRemain_Share = m.wCurTotDrinkRemain_Share + (CASE WHEN cp.wDrinkGrp = 0 THEN b.wFreeExp ELSE 0 END),
		m.wCurTotDrinkRemain_NonShare = m.wCurTotDrinkRemain_NonShare + (CASE WHEN cp.wDrinkGrp = 1 THEN b.wFreeExp ELSE 0 END),
		m.wDrinkRemain = m.wDrinkRemain + b.wFreeExp,
		m.wDrinkToNextMonth = m.wDrinkToNextMonth + b.wFreeExp
	FROM #sMthEndLst m
	LEFT JOIN cteExpLst b 
		ON b.wCompNo=m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN #sLocCompList cp 
		ON cp.wCompNo = m.wCompNo 
		AND cp.wCageCodeIn = m.wCageCodeIn -- #1
	WHERE 
		b.wCompNo IS NOT NULL


	-- UPDATE Drink Remain to zero if Negative
	UPDATE #sMthEndLst 
	SET wDrinkRemain = 0 
	WHERE wDrinkRemain < 0


	-- UPDATE BF Exp
	;WITH cteBFExp AS (
		SELECT 
			wCompNo, 
			wCageCodeIn, 
			wAgentCodeIn, 
			SUM(wBFExp) AS wBFExp,
			SUM(wBFExpSettle) AS wBFExpSettle
		FROM #sBFExp 
		GROUP BY 
			wCompNo, wCageCodeIn, wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wBFExp = b.wBFExp, 
		m.wBFExpDeduct = b.wBFExpSettle
	FROM #sMthEndLst m 
	LEFT JOIN cteBFExp b
		ON b.wCompNo = m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	WHERE 
		b.wCompNo IS NOT NULL
		

	-- UPDATE Total Normal Expense
	;WITH cteExpLst AS (
		SELECT 
			wCompNo, 
			wCageCodeIn, 
			wAgentCodeIn,
			ROUND(SUM(wExpShare+wExpNonShare * wFxRateDaily), 2) AS wExp
		FROM #sExpList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		WHERE
			wFreeExp = 'N' 
			AND wExpGroup != 'UOE'
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY
			wCompNo, wCageCodeIn, wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wCurTotExp = ISNULL(b.wExp,0)
	FROM #sMthEndLst m 
	LEFT JOIN cteExpLst b
		ON b.wCompNo = m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	WHERE 
		b.wCompNo IS NOT NULL 
		AND m.wTranType = 'H'


	-- UPDATE Total Card Expense
	;WITH cteExpLst AS (
		SELECT 
			wAgentCodeIn,
			ROUND(SUM(wExpShare+wExpNonShare * wFxRateDaily), 2) AS wExp
		FROM #sExpList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		WHERE
			wFreeExp = 'N' 
			AND wExpGroup = 'UOE'
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY
			wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wCurTotExp_Card = ISNULL(b.wExp, 0)
	FROM #sMthEndLst m 
	LEFT JOIN cteExpLst b
		ON m.wCompNo = @sMainCompNo_Share 
		AND m.wCageCodeIn = @sMainCageCodeIn_Share 
		AND b.wAgentCodeIn=m.wAgentCodeIn
	WHERE 
		m.wTranType = 'H'


	-- UPDATE ExpRemain (Share, NonShare)
	;WITH cteNonShareLst AS (
		SELECT 
			TOP 1 wCompNo 
		FROM #sLocCompList 
		WHERE 
			wDrinkGrp = 1 
		ORDER BY 
			wCompNo, wCageCodeIn
	),
	cteExpRemain AS (
		SELECT 
			@sLastCompNo_Share AS wCompNo, 
			@sLastCageCodeIn_Share AS wCageCodeIn, 
			wAgentCodeIn,
			ROUND(SUM(wExpShareRemain+wExpNonShareRemain * curr.wFxRateDaily), 2) AS wExpRemain
		FROM #sExpList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		LEFT JOIN cteNonShareLst nsl
			ON nsl.wCompNo = e.wCompNo
		WHERE 
			wFreeExp = 'N' 
			AND nsl.wCompNo IS NULL
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY
			wAgentCodeIn

		UNION ALL
		
		SELECT 
			@sLastCompNo_NonShare AS wCompNo, 
			@sLastCageCodeIn_NonShare AS wCageCodeIn, 
			wAgentCodeIn,
			ROUND(SUM(wExpShareRemain+wExpNonShareRemain * curr.wFxRateDaily), 2) AS wExpRemain
		FROM #sExpList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		INNER JOIN cteNonShareLst nsl
			ON nsl.wCompNo = e.wCompNo
		WHERE
			wFreeExp = 'N' 			
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY
			wAgentCodeIn
	),
	cteDrinkNeg AS (
		SELECT 
			@sLastCompNo_Share AS wCompNo, 
			@sLastCageCodeIn_Share AS wCageCodeIn, 
			wAgentCodeIn,
			ROUND(SUM((wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain) * curr.wFxRateDaily),2) AS wDrink_NegativeRemain
		FROM #sCommList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		LEFT JOIN cteNonShareLst nsl
			ON nsl.wCompNo = e.wCompNo
		WHERE
			wDrinkShare + wDrinkNonShare < 0
			And nsl.wCompNo IS NULL
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY
			wAgentCodeIn

		union ALL 

		SELECT 
			@sLastCompNo_NonShare AS wCompNo, 
			@sLastCageCodeIn_NonShare AS wCageCodeIn, 
			wAgentCodeIn,
			ROUND(SUM((wDrinkShare_NegativeRemain + wDrinkNonShare_NegativeRemain) * curr.wFxRateDaily), 2) AS wDrink_NegativeRemain
		FROM #sCommList e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		INNER JOIN cteNonShareLst nsl
			ON nsl.wCompNo = e.wCompNo
		WHERE
			wDrinkShare + wDrinkNonShare < 0			
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY wAgentCodeIn
	),
	cteBFExpRemain AS (
		SELECT 
			@sLastCompNo_Share AS wCompNo, 
			@sLastCageCodeIn_Share AS wCageCodeIn, 
			wAgentCodeIn,
			ROUND(SUM((wBFExp - wBFExpSettle) * curr.wFxRateDaily), 2) AS wBFExpRemain
		FROM #sBFExp e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		LEFT JOIN cteNonShareLst nsl
			ON nsl.wCompNo = e.wCompNo
		WHERE
			nsl.wCompNo IS NULL
			AND curr.wToCurr = @sCompCurrCode
		GROUP BY
			wAgentCodeIn

		union ALL
		
		SELECT 
			@sLastCompNo_NonShare AS wCompNo, 
			@sLastCageCodeIn_NonShare, 
			wAgentCodeIn,
			ROUND(SUM((wBFExp - wBFExpSettle) * curr.wFxRateDaily), 2) AS wBFExpRemain
		FROM #sBFExp e
		INNER JOIN #sCurrList curr 
			ON curr.wCurr = e.wCurrCode
		INNER JOIN cteNonShareLst nsl
			ON nsl.wCompNo = e.wCompNo
		WHERE 
			curr.wToCurr = @sCompCurrCode
		GROUP BY 
			wAgentCodeIn
	)
	UPDATE m 
	SET 
		m.wExpRemain = ROUND(ISNULL(b.wExpRemain,0) + ISNULL(c.wDrink_NegativeRemain,0)+ ISNULL(d.wBFExpRemain,0), 0)
	FROM #sMthEndLst m
	LEFT JOIN cteExpRemain b
		ON b.wCompNo = m.wCompNo 
		AND b.wCageCodeIn = m.wCageCodeIn 
		AND b.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN cteDrinkNeg c
		ON c.wCompNo = m.wCompNo 
		AND c.wCageCodeIn = m.wCageCodeIn 
		AND c.wAgentCodeIn = m.wAgentCodeIn
	LEFT JOIN cteBFExpRemain d
		ON d.wCompNo = m.wCompNo 
		AND d.wCageCodeIn = m.wCageCodeIn 
		AND d.wAgentCodeIn = m.wAgentCodeIn
	WHERE 
		( b.wCompNo IS NOT NULL
			OR c.wCompNo IS NOT NULL
			OR d.wCompNo IS NOT NULL) 
		AND m.wTranType = 'H'


	------------------------------------------------------------------------------------
	-- Add Detail
	INSERT INTO #sMthEndLst 
		( wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wChipCode, wCurrCode, wCardCode, wCurrCodeLocal,
				wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll,
				wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink,
				wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm,
				wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm,
				wCurTotDrink, wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare,
				wDrinkRemain, wDrinkToNextMonth, wDrinkPeriod, wDrinkToCash, wExpRemain, wCommission, wSettleCurrCode, wFxRateCurrToHKD,
				wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wTranType, wPlayType,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID, wShowType )
	SELECT 
		cd.wCompNo, 
		cd.wCageCodeIn, 
		cd.wAgentCodeIn, 
		cd.wDnAgentCodeIn, 
		cd.wChipCode, 
		cd.wCurrCode, 
		cd.wCardCode,
		cd.wCurrCodeLocal, 
		cd.wFxRateCurrToLocal, 
		cd.wFxRateDivideCurrToLocal,
		SUM((CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wRolling ELSE 0 END)) AS wC_Roll,
		SUM((CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wCommRate ELSE 0 END)) AS wC_CommRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wDrinkRate ELSE 0 END)) AS wC_DrinkRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wComm ELSE 0 END)) AS wC_Comm,
		SUM((CASE WHEN cd.wRollTypeCode = 'C' THEN cd.wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wC_Drink,
		SUM((CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wRolling ELSE 0 END)) AS wS_Roll,
		SUM((CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wCommRate ELSE 0 END)) AS wS_CommRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wDrinkRate ELSE 0 END)) AS wS_DrinkRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wComm ELSE 0 END)) AS wS_Comm,
		SUM((CASE WHEN cd.wRollTypeCode = 'S' THEN cd.wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wS_Drink,
		SUM((CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wRolling ELSE 0 END)) AS wI_Roll,
		SUM((CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wCommRate ELSE 0 END)) AS wI_CommRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wDrinkRate ELSE 0 END)) AS wI_DrinkRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wComm ELSE 0 END)) AS wI_Comm,
		SUM((CASE WHEN cd.wRollTypeCode = 'I' THEN cd.wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wI_Drink,
		SUM((CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wRolling ELSE 0 END)) AS wCI_Roll,
		SUM((CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wCommRate ELSE 0 END)) AS wCI_CommRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wDrinkRate ELSE 0 END)) AS wCI_DrinkRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wComm ELSE 0 END)) AS wCI_Comm,
		SUM((CASE WHEN cd.wRollTypeCode = 'CI' THEN cd.wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wCI_Drink,
		SUM((CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wRolling ELSE 0 END)) AS wMI_Roll,
		SUM((CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wCommRate ELSE 0 END)) AS wMI_CommRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wDrinkRate ELSE 0 END)) AS wMI_DrinkRate,
		SUM((CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wComm ELSE 0 END)) AS wMI_Comm,
		SUM((CASE WHEN cd.wRollTypeCode = 'MI' THEN cd.wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wMI_Drink,
		0 AS wBFDrink, 
		0 AS wBFDrinkDeduct,
		0 AS wBFExp, 
		0 AS wBFExpDeduct, 
		0 AS wPenaltyDeduct, 
		0 AS Penalty, 
		0 AS wBFPenalty,
		ROUND(SUM(wComm),2), 
		ROUND(SUM(wDrinkShare + wDrinkNonShare),2), 
		0 AS wCurTotExp, 
		0 AS wCurTotDrinkRemain_Share, 
		0 AS wCurTotDrinkRemain_NonShare,
		0 AS wDrinkRemain, 
		0 AS wDrinkToNextMonth, 
		0 AS wDrinkToCash, 
		0 AS wDrinkPeriod, 
		0 AS wExpRemain,
		0 AS wCommission, 
		0 AS wCommissionCutoff,
		MAX((CASE WHEN ISNULL(cd.wSettleCurrCode, '') <> '' THEN cd.wSettleCurrCode ELSE NULL END)) AS wSettleCurrCode,
		MAX((CASE WHEN ISNULL(cd.wSettleCurrCode, '') <> '' THEN cd.wFxRateCurrToHKD  ELSE NULL END)) AS wFxRateCurrToHKD,
		MAX((CASE WHEN ISNULL(cd.wSettleCurrCode, '') <> '' THEN cd.wFxRateDivideCurrToHKD ELSE NULL END)) AS wFxRateDivideCurrToHKD,
		NULL AS wCommissionHKD, 
		NULL AS wCommissionCutoffHKD,
		'D', 
		cd.wPlayType,
		cd.wIsMthInterestRoll, 
		cd.wIsLocalCapital, 
		cd.wFxRateRoll, 
		cd.wRefNoBPlay,
		MAX(wFxRateChip) AS wFxRateChip,
		cd.wTelbSessionID, 
		cd.wShowType
	FROM #sCommListDtl cd
	GROUP BY 
		cd.wCompNo, 
		cd.wCageCodeIn, 
		cd.wAgentCodeIn, 
		cd.wDnAgentCodeIn, 		
		cd.wChipCode, 
		cd.wCurrCode, 
		cd.wCardCode, 
		cd.wCurrCodeLocal, 
		cd.wFxRateCurrToLocal, 
		cd.wFxRateDivideCurrToLocal,
		cd.wFxRateCurrToHKD, 
		cd.wFxRateDivideCurrToHKD, 
		cd.wPlayType, 
		cd.wIsMthInterestRoll, 
		cd.wIsLocalCapital, 
		cd.wFxRateRoll, 
		cd.wRefNoBPlay, 
		cd.wTelbSessionID, 
		cd.wShowType

	DECLARE @sLocalCommRemain		NUMERIC(18,4)
	SELECT
		@sLocalCommRemain = ISNULL(SUM((wCommOrg - e.wCommExpSettle - e.wCommBFExpSettle) * ISNULL(curr.wFxRateDaily, 1)), 0)
	FROM #sCommList e
	LEFT JOIN #sCurrList curr 
		ON curr.wCurr = e.wCurrCode
		AND curr.wToCurr = @sCompCurrCode
	GROUP BY
		e.wAgentCodeIn

	-- Checking
	IF ISNULL(@sLocalCommRemain, 0) <= 0
	BEGIN
		SET @sRtnStatus = 'NO COMMISSION'
		GOTO ErrorHandle
	END
		

	INSERT INTO #sCommListDtlSum
			( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
				wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
				wDrinkRate, wFxRateChip, wTelbSessionID )
		
	SELECT 
		@pAgentCodeIn, 
		'D', 
		wCompNo, 
		wCageCodeIn, 
		wRollTypeCode, 
		wPlayType, 
		wChipCode, 
		wCurrCode, 
		wCardCode, 
		wShowType,
		wRolling, 
		wCommOrg,
		0, 
		0, 
		0,
		0, 
		0,
		wIsMthInterestRoll,
		wIsLocalCapital,
		wFxRateRoll, 
		wRefNoBPlay,
		wCommOrg,
		'',
		wCommOrg, 
		wCommRate, 
		wDrinkRate, 
		wFxRateChip, 
		wTelbSessionID
	FROM #sCommListDtl 


	DECLARE 
		@sGD_SettleRemain				NUMERIC(18,4),
		@sGD_Rid						INT, 
		@sGD_CommSettle					NUMERIC(18,4), 
		@sGD_CompNo						INT, 
		@sGD_CageCodeIn					VARCHAR(14),
		@sGD_RollTypeCode				VARCHAR(10), 
		@sGD_ChipCode					VARCHAR(10), 
		@sGD_Curr						VARCHAR(3), 
		@sGD_CardCode					NVARCHAR(5),
		@sGD_IsMthInterestRoll			CHAR(1),	
		@sGD_IsLocalCapital				CHAR(1),
		@sGD_FxRateRoll					NUMERIC(12,6), 
		@sGD_RefNoBPlay					VARCHAR(20), 
		@sGD_TelbSessionID				VARCHAR(14),
		@sGDS_Rid						INT,
		@sGDS_Comm						NUMERIC(18,4)

	-- #17 Apply ExpSettle to detail of #sCommListDtlSum
	DECLARE gComm_cursor CURSOR FOR
		SELECT
			h.wRID, 
			h.wCommExpSettle,
			h.wCompNo, 
			h.wCageCodeIn, 
			h.wRollTypeCode,
			h.wChipCode,
			h.wCurrCode, 
			h.wCardCode, 
			h.wIsMthInterestRoll, 
			h.wIsLocalCapital,
			h.wFxRateRoll, 
			h.wRefNoBPlay, 
			h.wTelbSessionID
		FROM #sCommList h
		WHERE
			h.wCommExpSettle > 0

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID

	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sGD_SettleRemain = @sGD_CommSettle

		DECLARE bfexp_cursor CURSOR FOR
			SELECT
				e.wRID, (e.wComm - e.wExpDeduct - e.wBFExpDeduct)
			FROM #sCommListDtlSum e
			WHERE
				e.wSettleCompNo = @sGD_CompNo
				AND e.wSettleCageCodeIn = @sGD_CageCodeIn
				AND e.wRollType = @sGD_RollTypeCode				
				AND e.wChipCode = @sGD_ChipCode
				AND	e.wCurrCode = @sGD_Curr
				AND e.wCardCode = @sGD_CardCode
				AND e.wIsMthInterestRoll = @sGD_IsMthInterestRoll
				AND e.wIsLocalCapital = @sGD_IsLocalCapital
				AND e.wFxRateRoll = @sGD_FxRateRoll
				AND e.wRefNoBPlay = @sGD_RefNoBPlay
				AND ISNULL(e.wTelbSessionID,0) = ISNULL(@sGD_TelbSessionID,0)
			ORDER BY
				e.wShowType

		OPEN bfexp_cursor;
		FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sGD_SettleRemain = 0) 
				BREAK;

			IF (@sGD_SettleRemain > 0 AND @sGDS_Comm > 0)
			BEGIN
				IF (@sGD_SettleRemain >= @sGDS_Comm)
				BEGIN
					UPDATE #sCommListDtlSum SET wExpDeduct = wExpDeduct + @sGDS_Comm WHERE wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = @sGD_SettleRemain - @sGDS_Comm
				END
				ELSE
				BEGIN
					UPDATE #sCommListDtlSum SET wExpDeduct = wExpDeduct + @sGD_SettleRemain WHERE wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = 0
				END
			END

			FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		END;
		CLOSE bfexp_cursor;
		DEALLOCATE bfexp_cursor;

	   FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;


	-- #18 Apply BFExpSettle to detail of #sCommListDtlSum
	DECLARE gComm_cursor CURSOR FOR
		SELECT
			h.wRID, 
			h.wCommExpSettle,
			h.wCompNo, 
			h.wCageCodeIn, 
			h.wRollTypeCode,
			h.wChipCode,
			h.wCurrCode, 
			h.wCardCode, 
			h.wIsMthInterestRoll, 
			h.wIsLocalCapital,
			h.wFxRateRoll, 
			h.wRefNoBPlay, 
			h.wTelbSessionID
		FROM #sCommList h
		WHERE
			h.wCommBFExpSettle > 0

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID

	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sGD_SettleRemain = @sGD_CommSettle

		DECLARE bfexp_cursor CURSOR FOR
			SELECT
				e.wRID, (e.wComm - e.wExpDeduct- e.wBFExpDeduct)
			FROM #sCommListDtlSum e
			WHERE
				e.wSettleCompNo = @sGD_CompNo
				AND e.wSettleCageCodeIn = @sGD_CageCodeIn
				AND e.wRollType = @sGD_RollTypeCode				
				AND e.wChipCode = @sGD_ChipCode
				AND	e.wCurrCode = @sGD_Curr
				AND e.wCardCode = @sGD_CardCode
				AND e.wIsMthInterestRoll = @sGD_IsMthInterestRoll
				AND e.wIsLocalCapital = @sGD_IsLocalCapital
				AND e.wFxRateRoll = @sGD_FxRateRoll
				AND e.wRefNoBPlay = @sGD_RefNoBPlay
				AND ISNULL(e.wTelbSessionID,0) = ISNULL(@sGD_TelbSessionID,0)
			ORDER BY
				e.wShowType

		OPEN bfexp_cursor;
		FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		WHILE @@FETCH_STATUS = 0
		BEGIN
			IF (@sGD_SettleRemain = 0) 
				BREAK;

			IF (@sGD_SettleRemain > 0 AND @sGDS_Comm > 0)
			BEGIN
				IF (@sGD_SettleRemain >= @sGDS_Comm)
				BEGIN
					UPDATE #sCommListDtlSum Set wBFExpDeduct = wBFExpDeduct + @sGDS_Comm WHERE wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = @sGD_SettleRemain - @sGDS_Comm
				END
				ELSE
				BEGIN
					UPDATE #sCommListDtlSum Set wBFExpDeduct= wBFExpDeduct + @sGD_SettleRemain WHERE wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = 0
				END
			END

			FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		END;
		CLOSE bfexp_cursor;
		DEALLOCATE bfexp_cursor;

	   FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_TelbSessionID
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;


	-- #19 Update Commission Remain (ExpSettle, BFExpSettle)
	IF EXISTS (SELECT wAgentCodeIn FROM #sCommListDtlSum WHERE wExpDeduct > 0 OR wBFExpDeduct > 0)
	BEGIN
		-- Recal the Difference
		UPDATE #sCommListDtlSum 
		SET 
			wCommDiff = wCommDtlOrg - wComm - wExpDeduct - wBFExpDeduct
		WHERE
			wExpDeduct > 0 OR wBFExpDeduct > 0

		SET @sIsDeductExpByComm='Y'
	END

	INSERT INTO #sCommListDtlSum
		( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
			wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
			wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
			wDrinkRate, wFxRateChip, wTelbSessionID )
	SELECT
		wAgentCodeIn, 
		'HD' AS wTranType, 
		wSettleCompNo, 
		wSettleCageCodeIn, 
		'' AS wRollType, '' AS wPlayType, '' AS wChipCode, wCurrCode, 
		'' AS wCardCode, wShowType, 0 AS wRolling,
		ROUND(SUM(wComm) - CEILING(SUM(wExpDeduct)) - CEILING(SUM(wBFExpDeduct)), 0, 1) AS wComm, 
		0 AS wCommCutOff,
		0 AS wCommDiff,
		CEILING(SUM(wExpDeduct)) AS wExpDeduct, 
		CEILING(SUM(wBFExpDeduct)) AS wBFExpDeduct,
		0 AS wReferRID,
		'N' AS wIsMthInterestRoll, 
		'N' AS wIsLocalCapital, 
		0 AS wFxRateRoll,
		wRefNoBPlay AS wRefNoBPlay,
		SUM(wCommOrg) AS wCommOrg, 
		'' AS wGuid,
		SUM(wCommDtlOrg) AS wCommDtlOrg,
		0 AS wCommRate, 0 AS wDrinkRate, 1 AS wFxRateChip, NULL AS wTelbSessionID
	FROM #sCommListDtlSum
	WHERE
		wTranType = 'D'
	GROUP BY
		wAgentCodeIn, 
		wSettleCompNo, 
		wSettleCageCodeIn, 
		wCurrCode, 
		wShowType, 
		wRefNoBPlay


	-- Group Header
	INSERT INTO #sCommListDtlSum 
		( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
			wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
			wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
			wDrinkRate, wFxRateChip, wTelbSessionID )
	SELECT 
		wAgentCodeIn,
		'H' AS wTranType,  
		0 AS wSettleCompNo, 
		'' AS wSettleCageCodeIn, 
		'' AS wRollType, 
		'' AS wPlayType, 
		'' AS wChipCode,
		wCurrCode, 
		'' AS wCardCode, 
		wShowType, 
		SUM(wRolling) AS wRolling, 
		ROUND(SUM(wComm), 0) AS wComm, 
		ROUND(SUM(wComm), 0) AS wCommCutOff, 
		0 AS wCommDiff,
		0 AS wExpDeduct,
		0 AS wBFExpDeduct,
		0 AS wReferRID,
		'' AS wIsMthInterestRoll, 
		'' AS wIsLocalCapital, 
		0 AS wFxRateRoll, 
		'' AS wRefNoBPlay,
		0 AS wCommOrg, 
		'' AS wGuid, 
		0 AS wCommDtlOrg, 
		0 AS wCommRate, 
		0 AS wDrinkRate, 
		1 AS wFxRateChip, 
		NULL AS wTelbSessionID
	FROM #sCommListDtlSum
	WHERE 
		wTranType = 'D'
	GROUP BY 
		wAgentCodeIn, 
		wCurrCode, 
		wShowType

	INSERT INTO #sCommListDtlSum 
		( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
			wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
			wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
			wDrinkRate, wFxRateChip, wTelbSessionID )
	SELECT 
		wAgentCodeIn,
		'CD' AS wTranType,  
		0 AS wSettleCompNo, 
		'' AS wSettleCageCodeIn, 
		'' AS wRollType, 
		'' AS wPlayType, 
		'' AS wChipCode, 
		wCurrCode, 
		'' AS wCardCode, 
		wShowType, 
		0 AS wRolling, 
		ROUND(SUM(wCommOrg), 0, 1) AS wComm, 
		0 AS wCommCutOff, 
		0 AS wCommDiff,
		0 AS wExpDeduct,
		0 AS wBFExpDeduct,
		0 AS wReferRID,
		'' AS wIsMthInterestRoll, 
		'' AS wIsLocalCapital, 
		0 AS wFxRateRoll, 
		'' AS wRefNoBPlay, 
		0 AS wCommOrg,
		'' AS wGuid,
		0 AS wCommDtlOrg,
		0 AS wCommRate, 
		0 AS wDrinkRate, 
		1 AS wFxRateChip,
		NULL AS wTelbSessionID
	FROM #sCommListDtl scld
	GROUP BY 
		wAgentCodeIn, 
		wCurrCode, 
		wShowType


	------------------------------
	-- Point AND Expense List
	-- #20 Insert #sPointExpenseList
	------------------------------
	/*
		'BFDrinkTeleBetPoint'	--(電投)積分
		'BFDrinkMthIntPoint'	--(月息)積分
		'BFDrink'				--(前累)積分
		'CurDrink'				--(即出)積分
		'BFExp'					--前累欠費
		'BFExpCard'				--前累卡欠費
		'Exp'					--消費
		'ExpCard'				--卡消費
		'PointTransfer'			--調配積分
		'ExpRemain'				--積分超額
		'ExpRemainDedByComm'	--調配佣金
	*/

	-- (月息)積分, (電投)積分, (前累)積分
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT  
		e.wAgentCodeIn, 
		CASE WHEN e.wPointType = 'MTHINT_POINT' THEN 
			'BFDrinkMthIntPoint' -- (月息)積分
		ELSE 
			CASE WHEN e.wPointType = 'TELEBET_POINT' THEN
				'BFDrinkTeleBetPoint' -- (電投)積分
			ELSE 
				'BFDrink' -- (前累)積分
			END 
		END AS wRpt_ItemCode,
		-- Macau, mac01
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wBFDrinkNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wBFDrinkNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_CNY,
		--philippines, philip02
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Philip_PHP,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Philip_HKD,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Philip_CNY,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Philip_TWD,
		--australia, aust01
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Aust_AUD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Aust_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Aust_CNY,
		--korea, kor01
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Korea_KRW,
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Korea_CNY,
		--vietnam, viet01
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Viet_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Viet_CNY
	FROM #sBFDrinkList e
	GROUP BY
		e.wAgentCodeIn, 
		CASE WHEN e.wPointType = 'MTHINT_POINT' THEN 
			'BFDrinkMthIntPoint' --(月息)積分
		ELSE 
			CASE WHEN e.wPointType = 'TELEBET_POINT' THEN
				'BFDrinkTeleBetPoint' -- (電投)積分
			ELSE 
				'BFDrink' -- (前累)積分
			END 
		END


	-- (即出)積分
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT  
		e.wAgentCodeIn, 
		'CurDrink' AS wRpt_ItemCode,
		-- Macau
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wDrinkNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wDrinkNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_CNY,
		--philippines
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN wDrinkShare ELSE 0 END)) AS wRpt_Philip_PHP,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Philip_HKD,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Philip_CNY,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Philip_TWD,
		--australia
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Aust_AUD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Aust_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Aust_CNY,
		--korea
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN wDrinkShare ELSE 0 END)) AS wRpt_Korea_KRW,
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Korea_CNY,
		--Vietnam
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Viet_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Viet_CNY
	FROM #sCommList e
	GROUP BY
		e.wAgentCodeIn

	-- 前累欠費, 前累卡欠費
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT  
		e.wAgentCodeIn, 
		CASE WHEN ISNULL(e.wExpGroup, '') = '' THEN
			'BFExp' -- 前累欠費
		ELSE
			'BFExpCard' -- 前累卡欠費
		END AS wRpt_ItemCode,
		-- Macau
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wBFExpNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wBFExpNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_CNY,
		--philippines				    
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN wBFExpShare ELSE 0 END)) AS wRpt_Philip_PHP,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Philip_HKD,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Philip_CNY,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Philip_TWD,
		--australia					    
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Aust_AUD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Aust_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Aust_CNY,
		--korea						    
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN wBFExpShare ELSE 0 END)) AS wRpt_Korea_KRW,
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Korea_CNY,
		--Vietnam
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Viet_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Viet_CNY
	FROM #sBFExp e
	WHERE
		ISNULL(e.wExpGroup, '') IN ('', 'UO')
	GROUP BY
		e.wAgentCodeIn, 
		CASE WHEN ISNULL(e.wExpGroup, '') = '' THEN
			'BFExp' -- 前累欠費
		ELSE
			'BFExpCard' -- 前累卡欠費
		END
		
	-- 消費, 卡消費
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT  
		e.wAgentCodeIn, 
		CASE WHEN wExpGroup != 'UOE' THEN
			'Exp' -- 消費
		ELSE 
			'ExpCard' -- 卡消費
		END AS wRpt_ItemCode,
		-- Macau
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wExpShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wExpNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wExpNonShare ELSE 0 END)) AS wRpt_Macau_NonShare_CNY,
		--philippines				    
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN wExpShare ELSE 0 END)) AS wRpt_Philip_PHP,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN wExpShare ELSE 0 END)) AS wRpt_Philip_HKD,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Philip_CNY,
		SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN wExpShare ELSE 0 END)) AS wRpt_Philip_TWD,
		--australia					    
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN wExpShare ELSE 0 END)) AS wRpt_Aust_AUD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN wExpShare ELSE 0 END)) AS wRpt_Aust_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Aust_CNY,
		--korea						    
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN wExpShare ELSE 0 END)) AS wRpt_Korea_KRW,
		SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Korea_CNY,
		--vietnam					    
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN wExpShare ELSE 0 END)) AS wRpt_Viet_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Viet_CNY
	FROM #sExpList e	
	GROUP BY
		e.wAgentCodeIn,
		CASE WHEN wExpGroup != 'UOE' THEN
			'Exp' -- 消費
		ELSE 
			'ExpCard' -- 卡消費
		END

	--調配積分
	;WITH cteMixTran AS (
		SELECT
			-- Macau
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' THEN wNonShareSettleAmount ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' THEN wNonShareSettleAmount ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines								 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'PHP' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode ='TWD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia									 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'AUD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea										 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wSettleCurrCode = 'KRW' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam									 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Viet_CNY
		FROM #sExpSettleDtlList e
		WHERE
			wType IN (
				'ExpDeductByDrink',
				'CardExpDedByBFDrink', 
				'BFExpDeductByDrink', 
				'CardBFExpByBFDrink', 
				'ExpDedByCurDrink', 
				'CardExpDedByCurDrink',
				'CardBFExpByCurDrink',
				'ExpDedByBFShareDrink')
			AND (e.wLocationSet <> e.wSettleLocationSet OR e.wCurrCode <> e.wSettleCurrCode)
		
		UNION ALL
		
		SELECT
			-- Macau
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wNonShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wNonShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines								 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia									 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea										 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam									 
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Viet_CNY
		FROM #sExpSettleDtlList e
		WHERE
			wType IN (
				'ExpDeductByDrink',
				'CardExpDedByBFDrink', 
				'BFExpDeductByDrink', 
				'CardBFExpByBFDrink', 
				'ExpDedByCurDrink', 
				'CardExpDedByCurDrink',
				'CardBFExpByCurDrink',
				'ExpDedByBFShareDrink')
			AND (e.wLocationSet <> e.wSettleLocationSet OR e.wCurrCode <> e.wSettleCurrCode)
	)
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT 
		@pAgentCodeIn,
		'PointTransfer' AS wRpt_ItemCode,
		SUM(wRpt_Macau_Share_HKD) AS wRpt_Macau_Share_HKD,
		SUM(wRpt_Macau_Share_CNY) AS wRpt_Macau_Share_CNY,
		SUM(wRpt_Macau_NonShare_HKD) AS wRpt_Macau_NonShare_HKD,
		SUM(wRpt_Macau_NonShare_CNY) AS wRpt_Macau_NonShare_CNY,
		SUM(wRpt_Philip_HKD) AS wRpt_Philip_HKD,
		SUM(wRpt_Philip_CNY) AS wRpt_Philip_CNY,
		SUM(wRpt_Philip_PHP) AS wRpt_Philip_PHP,
		SUM(wRpt_Philip_TWD) AS wRpt_Philip_TWD,
		SUM(wRpt_Aust_AUD) AS wRpt_Aust_AUD,
		SUM(wRpt_Aust_HKD) AS wRpt_Aust_HKD,
		SUM(wRpt_Aust_CNY) AS wRpt_Aust_CNY,
		SUM(wRpt_Korea_KRW) AS wRpt_Korea_KRW,
		SUM(wRpt_Korea_CNY) AS wRpt_Korea_CNY,
		SUM(wRpt_Viet_HKD) AS wRpt_Viet_HKD,
		SUM(wRpt_Viet_CNY) AS wRpt_Viet_CNY
	FROM cteMixTran


	
	;WITH cteExpRemainLst AS (
		-- 積分超額
		SELECT
			e.wAgentCodeIn,
			-- Macau
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpNonShare - e.wBFExpNonShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpNonShare - e.wBFExpNonShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines						   
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea								   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1  ELSE 0 END)),0) AS wRpt_Viet_CNY
		FROM #sBFExp e
		GROUP BY
			e.wAgentCodeIn

		UNION ALL 

		-- Current Expense
		SELECT
			e.wAgentCodeIn,
			-- Macau
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN e.wExpNonShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN e.wExpNonShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines						   
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea								   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1  ELSE 0 END)),0) AS wRpt_Viet_CNY
		FROM #sExpList e
		GROUP BY
			e.wAgentCodeIn
	)
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT 
		wAgentCodeIn,
		'ExpRemain' AS wRpt_ItemCode,
		SUM(wRpt_Macau_Share_HKD) AS wRpt_Macau_Share_HKD,
		SUM(wRpt_Macau_Share_CNY) AS wRpt_Macau_Share_CNY,
		SUM(wRpt_Macau_NonShare_HKD) AS wRpt_Macau_NonShare_HKD,
		SUM(wRpt_Macau_NonShare_CNY) AS wRpt_Macau_NonShare_CNY,
		SUM(wRpt_Philip_HKD) AS wRpt_Philip_HKD,
		SUM(wRpt_Philip_CNY) AS wRpt_Philip_CNY,
		SUM(wRpt_Philip_PHP) AS wRpt_Philip_PHP,
		SUM(wRpt_Philip_TWD) AS wRpt_Philip_TWD,
		SUM(wRpt_Aust_AUD) AS wRpt_Aust_AUD,
		SUM(wRpt_Aust_HKD) AS wRpt_Aust_HKD,
		SUM(wRpt_Aust_CNY) AS wRpt_Aust_CNY,
		SUM(wRpt_Korea_KRW) AS wRpt_Korea_KRW,
		SUM(wRpt_Korea_CNY) AS wRpt_Korea_CNY,
		SUM(wRpt_Viet_HKD) AS wRpt_Viet_HKD,
		SUM(wRpt_Viet_CNY) AS wRpt_Viet_CNY
	FROM cteExpRemainLst
	GROUP BY 
		wAgentCodeIn

	-----------------------------------------
	-- 調配佣金
	-- Deduct BF Expense By Commission
	-- Deduct Current Expense By Commission
	-----------------------------------------
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY )
	SELECT
		@pAgentCodeIn,
		'ExpRemainDedByComm' AS wRpt_ItemCode,
		-- Macau															  
		SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' THEN wNonShareSettleAmount ELSE 0 END)) AS wRpt_Macau_NonShare_HKD,
		SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' THEN wNonShareSettleAmount ELSE 0 END)) AS wRpt_Macau_NonShare_CNY,
		--philippines						  
		SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'PHP' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Philip_PHP,
		SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Philip_HKD,
		SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Philip_CNY,
		SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'TWD' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Philip_TWD,
		--australia							  
		SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'AUD' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Aust_AUD,
		SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Aust_HKD,
		SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Aust_CNY,
		--korea								  
		SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wSettleCurrCode = 'KRW' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Korea_KRW,
		SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Korea_CNY,
		--vietnam							  
		SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Viet_HKD,
		SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)) AS wRpt_Viet_CNY
	FROM #sExpSettleDtlList e
	WHERE
		wType IN ('BFExpDeductByComm', 'ExpRemainDedByComm')


	UPDATE p 
	SET
		wRpt_Macau_Share_HKD = (CASE WHEN wRpt_Macau_Share_HKD < 0 THEN CEILING(wRpt_Macau_Share_HKD * -1) * -1 ELSE CEILING(wRpt_Macau_Share_HKD) END),
		wRpt_Macau_Share_CNY = (CASE WHEN wRpt_Macau_Share_CNY < 0 THEN CEILING(wRpt_Macau_Share_CNY * -1) * -1 ELSE CEILING(wRpt_Macau_Share_CNY) END),
		wRpt_Macau_NonShare_HKD = (CASE WHEN wRpt_Macau_NonShare_HKD < 0 THEN CEILING(wRpt_Macau_NonShare_HKD * -1) * -1 ELSE CEILING(wRpt_Macau_NonShare_HKD) END),
		wRpt_Macau_NonShare_CNY = (CASE WHEN wRpt_Macau_NonShare_CNY < 0 THEN CEILING(wRpt_Macau_NonShare_CNY * -1) * -1 ELSE CEILING(wRpt_Macau_NonShare_CNY) END),
		wRpt_Philip_HKD = (CASE WHEN wRpt_Philip_HKD < 0 THEN CEILING(wRpt_Philip_HKD * -1) * -1 ELSE CEILING(wRpt_Philip_HKD) END),
		wRpt_Philip_CNY = (CASE WHEN wRpt_Philip_CNY < 0 THEN CEILING(wRpt_Philip_CNY * -1) * -1 ELSE CEILING(wRpt_Philip_CNY) END),
		wRpt_Philip_PHP = (CASE WHEN wRpt_Philip_PHP < 0 THEN CEILING(wRpt_Philip_PHP * -1) * -1 ELSE CEILING(wRpt_Philip_PHP) END),
		wRpt_Philip_TWD = (CASE WHEN wRpt_Philip_TWD < 0 THEN CEILING(wRpt_Philip_TWD * -1) * -1 ELSE CEILING(wRpt_Philip_TWD) END),
		wRpt_Aust_AUD = (CASE WHEN wRpt_Aust_AUD < 0 THEN CEILING(wRpt_Aust_AUD * -1) * -1 ELSE CEILING(wRpt_Aust_AUD) END),
		wRpt_Aust_HKD = (CASE WHEN wRpt_Aust_HKD < 0 THEN CEILING(wRpt_Aust_HKD * -1) * -1 ELSE CEILING(wRpt_Aust_HKD) END),
		wRpt_Aust_CNY = (CASE WHEN wRpt_Aust_CNY < 0 THEN CEILING(wRpt_Aust_CNY * -1) * -1 ELSE CEILING(wRpt_Aust_CNY) END),
		wRpt_Korea_KRW = (CASE WHEN wRpt_Korea_KRW < 0 THEN CEILING(wRpt_Korea_KRW * -1) * -1 ELSE CEILING(wRpt_Korea_KRW) END),
		wRpt_Korea_CNY = (CASE WHEN wRpt_Korea_CNY < 0 THEN CEILING(wRpt_Korea_CNY * -1) * -1 ELSE CEILING(wRpt_Korea_CNY) END),
		wRpt_Viet_HKD = (CASE WHEN wRpt_Viet_HKD < 0 THEN CEILING(wRpt_Viet_HKD * -1) * -1 ELSE CEILING(wRpt_Viet_HKD) END),
		wRpt_Viet_CNY = (CASE WHEN wRpt_Viet_CNY < 0 THEN CEILING(wRpt_Viet_CNY * -1) * -1 ELSE CEILING(wRpt_Viet_CNY) END)
	FROM #sPointExpenseList p
	WHERE 
		p.wRpt_ItemCode IN ('ExpRemain', 'ExpRemainDedByComm', 'Exp', 'ExpCard')

	IF (@pCreateRec = 'Y')
	BEGIN
		-- #21 
		SELECT * FROM #sCommListDtlSum sclds
	END IF @pMode ='V'
	BEGIN
		-- Preview
		SELECT 
			@sCheckAmt = SUM(wCurTotComm - wExpRemain)
		From #sMthEndLst e
		Where wTranType = 'H'

		IF (ISNULL(@sCheckAmt,0) <= 0)
		BEGIN
			SET @sRtnStatus = 'NO COMMISSION'
			SET @sSettleTranNo = ''
		END

		IF @sRtnStatus <> '' AND @sRtnStatus <> 'OK'
		BEGIN
			INSERT INTO #sInstantResult
				(wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName,
					wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
					wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm, wMI_Drink,
					wBFDrink, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
					wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod,
					wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,
					wInstCardCName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName, wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran,
					wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, 
					wLocationGrp, wCommissionHKD, wCommissionCutoffHKD,	wInstantCardCodeInBPlay)
			SELECT  0 AS wCompNoMain, '' AS wYearMth, 0 AS wConfirm, '' AS wCompCName, '' AS wAgentCode, '' AS wAgentCName, '' AS wDnAgentCode, '' AS wDnAgentCName,
					0 AS wCompNo, '' AS wCageCodeIn, '' AS wCageCName, @pAgentCodeIn AS wAgentCodeIn, '' AS wDnAgentCodeIn, '' AS wCurrCode, 0 AS w_TotalRoll, 0 AS wC_Roll, 0 AS wC_Comm, 0 AS wC_Drink,
					0 AS wS_Roll, 0 AS wS_Comm, 0 AS wS_Drink, 	0 AS wI_Roll, 0 AS wI_Comm, 0 AS wI_Drink, 0 AS wCI_Roll, 0 AS wCI_Comm, 0 AS wCI_Drink, 0 AS wMI_Roll, 0 AS wMI_Comm, 0 AS wMI_Drink,
					0 AS wBFDrink, 0 AS wBFExp, 0 AS wBFExpDeduct, 0 AS wPenaltyDeduct, 0 AS wPenalty, 0 AS wBFPenalty, 0 AS wCurTotComm, 0 AS	wCurTotDrink, 0 AS wCurTotExp, 0 AS	wCurTotExp_Card,
					0 AS wCurTotDrinkRemain_Share, 0 AS	wCurTotDrinkRemain_NonShare, 0 AS wDrinkRemain, 0 AS wDrinkToNextMonth, 0 AS wDrinkToCash, 0 AS	wDrinkPeriod,
					0 AS wExpRemain, 0 AS wCommission, 0 AS	wCommissionCutoff, '' AS wTranType,	0 AS wCommRate, 0 AS wDrinkRate, ''  AS wInstCardCodeIn, '' AS wInstCardCode,
					'' AS wInstCardCName, '' AS wExpCard2CodeIn, '' AS wExpCard2Code,	'' AS wExpCard2CName,
					'' AS wBFExpCardCodeIn,	'' AS wBFExpCardCode,'' AS wBFExpCardCName,	@sRtnStatus AS wRtnStatus, ISNULL(@sSettleTranNo,'')  AS wRtnSettleTran,
					0  AS wDrinkGrp, 0 AS wSettleLevel,	null AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt, 
					@pGlobalPointFxRate, 0 AS wGlobalPoint_InHKD, 0 AS wGlobalPoint_InForeignCurr, @pLocationGrp, 0 AS wCommissionHKD, 0 AS wCommissionCutoffHKD,
					'' AS wInstantCardCodeInBPlay
			
			GOTO ResultHandle
		END
	END

	-----------------------------------------
	-- Display Currency Rate List
	------------------------------------------
	SET @sCurrRateLst = ''
	;WITH cteRateCurrLst AS (
		SELECT
			wSettleCurrCode, 
			wCurrCode,  
			MAX(wFxRateDaily) AS wFxRateDaily
		FROM
			#sExpSettleDtlList
		WHERE
			wFxRateDaily <> 1
		GROUP BY
			wSettleCurrCode, wCurrCode
	),
	cteCurrLst AS (	
		SELECT
			(wSettleCurrCode + '-->' + wCurrCode + ': ' + CONVERT(VARCHAR(30), ROUND(wFxRateDaily, 6, 1))) AS wItems
		FROM
			cteRateCurrLst
	)
	SELECT @sCurrRateLst = COALESCE(@sCurrRateLst + CHAR(13), '') + wItems FROM cteCurrLst


	SET @sCommByCurrLst = ''
	;WITH cteCurrLstByCurrCode AS (
		SELECT
			wCurrCode,
			SUM(wComm) AS wComm
		FROM #sCommListDtlSum
		WHERE wTranType='HD'
		GROUP BY
			wCurrCode
	),
	cteCurrLst AS (
		SELECT (wCurrCode + ': ' +  dbo.FormatNumber(wComm,0,0)) AS wItems
		FROM cteCurrLstByCurrCode
	)
	SELECT @sCommByCurrLst = COALESCE(@sCommByCurrLst + CHAR(13), '') + wItems FROM cteCurrLst
	SET @sCommByCurrLst = (CASE WHEN LEFT(@sCommByCurrLst, 1) = CHAR(13) THEN RIGHT(@sCommByCurrLst, LEN(@sCommByCurrLst) - 1) ELSE @sCommByCurrLst END)


	IF @pShowType = 'D'
	BEGIN
		--
		-- Show B/F Expense, Expense, Expense Remain to First CompNo
		-------------------------------------------------------------------
		SELECT Top 1 
			@sFirstCompNo_Share=e.wCompNo 
		FROM #sLocCompList c
		INNER JOIN #sMthEndLst e 
			ON c.wCompNo = e.wCompNo
		WHERE 
			c.wDrinkGrp = 0 
			AND (e.wC_Roll <> 0 OR e.wS_Roll <> 0 OR e.wI_Roll <> 0 OR e.wCI_Roll <> 0 OR e.wMI_Roll <> 0) 
			AND e.wTranType = 'H'
		order by 
			wSortSeq

		if ISNULL(@sFirstCompNo_Share, 0) = 0 
		BEGIN
			SELECT Top 1 
				@sFirstCompNo_Share = e.wCompNo 
			FROM #sLocCompList c
			INNER JOIN #sMthEndLst e 
				ON c.wCompNo = e.wCompNo 
				AND e.wCageCodeIn = c.wCageCodeIn -- #1
			WHERE 
				c.wDrinkGrp = 0 
				AND e.wC_Roll = 0 
				AND e.wS_Roll = 0 
				AND e.wI_Roll = 0 
				AND e.wCI_Roll = 0 
				AND e.wMI_Roll = 0 
				AND (e.wCurTotExp <> 0 OR e.wCurTotExp_Card <> 0) 
				AND e.wTranType ='H'
			order by 
				wSortSeq
		END

		SET @sFirstCompNo_Share=ISNULL(@sFirstCompNo_Share,0)

		IF ISNULL(@sFirstCompNo_Share,0) > 0 BEGIN
			;WITH cteTotalAmt AS (
				SELECT 
					@sFirstCompNo_Share AS wCompNo, 
					SUM(wBFDrink) AS wBFDrink,
					SUM(wCurTotExp) AS wCurTotExp,
					SUM(wCurTotExp_Card) AS wCurTotExp_Card,
					SUM(wDrinkRemain) AS wDrinkRemain,
					SUM(wExpRemain) AS wExpRemain
				FROM #sMthEndLst s
				left join #sLocCompList c 
					ON s.wCompNo = c.wCompNo 
					AND c.wCageCodeIn = s.wCageCodeIn -- #1
				WHERE 
					c.wDrinkGrp = 0 
					AND s.wTranType ='H'
			)
			UPDATE e
			SET 
				e.wBFDrink = d.wBFDrink,
				e.wCurTotExp = d.wCurTotExp,
				e.wCurTotExp_Card = d.wCurTotExp_Card,
				e.wDrinkRemain = d.wDrinkRemain,
				e.wExpRemain = d.wExpRemain
			FROM #sMthEndLst e
			left join cteTotalAmt d 
				ON e.wCompNo =d.wCompNo
			WHERE 
				e.wCompNo = @sFirstCompNo_Share 
				AND e.wTranType ='H'
		END

		SET @sFirstCompNo_NonShare = 0
		SELECT Top 1 
			@sFirstCompNo_NonShare = e.wCompNo
		FROM #sMthEndLst e
		left JOIN #sLocCompList c 
			ON c.wCompNo = e.wCompNo 
			AND c.wCageCodeIn = e.wCageCodeIn -- #1
		WHERE 
			c.wDrinkGrp =1 
			AND (e.wC_Roll <> 0 OR e.wS_Roll <> 0 OR e.wI_Roll <> 0 OR e.wCI_Roll <> 0 OR e.wMI_Roll <> 0)  
			AND e.wTranType ='H'
		order by wSortSeq


		if ISNULL(@sFirstCompNo_NonShare,0) = 0 BEGIN
			SELECT Top 1 
				@sFirstCompNo_NonShare = e.wCompNo 
			FROM #sLocCompList c
			INNER JOIN #sMthEndLst e 
				ON c.wCompNo = e.wCompNo AND e.wCageCodeIn = c.wCageCodeIn
			WHERE 
				c.wDrinkGrp = 1 
				AND e.wC_Roll = 0 
				AND e.wS_Roll = 0 
				AND e.wI_Roll = 0 
				AND e.wCI_Roll = 0 
				AND e.wMI_Roll = 0  
				AND (e.wCurTotExp <> 0 OR e.wCurTotExp_Card <> 0) 
				AND e.wTranType = 'H'
			ORDER BY 
				wSortSeq
		END
		SET @sFirstCompNo_NonShare=ISNULL(@sFirstCompNo_NonShare,0)

		if ISNULL(@sFirstCompNo_NonShare,0) > 0 BEGIN
			;WITH cteTotalAmt AS (
				SELECT 
					@sFirstCompNo_NonShare AS wCompNo, 
					SUM(wBFDrink) AS wBFDrink,
					SUM(wCurTotExp) AS wCurTotExp,
					SUM(wCurTotExp_Card) AS wCurTotExp_Card,
					SUM(wDrinkRemain) AS wDrinkRemain,
					SUM(wExpRemain) AS wExpRemain
				FROM #sMthEndLst s
				left join #sLocCompList c 
					ON s.wCompNo=c.wCompNo 
					AND c.wCageCodeIn = s.wCageCodeIn -- #1
				WHERE 
					c.wDrinkGrp = 1 
					AND s.wTranType = 'H'
			)
			UPDATE e
			SET e.wBFDrink = d.wBFDrink,
				e.wCurTotExp = d.wCurTotExp,
				e.wCurTotExp_Card = d.wCurTotExp_Card,
				e.wDrinkRemain = d.wDrinkRemain,
				e.wExpRemain = d.wExpRemain
			FROM #sMthEndLst e
			left join cteTotalAmt d 
				ON e.wCompNo = d.wCompNo
			WHERE 
				e.wCompNo = @sFirstCompNo_NonShare 
				AND e.wTranType = 'H'
		END


		UPDATE #sMthEndLst
		SET wBFDrink = 0,
			wCurTotExp = 0,
			wCurTotExp_Card = 0,
			wDrinkRemain = 0,
			wExpRemain = 0
		WHERE 
			wCompNo NOT IN (ISNULL(@sFirstCompNo_Share, 0),ISNULL(@sFirstCompNo_NonShare, 0))
			AND wTranType = 'H'

					
		IF (ISNULL(@pMode, '') = '')
		BEGIN
			-- Check 有冇B 數
			IF ISNULL((SELECT SUM(wRolling) FROM #sRollList WHERE wShowType IN ('B', 'BX')),0) = 0  
			BEGIN
				SET @pInstantCardCodeInBPlay = ''
			END

			;WITH cteMthEnd AS (
				SELECT
					wCompNo, wCageCodeIn, wAgentCodeIn, wAgentCodeIn AS wDnAgentCodeIn, wCurrCode,
					SUM(wC_Roll) AS wC_Roll,
					SUM(wS_Roll) AS wS_Roll,
					SUM(wI_Roll) AS wI_Roll,
					SUM(wCI_Roll) AS wCI_Roll,
					SUM(wMI_Roll) AS wMI_Roll,
					0 AS wC_Comm,
					0 AS wC_Drink,
					0 AS wS_Comm,
					0 AS wS_Drink,
					0 AS wI_Comm,
					0 AS wI_Drink ,
					0 AS wCI_Comm,
					0 AS wCI_Drink,
					0 AS wMI_Comm,
					0 AS wMI_Drink,
					0 AS wBFDrink,
					0 AS wBFExp ,
					0 AS wBFExpDeduct,
					0 AS wPenaltyDeduct,
					0 AS wPenalty,
					0 AS wBFPenalty,
					0 AS wCurTotComm ,
					0 AS wCurTotDrink , 0 AS wCurTotExp,  0 AS  wCurTotExp_Card,
					0 AS wCurTotDrinkRemain_Share, 0 AS wCurTotDrinkRemain_NonShare, 0 AS wDrinkRemain,
					0 AS wDrinkToNextMonth , 0 AS wDrinkToCash,  0 AS wDrinkPeriod,
					0 AS wExpRemain ,  0 AS wCommission,
					0 AS wCommissionCutoff,
					'D' AS wTranType,
					'' AS wTableType, '' AS wCurrCodeLocal,
					0 AS wGlobalPoint_InHKD, 0 AS wGlobalPoint_InForeignCurr,
					0 AS wFxRateCurrToHKD, 0 AS wFxRateDivideCurrToHKD,
					0 AS wSortSeq,
					0 AS wCommissionHKD,
					0 AS wCommissionCutoffHKD,
					'' AS wBonusType
				FROM #sMthEndLst
				WHERE 
					wTranType = 'D'
				GROUP BY 
					wCompNo, wCageCodeIn, wAgentCodeIn, wCurrCode
			)
			INSERT INTO #sInstantResult
					( wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName, wDnAgentCode, wDnAgentCName, wCompNo,
						wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm,
						wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink,
						wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain,
						wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, wExpRemain, wCommission, wCommissionCutoff, wTranType,
						wCommRate, wDrinkRate, wInstCardCodeIn, wInstCardCode, wInstCardCName, wExpCard2CodeIn, wExpCard2Code,
						wExpCard2CName, wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, wDrinkGrp,
						wSettleLevel, wCurDateTime, wDeductExpOpt, wCurrCodeLocal, wCommissionHKD, wCommissionCutoffHKD,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD,
						wGlobalPoint_InForeignCurr, wLocationGrp, wCustomerCName, wUpdDt, wUpdBy, wCommDtl_Display,
						wInstantCardCodeInBPlay, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
						wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
						wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
						wCurrRateLst_Display, wHavePoint )				
			SELECT  @sCompNoMain AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, c.wCName AS wCompCName, m.wAgentCode AS wAgentCode, m.wCName AS wAgentCName,
			 	m1.wAgentCode AS wDnAgentCode, m1.wCName AS wDnAgentCName, e.wCompNo, e.wCageCodeIn, c.wCageCName AS wCageCName, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode,
				(e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) AS w_TotalRoll,
				e.wC_Roll, e.wC_Comm, e.wC_Drink, e.wS_Roll, e.wS_Comm, e.wS_Drink, e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink,
				e.wMI_Roll, e.wMI_Comm, e.wMI_Drink, e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenaltyDeduct, e.wPenalty, e.wBFPenalty,
				e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card,	e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, 
				e.wDrinkRemain, e.wDrinkToNextMonth , e.wDrinkToCash, e.wDrinkPeriod, e.wExpRemain, e.wCommission, 0 AS wCommissionCutoff,
				'H' AS wTranType, 0 AS wCommRate, 0 AS wDrinkRate,
				ISNULL(@sInstCardCodeIn,'') AS wInstCardCodeIn, ISNULL(@sInstCardCode,'') AS wInstCardCode, ISNULL(@sInstCardCName,'') AS wInstCardCName,				
				ISNULL(@sExpCard2CodeIn,'') AS wExpCard2CodeIn, ISNULL(@sExpCard2Code,'')	AS wExpCard2Code, ISNULL(@sExpCard2CName,'') AS wExpCard2CName,
				ISNULL(@sBFExpCardCodeIn,'') AS wBFExpCardCodeIn,	ISNULL(@sBFExpCardCode,'') AS wBFExpCardCode, ISNULL(@sBFExpCardCName,'') AS wBFExpCardCName,
				'OK' AS wRtnStatus, @sProcessType AS wRtnSettleTran, 0 AS wDrinkGrp, 0 AS wSettleLevel, @sCurDateTime AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt,
				e.wCurrCodeLocal, e.wCommissionHKD, 0 AS wCommissionCutoffHKD, e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD,
				@pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, @pLocationGrp, '' AS wCustomerCName, NULL AS wUpdDt, 1000000000,
				ISNULL(@sCommByCurrLst,''), @pInstantCardCodeInBPlay, '' AS wRpt_ItemCode, 0 AS wRpt_Macau_Share_HKD, 0 AS wRpt_Macau_Share_CNY,
				0 AS wRpt_Macau_NonShare_HKD, 0 AS wRpt_Macau_NonShare_CNY, 0 AS wRpt_Philip_HKD, 0 AS wRpt_Philip_CNY, 0 AS wRpt_Philip_PHP,
				0 AS wRpt_Philip_TWD, 0 AS wRpt_Aust_AUD, 0 AS wRpt_Aust_HKD, 0 AS wRpt_Aust_CNY, 0 AS wRpt_Korea_KRW, 0 AS wRpt_Korea_CNY, 0 AS wRpt_Viet_HKD,
				0 AS wRpt_Viet_CNY, ISNULL(@sCurrRateLst,''), @pHavePoint AS wHavePoint
			FROM #sLocCompList c
			Left JOIN cteMthEnd e 
				ON c.wCompNo = e.wCompNo 
				AND e.wCageCodeIn = c.wCageCodeIn -- #1
			Left JOIN mAgent m WITH (NOLOCK) 
				ON m.wAgentCodeIn = e.wAgentCodeIn
			Left JOIN mAgent m1 WITH (NOLOCK) 
				ON m1.wAgentCodeIn = e.wDnAgentCodeIn
			Where
				c.wStatus ='A'  
				AND e.wTranType ='D' 
				AND ((e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) <> 0 
					OR (e.wCurTotExp + e.wCurTotExp_Card) <> 0 
					OR e.wExpRemain <> 0)
			ORDER BY
				e.wTranType DESC, e.wBonusType, e.wCompNo, e.wCurrCode, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, c.wDrinkGrp, c.wSortSeq
		END
		ELSE
		BEGIN
			INSERT INTO #sInstantResult
					( wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName, wDnAgentCode, wDnAgentCName, wCompNo,
						wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm,
						wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink,
						wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain,
						wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, wExpRemain, wCommission, wCommissionCutoff, wTranType,
						wCommRate, wDrinkRate, wInstCardCodeIn, wInstCardCode, wInstCardCName, wExpCard2CodeIn, wExpCard2Code,
						wExpCard2CName, wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, wDrinkGrp,
						wSettleLevel, wCurDateTime, wDeductExpOpt, wCurrCodeLocal, wCommissionHKD, wCommissionCutoffHKD,
						wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD,
						wGlobalPoint_InForeignCurr, wLocationGrp, wCustomerCName, wUpdDt, wUpdBy, wCommDtl_Display,
						wInstantCardCodeInBPlay, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD,
						wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
						wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
						wCurrRateLst_Display, wHavePoint )				
			SELECT  
				@sCompNoMain AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, c.wCName AS wCompCName, m.wAgentCode AS wAgentCode, m.wCName AS wAgentCName,
			 	m1.wAgentCode AS wDnAgentCode, m1.wCName AS wDnAgentCName, e.wCompNo, e.wCageCodeIn, mc.wCName AS wCageCName, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode,
				(e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) AS w_TotalRoll, e.wC_Roll, e.wC_Comm, e.wC_Drink,
				e.wS_Roll, e.wS_Comm, e.wS_Drink, e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, e.wMI_Roll, e.wMI_Comm, e.wMI_Drink,
				e.wBFDrink,	e.wBFExp, e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty, e.wBFPenalty, e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card,
				e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth, e.wDrinkToCash, e.wDrinkPeriod,
				e.wExpRemain, e.wCommission,
				(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) AS int) < 50
					THEN e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) AS int)
					ELSE e.wCommission - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommission AS bigint)),2) AS int) +50 END) AS wCommissionCutoff,
				'H' AS wTranType, 0 AS wCommRate, 0 AS wDrinkRate,
				ISNULL(@sInstCardCodeIn,'') AS wInstCardCodeIn, ISNULL(@sInstCardCode,'') AS wInstCardCode, ISNULL(@sInstCardCName,'') AS wInstCardCName,					
				ISNULL(@sExpCard2CodeIn,'') AS wExpCard2CodeIn, ISNULL(@sExpCard2Code,'')	AS wExpCard2Code, ISNULL(@sExpCard2CName,'') AS wExpCard2CName,
				ISNULL(@sBFExpCardCodeIn,'') AS wBFExpCardCodeIn,	ISNULL(@sBFExpCardCode,'') AS wBFExpCardCode, ISNULL(@sBFExpCardCName,'') AS wBFExpCardCName,
				'OK' AS wRtnStatus, cast(@sProcessType AS nvarchar(100)) AS wRtnSettleTran, 0 AS wDrinkGrp, 0 AS wSettleLevel, @sCurDateTime AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt, 
				e.wCurrCodeLocal, e.wCommissionHKD,
				(CASE WHEN CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) AS int) < 50
					THEN e.wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) AS int)
					ELSE e.wCommissionHKD - CAST(RIGHT(CONVERT(nvarchar(20), CAST(e.wCommissionHKD AS bigint)),2) AS int) +50 END) AS wCommissionCutoffHKD,
				e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, @pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, 
				@pLocationGrp, '' AS wCustomerCName, NULL AS wUpdDt, 1000000000,
				ISNULL(@sCommByCurrLst,''), @pInstantCardCodeInBPlay, '' AS wRpt_ItemCode, 0 AS wRpt_Macau_Share_HKD, 0 AS wRpt_Macau_Share_CNY,
				0 AS wRpt_Macau_NonShare_HKD, 0 AS wRpt_Macau_NonShare_CNY, 0 AS wRpt_Philip_HKD, 0 AS wRpt_Philip_CNY, 0 AS wRpt_Philip_PHP,
				0 AS wRpt_Philip_TWD, 0 AS wRpt_Aust_AUD, 0 AS wRpt_Aust_HKD, 0 AS wRpt_Aust_CNY, 0 AS wRpt_Korea_KRW, 0 AS wRpt_Korea_CNY, 0 AS wRpt_Viet_HKD,
				0 AS wRpt_Viet_CNY, ISNULL(@sCurrRateLst, ''), @pHavePoint AS wHavePoint
			FROM #sLocCompList c
			Left JOIN #sMthEndLst e 
				ON c.wCompNo = e.wCompNo 
				AND e.wCageCodeIn = c.wCageCodeIn -- #1
			Left JOIN mAgent m WITH (NOLOCK) 
				ON m.wAgentCodeIn = e.wAgentCodeIn
			Left JOIN mAgent m1 WITH (NOLOCK) 
				ON m1.wAgentCodeIn = e.wDnAgentCodeIn
			LEFT JOIN dbo.mCage mc WITH (NOLOCK) 
				ON mc.wCompNo = e.wCompNo 
				AND mc.wCageCodeIn = e.wCageCodeIn
			Where 
				c.wStatus = 'A'  
				AND wTranType = 'H' 
				AND ((e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) <> 0 
					OR (e.wCurTotExp + e.wCurTotExp_Card) <> 0 
					OR e.wExpRemain <> 0)
			ORDER BY 
				e.wTranType DESC, m.wSort1, m.wSort2, m.wSort3, m1.wSort1, m1.wSort2, m1.wSort3, c.wDrinkGrp, c.wSortSeq
		END
		
		IF @pMode = 'V'
		BEGIN
			--
			;WITH cteCommList AS (
				SELECT @sCurDateTime AS wCurDateTime, 0 AS wCompNoMain, @pAgentCodeIn AS wAgentCodeIn, @sAgentCode AS wAgentCode,
					@sAgentCName AS wAgentCName, c.wCompNo AS wCompNo, c.wCageCodeIn, lc.wCageCName AS wCageCName, 'RPD' AS wTranType, 'Rolling' AS wRpt_ItemCode,
					lc.wCName AS wCompCName,
					c.wCurrCode,
					SUM(wRolling) AS w_TotalRoll,
					SUM(wCommOrg) AS wCommission,
					SUM(CASE WHEN c.wRollTypeCode = 'C' THEN wRolling * wFxRateChip ELSE 0 END ) AS wC_Roll,
					SUM(CASE WHEN c.wRollTypeCode = 'S' THEN wRolling * wFxRateChip ELSE 0 END ) AS wS_Roll,
					SUM(CASE WHEN c.wRollTypeCode = 'I' THEN wRolling * wFxRateChip ELSE 0 END ) AS wI_Roll,
					SUM(CASE WHEN c.wRollTypeCode = 'CI' THEN wRolling * wFxRateChip ELSE 0 END ) AS wCI_Roll,
					SUM(CASE WHEN c.wRollTypeCode = 'MI' THEN wRolling * wFxRateChip ELSE 0 END ) AS wMI_Roll,
					SUM(CASE WHEN c.wRollTypeCode = 'C' THEN c.wCommOrg ELSE 0 END ) AS wC_Comm,
					SUM(CASE WHEN c.wRollTypeCode = 'S' THEN c.wCommOrg ELSE 0 END ) AS wS_Comm,
					SUM(CASE WHEN c.wRollTypeCode = 'I' THEN c.wCommOrg ELSE 0 END ) AS wI_Comm,
					SUM(CASE WHEN c.wRollTypeCode = 'CI' THEN c.wCommOrg ELSE 0 END ) AS wCI_Comm,
					SUM(CASE WHEN c.wRollTypeCode = 'MI' THEN c.wCommOrg ELSE 0 END ) AS wMI_Comm
				FROM #sCommList c
				INNER JOIN #sLocCompList lc 
					ON lc.wCompNo = c.wCompNo 
					AND lc.wCageCodeIn = c.wCageCodeIn -- #1
				GROUP BY
					c.wCompNo, lc.wCName, c.wCageCodeIn, lc.wCageCName, c.wCurrCode, c.wRollTypeCode
			)
			INSERT INTO #sInstantResult (wCurDateTime, wCompNoMain, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wCageCName, wTranType, wRpt_ItemCode,
										wCompCName, wCurrCode, w_TotalRoll, wCommission, wC_Roll, wS_Roll, wI_Roll, wCI_Roll, wMI_Roll, wC_Comm, wS_Comm, wI_Comm, wCI_Comm, wMI_Comm)
			SELECT
				wCurDateTime, wCompNoMain, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wCageCName, wTranType, wRpt_ItemCode,
				wCompCName, wCurrCode, 	w_TotalRoll,
				ROUND(wCommission, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)), 
				wC_Roll, wS_Roll, wI_Roll, wCI_Roll, wMI_Roll,
				ROUND(wC_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wS_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wI_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wCI_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wMI_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END))
			FROM
			cteCommList


			INSERT INTO #sInstantResult ( wCurDateTime, wAgentCodeIn, wAgentCode, wAgentCName, wCompNoMain, wTranType, wRpt_ItemCode,
										 wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
										 wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
										 wRpt_Aust_AUD,	wRpt_Aust_HKD, wRpt_Aust_CNY,
										 wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY)
			SELECT @sCurDateTime, @pAgentCodeIn, @sAgentCode, @sAgentCName, 0, 'RPP', wRpt_ItemCode,
					wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
					wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
					wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
					wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY
			FROM
				#sPointExpenseList
		END

		GOTO ResultHandle
	END
	ELSE
	BEGIN
		-- Header
		SELECT 
			TOP 1 @sMaxComm_CompNo = wCompNo 
		FROM #sMthEndLst 
		WHERE 
			wCommission > 0 
			AND wTranType = 'H' 
		ORDER BY
			wCommission DESC

		SET @sCommission_Neg = 0;
		SELECT 
			@sCommission_Neg = SUM(wCommission)
		FROM #sMthEndLst 
		WHERE 
			wTranType = 'H' 
			AND wCommission < 0

		IF @sMaxComm_CompNo > 0 AND @sCommission_Neg < 0 
		BEGIN
			UPDATE #sMthEndLst 
			SET 
				wCommission = wCommission + @sCommission_Neg
			WHERE 
				wCompNo = @sMaxComm_CompNo 
				AND wTranType = 'H'

			-- Reset to zero
			UPDATE #sMthEndLst 
			SET 
				wCommission = 0
			WHERE 
				wTranType = 'H' 
				AND wCommission < 0 
		END


		--Update Header
		UPDATE #sMthEndLst 
		SET 
			wCommissionCutoff = ISNULL((SELECT SUM(wCommission) FROM #sMthEndLst WHERE wTranType = 'H'),0)
		FROM #sMthEndLst e
		WHERE 
			e.wTranType='H'
			AND e.wRowId = (SELECT MIN(wRowId) FROM #sMthEndLst WHERE wTranType = 'H')


		
		INSERT INTO #sInstantResult
				( wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName, wDnAgentCode, wDnAgentCName, wCompNo,
					wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
					wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink, wMI_Roll, wMI_Comm,
					wMI_Drink, wBFDrink, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink,
					wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain,
					wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod, wExpRemain, wCommission, wCommissionCutoff, wTranType,
					wCommRate, wDrinkRate, wInstCardCodeIn, wInstCardCode, wInstCardCName, wExpCard2CodeIn, wExpCard2Code,
					wExpCard2CName, wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, wDrinkGrp,
					wSettleLevel, wCurDateTime, wDeductExpOpt, wCurrCodeLocal, wCommissionHKD, wCommissionCutoffHKD,
					wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD,
					wGlobalPoint_InForeignCurr, wLocationGrp, wCustomerCName, wUpdDt, wUpdBy, wCommDtl_Display,
					wInstantCardCodeInBPlay, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY,
					wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP,
					wRpt_Philip_TWD, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD,
					wRpt_Viet_CNY, wCurrRateLst_Display, wHavePoint )
		SELECT 
			@sCompNoMain AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, '' AS wCompCName, m.wAgentCode AS wAgentCode, m.wCName AS wAgentCName,
			'' AS wDnAgentCode, '' AS wDnAgentCName, 0 AS wCompNo, '' AS wCageCodeIn, '' AS wCageCName, e.wAgentCodeIn, '' AS wDnAgentCodeIn, max(e.wCurrCode) AS wCurrCode,
			SUM(e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) AS w_TotalRoll, SUM(e.wC_Roll) AS wC_Roll, SUM(e.wC_Comm) AS wC_Comm, SUM(e.wC_Drink) AS wC_Drink,
			SUM(e.wS_Roll) AS wS_Roll, SUM(e.wS_Comm) AS wS_Comm, SUM(e.wS_Drink) AS wS_Drink,
			SUM(e.wI_Roll) AS wI_Roll, SUM(e.wI_Comm) AS wI_Comm, SUM(e.wI_Drink) AS wI_Drink,
			SUM(e.wCI_Roll) AS wCI_Roll, SUM(e.wCI_Comm) AS wCI_Comm, SUM(e.wCI_Drink) AS wCI_Drink,
			SUM(e.wMI_Roll) AS wMI_Roll, SUM(e.wMI_Comm) AS wMI_Comm, SUM(e.wMI_Drink) AS wMI_Drink,
			SUM(e.wBFDrink) AS wBFDrink, SUM(e.wBFExp) AS wBFExp, SUM(e.wBFExpDeduct) AS wBFExpDeduct, SUM(e.wPenaltyDeduct) AS wPenaltyDeduct,
			SUM(e.wPenalty) AS wPenalty, SUM(e.wBFPenalty) AS wBFPenalty, SUM(e.wCurTotComm) AS wCurTotComm, SUM(e.wCurTotDrink) AS wCurTotDrink, SUM(e.wCurTotExp) AS wCurTotExp,
			SUM(ISNULL(e.wCurTotExp_Card, 0)) AS wCurTotExp_Card, SUM(e.wCurTotDrinkRemain_Share) AS wCurTotDrinkRemain_Share,
			SUM(e.wCurTotDrinkRemain_NonShare) AS wCurTotDrinkRemain_NonShare, SUM(e.wDrinkRemain) AS wDrinkRemain,
			SUM(e.wDrinkToNextMonth) AS wDrinkToNextMonth, SUM(e.wDrinkToCash) AS wDrinkToCash, 0 AS wDrinkPeriod ,
			SUM(e.wExpRemain) AS wExpRemain, SUM(e.wCommission) AS wCommission,	SUM(e.wCommissionCutoff) AS wCommissionCutoff, 'H' AS wTranType,  0 AS wCommRate, 0 AS wDrinkRate,
			ISNULL(@sInstCardCodeIn,'') AS wInstCardCodeIn, ISNULL(@sInstCardCode,'') AS wInstCardCode, ISNULL(@sInstCardCName,'') AS wInstCardCName,			
			ISNULL(@sExpCard2CodeIn,'') AS wExpCard2CodeIn, ISNULL(@sExpCard2Code,'') AS wExpCard2Code, ISNULL(@sExpCard2CName,'') AS wExpCard2CName,
			ISNULL(@sBFExpCardCodeIn,'') AS wBFExpCardCodeIn,	ISNULL(@sBFExpCardCode,'')	AS wBFExpCardCode, ISNULL(@sBFExpCardCName,'') AS wBFExpCardCName,
			'OK' AS wRtnStatus,	cast('' AS nvarchar(100)) AS wRtnSettleTran, 0 AS wDrinkGrp, 0 AS wSettleLevel, @sCurDateTime AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt,
			max(e.wCurrCodeLocal), SUM(e.wCommissionHKD) AS wCommissionHKD, SUM(e.wCommissionCutoffHKD) AS wCommissionCutoffHKD,
			max(e.wFxRateCurrToHKD), max(e.wFxRateDivideCurrToHKD),	@pGlobalPointFxRate, SUM(e.wGlobalPoint_InHKD) AS wGlobalPoint_InHKD, 
			SUM(e.wGlobalPoint_InForeignCurr) AS wGlobalPoint_InForeignCurr, @pLocationGrp, '' AS wCustomerCName, NULL AS wUpdDt, 1000000000,
			@sCommByCurrLst , @pInstantCardCodeInBPlay, '' AS wRpt_ItemCode, 0 AS wRpt_Macau_Share_HKD, 0 AS wRpt_Macau_Share_CNY,
			0 AS wRpt_Macau_NonShare_HKD, 0 AS wRpt_Macau_NonShare_CNY, 0 AS wRpt_Philip_HKD, 0 AS wRpt_Philip_CNY, 0 AS wRpt_Philip_PHP,
			0 AS wRpt_Philip_TWD, 0 AS wRpt_Aust_AUD, 0 AS wRpt_Aust_HKD, 0 AS wRpt_Aust_CNY, 0 AS wRpt_Korea_KRW, 0 AS wRpt_Korea_CNY, 0 AS wRpt_Viet_HKD,
			0 AS wRpt_Viet_CNY, @sCurrRateLst, @pHavePoint AS wHavePoint
		FROM #sMthEndLst e
		LEFT JOIN mAgent m 
			ON m.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			e.wTranType = 'H'
		GROUP BY 
			e.wAgentCodeIn, m.wAgentCode, m.wCName


		GOTO ResultHandle
	END



ErrorHandle: 	
VoidErrorHandle:
ResultHandle:
	
	-- Return Final Records
	SELECT 
		wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName,
		wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll,
		wC_Roll, wC_Comm, wC_Drink,
		wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink,
		wMI_Roll, wMI_Comm, wMI_Drink,
		wBFDrink,
		wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty,wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
		wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod,
		wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn, wInstCardCode,
		wInstCardCName, wExpCard2CodeIn, wExpCard2Code, wExpCard2CName,
		wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran, wDrinkGrp,  wSettleLevel,
		wCurDateTime, wDeductExpOpt, wCurrCodeLocal, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD,
		wGlobalPoint_InForeignCurr, wLocationGrp,
		wCommissionHKD, wCommissionCutoffHKD,
		wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wCustomerCName, wUpdDt, wUpdBy,		
		wCommDtl_Display, wInstantCardCodeInBPlay,
		--For Commission Bills 佣金單 (消費及積分表) Preview
		wRpt_ItemCode,
		wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
	   	wRpt_Philip_HKD, wRpt_Philip_CNY,  wRpt_Philip_PHP, wRpt_Philip_TWD, 
		wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
		wRpt_Korea_KRW, wRpt_Korea_CNY, 
		wRpt_Viet_HKD, wRpt_Viet_CNY,
		wCurrRateLst_Display,
		wHavePoint
	From #sInstantResult
	ORDER BY wTranType, wAgentCode, wDnAgentCode, wDrinkGrp

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

	IF OBJECT_ID('tempdb..#sSettleCommLst') IS NOT NULL
		DROP TABLE #sSettleCommLst

	IF OBJECT_ID('tempdb..#sAgentLockLst') IS NOT NULL
		DROP TABLE #sAgentLockLst

	IF OBJECT_ID('tempdb..#sRollTranOpenStatusList') IS NOT NULL
		DROP TABLE #sRollTranOpenStatusList
		
	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl

	IF OBJECT_ID('tempdb..#uSettleTranInstantDtlSum') IS NOT NULL
		DROP TABLE #uSettleTranInstantDtlSum

	IF OBJECT_ID('tempdb..#sLocCompList') IS NOT NULL
		DROP TABLE #sLocCompList

	IF OBJECT_ID('tempdb..#sAgentUnShowList') IS NOT NULL
		DROP TABLE #sAgentUnShowList

	IF OBJECT_ID('tempdb..#sDeductPriorityList') IS NOT NULL
		DROP TABLE #sDeductPriorityList

	IF OBJECT_ID('tempdb..#sSettleCurrPrioritySet') IS NOT NULL
		DROP TABLE #sSettleCurrPrioritySet

	IF OBJECT_ID('tempdb..#sBFExp') IS NOT NULL
		DROP TABLE #sBFExp

	IF OBJECT_ID('tempdb..#sExpList') IS NOT NULL
		DROP TABLE #sExpList

	IF OBJECT_ID('tempdb..#sExpSettleDtlList') IS NOT NULL
		DROP TABLE #sExpSettleDtlList

	IF OBJECT_ID('tempdb..#sExpDepositLst') IS NOT NULL
		DROP TABLE #sExpDepositLst

	IF OBJECT_ID('tempdb..#sBFDrinkList') IS NOT NULL
		DROP TABLE #sBFDrinkList

	IF OBJECT_ID('tempdb..#sAgentRollLst') IS NOT NULL
		DROP TABLE #sAgentRollLst

	IF OBJECT_ID('tempdb..#sRollList') IS NOT NULL
		DROP TABLE #sRollList

	IF OBJECT_ID('tempdb..#sTmpRollList') IS NOT NULL
		DROP TABLE #sTmpRollList

	IF OBJECT_ID('tempdb..#sRtnRollTranDtl') IS NOT NULL
		DROP TABLE #sRtnRollTranDtl

	IF OBJECT_ID('tempdb..#sEasyBetBPlayLst') IS NOT NULL
		DROP TABLE #sEasyBetBPlayLst

	IF OBJECT_ID('tempdb..#sCommListDtl') IS NOT NULL
		DROP TABLE #sCommListDtl
	
	IF OBJECT_ID('tempdb..#sCommList') IS NOT NULL
		DROP TABLE #sCommList

	IF OBJECT_ID('tempdb..#sCommListDtlSum') IS NOT NULL
		DROP TABLE #sCommListDtlSum

	IF OBJECT_ID('tempdb..#sDrinkCompareList') IS NOT NULL
		DROP TABLE #sDrinkCompareList

	IF OBJECT_ID('tempdb..#sMthEndLst') IS NOT NULL
		DROP TABLE #sMthEndLst

	IF OBJECT_ID('tempdb..#sSettleSet') IS NOT NULL
		DROP TABLE #sSettleSet
		
	IF OBJECT_ID('tempdb..#sPointExpenseList') IS NOT NULL
		DROP TABLE #sPointExpenseList

	IF OBJECT_ID('tempdb..#sInstantResult') IS NOT NULL
		DROP TABLE #sInstantResult
END
GO
