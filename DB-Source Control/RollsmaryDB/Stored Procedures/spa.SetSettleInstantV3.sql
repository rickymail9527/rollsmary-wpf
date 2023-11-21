SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetSettleInstantV3]

	@pCompNo					INT,
 	@pCageCodeIn				VARCHAR(14),
	@pDate						DATETIME,
	@pShift						VARCHAR(1),
	@pYearMth					VARCHAR(6),
	@pAgentCodeIn				VARCHAR(14),
	@pLineGrp					NVARCHAR(10),
	@pShowType					VARCHAR(1),			-- Show (H)eader/(D)etails
	@pCreateRec					VARCHAR(1),			-- Y = (Yes) Write Trans to the Tables
	@pMode						VARCHAR(1),			-- V = Preview, X = Cancel Instant Transaction, '' = Nothing  for Reporting
	@pSettleTranNo				VARCHAR(20),		-- IF it has Settlement transaction
	@pUpdBy						BIGINT,
	@pDeductExpOpt				INT=3,				-- 0 = Deduct Share Expense, 1 = Deduct Non-Share Expense, 3 = Deduct All Type Expense, 9 = Do not Deduct any Type of Expense
	@pInstantCardCodeIn			VARCHAR(14)='',		-- ''= Run in Default Card , <>'' move Rolling to special AgentCodeIn	
	@pLocationGrp				VARCHAR(15) = '',	
	@pGlobalPointFxRate			NUMERIC(9,6) = 0,		-- Global Point = Macau 共用積分 (HKD), use to exchange HKD to Foreign Currency
	@pCustomerRid				BIGINT,
	@pAuthBy					BIGINT,				-- 授權人RID	
	@pCounter					VARCHAR(2),
	@pRemark					NVARCHAR(100),
	@pSettleType				VARCHAR(2) = 'I',	-- I 即出 MI 月結即出 佣金不同
	@pHavePoint					VARCHAR(1),
	@pCurrLst					XML='',
	@pCommLst					XML='',	 			-- 指定場管, 可即出有關貨幣
	@pGUID						VARCHAR(30)

	/*
		2020-05-14 OP#38420, 永利1 永利2 永利皇宮(61, 18, 70), AA844 / JK844 轉JK840 
		2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field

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
			-- Get 可以即出既電投號碼
			-- Get 好E投 B Play List
			-- Get E城 新Flow
			-- Get Curr Month BPlay
			-- Get Curr Month BPlay (LVLMTHCOMM)
			-- Get 好E投BE新Flow List

			-- Get Agent All A數 Rolling
			-- Get Agent All 舊BE Rolling
			-- Get Agent All B, BX數 Rolling	
			-- Get Agent All 新BE Rolling
			-- Get Agent All 新BE (E城) Rolling
			-- Get Agent All 食下線BX數 Rolling	

			-- Play A for All Location GROUP
			-- 好E投 舊BE Rolling List
			-- 好E投新Flow Get Rolling (BE)
			-- B Play / BX 偷食 Commission
			-- 上線偷食下線BX Commission
		#13 Check B Play Instant Card
		#13.5 
			1. OP#43512 如即出佣金需要睇即出轉碼, 有$1新錢 (包括存卡新存款/開工帶黎新錢), 該條即出佣金當作新佣金 
			2. B數如果現金/現金碼入場 都係新佣金
		#14.0 放返最raw既rolling數去做紀錄
		#14 Set Comm Detail
		#15 地區扣減
			Step 01		-> negative Card Expense Clear positive card Expense
			Step 02		-> free expense (same AS Drink) - normal expense (IF free expense remain, THEN change to drink)
			Step 02.1	-> Use BF Drink - 去扣 >> 前欠消費(Normal BF Expense)
			Step 02.2	-> Use Free Exp - 去扣 >> 前欠消費(Normal BF Expense)
			Step 03		-> BF Drink - Current Negative Drink
						-> BF Drink - normal expense
			Step 03.1	-> 用BF 積分扣 當月消費
			Step 03.2	-> deduct Non-Share Expense BY BF Share-Drink IF nothing BF Non-Shrink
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
		#19 UPDATE Commission Remain (ExpSettle, BFExpSettle)
		#20 Insert #sPointExpenseList
		#21 Insert new customer
		#22 Group Rolling List 去準備即出對扣Rolling
		#23 Insert #sChipTran by case
		#24 準備call Transfer Centre, 分#sChipTranFromTo
		#25 GROUP Source to more than ON targets, #sChipTranFromToGrp
		#26 唔同Type Insert into #sSettleTranInstantDtlSum
		#27 Start BEGIN TRAN
		#28 Get & Set SettleTranNo
		#29 Insert real Table eSettleTranInstant, eSettleTranInstantDtl, eSettleTranInstantDtlSum
		#30 Update SettleTranNo to other table set refNo
		#31 Create BF Expense (eBFTran - wItemGrp='BFEXP')
		#32 Add eExpTran
		#33 Sync Records WITH CRM System
		#34 Add BFTran, CurPoint
		#35 Call Transfer Centre
		#36 對扣Rolling
		#37 Checking Process & COMMIT TRAN
		#38 Preview

	*/
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	/*
	DECLARE @sRtn TABLE (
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
	    wSettleCurrCode 				VARCHAR(3),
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
		wRpt_Macau_Share_HKD			NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_Share_CNY			NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_HKD		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_CNY		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_HKD			NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_CNY			NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_CNY					NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_PHP					NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_TWD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_AUD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_CNY					NUMERIC(18,4) DEFAULT 0,
		wRpt_Korea_KRW					NUMERIC(18,4) DEFAULT 0,
		wRpt_Korea_CNY					NUMERIC(18,4) DEFAULT 0,		
		wRpt_Viet_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_CNY					NUMERIC(18,4) DEFAULT 0,
		--2023-06-26 Osborn add VND,USD
		wRpt_Viet_VND					NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_USD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_CNY					NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_USD					NUMERIC(18,4) DEFAULT 0,
		wCurrRateLst_Display			VARCHAR(1000),
		wHavePoint						VARCHAR(1),
		wPt_LocationGrp					VARCHAR(15) DEFAULT '', 
		wPt_CurrCode					VARCHAR(3) DEFAULT '', 
		wPt_ShareAmount					NUMERIC(18, 4) DEFAULT 0, 		
		wPt_NonShareAmount				NUMERIC(18, 4) DEFAULT 0, 
		wPt_SettleLocationGrp			VARCHAR(15) DEFAULT '', 
		wPt_FxRateDaily					NUMERIC(12, 6) DEFAULT 0, 
		wPt_DeductRatio					NUMERIC(12, 6) DEFAULT 0, 
		wPt_SettleCurrCode				VARCHAR(3) DEFAULT '', 
		wPt_ShareSettleAmount			NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareSettleAmount		NUMERIC(18, 4) DEFAULT 0,
		wPt_IsWynnShare					CHAR(1) DEFAULT 'N'
	)
	SELECT * FROM @sRtn sr RETURN
	*/

	-- #1 Create Tmp Table
	-- Curr table FROM XML
	CREATE TABLE #sCurrList
    (
		wCurr				VARCHAR(3),
		wFxRate				NUMERIC(12,6) DEFAULT 0,
		wFxRateDivide		NUMERIC(12,6) DEFAULT 0,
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
		wSettleCurrCode		VARCHAR(3),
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
		wRefNo				VARCHAR(15),
		wSortSeq			INT
    )

	-- Current Still Running Rolling List, only void use
	CREATE TABLE #sRollTranOpenStatusList
	(
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wAgentCodeIn			VARCHAR(14),
		wTranNo					VARCHAR(14),
		wRolling				NUMERIC(22,4),
		wType					VARCHAR(1),
		wRollingSettle			NUMERIC(22,4),		
		wChipCode				VARCHAR(10),
		wCurrCode				VARCHAR(3),
		wCardCode				NVARCHAR(5),
		wFxRate					NUMERIC(12,6),
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wRefNoBPlay				VARCHAR(20),
		wRollTranDtlRID			BIGINT,
		wRoll_C					NUMERIC(22,4) DEFAULT(0),
		wRoll_S					NUMERIC(22,4) DEFAULT(0),
		wRoll_I					NUMERIC(22,4) DEFAULT(0),
		wRoll_CI				NUMERIC(22,4) DEFAULT(0),
		wRoll_MI				NUMERIC(22,4) DEFAULT(0),
		wFxRateChip				NUMERIC(12,6) DEFAULT(1),
		wTelbSessionID			VARCHAR(14) NULL,
		wSettleCurrCode			VARCHAR(3),
		wSettleInstantRefNo		VARCHAR(20)  DEFAULT('')
	)

	CREATE TABLE #sAgentRollLst
    (
        wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
        wAgentCodeIn			VARCHAR(14),
		wTranNo					VARCHAR(14),
		wChipCode				VARCHAR(10),
        wCurrCode				VARCHAR(3),
		wSettleCurrCode			VARCHAR(3),
		wCardCode				NVARCHAR(5),
		wRollTypeCode			VARCHAR(5),
		wYearMth				VARCHAR(6),
        wRoll					NUMERIC(22,4) DEFAULT 0,
		wCommRate				NUMERIC(12,6) DEFAULT 0,
		wDrinkGrp				INT,
		wDrinkRate				NUMERIC(12,6) DEFAULT 0,
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wRefNoBPlay				VARCHAR(20),
		wFxRate					NUMERIC(12,6),		
		wFxRateChip				NUMERIC(12,6) DEFAULT 1,
		wTelbSessionID			BIGINT,
		wIsEasyBet				VARCHAR(1)
    )

	-- Insert RollTran use
	CREATE TABLE #sRollTranDtl
	(
		wRowNum					BIGINT IDENTITY(1, 1) PRIMARY KEY,
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wTranNo					VARCHAR(14),
		wChipCode				VARCHAR(10),
		wCurrCode				VARCHAR(3),
		wSettleCurrCode			VARCHAR(3),
		wCardCode				NVARCHAR(5),		
		wRolling				NUMERIC(22,4) DEFAULT(0),
		wRoll_C					NUMERIC(22,4) DEFAULT(0),
		wRoll_S					NUMERIC(22,4) DEFAULT(0),
		wRoll_I					NUMERIC(22,4) DEFAULT(0),
		wRoll_CI				NUMERIC(22,4) DEFAULT(0),
		wRoll_MI				NUMERIC(22,4) DEFAULT(0),
		wRemark					NVARCHAR(100),
		wSetType				NVARCHAR(5),
		wPeriodCodeIn			VARCHAR(20),
		wAgentCodeIn			VARCHAR(14),
		wCName					NVARCHAR(30),
		wLineGrp				NVARCHAR(10),
		wCageCName				NVARCHAR(30),
		wXML					NVARCHAR(2000),
		wFxRate					NUMERIC(12,6),
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wRefNoBPlay				VARCHAR(20),
		wSortKey				INT DEFAULT(99),		
		wGuidDateTime			DATETIME2(7) NULL,
		wGuid					VARCHAR(30) DEFAULT(''),
		wFxRateChip				NUMERIC(12,6) DEFAULT(1),
		wTelbSessionID			VARCHAR(14) NULL,
		wSettleInstantRefNo		VARCHAR(20)  DEFAULT('')
	)

	CREATE TABLE #sTmpRollTranDtl
	(
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wTranNo					VARCHAR(14),
		wChipCode				VARCHAR(10),
		wCurrCode				VARCHAR(3),
		wSettleCurrCode			VARCHAR(3),
		wCardCode				NVARCHAR(5),
		wRolling				NUMERIC(22,4) DEFAULT(0),
		wRoll_C					NUMERIC(22,4) DEFAULT(0),
		wRoll_S					NUMERIC(22,4) DEFAULT(0),
		wRoll_I					NUMERIC(22,4) DEFAULT(0),
		wRoll_CI				NUMERIC(22,4) DEFAULT(0),
		wRoll_MI				NUMERIC(22,4) DEFAULT(0),
		wFxRate					NUMERIC(12,6),
		wShowType				VARCHAR(3),
		wPlayType				VARCHAR(10),
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wRefNoBPlay				VARCHAR(20),
		wYearMth				VARCHAR(6),
		wFxRateChip				NUMERIC(12,6) DEFAULT(1),
		wTelbSessionID			BIGINT,
		wIsEasyBet				CHAR(1),
		wIsUpLvlBX				CHAR(1)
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
		wSettleCurrCode			VARCHAR(3),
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
		wTelbSessionID			BIGINT,
		wIsEasyBet				CHAR(1),
		wIsUpLvlBX				CHAR(1) DEFAULT 'N'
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
		wSettleCurrCode			VARCHAR(3),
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
		wTelbSessionID			BIGINT,
		wIsEasyBet				VARCHAR(1),
		wCommission_Agent  		NUMERIC(18,4),
		wCommission_Other  		NUMERIC(18,4),
		wAgentCodeIn_Share		VARCHAR(14),
		wSettleDrink			NUMERIC(18,4),
		wAgentCodeIn_Drink		VARCHAR(14),
		wRollCount				INT	DEFAULT 1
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
		wCommRate				NUMERIC(18,6) DEFAULT 0,
		wSettleCommission		NUMERIC(18,4) DEFAULT 0
	)

	-- E城新Flow
	CREATE TABLE #sEasyBetV3Lst
	(
		RowID					BIGINT,
		wCompNo					INT,
		wRefNo					VARCHAR(20),
		wSessionID				BIGINT,
		wBPlayAgentCodeIn		VARCHAR(14),
		wCommRate				NUMERIC(18,6) DEFAULT 0,
		wSettleCommission		NUMERIC(18,4) DEFAULT 0
	);

	CREATE TABLE #sBPlaySettleList
	(
		RowID					BIGINT,
		wBPlayTranRID			BIGINT,
		wType					VARCHAR(10),
		wBPlayAgentCodeIn		VARCHAR(14),
		wCompCommRate			NUMERIC(9,6),
		wSettleCurrCode			VARCHAR(3),
		wSourceCurrCode			VARCHAR(3),
		wSettleCommission		NUMERIC(22,4),
		wRefNo					VARCHAR(20),
		wRollTranYearMth		VARCHAR(6),
		wSettleInstantTranNo	VARCHAR(20)
	)

	-- 好E投BE新Flow List
	CREATE TABLE #sEasyBetNewFlowLst(
		wCompNo				INT,
		wCageCodeIn			VARCHAR(14),
		wSessionID			BIGINT,
		wYearMth			VARCHAR(6),
		wAgentCodeIn		VARCHAR(14),
		wSettleCurrCode		VARCHAR(3),
		wCommRate			NUMERIC(9,6),
		wSettleCommission	NUMERIC(18,4)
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
	CREATE TABLE #sDeductPriorityList
	(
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
		wFxRate					NUMERIC(12,6) DEFAULT 0,
        wBFExp					NUMERIC(18,4) DEFAULT 0,
        wBFExpSettle			NUMERIC(18,4) DEFAULT 0,
        wBFExpShare				NUMERIC(18,4) DEFAULT 0,
        wBFExpNonShare			NUMERIC(18,4) DEFAULT 0,
	    wBFExpShareSettle		NUMERIC(18,4) DEFAULT 0,
        wBFExpNonShareSettle	NUMERIC(18,4) DEFAULT 0,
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
		wFxRate					NUMERIC(12,6) DEFAULT 0,
        wExpirePeriod			NVARCHAR(10),
        wBFDrinkShare			NUMERIC(18,4) DEFAULT 0,
        wBFDrinkNonShare		NUMERIC(18,4) DEFAULT 0,
        wBFDrinkShareSettle		NUMERIC(18,4) DEFAULT 0,
        wBFDrinkNonShareSettle	NUMERIC(18,4) DEFAULT 0,
        wBFDRinkShareToCash		NUMERIC(18,4) DEFAULT 0,
        wBFDRinkNonShareToCash	NUMERIC(18,4) DEFAULT 0 ,
        wDrinkGrp				NVARCHAR(10),
        wSettleRID				BIGINT,
		wAllowToUse				NVARCHAR(1),
		wDrinkCurr				NVARCHAR(10),
		wGlobalUse				SMALLINT,
		wPointFxRate			NUMERIC(12,6) DEFAULT 0,
		wDeductRatio			NUMERIC(18,4) DEFAULT 0,		--- 1.25 Ratio
		wBFDrinkShare_Org		NUMERIC(18,4) DEFAULT 0,
        wBFDrinkNonShare_Org	NUMERIC(18,4) DEFAULT 0,
		wSettleSeqNo			INT DEFAULT 0,
		wCurFxRate				NUMERIC(12,6) DEFAULT 0,
		wCurFxRateDivide		NUMERIC(12,6) DEFAULT 0 ,
		wCurFxRate_InHKD		NUMERIC(12,6) DEFAULT 0,
		wCurFxRateDivide_InHKD	NUMERIC(12,6) DEFAULT 0,
		wPointType				VARCHAR(20) DEFAULT(''),
		wPointTypeSeqNo			INT DEFAULT(99)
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
        wExpShare					NUMERIC(18,4) DEFAULT 0,
        wExpNonShare				NUMERIC(18,4) DEFAULT 0,
        wExpShareSettle				NUMERIC(18,4) DEFAULT 0,
        wExpNonShareSettle			NUMERIC(18,4) DEFAULT 0,
        wExpShareRemain				NUMERIC(18,4) DEFAULT 0,
        wExpNonShareRemain			NUMERIC(18,4) DEFAULT 0,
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
		wDeductPriority				INT DEFAULT 0,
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
		wNonShareSettleAmount	NUMERIC(18,4) DEFAULT(0),
		wPointType				VARCHAR(20)
    )

	-- 按金List
	CREATE TABLE #sExpDepositLst
	(
		RowID	BIGINT
	)

	CREATE TABLE #sDrinkCompareList
    (
		wAgentCodeIn			VARCHAR(14) PRIMARY KEY,
		wFreeExp				NUMERIC(18,4) DEFAULT 0,
		wBFDrink				NUMERIC(18,4) DEFAULT 0,
		wCurDrink				NUMERIC(18,4) DEFAULT 0,
		wCardExp				NUMERIC(18,4) DEFAULT 0,
		wDrinkConvert			NUMERIC(18,4) DEFAULT 0,
		wCardExpConvert			NUMERIC(18,4) DEFAULT 0,
		wConvertDiff			NUMERIC(18,4) DEFAULT 0,
		wIsCardExpRule			VARCHAR(1),
		wDrinkDeduct			NUMERIC(18,4) DEFAULT 0,
		wCardExpDeduct			NUMERIC(18,4) DEFAULT 0,
		wLocationGrp			VARCHAR(15),
		wCurrCode				VARCHAR(3)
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
    	wComm							NUMERIC(22,4) DEFAULT 0,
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
		wCommCurrToLocal_Org			NUMERIC(22,4) DEFAULT 0,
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
    	wCommOrg					NUMERIC(22,4) DEFAULT 0,
    	wDrinkShareOrg				NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShareOrg			NUMERIC(18,4) DEFAULT 0,
    	wComm						NUMERIC(22,4) DEFAULT 0,
    	wDrinkShare					NUMERIC(18,4) DEFAULT 0,
    	wDrinkNonShare				NUMERIC(18,4) DEFAULT 0,
    	wDrinkGrp					INT,
		wSettleCurrCode				VARCHAR(3) DEFAULT '',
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

	CREATE TABLE #sCommListDtlSum
	(
		wRID					INT	IDENTITY(1,1) NOT NULL,
		wAgentCodeIn			VARCHAR(14),
		wTranType				VARCHAR(3),
		wSettleCompNo			INT,
		wSettleCageCodeIn		VARCHAR(14),
		wRollType				VARCHAR(5),
		wPlayType				VARCHAR(10),
		wChipCode				VARCHAR(10),
		wCurrCode				VARCHAR(3),
		wCardCode				NVARCHAR(5),		-- 因有中文字 e.g. '組' 才用NVARCHAR
		wShowType				VARCHAR(3),
		wRolling				NUMERIC(18, 4) DEFAULT 0,
		wComm					NUMERIC(22, 4) DEFAULT 0,
		wCommCutOff				NUMERIC(22, 4) DEFAULT 0,
		wCommDiff				NUMERIC(18, 4) DEFAULT 0,
		wExpDeduct				NUMERIC(18, 4) DEFAULT 0,
		wBFExpDeduct			NUMERIC(18, 4) DEFAULT 0,
		wReferRID				BIGINT,
		wIsMthInterestRoll		CHAR(1),
		wIsLocalCapital			CHAR(1),
		wFxRateRoll				NUMERIC(12,6),
		wRefNoBPlay				VARCHAR(20),
		wCommOrg				NUMERIC(22, 4) DEFAULT 0,
		wGuid					VARCHAR(30) DEFAULT(''),
		wCommDtlOrg				NUMERIC(22, 4) DEFAULT 0,
		wCommRate				NUMERIC(12, 6) DEFAULT 0,
		wDrinkRate				NUMERIC(12, 6) DEFAULT 0,
		wFxRateChip				NUMERIC(12, 6) DEFAULT 1,
		wTelbSessionID			VARCHAR(14),
		wSettleCurrCode			VARCHAR(3),
		wSettleFxRate			NUMERIC(12,6)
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
    	wCI_Roll						NUMERIC(22,4) DEFAULT 0,
		wCI_CommRate					NUMERIC(18,6) DEFAULT 0,
    	wCI_DrinkRate					NUMERIC(18,6) DEFAULT 0,    	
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
		wCommission						NUMERIC(22,4) DEFAULT 0,
		wCommissionCutoff				NUMERIC(22,4) DEFAULT 0,
		wGlobalPoint_InHKD				NUMERIC(18,4) DEFAULT 0,
		wGlobalPoint_InForeignCurr		NUMERIC(18,4) DEFAULT 0,
		wGlobalPointFxRateToLocal		NUMERIC(12,6) DEFAULT 0,
		wSettleCurrCode					VARCHAR(3) DEFAULT '',
		wFxRateCurrToHKD				NUMERIC(12,6),
		wFxRateDivideCurrToHKD			NUMERIC(12,6),
		wCommissionHKD					NUMERIC(22,4) DEFAULT 0,
		wCommissionCutoffHKD			NUMERIC(22,4) DEFAULT 0,
		wTranType						VARCHAR(3), --H: header, --D: Detail,
		wPlayType						VARCHAR(10),
		wCommission_Org					NUMERIC(22,4) DEFAULT 0,
		wIsMthInterestRoll				CHAR(1),
		wIsLocalCapital					CHAR(1),
		wFxRateRoll						NUMERIC(12,6),
		wRefNoBPlay						VARCHAR(20) NULL,
		wFxRateChip						NUMERIC(12,6) DEFAULT(1),
		wTelbSessionID					VARCHAR(14) NULL,
		wShowType						VARCHAR(10),
		wExpirePeriod					VARCHAR(6),
		wPointType						VARCHAR(20)
		UNIQUE CLUSTERED (wAgentCodeIn, wCompNo, wRowId)
    )

	CREATE TABLE #sPointExpenseList
	(
		wAgentCodeIn				VARCHAR(14),
		wRpt_ItemCode				VARCHAR(20) DEFAULT(''),
		wRpt_Macau_Share_HKD		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_Share_CNY		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_HKD	NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_CNY	NUMERIC(18,4) DEFAULT 0,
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
		wRpt_Viet_CNY				NUMERIC(18,4) DEFAULT 0,
		--2023-06-26 Osborn add VND,USD
		wRpt_Viet_VND				NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_USD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_HKD				NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_CNY				NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_USD				NUMERIC(18,4) DEFAULT 0
	)

	CREATE TABLE #sChipTran
	(
		RowID					INT IDENTITY(1,1) PRIMARY KEY,
		wCompNo					INT NOT NULL,
		wCageCodeIn				VARCHAR(14) NOT NULL,
		wDate					DATE NOT NULL,
		wCurDateTime			DATETIME2(7) NOT NULL,
		wShift					CHAR(1) NOT NULL,
		wOrgDate				DATETIME2(7) NOT NULL,
		wCounter				VARCHAR(2) NOT NULL,
		wTranType				VARCHAR(2) NOT NULL,
        wAgentCodeIn			VARCHAR(14) NOT NULL,
		wDepositor				NVARCHAR(50) NOT NULL,
		wRefNo					VARCHAR(15) NULL,
		wChipCode				VARCHAR(10) NOT NULL,
		wCurrCode				VARCHAR(3) NOT NULL,
		wFxRate					NUMERIC(12, 6) NULL,
		wCashChip				NUMERIC(18,4) NOT NULL,
		wNNChip					NUMERIC(18,4) NULL,
		wCashChip_ToNew			NUMERIC(18,4) NULL,
		wNNChip_ToNew			NUMERIC(18,4) NULL,
        wStoreType				VARCHAR(10) NULL,
		wType					CHAR(1) NULL,
		wRemark					NVARCHAR(1500) NULL,
		wStatus					CHAR(1) NULL,
		wLastSettleDate			DATE NULL,
		wTotSetAmt_Cash			NUMERIC(18,4) NULL,
		wTotSetAmt_NN			NUMERIC(18,4) NULL,
		wPeriodCodeIn			VARCHAR(14) NULL,
        wPrtPage				INT NULL,
		wPrtRow					INT NULL,
		wLinkRefNo				VARCHAR(15) NULL,
		wGuid					VARCHAR(30) NULL,
		wUpdBy					BIGINT NULL,
		wUpdDt					DATETIME2(7) NULL,
		wGrpTotAmt_Cash			NUMERIC(18,4) NULL,
		wIsInternal				CHAR(1) NOT NULL,
		wIsInterest				CHAR(1) NOT NULL,
        wInterestYearMth		VARCHAR(6) NULL,
		wAuthBy					BIGINT NULL,
		wIOURefNo				VARCHAR(15) NULL,
		wGuidType				VARCHAR(15) NULL,
		wCustomerRid			BIGINT NULL,
		wSettleInstantTranNo	VARCHAR(20) NULL,
		wKey					VARCHAR(2) NOT NULL,
		wKeyRefNo				VARCHAR(200) DEFAULT(''),
		wToRemark				NVARCHAR(1500) NULL,
		wShowTypeGrp			VARCHAR(10) DEFAULT('')
	)

	CREATE TABLE #sChipTranFromTo
	(
		wGuid					VARCHAR(30) DEFAULT(''),
		wGuidDateTime			DATETIME2(7) NULL,
		wKey					VARCHAR(2),
		wSettleInstantTranNo	VARCHAR(20),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wDepositor				NVARCHAR(50),
		wAmount					NUMERIC(18,4),
		wAgentCodeIn			VARCHAR(14),
		wRemark					NVARCHAR(1500),
		wCustomerRid			BIGINT,
		wToCompNo				INT,
		wToCageCodeIn			VARCHAR(14),
		wToCurrCode				VARCHAR(3),
		wToDepositor			NVARCHAR(50),
		wToAmount				NUMERIC(18,4),
		wToAgentCodeIn			VARCHAR(14),
		wToRemark				NVARCHAR(1500),
		wToCustomerRID			BIGINT,
		wGrpKey					VARCHAR(2)
	)

	CREATE TABLE #sChipTranFromToGrp
	(
		RID						INT IDENTITY(1,1) PRIMARY KEY,
		wTransferTranType		VARCHAR(10),
		wGuid					VARCHAR(30) DEFAULT(''),
		wGuidDateTime			DATETIME2(7) NULL,
		wKey					VARCHAR(2),
		wSettleInstantTranNo	VARCHAR(20),
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wDepositor				NVARCHAR(50),
		wAmount					NUMERIC(18,4),
		wAgentCodeIn			VARCHAR(14),
		wRemark					NVARCHAR(1500),
		wCustomerRid			BIGINT
	)

	CREATE TABLE #sSettleTranInstant
	(
		RowID						BIGINT, 
		wCompNo						INT, 
		wCageCodeIn					VARCHAR(14), 
		wSettleTranNo				VARCHAR(20), 
		wYearMth					VARCHAR(6), 
		wDate						DATE, 
		wCurDateTime				DATETIME2(7), 
		wShift						CHAR(1), 
		wSettleType					VARCHAR(2), 
		wAgentCodeIn				VARCHAR(14), 
		wCurrCode					VARCHAR(3), 
		wC_Roll						NUMERIC(18, 4), 
		wC_Comm						NUMERIC(18, 4), 
		wC_Drink					NUMERIC(18, 4), 
		wS_Roll						NUMERIC(18, 4), 
		wS_Comm						NUMERIC(18, 4), 
		wS_Drink					NUMERIC(18, 4), 
		wI_Roll						NUMERIC(18, 4), 
		wI_Comm						NUMERIC(18, 4), 
		wI_Drink					NUMERIC(18, 4), 
		wCI_Roll					NUMERIC(18, 4), 
		wCI_Comm					NUMERIC(18, 4), 
		wCI_Drink					NUMERIC(18, 4), 
		wBFDrink					NUMERIC(18, 4), 
		wBFDrinkDeduct				NUMERIC(18, 4), 
		wBFExp						NUMERIC(18, 4), 
		wBFExpDeduct				NUMERIC(18, 4), 
		wPenalty					NUMERIC(18, 4), 
		wPenaltyDeduct				NUMERIC(18, 4), 
		wCurTotComm					NUMERIC(18, 4), 
		wCurTotDrink				NUMERIC(18, 4), 
		wCurTotExp					NUMERIC(18, 4), 
		wCurTotExp_Card				NUMERIC(18, 4), 
		wDrinkToNextMonth			NUMERIC(18, 4), 
		wDrinkToCash				NUMERIC(18, 4), 
		wDrinkRemain				NUMERIC(18, 4), 
		wExpRemain					NUMERIC(18, 4), 
		wCommission					NUMERIC(22, 4), 
		wCommissionCutoff			NUMERIC(22, 4), 
		wSettleCurrCode				VARCHAR(3), 
		wSettleFxRate				NUMERIC(18, 4), 
		wSettleCommissionCutoff		NUMERIC(18, 4), 
		wStatus						CHAR(1), 
		wPaidCompNo					INT, 
		wPaidDate					DATE, 
		wPaidShift					VARCHAR(50), 
		wPaidBy						BIGINT, 
		wPaidDt						DATETIME2, 
		wUpdBy						BIGINT, 
		wUpdDt						DATETIME2, 
		wSettleLineGrp				NVARCHAR(10), 
		wCurTotDrinkRemain			NUMERIC, 
		wToAgentCodeIn				VARCHAR(14), 
		wRemark						NVARCHAR(100), 
		wRefSettleTranNo			VARCHAR(50), 
		wToExpCardCodeIn			VARCHAR(14), 
		wType						VARCHAR(50), 
		wVoidCompNo					INT, 
		wVoidDate					DATE, 
		wVoidDateTime				DATETIME2(7), 
		wVoidUpdBy					BIGINT, 
		wVoidUpdDt					DATETIME2(7), 
		wVoidShift					CHAR(10), 
		wReferRID					BIGINT, 
		wDeductExpOpt				INT, 
		wToExpCard1CodeIn			VARCHAR(14), 
		wToExpCard2CodeIn			VARCHAR(14), 
		wToBFExpCardCodeIn			VARCHAR(14), 
		wToDiffCardCodeIn			VARCHAR(14), 
		wRefChipMoveTranNo			VARCHAR(20), 
		wFxRate						NUMERIC, 
		wPaidAtMacau				CHAR(1), 
		wLocationGrp				VARCHAR(15), 
		wGlobalPointFxRateToLocal	NUMERIC(18, 4), 
		wGlobalPoint_InHKD			NUMERIC(18, 4), 
		wGlobalPoint_InForeignCurr	NUMERIC(18, 4), 
		wCommissionHKD				NUMERIC(22, 4), 
		wCommissionCutoffHKD		NUMERIC(22, 4), 
		wCustomerRid				BIGINT, 
		wRemarkCancel				NVARCHAR(100), 
		wEliteMember				VARCHAR(15), 
		wToBPlayAgentCodeIn			VARCHAR(14), 
		wBPlayChipTranRid			BIGINT, 
		wBPlaySettleRidLst			VARCHAR(2000), 
		wMI_Roll					NUMERIC(18, 4), 
		wMI_Drink					NUMERIC(18, 4), 
		wMI_Comm					NUMERIC(18, 4), 		
		wAuthBy						BIGINT, 
		wVoidAuthBy					BIGINT, 
		wUpLvlAgentCodeIn			VARCHAR(14), 
		wToEasyBetAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sSettleTranInstantDtl
	(
		RowID						BIGINT, 
		wCompNo						INT, 
		wCageCodeIn					VARCHAR(14), 
		wSettleTranNo				VARCHAR(25), 
		wYearMth					VARCHAR(6), 
		wDate						DATE, 
		wCurDateTime				DATETIME2(7), 
		wShift						CHAR(10), 
		wSettleType					VARCHAR(2), 
		wSettleCompNo				INT, 
		wAgentCodeIn				VARCHAR(14), 
		wDnAgentCodeIn				VARCHAR(14), 
		wCurrCode					VARCHAR(3), 
		wC_Roll						NUMERIC(18, 4), 
		wC_CommRate					NUMERIC(18, 4), 
		wC_DrinkRate				NUMERIC(18, 4), 
		wC_Comm						NUMERIC(18, 4), 
		wC_Drink					NUMERIC(18, 4), 
		wS_Roll						NUMERIC(18, 4), 
		wS_CommRate					NUMERIC(18, 4), 
		wS_DrinkRate				NUMERIC(18, 4), 
		wS_Comm						NUMERIC(18, 4), 
		wS_Drink					NUMERIC(18, 4), 
		wI_Roll						NUMERIC(18, 4), 
		wI_CommRate					NUMERIC(18, 4), 
		wI_DrinkRate				NUMERIC(18, 4), 
		wI_Comm						NUMERIC(18, 4), 
		wI_Drink					NUMERIC(18, 4), 
		wCI_CommRate				NUMERIC(18, 4), 
		wCI_DrinkRate				NUMERIC(18, 4), 
		wCI_Roll					NUMERIC(18, 4), 
		wCI_Comm					NUMERIC(18, 4), 
		wCI_Drink					NUMERIC(18, 4), 
		wBFDrink					NUMERIC(18, 4), 
		wBFDrinkDeduct				NUMERIC(18, 4), 
		wBFExp						NUMERIC(18, 4), 
		wBFExpDeduct				NUMERIC(18, 4), 
		wPenalty					NUMERIC(18, 4), 
		wPenaltyDeduct				NUMERIC(18, 4), 
		wCurTotComm					NUMERIC(18, 4), 
		wCurTotDrink				NUMERIC(18, 4), 
		wCurTotExp					NUMERIC(18, 4), 
		wDrinkToNextMonth			NUMERIC(18, 4), 
		wDrinkToCash				NUMERIC(18, 4), 
		wDrinkRemain				NUMERIC(18, 4), 
		wExpRemain					NUMERIC(18, 4), 
		wCommission					NUMERIC(22, 4), 
		wCommissionCutoff			NUMERIC(22, 4), 
		wTranType					VARCHAR(3), 
		wStatus						CHAR(1), 
		wUpdBy						BIGINT, 
		wUpdDt						DATETIME2(7), 
		wCurTotExp_Card				NUMERIC, 
		wDrinkGrp					INT, 
		wSettleLevel				INT, 
		wSettleLineGrp				NVARCHAR(10), 
		wBonusType					VARCHAR(10), 
		wCondition					VARCHAR(5), 
		wCurTotDrinkRemain			NUMERIC(18, 4), 
		wRefRowID					BIGINT, 
		wFxRate						NUMERIC(18, 4), 
		wLocationGrp				VARCHAR(15), 
		wGlobalPointFxRateToLocal	NUMERIC(18, 4), 
		wGlobalPoint_InHKD			NUMERIC(18, 4), 
		wGlobalPoint_InForeignCurr	NUMERIC(18, 4), 
		wTableType					VARCHAR(10), 
		wCurrCodeLocal				VARCHAR(3), 
		wFxRateCurrToLocal			NUMERIC(18, 4), 
		wFxRateDivideCurrToLocal	NUMERIC(18, 4), 
		wFxRateCurrToHKD			NUMERIC(18, 4), 
		wFxRateDivideCurrToHKD		NUMERIC(18, 4), 
		wCommissionHKD				NUMERIC(18, 4), 
		wCommissionCutoffHKD		NUMERIC(18, 4), 
		wCardCode					NVARCHAR(5), 
		wPlayType					VARCHAR(10), 
		wIsMthInterestRoll			CHAR(1), 
		wIsLocalCapital				CHAR(1), 
		wRefNoBPlay					VARCHAR(200), 
		wMI_Roll					NUMERIC(18, 4), 
		wMI_DrinkRate				NUMERIC(18, 4), 
		wMI_Drink					NUMERIC(18, 4), 
		wMI_CommRate				NUMERIC(18, 4), 
		wMI_Comm					NUMERIC(18, 4), 
		wTelbSessionID				BIGINT, 
		wFxRateChip					NUMERIC(18, 4)
	)

	CREATE TABLE #sSettleTranInstantDtlSum
	(
		RowID						BIGINT, 
		wSettleTranNo				VARCHAR(20), 
		wAgentCodeIn				VARCHAR(14), 
		wTranType					VARCHAR(3), 
		wSettleCompNo				INT, 
		wRollType					VARCHAR(10), 
		wTableType					VARCHAR(10), 
		wPlayType					VARCHAR(10), 
		wChipCode					VARCHAR(10), 
		wCurrCode					VARCHAR(3), 
		wCardCode					NVARCHAR(5), 
		wShowType					VARCHAR(10), 
		wRolling					NUMERIC(18, 4) DEFAULT 0, 
		wComm						NUMERIC(18, 4) DEFAULT 0, 
		wCommCutOff					NUMERIC(18, 4) DEFAULT 0, 
		wCommDiff					NUMERIC(18, 4) DEFAULT 0, 
		wExpDeduct					NUMERIC(18, 4) DEFAULT 0, 
		wBFExpDeduct				NUMERIC(18, 4) DEFAULT 0, 
		wReferRID					BIGINT, 
		wType						NVARCHAR(10), 
		wIsMthInterestRoll			CHAR(1), 
		wIsLocalCapital				CHAR(1), 
		wFxRate						NUMERIC(12, 6) DEFAULT 0, 
		wRefNoBPlay					VARCHAR(20), 
		wGuid						VARCHAR(30) DEFAULT '', 
		wItemCode					VARCHAR(20), 
		wRpt_Macau_Share_HKD		NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Macau_Share_CNY		NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Macau_WynnShare_HKD	NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_CNY	NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_HKD		NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Macau_NonShare_CNY		NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Philip_HKD				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Philip_CNY				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Philip_PHP				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Aust_AUD				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Aust_HKD				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Aust_CNY				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Korea_KRW				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Korea_CNY				NUMERIC(18, 4) DEFAULT 0,
		wRpt_Camb_HKD				NUMERIC(18, 4) DEFAULT 0,
		wRpt_Camb_CNY				NUMERIC(18, 4) DEFAULT 0,
		wRpt_Camb_USD				NUMERIC(18, 4) DEFAULT 0,
		wPt_LocationGrp				VARCHAR(15) DEFAULT '', 
		wPt_CurrCode				VARCHAR(3) DEFAULT '', 
		wPt_ShareAmount				NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareAmount			NUMERIC(18, 4) DEFAULT 0, 
		wPt_SettleLocationGrp		VARCHAR(15) DEFAULT '', 
		wPt_FxRateDaily				NUMERIC(12, 6) DEFAULT 0, 
		wPt_DeductRatio				NUMERIC(12, 6) DEFAULT 0, 
		wPt_SettleCurrCode			VARCHAR(3) DEFAULT '', 
		wPt_ShareSettleAmount		NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareSettleAmount	NUMERIC(18, 4) DEFAULT 0, 
		wPt_IsWynnShare				CHAR(1) DEFAULT 'N',
		wCC_ToAgentCodeIn			VARCHAR(14) DEFAULT '', 
		wCC_ToSettleCompNo			INT DEFAULT 0, 
		wCC_ToCurrCode				VARCHAR(3) DEFAULT '', 
		wCC_ToAmount				NUMERIC(18, 4) DEFAULT 0, 
		wCommOrg					NUMERIC(18, 4) DEFAULT 0, 
		wCommRate					NUMERIC(12, 6) DEFAULT 0, 
		wDrinkRate					NUMERIC(12, 6) DEFAULT 0, 
		wRpt_Viet_HKD				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Viet_CNY				NUMERIC(18, 4) DEFAULT 0, 
		--2023-06-26 Osborn add VND,USD
		wRpt_Viet_VND				NUMERIC(18, 4) DEFAULT 0, 
		wRpt_Viet_USD				NUMERIC(18, 4) DEFAULT 0, 
		wTelbSessionID				BIGINT, 
		wFxRateChip					NUMERIC(12, 6) DEFAULT 0, 
		wSettleCageCodeIn			VARCHAR(14) DEFAULT '', 
		wCC_ToSettleCageCodeIn		VARCHAR(14) DEFAULT '', 
		wRpt_Philip_TWD				NUMERIC(18, 4) DEFAULT 0, 
		wDrink						NUMERIC(18, 4) DEFAULT 0, 
		wDrinkCutOff				NUMERIC(18, 4) DEFAULT 0, 
		wDrinkDiff					NUMERIC(18, 4) DEFAULT 0
	)

	CREATE TABLE #sInstantResult
	(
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
		wCommissionHKD					NUMERIC(22,4),
		wCommissionCutoffHKD			NUMERIC(22,4),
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
		wRpt_Macau_Share_HKD			NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_Share_CNY			NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_HKD		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_WynnShare_CNY		NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_HKD			NUMERIC(18,4) DEFAULT 0,
		wRpt_Macau_NonShare_CNY			NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_CNY					NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_PHP					NUMERIC(18,4) DEFAULT 0,
		wRpt_Philip_TWD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_AUD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Aust_CNY					NUMERIC(18,4) DEFAULT 0,
		wRpt_Korea_KRW					NUMERIC(18,4) DEFAULT 0,
		wRpt_Korea_CNY					NUMERIC(18,4) DEFAULT 0,		
		wRpt_Viet_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_CNY					NUMERIC(18,4) DEFAULT 0,
		--2023-06-26 Osborn add VND,USD
		wRpt_Viet_VND					NUMERIC(18,4) DEFAULT 0,
		wRpt_Viet_USD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_HKD					NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_CNY					NUMERIC(18,4) DEFAULT 0,
		wRpt_Camb_USD					NUMERIC(18,4) DEFAULT 0,
		wCurrRateLst_Display			VARCHAR(1000),
		wHavePoint						VARCHAR(1)  DEFAULT 'N',
		wPt_LocationGrp					VARCHAR(15) DEFAULT '', 
		wPt_CurrCode					VARCHAR(3) DEFAULT '', 
		wPt_ShareAmount					NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareAmount				NUMERIC(18, 4) DEFAULT 0, 
		wPt_SettleLocationGrp			VARCHAR(15) DEFAULT '', 
		wPt_FxRateDaily					NUMERIC(12, 6) DEFAULT 0, 
		wPt_DeductRatio					NUMERIC(12, 6) DEFAULT 0, 
		wPt_SettleCurrCode				VARCHAR(3) DEFAULT '', 
		wPt_ShareSettleAmount			NUMERIC(18, 4) DEFAULT 0, 
		wPt_NonShareSettleAmount		NUMERIC(18, 4) DEFAULT 0,
		wPt_IsWynnShare					CHAR(1) DEFAULT 'N'
	)

	CREATE TABLE #sCardSet(
		RowID						BIGINT, 
		wCompNo						INT, 
		wCageCodeIn					VARCHAR(14), 
		wType						VARCHAR(20), 
		wLevel						INT, 
		wInstantCodeIn				VARCHAR(14), 
		wInstantAgentCode_Display	NVARCHAR(30),
		wInstantAgentName			NVARCHAR(30),
		wDesc						NVARCHAR(300), 
		wLineGrp					NVARCHAR(10), 
		wLvlAgentCodeIn				VARCHAR(14), 
		wCustomerRID				BIGINT, 
		wValue						VARCHAR(20),
		wStatus						VARCHAR(1), 
		wUpdBy						BIGINT,
		wUpdDt						DATETIME2
	)

	CREATE TABLE #sExpTranInsertList (
		RowID					BIGINT,
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wTranNo					VARCHAR(14),
		wDate					DATE,
		wCurDateTime			DATETIME2(7),
		wShift					CHAR(1),
		wAgentCodeIn			VARCHAR(14),
		wCardCodeIn				VARCHAR(14),
		wCurrCode				VARCHAR(3),
		wPrice					NUMERIC(18,4),
		wAmount					NUMERIC(18,4),
		wRemark					NVARCHAR(500),
		wPeriodCodeIn			VARCHAR(14),
		wExpType				VARCHAR(2), 
		wExpGroup				VARCHAR(10), 
		wDeductType				VARCHAR(2),
		wSettleInstantTranNo	VARCHAR(20),
		wIsAdj					CHAR(1), 
		wRequestAgentCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sInstant_BX_List (
		wRefNo					VARCHAR(20),
		InstantCardCodeIn		VARCHAR(14)
	)

	CREATE TABLE #sShiftList (
		wCompNo					INT,
		wCageCodeIn				VARCHAR(14),
		wDate					DATE
	)

	CREATE TABLE #sTmpCloseRollList (
		RollTranRID				BIGINT
	)

	DECLARE @sCompCardCodeLst TABLE (
		wSeqNo			INT,
		wAgentCodeIn	VARCHAR(14),
		wCompNo			INT,
		wChipCode		VARCHAR(10),
		wCurrCode		VARCHAR(3),
		wShowType		VARCHAR(10),
		wCardCode		NVARCHAR(10)
	)

	CREATE TABLE #tmpCardCodeLst (
		RowID INT IDENTITY,
		wCardCode NVARCHAR(10),
		wIsNewCode char(1)		
	)

	CREATE TABLE #sInstantTelebetList (
		AdmissionID			BIGINT
	)
	
	DECLARE
		@sLogXML						XML,
		@sLock_XMLStr					XML,
		@sLock_ErrCode					INT,
		@sLock_ErrMsg					NVARCHAR(2000),
		@sLogProcessKey					NVARCHAR(128),
		@sBeginTranCount				INT,
		@sTestMode						VARCHAR(1) = 'N',
		@sRtnStatus						NVARCHAR(MAX) = '',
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
		@sSettleSeqNo					VARCHAR(6),
		@sIsDeductExpByComm				VARCHAR(1),
		@sCheckAmt						NUMERIC(18,4),
		@sCurrRateLst					VARCHAR(1000),
		@sCommByCurrLst					VARCHAR(1000),
		@sMaxComm_CompNo				INT,
		@sMaxComm_CageCodeIn			VARCHAR(14),
		@sCommission_Neg				NUMERIC(18,4),
		@sFirstCompNo_Share				INT,
		@sFirstCompNo_NonShare			INT,
		@sProcessType					NVARCHAR(100),
		@sRecCount						INT,
		@sStartRID						BIGINT,
		@sRID							BIGINT,
		@sSettleDate					DATETIME2(7),
		@sXMLStr						XML,
		@sTransferCtrRtnCode			INT,
		@sTransferCtrErrMessage			NVARCHAR(2000),
		@curCompNo						INT,
		@curAgentCodeIn					VARCHAR(14),
		@curShowType					VARCHAR(10),
		@curCurCode						VARCHAR(3),
		@curCardType					VARCHAR(20),
		@sCount							INT,
		@sShift							VARCHAR(1),
		@sChipTranDefaultRemark			NVARCHAR(100) = N'佣金存入',
		@sAgentCodeIn_JK840				VARCHAR(14),
		@sAgentCodeIn_JK844				VARCHAR(14),
		@sAgentCodeIn_AA844				VARCHAR(14);
		
	DECLARE @sStoreType VARCHAR(10) = 'WIN_C'
	
	SET @sLogProcessKey = CAST(newid() AS NVARCHAR(128));
	SET @sBeginTranCount = @@TRANCOUNT;
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @pLocationGrp)
	SET @sCompNoMain = (CASE WHEN @pCompNo !=0 THEN @pCompNo ELSE @sDefaultMainCompNo END);
	SET @sCageCodeInMain = (SELECT MIN(mc.wCageCodeIn) FROM dbo.mCage mc WHERE mc.wCompNo = @sCompNoMain);
	SET @sCompCName = (SELECT wCName FROM dbo.mCompany WHERE wCompNo = @sCompNoMain);
	SET @sCompCurrCode = (SELECT wCurrCode FROM dbo.mCompany WHERE wCompNo = @sCompNoMain);
	SET @sRollXMLDateTime = dbo.fnUTC8Now();
	SET @sIsOversea = dbo.fnIsOverseaLocation(NULL, @pLocationGrp);	-- IF oversea, Rolling AND expense need NOT filter the yearMth
	SET @sRecCount = 0;
	SET @sSettleDate = dbo.fnUTC8Now();
	SELECT @sShift = ecs.wShift FROM dbo.eCompShift ecs WHERE ecs.wComplete = 0 AND ecs.wCompNo = @sCompNoMain AND ecs.wCageCodeIn = @sCageCodeInMain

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

	IF(
		SELECT COUNT(1) FROM dbo.mAgentIdentity mai
		WHERE mai.wType IN (
			'CF_NON_STANDARD','CF_INACTIVE'
		)
		AND mai.wValue = 'Y'
		AND mai.wAgentCodeIn = @pAgentCodeIn 
	) > 0
	BEGIN
		SET @sStoreType = 'WIN_C'
	END
	ELSE 
	BEGIN
		SET @sStoreType = 'WIN_C_N'
	END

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

	-- #2 Lock Process & Insert Log Data
	IF @pCreateRec = 'Y' BEGIN
		IF (SELECT COUNT(*) FROM dbo.eSettleInstant_Lock esil WITH (NOLOCK)	WHERE wAgentCodeIn = @pAgentCodeIn) > 0
		BEGIN		
			UPDATE esil SET esil.wGuid = @pGUID, esil.wLstUpdDt = dbo.fnUTC8Now()
			FROM dbo.eSettleInstant_Lock esil
			WHERE esil.wAgentCodeIn = @pAgentCodeIn
		END
		ELSE
		BEGIN
			INSERT INTO dbo.eSettleInstant_Lock
			(
				wAgentCodeIn, wGuid, wLstUpdDt
			)
			VALUES
			(   
				@pAgentCodeIn,
				@pGUID,           -- wGuid - varchar(30)
				dbo.fnUTC8Now() -- wLstUpdDt - datetime2(7)
			)
		END
	END

	SELECT @sLogXML = (
		SELECT 
			@pCompNo AS wCompNo,
			@pCageCodeIn AS wCageCodeIn,
			'SetSettleInstantV3' AS wPage,
			CONVERT(DATE, @pDate) AS wDate,
			dbo.fnUTC8Now() AS wCurDateTime,
			CONVERT(VARCHAR(1), @sShift) AS wShift,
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
			ISNULL(@pRemark, '') AS wRemark,
			@pCounter AS wCounter,
			ISNULL(CAST(@pCurrLst AS NVARCHAR(MAX)), '') AS wCurrLst,
			ISNULL(CAST(@pCommLst AS NVARCHAR(MAX)), '') AS wCommLst,
			'' AS wTransferCentreDataSet,
			@pGUID AS wGuid	
	FOR XML RAW('Record'), ROOT('DataSet'));
	 
	IF (@sTestMode = 'N') BEGIN
		EXEC spa.SetSettleInstantLog @pXML = @sLogXML, @pActionType = 'I', @pMainCompNo = 10, @pNonceToken = NULL, @pErrCode = 0, @pErrMsg = N''
	END

	-- #3 Convert XML to tmp table
	IF (@pCurrLst IS NOT NULL) BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCurrtLst OUTPUT, @pCurrLst

		Insert INTO #sCurrList	( wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr )		
		SELECT	*
		FROM OPENXML (@sDocHandleCurrtLst,'CurrList/Curr', 2)
		WITH (
			wCurr VARCHAR(3), wFxRate NUMERIC(12,6), wFxRateDivide NUMERIC(12,6), wFxRateDaily NUMERIC(12,6), wFxRateDivideDaily NUMERIC(12,6), wToCurr VARCHAR(3)
		)
		EXEC sp_xml_removedocument @sDocHandleCurrtLst
	END

	;WITH cteCurrLst AS (
		SELECT wCurr FROM #sCurrList
		GROUP BY wCurr
	)
	INSERT INTO #sCurrList ( wCurr, wFxRate, wFxRateDivide, wFxRateDaily, wFxRateDivideDaily, wToCurr )		
	SELECT c.wCurr, 1, 1, 1, 1, c.wCurr
	FROM cteCurrLst c
	WHERE NOT EXISTS (SELECT * FROM #sCurrList WHERE wCurr = c.wCurr AND wToCurr = c.wCurr)

	IF (@sTestMode = 'Y')
		SELECT '#sCurrList', * FROM #sCurrList scl

	IF (SELECT COUNT(*) FROM #sCurrList scl) = 0 BEGIN
		SET @sRtnStatus ='Missing Currency'
	END 


	IF (@pCommLst IS NOT NULL) AND CAST(@pCommLst AS VARCHAR(MAX))<>'' BEGIN
		EXEC sp_xml_preparedocument @sDocHandleCommLst OUTPUT, @pCommLst

		Insert INTO #sSettleCommLst
				( wCompNo, wPlayType, wChipCode, wCurrCode, wSettleCurrCode, wShowType, wCommRate_C, wCommRate_S, wCommRate_I, wCommRate_CI,
					wCommRate_MI, wDrinkRate_C, wDrinkRate_S, wDrinkRate_I, wDrinkRate_CI, wDrinkRate_MI, wRefNo )			
		SELECT	wCompNo, wPlayType, wChipCode, wCurrCode, wSettleCurrCode, wShowType, ISNULL(wCommRate_C / 10000, 0), ISNULL(wCommRate_S / 10000, 0), ISNULL(wCommRate_I / 10000, 0), ISNULL(wCommRate_CI / 10000, 0),
				ISNULL(wCommRate_MI / 10000, 0), ISNULL(wDrinkRate_C / 10000, 0), ISNULL(wDrinkRate_S / 10000, 0), ISNULL(wDrinkRate_I / 10000, 0), ISNULL(wDrinkRate_CI / 10000, 0), ISNULL(wDrinkRate_MI / 10000, 0),
				wRefNo
			FROM OPENXML (@sDocHandleCommLst, 'CommSetLst/CommSet', 2)
			WITH (
					wCompNo INT, wPlayType VARCHAR(10), wChipCode VARCHAR(10), wCurrCode VARCHAR(3), wSettleCurrCode VARCHAR(3), wShowType VARCHAR(10), 
					wCommRate_C NUMERIC(12,6), wCommRate_S NUMERIC(12,6), wCommRate_I NUMERIC(12,6), wCommRate_CI NUMERIC(12,6), wCommRate_MI NUMERIC(12,6), 
					wDrinkRate_C NUMERIC(12,6), wDrinkRate_S NUMERIC(12,6), wDrinkRate_I NUMERIC(12,6), wDrinkRate_CI NUMERIC(12,6), wDrinkRate_MI NUMERIC(12,6),
					wRefNo VARCHAR(15)
			)
		EXEC sp_xml_removedocument @sDocHandleCommLst

		-- UPDATE showType A to ''
		UPDATE #sSettleCommLst
		SET wShowType = ''
		WHERE wShowType = 'A'

		-- UPDATE showType A to ''
		UPDATE #sSettleCommLst
		SET wShowType = 'BE'
		WHERE wShowType = 'BEX'

		-- UPDATE wDrinkGrp, wSortSeq
		UPDATE scl
		SET scl.wDrinkGrp = mc.wDrinkGrp, scl.wSortSeq = mc.wSortSeq
		FROM #sSettleCommLst scl
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = scl.wCompNo
		
	END

	IF (@sTestMode = 'Y')
		SELECT '#sSettleCommLst', * FROM #sSettleCommLst scl


	-- Get Setting
	DECLARE 
		@sInstCardCodeIn				VARCHAR(14),
		@sInstCardCode					NVARCHAR(20),
		@sInstCardCName					NVARCHAR(100),
		@sInstCardLineGrp				NVARCHAR(10),
		@sInstCustRid					BIGINT,

		@sExpCard2CodeIn				VARCHAR(14),
		@sExpCard2Code					NVARCHAR(20),
		@sExpCard2CName					NVARCHAR(100),
		@sExpCard2CustRid				BIGINT,

		@sBFExpCardCodeIn				VARCHAR(14),
		@sBFExpCardCode					NVARCHAR(20),
		@sBFExpCardCName				NVARCHAR(100),
		@sBFExpCardCustRid				BIGINT,
		
		@sEasyBetCodeIn					VARCHAR(14) = '',
		@sEasyBetCardCode				NVARCHAR(20) = '',
		@sEasyBetCardCName				NVARCHAR(100) = '',
		@sEasyBetCardLineGrp			NVARCHAR(10) = '',
		@sEasyBetCustRid				BIGINT = 0,

		@sBPlayCardCodeIn				VARCHAR(14),		
		@sBPlayCardCName				NVARCHAR(100),
		@sBPlayCardCustRid				BIGINT,

		@sSecretInstantCodeIn			VARCHAR(14) = '',
		@sSecretInstantCardCName		NVARCHAR(100) = '',
		@sSecretInstantCustRid			BIGINT,

		@sPointPayAgentCodeIn			VARCHAR(14),
		@sPointPayCardCName				NVARCHAR(100),

		@sBFExpCust						VARCHAR(14),

		@sCustRid_JK840					BIGINT,
		@sCustName_JK840				NVARCHAR(100)


	INSERT INTO #sCardSet
		(RowID, wCompNo, wCageCodeIn, wType, wLevel, wInstantCodeIn, wInstantAgentCode_Display, wInstantAgentName, wDesc, 
		wLineGrp, wLvlAgentCodeIn, wCustomerRID, wValue, wStatus, wUpdBy, wUpdDt)
	EXEC spq.GetSettleInstantCardSetLst_ByAgent @pAgentCodeIn


	SELECT 
		@sBFExpCardCodeIn = scs.wInstantCodeIn,
		@sBFExpCardCode	= scs.wInstantAgentCode_Display,
		@sBFExpCardCName = scs.wInstantAgentName,
		@sBFExpCardCustRid = scs.wCustomerRID
	FROM #sCardSet scs
	WHERE scs.wType = 'BFEXP_CARD'

	SELECT 
		@sExpCard2CodeIn = scs.wInstantCodeIn,
		@sExpCard2Code	= scs.wInstantAgentCode_Display,
		@sExpCard2CName = scs.wInstantAgentName,
		@sExpCard2CustRid = scs.wCustomerRID
	FROM #sCardSet scs
	WHERE scs.wType = 'EXP_CARD2'

	SELECT 
		@sBPlayCardCodeIn = scs.wInstantCodeIn,
		@sBPlayCardCName = scs.wInstantAgentName,
		@sBPlayCardCustRid = scs.wCustomerRID
	FROM #sCardSet scs
	WHERE scs.wType = 'BPLAY_CARD'

	SELECT 
		@sEasyBetCodeIn = ISNULL(scs.wInstantCodeIn, ''),
		@sEasyBetCardCode = ISNULL(scs.wInstantAgentName, ''),
		@sEasyBetCardCName = ISNULL(scs.wInstantAgentName, ''),
		@sEasyBetCustRid = ISNULL(scs.wCustomerRID, 0)
	FROM #sCardSet scs
	WHERE scs.wType = 'EASYBET_CARD'

	SELECT @sEasyBetCardLineGrp = ma.wLineGrp FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sEasyBetCodeIn

	SELECT 
		@sInstCardCodeIn = scs.wInstantCodeIn,
		@sInstCardCode = scs.wInstantAgentName,
		@sInstCardCName = scs.wInstantAgentName,
		@sInstCustRid = scs.wCustomerRID
	FROM #sCardSet scs
	WHERE scs.wType = 'INST_CARD'

	-- PointPay B分卡 OP#1324
	SET @sPointPayAgentCodeIn = (Select top 1 wValue from mSysTable where wItemCode = 'BPLAY_POINTS_CARD');
	SELECT @sPointPayCardCName = ma.wCName FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @sPointPayAgentCodeIn

	SELECT @sInstCardLineGrp = ma.wLineGrp FROM dbo.mAgent ma
	WHERE ma.wAgentCodeIn = @sInstCardCodeIn
	
	IF (@pInstantCardCodeIn <> '')
	BEGIN
		IF @pAgentCodeIn = @pInstantCardCodeIn BEGIN
			SET @sRtnStatus ='FAIL'
			GOTO ErrorHandle
		END

		SELECT 
			@sInstCardCodeIn = ma.wAgentCodeIn,
			@sInstCardCode = ma.wAgentCode,
			@sInstCardCName	= ma.wCName,
			@sInstCardLineGrp = ma.wLineGrp
		FROM dbo.mAgent ma
		WHERE 
			ma.wStatus = 'A'
			AND ma.wType = 'AGENT'
			AND ma.wAgentCodeIn = @pInstantCardCodeIn

		SELECT TOP 1 @sInstCustRid = mc.RowID FROM dbo.mCustomer mc
		WHERE mc.wAgentCodeIn = @sInstCardCodeIn

		SET @sEasyBetCodeIn = @sInstCardCodeIn;
		SET @sEasyBetCardCode = @sInstCardCode;
		SET @sEasyBetCardCName = @sInstCardCName;
		SET @sEasyBetCardLineGrp = @sInstCardLineGrp;
		SET @sEasyBetCustRid = @sInstCustRid;

		SET @sSecretInstantCodeIn = @sInstCardCodeIn
		SET @sSecretInstantCardCName = @sInstCardCName
		SET @sSecretInstantCustRid = @sInstCustRid
	END

	-- OP#38420, Get spec Agent setting (JK840, JK844, AA844)
	SELECT @sAgentCodeIn_JK840 = ma.wAgentCodeIn 	
	FROM dbo.mAgent ma
	WHERE 
		ma.wType = 'AGENT'
		AND ma.wAgentCode_Old = 'JK840'

	SELECT @sAgentCodeIn_AA844 = ma.wAgentCodeIn
	FROM dbo.mAgent ma
	WHERE 
		ma.wType = 'AGENT'
		AND ma.wAgentCode_Old = 'AA844'

	SELECT @sAgentCodeIn_JK844 = ma.wAgentCodeIn
	FROM dbo.mAgent ma
	WHERE 
		ma.wType = 'AGENT'
		AND ma.wAgentCode_Old = 'JK844'

	SELECT 
		TOP 1 
		@sCustRid_JK840 = c.RowID, 
		@sCustName_JK840 = c.wCustCName 
	FROM dbo.mCustomer c
	LEFT join mAgent m WITH (NOLOCK) 
		ON m.wAgentCodeIn = c.wAgentCodeIn 
		AND m.wCName = c.wCustCName
	WHERE 
		m.wAgentCodeIn = @sAgentCodeIn_JK840
		AND c.wStatus = 'A'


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

		IF ISNULL((SELECT COUNT(*) FROM dbo.eSettleTranInstant WITH (NOLOCK) WHERE wType='VOID' AND wSettleTranNo =@pSettleTranNo),0)>0
		BEGIN
			SET @sRtnStatus = 'FAIL'
			GOTO VoidErrorHandle
		END

		SET @sVoidCurDateTime =SYSDATETIME();
		SET @sVoidSettleDate = @pDate

		SELECT TOP 1 @sVoidYearMth = SUBSTRING(wPeriodCodeIn,4,6) 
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

		IF @sVoidYearMth <> @sVoidYearMthOrg
		BEGIN
			SET @sVoidYearMth=@sVoidYearMthOrg
			SELECT TOP 1 @pDate=wEndDate FROM dbo.mSettlePeriod WHERE wCompNo = @sVoidCompNoOrg AND wYear + wMonth = @sVoidYearMth
			SET @sShift='3'
			SET @sVoidSettleDate = @pDate
		END

		INSERT INTO #sRollTranOpenStatusList
				( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wRolling, wType, wRollingSettle, wChipCode, wCurrCode,
					wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wRollTranDtlRID,
					wRoll_C, wRoll_S, wRoll_I, wRoll_CI, wRoll_MI, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleInstantRefNo )			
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
			h.wTelbSessionID,
			d.wSettleCurrCode,
			d.wSettleInstantRefNo
		FROM dbo.eRollTranDtl d WITH (NOLOCK)
		INNER JOIN eRollTran h WITH (NOLOCK) 
			ON h.wTranNo = d.wTranNo
		INNER JOIN dbo.eRollTranDtlRatio ertdr
			ON ertdr.wReferRID = d.RowID
		WHERE 
			d.wSettleInstantTranNo = @pSettleTranNo
			AND ertdr.wRollRatio <> 0
			AND ISNULL(h.wProgramCentreRID, 0) = 0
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
			h.wTelbSessionID,
			d.wSettleCurrCode,
			d.wSettleInstantRefNo

		;WITH cteRollTran AS (
			SELECT	
				ROW_NUMBER() OVER (ORDER BY r.wCompNo) AS wRowNo,
				r.wCompNo, r.wCageCodeIn, 
				CASE WHEN (r.wAgentCodein=@sVoidToAgentCodein AND ISNULL(wTelbSessionID, '')='')
					OR (r.wAgentCodein=@pAgentCodeIn AND ISNULL(r.wShowType,'')='' AND ISNULL(wTelbSessionID, '')='') THEN
					''
					ELSE 
					wTranNo END AS wTranNo,
				r.wRollingSettle * -1 AS wRolling,
				r.wRoll_C * -1 AS wRoll_C,
				r.wRoll_S * -1 AS wRoll_S,
				r.wRoll_I * -1 AS wRoll_I,
				r.wRoll_CI * -1 AS wRoll_CI,
				r.wRoll_MI * -1 AS wRoll_MI,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' AS wRemark,
				'KEY' AS wSetType,
				ISNULL(msp.wPeriodCodeIn, CAST(r.wCompNo AS VARCHAR(2)) +'_' + @sVoidYearMth + mc.wCageCode) AS wPeriodCodeIn,
				r.wAgentCodeIn, ma.wCName, ma.wLineGrp,
				mc.wCName AS wCageCName,
				r.wChipCode, 
				r.wCurrCode, 
				r.wSettleCurrCode,
				r.wCardCode, 
				r.wFxRate, 
				r.wShowType, 
				r.wPlayType, 
				r.wIsMthInterestRoll, 
				r.wIsLocalCapital, 
				r.wRefNoBPlay, 
				r.wFxRateChip, 
				r.wTelbSessionID,
				r.wSettleInstantRefNo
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
					 wCurrCode, wSettleCurrCode, wCardCode, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, 
					 wRefNoBPlay, wFxRateChip, wTelbSessionID, wGuidDateTime, wGuid, wSettleInstantRefNo)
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
			cr.wSettleCurrCode,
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
			dbo.fnGetGuid(@sCompNoMain,'INS') AS wGUID,
			cr.wSettleInstantRefNo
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
				d.wSettleCurrCode, 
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
				AND ISNULL(h.wProgramCentreRID, 0) = 0
			GROUP BY
				d.wAgentCodeIn, d.wCompNo, d.wCageCodeIn, h.wCardCode, h.wChipCode, d.wCurrCode, d.wSettleCurrCode, ISNULL(h.wPlayType,'')
		)
		UPDATE s
		SET s.wSortKey = 0
		FROM #sRollTranDtl s
		INNER JOIN cteOpenRoll r 
			ON r.wAgentCodeIn = s.wAgentCodeIn
			AND r.wCompNo = s.wCompNo 
			AND r.wCageCodeIn = s.wCageCodeIn 
			AND r.wCardCode = s.wCardCode
			AND r.wChipCode = s.wChipCode 
			AND r.wCurrCode = s.wCurrCode
			AND r.wPlayType = ISNULL(s.wPlayType,'') 
			AND r.wIsLocalCapital = s.wIsLocalCapital
			AND r.wSettleCurrCode = s.wSettleCurrCode


		INSERT INTO @sCompCardCodeLst (
			wSeqNo,
			wAgentCodeIn,
			wCompNo,
			wChipCode,
			wCurrCode,
			wShowType,
			wCardCode
			)
		SELECT ROW_NUMBER() OVER (
				PARTITION BY ds.wAgentCodeIn, ds.wCompNo ORDER BY ds.wChipCode
				),
			ds.wAgentCodeIn,
			ds.wCompNo,
			ds.wChipCode,
			ds.wCurrCode,
			ds.wShowType,
			''
		FROM #sRollTranDtl ds
		WHERE ds.wTranNo = ''
		GROUP BY ds.wAgentCodeIn,
			ds.wCompNo,
			ds.wChipCode,
			ds.wCurrCode,
			ds.wShowType

		DECLARE @voidmerge_cursor CURSOR
		SET @voidmerge_cursor = CURSOR FAST_FORWARD FOR SELECT wAgentCodeIn, wCompNo, wShowType, wCurrCode, COUNT(1) AS wCount FROM @sCompCardCodeLst GROUP BY wAgentCodeIn, wCompNo, wShowType, wCurrCode
				
		OPEN @voidmerge_cursor
				
		FETCH NEXT FROM @voidmerge_cursor INTO @curAgentCodeIn, @curCompNo, @curShowType, @curCurCode, @sCount
				
		WHILE @@FETCH_STATUS = 0
		BEGIN

			IF @curShowType NOT IN ('B', 'BE', 'BX')
			BEGIN
				SET @curCardType = 'APLAY' + CASE WHEN @curCurCode = 'CNY' THEN '_CNY' ELSE '' END

				INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
				EXEC spq.GetCardCodeV2
					@pCompNo = @curCompNo, -- int
					@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
					@pType = @curCardType, -- varchar(10)
					@pRefNo = '', -- varchar(20)
					@pUsingCardCodeXML = NULL -- xml
			END
			ELSE
			BEGIN
				SET @curCardType = 'BPLAY' + CASE WHEN @curCurCode = 'CNY' THEN '_CNY' ELSE '' END

				INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
				EXEC spq.GetCardCodeV2 
					@pCompNo = @curCompNo, -- int
					@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
					@pType = @curCardType, -- varchar(10)
					@pRefNo = '', -- varchar(20)
					@pUsingCardCodeXML = NULL -- xml
			END

			UPDATE scccl
			SET scccl.wCardCode = c.wCardCode
			FROM @sCompCardCodeLst scccl
			INNER JOIN #tmpCardCodeLst c
				ON c.RowID = scccl.wSeqNo
			WHERE scccl.wCompNo = @curCompNo
				AND scccl.wAgentCodeIn = @curAgentCodeIn
				AND scccl.wShowType = @curShowType

			TRUNCATE TABLE #tmpCardCodeLst

			FETCH NEXT FROM @voidmerge_cursor INTO @curAgentCodeIn, @curCompNo, @curShowType, @curCurCode, @sCount
		END
				
		CLOSE @voidmerge_cursor 
		DEALLOCATE @voidmerge_cursor 

		
		UPDATE sdsrd
		SET sdsrd.wCardCode = scccl.wCardCode
		--SELECT * 
		FROM #sRollTranDtl sdsrd
		LEFT JOIN @sCompCardCodeLst scccl
			ON scccl.wCompNo = sdsrd.wCompNo
				AND scccl.wChipCode = sdsrd.wChipCode
				AND scccl.wShowType = sdsrd.wShowType
				AND scccl.wAgentCodeIn = sdsrd.wAgentCodeIn
		WHERE sdsrd.wTranNo = ''

		DELETE FROM @sCompCardCodeLst


		UPDATE #sRollTranDtl 
		SET wXML =	N'<DataSet><Record' +
					' RowID="0"' +
					' wCompNo=' + dbo.fnDq(wCompNo) +
					' wCageCodeIn=' + dbo.fnDq(wCageCodeIn) +
					' wTranNo=' + dbo.fnDq(wTranNo) +
					' wSeqNo="1"' +
					' wDate=' + dbo.fnDq(CONVERT(VARCHAR(10), @sVoidSettleDate, 121)) +
					' wShift=' + dbo.fnDq(@sShift) +
					' wRollDateTime=' + dbo.fnDq(CONVERT(VARCHAR(27), @sVoidCurDateTime, 121)) +
					' wCashType="N"' +
					' wChipCode=' + dbo.fnDq(wChipCode) +
					' wRolling=' + dbo.fnDq(wRolling) +
					' wDailyBal="0"' +
					' wMthBal="0"' +
					' wRemark=' + dbo.fnDq(wRemark) +
					' wSetType=' + dbo.fnDq(wSetType) +
					' wUpdBy=' + dbo.fnDq(@pUpdBy) +
					' wUpdDt=' + dbo.fnDq(CONVERT(VARCHAR(27), @sVoidCurDateTime, 121)) +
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
					' wRefNoBPlay=' + dbo.fnDq(wRefNoBPlay)+
					' wShowType=' + dbo.fnDq(wShowType)+
					' wPlayType=' + dbo.fnDq(wPlayType) +
					' wIsMthInterestRoll=' + dbo.fnDq(wIsMthInterestRoll) +
					' wIsLocalCapital=' + dbo.fnDq(wIsLocalCapital) +
					' wMIOUAmt=' + dbo.fnDq(wRoll_MI) +
					' wMIORatioAmt ="0"' +
					' wMIORatio ="0"' +
					' wRollSource ="" ' +
					' wGuid=""' +
					' wSettleCurrCode='+dbo.fnDq(wSettleCurrCode)+
					' wSettleInstantRefNo='+dbo.fnDq(wSettleInstantRefNo)+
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

			------------------------------------------------
			-- *** 即出Tran Record, eSettleTranInstant Set to VOID Type ***
			UPDATE eSettleTranInstant 
			SET
				wType='VOID',
				wRefSettleTranNo = @sVoidSettleTranNo,
				wVoidCompNo = @sCompNoMain,
				wVoidDate = @sVoidSettleDate,
				wVoidShift = @sShift,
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
					FROM dbo.eRollTran e WITH (ROWLOCK)
					WHERE
						e.wTranNo=@sVoidNewRollTranNo
				END

				SET @sRollDtlRtnCode = 0
				SET @sRollDtlErrMsg = ''
				SET @sRollTranDtlRID = 0
				SET @sRollTranRID = 0
				SET @sRollDtlXML = CONVERT(xml, replace(@cuXML,'wGuid=""', 'wGuid="' + dbo.fnGetGuid(@sCompNoMain,'INS') + '"' ))
				--PRINT @cuXML;
				INSERT INTO #sRtnRollTranDtl ( wRollTranDtlRid )
				EXEC spa.SetRolling @sCompNoMain, @sRollDtlXML, NULL, @sRollDtlRtnCode OUTPUT, @sRollDtlErrMsg OUTPUT, @sRollTranRID OUTPUT, @sRollTranDtlRID OUTPUT

				IF (@sRollDtlErrMsg <> 'OK' AND @sRollDtlErrMsg <> '') BEGIN
					--ROLLBACK TRAN
					SET @sRtnStatus='Fail in Insert eRollTranDtl (Void):'+ @sRollDtlErrMsg
					RAISERROR(@sRtnStatus, 11,1)
					GOTO ErrorHandle
				END

				-- 加入Close Tmp List
				IF (SELECT COUNT(*) FROM #sTmpCloseRollList stcrl WHERE stcrl.RollTranRID = @sRollTranRID) = 0 
				BEGIN
					INSERT INTO #sTmpCloseRollList ( RollTranRID )
					SELECT @sRollTranRID
				END 

				FETCH NEXT FROM cuTran INTO @sVoidAgentCodeIn, @cuXML, @sVoidIsLocalCapital
			END
			CLOSE cuTran
			DEALLOCATE cuTran

			-- Dtl只有即出數就Close
			;WITH cteNoneCloseList AS (
				SELECT DISTINCT ert.RowID
				FROM dbo.eRollTran ert
				INNER JOIN dbo.eRollTranDtl ertd
					ON ertd.wTranNo = ert.wTranNo
				INNER JOIN #sTmpCloseRollList stcrl
					ON ert.RowID = stcrl.RollTranRID
				WHERE 
					ISNULL(ertd.wSettleInstantTranNo, '') = ''
			)
			DELETE stcrl
			FROM #sTmpCloseRollList stcrl
			INNER JOIN cteNoneCloseList cncl
				ON cncl.RowID = stcrl.RollTranRID

			UPDATE ert SET ert.wStatus = 'C', ert.wStatus_Place = 'C', ert.wStatus_SMS = 'C', ert.wOutDateTime = dbo.fnUTC8Now()
			FROM dbo.eRollTran ert
			INNER JOIN #sTmpCloseRollList stcrl
				ON ert.RowID = stcrl.RollTranRID

			TRUNCATE TABLE #sTmpCloseRollList

			------------------------------------------------
			-- *** Expense Trans.===> eExpTran (Void Action) ***
			SELECT @sVoidRecCount = COUNT(*)+1 FROM dbo.eExpTran WHERE wSettleInstantTranNo = @pSettleTranNo
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sVoidRecCount, @sVoidRID OUTPUT;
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
				@sVoidSettleDate AS wDate, @sVoidCurDateTime AS wCurDateTime, @sShift AS wShift,
				wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
				wExpTypeCode, wExpTargetCode, wExpCode, wExpSubCode1, wCurCode,
				wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt, wRoomDeptDt, wNight, wUnit,
				wPrice*-1, wRoomExpAmt, wAmount*-1, wExpLocation, wVoucherNo, @sVoidSettleDate AS wVoucherDt,
				'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' AS wRemark,
				wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, @pUpdBy, @sVoidCurDateTime,
				wRefRid, wReferId, wExpSite, wReferUpdBy, @sVoidSettleTranNo , wEliteCodeIn, wIsAdj, wRequestAgentCodeIn
			FROM dbo.eExpTran
			WHERE wSettleInstantTranNo = @pSettleTranNo

			-- Sync Records WITH RCRM System
			IF (SELECT COUNT(1) FROM dbo.eExpTran WHERE wSettleInstantTranNo = @pSettleTranNo AND wExpGroup = 'RCRM') > 0
			BEGIN
				DECLARE @vXML	XML;
                
				SELECT @vXML= ( 
					SELECT 
						wCompNo,
						@sVoidSettleDate as wDate,
						wAgentCodeIn,
						@sVoidStartRID +(ROW_NUMBER() OVER (Order by RowID)) AS wExpTranRid,
						wCurCode AS wCurrCode,
						wAmount*-1 AS wAmount,
						'['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出取消]' as wRemark
					from dbo.eExpTran
					where 
						wSettleInstantTranNo = @pSettleTranNo
						AND wExpGroup = 'RCRM'
				FOR XML RAW('Record'), ROOT('DataSet'))

				DECLARE @vErrCode INT,
				        @vErrMsg NVARCHAR(200);

				EXEC spa.SetQueProcsSettleInstantSyncExp @pXML = @vXML,                 -- xml
				                                         @pErrCode = @vErrCode OUTPUT, -- int
				                                         @pErrMsg = @vErrMsg OUTPUT    -- nvarchar(200)
				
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
					EXEC spa.SetTransferCentreRollBack @sCompNoMain, @sCageCodeInMain, @pCounter, 'INSTANT', @sVoidRemark, @sVoidGuid, 'N','Y', @pUpdBy, @pAuthBy,'','N', @sVoidErrCode OUTPUT, @sVoidErrMsg OUTPUT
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
				INSERT INTO #sSettleTranInstantDtlSum 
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
					AND wTranType = 'CC'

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
					INSERT INTO #sSettleTranInstantDtlSum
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

			INSERT INTO #sSettleTranInstantDtlSum 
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

			SELECT @sVoidRecCount = COUNT(*)+1 FROM #sSettleTranInstantDtlSum s			
			EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sVoidRecCount, @sVoidRID OUTPUT;
			SET @sVoidStartRID = @sVoidRID - (@sVoidRecCount-1)

			INSERT INTO dbo.eSettleTranInstantDtlSum
					( RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, wChipCode,
						wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct,
						wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid, wItemCode,
						wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
						wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
						wRpt_Korea_KRW, wRpt_Korea_CNY, wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
						wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount,
						wPt_NonShareSettleAmount, wPt_IsWynnShare, wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToCurrCode, wCC_ToAmount, wCommOrg,
						wCommRate, wDrinkRate, wRpt_Viet_HKD, wRpt_Viet_CNY
						--2023-07-03 Osborn add viet_VND, viet_USD
						, wRpt_Viet_VND,wRpt_Viet_USD
						, wTelbSessionID, wFxRateChip, wSettleCageCodeIn,
						wCC_ToSettleCageCodeIn, wRpt_Philip_TWD, wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD )
			SELECT 
				@sVoidStartRID +(ROW_NUMBER() OVER (ORDER BY ustids.RowID)), ustids.wSettleTranNo, ustids.wAgentCodeIn, ustids.wTranType, ustids.wSettleCompNo,
				ustids.wRollType, '', ustids.wPlayType, ustids.wChipCode, ustids.wCurrCode, ustids.wCardCode,
				ustids.wShowType, ustids.wRolling, ustids.wComm, ustids.wCommCutOff, ustids.wCommDiff, ustids.wExpDeduct,
				ustids.wBFExpDeduct, ustids.wReferRID, ustids.wType, ustids.wIsMthInterestRoll, ustids.wIsLocalCapital,
				ustids.wFxRate, ustids.wRefNoBPlay, ustids.wGuid, ustids.wItemCode, ustids.wRpt_Macau_Share_HKD,
				ustids.wRpt_Macau_Share_CNY, ustids.wRpt_Macau_WynnShare_HKD, ustids.wRpt_Macau_WynnShare_CNY, ustids.wRpt_Macau_NonShare_HKD, ustids.wRpt_Macau_NonShare_CNY,
				ustids.wRpt_Philip_HKD, ustids.wRpt_Philip_CNY, ustids.wRpt_Philip_PHP, ustids.wRpt_Aust_AUD,
				ustids.wRpt_Aust_HKD, ustids.wRpt_Aust_CNY, ustids.wRpt_Korea_KRW, ustids.wRpt_Korea_CNY, ustids.wPt_LocationGrp,
				ustids.wPt_CurrCode, ustids.wPt_ShareAmount, ustids.wPt_NonShareAmount, ustids.wPt_SettleLocationGrp,
				ustids.wPt_FxRateDaily, ustids.wPt_DeductRatio, ustids.wPt_SettleCurrCode, ustids.wPt_ShareSettleAmount,
				ustids.wPt_NonShareSettleAmount, ustids.wPt_IsWynnShare, ustids.wCC_ToAgentCodeIn, ustids.wCC_ToSettleCompNo, ustids.wCC_ToCurrCode,
				ustids.wCC_ToAmount, ustids.wCommOrg, ustids.wCommRate, ustids.wDrinkRate, ustids.wRpt_Viet_HKD,
				ustids.wRpt_Viet_CNY,
				-- 2023-07-03 Osborn add viet_VND, viet_USD
				ustids.wRpt_Viet_VND,ustids.wRpt_Viet_USD,
				ustids.wTelbSessionID, ustids.wFxRateChip, ustids.wSettleCageCodeIn,
				ustids.wCC_ToSettleCageCodeIn, ustids.wRpt_Philip_TWD, wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD
			FROM #sSettleTranInstantDtlSum ustids

			-- Void eBPlayTranSettle
			IF @sVoidToBPlayAgentCodein <> ''
			BEGIN
				UPDATE e SET wSettleInstantTranNo = NULL
				FROM dbo.eBPlayTranSettle e WHERE wSettleInstantTranNo = @pSettleTranNo
			END
			
			UPDATE etts SET etts.wSettleInstantTranNo = ''
			FROM dbo.eTelebetTranSettle etts WHERE etts.wSettleInstantTranNo = @pSettleTranNo
			------------------------------------------------------------------------------------------------------------------------------------------
			IF @@error <> 0
			BEGIN
				--IF @@trancount - @sBeginTranCount>0 ROLLBACK TRAN VoidInstantTran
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
			SET @sRtnStatus='Unexpected Error In Void ' + ISNULL(@sRtnStatus,'') + ERROR_MESSAGE()

			DECLARE
				@vVoidLogInfo 			NVARCHAR(MAX),
    			@vVoidApiRtnCode		INT,
				@vVoidApiLogRtnErrMsg	NVARCHAR(MAX)
			SET @vVoidLogInfo = CAST(ERROR_NUMBER() AS NVARCHAR) +':'+ ERROR_MESSAGE()
			EXEC spa.WriteErrorLog @sCompNoMain, @pCompNo,N'spa.SetSettleInstantV3', @vVoidLogInfo, @vVoidApiRtnCode OUTPUT, @vVoidApiLogRtnErrMsg OUTPUT
			GOTO VoidErrorHandle
		END CATCH

VoidErrorHandle:
		INSERT INTO #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName,
						wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink,
						wMI_Roll, wMI_Comm, wMI_Drink,
						wBFDrink,
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod,
						wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,
						wInstCardCName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran,
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr)
		SELECT	0 AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, '' AS wCompCName, '' AS wAgentCode, '' AS wAgentCName, '' AS wDnAgentCode, '' AS wDnAgentCName,
				0 AS wCompNo, '' AS wCageCodeIn, '' AS wCageCName, @pAgentCodeIn AS wAgentCodeIn, '' AS wDnAgentCodeIn, '' AS wCurrCode,  0 AS w_TotalRoll, 0 AS wC_Roll, 0 AS wC_Comm,  0 AS wC_Drink,
				0 AS wS_Roll, 0 AS wS_Comm,  0 AS wS_Drink, 0 AS wI_Roll, 0 AS wI_Comm,  0 AS wI_Drink, 0 AS wCI_Roll, 0 AS wCI_Comm,0 AS wCI_Drink,
				0 AS wMI_Roll, 0 AS wMI_Comm,  0 AS wMI_Drink,
				0 AS wBFDrink,
				0 AS wBFExp, 0 AS wBFExpDeduct, 0 AS wPenaltyDeduct, 0 AS wPenalty, 0 AS wBFPenalty, 0 AS wCurTotComm, 0 AS wCurTotDrink, 0 AS wCurTotExp, 0 AS wCurTotExp_Card,
				0 AS wCurTotDrinkRemain_Share, 0 AS wCurTotDrinkRemain_NonShare, 0 AS wDrinkRemain, 0 AS wDrinkToNextMonth, 0 AS wDrinkToCash, 0 AS wDrinkPeriod,
				0 AS wExpRemain, 0 AS wCommission, 0 AS wCommissionCutoff, '' AS wTranType, 0 AS wCommRate, 0 AS wDrinkRate, @sVoidToAgentCodein AS wInstCardCodeIn, '' AS wInstCardCode,
				'' AS wInstCardCName, '' AS wExpCard2CodeIn, '' AS wExpCard2Code,	'' AS wExpCard2CName,
				'' AS wBFExpCardCodeIn, '' AS wBFExpCardCode, '' AS wBFExpCardCName, @sRtnStatus AS wRtnStatus, ISNULL(@sVoidSettleTranNo ,'')  AS wRtnSettleTran,
				0 AS wDrinkGrp, 0 AS wSettleLevel, NULL AS wCurDateTime, NULL AS wDeductExpOpt, 0 AS wGlobalPoint_InHKD, 0 AS wGlobalPoint_InForeignCurr
		GOTO ResultHandle

		END

	END
	
	
	-- #5 Start 即出Process
	/***************************************************
	Mode V - 即出Process (Preview Mode can SELECT create Record OR NOT)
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
		@sNextYearMth				VARCHAR(6),
		@sMainCompNo_Share			INT,
		@sMainCompNo_NonShare		INT,
		@sMainCageCodeIn_Share		VARCHAR(14),
		@sMainCageCodeIn_NonShare	VARCHAR(14),
		@sLastCompNo_Share			INT,
		@sLastCompNo_NonShare		INT,
		@sLastCageCodeIn_Share		VARCHAR(14),
		@sLastCageCodeIn_NonShare	VARCHAR(14),
		@sAgentPointType			VARCHAR(20);


	
	SET @sConvertRatio = 0.8;
	SET @sYear = LEFT(@pYearMth ,4);
	SET @sMonth = SUBSTRING(@pYearMth,5,2);
	SET @sYearMthDay = CONVERT(NVARCHAR(8), @pDate,112)
	SET @sCompGrpID = (SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'COMPANY_GROUP_ID');
	SET @sHaveMthEnd = (CASE WHEN (SELECT COUNT(*) FROM dbo.eSettleTran s WHERE s.wAgentCodeIn = @pAgentCodeIn AND s.wYearMth = @pYearMth AND s.wSettleType = 'M') > 0 THEN 'Y' ELSE 'N' END);
	SET @sLocationCurrCode = ISNULL((SELECT TOP 1 wCurrCode FROM dbo.mCompany WHERE wCompNo = @sDefaultMainCompNo), '');
	SET @sNextYearMth = CONVERT(VARCHAR(6), DATEADD(MONTH, 1, @sCurDateTime), 112)
	SET @sCurDateTime = dbo.fnUTC8Now();

	SELECT @sAgentPointType = IIF(LEFT(aats.AccountType, 1) = 'G', 'NORMAL', 'WYNN') 
	FROM SUNERP.dbo.AgentAccTypeSnapshot aats
	WHERE aats.YearMth = @pYearMth AND aats.AgentCodeIn = @pAgentCodeIn

	-- Adjust Actual transaction BY YearMth
	IF @pMode != 'V'
	BEGIN
		SELECT TOP 1 @sSettleYearMth=wYear+wMonth FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND @pDate BETWEEN wStartDate AND wEndDate

		IF ISNULL(@sSettleYearMth,'') = ''
		BEGIN
			SET @sRtnStatus ='Missing Settle Period Record for transaction Date: ' + CONVERT(VARCHAR(10), @pDate, 105) + ', CompNo=' + CAST(@pCompNo AS VARCHAR(3))
			GOTO ErrorHandle
		END
		ELSE IF @sSettleYearMth <> @pYearMth
		BEGIN
			SELECT TOP 1 @pDate = wEndDate FROM dbo.mSettlePeriod WHERE wCompNo = @pCompNo AND wCageCodeIn = @pCageCodeIn AND wYear + wMonth = @pYearMth
			SET @sShift = '3'
		END
	END

	--------------------------------------------------------------------------------------
	-- #6 Get ShareDrink Comp And Non-ShareDrink Comp
	SELECT TOP 1 @sMainCompNo_Share = wCompNo, @sMainCageCodeIn_Share = wCageCodeIn FROM #sLocCompList WHERE wDrinkGrp=0 And wMain =1 And wStatus='A' And wNotForRolling=0 ORDER BY wCageCodeIn 
	IF (@sMainCompNo_Share IS NULL) BEGIN		
		SELECT TOP 1 @sMainCompNo_Share = wCompNo, @sMainCageCodeIn_Share = wCageCodeIn FROM #sLocCompList WHERE wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 ORDER BY wSortSeq, wCageCodeIn 
	END
	IF (dbo.fnIsOverseaLocation(NULL, @pLocationGrp)) = 'N' BEGIN
		SET @sMainCompNo_NonShare = 60;
		SET @sMainCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = 60 ORDER BY mc.wCageCodeIn)
	END
	ELSE BEGIN		
		SELECT TOP 1 @sMainCompNo_NonShare = wCompNo, @sMainCageCodeIn_NonShare = wCageCodeIn FROM #sLocCompList WHERE wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 ORDER BY wSortSeq, wCageCodeIn 
	END
	---
	SET @sLastCompNo_Share = (SELECT MIN(wCompNo) FROM #sLocCompList WHERE wSortSeq = (SELECT MAX(wSortSeq) FROM #sLocCompList WHERE wDrinkGrp=0 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_Share ORDER BY mc.wCageCodeIn)

	SET @sLastCompNo_NonShare = (SELECT MIN(wCompNo) FROM #sLocCompList WHERE wSortSeq = (SELECT MAX(wSortSeq) FROM #sLocCompList WHERE wDrinkGrp=1 And wStatus='A' And wNotForRolling=0 ))
	SET @sLastCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_NonShare ORDER BY mc.wCageCodeIn)

	IF (SELECT COUNT(*) FROM #sSettleCommLst WHERE wDrinkGrp = 0) >0 BEGIN
		SET @sLastCompNo_Share = (SELECT MIN(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =0 And wSortSeq = (SELECT MAX(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=0))
		SET @sLastCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_Share ORDER BY mc.wCageCodeIn)

		SET @sMainCompNo_Share = (SELECT MIN(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =0 And wSortSeq = (SELECT MIN(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=0))
		SET @sMainCageCodeIn_Share = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sMainCompNo_Share ORDER BY mc.wCageCodeIn)
	END
	IF (SELECT COUNT(*) FROM #sSettleCommLst WHERE wDrinkGrp = 1) >0 BEGIN
		SET @sLastCompNo_NonShare = (SELECT MIN(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =1 And wSortSeq = (SELECT MAX(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=1))
		SET @sLastCageCodeIn_NonShare = (SELECT TOP 1 mc.wCageCodeIn FROM dbo.mCage mc WHERE mc.wCompNo = @sLastCompNo_NonShare ORDER BY mc.wCageCodeIn)

		SET @sMainCompNo_NonShare = (SELECT MIN(wCompNo) FROM #sSettleCommLst WHERE wDrinkGrp =1 And wSortSeq = (SELECT MIN(wSortSeq) FROM #sSettleCommLst WHERE wDrinkGrp=1))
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
	IF (@sCompGrpID = 'SUNCITY' AND @pLineGrp = '') BEGIN
		--- SunCity Unshow List (Need NOT 即出 of 外團卡)
		Insert INTO #sAgentUnShowList ( wAgentCodeIn )
		SELECT wAgentCodeIn FROM dbo.mAgent WITH (NOLOCK) 
		WHERE
			(wAgentCode IN ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992')
			 OR wAgentCode_Old IN ('AA24','XX2222', 'XX4444','XX5555','XX6699','ZZ1912','ZZ2000','ZZ2447','ZZ2944','ZZ2992'))
			AND wType='AGENT'
	END

	-- #7 Set Deduct Priority Setting
	INSERT INTO #sDeductPriorityList ( wItemGrp, wLocationGrp, wDeductPriority )
	VALUES
	-- 欠前消費扣減次序: By LocationGrp 韓國 > 柬埔寨 > 澳洲 > 越南 > 馬尼拉 > 澳門
	( 'BF',		'mac01',		6),	
	( 'BF',		'philip02',		5),
	( 'BF',		'viet01',		4),
	( 'BF',		'aust01',		3),
	( 'BF',		'camb01',		2),
	( 'BF',		'kor01',		1),
	
	-- 消費扣減次序: By LocationGrp 韓國 > 柬埔寨 > 澳洲 > 越南 > 馬尼拉 > 澳門
	( 'EXP',	'mac01',		6),	
	( 'EXP',	'philip02',		5),
	( 'EXP',	'viet01',		4),
	( 'EXP',	'aust01',		3),
	( 'EXP',	'camb01',		2),
	( 'EXP',	'kor01',		1)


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
		IIF(@pDeductExpOpt = 9, 0, (e.wInAmt - ISNULL(e.wTotSetAmt,0))), 
		0 AS wBFExpSettle, 
		(CASE WHEN lc.wDrinkGrp = 0 AND @pDeductExpOpt IN (0,3) THEN (e.wInAmt - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) AS wBFExpShare,
		(CASE WHEN lc.wDrinkGrp = 1 AND @pDeductExpOpt IN (1,3) THEN (e.wInAmt - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) AS wBFExpNonShare,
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
		AND (ISNULL(e.wSettleTranNo,'') = '' OR (ISNULL(e.wSettleTranNo,'') != '' AND m.wYear + m.wMonth <= @sMthEnd_ReadyPeriod))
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
			MIN(e.wCageCodeIn), 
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
		(((CASE WHEN c.wDrinkGrp = 0 OR e.wPointType <> 'WYNN_NONSHARE_POINT' THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) AS wBFDrinkShare,
		(((CASE WHEN c.wDrinkGrp = 1 AND e.wPointType = 'WYNN_NONSHARE_POINT' THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) ) AS wBFDrinkNonShare,
		0 AS wBFDrinkShareSettle,
		0 AS wBFDrinkNonShareSettle, 
		0 AS wBFDRinkShareToCash,
		0 AS wBFDRinkNonShareToCash, 
		CASE WHEN e.wPointType <> 'WYNN_NONSHARE_POINT' THEN 0 ELSE 1 END, 
		0 AS wSettleRID,
		'' AS wAllowToUse,
		c.wCurr AS wDrinkCurr,
		0 AS wGlobalUse, 
		1 AS wPointFxRate, 
		1 AS wDeductRatio,
		((CASE WHEN c.wDrinkGrp = 0 OR e.wPointType <> 'WYNN_NONSHARE_POINT' THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkShare_Org,
		((CASE WHEN c.wDrinkGrp = 1 AND e.wPointType = 'WYNN_NONSHARE_POINT' THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkNonShare_Org,
		sscps.wPriority AS wSettleSeqNo,
		cu.wFxRateDaily, 
		cu.wFxRateDivideDaily, 
		1 AS wCurFxRate_InHKD,
		1 AS wCurFxRateDivide_InHKD,
		ISNULL(e.wPointType,'') AS wPointType,
		(CASE WHEN e.wPointType ='TELEBET_POINT' THEN
				3
			WHEN e.wPointType ='MTHINT_POINT' THEN
				4
			WHEN e.wPointType ='WYNN_POINT' THEN
				7
			WHEN e.wPointType ='WYNN_NONSHARE_POINT' THEN
				7
			ELSE
				6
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
		AND sscps.wLocationGrp_Target = @pLocationGrp
		AND sscps.wCurrCode = e.wCurrCode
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
			ROUND((CASE WHEN c.wDrinkGrp = 0 OR e.wPointType <> 'WYNN_NONSHARE_POINT' THEN (ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) AS wBFDrinkShare,
			ROUND((CASE WHEN c.wDrinkGrp = 1 AND e.wPointType = 'WYNN_NONSHARE_POINT' THEN (ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0)) ELSE 0 END) , 4, 1) AS wBFDrinkNonShare,
			0 AS wBFDrinkShareSettle,
			0 AS wBFDrinkNonShareSettle, 
			0 AS wBFDRinkShareToCash,
			0 AS wBFDRinkNonShareToCash, 
			CASE WHEN e.wPointType <> 'WYNN_NONSHARE_POINT' THEN 0 ELSE c.wDrinkGrp END, 
			0 AS wSettleRID,
			'' AS wAllowToUse,
			sscps.wCurrCode AS wDrinkCurr, 
			1 AS wGlobalUse,
			curr.wFxRateDaily AS wPointFxRate, 
			sscps.wPointRatio AS wDeductRatio,
			((CASE WHEN c.wDrinkGrp = 0 OR e.wPointType <> 'WYNN_NONSHARE_POINT' THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkShare_Org,
			((CASE WHEN c.wDrinkGrp = 1 AND e.wPointType = 'WYNN_NONSHARE_POINT' THEN ISNULL(e.wInAmt,0) - ISNULL(e.wTotSetAmt,0) ELSE 0 END)) AS wBFDrinkNonShare_Org,
			sscps.wPriority AS wSettleSeqNo,
			1 AS wCurFxRate, 
			1 AS wCurFxRateDivide, 
			ISNULL(e.wPointType,''),
			(CASE WHEN e.wPointType ='TELEBET_POINT' THEN
					3
				WHEN e.wPointType ='MTHINT_POINT' THEN
					4
				WHEN e.wPointType ='WYNN_POINT' THEN
					7
				WHEN e.wPointType ='WYNN_NONSHARE_POINT' THEN
					7
				ELSE
					6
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
			AND sscps.wLocationGrp_Target = @pLocationGrp
			AND sscps.wCurrCode = e.wCurrCode
		WHERE 
			(m.wYear < @sYear OR (m.wYear = @sYear AND m.wMonth <= @sMonth))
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
	-- Get 可以即出既電投號碼
	-- 2019-05-27 加入Checking, E城未sync晒Rolling數既唔做得即出
	;WITH cteAdmissionID AS (
		SELECT trt.AdmissionID,
			SUM(ertd.wRolling) AS wCurRolling
		FROM SUNERP.dbo.TelebetTran tt
		INNER JOIN SUNERP.dbo.TelebetRollTran trt
			ON trt.AdmissionID = tt.AdmissionID
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wGuid = trt.UUID
				AND tt.AgentCodeIn = ertd.wAgentCodeIn
		WHERE tt.SysStatus = 'C'
			AND ertd.wAgentCodeIn = @pAgentCodeIn
		GROUP BY trt.AdmissionID
	)
	INSERT INTO #sInstantTelebetList ( AdmissionID )
	SELECT ca.AdmissionID
	FROM cteAdmissionID ca
	INNER JOIN SUNERP.dbo.TelebetGameHistBal tghb
		ON tghb.AdmissionID = ca.AdmissionID
	WHERE ca.wCurRolling = tghb.RollingAmt

	-- Get 好E投 B Play List
	INSERT INTO #sEasyBetBPlayLst( RowID, wCompNo, wRefNo, wSessionID, wBPlayAgentCodeIn, wCommRate, wSettleCommission ) 
	SELECT
		DISTINCT 
		bps.RowID, bps.wCompNo, bps.wRefNo, ett.wSessionID, bps.wBPlayAgentCodeIn, bps.wCommRate * 100, bps.wSettleCommission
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
	INNER JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = ett.wSessionID
	WHERE 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND ISNULL(bps.wSettleInstantTranNo,'') = ''
		AND bps.wType = 'MTHCOMM_EB'
		AND ebpt.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND ISNULL(ebptd.wCapitalType,'') IN ('C','CM', 'CC')) OR @pSettleType = 'MI')
		AND bps.wSettleCommission > 0

	-- Get E城 新Flow (**** 唔可以跟大B單拎轉碼數, 因為拎唔到其他場既數)
	INSERT INTO #sEasyBetV3Lst ( RowID, wCompNo, wRefNo, wSessionID, wBPlayAgentCodeIn, wCommRate, wSettleCommission)
	SELECT
		DISTINCT 
		bps.RowID, bps.wCompNo, bps.wRefNo, ttpti.AdmissionID, bps.wBPlayAgentCodeIn, bps.wCommRate * 100, bps.wSettleCommission
	FROM eBPlayTranSettle bps
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd
		ON ebptd.wBPlayTranRID = ebpt.RowID
		AND ebptd.wSeqNo = 1
	INNER JOIN SUNERP.dbo.TelebetTranPlayTypeInfo ttpti
		ON ttpti.PlayType = 'BPLAY'
		AND ttpti.RefNo = bps.wRefNo
	INNER JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = ttpti.AdmissionID
	WHERE 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND ISNULL(bps.wSettleInstantTranNo,'') = ''
		AND bps.wType = 'MTHCOMM'
		AND ebpt.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND ISNULL(ebptd.wCapitalType,'') IN ('C','CM', 'CC')) OR @pSettleType = 'MI')
		AND bps.wSettleCommission > 0


	-- Get Curr Month BPlay
	INSERT INTO #sBPlaySettleList
			( RowID, wBPlayTranRID, wType, wBPlayAgentCodeIn, wCompCommRate, wSettleCurrCode, wSourceCurrCode, wSettleCommission, wRefNo,
				wRollTranYearMth, wSettleInstantTranNo )
	SELECT
		DISTINCT
		bps.RowID, 
		ebpt.RowID AS wBPlayTranRID,
		bps.wType,
		bps.wBPlayAgentCodeIn,
		ebpt.wCompCommRate,
		bps.wSettleCurrCode,
		ebpt.wSourceCurrCode,
		bps.wSettleCommission,
		bps.wRefNo,
		bps.wRollTranYearMth,
		bps.wSettleInstantTranNo
	FROM eBPlayTranSettle bps WITH (NOLOCK)
	INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
		ON ebpt.RowID = ebptd.wBPlayTranRID
	INNER JOIN #sLocCompList slcl
		ON slcl.wCompNo = ebpt.wCompNo
	INNER JOIN #sSettleCommLst sscl
		ON sscl.wRefNo = ebpt.wRefNo
	LEFT JOIN #sEasyBetBPlayLst sebbpl 
		ON sebbpl.wRefNo = bps.wRefNo
	WHERE 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND ISNULL(bps.wSettleInstantTranNo,'') =''
		AND bps.wType IN ('MTHCOMM', 'POINTPAY')
		AND ebpt.wAgentCodeIn = @pAgentCodeIn
		AND sebbpl.wRefNo IS NULL
		AND ((@pSettleType = 'I' AND ISNULL(ebptd.wCapitalType,'') IN ('C','CM', 'CC')) OR @pSettleType = 'MI')
		AND bps.wSettleCommission <> 0


	-- Get Curr Month BPlay (LVLMTHCOMM)
	;WITH cteBPlaySettle AS (
		SELECT 
			DISTINCT
			ebpts.RowID,
			ebpts.wRefNo,
			ebpts.wType,
			ebpts.wBPlayAgentCodeIn
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN #sSettleCommLst sscl
			ON sscl.wRefNo = ebpts.wRefNo
		WHERE 
			ebpts.wRollTranYearMth = @sYear + @sMonth
			AND ISNULL(ebpts.wSettleInstantTranNo,'') =''
			AND ebpts.wType = 'LVLMTHCOMM'
			AND ebpts.wBPlayAgentCodeIn = @pAgentCodeIn
	)
	INSERT INTO #sBPlaySettleList
			( RowID, wBPlayTranRID, wType, wBPlayAgentCodeIn, wCompCommRate, wSettleCurrCode, wSourceCurrCode, wSettleCommission, wRefNo,
				wRollTranYearMth, wSettleInstantTranNo )
	SELECT				
		cbs.RowID, 
		ebpt.RowID AS wBPlayTranRID,
		cbs.wType,
		cbs.wBPlayAgentCodeIn,
		SUM(bps.wCommRate) AS wCompCommRate,
		bps.wSettleCurrCode,
		ebpt.wSourceCurrCode,
		SUM(bps.wSettleCommission) AS wSettleCommission,
		bps.wRefNo,
		bps.wRollTranYearMth,
		'' AS wSettleInstantTranNo
	FROM eBPlayTranSettle bps WITH (NOLOCK)
	INNER JOIN dbo.eBPlayTran ebpt WITH (NOLOCK)
		ON ebpt.wRefNo = bps.wRefNo
	INNER JOIN dbo.eBPlayTranDtl ebptd WITH (NOLOCK)
		ON ebpt.RowID = ebptd.wBPlayTranRID
	INNER JOIN cteBPlaySettle cbs
		ON cbs.wRefNo = bps.wRefNo
	LEFT JOIN #sEasyBetBPlayLst sebbpl 
		ON sebbpl.wRefNo = bps.wRefNo
	WHERE 
		bps.wRollTranYearMth = @sYear + @sMonth
		AND sebbpl.wRefNo IS NULL
		AND ((@pSettleType = 'I' AND ISNULL(ebptd.wCapitalType,'') IN ('C','CM', 'CC')) OR @pSettleType = 'MI')
		AND bps.wSettleCommission <> 0
		AND 
			((bps.wType = 'MTHCOMM' AND ISNULL(bps.wSettleInstantTranNo,'') <> '') OR
			(bps.wType = 'LVLMTHCOMM' AND bps.wBPlayAgentCodeIn = @pAgentCodeIn AND ISNULL(bps.wSettleInstantTranNo,'') = ''))
	GROUP BY 
		cbs.RowID,
        ebpt.RowID,
        cbs.wType,
        cbs.wBPlayAgentCodeIn,
        bps.wSettleCurrCode,
        ebpt.wSourceCurrCode,
        bps.wRefNo,
        bps.wRollTranYearMth

	/*
		OP#35780
		(JK840下線, 由AA844變做AA840)
		5000013343  AA844
		9000013335	AA840
		
	*/
	INSERT INTO #sInstant_BX_List
	(
	    wRefNo,
	    InstantCardCodeIn
	)	
	SELECT 
		DISTINCT
		bsl.wRefNo, 
		@sSecretInstantCodeIn 
	FROM #sBPlaySettleList bsl
	INNER JOIN dbo.eBPlayTran ebpt
		ON ebpt.wRefNo = bsl.wRefNo
	INNER JOIN dbo.eBPlayTranAgent ebpta
		ON ebpta.wBPlayTranRID = ebpt.RowID
	INNER JOIN dbo.mCompany mc
		ON mc.wCompNo = ebpt.wCompNo
	WHERE
		(
			(mc.wLocationGrp <> 'viet01' AND ebpta.wAgentCodeIn <> @sSecretInstantCodeIn) 
			OR 
			(mc.wLocationGrp = 'viet01' 
				AND 
				(
					(@sSecretInstantCodeIn = '5000013343' AND ebpta.wAgentCodeIn <> '9000013335')
					OR @sSecretInstantCodeIn <> '5000013343'
				)
				AND ebpta.wAgentCodeIn <> @sSecretInstantCodeIn
			)
		)
		AND ebpta.wRatio > 0
		AND ebpt.wIsSecretPlay = 'Y'
		

	-- Get 好E投BE新Flow List 
	INSERT INTO #sEasyBetNewFlowLst( wCompNo, wCageCodeIn, wSessionID, wYearMth, wAgentCodeIn, wSettleCurrCode, wCommRate, wSettleCommission ) 
	SELECT 
		e.wCompNo, e.wCageCodeIn, e.wSessionID, e.wYearMth, e.wAgentCodeIn, e.wSettleCurrCode, e.wCommRate, e.wSettleCommission
	FROM eTelebetTranSettle e
	INNER JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = e.wSessionID
	WHERE 
		e.wAgentCodeIn = @pAgentCodeIn
		AND e.wYearMth = @pYearMth
		AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
		AND ISNULL(e.wSettleInstantTranNo, '') = ''
		AND e.wSettleCommission > 0
		AND ((@pSettleType = 'I' AND e.wRollTypeCode In ('C', 'MI')) OR @pSettleType = 'MI')

	UNION ALL
        
	SELECT 
		tts.CompNo AS wCompNo, 
		tts.CageCodeIn AS wCageCodeIn, 
		tts.AdmissionID AS wSessionID, 
		tts.YearMth AS wYearMth, 
		tts.AgentCodeIn AS wAgentCodeIn, 
		tts.SettleCurrCode AS wSettleCurrCode, 
		tts.CommRate AS wCommRate, 
		tts.SettleCommission AS wSettleCommission
	FROM SUNERP.dbo.TelebetTranSettle tts
	INNER JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = tts.AdmissionID
	WHERE 
		tts.AgentCodeIn = @pAgentCodeIn
		AND tts.YearMth = @sYear + @sMonth
		AND tts.RecType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
		AND ISNULL(tts.SettleInstantTranNo, '') = ''
		AND (@pSettleType = 'MI' OR tts.RollTypeCode IN ('C', 'MI'))
		AND tts.RollingAmt > 0


	-- Get Agent All A數 Rolling
	-- E數都要睇電投號碼離場未
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		'N'
	FROM dbo.eRollTranDtl rd WITH (NOLOCK)				
	INNER JOIN dbo.eRollTran rt WITH (NOLOCK)
		ON rt.wTranNo = rd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) 
		ON rr.wReferRID = rd.RowID
	LEFT JOIN #sInstantTelebetList sitl
		ON sitl.AdmissionID = rt.wTelbSessionID
	INNER JOIN #sSettleCommLst scl 
		ON scl.wCompNo = rd.wCompNo 
		AND scl.wCurrCode = rd.wCurrCode 
		AND scl.wPlayType = ISNULL(rt.wPlayType,'') 
		AND scl.wChipCode = rt.wChipCode 
		AND scl.wShowType = rt.wShowType
		AND scl.wSettleCurrCode = rt.wSettleCurrCode
		AND scl.wRefNo = ''
		AND rt.wIsCheckOutSettle = 'N'
	WHERE 
		rd.wYear = @sYear 
		AND rd.wMonth = @sMonth
		AND rd.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND rd.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM dbo.eRollTranDtlForeign WITH (NOLOCK))
		AND ISNULL(rt.wShowType, '') IN ('', 'E')
		AND (ISNULL(rt.wTelbSessionID, 0) = 0 OR sitl.AdmissionID IS NOT NULL)
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		(CASE WHEN ISNULL(rt.wTelbSessionID,0) <= 0 THEN NULL ELSE rt.wTelbSessionID END)
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0

	-- Update返wIsEasyBet 
	;WITH cteEasyBet AS (
		SELECT DISTINCT ettieb.wSessionID 
		FROM dbo.eTelebetTranInfo_EasyBet ettieb
		WHERE 
			ettieb.wYearMth = @pYearMth
	)
	UPDATE sarl SET sarl.wIsEasyBet = 'Y'
	FROM #sAgentRollLst sarl
	INNER JOIN cteEasyBet ce
		ON ce.wSessionID = sarl.wTelbSessionID

	-- Get Agent All 舊BE Rolling
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		ISNULL(rt.wPlayType, '') AS wPlayType,
		ISNULL(rd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll,
		ISNULL(rd.wIsLocalCapital, 'N') AS wIsLocalCapital,
		rt.wRefNoBPlay,
		rd.wFxRate,
		rd.wFxRateChip, 
		rt.wTelbSessionID,
		'Y' AS wIsEasyBet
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
		AND scl.wSettleCurrCode = rt.wSettleCurrCode
		AND scl.wRefNo = ''
	INNER JOIN #sEasyBetBPlayLst sebbpl
		ON sebbpl.wCompNo = rt.wCompNo
		AND sebbpl.wSessionID = rt.wTelbSessionID
	WHERE 
		rd.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		rt.wTelbSessionID
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0

	-- Get Agent All 新BE (E城) Rolling (**** 唔可以跟大B單拎轉碼數, 因為拎唔到其他場既數)
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		ISNULL(rt.wPlayType, '') AS wPlayType,
		ISNULL(rd.wIsMthInterestRoll, 'N') AS wIsMthInterestRoll,
		ISNULL(rd.wIsLocalCapital, 'N') AS wIsLocalCapital,
		rt.wRefNoBPlay,
		rd.wFxRate,
		rd.wFxRateChip, 
		rt.wTelbSessionID,
		'N' AS wIsEasyBet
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
		AND scl.wSettleCurrCode = rt.wSettleCurrCode
		AND scl.wRefNo = rt.wRefNoBPlay
	INNER JOIN #sEasyBetV3Lst sebbpl
		ON sebbpl.wSessionID = rt.wTelbSessionID
		AND sebbpl.wRefNo = rt.wRefNoBPlay
	WHERE 
		rd.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		rt.wTelbSessionID
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0

	-- Get Agent All B, BX數 Rolling	
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		sbpsl.wSourceCurrCode,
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
		'N' AS wIsEasyBet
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
		AND scl.wSettleCurrCode = rt.wSettleCurrCode
		AND scl.wRefNo = rt.wRefNoBPlay
	INNER JOIN #sBPlaySettleList sbpsl
		ON sbpsl.wRefNo = rt.wRefNoBPlay
	WHERE 
		rd.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND ISNULL(rt.wShowType, '') IN ('B', 'BX')
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		sbpsl.wSourceCurrCode,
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
		(CASE WHEN ISNULL(rt.wTelbSessionID,0) <= 0 THEN NULL ELSE rt.wTelbSessionID END)
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0

	-- Get Agent All 新BE Rolling	
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		sebnfl.wSettleCurrCode,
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
		sebnfl.wSessionID AS wTelbSessionID,
		'Y' AS wIsEasyBet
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
		AND scl.wSettleCurrCode = rt.wSettleCurrCode
		AND scl.wRefNo = ''
	INNER JOIN #sEasyBetNewFlowLst sebnfl
		ON sebnfl.wSessionID = rt.wTelbSessionID
		AND sebnfl.wCompNo = rd.wCompNo
		AND sebnfl.wCageCodeIn = rd.wCageCodeIn
		AND sebnfl.wAgentCodeIn = rd.wAgentCodeIn
		AND sebnfl.wYearMth = rd.wYear + rd.wMonth
	WHERE 
		rd.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		sebnfl.wSettleCurrCode,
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
		sebnfl.wSessionID
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0

	-- Get Agent All 食下線BX數 Rolling	
	INSERT INTO #sAgentRollLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth, wRoll,
				wCommRate, wDrinkGrp, wDrinkRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay,
				wFxRate, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rt.wAgentCodeIn, 
		rd.wTranNo,
		rt.wChipCode,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		rd.wSettleInstantRefNo AS wRefNoBPlay,
		rd.wFxRate,
		rd.wFxRateChip, 
		(CASE WHEN ISNULL(rt.wTelbSessionID,0) <= 0 THEN NULL ELSE rt.wTelbSessionID END) AS wTelbSessionID,
		'N' AS wIsEasyBet
	FROM dbo.eRollTranDtl rd WITH (NOLOCK)				
	INNER JOIN dbo.eRollTran rt WITH (NOLOCK)
		ON rt.wTranNo = rd.wTranNo
	INNER JOIN dbo.eRollTranDtlRatio rr WITH (NOLOCK) 
		ON rr.wReferRID = rd.RowID
	left JOIN #sSettleCommLst scl 
		ON scl.wCompNo = rd.wCompNo 
		AND scl.wCurrCode = rd.wCurrCode 
		AND scl.wPlayType = ISNULL(rt.wPlayType,'') 
		AND scl.wChipCode = rt.wChipCode 
		AND scl.wShowType = rt.wShowType
		AND scl.wSettleCurrCode = rt.wSettleCurrCode
		AND scl.wRefNo = rd.wSettleInstantRefNo
	WHERE 
		rd.wYear = @sYear 
		AND rd.wMonth = @sMonth
		AND rd.wAgentCodeIn = @pAgentCodeIn
		AND ((@pSettleType = 'I' AND rr.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
		AND rd.wTranNo NOT IN (SELECT DISTINCT wTranNo FROM dbo.eRollTranDtlForeign WITH (NOLOCK))
		AND ISNULL(rt.wShowType, '') = 'BX'
		AND rt.wRefNoBPlay = ''
		AND rd.wSettleInstantRefNo <> ''
		AND ISNULL(rt.wProgramCentreRID, 0) = 0
	GROUP BY 
		rd.wCompNo, 
		rd.wCageCodeIn, 
		rd.wTranNo, 
		rt.wAgentCodeIn,
		rt.wCurrCode,
		rd.wSettleCurrCode,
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
		rd.wSettleInstantRefNo,
		rd.wFxRate, 		
		rd.wFxRateChip, 
		(CASE WHEN ISNULL(rt.wTelbSessionID,0) <= 0 THEN NULL ELSE rt.wTelbSessionID END)
	HAVING
		SUM(ISNULL(rr.wRollRatio,0)) <> 0


	-- Play A for All Location GROUP
	IF (@sHaveMthEnd = 'N') 
	BEGIN
		INSERT INTO #sRollList
				( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
					wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
					wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )			
		SELECT 
			arl.wCompNo, 
			arl.wCageCodeIn, 
			arl.wAgentCodeIn, 
			arl.wTranNo, 
			arl.wChipCode,
			arl.wCurrCode,
			arl.wSettleCurrCode,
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
			arl.wSettleCurrCode,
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

	-- 好E投 舊BE Rolling List
	TRUNCATE TABLE #sTmpRollList
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet)		
	SELECT 
		arl.wCompNo, 
		arl.wCageCodeIn, 
		sebbpl.wBPlayAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode,
		arl.wSettleCurrCode, 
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
		((ISNULL(arl.wShowType,'') IN ('B') AND sebbpl.wSettleCommission <> 0) OR ISNULL(arl.wShowType,'') = 'BX')
		AND ((@pSettleType = 'I' AND arl.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
	GROUP BY
		arl.wCompNo, 
		arl.wCageCodeIn, 
		sebbpl.wBPlayAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wSettleCurrCode, 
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
			b.wSettleCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate / 100) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wSettleCurrCode = e.wSettleCurrCode
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------

	IF ISNULL((SELECT COUNT(*) FROM #sTmpRollList WHERE wCommission_Other < 0),0) > 0
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wRefNoBPlay FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過好E投已結算B/BX數佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )			
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wSettleCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	


	-- E城 BE Rolling List
	TRUNCATE TABLE #sTmpRollList
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet, wRollCount)		
	SELECT 
		arl.wCompNo, 
		arl.wCageCodeIn, 
		sebbpl.wBPlayAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode,
		arl.wSettleCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling, 
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		arl.wCommRate, 
		sebbpl.wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll, 
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		sebbpl.wRefNo, 		
		MAX(arl.wFxRateChip) AS wFxRateChip, 
		arl.wTelbSessionID, 
		'N',
		ROW_NUMBER() OVER (PARTITION BY sebbpl.wRefNo ORDER BY arl.wCompNo)
	FROM #sEasyBetV3Lst sebbpl
	INNER JOIN #sAgentRollLst arl WITH (NOLOCK)
		ON arl.wTelbSessionID = sebbpl.wSessionID
		--AND arl.wCompNo = sebbpl.wCompNo	
		AND arl.wRefNoBPlay = sebbpl.wRefNo
	WHERE 
		ISNULL(arl.wShowType,'') = 'BE'
		AND ((@pSettleType = 'I' AND arl.wRollTypeCode IN ('C', 'MI')) OR @pSettleType = 'MI')
	GROUP BY
		arl.wCompNo, 
		arl.wCageCodeIn, 
		sebbpl.wBPlayAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode, 
		arl.wSettleCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		arl.wCommRate, 
		sebbpl.wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll, 
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		sebbpl.wRefNo, 
		arl.wTelbSessionID
	HAVING SUM(arl.wRoll) <> 0

	-- For e城, 計左Comm先
	UPDATE b
	SET wCommission_Agent = ROUND((b.wRolling * b.wCommRate), 0)
	FROM #sTmpRollList b

	UPDATE b
	SET wCommission_Other = wComm - wCommission_Agent
	FROM #sTmpRollList b
	

	DECLARE 
		@cRefNoBPlay	VARCHAR(15),
		@cMaxRollCount	INT,		
		@eTelbSessionID	INT,
		@eRefNoBPlay	VARCHAR(15),
		@eCommAgent		NUMERIC(18, 4),
		@eCommOther		NUMERIC(18, 4),
		@qRollCount		INT,
		@qRefNoBPlay	VARCHAR(15),
		@qTelbSessionID	INT,
		@qCommAgent		NUMERIC(18,4),
		@newCommAgent	NUMERIC(18,4),
		@newCommOther	NUMERIC(18,4)

	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wRefNoBPlay, MAX(wRollCount) as wMaxRollCount
		FROM #sTmpRollList
		WHERE
			wRollCount > 1
		GROUP BY wRefNoBPlay
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @cRefNoBPlay, @cMaxRollCount
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE sep_cursor CURSOR FOR
			SELECT wRefNoBPlay, wTelbSessionID, wCommission_Agent, wCommission_Other
			FROM #sTmpRollList
			WHERE 
				wRefNoBPlay = @cRefNoBPlay 
				AND wRollCount = 1
				AND wCommission_Other > 0
		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @eRefNoBPlay, @eTelbSessionID, @eCommAgent, @eCommOther
		WHILE @@FETCH_STATUS = 0
		BEGIN
			DECLARE comm_cursor CURSOR FOR
				SELECT strl.wRollCount, wRefNoBPlay, wTelbSessionID FROM #sTmpRollList strl
				WHERE 
					strl.wRollCount <> 1
					AND strl.wTelbSessionID = @eTelbSessionID
					AND strl.wRefNoBPlay = @eRefNoBPlay
			OPEN comm_cursor;
			FETCH NEXT FROM comm_cursor INTO @qRollCount, @qRefNoBPlay, @qTelbSessionID
			WHILE @@FETCH_STATUS = 0
			BEGIN
				SELECT @qCommAgent = strl.wCommission_Agent 
				FROM #sTmpRollList strl
				WHERE strl.wRollCount = @qRollCount
					AND strl.wTelbSessionID = @qTelbSessionID
					AND strl.wRefNoBPlay = @qRefNoBPlay

				IF (@qRollCount = @cMaxRollCount)
				BEGIN
					SET @newCommAgent = CASE WHEN @qCommAgent < @eCommOther THEN @qCommAgent ELSE @eCommOther END
					SET @eCommOther = CASE WHEN @qCommAgent < @eCommOther THEN @eCommOther - @qCommAgent ELSE 0 END
					
					UPDATE strl
					SET 
						strl.wCommission_Agent = @newCommAgent,
						strl.wCommission_Other = @eCommOther
					FROM #sTmpRollList strl
					WHERE strl.wRollCount = @qRollCount
						AND strl.wTelbSessionID = @qTelbSessionID
						AND strl.wRefNoBPlay = @qRefNoBPlay
				END
				ELSE 
				BEGIN
					SET @eCommOther = @eCommOther - @qCommAgent

					UPDATE strl
					SET 
						strl.wCommission_Other = @eCommOther
					FROM #sTmpRollList strl
					WHERE strl.wRollCount = @qRollCount
						AND strl.wTelbSessionID = @qTelbSessionID
						AND strl.wRefNoBPlay = @qRefNoBPlay
				END

			FETCH NEXT FROM comm_cursor INTO @qRollCount, @qRefNoBPlay, @qTelbSessionID
			END;
			CLOSE comm_cursor;
			DEALLOCATE comm_cursor;
			FETCH NEXT FROM sep_cursor INTO @eRefNoBPlay, @eTelbSessionID, @eCommAgent, @eCommOther
		END
		CLOSE sep_cursor;
		DEALLOCATE sep_cursor;
		FETCH NEXT FROM locdk_cursor INTO @cRefNoBPlay, @cMaxRollCount
	END
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	-----------------------------------------------------

	-- Update返計完既佣金
	UPDATE b
	SET b.wComm = wCommission_Agent
	FROM #sTmpRollList b

	IF ISNULL((SELECT COUNT(*) FROM #sTmpRollList WHERE wCommission_Other < 0),0) > 0
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wRefNoBPlay FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過好E投已結算B/BX數佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )			
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wSettleCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	



	-- 好E投新Flow Get Rolling (BE)
	TRUNCATE TABLE #sTmpRollList	
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet)
	SELECT 
		arl.wCompNo, 
		arl.wCageCodeIn, 
		ceb.wAgentCodeIn, 
		arl.wTranNo, 
		arl.wChipCode, 
		arl.wCurrCode,
		ceb.wSettleCurrCode, 
		arl.wCardCode, 
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling, 
		arl.wDrinkGrp, 
		arl.wDrinkRate,
		arl.wCommRate, 
		SUM(arl.wRoll) * arl.wCommRate AS wSettleCommission, 
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll,
		arl.wIsLocalCapital, 
		arl.wFxRate, 
		'' AS wRefNo, 
		MAX(arl.wFxRateChip) AS wFxRateChip, 
		ceb.wSessionID AS wTelbSessionID,
		'Y'
	FROM #sEasyBetNewFlowLst ceb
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
		ceb.wSettleCurrCode,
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
		ceb.wSessionID
	Having SUM(ISNULL(arl.wRoll,0)) <> 0
	
	
	-- Sum wCommission_Agent BY wTelbSessionID, 同一個電投no.同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wTelbSessionID AS wTelbSessionID,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate / 100) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wTelbSessionID,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wChipCode,
			b.wSettleCurrCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0, 1)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wTelbSessionID = e.wTelbSessionID
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wSettleCurrCode = e.wSettleCurrCode
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	IF ISNULL((SELECT COUNT(*) FROM #sTmpRollList WHERE wCommission_Other < 0),0) > 0
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + CAST(wTelbSessionID AS VARCHAR(15)) FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過好E投已結算佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wSettleCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	


	-- B Play / BX 偷食 Commission
	TRUNCATE TABLE #sTmpRollList
	;WITH cteBPlayPointPay AS (
		SELECT
			ebpts.wRefNo, ebpts.wBPlayAgentCodeIn, SUM(ebpts.wSettleDrink) AS wSettleDrink
		FROM dbo.eBPlayTranSettle ebpts
		INNER JOIN #sBPlaySettleList bps
			ON bps.wRefNo = ebpts.wRefNo
		WHERE
			ebpts.wType = 'POINTPAY'
		GROUP BY
			ebpts.wRefNo, ebpts.wBPlayAgentCodeIn
	),
	cteBPlayAgent AS (
		SELECT 
			cbs.wRefNo,
			ebpta.wAgentCodeIn 
		FROM #sBPlaySettleList cbs
		INNER JOIN dbo.eBPlayTranAgent ebpta
			ON ebpta.wBPlayTranRID = cbs.wBPlayTranRID
		WHERE
			ISNULL(ebpta.wAgentCodeIn,'') <> ''
			AND ebpta.wAgentCodeIn <> cbs.wBPlayAgentCodeIn
	)
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet, wAgentCodeIn_Share, wSettleDrink, wAgentCodeIn_Drink )
	SELECT
		arl.wCompNo, 
		arl.wCageCodeIn, 
		bps.wBPlayAgentCodeIn,
		arl.wTranNo,
		arl.wChipCode, 
		arl.wCurrCode, 
		bps.wSourceCurrCode,
		arl.wCardCode,
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling,
		arl.wDrinkGrp,
		arl.wDrinkRate,
		--bps.wCompCommRate,
		arl.wCommRate,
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
	FROM #sBPlaySettleList bps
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
		bps.wSourceCurrCode,
		arl.wCardCode,
		arl.wRollTypeCode,
		arl.wYearMth,
		arl.wDrinkGrp,
		arl.wDrinkRate,
		arl.wCommRate,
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
			b.wSettleCurrCode,
			b.wChipCode,
			b.wRollTypeCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode,
			b.wRollTypeCode
	)
	UPDATE e SET wCommission_Agent = ROUND(eg.wCommission_Agent_Sum, 0)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wSettleCurrCode = e.wSettleCurrCode
		AND eg.wChipCode = e.wChipCode
		AND eg.wRollTypeCode = e.wRollTypeCode


	;WITH cteBPlayCommSum AS (
		SELECT
			b.wRefNoBPlay AS wRefNo,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode,
			b.wRollTypeCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode,
			b.wRollTypeCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wSettleCurrCode = e.wSettleCurrCode
		AND eg.wChipCode = e.wChipCode
		AND eg.wRollTypeCode = e.wRollTypeCode
	-----------------------------------------------------

	IF EXISTS (SELECT wRefNoBPlay, SUM(wCommission_Other) AS wCommission_Other FROM #sTmpRollList
				GROUP BY wRefNoBPlay
				HAVING SUM(wCommission_Other) < 0)
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wRefNoBPlay FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過已結算B/BX數佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	;WITH cteBPlayComm AS (
		SELECT 
			DISTINCT
			wRefNoBPlay,
			wCageCodeIn, 
			wRollTypeCode,
			wCommission_Agent
		FROM #sTmpRollList
	),
	cteBPlayCommSum AS (
		SELECT 
			cp.wRefNoBPlay,
			cp.wRollTypeCode,
            SUM(cp.wCommission_Agent) AS wComm
		FROM cteBPlayComm cp
		GROUP BY 
			cp.wRefNoBPlay,
			cp.wRollTypeCode
	)
	UPDATE strl
	SET strl.wComm = ROUND(cb.wComm, 0)
	FROM #sTmpRollList strl
	INNER JOIN cteBPlayCommSum cb
		ON cb.wRefNoBPlay = strl.wRefNoBPlay
		AND cb.wRollTypeCode = strl.wRollTypeCode

	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet )
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wSettleCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet
	FROM #sTmpRollList strl	


	-- 上線偷食下線BX Commission
	TRUNCATE TABLE #sTmpRollList	
	INSERT INTO #sTmpRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet, wAgentCodeIn_Share, wSettleDrink, wAgentCodeIn_Drink )
	SELECT
		arl.wCompNo, 
		arl.wCageCodeIn, 
		bps.wBPlayAgentCodeIn,
		arl.wTranNo,
		arl.wChipCode, 
		arl.wCurrCode, 
		bps.wSourceCurrCode,
		arl.wCardCode,
		arl.wRollTypeCode,
		arl.wYearMth,
		SUM(arl.wRoll) AS wRolling,
		arl.wDrinkGrp,
		arl.wDrinkRate,
		--bps.wCompCommRate,
		arl.wCommRate,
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
		@pInstantCardCodeIn,
		0 AS wSettleDrink,
		NULL
	FROM #sBPlaySettleList bps
	INNER JOIN #sAgentRollLst arl WITH (NOLOCK)
		ON arl.wRefNoBPlay = bps.wRefNo
	WHERE	
		bps.wType IN ('LVLMTHCOMM')		
		AND arl.wShowType = 'BX'
	GROUP BY
		arl.wCompNo, 
		arl.wCageCodeIn, 
		bps.wBPlayAgentCodeIn,
		arl.wTranNo,
		arl.wChipCode, 
		arl.wCurrCode, 
		bps.wSourceCurrCode,
		arl.wCardCode,
		arl.wRollTypeCode,
		arl.wYearMth,
		arl.wDrinkGrp,
		arl.wDrinkRate,
		arl.wCommRate,
		bps.wSettleCommission,
		arl.wShowType, 
		arl.wPlayType, 
		arl.wIsMthInterestRoll,
		arl.wIsLocalCapital,
		arl.wFxRate,
		bps.wRefNo,
		arl.wTelbSessionID

	-- Sum wCommission_Agent BY BPlayRefNo, 同一張B單同一個wCommission_Other
	;WITH cteBPlayCommSum AS (
		SELECT
			b.wRefNoBPlay AS wRefNo,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode
	)
	UPDATE e SET wCommission_Agent = ROUND(eg.wCommission_Agent_Sum, 0)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wSettleCurrCode = e.wSettleCurrCode
		AND eg.wChipCode = e.wChipCode


	;WITH cteBPlayCommSum AS (
		SELECT
			b.wRefNoBPlay AS wRefNo,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode,
			SUM(b.wRolling * b.wCommRate) AS wCommission_Agent_Sum
		FROM #sTmpRollList b
		GROUP BY 
			b.wRefNoBPlay,
			b.wCompNo,
			b.wCageCodeIn,
			b.wCurrCode,
			b.wSettleCurrCode,
			b.wChipCode
	)
	UPDATE e SET wCommission_Other = ROUND(e.wComm - eg.wCommission_Agent_Sum, 0)
	FROM #sTmpRollList e
	INNER JOIN cteBPlayCommSum eg
		ON eg.wRefNo = e.wRefNoBPlay
		AND eg.wCompNo = e.wCompNo
		AND eg.wCageCodeIn = e.wCageCodeIn
		AND eg.wCurrCode = e.wCurrCode
		AND eg.wSettleCurrCode = e.wSettleCurrCode
		AND eg.wChipCode = e.wChipCode
	-----------------------------------------------------


	IF EXISTS (SELECT wRefNoBPlay, SUM(wCommission_Other) AS wCommission_Other FROM #sTmpRollList
				GROUP BY wRefNoBPlay
				HAVING SUM(wCommission_Other) < 0)
	BEGIN
		SET @sRtnStatus=''
		SELECT @sRtnStatus =COALESCE(@sRtnStatus + ',', '') + wRefNoBPlay FROM #sTmpRollList
		SET @sRtnStatus=(CASE WHEN LEFT(@sRtnStatus,1) = ',' THEN RIGHT(@sRtnStatus, LEN(@sRtnStatus)-1) ELSE @sRtnStatus END)
		SET @sRtnStatus = N'超過已結算B/BX數佣金: '+ @sRtnStatus
		GOTO ErrorHandle
	END

	;WITH cteBPlayComm AS (
		SELECT 
			wRefNoBPlay, 
			SUM(wCommission_Agent) AS wComm
		FROM #sTmpRollList
		GROUP BY wRefNoBPlay
	)
	UPDATE strl
	SET strl.wComm = ROUND(cb.wComm, 0)
	FROM #sTmpRollList strl
	INNER JOIN cteBPlayComm cb
		ON cb.wRefNoBPlay = strl.wRefNoBPlay


	-- Insert INTO #sRollList after checking
	INSERT #sRollList
			( wCompNo, wCageCodeIn, wAgentCodeIn, wTranNo, wChipCode, wCurrCode, wSettleCurrCode, wCardCode, wRollTypeCode, wYearMth,
				wRolling, wDrinkGrp, wDrinkRate, wCommRate, wComm, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital,
				wFxRate, wRefNoBPlay, wFxRateChip, wTelbSessionID, wIsEasyBet, wIsUpLvlBX )
	SELECT 
		strl.wCompNo, strl.wCageCodeIn, strl.wAgentCodeIn, strl.wTranNo, strl.wChipCode, strl.wCurrCode, strl.wSettleCurrCode, strl.wCardCode,
		strl.wRollTypeCode, strl.wYearMth, strl.wRolling, strl.wDrinkGrp, strl.wDrinkRate, strl.wCommRate, strl.wComm,
		strl.wShowType, strl.wPlayType, strl.wIsMthInterestRoll, strl.wIsLocalCapital, strl.wFxRate, strl.wRefNoBPlay,
		strl.wFxRateChip, strl.wTelbSessionID, strl.wIsEasyBet, 'Y'
	FROM #sTmpRollList strl	

	IF (@sTestMode = 'Y')
		SELECT '#sRollList', * FROM #sRollList srl
	

	-- #13 Check B Play Instant Card
	IF @pCreateRec = 'Y' AND ISNULL(@sBPlayCardCodeIn,'') = ''
			AND ISNULL((SELECT COUNT(*) FROM #sRollList WHERE wShowType IN ('B', 'BX') AND wComm <> 0), 0) > 0
	BEGIN
		SET @sRtnStatus = 'Missing  B Play Instant Card'
		GOTO ErrorHandle
	END

	/*
		#13.5 
		1. OP#43512 如即出佣金需要睇即出轉碼, 有$1新錢 (包括存卡新存款/開工帶黎新錢), 該條即出佣金當作新佣金 
		2. B數如果現金/現金碼入場 都係新佣金 
	*/
	IF @sStoreType = 'WIN_C'
	BEGIN

		DECLARE @sCashCount INT = 0
		;WITH cteBatchGuid AS (
			SELECT DISTINCT ercd.wBatchGuid 
			FROM #sRollList rt
			INNER JOIN dbo.eRollingCentreDtl ercd 
			ON rt.wTranNo = ercd.wRefNo
			AND ercd.wType = 'ROLLING' 
			AND ercd.wStatus <> 'L'
		)

		SELECT @sCashCount = COUNT(1) 
		FROM dbo.eRollingCentreDtl ercd 
		INNER JOIN cteBatchGuid erc
		ON erc.wBatchGuid = ercd.wBatchGuid
		WHERE ercd.wType IN ('CASH','ECHIP_B')
		AND ((wSourceType IN ('CASH','CASH_CHIP') AND ercd.wTranType = 'CS')
		OR (wSourceType IN ('STORE_C_N','STORE_CC_N','STORE_CH_N','WIN_R_N','WIN_C_N','WIN_N') AND ercd.wTranType = 'CR'))

		IF @sCashCount > 0 
		BEGIN
			SET @sStoreType = 'WIN_C_N'
		END
		ELSE IF EXISTS(
			SELECT 1 FROM dbo.eBPlayTran ebpt
			INNER JOIN dbo.eBPlayTranDtl ebptd
				ON ebptd.wBPlayTranRID = ebpt.RowID
			INNER JOIN #sRollList srl
				ON srl.wRefNoBPlay = ebpt.wRefNo
			WHERE ebptd.wCapitalType = 'C'
		)
		BEGIN
			SET @sStoreType = 'WIN_C_N'
		END
	END

	-- #14.0 放返最raw既rolling數去做紀錄
	INSERT INTO #sCommListDtlSum
			( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
				wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
				wDrinkRate, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleFxRate )
	SELECT 
		srl.wAgentCodeIn,
		'RD' AS wTranType,
		srl.wCompNo,
		srl.wCageCodeIn,
		srl.wRollTypeCode,
		srl.wPlayType,
		srl.wChipCode,
		cu.wCurr, 
		srl.wCardCode,
		srl.wShowType,
		srl.wRolling,
		ROUND(
			CASE WHEN srl.wShowType IN ('', 'E') THEN 
				srl.wRolling * srl.wCommRate * srl.wFxRateChip -- A數
			ELSE 
				CASE WHEN srl.wShowType IN ('B', 'BE', 'BX') THEN
					srl.wComm -- B數 / BX數
				ELSE
					0
				END
			END 
			/ ISNULL(cu.wFxRateDivideDaily, 1), 0) AS wComm,
		0 AS wCommCutOff,
		0 AS wCommDiff,
		0 AS wExpDeduct,
		0 AS wBFExpDeduct,
		CAST(srl.wTranNo AS BIGINT) AS wReferRID,
		srl.wIsMthInterestRoll,
		srl.wIsLocalCapital,
		cu.wFxRate,
		srl.wRefNoBPlay,
		0,
		'',
		0,
		srl.wCommRate,
		srl.wDrinkRate,
		srl.wFxRateChip,
		srl.wTelbSessionID,
		srl.wSettleCurrCode,
		0 AS wSettleFxRate
	FROM #sRollList srl
	LEFT JOIN #sCurrList cu 
		ON cu.wCurr = srl.wCurrCode 
		AND cu.wToCurr = srl.wSettleCurrCode

	-- update wCommOrg, wCommDtlOrg, round wComm
	UPDATE sclds SET sclds.wCommOrg = wComm, sclds.wCommDtlOrg = wComm, sclds.wComm = ROUND(sclds.wComm, 0)
	FROM #sCommListDtlSum sclds
	WHERE sclds.wTranType = 'RD'

	-- #14 Set Comm Detail List
	;WITH cteBPlayMinCage AS (
		SELECT 
			DISTINCT
			srl.wRefNoBPlay, 
			ebpt.wCageCodeIn
		FROM #sRollList srl
		INNER JOIN dbo.eBPlayTran ebpt
			ON ebpt.wRefNo = srl.wRefNoBPlay
		WHERE 
			srl.wRefNoBPlay <> ''		
	)
	INSERT INTO #sCommListDtl
			( wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wChipCode, wCurrCode, wCardCode, wRollTypeCode,
				wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wRolling, wCommRate, wDrinkRate, wCommOrg,
				wDrinkShareOrg, wDrinkNonShareOrg, wComm, wDrinkShare, wDrinkNonShare, wDrinkGrp, wSettleCurrCode,
				wFxRateCurrToHKD, wFxRateDivideCurrToHKD, wPlayType, wShowType, wComm_A_Play,
				wComm_B_Play, wComm_BX_Play, wCommCurrToLocal_Org, wComm_A_Play_Org, wComm_B_Play_Org, wComm_BX_Play_Org,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID )
	SELECT 
		r.wCompNo, 
		CASE WHEN (r.wRefNoBPlay = '' OR r.wShowType = 'BE') THEN r.wCageCodeIn ELSE ISNULL(bpmc.wCageCodeIn, r.wCageCodeIn) END, 
		r.wAgentCodeIn, 
		r.wAgentCodeIn, 
		r.wChipCode, 
		r.wCurrCode, 
		r.wCardCode,
		r.wRollTypeCode,
		@sLocationCurrCode AS wCurrCodeLocal,
		MAX(ISNULL((CASE WHEN r.wCurrCode = @sLocationCurrCode THEN 1 ELSE cu.wFxRateDaily END),1)) AS wFxRateCurrToLocal,
		MAX(ISNULL((CASE WHEN r.wCurrCode = @sLocationCurrCode THEN 1 ELSE cu.wFxRateDivideDaily END),1)) AS wFxRateDivideCurrToLocal,
		SUM(r.wRolling), 
		MAX(ISNULL(r.wCommRate,0)) AS wCommRate, 		 
		MAX(ISNULL(r.wDrinkRate,0)) AS wDrinkRate,		
		CASE WHEN r.wShowType IN ('', 'E') THEN SUM(r.wRolling * r.wCommRate * r.wFxRateChip) ELSE MAX(r.wComm) END AS wCommOrg,
		SUM(CASE WHEN (r.wDrinkGrp = 0 OR @sAgentPointType = 'NORMAL') AND @pHavePoint = 'Y' THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) AS wDrinkShareOrg,
		SUM(CASE WHEN (r.wDrinkGrp = 1 AND @sAgentPointType = 'WYNN') AND @pHavePoint = 'Y' THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) AS wDrinkNonShareOrg,
		ROUND(CASE WHEN r.wShowType IN ('', 'E') THEN SUM(r.wRolling * r.wCommRate * r.wFxRateChip) ELSE MAX(r.wComm) END / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm,
		ROUND(SUM(CASE WHEN (r.wDrinkGrp = 0 OR @sAgentPointType = 'NORMAL') AND @pHavePoint = 'Y' THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) 
			* ISNULL(MAX(cu.wFxRateDaily), 1) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wDrinkShare,
		ROUND(SUM(CASE WHEN (r.wDrinkGrp = 1 AND @sAgentPointType = 'WYNN') AND @pHavePoint = 'Y' THEN r.wRolling * r.wDrinkRate * r.wFxRateChip ELSE 0 END) 
			* ISNULL(MAX(cu.wFxRateDaily), 1) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wDrinkNonShare,
		r.wDrinkGrp,
		r.wSettleCurrCode, 
		ISNULL(CASE WHEN r.wIsLocalCapital = 'Y' THEN isnull(max(cu.wFxRateDaily),1) ELSE isnull(max(cu.wFxRate),1) END, 1) AS wFxRateCurrToHKD, 
		ISNULL(CASE WHEN r.wIsLocalCapital = 'Y' THEN isnull(max(cu.wFxRateDivideDaily),1) ELSE isnull(max(cu.wFxRateDivide),1) END, 1) AS wFxRateDivideCurrToHKD, 
		r.wPlayType, 
		r.wShowType,

		ROUND(SUM(CASE WHEN r.wShowType IN ('', 'E') THEN r.wRolling * r.wCommRate * r.wFxRateChip ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm_A_Play,
		ROUND(CASE WHEN r.wShowType IN ('B', 'BE') THEN MAX(r.wComm) ELSE 0 END / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm_B_Play,
		ROUND(SUM(CASE WHEN r.wShowType = 'BX' THEN r.wComm ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1), 0) AS wComm_BX_Play,
		CASE WHEN r.wShowType IN ('', 'E') THEN SUM(r.wRolling * r.wCommRate * r.wFxRateChip) ELSE MAX(r.wComm) END / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wCommCurrToLocal_Org,
		SUM(CASE WHEN r.wShowType IN ('', 'E') THEN r.wRolling * r.wCommRate * r.wFxRateChip ELSE 0 END) / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wComm_A_Play_Org,
		CASE WHEN r.wShowType IN ('B', 'BE') THEN MAX(r.wComm) ELSE 0 END / ISNULL(MAX(cu.wFxRateDivideDaily), 1) AS wComm_B_Play_Org,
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
		AND cu.wToCurr = r.wSettleCurrCode
	LEFT JOIN cteBPlayMinCage bpmc
		ON bpmc.wRefNoBPlay = r.wRefNoBPlay
	GROUP BY 
		r.wCompNo, 
		CASE WHEN (r.wRefNoBPlay = '' OR r.wShowType = 'BE') THEN r.wCageCodeIn ELSE ISNULL(bpmc.wCageCodeIn, r.wCageCodeIn) END, 
		r.wAgentCodeIn, 
		r.wCurrCode,
		r.wSettleCurrCode, 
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
	HAVING SUM(r.wRolling) <> 0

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

	-- Temp
	---------------------------------------------------------------------------------
	-- Add Record which have (BF Drink, Exp) but no Rolling
	--IF (@pMode <> '')
	--BEGIN
	--	;WITH cteAgent AS (
	--		SELECT 
	--			DISTINCT wCompNo, wCageCodeIn, wAgentCodeIn 
	--		FROM #sBFDrinkList
	--		UNION ALL
	--		SELECT 
	--			DISTINCT wCompNo, wCageCodeIn, wAgentCodeIn 
	--		FROM #sExpList
	--	)
	--	INSERT INTO #sCommList 
	--		(wCompNo, wCageCodeIn, wAgentCodeIn, wChipCode, wCurrCode, wCardCode, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal,
	--		wRolling, wCommOrg, wDrinkShareOrg, wDrinkNonShareOrg, wComm, wDrinkShare,wDrinkNonShare, wCommExpSettle,	
	--		wCommBFExpSettle, wCommPenaltySettle, wDrinkShareSettle, wDrinkNonShareSettle, wDrinkShare_NegativeRemain, wDrinkNonShare_NegativeRemain,
 --   		wDrinkToCash, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod, wDrinkGrp, wAllowToUse,
	--		wCommCurrToLocal_Org, wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wFxRateChip, wTelbSessionID)
	--	SELECT 
	--		b.wCompNo, 
	--		b.wCageCodeIn, 
	--		b.wAgentCodeIn, 
	--		'' AS wChipCode, 
	--		@sLocationCurrCode AS wCurrCode, 
	--		'' AS wCardCode,
	--		@sLocationCurrCode AS wCurrCodeLocal, 
	--		1 AS wFxRateCurrToLocal, 
	--		1 AS wFxRateDivideCurrToLocal,
	--		0 AS wRolling, 0 AS wCommOrg, 0 AS wDrinkShareOrg, 0 AS wDrinkNonShareOrg,
	--		0 AS wComm, 0 AS wDrinkShare, 0 AS wDrinkNonShare,
	--		0 AS wCommExpSettle, 0 AS wCommBFExpSettle, 0 AS wCommPenaltySettle,
	--		0 AS wDrinkShareSettle, 0 AS wDrinkNonShareSettle,
	--		0 AS wDrinkShare_NegativeRemain, 0 AS wDrinkNonShare_NegativeRemain,
	--		0 AS wDrinkToCash, 
	--		'' AS wDrinkShareExpirePeriod, 
	--		'' AS wDrinkNonShareExpirePeriod,
	--		0 AS wDrinkGrp, 
	--		'' AS wAllowToUse,
	--		0 AS wCommCurrToLocal_Org,
	--		'N' AS wIsMthInterestRoll,
	--		'N' AS wIsLocalCapital,
	--		0 AS wFxRateRoll,
	--		'' AS wRefNoBPlay,
	--		1 AS wFxRateChip,
	--		NULL AS wTelbSessionID
	--	FROM cteAgent b			
	--	INNER JOIN #sCommList r 
	--		ON r.wAgentCodeIn = b.wAgentCodeIn
	--END

	----------------------------------------------------------
	-- #15 地區扣減先後次序:  Macau > Philiplines > Australia > Korea
	---------------------------------------------------------
	DECLARE 
		@slocLocationGrp_Source		VARCHAR(15), 
		@slocLocationGrp_Target		VARCHAR(15),
		@slocCurrCode				VARCHAR(3),
		@slocPriority				INT, 		
		@slocPointRatio				NUMERIC(18, 4)


	--------------------------------------------------------------------------------------
	/***************************************************
	Step 01 -> negative Card Expense Clear positive card Expense
	****************************************************/
	-- Process  negative Card Expense Clear positive card Expense
	DECLARE 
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
					@sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sGExpShareRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sGExpShareRemain >= ((@sExpShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (((@sExpShare * -1) / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sGExpRid;
						--SELECT 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = @sGExpShareRemain - ((@sExpShare / @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sGExpShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShareRemain * -1) WHERE wRID = @sGExpRid;
						--SELECT 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = 0;
					END
				END
				---
				IF (@sGExpNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sGExpNonShareRemain >= ((@sExpNonShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (((@sExpNonShare * -1) / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sGExpRid;
						--SELECT 3, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = @sGExpNonShareRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sGExpNonShareRemain * @sGFxRate) * @sGDeductRatio)  WHERE wRID = @sExpRid;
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
	Step 02 -> free expense (same AS Drink) - normal expense (IF free expense remain, THEN change to drink)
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
					TOP 1 @sGFxRate = wFxRateDivideDaily  
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sGExpShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF ( @sGExpShareRemain >= ( ( @sExpShare / @sGFxRate ) / @sGDeductRatio ) )
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare	WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sExpShare * -1 ) / @sGFxRate / @sGDeductRatio) WHERE	wRID = @sGExpRid;
						--SELECT 1, @sExpShare, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = @sGExpShareRemain - ( ( @sExpShare / @sGFxRate ) / @sGDeductRatio );
					END;
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sGExpShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShareRemain * -1) WHERE wRID = @sGExpRid;
						--SELECT 2, @sGExpShareRemain, @sGExpRid, @sGExpDrinkGrp, @sGExpCompNo
						SET @sGExpShareRemain = 0;
					END;
				END
				---
				IF (@sGExpNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF ( @sGExpNonShareRemain >= ((@sExpNonShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (((@sExpNonShare * -1) / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sGExpRid;
						--SELECT 3, @sGExpNonShareRemain, @sGExpCompNo
						SET @sGExpNonShareRemain = @sGExpNonShareRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
					END;
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sGExpNonShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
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
	DECLARE 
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
		@sBFDrinkDeductRatio				NUMERIC(18, 4),
		@sBFPointType						VARCHAR(20)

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
				b.wCurrCode,
				b.wPointType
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
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					(e.wBFExpNonShare - e.wBFExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM
					#sBFExp e
				WHERE
					ROUND(e.wBFExp - e.wBFExpSettle,0) > 0
					AND ISNULL(e.wExpGroup,'') = ''
					AND e.wAgentCodeIn = @sBfDrinkAgentCodeIn 
					AND wDrinkGrp = @sBfDrinkGrp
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
					TOP 1 @sGFxRate = wFxRateDivideDaily
				FROM #sCurrList
				WHERE
					wCurr = @sGExpCurrCode
					AND wToCurr = @sGCurrCode;

				SET @sGDeductRatio = @slocPointRatio;


				IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sBfDrinkShareRemain >= ((@sExpShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;
						SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - ((@sExpShare / @sGFxRate) / @sGDeductRatio)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT 
							'BFExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare / @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,  
							@sExpShare,  
							0,
							@sBFPointType
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + ((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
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
							((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio),
							0,
							@sBFPointType

						SET @sBfDrinkShareRemain = 0;
					END
				END
				---
				IF (@sBFDrinkNonShareRemain > 0 And @sExpNonShare > 0)
				BEGIN

					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpNonShareSettle = wBFExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) WHERE wRID = @sBfDrinkRid;
						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'BFExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare / @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare,
							@sBFPointType
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpNonShareSettle = wBFExpNonShareSettle + ((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;
						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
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
							((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio),
							@sBFPointType
						
						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE bfexp_cursor;
			DEALLOCATE bfexp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode, @sBFPointType
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	-- UPDATE Settled Expense
	UPDATE #sBFExp SET wBFExpSettle = (wBFExpShareSettle + wBFExpNonShareSettle)


	/***************************************************
	-- Step 02.2 -> Use Free Exp - 去扣 >> 前欠消費(Normal BF Expense)
	****************************************************/
	DECLARE 
		@sNegExpShareRemain					NUMERIC(18,4), 
		@sNegExpNonShareRemain				NUMERIC(18,4),
		@sNegExpShare						NUMERIC(18,4), 
		@sNegExpNonShare					NUMERIC(18,4),
		@sNegExpAgentCodeIn					VARCHAR(14),
		@sNegExpDrinkGrp					INT, 
		@sNegExpRid							BIGINT,
		@sNegExpCompNo						INT, 
		@sNegExpCageCodeIn					VARCHAR(14)


	DECLARE locdk_cursor CURSOR FOR
		SELECT
			wLocationGrp_Source, wLocationGrp_Target, wCurrCode, wPriority, wPointRatio
		FROM #sSettleCurrPrioritySet
		WHERE
			wType = 'POINT'
		ORDER BY  wPriority
	OPEN locdk_cursor;
	FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocPointRatio
	WHILE @@FETCH_STATUS = 0
	BEGIN
		DECLARE bfdk_cursor CURSOR FOR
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
			FROM #sExpList b				
			WHERE 
				b.wFreeExp = 'Y' 
				AND wExpGroup != 'UOE' 
				AND ROUND(b.wExpShare + b.wExpNonShare- b.wExpShareSettle - b.wExpNonShareSettle, 0) < 0
				AND b.wLocationGrp = @slocLocationGrp_Source
		OPEN bfdk_cursor;
		FETCH NEXT FROM bfdk_cursor INTO @sNegExpRid, @sNegExpCompNo, @sNegExpCageCodeIn, @sNegExpAgentCodeIn, @sNegExpShare, @sNegExpNonShare, @sNegExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		WHILE @@FETCH_STATUS = 0
		BEGIN
			Set @sNegExpShareRemain = @sNegExpShare;
			Set @sNegExpNonShareRemain = @sNegExpNonShare;

			DECLARE bfexp_cursor CURSOR FOR

				SELECT
					e.wRID, 
					e.wCompNo, 
					e.wCageCodeIn,
					e.wAgentCodeIn,
					(e.wBFExpShare - e.wBFExpShareSettle),
					(e.wBFExpNonShare - e.wBFExpNonShareSettle),
					e.wDrinkGrp, 
					e.wLocationGrp, 
					e.wCurrCode
				FROM
					#sBFExp e
				WHERE
					ROUND(e.wBFExp - e.wBFExpSettle,0) > 0
					AND ISNULL(e.wExpGroup,'') = ''
					AND e.wAgentCodeIn = @sNegExpAgentCodeIn 
					AND wDrinkGrp = @sNegExpDrinkGrp
				ORDER BY
					wDeductPriority
			OPEN bfexp_cursor;
			FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			WHILE @@FETCH_STATUS = 0
			BEGIN
				IF (@sNegExpShareRemain + @sNegExpNonShareRemain = 0) BREAK;

				-- Convert 欠前消費's CurrCode ----> BF's CurrCode 去比較 是否足夠扣
				Select 
					TOP 1 @sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode

				IF (@sNegExpShareRemain < 0 And @sExpShare > 0)
				BEGIN
					IF ((@sNegExpShareRemain * -1) >= (@sExpShare / @sGFxRate))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sExpShare / @sGFxRate) WHERE wRID = @sNegExpRid;
						SET @sNegExpShareRemain = @sNegExpShareRemain - (@sExpShare / @sGFxRate)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
							wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT 
							'BFExpDeductByExp', 
							@sNegExpRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							(@sExpShare / @sGFxRate), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							1, 
							@sGExpCurrCode, 
							@sExpShare, 
							0, 
							''
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle - (@sNegExpShareRemain * @sGFxRate) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sNegExpShareRemain WHERE wRID = @sNegExpRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
							wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT 
							'BFExpDeductByExp', 
							@sNegExpRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sNegExpShareRemain * -1, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							1, 
							@sGExpCurrCode, 
							(@sNegExpShareRemain * @sGFxRate * -1),
							0, 
							''

						SET @sNegExpShareRemain = 0;
					END
				END
				---
				IF (@sNegExpNonShareRemain < 0 And @sExpNonShare > 0)
				BEGIN

					IF (@sNegExpNonShareRemain <= (@sExpNonShare / @sGFxRate))
					BEGIN
						UPDATE #sBFExp SET wBFExpNonShareSettle = wBFExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (@sExpNonShare / @sGFxRate) WHERE wRID = @sNegExpRid;
						SET @sNegExpNonShareRemain = @sNegExpNonShareRemain - (@sExpNonShare / @sGFxRate);
						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
							wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT 
							'BFExpDeductByExp', 
							@sNegExpRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							(@sExpNonShare / @sGFxRate),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							1, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare,
							''
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpNonShareSettle = wBFExpNonShareSettle - (@sNegExpNonShareRemain * @sGFxRate) WHERE wRID = @sExpRid;
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sNegExpNonShareRemain WHERE wRID = @sNegExpRid;
						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,
							wSettleRID, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT 
							'BFExpDeductByExp', 
							@sNegExpRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							@sNegExpNonShareRemain * -1,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							1, 
							@sGExpCurrCode, 
							0, 
							(@sNegExpNonShareRemain * @sGFxRate * -1),
							''

						SET @sNegExpNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM bfexp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE bfexp_cursor;
			DEALLOCATE bfexp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sNegExpRid, @sNegExpCompNo, @sNegExpCageCodeIn, @sNegExpAgentCodeIn, @sNegExpShare, @sNegExpNonShare, @sNegExpDrinkGrp, @sGLocationGrp, @sGCurrCode
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocCurrCode, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	update #sBFExp set wBFExpSettle=(wBFExpShareSettle+wBFExpNonShareSettle)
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
			b.wDrinkGrp,
			b.wPointType
		FROM #sBFDrinkList b 
		INNER JOIN cteExp e 
			ON e.wAgentCodeIn = b.wAgentCodeIn 
			AND e.wDrinkGrp=b.wDrinkGrp
		WHERE 
			ROUND(b.wBFDrinkShare + b.wBFDrinkNonShare - b.wBFDrinkShareSettle - b.wBFDrinkNonShareSettle,0) > 0
		ORDER BY 
			b.wGlobalUse, b.wExpirePeriod, b.wSettleSeqNo, b.wPointTypeSeqNo
	OPEN bfdk_cursor;
	FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFPointType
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
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFPointType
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
				b.wCurrCode,
				b.wPointType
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
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					@sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio=@slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);
				
				IF (@sBFDrinkShareRemain > 0 And @sExpShare > 0)
				BEGIN
					IF (@sBfDrinkShareRemain >= ((@sExpShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;
						SET @sBfDrinkShareRemain = @sBfDrinkShareRemain - ((@sExpShare / @sGFxRate) / @sGDeductRatio)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare / @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							@sExpShare,  
							0,
							@sBFPointType
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBfDrinkShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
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
							((@sBfDrinkShareRemain * @sGFxRate) * @sGDeductRatio),  
							0,
							@sBFPointType

						SET @sBfDrinkShareRemain = 0;
					END
				END
				---
				IF (@sBFDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + ((@sExpNonShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpDeductByDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare / @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare,
							@sBFPointType

						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkNonShareSettle = wBFDrinkNonShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID,wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount,	wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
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
							((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio),
							@sBFPointType

						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkShare, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode, @sBFPointType
		END;
		CLOSE bfdk_cursor;
		DEALLOCATE bfdk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;


	----------------------------------------------
	-- Step 03.2 -> deduct Non-Share Expense BY BF Share-Drink IF nothing BF Non-Shrink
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
				b.wCurrCode,
				b.wPointType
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
		FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					TOP 1 @sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sBFDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sBFDrinkNonShareRemain >= ((@sExpNonShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + ((@sExpNonShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpDedByBFShareDrink', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpNonShare / @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare,
							@sBFPointType

						SET @sBFDrinkNonShareRemain = @sBFDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sBFDrinkNonShareRemain WHERE wRID = @sBfDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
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
							((@sBFDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio),
							@sBFPointType


						SET @sBFDrinkNonShareRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpNonShare, @sExpDrinkGrp, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM bfdk_cursor INTO @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sBfDrinkAgentCodeIn, @sBfDrinkNonShare, @sBfDrinkGrp, @sBFDrinkFxRate, @sBFDrinkDeductRatio, @sGLocationGrp, @sGCurrCode, @sBFPointType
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
	DECLARE 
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
					TOP 1 @sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode

				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sDrinkShareRemain >= ((@sExpShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + ((@sExpShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sDrinkRid;
						SET @sDrinkShareRemain = @sDrinkShareRemain - ((@sExpShare / @sGFxRate) / @sGDeductRatio)

						-- add Detail Settlement List (Current Drink)
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							((@sExpShare / @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							@sExpShare, 
							0,
							''
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + @sDrinkShareRemain WHERE wRID = @sDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							@sDrinkShareRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							((@sDrinkShareRemain * @sGFxRate) * @sGDeductRatio), 
							0,
							''

						SET @sDrinkShareRemain = 0;
					END
				END
				---
				IF (@sDrinkNonShareRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sDrinkNonShareRemain >= (@sExpNonShare / @sGFxRate / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + ((@sExpNonShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sDrinkRid;

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpDedByCurDrink', 
							@sDrinkRid, 
							@sGLocationGrp, 
							@sGCurrCode, 
							0, 
							((@sExpNonShare / @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0,  
							@sExpNonShare,
							''

						SET @sDrinkNonShareRemain = @sDrinkNonShareRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + ((@sDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle  + @sDrinkNonShareRemain WHERE wRID = @sDrinkRid;

						-- add Detail Settlement List (Curr Drink)
						INSERT INTO #sExpSettleDtlList 
							(wType, wRefRID,wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
							wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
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
							((@sDrinkNonShareRemain * @sGFxRate) * @sGDeductRatio),
							''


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
	----- IF have free expense THEN clear (no remain free expense can change to drink at Instant Settle)
	--2020-06-23 OP#29498 佣金設定優化 (跟貨幣), eSettleItemSet改爲eSettleItemSetV2,  去掉wChipCode，wPlayType這兩個Field
	INSERT INTO #sSettleSet	(wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkPeriod, wDrinkStatus)		
	SELECT 
		s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, MAX(s.wDrinkPeriod), MAX(s.wDrinkStatus)
	FROM #sCommList c 
	INNER JOIN eSettleItemSet s 
		ON s.wCompNo = c.wCompNo 
		AND s.wCageCodeIn = c.wCageCodeIn 
		AND s.wAgentCodeIn = c.wAgentCodeIn
	WHERE 
		s.wRollTypeCode = 'C' 
		AND s.wType = 'I' 
		AND s.wDrinkStatus = 'C'
		AND (wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth)) 
	GROUP BY 
		s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn
	
	UNION ALL
    
	SELECT 
		s.wCompNo, s.wCageCodeIn, '', MAX(wDrinkPeriod), 'O' 
	FROM eSettleItemSet s
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo = s.wCompNo 
		AND lc.wCageCodeIn = s.wCageCodeIn
	WHERE 
		s.wRollTypeCode ='C' 
		AND s.wType = 'D'
		AND (wEffectYearMth <= @pYearMth AND (wExpireYearMth = '' OR wExpireYearMth >= @pYearMth)) 
		AND wLineGrp = @pLineGrp					
	GROUP BY 
		s.wCompNo, s.wCageCodeIn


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


	---	Apply Default Setting which have individual Setting (for Current Month Drink)
	UPDATE c 
	SET wDrinkShareExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH,
				(CASE WHEN s.wDrinkPeriod IN (0) THEN 0 ELSE s.wDrinkPeriod END),
				CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
	FROM #sSettleSet s 
	INNER JOIN #sCommList c 
		ON c.wCompNo = s.wCompNo 
		AND c.wCageCodeIn = s.wCageCodeIn -- #1
	WHERE 
		s.wAgentCodeIn != ''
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
		s.wAgentCodeIn != '' 
		AND c.wDrinkNonShareExpirePeriod = ''
		And c.wDrinkNonShare > 0

	-- 當月積分, DrinkGrp = 1, need update defauld CurMonth+1
	UPDATE scl
	SET scl.wDrinkNonShareExpirePeriod = CONVERT(VARCHAR(6), DATEADD(MONTH, 1, CONVERT(DATETIME, @sYear + @sMonth + '01')), 112)
	FROM #sCommList scl
	WHERE 
		scl.wDrinkNonShareExpirePeriod = ''
		And scl.wDrinkNonShare > 0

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
		s.wAgentCodeIn = ''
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
		s.wAgentCodeIn = '' 
		AND c.wDrinkNonShareExpirePeriod = ''
		And c.wDrinkNonShare > 0

	---------------------------------------------------------------------------------
	/***************************************************
	step 06 -> check (Free Expense + BF Drink + current) > card expense  OR NOT (Create Compare List)
			  Rule 1: IF total drink < card expense, THEN (total drink * 0.8)
			  Rule 2: IF total drink >= card expense, THEN (card expense / 0.8)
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
	

	-- Delete IF no Drink OR no Exp
	DELETE #sDrinkCompareList WHERE (wFreeExp = 0 AND wBFDrink = 0 AND wCurDrink = 0) OR wCardExp=0
	-- Use Converted Drink - Converted Card Exp, IF IS Card Exp Rule AND Diff <0 THEN drink * 0.8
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

	--Rule 2: IF total drink >= card expense, THEN (card expense / 0.8)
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
	DECLARE 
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
					c.wCurrCode,
					'' AS wPointType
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
					c.wCurrCode,
					c.wPointType
				FROM
					#sBFDrinkList c
				WHERE
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) > 0 					
					AND c.wDrinkGrp = 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
			)
			SELECT
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode, cteTran.wPointType
			FROM
				cteTran
			ORDER BY
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					@sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card BF Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								@sGExpShare, 
								0,
								@sBFPointType
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								@sBFPointType
						END
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio)
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp,
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								@sBFPointType
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + (@sDrinkShareRemain) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								@sDrinkShareRemain, 
								0,
								@sGExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								@sBFPointType
						END

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					((c.wExpShare - c.wExpShareSettle) * -1) AS wDrinkShare, 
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
					TOP 1 @sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card BF Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								''
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByCurDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp, 
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								''
						END
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio)

					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType='FREECARDEXP'
						BEGIN
							UPDATE #sBFExp SET wBFExpShareSettle = wBFExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								''
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardBFExpByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								''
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
					c.wCurrCode,
					'' AS wPointType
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
					c.wCurrCode,
					c.wPointType
				FROM
					#sBFDrinkList c
				WHERE
					(c.wBFDrinkShare - c.wBFDrinkShareSettle) > 0 					
					AND c.wDrinkGrp = 0
					AND EXISTS (SELECT * FROM #sDrinkCompareList)
					AND c.wLocationGrp = @slocLocationGrp_Source
			)
			SELECT
				wType, wRID, wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShare, wLocationGrp, wCurrCode, wPointType
			FROM
				cteTran
			ORDER BY
				wProcessPriority, wGloablUse, wSettleSeqNo, wPointTypeSeqNo

		OPEN sep_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare, @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					@sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								@sBFPointType
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDedByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								@sBFPointType
						END

						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio)
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								@sBFPointType
						END
						ELSE
						BEGIN
							UPDATE #sBFDrinkList SET wBFDrinkShareSettle = wBFDrinkShareSettle + @sDrinkShareRemain WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDedByBFDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain), 0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								(@sDrinkShareRemain * @sDrinkRatio * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								@sBFPointType
						END

						SET @sDrinkShareRemain = 0;
					END
				END

				------
				FETCH NEXT FROM gexp_cursor INTO @sGExpRid, @sGExpCompNo, @sGExpCageCodeIn, @sGExpAgentCodeIn, @sGExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE gexp_cursor;
			DEALLOCATE gexp_cursor;
		FETCH NEXT FROM sep_cursor INTO @sSpType, @sBfDrinkRid, @sBfDrinkCompNo, @sBfDrinkCageCodeIn, @sSpAgentCodeIn, @sDrinkShare,  @sGLocationGrp, @sGCurrCode, @sBFPointType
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
					@sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sDrinkShareRemain > 0 AND @sGExpShare > 0)
				BEGIN
					IF ((@sDrinkShareRemain * @sDrinkRatio) >= (@sGExpShare / @sGFxRate * @sGDeductRatio * @sCardExpRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sGExpShare WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								''
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDedByCurDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode,  
								@sGExpShare,  
								0,
								''
						END
						
						SET @sDrinkShareRemain = @sDrinkShareRemain - (@sGExpShare / @sDrinkRatio / @sGFxRate * @sGDeductRatio * @sCardExpRatio)
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio) WHERE wRID = @sGExpRid;
						IF @sSpType = 'FREECARDEXP'
						BEGIN
							UPDATE #sExpList Set wExpShareSettle = wExpShareSettle + (@sDrinkShareRemain * -1) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDeductByFree', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								(@sDrinkShareRemain * -1), 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								''
						END
						ELSE
						BEGIN
							UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sDrinkShareRemain) WHERE wRID = @sBfDrinkRid;
							-- add Card Expense Detail Settlement List
							INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
							SELECT  
								'CardExpDedByCurDrink', 
								@sBfDrinkRid, 
								@sGLocationGrp, 
								@sGCurrCode, 
								@sDrinkShareRemain, 
								0,
								@sGExpRid, 
								@sGExpLocationGrp,  
								@sGFxRate, 
								@sGDeductRatio, 
								@sGExpCurrCode, 
								((@sDrinkShareRemain * @sDrinkRatio) * @sGFxRate / @sGDeductRatio / @sCardExpRatio),  
								0,
								''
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

	-- BF Expense Remain (未扣佣金前)
	UPDATE #sBFExp 
	SET 
		wBFExpSettle = wBFExpShareSettle + wBFExpNonShareSettle

	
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
					UPDATE #sCommList SET wDrinkShareSettle = wDrinkShareSettle + (@sCommRemain * -1) WHERE wRID = @sExpRid;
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
					UPDATE #sCommList SET wDrinkNonShareSettle = wDrinkNonShareSettle + (@sCommRemain * -1) WHERE wRID = @sExpRid;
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
	DECLARE 
		@sGSettleCurrCode			VARCHAR(3),
		@sCommRateDiff				NUMERIC(12,6);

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
				(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle), 
				b.wCurrCode, 
				b.wSettleCurrCode,
				b.wLocationGrp,
				CASE WHEN b.wIsLocalCapital = 'N' THEN (scl.wFxRateDivide / scl.wFxRate) ELSE 1 END
			FROM
				#sCommList b 
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn
			INNER JOIN #sCurrList scl
				ON scl.wCurr = b.wCurrCode 
				AND scl.wToCurr = b.wSettleCurrCode
			WHERE
				(wComm- wCommExpSettle - wCommBFExpSettle - wCommPenaltySettle) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				wSettleSeqNo
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGCurrCode, @sGSettleCurrCode, @sGLocationGrp, @sCommRateDiff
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
					TOP 1 @sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGSettleCurrCode
				
				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1);

				IF (@sCommRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + ((@sExpShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - ((@sExpShare / @sGFxRate) / @sGDeductRatio)
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGSettleCurrCode, 
							((@sExpShare / @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							@sExpShare,  
							0,
							''
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpShareSettle = wExpShareSettle + ((@sCommRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sCommRemain WHERE wRID = @sCommRid;
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGSettleCurrCode,
							@sCommRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,  
							((@sCommRemain * @sGFxRate) * @sGDeductRatio),  
							0,
							''

						SET @sCommRemain = 0;
					END
				END
				----
				IF (@sCommRemain > 0 AND @sExpNonShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpNonShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + @sExpNonShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + ((@sExpNonShare / @sGFxRate)/@sGDeductRatio) WHERE wRID = @sCommRid;
						SET @sCommRemain = @sCommRemain - ((@sExpNonShare / @sGFxRate) / @sGDeductRatio);
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGSettleCurrCode, 
							0, 
							((@sExpNonShare / @sGFxRate) / @sGDeductRatio),
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							@sExpNonShare, 
							''
					END
					ELSE
					BEGIN
						UPDATE #sExpList SET wExpNonShareSettle = wExpNonShareSettle + (@sCommRemain * @sGFxRate) * @sGDeductRatio WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommExpSettle = wCommExpSettle + @sCommRemain WHERE wRID = @sCommRid;
						-- add Expense Remain Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'ExpRemainDedByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGSettleCurrCode, 
							0, 
							@sCommRemain,
							@sExpRid, 
							@sGExpLocationGrp,  
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode, 
							0, 
							((@sCommRemain * @sGFxRate) * @sGDeductRatio),
							''

						SET @sCommRemain = 0;
					END
				END
				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sExpNonShare, @sGExpCurrCode, @sGExpLocationGrp
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGCurrCode, @sGSettleCurrCode, @sGLocationGrp, @sCommRateDiff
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
				b.wRID, 
				b.wCompNo, 
				b.wCageCodeIn, 
				b.wAgentCodeIn, 
				(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle), 
				b.wLocationGrp, 
				b.wCurrCode,
				b.wSettleCurrCode,
				CASE WHEN b.wIsLocalCapital = 'N' THEN (scl.wFxRate / scl.wFxRateDivide) ELSE 1 END
			FROM #sCommList b
			INNER JOIN cteExp e 
				ON e.wAgentCodeIn = b.wAgentCodeIn
			INNER JOIN #sCurrList scl
				ON scl.wCurr = b.wCurrCode
				AND scl.wToCurr = b.wSettleCurrCode
			WHERE
				(b.wComm - b.wCommExpSettle - b.wCommBFExpSettle - b.wCommPenaltySettle) > 0
				AND b.wLocationGrp = @slocLocationGrp_Source
			ORDER BY
				b.wSettleSeqNo
		OPEN dk_cursor;
		FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGLocationGrp, @sGCurrCode, @sGSettleCurrCode, @sCommRateDiff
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
					@sGFxRate = wFxRateDivideDaily 
				FROM #sCurrList 
				WHERE 
					wCurr = @sGExpCurrCode 
					AND wToCurr = @sGSettleCurrCode

				SET @sGDeductRatio = @slocPointRatio
				SET @sGFxRate = ISNULL(@sGFxRate, 1)

				IF (@sCommRemain > 0 AND @sExpShare > 0)
				BEGIN
					IF (@sCommRemain >= ((@sExpShare / @sGFxRate) / @sGDeductRatio))
					BEGIN
						UPDATE #sBFExp SET wBFExpSettle = wBFExpSettle + @sExpShare WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommBFExpSettle = wCommBFExpSettle + ((@sExpShare / @sGFxRate) / @sGDeductRatio) WHERE wRID = @sCommRid;

						SET @sCommRemain = @sCommRemain - ((@sExpShare / @sGFxRate) / @sGDeductRatio)

						-- add BF Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'BFExpDeductByComm', 
							@sCommRid, 
							@sGLocationGrp, 
							@sGSettleCurrCode, 
							((@sExpShare / @sGFxRate) / @sGDeductRatio), 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,  
							@sExpShare,  
							0, 
							''
					END
					ELSE
					BEGIN
						UPDATE #sBFExp SET wBFExpSettle = wBFExpSettle + ((@sCommRemain * @sGFxRate) * @sGDeductRatio) WHERE wRID = @sExpRid;
						UPDATE #sCommList SET wCommBFExpSettle = wCommBFExpSettle + @sCommRemain WHERE wRID = @sCommRid;

						-- add Expense Detail Settlement List
						INSERT INTO #sExpSettleDtlList 
								(wType, wRefRID, wLocationGrp, wCurrCode, wShareAmount, wNonShareAmount, wSettleRID, 
								wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, wPointType)
						SELECT  
							'BFExpDeductByComm', 
							@sBfDrinkRid, 
							@sGLocationGrp, 
							@sGSettleCurrCode, 
							@sCommRemain, 
							0,
							@sExpRid, 
							@sGExpLocationGrp, 
							@sGFxRate, 
							@sGDeductRatio, 
							@sGExpCurrCode,
							((@sCommRemain * @sGFxRate) * @sGDeductRatio),  
							0, 
							''

						SET @sCommRemain = 0;
					END
				END

				FETCH NEXT FROM exp_cursor INTO @sExpRid, @sExpCompNo, @sExpCageCodeIn, @sExpAgentCodeIn, @sExpShare, @sGExpLocationGrp, @sGExpCurrCode
			END;
			CLOSE exp_cursor;
			DEALLOCATE exp_cursor;
			------
			FETCH NEXT FROM dk_cursor INTO @sCommRid, @sCommCompNo, @sCommCageCodeIn, @sCommAgentCodeIn, @sComm, @sGLocationGrp, @sGCurrCode, @sGSettleCurrCode, @sCommRateDiff
		END;
		CLOSE dk_cursor;
		DEALLOCATE dk_cursor;
		FETCH NEXT FROM locdk_cursor INTO @slocLocationGrp_Source, @slocLocationGrp_Target, @slocPriority, @slocPointRatio
	END;
	CLOSE locdk_cursor;
	DEALLOCATE locdk_cursor;

	-- Expense Remain (用扣佣金後)
	Update #sExpList Set wExpShareRemain = wExpShare - wExpShareSettle,
						 wExpNonShareRemain = wExpNonShare - wExpNonShareSettle
			Where wFreeExp='N'
	-- Negative Drink Remain (用扣佣金後)
	Update #sCommList Set wDrinkShare_NegativeRemain = wDrinkShare - wDrinkShareSettle,
						  wDrinkNonShare_NegativeRemain = wDrinkNonShare - wDrinkNonShareSettle
			Where round(wDrinkShare+ wDrinkNonShare- wDrinkShareSettle- wDrinkNonShareSettle,0)< 0

	-- #16 Insert MthEndList
	---------------------------------------------------------------------------------
	INSERT INTO #sMthEndLst
			( wCompNo, wCageCodeIn, wAgentCodeIn, wDnAgentCodeIn, wChipCode, wCurrCode, wCardCode, wCurrCodeLocal,
				wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll,
				wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink,
				wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm,
				wMI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm,
				wCurTotDrink, wCurTotExp, wCurTotExp_Card, wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare,
				wDrinkRemain, wDrinkToNextMonth, wDrinkPeriod, wDrinkToCash, wExpRemain, wCommission, wSettleCurrCode, wFxRateCurrToHKD,
				wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wTranType, wCommission_Org,
				wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wTelbSessionID, wShowType, wExpirePeriod, wPointType )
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
		SUM((CASE WHEN c.wRollTypeCode = 'S' THEN wComm ELSE 0 END)) AS wS_Comm,
		SUM((CASE WHEN c.wRollTypeCode = 'S' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wS_Drink,

		SUM((CASE WHEN c.wRollTypeCode = 'I' THEN wRolling ELSE 0 END)) AS wI_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'I' THEN wComm ELSE 0 END)) AS wI_Comm,
		SUM((CASE WHEN c.wRollTypeCode = 'I' THEN wDrinkShare + wDrinkNonShare ELSE 0 END)) AS wI_Drink,

		SUM((CASE WHEN c.wRollTypeCode = 'CI' THEN wRolling ELSE 0 END)) AS wCI_Roll, 
		0, 
		0,
		SUM((CASE WHEN c.wRollTypeCode = 'CI' THEN wComm ELSE 0 END)) AS wCI_Comm,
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
		ROUND(SUM((CASE WHEN @pHavePoint = 'Y' THEN wDrinkShare - wDrinkShareSettle ELSE 0 END)),0) AS wCurTotDrinkRemain_Share,
		ROUND(SUM((CASE WHEN @pHavePoint = 'Y' THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)),0) AS wCurTotDrinkRemain_NonShare,
		ROUND(SUM((CASE WHEN @pHavePoint = 'Y' THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				(CASE WHEN @pHavePoint = 'Y' THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				),0) AS wDrinkRemain,
		ROUND(SUM((CASE WHEN @pHavePoint = 'Y' THEN wDrinkShare - wDrinkShareSettle ELSE 0 END) +
				(CASE WHEN @pHavePoint = 'Y' THEN wDrinkNonShare - wDrinkNonShareSettle ELSE 0 END)
				), 0) AS wDrinkToNextMonth,
		Sum(c.wDrinkToCash) AS wDrinkToCash, 
		0 AS wDrinkPeriod, 
		0 AS wExpRemain,
		ROUND(SUM(wComm - wCommPenaltySettle),0) AS wCommission,
		MAX((CASE WHEN ISNULL(c.wSettleCurrCode, '') <> '' THEN c.wSettleCurrCode ELSE NULL END)) AS wSettleCurrCode,
		MAX((CASE WHEN ISNULL(c.wSettleCurrCode, '') <> '' THEN ISNULL(c.wFxRateCurrToHKD, 1) ELSE NULL END)) AS wFxRateCurrToHKD,
		MAX((CASE WHEN ISNULL(c.wSettleCurrCode, '') <> '' THEN ISNULL(c.wFxRateDivideCurrToHKD, 1) ELSE NULL END)) AS wFxRateDivideCurrToHKD,		
		(CASE WHEN MAX(ISNULL(c.wSettleCurrCode, '')) <> '' THEN
				ROUND(SUM((wComm - ISNULL(wCommBFExpSettle,0) - ISNULL(wCommPenaltySettle,0))
							* ISNULL(c.wFxRateDivideCurrToLocal, 1) / ISNULL(c.wFxRateCurrToLocal, 1)		--- reverse Location Currency to Rolling Currency
							* ISNULL(cu.wFxRateDaily, 1) / ISNULL(cu.wFxRateDivideDaily, 1)), 0)
			ELSE NULL END) AS wCommissionHKD,
		NULL AS wCommissionCutoffHKD,
		'H',   -- exclude wCommExpSettle
		SUM(wCommCurrToLocal_Org - wCommBFExpSettle - wCommPenaltySettle) AS wCommission_Org,
		'N' AS wIsMthInterestRoll, 
		'N' AS wIsLocalCapital, 
		0 AS wFxRateRoll, 
		'' AS wRefNoBPlay, 
		NULL AS wTelbSessionID, 
		'' AS wShowType,
		MAX(IIF(c.wDrinkGrp = 1, c.wDrinkNonShareExpirePeriod, c.wDrinkShareExpirePeriod)),
		IIF(c.wDrinkGrp = 1 AND @sAgentPointType = 'WYNN', 'WYNN_NONSHARE_POINT', 'NORMAL')
	FROM #sCommList c 
	LEFT JOIN #sCurrList cu 
		ON cu.wCurr = c.wSettleCurrCode 
		AND cu.wToCurr = 'HKD'
	GROUP BY 
		c.wCompNo, 
		c.wCageCodeIn, 
		c.wAgentCodeIn,
		c.wChipCode,
		c.wDrinkGrp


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


	-- UPDATE Drink Remain to zero IF Negative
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
		m.wCurTotExp = ISNULL(b.wExp,0) / ISNULL(m.wFxRateDivideCurrToHKD, 1)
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
		m.wCurTotExp_Card = ISNULL(b.wExp, 0) / ISNULL(m.wFxRateDivideCurrToHKD, 1)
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
		m.wExpRemain = ROUND(ISNULL(b.wExpRemain,0) + ISNULL(c.wDrink_NegativeRemain,0)+ ISNULL(d.wBFExpRemain,0), 0) / ISNULL(m.wFxRateDivideCurrToHKD, 1)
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
				wCI_Roll, wCI_CommRate, wCI_DrinkRate, wCI_Comm, wCI_Drink, wMI_Roll, wMI_CommRate, wMI_DrinkRate, wMI_Comm,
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
				wDrinkRate, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleFxRate )
		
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
		wCommOrg / ISNULL(wFxRateDivideCurrToHKD, 1),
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
		wTelbSessionID,
		wSettleCurrCode,
		ISNULL(wFxRateDivideCurrToHKD, 1)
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
		@sGD_SettleCurr					VARCHAR(3),
		@sGD_CardCode					NVARCHAR(5),
		@sGD_IsMthInterestRoll			CHAR(1),	
		@sGD_IsLocalCapital				CHAR(1),
		@sGD_FxRateRoll					NUMERIC(12,6), 
		@sGD_RefNoBPlay					VARCHAR(20), 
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
			h.wSettleCurrCode
		FROM #sCommList h
		WHERE
			h.wCommExpSettle > 0

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_SettleCurr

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
				AND e.wSettleCurrCode = @sGD_SettleCurr
				AND e.wTranType = 'D'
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
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_SettleCurr
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;


	-- #18 Apply BFExpSettle to detail of #sCommListDtlSum
	DECLARE gComm_cursor CURSOR FOR
		SELECT
			h.wRID, 
			h.wCommBFExpSettle,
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
			h.wSettleCurrCode
		FROM #sCommList h
		WHERE
			h.wCommBFExpSettle > 0

	OPEN gComm_cursor;
	FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_SettleCurr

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
				AND e.wSettleCurrCode = @sGD_SettleCurr
				AND e.wTranType = 'D'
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
					UPDATE #sCommListDtlSum Set wBFExpDeduct = wBFExpDeduct + @sGD_SettleRemain WHERE wRID = @sGDS_Rid;
					SET @sGD_SettleRemain = 0
				END
			END

			FETCH NEXT FROM bfexp_cursor INTO @sGDS_Rid, @sGDS_Comm
		END;
		CLOSE bfexp_cursor;
		DEALLOCATE bfexp_cursor;

	   FETCH NEXT FROM gComm_cursor INTO @sGD_Rid, @sGD_CommSettle, @sGD_CompNo, @sGD_CageCodeIn, @sGD_RollTypeCode, @sGD_ChipCode,
										@sGD_Curr, @sGD_CardCode, @sGD_IsMthInterestRoll, @sGD_IsLocalCapital, @sGD_FxRateRoll, @sGD_RefNoBPlay, @sGD_SettleCurr
	END;
	CLOSE gComm_cursor;
	DEALLOCATE gComm_cursor;


	-- #19 UPDATE Commission Remain (ExpSettle, BFExpSettle)
	IF EXISTS (SELECT wAgentCodeIn FROM #sCommListDtlSum WHERE wExpDeduct > 0 OR wBFExpDeduct > 0)
	BEGIN
		-- Recal the Difference
		UPDATE #sCommListDtlSum 
		SET 
			wCommDiff = wCommDtlOrg - wComm - wExpDeduct - wBFExpDeduct
		WHERE
			wExpDeduct > 0 OR wBFExpDeduct > 0
			AND wTranType = 'D'

		SET @sIsDeductExpByComm='Y'
	END

	INSERT INTO #sCommListDtlSum
		( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
			wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
			wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
			wDrinkRate, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleFxRate )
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
		0 AS wCommRate, 
		0 AS wDrinkRate, 
		1 AS wFxRateChip, 
		NULL AS wTelbSessionID, 
		wSettleCurrCode, 
		wSettleFxRate
	FROM #sCommListDtlSum
	WHERE
		wTranType = 'D'
	GROUP BY
		wAgentCodeIn, 
		wSettleCompNo, 
		wSettleCageCodeIn, 
		wCurrCode, 
		wShowType, 
		wRefNoBPlay,
		wSettleCurrCode, 
		wSettleFxRate


	-- GROUP Header
	INSERT INTO #sCommListDtlSum 
		( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
			wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
			wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
			wDrinkRate, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleFxRate )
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
		NULL AS wTelbSessionID, 
		wSettleCurrCode, 
		wSettleFxRate
	FROM #sCommListDtlSum
	WHERE 
		wTranType = 'D'
	GROUP BY 
		wAgentCodeIn, 
		wCurrCode, 
		wShowType, 
		wSettleCurrCode, 
		wSettleFxRate

	INSERT INTO #sCommListDtlSum 
		( wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType, wChipCode, wCurrCode,
			wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID,
			wIsMthInterestRoll, wIsLocalCapital, wFxRateRoll, wRefNoBPlay, wCommOrg, wGuid, wCommDtlOrg, wCommRate,
			wDrinkRate, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleFxRate )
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
		CASE WHEN wShowType = 'BX' THEN 'B' ELSE wShowType END AS wShowType, 
		0 AS wRolling, 
		ROUND(SUM(wCommOrg) / scld.wFxRateDivideCurrToHKD, 0, 1) AS wComm, 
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
		NULL AS wTelbSessionID, 
		wSettleCurrCode, 
		wFxRateDivideCurrToHKD
	FROM #sCommListDtl scld
	GROUP BY 
		wAgentCodeIn, 
		wCurrCode, 
		wShowType, 
		wSettleCurrCode, 
		wFxRateDivideCurrToHKD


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
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_PHP, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add wRpt_Viet_VND, wRpt_Viet_USD
			wRpt_Viet_VND,wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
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
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' AND e.wPointType <> 'WYNN_POINT' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' AND e.wPointType <> 'WYNN_POINT' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' AND e.wPointType = 'WYNN_POINT' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Macau_WynnShare_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' AND e.wPointType = 'WYNN_POINT' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Macau_WynnShare_CNY,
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
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Viet_VND,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Viet_USD,
		--cambodia, camb01
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Camb_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Camb_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN wBFDrinkShare ELSE 0 END)) AS wRpt_Camb_USD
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
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_PHP, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND,wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
	SELECT  
		e.wAgentCodeIn, 
		'CurDrink' AS wRpt_ItemCode,
		-- Macau
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		0 AS wRpt_Macau_WynnShare_HKD,
		0 AS wRpt_Macau_WynnShare_CNY,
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
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN wDrinkShare ELSE 0 END)) AS wRpt_Viet_VND,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Viet_USD,
		--cambodia, camb01
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Camb_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN wDrinkShare ELSE 0 END)) AS wRpt_Camb_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN wDrinkShare ELSE 0 END)) AS wRpt_Camb_USD
	FROM #sCommList e
	GROUP BY
		e.wAgentCodeIn


	-- 前累欠費, 前累卡欠費
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_PHP, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND, wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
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
		0 AS wRpt_Macau_WynnShare_HKD,
		0 AS wRpt_Macau_WynnShare_CNY,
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
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN wBFExpShare ELSE 0 END)) AS wRpt_Viet_VND,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Viet_USD,
		--cambodia, camb01
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Camb_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN wBFExpShare ELSE 0 END)) AS wRpt_Camb_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN wBFExpShare ELSE 0 END)) AS wRpt_Camb_USD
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
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_PHP, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND, wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
	SELECT  
		e.wAgentCodeIn, 
		CASE WHEN wExpGroup != 'UOE' THEN
			'Exp' -- 消費
		ELSE 
			'ExpCard' -- 卡消費
		END AS wRpt_ItemCode,
		-- Macau
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' AND e.wDrinkGrp = 0 THEN wExpShare ELSE 0 END)) AS wRpt_Macau_Share_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' AND e.wDrinkGrp = 0 THEN wExpShare ELSE 0 END)) AS wRpt_Macau_Share_CNY,
		0 AS wRpt_Macau_WynnShare_HKD,
		0 AS wRpt_Macau_WynnShare_CNY,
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
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN wExpShare ELSE 0 END)) AS wRpt_Viet_VND,
		SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN wExpShare ELSE 0 END)) AS wRpt_Viet_USD,
		--cambodia, camb01
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN wExpShare ELSE 0 END)) AS wRpt_Camb_HKD,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN wExpShare ELSE 0 END)) AS wRpt_Camb_CNY,
		SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN wExpShare ELSE 0 END)) AS wRpt_Camb_USD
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
			0 AS wRpt_Macau_WynnShare_HKD,
			0 AS wRpt_Macau_WynnShare_CNY,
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
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'VND' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Viet_VND,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'USD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Viet_USD,
			--cambodia, camb01
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'camb01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Camb_HKD,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'camb01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Camb_CNY,
			ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'camb01' AND e.wSettleCurrCode = 'USD' THEN wShareSettleAmount ELSE 0 END)),0) AS wRpt_Camb_USD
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
			AND (e.wLocationGrp <> e.wSettleLocationGrp OR e.wCurrCode <> e.wSettleCurrCode)
		
		UNION ALL
		
		SELECT
			-- Macau
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' AND e.wPointType <> 'WYNN_POINT' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' AND e.wPointType <> 'WYNN_POINT' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' AND e.wPointType = 'WYNN_POINT' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_WynnShare_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' AND e.wPointType = 'WYNN_POINT' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_WynnShare_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN wNonShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN wNonShareAmount * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines								 
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia									 
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea										 
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam									 
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Viet_VND,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Viet_USD,
			--cambodia, camb01
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Camb_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Camb_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN wShareAmount * -1 ELSE 0 END)),0) AS wRpt_Camb_USD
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
			AND (e.wLocationGrp <> e.wSettleLocationGrp OR e.wCurrCode <> e.wSettleCurrCode)
	)
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND, wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD )
	SELECT 
		@pAgentCodeIn,
		'PointTransfer' AS wRpt_ItemCode,
		ROUND(SUM(wRpt_Macau_Share_HKD), 0) AS wRpt_Macau_Share_HKD,
		ROUND(SUM(wRpt_Macau_Share_CNY), 0) AS wRpt_Macau_Share_CNY,
		ROUND(SUM(wRpt_Macau_WynnShare_HKD), 0) AS wRpt_Macau_WynnShare_HKD,
		ROUND(SUM(wRpt_Macau_WynnShare_CNY), 0) AS wRpt_Macau_WynnShare_CNY,
		ROUND(SUM(wRpt_Macau_NonShare_HKD), 0) AS wRpt_Macau_NonShare_HKD,
		ROUND(SUM(wRpt_Macau_NonShare_CNY), 0) AS wRpt_Macau_NonShare_CNY,
		ROUND(SUM(wRpt_Philip_HKD), 0) AS wRpt_Philip_HKD,
		ROUND(SUM(wRpt_Philip_CNY), 0) AS wRpt_Philip_CNY,
		ROUND(SUM(wRpt_Philip_PHP), 0) AS wRpt_Philip_PHP,
		ROUND(SUM(wRpt_Philip_TWD), 0) AS wRpt_Philip_TWD,
		ROUND(SUM(wRpt_Aust_AUD), 0) AS wRpt_Aust_AUD,
		ROUND(SUM(wRpt_Aust_HKD), 0) AS wRpt_Aust_HKD,
		ROUND(SUM(wRpt_Aust_CNY), 0) AS wRpt_Aust_CNY,
		ROUND(SUM(wRpt_Korea_KRW), 0) AS wRpt_Korea_KRW,
		ROUND(SUM(wRpt_Korea_CNY), 0) AS wRpt_Korea_CNY,
		ROUND(SUM(wRpt_Viet_HKD), 0) AS wRpt_Viet_HKD,
		ROUND(SUM(wRpt_Viet_CNY), 0) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		ROUND(SUM(wRpt_Viet_VND), 0) AS wRpt_Viet_VND,
		ROUND(SUM(wRpt_Viet_USD), 0) AS wRpt_Viet_USD,
		ROUND(SUM(wRpt_Camb_HKD), 0) AS wRpt_Camb_HKD,
		ROUND(SUM(wRpt_Camb_CNY), 0) AS wRpt_Camb_CNY,
		ROUND(SUM(wRpt_Camb_USD), 0) AS wRpt_Camb_USD
	FROM cteMixTran
	
	;WITH cteExpRemainLst AS (
		-- 積分超額
		SELECT
			e.wAgentCodeIn,
			-- Macau
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			0 AS wRpt_Macau_WynnShare_HKD,
			0 AS wRpt_Macau_WynnShare_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpNonShare - e.wBFExpNonShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpNonShare - e.wBFExpNonShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines						   
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea								   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Viet_VND,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Viet_USD,
			--cambodia, camb01
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Camb_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Camb_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN (e.wBFExpShare - e.wBFExpShareSettle) * -1 ELSE 0 END)),0) AS wRpt_Camb_USD
		FROM #sBFExp e
		GROUP BY
			e.wAgentCodeIn

		UNION ALL 

		-- Current Expense
		SELECT
			e.wAgentCodeIn,
			-- Macau
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' AND e.wDrinkGrp = 0 THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' AND e.wDrinkGrp = 0 THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_Share_CNY,
			0 AS wRpt_Macau_WynnShare_HKD,
			0 AS wRpt_Macau_WynnShare_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'HKD' THEN e.wExpNonShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'mac01' AND e.wCurrCode = 'CNY' THEN e.wExpNonShareRemain * -1 ELSE 0 END)),0) AS wRpt_Macau_NonShare_CNY,
			--philippines						   
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'PHP' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Philip_PHP,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Philip_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Philip_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp IN ('philip01', 'philip02') AND e.wCurrCode = 'TWD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Philip_TWD,
			--australia							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'AUD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Aust_AUD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Aust_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'aust01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Aust_CNY,
			--korea								   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'KRW' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Korea_KRW,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'kor01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Korea_CNY,
			--vietnam							   
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Viet_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'VND' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Viet_VND,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'viet01' AND e.wCurrCode = 'USD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Viet_USD,
			--cambodia, camb01
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'HKD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Camb_HKD,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'CNY' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Camb_CNY,
			ISNULL(SUM((CASE WHEN e.wLocationGrp = 'camb01' AND e.wCurrCode = 'USD' THEN e.wExpShareRemain * -1 ELSE 0 END)),0) AS wRpt_Camb_USD
		FROM #sExpList e
		GROUP BY
			e.wAgentCodeIn
	)
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND, wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD )
	SELECT 
		wAgentCodeIn,
		'ExpRemain' AS wRpt_ItemCode,
		SUM(wRpt_Macau_Share_HKD) AS wRpt_Macau_Share_HKD,
		SUM(wRpt_Macau_Share_CNY) AS wRpt_Macau_Share_CNY,
		SUM(wRpt_Macau_WynnShare_HKD) AS wRpt_Macau_WynnShare_HKD,
		SUM(wRpt_Macau_WynnShare_CNY) AS wRpt_Macau_WynnShare_CNY,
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
		SUM(wRpt_Viet_CNY) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		SUM(wRpt_Viet_VND) AS wRpt_Viet_VND,
		SUM(wRpt_Viet_USD) AS wRpt_Viet_USD,
		SUM(wRpt_Camb_HKD) AS wRpt_Camb_HKD,
		SUM(wRpt_Camb_CNY) AS wRpt_Camb_CNY,
		SUM(wRpt_Camb_USD) AS wRpt_Camb_USD
	FROM cteExpRemainLst
	GROUP BY 
		wAgentCodeIn

	-----------------------------------------
	-- 調配佣金
	-- Deduct BF Expense By Commission
	-- Deduct Current Expense By Commission
	-----------------------------------------
	INSERT INTO #sPointExpenseList
		( wAgentCodeIn, wRpt_ItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD,
			wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD,
			wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND, wRpt_Viet_USD,
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD )
	SELECT
		@pAgentCodeIn,
		'ExpRemainDedByComm' AS wRpt_ItemCode,
		-- Macau															  
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' AND e.wPointType <> 'WYNN_POINT' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Macau_Share_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' AND e.wPointType <> 'WYNN_POINT' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Macau_Share_CNY,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' AND e.wPointType = 'WYNN_POINT' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Macau_WynnShare_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' AND e.wPointType = 'WYNN_POINT' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Macau_WynnShare_CNY,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'HKD' THEN wNonShareSettleAmount ELSE 0 END)), 0) AS wRpt_Macau_NonShare_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'mac01' AND e.wSettleCurrCode = 'CNY' THEN wNonShareSettleAmount ELSE 0 END)), 0) AS wRpt_Macau_NonShare_CNY,
		--philippines						  
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'PHP' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Philip_PHP,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Philip_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Philip_CNY,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp IN ('philip01', 'philip02') AND e.wSettleCurrCode = 'TWD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Philip_TWD,
		--australia							  
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'AUD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Aust_AUD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Aust_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'aust01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Aust_CNY,
		--korea								  
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wSettleCurrCode = 'KRW' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Korea_KRW,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'kor01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Korea_CNY,
		--vietnam							  
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Viet_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'VND' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Viet_VND,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'viet01' AND e.wSettleCurrCode = 'USD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Viet_USD,
		--cambodia, camb01
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'camb01' AND e.wSettleCurrCode = 'HKD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Camb_HKD,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'camb01' AND e.wSettleCurrCode = 'CNY' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Camb_CNY,
		ISNULL(SUM((CASE WHEN e.wSettleLocationGrp = 'camb01' AND e.wSettleCurrCode = 'USD' THEN wShareSettleAmount ELSE 0 END)), 0) AS wRpt_Camb_USD
	FROM #sExpSettleDtlList e
	WHERE
		wType IN ('BFExpDeductByComm', 'ExpRemainDedByComm')

	UPDATE p 
	SET
		wRpt_Macau_Share_HKD = (CASE WHEN wRpt_Macau_Share_HKD < 0 THEN CEILING(wRpt_Macau_Share_HKD * -1) * -1 ELSE CEILING(wRpt_Macau_Share_HKD) END),
		wRpt_Macau_Share_CNY = (CASE WHEN wRpt_Macau_Share_CNY < 0 THEN CEILING(wRpt_Macau_Share_CNY * -1) * -1 ELSE CEILING(wRpt_Macau_Share_CNY) END),
		wRpt_Macau_WynnShare_HKD = (CASE WHEN wRpt_Macau_WynnShare_HKD < 0 THEN CEILING(wRpt_Macau_WynnShare_HKD * -1) * -1 ELSE CEILING(wRpt_Macau_WynnShare_HKD) END),
		wRpt_Macau_WynnShare_CNY = (CASE WHEN wRpt_Macau_WynnShare_CNY < 0 THEN CEILING(wRpt_Macau_WynnShare_CNY * -1) * -1 ELSE CEILING(wRpt_Macau_WynnShare_CNY) END),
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
		wRpt_Viet_CNY = (CASE WHEN wRpt_Viet_CNY < 0 THEN CEILING(wRpt_Viet_CNY * -1) * -1 ELSE CEILING(wRpt_Viet_CNY) END),
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		wRpt_Viet_VND = (CASE WHEN wRpt_Viet_VND < 0 THEN CEILING(wRpt_Viet_VND * -1) * -1 ELSE CEILING(wRpt_Viet_VND) END),
		wRpt_Viet_USD = (CASE WHEN wRpt_Viet_USD < 0 THEN CEILING(wRpt_Viet_USD * -1) * -1 ELSE CEILING(wRpt_Viet_USD) END),
		wRpt_Camb_HKD = (CASE WHEN wRpt_Camb_HKD < 0 THEN CEILING(wRpt_Camb_HKD * -1) * -1 ELSE CEILING(wRpt_Camb_HKD) END),
		wRpt_Camb_CNY = (CASE WHEN wRpt_Camb_CNY < 0 THEN CEILING(wRpt_Camb_CNY * -1) * -1 ELSE CEILING(wRpt_Camb_CNY) END),
		wRpt_Camb_USD = (CASE WHEN wRpt_Camb_USD < 0 THEN CEILING(wRpt_Camb_USD * -1) * -1 ELSE CEILING(wRpt_Camb_USD) END)
	FROM #sPointExpenseList p
	WHERE 
		p.wRpt_ItemCode IN ('ExpRemain', 'ExpRemainDedByComm', 'Exp', 'ExpCard')

	SELECT 
		@sCheckAmt = SUM(wCurTotComm - wExpRemain)
	FROM #sMthEndLst e
	WHERE wTranType = 'H'

	IF (ISNULL(@sCheckAmt,0) <= 0)
	BEGIN
		SET @sRtnStatus = 'NO COMMISSION'
		SET @sSettleTranNo = ''
		RAISERROR (@sRtnStatus, 11, 1)
	END

	INSERT INTO #sSettleTranInstantDtl
			( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo,
				wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll,
				wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink,
				wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct,
				wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash,
				wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt,
				wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain,
				wRefRowID, wFxRate, wLocationGrp, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr,
				wTableType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
				wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wCardCode, wPlayType, wIsMthInterestRoll,
				wIsLocalCapital, wRefNoBPlay, wMI_Roll, wMI_DrinkRate, wMI_Drink, wMI_CommRate, wMI_Comm, wTelbSessionID,
				wFxRateChip )
	SELECT 
		e.wRowId, @sCompNoMain, @sCageCodeInMain, '' AS wSettleTranNo, @pYearMth, @pDate, @sCurDateTime, @sShift, @pSettleType, e.wCompNo, 
		e.wAgentCodeIn, e.wDnAgentCodeIn, e.wSettleCurrCode, e.wC_Roll, e.wC_CommRate, e.wC_DrinkRate, e.wC_Comm, e.wC_Drink, e.wS_Roll, 
		e.wS_CommRate, e.wS_DrinkRate, e.wS_Comm, e.wS_Drink, e.wI_Roll, e.wI_CommRate, e.wI_DrinkRate,	e.wI_Comm, e.wI_Drink, 
		e.wCI_CommRate, e.wCI_DrinkRate, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, e.wBFDrink, e.wBFDrinkDeduct, e.wBFExp, e.wBFExpDeduct, 
		e.wBFPenalty, e.wPenaltyDeduct, e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wDrinkToNextMonth, e.wDrinkToCash, 
		e.wDrinkRemain, e.wExpRemain, e.wCommission, e.wCommissionCutoff, e.wTranType, 'O', @pUpdBy, @sCurDateTime, 
		e.wCurTotExp_Card, 0, NULL AS wSettleLevel, @pLineGrp, '' AS wBonusType, '' AS wCondition, e.wCurTotDrinkRemain_Share + e.wCurTotDrinkRemain_NonShare, 
		NULL AS wRefRowID, NULL AS wFxRate, @pLocationGrp, e.wGlobalPointFxRateToLocal, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, 
		'' AS wTableType, e.wCurrCodeLocal, e.wFxRateCurrToLocal, e.wFxRateDivideCurrToLocal, e.wFxRateCurrToHKD, 
		e.wFxRateDivideCurrToHKD, e.wCommissionHKD, e.wCommissionCutoffHKD, e.wCardCode, e.wPlayType, e.wIsMthInterestRoll, 
		e.wIsLocalCapital, e.wRefNoBPlay, e.wMI_Roll, e.wMI_DrinkRate, e.wMI_Drink, e.wMI_CommRate, e.wMI_Comm, e.wTelbSessionID, e.wFxRateChip
	FROM #sMthEndLst e
	LEFT JOIN #sAgentUnShowList au
		ON au.wAgentCodeIn = e.wAgentCodeIn
	WHERE 
		au.wAgentCodeIn IS NULL 
		AND
		((wC_Roll + wI_Roll + wS_Roll + wCI_Roll + wMI_Roll) <> 0 OR (wCurTotExp + wCurTotExp_Card) <> 0 OR wExpRemain <> 0)
		AND e.wTranType IN ('H', 'D')


	------- UPDATE Drink GROUP
	UPDATE s 
	SET wDrinkGrp = c.wDrinkGrp 
	FROM #sSettleTranInstantDtl s
	INNER join mCompany c 
		ON c.wCompNo = s.wSettleCompNo
	WHERE 
		wTranType = 'H'

	------- UPDATE Level (99 - 其他戶口, 98-獎金)
	UPDATE #sSettleTranInstantDtl 
	SET wSettleLevel=0
	WHERE 
		wTranType = 'D' 
		AND wAgentCodeIn = wDnAgentCodeIn

	-- Move Expense Amount But no rolling to Highest Commission CompNo
	SELECT 
		TOP 1 
		@sMaxComm_CompNo = wSettleCompNo, 
		@sMaxComm_CageCodeIn = wCageCodeIn
	FROM #sSettleTranInstantDtl
	WHERE 
		wCommission > 0 		
		AND wTranType ='H'
	ORDER BY wCommission desc

	IF @sMaxComm_CompNo > 0 BEGIN
		;WITH cteCommTtl AS (
			SELECT 
				wSettleTranNo,
				SUM(wCommission) AS wCommission
			FROM #sSettleTranInstantDtl
			WHERE 
				wCommission < 0 				
				AND wTranType = 'H' 
				AND wSettleCompNo != @sMaxComm_CompNo
			GROUP BY
				wSettleTranNo
		)
		UPDATE s 
		SET s.wCommission = s.wCommission + ISNULL(ct.wCommission, 0)
		FROM #sSettleTranInstantDtl s
		LEFT JOIN cteCommTtl ct
			ON ct.wSettleTranNo = s.wSettleTranNo
		WHERE 
			s.wCommission > 0 			
			AND s.wTranType = 'H' 
			AND s.wSettleCompNo = @sMaxComm_CompNo 
			AND s.wCageCodeIn = @sMaxComm_CageCodeIn


		-- Reset to Zero WHEN Commission IS -ve
		UPDATE #sSettleTranInstantDtl 
		SET wCommission = 0
		WHERE 
			wCommission < 0 
			AND wTranType = 'H' 
			AND wSettleCompNo != @sMaxComm_CompNo

		-- For HKD
		;WITH cteCommTtl AS (
			SELECT 
				wSettleTranNo,
				SUM(wCommissionHKD) AS wCommissionHKD
			FROM #sSettleTranInstantDtl
			WHERE 
				wCommissionHKD < 0 				
				AND wTranType = 'H' 
				AND wSettleCompNo != @sMaxComm_CompNo
			GROUP BY 
				wSettleTranNo
		)
		UPDATE s
		SET wCommissionHKD = s.wCommissionHKD + ISNULL(cc.wCommissionHKD, 0)
		FROM #sSettleTranInstantDtl s
		LEFT JOIN cteCommTtl cc
			ON cc.wSettleTranNo = s.wSettleTranNo
		WHERE 
			s.wCommissionHKD > 0 			
			AND s.wTranType = 'H' 
			AND s.wSettleCompNo = @sMaxComm_CompNo 
			AND s.wCageCodeIn = @sMaxComm_CageCodeIn

		-- Reset to Zero WHEN Commission IS -ve
		UPDATE #sSettleTranInstantDtl 
		SET wCommissionHKD = 0
		WHERE 
			wCommissionHKD < 0 
			AND wTranType = 'H' 
			AND wSettleCompNo != @sMaxComm_CompNo
	END

	-------
	--個位數
	UPDATE #sSettleTranInstantDtl 
	SET wCommissionCutoff = wCommission
	WHERE 
		wTranType = 'H'

	-------For HKD
	UPDATE #sSettleTranInstantDtl 
	SET wCommissionCutoffHKD = wCommissionHKD
	WHERE 
		wTranType = 'H' 
		AND wCommissionHKD IS NOT NULL


	-------------------------------------------------------------------------------------
	--- 獎金類: 轉C 及 獎金
	DECLARE 
		@sCompFinalDescLst			NVARCHAR(100),
		@sfinalCompNo				INT, 
		@sfinalCName				NVARCHAR(30),
		@sRoll						NVARCHAR(30)

	SET @sCompFinalDescLst=''
	DECLARE gComp_cursor CURSOR FOR
		SELECT f.wCompNo, m.wCName FROM #sSettleCommLst f
		LEFT join mCompany m ON m.wCompNo = f.wCompNo
		GROUP BY f.wCompNo, m.wCName
	OPEN gComp_cursor;
			FETCH NEXT FROM gComp_cursor INTO @sfinalCompNo, @sfinalCName
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SELECT
			@sRoll = dbo.FormatNumber(CAST(SUM(wC_Roll + wI_Roll + wS_Roll + e.wCI_Roll + wMI_Roll) AS DECIMAL(38, 4))/10000,4,1)
		FROM #sMthEndLst e
		LEFT JOIN #sAgentUnShowList au
			ON au.wAgentCodeIn = e.wAgentCodeIn
		WHERE
			au.wAgentCodeIn IS NULL
			AND	(ISNULL(wC_Roll, 0) + ISNULL(wI_Roll, 0) + ISNULL(wS_Roll, 0) + ISNULL(e.wCI_Roll, 0) + ISNULL(wMI_Roll, 0)) > 0 
			AND e.wTranType = 'H'
			AND e.wCompNo = @sfinalCompNo
	

		SET @sCompFinalDescLst = @sCompFinalDescLst + @sfinalCName + ':' + @sRoll + N'萬'

		FETCH NEXT FROM gComp_cursor INTO @sfinalCompNo, @sfinalCName
		IF @@FETCH_STATUS = 0
		BEGIN
			SET @sCompFinalDescLst = @sCompFinalDescLst + ','
		END
	END
	CLOSE gComp_cursor;
	DEALLOCATE gComp_cursor

	-- #21 Insert new customer
	-- Get Customer Code In IF exist ELSE create new IN mCustomer
	SELECT TOP 1 @sExpCard2CustRid = RowID 
	FROM dbo.mCustomer c 
	WHERE 
		wAgentCodeIn = @sExpCard2CodeIn 
		AND wCustCName = @sExpCard2CName 
		AND c.wStatus = 'A' 
		AND ISNULL(c.wGroup,'') = ''

	IF @sExpCard2CustRid = '' AND @pCreateRec = 'Y' AND @sTestMode = 'N'
	BEGIN
		EXEC spa.GetRowID @sCompNoMain, 'mCustomer', @sRID OUTPUT;

		INSERT INTO mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
								wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
		SELECT @sRID AS RowID, @pCompNo,  @pCageCodeIn, @sExpCard2CodeIn, @sExpCard2CName, NULL AS wCustEName, NULL AS wNickName,
						NULL AS wFeatureRemark, NULL AS wLikeRemark, 'A' AS wStatus, 'CUST' AS wType, @pUpdBy AS wUpdBy, @sCurDateTime AS wUpdDt,
						NULL AS wIDNo, NULL AS wEliteCodeIn
						
		SET @sExpCard2CustRid = @sRID
	END


	-- Special CASE
	IF ISNULL(@sInstCustRid, 0) = 0 AND @sInstCardCodeIn <> ''
	BEGIN
		DECLARE @sCustCName NVARCHAR(30)
		SET @sInstCustRid = 0
		SELECT 
			TOP 1 
			@sInstCustRid = c.RowID, 
			@sCustCName = c.wCustCName 
		FROM dbo.mCustomer c
		LEFT join mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = c.wAgentCodeIn 
			AND m.wCName = c.wCustCName
		WHERE 
			m.wAgentCodeIn = @pInstantCardCodeIn 
			AND c.wStatus = 'A'

		-- Create a new record at Customer Master
		IF ISNULL(@sInstCustRid, 0) = 0 AND @pCreateRec = 'Y' AND @sTestMode = 'N'
		BEGIN
			EXEC spa.GetRowID @sCompNoMain, 'mCustomer', @sRID OUTPUT;

			INSERT INTO mCustomer 
				(RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
					wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
			SELECT @sRID AS RowID, @pCompNo, @pCageCodeIn, @pAgentCodeIn,  @sCustCName, NULL AS wCustEName, NULL AS wNickName, NULL AS wFeatureRemark, NULL AS wLikeRemark, 
				'A' AS wStatus, 'CHIP' AS wType, CAST(@pUpdBy AS BIGINT) AS wUpdBy, @sCurDateTime AS wUpdDt, NULL AS wIDNo, NULL AS wEliteCodeIn

			SET @sInstCustRid = @sRID
		END
	END

	-- B佣
	IF @sBPlayCardCodeIn <> '' AND ISNULL(@sBPlayCardCustRid, 0) = 0 AND ISNULL((SELECT COUNT(*) FROM #sRollList WHERE wShowType IN ('B', 'BX')), 0) > 0
	BEGIN
		DECLARE @sBPlayCardCustCName NVARCHAR(30)
		SET @sBPlayCardCustRid = 0

		SELECT 
			TOP 1 
			@sBPlayCardCustRid = c.RowID, 
			@sBPlayCardCustCName = c.wCustCName 
		FROM dbo.mCustomer c
		LEFT join mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = c.wAgentCodeIn 
			AND m.wCName = c.wCustCName
		WHERE 
			m.wAgentCodeIn = @sBPlayCardCodeIn 
			AND c.wStatus='A'

		-- Create a new record at Customer Master
		IF ISNULL(@sBPlayCardCustRid, 0) = 0 AND @pCreateRec = 'Y' AND @sTestMode = 'N'
		BEGIN
			EXEC spa.GetRowID @sCompNoMain, 'mCustomer', @sRID OUTPUT;

			INSERT INTO mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
			SELECT @sRID AS RowID, @pCompNo, @pCageCodeIn, @sBPlayCardCodeIn,  @sBPlayCardCustCName, NULL AS wCustEName, NULL AS wNickName, NULL AS wFeatureRemark, NULL AS wLikeRemark,
					'A' AS wStatus, 'CHIP' AS wType, CAST(@pUpdBy AS BIGINT) AS wUpdBy, @sCurDateTime AS wUpdDt, NULL AS wIDNo, NULL AS wEliteCodeIn

			SET @sBPlayCardCustRid = @sRID
		END
	END

	IF @sEasyBetCodeIn <> '' AND ISNULL(@sEasyBetCustRid, 0) = 0 AND ISNULL((SELECT COUNT(*) FROM #sRollList WHERE wShowType IN ('BE')), 0) > 0
	BEGIN
		DECLARE @sEasyBetCustCName NVARCHAR(30)
		SET @sEasyBetCustRid = 0

		SELECT 
			TOP 1 
			@sEasyBetCustRid = c.RowID, 
			@sEasyBetCustCName = c.wCustCName 
		FROM dbo.mCustomer c
		LEFT JOIN mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = c.wAgentCodeIn 
			AND m.wCName = c.wCustCName
		WHERE 
			m.wAgentCodeIn = @sEasyBetCodeIn 
			AND c.wStatus='A'

		-- Create a new record at Customer Master
		IF ISNULL(@sEasyBetCustRid, 0) = 0 AND @pCreateRec = 'Y' AND @sTestMode = 'N'
		BEGIN
			EXEC spa.GetRowID @sCompNoMain, 'mCustomer', @sRID OUTPUT;

			INSERT INTO mCustomer (RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
									wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
			SELECT @sRID AS RowID, @pCompNo,  @sCageCodeInMain, @sEasyBetCodeIn,  @sEasyBetCustCName, NULL AS wCustEName, NULL AS wNickName,
							NULL AS wFeatureRemark, NULL AS wLikeRemark, 'A' AS wStatus, 'CHIP' AS wType, CAST(@pUpdBy AS BIGINT) AS wUpdBy, @sCurDateTime AS wUpdDt,
							NULL AS wIDNo, NULL AS wEliteCodeIn

			SET @sEasyBetCustRid = @sRID
		END
	END

	-- #22 Group Rolling List 去準備即出對扣Rolling
	SELECT @sRecCount = COUNT(*) + 1 FROM #sMthEndLst s WHERE wC_Roll + wS_Roll + wI_Roll + wCI_Roll + wMI_Roll > 0 AND wTranType ='H' GROUP BY s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn
	IF @sRecCount > 0
	BEGIN
		INSERT INTO #sTmpRollTranDtl
				( wCompNo, wCageCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRolling, wRoll_C, wRoll_S, wRoll_I, wRoll_CI,
					wRoll_MI, wFxRate, wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wYearMth,
					wFxRateChip, wTelbSessionID, wIsEasyBet, wSettleCurrCode, wIsUpLvlBX )				
		SELECT 
			srl.wCompNo, 
			srl.wCageCodeIn,
			CASE WHEN srl.wShowType IN ('', 'E') AND srl.wTelbSessionID IS NULL THEN '' ELSE srl.wTranNo END AS wTranNo,
			srl.wChipCode,
			srl.wCurrCode, 
			srl.wCardCode, 
			SUM(srl.wRolling) AS wRolling,
			SUM(CASE WHEN srl.wRollTypeCode = 'C' THEN srl.wRolling ELSE 0 END) AS wRoll_C,
			SUM(CASE WHEN srl.wRollTypeCode = 'S' THEN srl.wRolling ELSE 0 END) AS wRoll_S,
			SUM(CASE WHEN srl.wRollTypeCode = 'I' THEN srl.wRolling ELSE 0 END) AS wRoll_I,
			SUM(CASE WHEN srl.wRollTypeCode = 'CI' THEN srl.wRolling ELSE 0 END) AS wRoll_CI,
			SUM(CASE WHEN srl.wRollTypeCode = 'MI' THEN srl.wRolling ELSE 0 END) AS wRoll_MI,
			srl.wFxRate, 
			srl.wShowType, 
			srl.wPlayType, 
			srl.wIsMthInterestRoll, 
			srl.wIsLocalCapital, 
			srl.wRefNoBPlay, 
			srl.wYearMth,
			MAX(srl.wFxRateChip) AS wFxRateChip, 
			srl.wTelbSessionID, 
			srl.wIsEasyBet,
			srl.wSettleCurrCode,
			srl.wIsUpLvlBX
		FROM #sRollList srl
		WHERE
			wShowType IN ('', 'E', 'B', 'BX', 'BE')
		GROUP BY
			srl.wCompNo, 
			srl.wCageCodeIn, 
			CASE WHEN srl.wShowType IN ('', 'E') AND srl.wTelbSessionID IS NULL THEN '' ELSE srl.wTranNo END, 
			srl.wCardCode, 
			srl.wCurrCode, 
			srl.wChipCode, 
			srl.wPlayType, 
			srl.wShowType, 
			srl.wIsMthInterestRoll, 
			srl.wIsLocalCapital, 
			srl.wFxRate, 
			srl.wRefNoBPlay, 
			srl.wYearMth,
			srl.wTelbSessionID, 
			srl.wIsEasyBet,
			srl.wSettleCurrCode,
			srl.wIsUpLvlBX
		HAVING SUM(srl.wRolling) <> 0

		-- 轉碼轉入 即出咭
		;WITH cteGroupRoll AS (
			SELECT 
				cr.wCompNo, 
				cr.wCageCodeIn,
				cr.wChipCode, 
				cr.wCurrCode, 
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN cr.wCardCode ELSE '' END AS wCardCode, 
				SUM(cr.wRolling) AS wRolling,
				SUM(cr.wRoll_C) AS wRoll_C,
				SUM(cr.wRoll_S) AS wRoll_S,
				SUM(cr.wRoll_I) AS wRoll_I,
				SUM(cr.wRoll_CI) AS wRoll_CI,
				SUM(cr.wRoll_MI) AS wRoll_MI,
				ISNULL(msp.wPeriodCodeIn, CAST(cr.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001') AS wPeriodCodeIn,
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN @sEasyBetCodeIn ELSE @sInstCardCodeIn END AS wAgentCodeIn,
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN @sEasyBetCardCName ELSE @sInstCardCName END AS wCName,
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN @sEasyBetCardLineGrp ELSE @sInstCardLineGrp END AS wLineGrp,
				slcl.wCageCName,				
				cr.wFxRate,
				cr.wShowType,
				cr.wPlayType,
				cr.wIsMthInterestRoll, 
				cr.wIsLocalCapital,				
				ISNULL(cr.wFxRateChip, 1) AS wFxRateChip,
				CASE WHEN ISNULL(cr.wTelbSessionID, 0) <> 0 THEN '9999999999' ELSE cr.wTelbSessionID END AS wTelbSessionID,
				cr.wSettleCurrCode,
				CASE WHEN cr.wShowType = 'BX' AND ISNULL(ibl.InstantCardCodeIn, '') <> '' THEN cr.wRefNoBPlay ELSE '' END AS wSettleInstantRefNo,
				cr.wIsEasyBet
			FROM #sTmpRollTranDtl cr
			INNER JOIN #sLocCompList slcl
				ON slcl.wCompNo = cr.wCompNo
				AND slcl.wCageCodeIn = cr.wCageCodeIn
			LEFT JOIN dbo.mSettlePeriod msp
				ON msp.wCompNo = cr.wCompNo 
				AND msp.wCageCodeIn = cr.wCageCodeIn 
				AND msp.wYear + msp.wMonth = cr.wYearMth
			LEFT JOIN #sInstant_BX_List ibl
				ON cr.wRefNoBPlay = ibl.wRefNo
			GROUP BY 
				cr.wCompNo, 
				cr.wCageCodeIn,
				cr.wChipCode, 
				cr.wCurrCode, 
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN cr.wCardCode ELSE '' END, 
				ISNULL(msp.wPeriodCodeIn, CAST(cr.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN @sEasyBetCodeIn ELSE @sInstCardCodeIn END,
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN @sEasyBetCardCName ELSE @sInstCardCName END,
				CASE WHEN cr.wIsEasyBet = 'Y' AND cr.wShowType IN ('B', 'BX', 'BE') THEN @sEasyBetCardLineGrp ELSE @sInstCardLineGrp END,
				slcl.wCageCName,				
				cr.wFxRate,
				cr.wShowType,
				cr.wPlayType,
				cr.wIsMthInterestRoll, 
				cr.wIsLocalCapital,				
				ISNULL(cr.wFxRateChip, 1),
				CASE WHEN ISNULL(cr.wTelbSessionID, 0) <> 0 THEN '9999999999' ELSE cr.wTelbSessionID END,
				cr.wSettleCurrCode,
				CASE WHEN cr.wShowType = 'BX' AND ISNULL(ibl.InstantCardCodeIn, '') <> '' THEN cr.wRefNoBPlay ELSE '' END,
				cr.wIsEasyBet
			HAVING SUM(cr.wRolling) <> 0
		)
		INSERT INTO #sRollTranDtl
				( wCompNo, wCageCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRolling, wRoll_C, wRoll_S, wRoll_I, wRoll_CI,
					wRoll_MI, wRemark, wSetType, wPeriodCodeIn, wAgentCodeIn, wCName, wLineGrp, wCageCName, wXML, wFxRate,
					wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleInstantRefNo )					
		SELECT 
			cr.wCompNo, 
			cr.wCageCodeIn, 
			'' AS wTranNo,
			cr.wChipCode, 
			cr.wCurrCode, 
			cr.wCardCode, 
			cr.wRolling,
			cr.wRoll_C,
			cr.wRoll_S,
			cr.wRoll_I,
			cr.wRoll_CI,
			cr.wRoll_MI,
			CASE WHEN cr.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
				'[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName +
				N' 日期:' + CONVERT(VARCHAR(16), @sCurDateTime, 120) +
				N' 即出:' + dbo.FormatNumber(CAST(cr.wRolling AS DECIMAL(38, 4)) / 10000, 4, 1) + N'萬]'+
				N'轉碼' + CASE WHEN cr.wShowType IN ('', 'E') THEN '' ELSE '(' + cr.wShowType + N'數)' END + N'轉入' AS wRemark,
			'KEY' AS wSetType,
			cr.wPeriodCodeIn,
			cr.wAgentCodeIn,
			cr.wCName,
			cr.wLineGrp,
			cr.wCageCName,
			NULL,
			cr.wFxRate,
			cr.wShowType,
			cr.wPlayType,
			cr.wIsMthInterestRoll, 
			cr.wIsLocalCapital,
			'', 
			cr.wFxRateChip,
			cr.wTelbSessionID,
			cr.wSettleCurrCode,
			cr.wSettleInstantRefNo
		FROM cteGroupRoll cr		


		-- 扣代理 轉碼				
		INSERT INTO #sRollTranDtl
				( wCompNo, wCageCodeIn, wTranNo, wChipCode, wCurrCode, wCardCode, wRolling, wRoll_C, wRoll_S, wRoll_I, wRoll_CI,
					wRoll_MI, wRemark, wSetType, wPeriodCodeIn, wAgentCodeIn, wCName, wLineGrp, wCageCName, wXML, wFxRate,
					wShowType, wPlayType, wIsMthInterestRoll, wIsLocalCapital, wRefNoBPlay, wFxRateChip, wTelbSessionID, wSettleCurrCode, wSettleInstantRefNo )					
		SELECT 
			cr.wCompNo, 
			cr.wCageCodeIn, 
			--CASE WHEN cr.wIsUpLvlBX = 'Y' THEN '' ELSE cr.wTranNo END,
			CASE WHEN cr.wTelbSessionID > 0 THEN cr.wTranNo ELSE '' END,
			cr.wChipCode, 
			cr.wCurrCode, 
			cr.wCardCode, 
			cr.wRolling * -1,
			cr.wRoll_C * -1,
			cr.wRoll_S * -1,
			cr.wRoll_I * -1,
			cr.wRoll_CI * -1,
			cr.wRoll_MI * -1,
			CASE WHEN cr.wIsEasyBet = 'Y' THEN N'[好E投]' ELSE '' END +
				'[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName +
				N' 日期:' + CONVERT(VARCHAR(16), @sCurDateTime, 120) +
				N' 即出:' + dbo.FormatNumber(CAST(cr.wRolling AS DECIMAL(38, 4)) / 10000, 4, 1) + N'萬]' +
				CASE WHEN cr.wShowType IN ('', 'E') THEN '' ELSE '(' + cr.wShowType + N'數)' END AS wRemark,
			'KEY' AS wSetType,
			ISNULL(msp.wPeriodCodeIn, CAST(cr.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001') AS wPeriodCodeIn,
			@pAgentCodeIn,
			@sAgentCName,
			@sLineGrp,
			slcl.wCageCName,
			NULL,
			cr.wFxRate,
			cr.wShowType,
			cr.wPlayType,
			cr.wIsMthInterestRoll, 
			cr.wIsLocalCapital,
			CASE WHEN cr.wIsUpLvlBX = 'Y' THEN '' ELSE cr.wRefNoBPlay END, 
			ISNULL(cr.wFxRateChip, 1) AS wFxRateChip,
			cr.wTelbSessionID,
			cr.wSettleCurrCode,
			CASE WHEN cr.wIsUpLvlBX = 'Y' THEN cr.wRefNoBPlay ELSE '' END
		FROM #sTmpRollTranDtl cr
		INNER JOIN #sLocCompList slcl
			ON slcl.wCompNo = cr.wCompNo
			AND slcl.wCageCodeIn = cr.wCageCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wCompNo = cr.wCompNo 
			AND msp.wCageCodeIn = cr.wCageCodeIn 
			AND msp.wYear + msp.wMonth = cr.wYearMth

				
		-- 如果, 有Roling 未離場Status='O', 先處理相對同類先
		;WITH cteOpenRoll AS (
			SELECT
				d.wAgentCodeIn, 
				d.wCompNo, 
				d.wCageCodeIn, 
				h.wCardCode, 
				h.wChipCode, 
				d.wCurrCode, 
				ISNULL(h.wPlayType, '') AS wPlayType, 
				h.wShowType,
				MAX(d.wIsLocalCapital) AS wIsLocalCapital
			FROM dbo.eRollTran h WITH (NOLOCK)
			INNER JOIN dbo.eRollTranDtl d WITH (NOLOCK) 
				ON d.wTranNo = h.wTranNo
			WHERE
				h.wStatus='O' 
				AND ISNULL(h.wShowType ,'') IN ('', 'E')
				AND d.wAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRollTranDtl)
				AND d.wYear + d.wMonth = @pYearMth
				AND ISNULL(h.wProgramCentreRID, 0) = 0
			GROUP BY
				d.wAgentCodeIn, 
				d.wCompNo, 
				d.wCageCodeIn, 
				h.wCardCode, 
				h.wChipCode, 
				d.wCurrCode, 
				h.wShowType,
				ISNULL(h.wPlayType,'')
		)
		UPDATE s
		SET 
			s.wSortKey = 0
		FROM #sRollTranDtl s
		INNER JOIN cteOpenRoll r 
			ON r.wAgentCodeIn = s.wAgentCodeIn
			AND r.wCompNo = s.wCompNo 
			AND r.wCageCodeIn = s.wCageCodeIn 
			AND r.wCardCode = s.wCardCode
			AND r.wChipCode = s.wChipCode 
			AND r.wCurrCode = s.wCurrCode
			AND r.wPlayType = ISNULL(s.wPlayType,'') 
			AND r.wShowType = s.wShowType
			AND r.wIsLocalCapital = s.wIsLocalCapital
	END


	------------------------------------------------------------------------------------------------
	-- Update CardCode 
	INSERT INTO @sCompCardCodeLst (
		wSeqNo,
		wAgentCodeIn,
		wCompNo,
		wChipCode,
		wCurrCode,
		wShowType,
		wCardCode
		)
	SELECT ROW_NUMBER() OVER (
			PARTITION BY ds.wAgentCodeIn, ds.wCompNo ORDER BY ds.wChipCode
			),
		ds.wAgentCodeIn,
		ds.wCompNo,
		ds.wChipCode,
		ds.wCurrCode,
		ds.wShowType,
		''
	FROM #sRollTranDtl ds
	WHERE ds.wTranNo = ''
	GROUP BY ds.wAgentCodeIn,
		ds.wCompNo,
		ds.wChipCode,
		ds.wCurrCode,
		ds.wShowType

	DECLARE @merge_cursor CURSOR
	SET @merge_cursor = CURSOR FAST_FORWARD FOR SELECT wAgentCodeIn, wCompNo, wShowType, wCurrCode, COUNT(1) AS wCount FROM @sCompCardCodeLst GROUP BY wAgentCodeIn, wCompNo, wShowType, wCurrCode
				
	OPEN @merge_cursor
				
	FETCH NEXT FROM @merge_cursor INTO @curAgentCodeIn, @curCompNo, @curShowType, @curCurCode, @sCount
				
	WHILE @@FETCH_STATUS = 0
	BEGIN

		IF @curShowType NOT IN ('B', 'BE', 'BX')
		BEGIN
			SET @curCardType = 'APLAY' + CASE WHEN @curCurCode = 'CNY' THEN '_CNY' ELSE '' END

			INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
			EXEC spq.GetCardCodeV2
				@pCompNo = @curCompNo, -- int
				@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
				@pType = @curCardType, -- varchar(10)
				@pRefNo = '', -- varchar(20)
				@pUsingCardCodeXML = NULL -- xml
		END
		ELSE
		BEGIN
			SET @curCardType = 'BPLAY' + CASE WHEN @curCurCode = 'CNY' THEN '_CNY' ELSE '' END

			INSERT INTO #tmpCardCodeLst ( wCardCode, wIsNewCode )
			EXEC spq.GetCardCodeV2 
				@pCompNo = @curCompNo, -- int
				@pAgentCodeIn = @curAgentCodeIn, -- varchar(14)
				@pType = @curCardType, -- varchar(10)
				@pRefNo = '', -- varchar(20)
				@pUsingCardCodeXML = NULL -- xml
		END

		UPDATE scccl
		SET scccl.wCardCode = c.wCardCode
		FROM @sCompCardCodeLst scccl
		INNER JOIN #tmpCardCodeLst c
			ON c.RowID = scccl.wSeqNo
		WHERE scccl.wCompNo = @curCompNo
			AND scccl.wAgentCodeIn = @curAgentCodeIn
			AND scccl.wShowType = @curShowType

		TRUNCATE TABLE #tmpCardCodeLst

		FETCH NEXT FROM @merge_cursor INTO @curAgentCodeIn, @curCompNo, @curShowType, @curCurCode, @sCount
	END
				
	CLOSE @merge_cursor 
	DEALLOCATE @merge_cursor 
		
	UPDATE sdsrd
	SET sdsrd.wCardCode = scccl.wCardCode
	--SELECT * 
	FROM #sRollTranDtl sdsrd
	LEFT JOIN @sCompCardCodeLst scccl
		ON scccl.wCompNo = sdsrd.wCompNo
			AND scccl.wChipCode = sdsrd.wChipCode
			AND scccl.wShowType = sdsrd.wShowType
			AND scccl.wAgentCodeIn = sdsrd.wAgentCodeIn
	WHERE sdsrd.wTranNo = ''

	INSERT INTO #sSettleTranInstant
			( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn,
				wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll,
				wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm,
				wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain,
				wCommission, wCommissionCutoff, wSettleCurrCode, wSettleFxRate, wSettleCommissionCutoff, wStatus,
				wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain,
				wToAgentCodeIn, wRemark, wRefSettleTranNo, wToExpCardCodeIn, wType, wVoidCompNo, wVoidDate, wVoidDateTime,
				wVoidUpdBy, wVoidUpdDt, wVoidShift, wReferRID, wDeductExpOpt, wToExpCard1CodeIn, wToExpCard2CodeIn,
				wToBFExpCardCodeIn, wToDiffCardCodeIn, wRefChipMoveTranNo, wFxRate, wPaidAtMacau, wLocationGrp,
				wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD,
				wCommissionCutoffHKD, wCustomerRid, wRemarkCancel, wEliteMember, wToBPlayAgentCodeIn, wBPlayChipTranRid,
				wBPlaySettleRidLst, wMI_Roll, wMI_Drink, wMI_Comm, wAuthBy, wVoidAuthBy, wUpLvlAgentCodeIn,
				wToEasyBetAgentCodeIn )
	SELECT 
		(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), @sCompNoMain, @sCageCodeInMain, @sSettleTranNo, @pYearMth, @pDate, @sCurDateTime, @sShift, @pSettleType, e.wAgentCodeIn, 
		MAX(wCurrCode), SUM(ISNULL(wC_Roll,0)), SUM(ISNULL(wC_Comm,0)), SUM(ISNULL(wC_Drink,0)), SUM(ISNULL(wS_Roll,0)), SUM(ISNULL(wS_Comm,0)), SUM(ISNULL(wS_Drink,0)), SUM(ISNULL(wI_Roll,0)), SUM(ISNULL(wI_Comm,0)), SUM(ISNULL(wI_Drink,0)),
		SUM(ISNULL(wCI_Roll,0)), SUM(ISNULL(wCI_Comm,0)), SUM(ISNULL(wCI_Drink,0)), SUM(ISNULL(wBFDrink,0)), SUM(ISNULL(wBFDrinkDeduct,0)), SUM(ISNULL(wBFExp,0)), SUM(ISNULL(wBFExpDeduct,0)), SUM(ISNULL(wPenalty,0)), SUM(ISNULL(wPenaltyDeduct,0)),
		SUM(ISNULL(wCurTotComm,0)), SUM(ISNULL(wCurTotDrink,0)), SUM(ISNULL(wCurTotExp,0)), SUM(ISNULL(wCurTotExp_Card,0)), SUM(ISNULL(wDrinkToNextMonth,0)), SUM(ISNULL(wDrinkToCash,0)), SUM(ISNULL(wDrinkRemain,0)), SUM(ISNULL(wExpRemain,0)),
		SUM(ISNULL(wCommission,0)), SUM(ISNULL(wCommission,0)), NULL, NULL, NULL, 'C',
		@sCompNoMain, @pDate, @sShift, MAX(e.wUpdBy), MAX(e.wUpdDt), MAX(e.wUpdBy), MAX(e.wUpdDt), @pLineGrp, SUM(ISNULL(wCurTotDrinkRemain,0)), 
		@sInstCardCodeIn, @pRemark, NULL AS wRefSettleTranNo, NULL AS wToExpCardCodeIn, 'NORMAL', NULL AS wVoidCompNo, NULL AS wVoidDate, NULL AS wVoidDateTime,
		NULL AS wVoidUpdBy, NULL AS wVoidUpdDt, NULL AS wVoidShift, NULL AS wReferRID, @pDeductExpOpt, NULL AS wToExpCard1CodeIn, @sExpCard2CodeIn,
		@sBFExpCardCodeIn, NULL, NULL AS wRefChipMoveTranNo, MAX(wFxRate), 'N' AS wPaidAtMacau, @pLocationGrp,
		@pGlobalPointFxRate, 0 AS wGlobalPoint_InHKD, 0 AS wGlobalPoint_InForeignCurr, SUM(ISNULL(wCommissionHKD,0)),
		SUM(ISNULL(wCommissionHKD,0)) AS wCommissionCutoffHKD, @pCustomerRid, NULL AS wRemarkCancel, NULL AS wEliteMember, @sBPlayCardCodeIn, NULL AS wBPlayChipTranRid,
		NULL AS wBPlaySettleRidLst, SUM(ISNULL(wMI_Roll,0)), SUM(ISNULL(wMI_Drink,0)), SUM(ISNULL(wMI_Comm,0)), @pAuthby, NULL AS wVoidAuthBy, @sUpLvlAgentCodeIn, @sEasyBetCodeIn				
	FROM #sSettleTranInstantDtl e
	WHERE 
		wTranType = 'H'
	GROUP BY 
		wAgentCodeIn

	;WITH cteAgentAmt AS (
		SELECT 
			@pAgentCodeIn AS wAgentCodeIn,
			SUM(e.wBFDrink) AS wBFDrink,
			SUM(e.wBFExp) AS wBFExp,
			SUM(e.wBFExpDeduct) AS wBFExpDeduct,
			SUM(e.wPenaltyDeduct) AS wPenaltyDeduct,
			SUM(e.wPenalty) AS wPenalty,
			SUM(e.wGlobalPoint_InHKD) AS wGlobalPoint_InHKD,
			SUM(e.wGlobalPoint_InForeignCurr) AS wGlobalPoint_InForeignCurr
		FROM #sMthEndLst e 
		WHERE e.wTranType = 'H'
	)
	UPDATE h 
	SET	 
 		h.wBFDrink = s.wBFDrink,
		h.wBFExp = s.wBFExp,
		h.wBFExpDeduct = s.wBFExpDeduct,
		h.wPenaltyDeduct = s.wPenaltyDeduct,
		h.wPenalty = s.wPenalty,
		h.wGlobalPoint_InHKD = s.wGlobalPoint_InHKD,
		h.wGlobalPoint_InForeignCurr = s.wGlobalPoint_InForeignCurr
	FROM #sSettleTranInstant h
	LEFT join cteAgentAmt s 
		ON s.wAgentCodeIn = h.wAgentCodeIn
	
	-- #23 Insert #sChipTran by case
	;WITH cteCommDtlSum AS (
		-- 更新即出時的地區, 結算貨幣同貨幣有唔同, 就去晒澳門中央	
		SELECT
			CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END AS wSettleCompNo,
			CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END as wSettleCageCodeIn,
			c.wSettleCurrCode AS wCurrCode,
			SUM(c.wComm) AS wComm
		FROM #sCommListDtlSum c
		WHERE
			wTranType = 'HD'
			AND wShowType IN ('', 'E')
		GROUP BY
			CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END,
			CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END,
			c.wSettleCurrCode
	)
	INSERT INTO #sChipTran
			( wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
				wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType,
				wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow,
				wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy,
				wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark )
	SELECT
		c.wSettleCompNo, c.wSettleCageCodeIn , @pDate, @sCurDateTime, @sShift, @pDate, 1, 'CR', @sInstCardCodeIn, @sInstCardCName, 
		NULL, 'HKD', c.wCurrCode, cu.wFxRateDaily AS wFxRate, ROUND(c.wComm, 0, 1), 0, 0, 0, 'STORE_C', 'B', 
		'[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出]' + N',勾取客戶(' + @sCompFinalDescLst + N')轉碼', 'O', NULL, 0, 0, ISNULL(msp.wPeriodCodeIn, CAST(c.wSettleCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
		0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N', NULL, NULL, 
		NULL, NULL, @sInstCustRid, @sSettleTranNo, 'AP' AS wKey, '[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出]' + N',存('+lc.wCName+N')轉碼佣金'
	FROM cteCommDtlSum c
	INNER JOIN #sLocCompList lc 
		ON lc.wCompNo = c.wSettleCompNo 
		AND lc.wCageCodeIn = c.wSettleCageCodeIn -- #1
	LEFT JOIN #sCurrList cu 
		ON cu.wCurr = c.wCurrCode 
		AND cu.wToCurr = 'HKD'
	LEFT JOIN dbo.mSettlePeriod msp 
		ON msp.wCompNo = c.wSettleCompNo 
		AND msp.wCageCodeIn = c.wSettleCageCodeIn 
		AND msp.wYear + msp.wMonth = @pYearMth
	WHERE
		ROUND(c.wComm, 0, 1) <> 0

	-- B Play Commission
	IF @sBPlayCardCodeIn <> '' AND EXISTS (SELECT wCurrCode FROM #sCommListDtlSum WHERE wTranType = 'CD' AND wShowType = 'B')
	BEGIN
		-- 好e投唔用B佣卡
		;WITH cteEasyBetBPlayLst AS (
			SELECT 
				DISTINCT sebbpl.wRefNo
			FROM #sEasyBetBPlayLst sebbpl
		),			
		cteCommDtlSum AS (
			SELECT
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END AS wSettleCompNo,
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END as wSettleCageCodeIn,
				c.wSettleCurrCode AS wCurrCode,
				SUM(c.wComm) AS wComm,
				-- 如果係上線食BX轉碼數, 由上線存卡扣錢, 唔用B佣卡扣, 除非由上線俾
				CASE WHEN sebbpl.wRefNo IS NULL THEN 
					CASE WHEN (ISNULL(ibl.InstantCardCodeIn, '') = '' AND c.wShowType = 'BX') OR (@sSecretInstantCodeIn = '' AND c.wShowType = 'B') THEN 
						@sBPlayCardCodeIn 
					ELSE 
						@sSecretInstantCodeIn END ELSE @sEasyBetCodeIn END AS wAgentCodeIn,
				CASE WHEN sebbpl.wRefNo IS NULL THEN 
					CASE WHEN (ISNULL(ibl.InstantCardCodeIn, '') = '' AND c.wShowType = 'BX') OR (@sSecretInstantCodeIn = '' AND c.wShowType = 'B') THEN 
						@sBPlayCardCName 
					ELSE 
						@sSecretInstantCardCName END ELSE @sEasyBetCardCName END AS wDepositor
			FROM #sCommListDtlSum c
			LEFT JOIN cteEasyBetBPlayLst sebbpl
				ON c.wRefNoBPlay = sebbpl.wRefNo
			LEFT JOIN #sInstant_BX_List ibl
				ON ibl.wRefNo = c.wRefNoBPlay
			WHERE
				wTranType = 'HD'
				AND wShowType IN ('B', 'BX')
			GROUP BY
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END,
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END, 
				c.wSettleCurrCode, 
				sebbpl.wRefNo,
				ISNULL(ibl.InstantCardCodeIn, ''),
				c.wShowType
		)
		INSERT INTO #sChipTran
				( wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
					wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType,
					wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow,
					wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy,
					wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark)
		SELECT
			c.wSettleCompNo, c.wSettleCageCodeIn, @pDate, @sCurDateTime, @sShift, @pDate, 1, 'CR',
			c.wAgentCodeIn, c.wDepositor, NULL, 'HKD', c.wCurrCode, cu.wFxRateDaily AS wFxRate, ROUND(c.wComm, 0, 1), 0, 0, 0,
			'STORE_C', 'B', '[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出]' + N',勾取客戶(' + @sCompFinalDescLst + N')轉碼', 'O', NULL,
			0, 0, ISNULL(msp.wPeriodCodeIn, CAST(c.wSettleCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sBPlayCardCustRid, @sSettleTranNo + 'B', 'BP' AS wKey,-- B Play
			'[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出]' + N',存(' + lc.wCName + N')轉碼佣金'
		FROM cteCommDtlSum c
		INNER JOIN #sLocCompList lc 
			ON lc.wCompNo = c.wSettleCompNo 
			AND lc.wCageCodeIn = c.wSettleCageCodeIn -- #1
		LEFT JOIN #sCurrList cu 
			ON cu.wCurr = c.wCurrCode  
			AND cu.wToCurr = 'HKD'
		LEFT JOIN dbo.mSettlePeriod msp 
			ON msp.wCompNo = c.wSettleCompNo 
			AND msp.wCageCodeIn = c.wSettleCageCodeIn 
			AND msp.wYear + msp.wMonth = @pYearMth
		WHERE
			ROUND(c.wComm, 0, 1) <> 0
	END

	-- BE Comm
	IF @sEasyBetCodeIn <> '' AND EXISTS (SELECT wCurrCode FROM #sCommListDtlSum WHERE wTranType = 'CD' AND wShowType = 'BE')
	BEGIN
		-- 好e投唔用B佣卡 ... e城 ... 有B單用B佣卡
		;WITH cteCommDtlSum AS (
			SELECT
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END AS wSettleCompNo,
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END as wSettleCageCodeIn,
				c.wSettleCurrCode AS wCurrCode,
				SUM(c.wComm) AS wComm,
				-- 如果係上線食BE轉碼數, 由上線存卡扣錢, 唔用B佣卡扣, 除非由上線俾
				CASE WHEN ISNULL(c.wRefNoBPlay, '') <> '' THEN 
					CASE WHEN (ISNULL(ibl.InstantCardCodeIn, '') = '' AND ISNULL(ebpt.wIsSecretPlay, '') = 'Y') OR @sSecretInstantCodeIn = '' THEN 
						@sBPlayCardCodeIn 
					ELSE 
						@sSecretInstantCodeIn END ELSE @sEasyBetCodeIn END AS wAgentCodeIn,
				CASE WHEN ISNULL(c.wRefNoBPlay, '') <> '' THEN 
				CASE WHEN (ISNULL(ibl.InstantCardCodeIn, '') = '' AND ISNULL(ebpt.wIsSecretPlay, '') = 'Y') OR @sSecretInstantCodeIn = '' THEN 
						@sBPlayCardCName 
					ELSE 
						@sSecretInstantCardCName END ELSE @sEasyBetCardCName END AS wDepositor,
				CASE WHEN ISNULL(c.wRefNoBPlay, '') = '' THEN '' ELSE 'BTA' END AS wRefNoBPlay
			FROM #sCommListDtlSum c
			LEFT JOIN dbo.eBPlayTran ebpt
				ON ebpt.wRefNo = c.wRefNoBPlay
			LEFT JOIN #sInstant_BX_List ibl
				ON ibl.wRefNo = c.wRefNoBPlay
			WHERE
				c.wTranType = 'HD'
				AND c.wShowType = 'BE'
			GROUP BY
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN 95 ELSE c.wSettleCompNo END,
				CASE WHEN c.wCurrCode <> c.wSettleCurrCode THEN '9500000001' ELSE c.wSettleCageCodeIn END, 
				c.wSettleCurrCode,
				c.wRefNoBPlay,
				ISNULL(ibl.InstantCardCodeIn, ''),
				c.wShowType,
				ISNULL(ebpt.wIsSecretPlay, '')
		)
		INSERT INTO #sChipTran
				( wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType, wAgentCodeIn, wDepositor,
					wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType,
					wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn, wPrtPage, wPrtRow,
					wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy,
					wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark )
		SELECT
			c.wSettleCompNo, c.wSettleCageCodeIn, @pDate , @sCurDateTime, @sShift, @pDate, 1, 'CR',
			c.wAgentCodeIn, c.wDepositor, NULL, 'HKD', c.wCurrCode, cu.wFxRateDaily AS wFxRate, ROUND(c.wComm, 0, 1), 0, 0, 0,
			'STORE_C', 'B',  '[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出]' + N',勾取客戶(' + @sCompFinalDescLst + N')轉碼', 'O', NULL,
			0, 0, ISNULL(msp.wPeriodCodeIn, CAST(c.wSettleCompNo AS VARCHAR(2)) + '_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sEasyBetCustRid, @sSettleTranNo + 'B', 'BP' AS wKey,		-- B Play
			'[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出]' + N',存(' + lc.wCName + N')轉碼佣金'
		FROM cteCommDtlSum c
		INNER JOIN #sLocCompList lc 
			ON lc.wCompNo = c.wSettleCompNo 
			AND lc.wCageCodeIn = c.wSettleCageCodeIn -- #1
		LEFT JOIN #sCurrList cu 
			ON cu.wCurr = c.wCurrCode 
			AND cu.wToCurr = 'HKD'
		LEFT JOIN dbo.mSettlePeriod msp 
			ON msp.wCompNo = c.wSettleCompNo 
			AND msp.wCageCodeIn = c.wSettleCageCodeIn 
			AND msp.wYear + msp.wMonth = @pYearMth
		WHERE
			ROUND(c.wComm, 0, 1) <> 0
	END

	INSERT INTO #sSettleTranInstantDtlSum
			(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
			wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
			wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wCommOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID, wPt_CurrCode, wPt_SettleCurrCode, wPt_FxRateDaily)
	SELECT 
		(ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), @sSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
		wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, 'NORMAL' AS wType, wIsMthInterestRoll, wIsLocalCapital,
		wFxRateRoll, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wCommDtlOrg, wCommRate, wDrinkRate, wFxRateChip, wTelbSessionID,
		CASE WHEN wTranType = 'HD' THEN wCurrCode ELSE '' END,
		CASE WHEN wTranType = 'HD' THEN wSettleCurrCode ELSE '' END,
		CASE WHEN wTranType = 'HD' THEN wSettleFxRate ELSE 0 END
	FROM #sCommListDtlSum

	-- B 數/BX 數 給與有關股東/公司
	DECLARE 
		@sBPlayAgentCodeIn				VARCHAR(14),
		@sBPlayRefNo					VARCHAR(20),
		@sBPlayCompNo					INT,
		@sBPlayCageCodeIn				VARCHAR(14),
		@sBPlayCurrCode					VARCHAR(3),
		@sBPlayShowType					VARCHAR(3),
		@sBPlayRolling					NUMERIC(18,4),
		@sBPlayCommission				NUMERIC(18,4),
		@sBPlayAgentCode				NVARCHAR(20),
		@sBPlayAgentCName				NVARCHAR(30),
		@sBPlayFxRate					NUMERIC(12,6),
		@sBPlayCommDesc					NVARCHAR(100),
		@sBPlayCustCodeIn				VARCHAR(14),
		@sBPlayCustCName				NVARCHAR(30),
		@sBPlayRefChipTranRID			BIGINT,
		@sBPlayPeriodCodeIn				VARCHAR(14)
	-------------------------------------------------------------------------------------------------------------------
	DECLARE gBPlay_cursor CURSOR FOR
		SELECT
			e.wAgentCodeIn_Share,
			e.wRefNoBPlay,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCurrCode,
			e.wShowType,
			SUM(e.wRolling) AS wRolling,
			ROUND(e.wCommission_Other,0,1),
			m.wAgentCode,
			m.wCName,
			cu.wFxRate
		FROM #sTmpRollList e
		INNER JOIN mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = e.wAgentCodeIn_Share
		LEFT JOIN dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') AS cu 
			ON cu.wCurr = e.wCurrCode
		WHERE
			ROUND(e.wCommission_Other, 0, 1) <> 0
		GROUP BY
			e.wAgentCodeIn_Share,
			e.wRefNoBPlay,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCurrCode,
			e.wShowType,
			ROUND(e.wCommission_Other, 0, 1),
			m.wAgentCode,
			m.wCName,
			cu.wFxRate

	OPEN gBPlay_cursor;
	FETCH NEXT FROM gBPlay_cursor INTO @sBPlayAgentCodeIn, @sBPlayRefNo, @sBPlayCompNo, @sBPlayCageCodeIn, @sBPlayCurrCode, @sBPlayShowType, @sBPlayRolling, @sBPlayCommission, @sBPlayAgentCode, @sBPlayAgentCName, @sBPlayFxRate
	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sBPlayCustCodeIn = ''
		SET @sBPlayCustCName = ''

		SELECT 
			TOP 1 
			@sBPlayCustCodeIn = c.RowID, 
			@sBPlayCustCName = c.wCustCName
		FROM dbo.mCustomer c
		LEFT JOIN mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = c.wAgentCodeIn 
			AND m.wCName = c.wCustCName
		WHERE
			m.wAgentCodeIn = @sBPlayAgentCodeIn 
			AND c.wStatus = 'A'

		SET @sBPlayPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @sBPlayCompNo AND msp.wCageCodeIn = @sBPlayCageCodeIn AND msp.wYear + msp.wMonth = @pYearMth)

		-- Create a new record at Customer Master
		IF ISNULL(@sBPlayCustCodeIn, '') = '' AND @pCreateRec = 'Y' AND @sTestMode = 'N'
		BEGIN
			SET @sBPlayCustCName = @sBPlayAgentCName
			EXEC spa.GetRowID @sCompNoMain, 'mCustomer', @sRID OUTPUT;
			INSERT INTO mCustomer 
				(RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
					wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
			SELECT 
				@sRID AS RowID, @pCompNo, @pCageCodeIn, @sBPlayCustCodeIn,  @sBPlayCustCName , NULL AS wCustEName, NULL AS wNickName,
				NULL AS wFeatureRemark, NULL AS wLikeRemark, 'A' AS wStatus, 'CHIP' AS wType, CAST(@pUpdBy AS bigint) AS wUpdBy, getdate() AS wUpdDt,
				NULL AS wIDNo, NULL AS wEliteCodeIn

			SET @sBPlayCustCodeIn = @sRID
		END
		SET @sBPlayCommDesc = @sBPlayCurrCode + ':' + dbo.FormatNumber(@sBPlayCommission, 4, 1)

		INSERT INTO #sChipTran (wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
                        wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
                        wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
                        wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
                        wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
		SELECT
			@sBPlayCompNo, @sBPlayCageCodeIn, @pDate, @sCurDateTime, @sShift, @pDate, 1, 'CR',
			@sBPlayCardCodeIn, @sBPlayCardCName, NULL, 'HKD', @sBPlayCurrCode, @sBPlayFxRate AS wFxRate, @sBPlayCommission, 0, 0, 0,
			'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'B數單:'+ @sBPlayRefNo +N' - 勾取客戶('+@sBPlayCommDesc+N')佣金差額, 給予['+ @sBPlayAgentCode+']',
			'O', NULL,
			0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sBPlayCardCustRid, @sSettleTranNo+'S',
				-- B Play WITH Share
			'BS' AS wKey,
			-- B Ref No
			@sBPlayRefNo AS wKeyRefNo

		SET @sBPlayRefChipTranRID = 0

		-- Insert to eSettleTranInstantDtlSum
		SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
		INSERT INTO #sSettleTranInstantDtlSum 
			(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
			wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
		SELECT  
			@sStartRID + 1 AS RowID,
			@sSettleTranNo AS wSettleTranNo,
			@sBPlayCardCodeIn AS wAgentCodeIn,
			'S' AS wTranType,
			@sBPlayCompNo AS wSettleCompNo,
			@sBPlayCageCodeIn AS wSettleCageCodeIn,
			'' AS wRollType,
			'' AS wPlayType, '' AS wChipCode,
			@sBPlayCurrCode AS wCurrCode, '' AS wCardCode,
			@sBPlayShowType AS wShowType,
			@sBPlayRolling AS wRolling,
			(@sBPlayCommission * -1) AS wComm,
			0 AS wCommCutOff, 0 AS wCommDiff,
			@sBPlayRefChipTranRID AS wReferRID,
			'NORMAL' AS wType, '' AS wIsMthInterestRoll, '' AS wIsLocalCapital, 0 AS wFxRate,
			@sBPlayRefNo AS wRefNoBPlay


		INSERT INTO #sChipTran 
			(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
		SELECT
			@sBPlayCompNo, @sBPlayCageCodeIn, @pDate , @sCurDateTime, @sShift , @pDate, 1, 'CS',
			@sBPlayAgentCodeIn, @sBPlayAgentCName , NULL, 'HKD', @sBPlayCurrCode, @sBPlayFxRate AS wFxRate, @sBPlayCommission, 0, 0, 0,
			'STORE_C', 'B', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'B數單:'+ @sBPlayRefNo +N' - 勾取客戶('+@sBPlayCommDesc+N')佣金差額, 由['+@sBPlayCardCName+ N']存入',
			'O', NULL,
			0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sBPlayCustCodeIn, @sSettleTranNo+'S',
			'BS' AS wKey,
			-- B Ref No
			@sBPlayRefNo AS wKeyRefNo

		SET @sBPlayRefChipTranRID = 0

		-- Insert to eSettleTranInstantDtlSum
		SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
		INSERT INTO #sSettleTranInstantDtlSum 
			(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
			wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
		SELECT  
			@sStartRID + 1 AS RowID,
			@sSettleTranNo AS wSettleTranNo,
			@sBPlayAgentCodeIn AS wAgentCodeIn,
			'S' AS wTranType,
			@sBPlayCompNo AS wSettleCompNo, @sBPlayCageCodeIn AS wSettleCageCodeIn, '' AS wRollType,
			'' AS wPlayType, '' AS wChipCode,
			@sBPlayCurrCode AS wCurrCode, '' AS wCardCode,
			@sBPlayShowType AS wShowType,
			@sBPlayRolling AS wRolling,
			@sBPlayCommission AS wComm,
			0 AS wCommCutOff, 0 AS wCommDiff,
			@sBPlayRefChipTranRID AS wReferRID,
			'NORMAL' AS wType, '' AS wIsMthInterestRoll, '' AS wIsLocalCapital, 0 AS wFxRate,
			@sBPlayRefNo AS wRefNoBPlay

		FETCH NEXT FROM gBPlay_cursor INTO @sBPlayAgentCodeIn, @sBPlayRefNo, @sBPlayCompNo, @sBPlayCageCodeIn, @sBPlayCurrCode, @sBPlayShowType, @sBPlayRolling, @sBPlayCommission, @sBPlayAgentCode, @sBPlayAgentCName, @sBPlayFxRate
	END
	CLOSE gBPlay_cursor
	DEALLOCATE gBPlay_cursor
			
 
	-- BX數產生的積分 給與有關股東/公司
	DECLARE 
		@sBPlayPointAgentCodeIn			VARCHAR(14),
		@sBPlayPointRefNo				VARCHAR(20),
		@sBPlayPointCompNo				INT,
		@sBPlayPointCageCodeIn			VARCHAR(14),
		@sBPlayPointCurrCode			VARCHAR(3),
		@sBPlayPointShowType			VARCHAR(3),
		@sBPlayPointRolling				NUMERIC(18,4),
		@sBPlayPointCommission			NUMERIC(18,4),
		@sBPlayPointAgentCode			NVARCHAR(20),
		@sBPlayPointAgentCName			NVARCHAR(30),
		@sBPlayPointFxRate				NUMERIC(12,6),
		@sBPlayPointDesc				NVARCHAR(100),
		@sBPlayPointCustCodeIn			VARCHAR(14),
		@sBPlayPointCustCName			NVARCHAR(30),
		@sBPlayPointRefChipTranRID		BIGINT,
		@sBPlayPointSettleDrink			NUMERIC(18,4),
		@sBPlayPointPeriodCodeIn		VARCHAR(14)
	-------------------------------------------------------------------------------------------------------------------
	DECLARE gBPlay_cursor CURSOR FOR
		SELECT	
			e.wAgentCodeIn_Drink,
			e.wRefNoBPlay,
			e.wCompNo,
			e.wCageCodeIn,
			e.wCurrCode,
			e.wShowType,
			e.wRolling,
			m.wAgentCode,
			m.wCName,
			cu.wFxRate,
			ROUND(e.wSettleDrink,0,1) AS wSettleDrnk
		FROM #sTmpRollList e
		INNER JOIN mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = e.wAgentCodeIn_Drink
		LEFT JOIN dbo.fnGetCurrList('', 'HKD', @pYearMth, '', '') AS cu 
			ON cu.wCurr = e.wCurrCode
		WHERE
			ROUND(e.wSettleDrink, 0, 1) <> 0
			AND e.wShowType = 'BX'

	OPEN gBPlay_cursor;
	FETCH NEXT FROM gBPlay_cursor INTO @sBPlayPointAgentCodeIn, @sBPlayPointRefNo, @sBPlayPointCompNo, @sBPlayPointCageCodeIn, @sBPlayPointCurrCode, @sBPlayPointShowType, @sBPlayPointRolling,
										@sBPlayPointAgentCode, @sBPlayPointAgentCName, @sBPlayPointFxRate, @sBPlayPointSettleDrink

	WHILE @@FETCH_STATUS = 0
	BEGIN
		SET @sBPlayPointCustCodeIn = ''
		SET @sBPlayPointCustCName = ''
		SELECT 
			TOP 1 
			@sBPlayPointCustCodeIn = c.RowID, 
			@sBPlayPointCustCName = c.wCustCName
		FROM dbo.mCustomer c
		LEFT JOIN mAgent m WITH (NOLOCK) 
			ON m.wAgentCodeIn = c.wAgentCodeIn 
			AND m.wCName = c.wCustCName
		WHERE
			m.wAgentCodeIn = @sBPlayPointAgentCodeIn 
			AND c.wStatus = 'A'

		-- Create a new record at Customer Master
		IF ISNULL(@sBPlayPointCustCodeIn,'') = '' AND @pCreateRec = 'Y' AND @sTestMode = 'N'
		BEGIN
			SET @sBPlayPointCustCName = @sBPlayPointAgentCName
			EXEC spa.GetRowID @sCompNoMain, 'mCustomer', @sRID OUTPUT;
			
			INSERT INTO mCustomer 
				(RowID, wCompNo, wCageCodeIn, wAgentCodeIn, wCustCName, wCustEName, wNickName,
				wFeatureRemark, wLikeRemark, wStatus, wType, wUpdBy, wUpdDt, wIDNo, wEliteCodeIn)
			SELECT @sRID AS RowID, @pCompNo, @pCageCodeIn, @sBPlayPointAgentCodeIn,  @sBPlayPointCustCName , NULL AS wCustEName, NULL AS wNickName,
							NULL AS wFeatureRemark, NULL AS wLikeRemark, 'A' AS wStatus, 'CHIP' AS wType, CAST(@pUpdBy AS bigint) AS wUpdBy, getdate() AS wUpdDt,
							NULL AS wIDNo, NULL AS wEliteCodeIn

			SET  @sBPlayPointCustCodeIn = @sRID
		END
		SET @sBPlayPointDesc=@sBPlayPointCurrCode +':'+ dbo.FormatNumber(@sBPlayPointSettleDrink, 4,1)
		SET @sBPlayPeriodCodeIn = (SELECT msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp WHERE msp.wCompNo = @sBPlayCompNo AND msp.wCageCodeIn = @sBPlayCageCodeIn AND msp.wYear + msp.wMonth = @pYearMth)

		INSERT INTO #sChipTran 
			(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
		SELECT
			@sBPlayPointCompNo, @sBPlayPointCageCodeIn, @pDate, @sCurDateTime, @sShift , @pDate, 1, 'CR',
			@sPointPayAgentCodeIn, @sPointPayCardCName, NULL, 'HKD', @sBPlayPointCurrCode, @sBPlayPointFxRate AS wFxRate, @sBPlayPointSettleDrink, 0, 0, 0,
			'STORE_C', 'B',  '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'BX數單:'+ @sBPlayPointRefNo + N' - '+  @sBPlayPointDesc+ N'積分, 給予['+ @sBPlayPointAgentCode+']',
			'O', NULL,
			0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayPointCompNo AS VARCHAR(2)) + '_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sBPlayPointCustCodeIn, @sSettleTranNo+'S',
				-- BX Play Drink
			'BD' AS wKey,
			-- BX Ref No
			@sBPlayPointRefNo AS wKeyRefNo


		SET @sBPlayRefChipTranRID =0

		-- Insert to eSettleTranInstantDtlSum
		SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
		INSERT INTO #sSettleTranInstantDtlSum 
			(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
			wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
		SELECT  
			@sStartRID + 1 AS RowID,
			@sSettleTranNo AS wSettleTranNo,
			@sPointPayAgentCodeIn AS wAgentCodeIn,
			'BD' AS wTranType,
			@sBPlayPointCompNo AS wSettleCompNo, @sBPlayPointCageCodeIn AS wSettleCageCodeIn, '' AS wRollType,
			'' AS wPlayType, '' AS wChipCode,
			@sBPlayCurrCode AS wCurrCode, '' AS wCardCode,
			@sBPlayShowType AS wShowType,
			@sBPlayRolling AS wRolling,
			(@sBPlayPointSettleDrink * -1) AS wComm,
			0 AS wCommCutOff, 0 AS wCommDiff,
			@sBPlayRefChipTranRID AS wReferRID,
			'NORMAL' AS wType, '' AS wIsMthInterestRoll, '' AS wIsLocalCapital, 0 AS wFxRate,
			@sBPlayPointRefNo AS wRefNoBPlay


		INSERT INTO #sChipTran 
			(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
            wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
            wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
            wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
            wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wKeyRefNo)
		SELECT
			@sBPlayPointCompNo, @sBPlayPointCageCodeIn, @pDate, @sCurDateTime, @sShift , @pDate, 1, 'CS',
			@sBPlayPointAgentCodeIn, @sBPlayPointAgentCName, NULL, 'HKD', @sBPlayPointCurrCode, @sBPlayFxRate AS wFxRate, @sBPlayPointSettleDrink, 0, 0, 0,
			'STORE_C', 'B', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]'+N'BX數單:'+ @sBPlayPointRefNo +N' -'+@sBPlayPointDesc+ N'積分, 由['+@sPointPayCardCName+ N']存入',
			'O', NULL,
			0, 0, ISNULL(@sBPlayPeriodCodeIn, CAST(@sBPlayPointCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy, @sCurDateTime, 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sBPlayPointCustCodeIn, @sSettleTranNo+'S',
			'BD' AS wKey,
			-- B Ref No
			@sBPlayPointRefNo AS wKeyRefNo

		SET @sBPlayRefChipTranRID = 0

		-- Insert to eSettleTranInstantDtlSum
		SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
		INSERT INTO #sSettleTranInstantDtlSum 
			(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
			wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay)
		SELECT  
			@sStartRID + 1 AS RowID,
			@sSettleTranNo AS wSettleTranNo,
			@sBPlayPointAgentCodeIn AS wAgentCodeIn,
			'BD' AS wTranType,
			@sBPlayPointCompNo AS wSettleCompNo, @sBPlayPointCageCodeIn AS wSettleCageCodeIn, '' AS wRollType,
			'' AS wPlayType, '' AS wChipCode,
			@sBPlayPointCurrCode AS wCurrCode, '' AS wCardCode,
			@sBPlayPointShowType AS wShowType,
			@sBPlayPointRolling AS wRolling,
			@sBPlayPointSettleDrink AS wComm,
			0 AS wCommCutOff, 0 AS wCommDiff,
			@sBPlayRefChipTranRID AS wReferRID,
			'NORMAL' AS wType, '' AS wIsMthInterestRoll, '' AS wIsLocalCapital, 0 AS wFxRate,
			@sBPlayPointRefNo AS wRefNoBPlay

		FETCH NEXT FROM gBPlay_cursor INTO @sBPlayPointAgentCodeIn, @sBPlayPointRefNo, @sBPlayPointCompNo, @sBPlayPointCageCodeIn, @sBPlayPointCurrCode, @sBPlayPointShowType, @sBPlayPointRolling,
											@sBPlayPointAgentCode, @sBPlayPointAgentCName, @sBPlayPointFxRate, @sBPlayPointSettleDrink

	END
	CLOSE gBPlay_cursor
	DEALLOCATE gBPlay_cursor

	-- Add #sSettleTranInstantDtlSum, wTranType - RPT
	SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
	INSERT INTO #sSettleTranInstantDtlSum 
		(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
		wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
		wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wItemCode, 
		wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, 
		wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD, wRpt_Philip_PHP, 
		wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
		wRpt_Korea_KRW, wRpt_Korea_CNY, 
		wRpt_Viet_HKD, wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		wRpt_Viet_VND, wRpt_Viet_USD,
		wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
	SELECT 
		@sStartRID +(ROW_NUMBER() OVER (ORDER BY wRpt_ItemCode)), @sSettleTranNo, @pAgentCodeIn, 'RPT',  0 AS wSettleCompNo, '' AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,
		'' AS wChipCode, '' AS wCurrCode, '' AS wCardCode, '' AS wShowType, 0 AS wRolling, 0 AS wComm, 0 AS wCommCutOff, 0 AS wCommDiff, 0 AS wReferRID,
		'NORMAL' AS wType, 'N' AS wIsMthInterestRoll, 'N' AS wIsLocalCapital,
		0 AS wFxRateRoll, '' AS wRefNoBPlay, '' AS wGuid, 0 AS wExpDeduct, 0 AS wBFExpDeduct,
		-- Report Fields
		wRpt_ItemCode,
		wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, 
		wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_TWD, wRpt_Philip_PHP, 
		wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
		wRpt_Korea_KRW, wRpt_Korea_CNY, 
		wRpt_Viet_HKD, wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		wRpt_Viet_VND, wRpt_Viet_USD,
		wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD
	FROM #sPointExpenseList


	-- Add #sSettleTranInstantDtlSum, wTranType - PT
	SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
	INSERT INTO #sSettleTranInstantDtlSum 
		(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
		wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
		wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wItemCode, wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount,
		wPt_NonShareAmount, wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, wPt_IsWynnShare)
	SELECT 
		@sStartRID +(ROW_NUMBER() OVER (ORDER BY wType)), @sSettleTranNo, @pAgentCodeIn, 'PT', 0 AS wSettleCompNo, '' AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,
		'' AS wChipCode, '' AS wCurrCode, '' AS wCardCode, '' AS wShowType, 0 AS wRolling, 0 AS wComm, 0 AS wCommCutOff, 0 AS wCommDiff, 0 AS wReferRID,
		'NORMAL' AS wType, 'N' AS wIsMthInterestRoll, 'N' AS wIsLocalCapital,
		0 AS wFxRateRoll, '' AS wRefNoBPlay, '' AS wGuid, 0 AS wExpDeduct, 0 AS wBFExpDeduct,
		-- Point Movment List
		wType AS wItemCode,
		wLocationGrp, wCurrCode, wShareAmount,
        wNonShareAmount, wSettleLocationGrp, wFxRateDaily, wDeductRatio, wSettleCurrCode, wShareSettleAmount, wNonShareSettleAmount, CASE WHEN wPointType = 'WYNN_POINT' THEN 'Y' ELSE 'N' END
	FROM #sExpSettleDtlList

	;WITH cteTran AS (
		SELECT 
			c.wSettleCompNo AS wCompNo, 
			c.wSettleCageCodeIn AS wCageCodeIn, 
			c.wSettleCurrCode AS wCurrCode,
			SUM(wBFExpDeduct) AS wTotalBFExp,
			(CASE WHEN wShowType IN ('','A','E') THEN '' ELSE 'B' END) AS wShowTypeGrp
		FROM #sCommListDtlSum c
		WHERE
			wTranType = 'HD'
			AND wBFExpDeduct <> 0
		GROUP BY
			wSettleCompNo, 
			wSettleCageCodeIn, 
			wSettleCurrCode, 
			(CASE WHEN wShowType IN ('','A','E') THEN '' ELSE 'B' END)
	)
	INSERT INTO #sChipTran 
		(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
        wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
        wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
        wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
        wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark, wShowTypeGrp)
	SELECT
		e.wCompNo, e.wCageCodeIn,
		@pDate , @sCurDateTime, @sShift , @pDate, 1, 'CS',
		@sBFExpCardCodeIn, @sBFExpCardCName , NULL, e.wCurrCode, e.wCurrCode, curr.wFxRateDaily, ROUND(e.wTotalBFExp, 0, 1), 	0, 0, 0,
		'STORE_C', 'B',  N'找前消費從['+@sAgentCode+@sAgentCName+N'於'+lc.wCName +N'即出轉入]', 'O', NULL, 0, 0, ISNULL(msp.wPeriodCodeIn, CAST(e.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
		0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy , @sCurDateTime, 0, 'N', 'N',
		NULL, NULL, NULL, NULL, @sBFExpCust, @sSettleTranNo, 'BE' AS wKey,
		N'支付前消費['+@sAgentCode+@sAgentCName+N'於'+lc.wCName +N'即出]' ,
		e.wShowTypeGrp
	FROM cteTran e
	inner JOIN #sLocCompList lc 
		ON lc.wCompNo = e.wCompNo 
		AND lc.wCageCodeIn = e.wCageCodeIn -- #1
	inner JOIN #sCurrList curr 
		ON curr.wCurr = e.wCurrCode
	LEFT JOIN dbo.mSettlePeriod msp 
		ON msp.wCompNo = e.wCompNo 
		AND msp.wCageCodeIn = e.wCageCodeIn 
		AND msp.wYear + msp.wMonth = @pYearMth
	WHERE
		curr.wToCurr = 'HKD'


	SELECT @sRecCount = COUNT(*) FROM #sCommListDtlSum c WHERE wTranType='HD' AND wExpDeduct<>0
	IF @sRecCount >0
	BEGIN
		-- 好e投唔用B佣卡
		;WITH cteEasyBetBPlayLst AS (
			SELECT DISTINCT sebbpl.wRefNo
			FROM #sEasyBetBPlayLst sebbpl
		),	
		cteTran AS (
			SELECT
				c.wSettleCompNo AS wCompNo,
				c.wSettleCageCodeIn AS wCageCodeIn,
				c.wSettleCurrCode AS wCurrCode,
				SUM(wExpDeduct) AS wExpDeduct,
				CASE WHEN sebbpl.wRefNo IS NULL THEN (CASE WHEN wShowType IN ('','A','E') THEN '' ELSE 
					CASE WHEN ISNULL(c.wRefNoBPlay, '') <> '' THEN CASE WHEN ebpt.wIsSecretPlay = '' THEN 'B' ELSE 'BX' END -- BE數有B單
					ELSE c.wShowType END END) ELSE 'E' END AS wShowTypeGrp
			FROM
				#sCommListDtlSum c
			LEFT JOIN cteEasyBetBPlayLst sebbpl
				ON c.wRefNoBPlay = sebbpl.wRefNo
			LEFT JOIN dbo.eBPlayTran ebpt
				ON ebpt.wRefNo = sebbpl.wRefNo
			WHERE
				wTranType = 'HD'
				AND wExpDeduct <> 0
			GROUP BY
				wSettleCompNo, wSettleCageCodeIn, wSettleCurrCode, sebbpl.wRefNo, 
				CASE WHEN sebbpl.wRefNo IS NULL THEN (CASE WHEN wShowType IN ('','A','E') THEN '' ELSE 
									CASE WHEN ISNULL(c.wRefNoBPlay, '') <> '' THEN CASE WHEN ebpt.wIsSecretPlay = '' THEN 'B' ELSE 'BX' END -- BE數有B單
									ELSE c.wShowType END END) ELSE 'E' END
		)

		INSERT INTO #sChipTran 
			(wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter, wTranType,
			wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCurrCode, wFxRate, wCashChip, wNNChip, wCashChip_ToNew, wNNChip_ToNew,
			wStoreType, wType, wRemark, wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
			wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash, wIsInternal, wIsInterest,
			wInterestYearMth, wAuthBy, wIOURefNo, wGuidType, wCustomerRid, wSettleInstantTranNo, wKey, wToRemark, wShowTypeGrp)
		SELECT
			clds.wCompNo, clds.wCageCodeIn, @pDate, SYSDATETIME(), @sShift, @pDate, 1, 'CS',
			@sExpCard2CodeIn, @sExpCard2CName, NULL, clds.wCurrCode, clds.wCurrCode , cu.wFxRateDaily, ROUND(clds.wExpDeduct,0,1), 0, 0, 0,
			'STORE_C', 'B', N'找消費從['+@sAgentCode+@sAgentCName+N'於'+@sCompCName + N'即出]轉入', 'O', NULL, 0, 0, ISNULL(msp.wPeriodCodeIn, CAST(clds.wCompNo AS VARCHAR(2)) + '_' + @pYearMth + '_001'),
			0 AS wPrgPage, 0 AS wPrtRow, NULL, NULL, @pUpdBy , GETDATE(), 0, 'N', 'N',
			NULL, NULL, NULL, NULL, @sExpCard2CustRid AS wCustomerRid, @sSettleTranNo, 'EX' AS wKey,
				N'支付消費['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]',
				clds.wShowTypeGrp
		FROM cteTran clds
		inner JOIN #sCurrList cu 
			ON cu.wCurr =clds.wCurrCode
		LEFT JOIN dbo.mSettlePeriod msp 
			ON msp.wCompNo = clds.wCompNo 
			AND msp.wCageCodeIn = clds.wCageCodeIn 
			AND msp.wYear + msp.wMonth = @pYearMth
		WHERE
			cu.wToCurr = 'HKD'
	END

	/*-----------------------------------
		-- Call Transfer Centre for Commission
		-- wKey:  AP  = A Play Commission (即出咭 (Out), To Agent's 存咭 O
		--		  BP  = B Play Commission (B佣咭(Out), To
		--		  BS  = B Play's Share Commission
		--		  BE  = Instant Card (Out), to BF Expense Card (In)
		--        EX  = Instant Card (Out), to Expense Card (In)
		-- ----------------------------------------------
	*/

	-- #24 準備call Transfer Centre, 分#sChipTranFromTo
	DECLARE @sLastGuidRowNo INT
	SET @sLastGuidRowNo=1

	INSERT INTO #sChipTranFromTo 
		(wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode, wDepositor, wAmount, wAgentCodeIn, wRemark, wCustomerRid,
		wToCompNo, wToCageCodeIn, wToCurrCode, wToDepositor, wToAmount, wToAgentCodeIn, wToRemark, wToCustomerRID, wGrpKey)
	-- A Play , B Play
	SELECT
		wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode, wDepositor, wCashChip AS wAmount, wAgentCodeIn, wRemark, wCustomerRid,
		wCompNo AS wToCompNo, wCageCodeIn AS wToCageCodeIn, wCurrCode AS wToCurrCode, wDepositor AS wToDepositor, wCashChip AS wToAmount, @pAgentCodeIn AS wToAgentCodeIn, wToRemark, @pCustomerRid AS wToCustomerRID,
		wKey
	FROM #sChipTran
	WHERE
		wKey IN ('AP', 'BP')
	union all
	-- BF Expense, Current Expense
	-- 好e投唔用B佣卡, wGrpKey不變
	SELECT
		wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode,
		(CASE 
			WHEN wShowTypeGrp IN ('','E') THEN @sInstCardCName 
			WHEN wShowTypeGrp IN ('BE') THEN @sEasyBetCardCName 
			WHEN (ISNULL(sibl.InstantCardCodeIn, '') = '' AND c.wShowTypeGrp = 'BX') OR (@sSecretInstantCodeIn = '' AND c.wShowTypeGrp = 'B') THEN 
				@sBPlayCardCName 
			ELSE @sSecretInstantCardCName END) AS wDepositor,
		wCashChip AS wAmount,
		(CASE 
			WHEN wShowTypeGrp IN ('','E') THEN @sInstCardCodeIn 
			WHEN wShowTypeGrp IN ('BE') THEN @sEasyBetCodeIn 
			WHEN (ISNULL(sibl.InstantCardCodeIn, '') = '' AND c.wShowTypeGrp = 'BX') OR (@sSecretInstantCodeIn = '' AND c.wShowTypeGrp = 'B') THEN 
				@sBPlayCardCodeIn 
			ELSE @sSecretInstantCodeIn END) AS wAgentCodeIn,
		wToRemark AS wRemark,
		CAST((CASE WHEN wShowTypeGrp IN ('','E') THEN @sInstCustRid ELSE CASE WHEN wShowTypeGrp IN ('BE') THEN @sEasyBetCustRid ELSE CASE WHEN ISNULL(sibl.InstantCardCodeIn, '') = '' THEN @sBPlayCardCustRid ELSE @sSecretInstantCustRid END END END) AS bigint) AS wCustomerRID,
		wCompNo AS wToCompNo, wCageCodeIn AS wToCageCodeIn, wCurrCode AS wToCurrCode, wDepositor AS wToDepositor, wCashChip AS wToAmount,  wAgentCodeIn AS wToAgentCodeIn, wRemark AS wToRemark, wCustomerRid AS wToCustomerRID,
		(CASE WHEN wShowTypeGrp='A' THEN 'AP' ELSE 'BP' END)
	FROM #sChipTran c
	LEFT JOIN #sInstant_BX_List sibl
		ON sibl.wRefNo = c.wRefNo
	WHERE
		wKey IN ('BE', 'EX')
	union all
	-- B Play WITH Share
	SELECT
		-- FROM
		cr.wKey, cr.wSettleInstantTranNo, cr.wCompNo, cr.wCageCodeIn, cr.wCurrCode, cr.wDepositor, cr.wCashChip AS wAmount, cr.wAgentCodeIn, cr.wRemark, cr.wCustomerRid,
		-- To
		cs.wCompNo AS wToCompNo, cs.wCageCodeIn AS wToCageCodeIn, cs.wCurrCode AS wToCurrCode, cs.wDepositor AS wToDepositor,
			cs.wCashChip AS wToAmount, cs.wAgentCodeIn AS wToAgentCodeIn, cs.wRemark  AS wToRemark, cs.wCustomerRid AS wToCustomerRID,
		'BP' AS wGrpKey
	FROM #sChipTran cr
	inner JOIN #sChipTran cs 
		ON cr.wKeyRefNo=cs.wKeyRefNo
	WHERE
		cs.wKey='BS' 
		AND cr.wKey='BS'
		AND cs.wTranType='CS' 
		AND cr.wTranType='CR'
	union all
	-- BX Play Share Drink
	SELECT
		-- FROM
		cr.wKey, cr.wSettleInstantTranNo, cr.wCompNo, cr.wCageCodeIn, cr.wCurrCode, cr.wDepositor, cr.wCashChip AS wAmount, cr.wAgentCodeIn, cr.wRemark, cr.wCustomerRid,
		-- To
		cs.wCompNo AS wToCompNo, cs.wCageCodeIn AS wToCageCodeIn, cs.wCurrCode AS wToCurrCode, cs.wDepositor AS wToDepositor,
		cs.wCashChip AS wToAmount, cs.wAgentCodeIn AS wToAgentCodeIn, cs.wRemark  AS wToRemark, cs.wCustomerRid AS wToCustomerRID,
		'BP' AS wGrpKey
	FROM #sChipTran cr
	inner JOIN #sChipTran cs 
		ON cr.wKeyRefNo=cs.wKeyRefNo
	WHERE
		cs.wKey='BD' 
		AND cr.wKey='BD'
		AND cs.wTranType='CS' 
		AND cr.wTranType='CR'

	;WITH cteTran AS (
		SELECT *,
			ROW_NUMBER() OVER (ORDER BY wCompNo) AS wRowNo
		FROM #sChipTranFromTo
	)
	UPDATE r SET r.wGuidDateTime = DATEADD(ms, r.wRowNo+@sLastGuidRowNo, @sRollXMLDateTime)
	FROM cteTran r


	SELECT @sLastGuidRowNo = COUNT(*)+1 FROM #sChipTranFromTo

	-- Set Guid Format
	UPDATE
		c SET c.wGUID= FORMAT(wGuidDateTime, 'yyyyMMddHHmmssfff') + '_' + CAST(@sCompNoMain AS VARCHAR(2))+'00_INS'
	FROM #sChipTranFromTo c

	-- OP#38420, 永利1 永利2 永利皇宮(61, 18, 70), AA844 / JK844 轉JK840 
	IF (@sInstCardCodeIn = @sAgentCodeIn_JK844) OR (@sInstCardCodeIn = @sAgentCodeIn_AA844) BEGIN					
		UPDATE sctft SET sctft.wAgentCodeIn = @sAgentCodeIn_JK840
		FROM #sChipTranFromTo sctft
		WHERE 
			sctft.wAgentCodeIn = @sInstCardCodeIn
			AND sctft.wCompNo IN (18, 61, 70)

		UPDATE sctft SET sctft.wDepositor = @sCustName_JK840, sctft.wCustomerRid = @sCustRid_JK840
		FROM #sChipTranFromTo sctft
		INNER JOIN dbo.mAgent ma
			ON ma.wAgentCodeIn = sctft.wAgentCodeIn
		WHERE 
			sctft.wAgentCodeIn = @sAgentCodeIn_JK840
			AND sctft.wCompNo IN (18, 61, 70)
	END
	
	-- 負數既數, From To 對調
	;WITH cteExchangeFromTo AS (
		SELECT 
			sctft.wGuid,
			-- From
			sctft.wCompNo,
			sctft.wCageCodeIn,
			sctft.wCurrCode,
			sctft.wDepositor,
			sctft.wAmount,
			sctft.wAgentCodeIn,
			sctft.wRemark,
			sctft.wCustomerRid,

			-- To
			sctft.wToCompNo,
			sctft.wToCageCodeIn,
			sctft.wToCurrCode,
			sctft.wToDepositor,
			sctft.wToAmount,
			sctft.wToAgentCodeIn,		
			sctft.wToRemark,
			sctft.wToCustomerRID
		FROM #sChipTranFromTo sctft
		WHERE sctft.wAmount < 0 OR sctft.wToAmount < 0
	)
	UPDATE sctft
	SET
		-- From <-- To
		sctft.wCompNo = ft.wToCompNo,
		sctft.wCageCodeIn = ft.wToCageCodeIn,
		sctft.wCurrCode = ft.wToCurrCode,
		sctft.wDepositor = ft.wToDepositor,
		sctft.wAmount = ft.wToAmount,
		sctft.wAgentCodeIn = ft.wToAgentCodeIn,
		sctft.wRemark = ft.wToRemark,
		sctft.wCustomerRid = ft.wToCustomerRID,

		-- To <-- From
		sctft.wToCompNo = ft.wCompNo,
		sctft.wToCageCodeIn = ft.wCageCodeIn,
		sctft.wToCurrCode = ft.wCurrCode,
		sctft.wToDepositor = ft.wDepositor,
		sctft.wToAmount = ft.wAmount,
		sctft.wToAgentCodeIn = ft.wAgentCodeIn,
		sctft.wToRemark = ft.wRemark,
		sctft.wToCustomerRID = ft.wCustomerRid
	FROM #sChipTranFromTo sctft
	INNER JOIN cteExchangeFromTo ft
		ON ft.wGuid = sctft.wGuid

	---------------------------------------------------------------------------------------------
	--- #25 GROUP Source to more than ON targets, #sChipTranFromToGrp
	---------------------------------------------
	INSERT INTO #sChipTranFromToGrp (wTransferTranType, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRid, wAmount)
	SELECT
		'FROM' AS wTransferTranType, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRID, SUM(wAmount)
	FROM #sChipTranFromTo
	GROUP BY
		wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRID

	IF EXISTS (SELECT * FROM #sChipTranFromTo WHERE wGrpKey = 'BP')
	BEGIN
		UPDATE g 
		SET
			g.wGuid = d.wGuid,
			g.wGuidDateTime = d.wGuidDateTime,
			g.wSettleInstantTranNo = d.wSettleInstantTranNo,
			g.wKey = 'BP'
		FROM #sChipTranFromToGrp g
		inner JOIN #sChipTranFromTo d 
			ON d.wCompNo = g.wCompNo 
			AND d.wCageCodeIn = g.wCageCodeIn 
			AND d.wCurrCode = g.wCurrCode 
			AND d.wAgentCodeIn = g.wAgentCodeIn 
			AND d.wDepositor = g.wDepositor
			AND d.wCustomerRid = g.wCustomerRid
			AND d.wGrpKey = 'BP'
	END
	
	IF EXISTS (SELECT * FROM #sChipTranFromTo WHERE wGrpKey = 'AP')
	BEGIN
		UPDATE g 
		SET
			g.wGuid = d.wGuid,
			g.wGuidDateTime = d.wGuidDateTime,
			g.wSettleInstantTranNo = d.wSettleInstantTranNo,
			g.wKey = 'AP'
		FROM #sChipTranFromToGrp g
		inner JOIN #sChipTranFromTo d 
			ON d.wCompNo =g.wCompNo 
			AND d.wCageCodeIn = g.wCageCodeIn 
			AND d.wCurrCode = g.wCurrCode 
			AND d.wAgentCodeIn = g.wAgentCodeIn 
			AND d.wDepositor = g.wDepositor
			AND d.wCustomerRid = g.wCustomerRid
			AND d.wGrpKey = 'AP'
	END

	DECLARE 
		@sCC_Remark							NVARCHAR(1500),
		@sCC_RID							INT, 
		@sCC_CompNo							INT, 
		@sCC_CageCodeIn						VARCHAR(14), 
		@sCC_CurrCode						VARCHAR(3), 
		@sCC_AgentCodeIn					VARCHAR(14),
		@sCC_Despositor						NVARCHAR(60), 
		@sCC_CustomerRId					BIGINT, 
		@sCC_Total							NUMERIC(18,4), 
		@sCC_Guid							VARCHAR(30),
		@sCCDtl_Remark						NVARCHAR(2000), 
		@sCC_ToCompNo						INT, 
		@sCC_ToCageCodeIn					VARCHAR(14), 
		@sCC_ToCurrCode						VARCHAR(3), 
		@sCC_ToAgentCodeIn					VARCHAR(14),
		@sCC_ToDespositor					NVARCHAR(60), 
		@sCC_ToCustomerRId					BIGINT, 
		@sCC_ToAmount						NUMERIC(18,4), 
		@sCC_ToRemark						NVARCHAR(2000),
		@sCC_Key							VARCHAR(10)

	DECLARE gCC_cursor CURSOR FOR
		SELECT
			RID, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRID, wGuid
		FROM #sChipTranFromToGrp
		WHERE
			wTransferTranType = 'FROM'

	OPEN gCC_cursor ;
	FETCH NEXT FROM gCC_cursor INTO @sCC_RID, @sCC_CompNo, @sCC_CageCodeIn, @sCC_CurrCode, @sCC_AgentCodeIn, @sCC_Despositor, @sCC_CustomerRId, @sCC_Guid
	WHILE @@FETCH_STATUS = 0
	BEGIN

		SET @sCC_Remark=''
		DECLARE gCCDtl_cursor CURSOR FOR
			SELECT
				wRemark, wToCompNo, wToCageCodeIn, wToCurrCode, wToAgentCodeIn, wToDepositor, wToCustomerRID, SUM(wToAmount) AS wToAmount, wToRemark, wKey
			FROM #sChipTranFromTo
			WHERE
				wCompNo = @sCC_CompNo 
				AND wCageCodeIn = @sCC_CageCodeIn 
				AND wCurrCode = @sCC_CurrCode 
				AND wAgentCodeIn = @sCC_AgentCodeIn 
				AND wDepositor = @sCC_Despositor 
				AND wCustomerRID = @sCC_CustomerRID
			GROUP BY 
				wRemark,
                wToCompNo,
                wToCageCodeIn,
                wToCurrCode,
                wToAgentCodeIn,
                wToDepositor,
                wToCustomerRID,
                wToRemark,
                wKey

		OPEN gCCDtl_cursor ;
		FETCH NEXT FROM gCCDtl_cursor INTO @sCCDtl_Remark, @sCC_ToCompNo, @sCC_ToCageCodeIn, @sCC_ToCurrCode, @sCC_ToAgentCodeIn,
											@sCC_ToDespositor, @sCC_ToCustomerRId, @sCC_ToAmount,  @sCC_ToRemark, @sCC_Key
		WHILE @@FETCH_STATUS = 0
		BEGIN

			SET @sCC_Remark = @sCC_Remark + @sCCDtl_Remark+ (CASE WHEN @sCC_Key<>'BS' THEN N' 金額: ('+ @sCC_ToCurrCode+':'+ dbo.FormatNumber(@sCC_ToAmount,4,1) +')' ELSE '' END) +char(10)
			FETCH NEXT FROM gCCDtl_cursor INTO @sCCDtl_Remark, @sCC_ToCompNo, @sCC_ToCageCodeIn, @sCC_ToCurrCode, @sCC_ToAgentCodeIn,
											@sCC_ToDespositor, @sCC_ToCustomerRId, @sCC_ToAmount,  @sCC_ToRemark, @sCC_Key
		END
		CLOSE gCCDtl_cursor
		DEALLOCATE gCCDtl_cursor

		UPDATE t 
		SET
			wRemark=@sCC_Remark
		FROM #sChipTranFromToGrp t 
		WHERE RID=@sCC_RID

		-- add Detail (To)
		INSERT INTO #sChipTranFromToGrp (wTransferTranType, wGuid, wCompNo, wCageCodeIn, wCurrCode, wAgentCodeIn, wDepositor, wCustomerRid, wAmount, wRemark)
		SELECT
			'TO' AS wTransferTranType, @sCC_Guid, wToCompNo, wToCageCodeIn, wToCurrCode, wToAgentCodeIn,  wToDepositor, wToCustomerRID, wToAmount, wToRemark
		FROM #sChipTranFromTo
		WHERE
			wCompNo=@sCC_CompNo 
			AND wCageCodeIn = @sCC_CageCodeIn 
			AND wCurrCode = @sCC_CurrCode 
			AND wAgentCodeIn = @sCC_AgentCodeIn 
			AND wDepositor = @sCC_Despositor 
			AND wCustomerRID = @sCC_CustomerRID

		FETCH NEXT FROM gCC_cursor INTO @sCC_RID, @sCC_CompNo, @sCC_CageCodeIn, @sCC_CurrCode, @sCC_AgentCodeIn, @sCC_Despositor, @sCC_CustomerRId, @sCC_Guid
	END
	CLOSE gCC_cursor
	DEALLOCATE gCC_cursor

	-- #26 唔同Type Insert into #sSettleTranInstantDtlSum
	-- add Point AND Expense List
	SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
	INSERT INTO #sSettleTranInstantDtlSum 
		(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
		wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
		wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wItemCode,
		wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToSettleCageCodeIn, wCC_ToCurrcode, wCC_ToAmount)
	SELECT 
		@sStartRID +(ROW_NUMBER() OVER (ORDER BY wKey)), @sSettleTranNo, c.wAgentCodeIn,
		'CCD' AS wTranType, c.wCompNo AS wSettleCompNo, c.wCageCodeIn AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,
		'' AS wChipCode, c.wCurrCode AS wCurrCode, '' AS wCardCode, '' AS wShowType, 0 AS wRolling, c.wAmount AS wComm, 0 AS wCommCutOff, 0 AS wCommDiff, 0 AS wReferRID,
		'NORMAL' AS wType, 'N' AS wIsMthInterestRoll, 'N' AS wIsLocalCapital,
		0 AS wFxRateRoll, '' AS wRefNoBPlay, c.wGuid AS wGuid, 0 AS wExpDeduct, 0 AS wBFExpDeduct,
		-- Point Movment List
		wKey AS wItemCode, wToAgentCodeIn, wToCompNo, c.wToCageCodeIn, wToCurrCode, wToAmount
	FROM #sChipTranFromTo c

	-- add Point AND Expense List (Summary)
	SELECT @sStartRID = MAX(RowID) FROM #sSettleTranInstantDtlSum
	INSERT INTO #sSettleTranInstantDtlSum 
		(RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wSettleCageCodeIn, wRollType, wPlayType,
		wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital,
		wFxRate, wRefNoBPlay, wGuid, wExpDeduct, wBFExpDeduct, wItemCode,
		wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToSettleCageCodeIn, wCC_ToCurrcode, wCC_ToAmount)
	SELECT 
		@sStartRID + (ROW_NUMBER() OVER (ORDER BY wKey)), @sSettleTranNo, c.wAgentCodeIn,
		'CC' AS wTranType,  c.wCompNo AS wSettleCompNo, c.wCageCodeIn AS wSettleCageCodeIn, '' AS wRollType, '' AS wPlayType,
		'' AS wChipCode, c.wCurrCode AS wCurrCode, '' AS wCardCode, '' AS wShowType, 0 AS wRolling, c.wAmount AS wComm, 0 AS wCommCutOff, 0 AS wCommDiff, 0 AS wReferRID,
		'NORMAL' AS wType, 'N' AS wIsMthInterestRoll, 'N' AS wIsLocalCapital,
		0 AS wFxRateRoll, '' AS wRefNoBPlay, c.wGuid AS wGuid, 0 AS wExpDeduct, 0 AS wBFExpDeduct,
		-- Point Movment List
		wKey AS wItemCode, '' AS wToAgentCodeIn, 0 AS wToCompNo, '' AS wToCageCodeIn, '' AS wToCurrCode, 0 AS wToAmount
	FROM #sChipTranFromToGrp c
	WHERE
		wTransferTranType='FROM'


	IF (@pCreateRec = 'Y')
	BEGIN
		-- #27 Start BEGIN TRAN
		BEGIN TRY
			BEGIN TRAN InstantTran

				-- #28 Get & Set SettleTranNo
				EXEC spaGetInstantRefer @sCompNoMain, @rtn = @sSettleSeqNo OUTPUT;
				SET @sSettleTranNo = CAST(@sCompNoMain AS VARCHAR(2)) + '_' + @sYearMthDay + '_' + @sSettleSeqNo;


				UPDATE ssti
				SET ssti.wSettleTranNo = @sSettleTranNo
				FROM #sSettleTranInstant ssti

				UPDATE sstid
				SET sstid.wSettleTranNo = @sSettleTranNo
				FROM #sSettleTranInstantDtl sstid

				UPDATE sstids
				SET sstids.wSettleTranNo = @sSettleTranNo
				FROM #sSettleTranInstantDtlSum sstids

				UPDATE sct
				SET sct.wSettleInstantTranNo = @sSettleTranNo
				FROM #sChipTran sct

				UPDATE sctft
				SET sctft.wSettleInstantTranNo = @sSettleTranNo
				FROM #sChipTranFromTo sctft

				UPDATE sctftg
				SET sctftg.wSettleInstantTranNo = @sSettleTranNo
				FROM #sChipTranFromToGrp sctftg

				-- #29 Insert real Table eSettleTranInstant, eSettleTranInstantDtl, eSettleTranInstantDtlSum
				SELECT @sRecCount = COUNT(*) + 1 FROM #sSettleTranInstant
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstant', @sRecCount, @sRID OUTPUT ;
				SET @sStartRID = @sRID - (@sRecCount)

				INSERT INTO dbo.eSettleTranInstant
						( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wAgentCodeIn,
							wCurrCode, wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll,
							wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct, wPenalty, wPenaltyDeduct, wCurTotComm,
							wCurTotDrink, wCurTotExp, wCurTotExp_Card, wDrinkToNextMonth, wDrinkToCash, wDrinkRemain, wExpRemain,
							wCommission, wCommissionCutoff, wSettleCurrCode, wSettleFxRate, wSettleCommissionCutoff, wStatus,
							wPaidCompNo, wPaidDate, wPaidShift, wPaidBy, wPaidDt, wUpdBy, wUpdDt, wSettleLineGrp, wCurTotDrinkRemain,
							wToAgentCodeIn, wRemark, wRefSettleTranNo, wToExpCardCodeIn, wType, wVoidCompNo, wVoidDate, wVoidDateTime,
							wVoidUpdBy, wVoidUpdDt, wVoidShift, wReferRID, wDeductExpOpt, wToExpCard1CodeIn, wToExpCard2CodeIn,
							wToBFExpCardCodeIn, wToDiffCardCodeIn, wRefChipMoveTranNo, wFxRate, wPaidAtMacau, wLocationGrp,
							wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wCommissionHKD,
							wCommissionCutoffHKD, wCustomerRid, wRemarkCancel, wEliteMember, wToBPlayAgentCodeIn, wBPlayChipTranRid,
							wBPlaySettleRidLst, wMI_Roll, wMI_Drink, wMI_Comm, wAuthBy, wVoidAuthBy, wUpLvlAgentCodeIn, wToEasyBetAgentCodeIn )
				SELECT 
					@sStartRID + ssti.RowID, ssti.wCompNo, ssti.wCageCodeIn, ssti.wSettleTranNo, ssti.wYearMth, ssti.wDate, ssti.wCurDateTime,
					ssti.wShift, ssti.wSettleType, ssti.wAgentCodeIn, ssti.wCurrCode, ssti.wC_Roll, ssti.wC_Comm, ssti.wC_Drink,
					ssti.wS_Roll, ssti.wS_Comm, ssti.wS_Drink, ssti.wI_Roll, ssti.wI_Comm, ssti.wI_Drink, ssti.wCI_Roll,
					ssti.wCI_Comm, ssti.wCI_Drink, ssti.wBFDrink, ssti.wBFDrinkDeduct, ssti.wBFExp, ssti.wBFExpDeduct, ssti.wPenalty,
					ssti.wPenaltyDeduct, ssti.wCurTotComm, ssti.wCurTotDrink, ssti.wCurTotExp, ssti.wCurTotExp_Card,
					ssti.wDrinkToNextMonth, ssti.wDrinkToCash, ssti.wDrinkRemain, ssti.wExpRemain, ssti.wCommission,
					ssti.wCommissionCutoff, ssti.wSettleCurrCode, ssti.wSettleFxRate, ssti.wSettleCommissionCutoff, ssti.wStatus,
					ssti.wPaidCompNo, ssti.wPaidDate, ssti.wPaidShift, ssti.wPaidBy, ssti.wPaidDt, ssti.wUpdBy, ssti.wUpdDt,
					ssti.wSettleLineGrp, ssti.wCurTotDrinkRemain, ssti.wToAgentCodeIn, ssti.wRemark, ssti.wRefSettleTranNo,
					ssti.wToExpCardCodeIn, ssti.wType, ssti.wVoidCompNo, ssti.wVoidDate, ssti.wVoidDateTime, ssti.wVoidUpdBy,
					ssti.wVoidUpdDt, ssti.wVoidShift, ssti.wReferRID, ssti.wDeductExpOpt, ssti.wToExpCard1CodeIn,
					ssti.wToExpCard2CodeIn, ssti.wToBFExpCardCodeIn, ssti.wToDiffCardCodeIn, ssti.wRefChipMoveTranNo, ssti.wFxRate,
					ssti.wPaidAtMacau, ssti.wLocationGrp, ssti.wGlobalPointFxRateToLocal, ssti.wGlobalPoint_InHKD,
					ssti.wGlobalPoint_InForeignCurr, ssti.wCommissionHKD, ssti.wCommissionCutoffHKD, ssti.wCustomerRid,
					ssti.wRemarkCancel, ssti.wEliteMember, ssti.wToBPlayAgentCodeIn, ssti.wBPlayChipTranRid, ssti.wBPlaySettleRidLst,
					ssti.wMI_Roll, ssti.wMI_Drink, ssti.wMI_Comm, ssti.wAuthBy, ssti.wVoidAuthBy, ssti.wUpLvlAgentCodeIn,
					ssti.wToEasyBetAgentCodeIn 
				FROM #sSettleTranInstant ssti


				SELECT @sRecCount = COUNT(*) + 1 FROM #sSettleTranInstantDtl
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtl', @sRecCount, @sRID OUTPUT ;
				SET @sStartRID = @sRID - (@sRecCount)

				INSERT INTO dbo.eSettleTranInstantDtl
						( RowID, wCompNo, wCageCodeIn, wSettleTranNo, wYearMth, wDate, wCurDateTime, wShift, wSettleType, wSettleCompNo,
							wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wC_Roll, wC_CommRate, wC_DrinkRate, wC_Comm, wC_Drink, wS_Roll,
							wS_CommRate, wS_DrinkRate, wS_Comm, wS_Drink, wI_Roll, wI_CommRate, wI_DrinkRate, wI_Comm, wI_Drink,
							wCI_CommRate, wCI_DrinkRate, wCI_Roll, wCI_Comm, wCI_Drink, wBFDrink, wBFDrinkDeduct, wBFExp, wBFExpDeduct,
							wPenalty, wPenaltyDeduct, wCurTotComm, wCurTotDrink, wCurTotExp, wDrinkToNextMonth, wDrinkToCash,
							wDrinkRemain, wExpRemain, wCommission, wCommissionCutoff, wTranType, wStatus, wUpdBy, wUpdDt,
							wCurTotExp_Card, wDrinkGrp, wSettleLevel, wSettleLineGrp, wBonusType, wCondition, wCurTotDrinkRemain,
							wRefRowID, wFxRate, wLocationGrp, wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr,
							wTableType, wCurrCodeLocal, wFxRateCurrToLocal, wFxRateDivideCurrToLocal, wFxRateCurrToHKD,
							wFxRateDivideCurrToHKD, wCommissionHKD, wCommissionCutoffHKD, wCardCode, wPlayType, wIsMthInterestRoll, 
							wIsLocalCapital, wRefNoBPlay, wMI_Roll, wMI_DrinkRate, wMI_Drink, wMI_CommRate, wMI_Comm, wTelbSessionID, wFxRateChip )
				SELECT 
					@sStartRID + sstid.RowID, sstid.wCompNo, sstid.wCageCodeIn, sstid.wSettleTranNo, sstid.wYearMth, sstid.wDate,
					sstid.wCurDateTime, sstid.wShift, sstid.wSettleType, sstid.wSettleCompNo, sstid.wAgentCodeIn,
					sstid.wDnAgentCodeIn, sstid.wCurrCode, sstid.wC_Roll, sstid.wC_CommRate, sstid.wC_DrinkRate, sstid.wC_Comm,
					sstid.wC_Drink, sstid.wS_Roll, sstid.wS_CommRate, sstid.wS_DrinkRate, sstid.wS_Comm, sstid.wS_Drink,
					sstid.wI_Roll, sstid.wI_CommRate, sstid.wI_DrinkRate, sstid.wI_Comm, sstid.wI_Drink, sstid.wCI_CommRate,
					sstid.wCI_DrinkRate, sstid.wCI_Roll, sstid.wCI_Comm, sstid.wCI_Drink, sstid.wBFDrink, sstid.wBFDrinkDeduct,
					sstid.wBFExp, sstid.wBFExpDeduct, sstid.wPenalty, sstid.wPenaltyDeduct, sstid.wCurTotComm, sstid.wCurTotDrink,
					sstid.wCurTotExp, sstid.wDrinkToNextMonth, sstid.wDrinkToCash, sstid.wDrinkRemain, sstid.wExpRemain,
					sstid.wCommission, sstid.wCommissionCutoff, sstid.wTranType, sstid.wStatus, sstid.wUpdBy, sstid.wUpdDt,
					sstid.wCurTotExp_Card, sstid.wDrinkGrp, sstid.wSettleLevel, sstid.wSettleLineGrp, sstid.wBonusType,
					sstid.wCondition, sstid.wCurTotDrinkRemain, sstid.wRefRowID, sstid.wFxRate, sstid.wLocationGrp,
					sstid.wGlobalPointFxRateToLocal, sstid.wGlobalPoint_InHKD, sstid.wGlobalPoint_InForeignCurr, '',
					sstid.wCurrCodeLocal, sstid.wFxRateCurrToLocal, sstid.wFxRateDivideCurrToLocal, sstid.wFxRateCurrToHKD,
					sstid.wFxRateDivideCurrToHKD, sstid.wCommissionHKD, sstid.wCommissionCutoffHKD, sstid.wCardCode, sstid.wPlayType,
					sstid.wIsMthInterestRoll, sstid.wIsLocalCapital, sstid.wRefNoBPlay, sstid.wMI_Roll, sstid.wMI_DrinkRate,
					sstid.wMI_Drink, sstid.wMI_CommRate, sstid.wMI_Comm, sstid.wTelbSessionID, sstid.wFxRateChip 
				FROM #sSettleTranInstantDtl sstid


				SELECT @sRecCount = COUNT(*) + 1 FROM #sSettleTranInstantDtlSum
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eSettleTranInstantDtlSum', @sRecCount, @sRID OUTPUT ;
				SET @sStartRID = @sRID - (@sRecCount)

				INSERT INTO dbo.eSettleTranInstantDtlSum
						( RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, wChipCode,
							wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wReferRID, wType,
							wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid, wItemCode, wExpDeduct, wBFExpDeduct,
							wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
							wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
							wRpt_Korea_KRW, wRpt_Korea_CNY, wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount,
							wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount,
							wPt_NonShareSettleAmount, wPt_IsWynnShare, wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToCurrCode, wCC_ToAmount, wCommOrg,
							wCommRate, wDrinkRate, wRpt_Viet_HKD, wRpt_Viet_CNY,
							--2023-07-03 Osborn add Viet_VND, Viet_USD
							wRpt_Viet_VND, wRpt_Viet_USD,
							wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
							wTelbSessionID, wFxRateChip, wSettleCageCodeIn,	wCC_ToSettleCageCodeIn, wRpt_Philip_TWD, wDrink, wDrinkCutOff, wDrinkDiff )
				SELECT 
					@sStartRID + sstids.RowID, sstids.wSettleTranNo, sstids.wAgentCodeIn, sstids.wTranType, sstids.wSettleCompNo,
					sstids.wRollType, '', sstids.wPlayType, sstids.wChipCode, sstids.wCurrCode, sstids.wCardCode,
					sstids.wShowType, sstids.wRolling, sstids.wComm, sstids.wCommCutOff, sstids.wCommDiff, sstids.wReferRID, sstids.wType, 
					sstids.wIsMthInterestRoll, sstids.wIsLocalCapital, sstids.wFxRate, sstids.wRefNoBPlay, sstids.wGuid, sstids.wItemCode, sstids.wExpDeduct, 
					sstids.wBFExpDeduct, sstids.wRpt_Macau_Share_HKD, sstids.wRpt_Macau_Share_CNY, sstids.wRpt_Macau_WynnShare_HKD, sstids.wRpt_Macau_WynnShare_CNY, sstids.wRpt_Macau_NonShare_HKD, sstids.wRpt_Macau_NonShare_CNY,
					sstids.wRpt_Philip_HKD, sstids.wRpt_Philip_CNY, sstids.wRpt_Philip_PHP, sstids.wRpt_Aust_AUD,
					sstids.wRpt_Aust_HKD, sstids.wRpt_Aust_CNY, sstids.wRpt_Korea_KRW, sstids.wRpt_Korea_CNY, sstids.wPt_LocationGrp,
					sstids.wPt_CurrCode, sstids.wPt_ShareAmount, sstids.wPt_NonShareAmount, sstids.wPt_SettleLocationGrp,
					sstids.wPt_FxRateDaily, sstids.wPt_DeductRatio, sstids.wPt_SettleCurrCode, sstids.wPt_ShareSettleAmount,
					sstids.wPt_NonShareSettleAmount, sstids.wPt_IsWynnShare, sstids.wCC_ToAgentCodeIn, sstids.wCC_ToSettleCompNo, sstids.wCC_ToCurrCode,
					sstids.wCC_ToAmount, sstids.wCommOrg, sstids.wCommRate, sstids.wDrinkRate, sstids.wRpt_Viet_HKD,
					sstids.wRpt_Viet_CNY, 
					--2023-07-03 Osborn add Viet_VND, Viet_USD
					sstids.wRpt_Viet_VND, sstids.wRpt_Viet_USD,
					sstids.wRpt_Camb_HKD, sstids.wRpt_Camb_CNY, sstids.wRpt_Camb_USD, 
					sstids.wTelbSessionID, sstids.wFxRateChip, sstids.wSettleCageCodeIn,
					sstids.wCC_ToSettleCageCodeIn, sstids.wRpt_Philip_TWD, sstids.wDrink, sstids.wDrinkCutOff, sstids.wDrinkDiff
				FROM #sSettleTranInstantDtlSum sstids
				
				-- #30 Update SettleTranNo to other table set refNo
				IF (SELECT COUNT(RowID) FROM #sBPlaySettleList) > 0
				BEGIN
					UPDATE e SET wSettleInstantTranNo = @sSettleTranNo
					FROM dbo.eBPlayTranSettle e WHERE e.RowID IN (SELECT RowID FROM #sBPlaySettleList)

					UPDATE ebpts SET ebpts.wSettleInstantTranNo = @sSettleTranNo
					FROM dbo.eBPlayTranSettle ebpts
					INNER JOIN #sBPlaySettleList sbpsl
						ON sbpsl.wRefNo = ebpts.wRefNo
					WHERE 
						ebpts.wType = 'REWARDS'
						AND ebpts.wSettleInstantTranNo = ''
				END

				IF (SELECT COUNT(RowID) FROM #sEasyBetBPlayLst) > 0
				BEGIN
					UPDATE e SET wSettleInstantTranNo = @sSettleTranNo
					FROM dbo.eBPlayTranSettle e WHERE e.RowID IN (SELECT RowID FROM #sEasyBetBPlayLst)
				END

				IF (SELECT COUNT(RowID) FROM #sEasyBetV3Lst) > 0
				BEGIN
					UPDATE e SET wSettleInstantTranNo = @sSettleTranNo
					FROM dbo.eBPlayTranSettle e WHERE e.RowID IN (SELECT RowID FROM #sEasyBetV3Lst eb INNER JOIN #sCommListDtl scld ON eb.wRefNo = scld.wRefNoBPlay)
				END

				-- UPDATE BE InstantTranNo
				IF (SELECT COUNT(*) FROM #sRollList srl WHERE srl.wShowType = 'BE') > 0 
				BEGIN
					UPDATE e 
					SET 
						e.wSettleInstantTranNo = @sSettleTranNo
					FROM eTelebetTranSettle e
					INNER JOIN #sRollList srl
						ON srl.wAgentCodeIn = e.wAgentCodeIn
						AND srl.wCompNo = e.wCompNo
						AND srl.wCageCodeIn = e.wCageCodeIn
						AND srl.wShowType = 'BE'
						AND srl.wTelbSessionID = e.wSessionID
					WHERE 
						e.wAgentCodeIn = @pAgentCodeIn
						AND e.wYearMth = @sYear + @sMonth
						AND e.wType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
						AND ISNULL(e.wSettleInstantTranNo, '') = ''
						AND e.wRollTypeCode IN ('C', 'MI')

					UPDATE e 
					SET 
						e.SettleInstantTranNo = @sSettleTranNo
					FROM SUNERP.dbo.TelebetTranSettle e
					INNER JOIN #sRollList srl
						ON srl.wAgentCodeIn = e.AgentCodeIn
						AND srl.wCompNo = e.CompNo
						AND srl.wCageCodeIn = e.CageCodeIn
						AND srl.wShowType = 'BE'
						AND srl.wTelbSessionID = e.AdmissionID
					WHERE 
						e.AgentCodeIn = @pAgentCodeIn
						AND e.YearMth = @sYear + @sMonth
						AND e.RecType IN ('MTHCOMM_SETTLE', 'MTHCOMM_CHECKOUT')
						AND ISNULL(e.SettleInstantTranNo, '') = ''
						AND e.RollTypeCode IN ('C', 'MI')
				END

				-------------------------------------------------------------------------------------
				--- #31 Create BF Expense (eBFTran - wItemGrp='BFEXP')
				SELECT @sRecCount = COUNT(distinct wagentcodein) + 1 FROM #sMthEndLst WHERE wCommissionCutoff < 0
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID OUTPUT ;
				SET @sStartRID = @sRID - (@sRecCount)

				DECLARE 
					@sPeriodCodeIn			VARCHAR(14), 
					@sNextPeriodCodeIn		VARCHAR(14)

				SELECT @sPeriodCodeIn = msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp
				WHERE msp.wCompNo = @sCompNoMain AND msp.wCageCodeIn = @pCageCodeIn AND msp.wYear + msp.wMonth = @pYearMth

				SELECT @sNextPeriodCodeIn = msp.wPeriodCodeIn FROM dbo.mSettlePeriod msp
				WHERE msp.wCompNo = @sCompNoMain AND msp.wCageCodeIn = @pCageCodeIn AND msp.wYear + msp.wMonth = @sNextYearMth

				---
				INSERT INTO eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn,
							wFrAgentCodeIn, wCurrCode, wFxRate , wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
							wSettleTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, wUpdBy, wUpdDt, wSettleInstantTranNo,
							wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD)
				SELECT 
					@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),
					@sCompNoMain, @pCageCodeIn, ISNULL(@sPeriodCodeIn, CAST(@sCompNoMain AS VARCHAR(2)) +'_' + @pYearMth + '_001'), @sSettleDate, @sShift,
					@sCurDateTime, @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)), wAgentCodeIn, '',  @sLocationCurrCode,
					max((CASE WHEN @pGlobalPointFxRate IS NULL THEN ISNULL(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) AS wFxRate,
					ROUND(SUM(wCommissionCutoff)*-1,0),
					0, '' AS wExpirePeriod, '' AS wActionType, 'BFEXP', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' AS wRemark,'', 0,
					NULL AS wLastSettleDate, ISNULL(@sNextPeriodCodeIn, CAST(@sCompNoMain AS VARCHAR(2)) +'_' + @sNextYearMth + '_001'),
					'O' AS wStatus, @pUpdBy, @sCurDateTime, @sSettleTranNo,
					max((CASE WHEN @pGlobalPointFxRate IS NULL THEN ISNULL(wFxRateCurrToHKD,1) ELSE @pGlobalPointFxRate END)) * ROUND(SUM(wCommissionCutoff)*-1,0) AS wInAmtHKD,
					0 AS wOutAmtHKD, 0 AS wTotSetAmtHKD
				FROM #sMthEndLst m
				WHERE 
					wCommissionCutoff < 0
					AND wTranType = 'H'
				GROUP BY 
					wAgentCodeIn

				-------------------------------------------------------------------------------------
				--- Create BF Expense Settle (eBFTran - wItemGrp='BFEXP')
				--- Create eBFTranSettle Record
				SELECT @sRecCount = COUNT(*) + 1 FROM #sBFExp WHERE wBFExpSettle > 0;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTranSettle', @sRecCount, @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount - 1)

				---
				INSERT INTO eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wSettleRID, wAmount, wUpdBy, wUpdDt, wSettleInstantTranNo,
							wCurrCode, wFxRate, wAmountHKD)
				SELECT 
					@sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
					e.wCompNo, e.wCageCodeIn, wBFExpRID,  wSettleRID, wBFExpSettle, @pUpdBy, @sCurDateTime, @sSettleTranNo,
					e.wCurrCode, e.wFxRate, (e.wBFExpSettle * e.wFxRate) AS wAmountHKD
				FROM #sBFExp e
				WHERE 
					wBFExpSettle > 0


				--- UPDATE Header base ON wBFExpRID
				UPDATE e 
				SET 
					wTotSetAmt = wTotSetAmt + b.wBFExpSettle, 
					wLastSettleDate = @sSettleDate,
					wStatus = (CASE WHEN wTotSetAmt + b.wBFExpSettle = wInAmt THEN 'C' ELSE 'O' END)
				FROM dbo.eBFTran e 
				LEFT Join #sBFExp b 
					ON b.wBFExpRID = e.RowID
				WHERE 
					b.wBFExpRID IS NOT NULL
				-------------------------------------------------------------------------------------
				SELECT @sRecCount = COUNT(*) + 1 FROM #sBFExp WHERE wBFExpSettle > 0;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount-1)

				UPDATE s  
				SET 
					wSettleRID = s1.wRecRID
				FROM #sBFExp s 
				LEFT Join
					(SELECT wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) AS wRecRID
					FROM #sBFExp WHERE wBFExpSettle > 0) AS s1 
					ON s1.wRID = s.wRID;

				----
				INSERT INTO eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn,
							wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
							wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus, wUpdBy, wUpdDt,
							wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD)
				SELECT wSettleRID,
						e.wCompNo, e.wCageCodeIn, ISNULL(msp.wPeriodCodeIn, CAST(e.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'), @sSettleDate, @sShift,
						@sCurDateTime, wSettleRID, wAgentCodeIn, '', wCurrCode, wFxRate, 0 AS wInAmt, wBFExpSettle AS wOutAmt,
						'' AS wExpirePeriod, 'ADJ' AS wActionType, 'BFEXP', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName + N'即出]'+N'- 回'+ @sBFExpCardCName AS wRemark, @sSettleTranNo,
						0, NULL AS wLastSettleDate, ISNULL(msp.wPeriodCodeIn, CAST(e.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
						'O', @pUpdBy, @sCurDateTime	,
						0 AS wInAmtHKD, (wBFExpSettle * wFxRate) AS wOutAmtHKD, 0 AS wTotSetAmtHKD
				FROM #sBFExp e
				LEFT JOIN dbo.mSettlePeriod msp 
					ON msp.wCompNo = e.wCompNo 
					AND msp.wCageCodeIn = e.wCageCodeIn 
					AND msp.wYear + msp.wMonth = @pYearMth
				WHERE 
					wBFExpSettle > 0
					
				---
				UPDATE s 
				SET 
					wSettleRID = b.RowID
				FROM dbo.eBFTranSettle s 
				LEFT join eBFTran b 
					ON b.wCompNo = s.wCompNo 
					AND b.wCageCodeIn = s.wCageCodeIn 
					AND b.wSettleInstantTranNo = s.wSettleInstantTranNo
				WHERE 
					s.wSettleInstantTranNo = @sSettleTranNo 
					AND b.wAgentCodeIn = @pAgentCodeIn

				-------------------------------------------------------------------------------------
				--- Create BF Drink (eBFTran - wItemGrp='DRINK')
				SELECT @sRecCount = COUNT(*)+1 FROM
					(SELECT distinct wCompNo, wCageCodeIn, wAgentCodeIn, wDrinkShareExpirePeriod, wDrinkNonShareExpirePeriod
						FROM #sCommList
						WHERE (wDrinkShareExpirePeriod > @pYearMth OR wDrinkNonShareExpirePeriod > @pYearMth)
						And ROUND(wDrinkShare+wDrinkNonShare - wDrinkShareSettle-wDrinkNonShareSettle,0) > 0) a;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount - 1)

				Insert INTO eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift,
							wCurDateTime, wTranNo, wAgentCodeIn,
							wFrAgentCodeIn, wCurrCode, wFxRate,
							wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
							wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus,
							wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD,
							wUpdBy, wUpdDt)
				SELECT 
					@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)),
					c.wCompNo, c.wCageCodeIn, ISNULL(msp.wPeriodCodeIn ,CAST(c.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'), @sSettleDate, @sShift,
					@sCurDateTime, @sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn)) AS wTranNo, c.wAgentCodeIn,
					'', c.wCurrCode, max(ISNULL(curr.wFxRateDaily, 1)) AS wFxRate ,
					ROUND(SUM(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) AS wInAmt, 0 AS wOutAmt,
					(CASE WHEN wDrinkShareExpirePeriod !='' THEN wDrinkShareExpirePeriod ELSE wDrinkNonShareExpirePeriod END) AS wExpirePeriod,
					'' AS wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' AS wRemark, @sSettleTranNo, 0,
					NULL AS wLastSettleDate, ISNULL(msp2.wPeriodCodeIn ,CAST(c.wCompNo AS VARCHAR(2)) +'_' + @sNextYearMth + '_001'),
					'O' AS wStatus,
					ROUND(SUM(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle),0) * max(ISNULL(curr.wFxRateDaily, 1)) AS wInAmtHKD,
					0 AS wOutAmtHKD, 0 AS wTotSetAmtHKD,
					@pUpdBy, @sCurDateTime
				FROM #sCommList c					
				left join #sCurrList curr 
					ON curr.wCurr = c.wCurrCode
					AND curr.wToCurr ='HKD'
				LEFT JOIN dbo.mSettlePeriod msp 
					ON msp.wCompNo = c.wCompNo 
					AND msp.wCageCodeIn = c.wCageCodeIn 
					AND msp.wYear + msp.wMonth = @pYearMth
				LEFT JOIN dbo.mSettlePeriod msp2 
					ON msp2.wCompNo = c.wCompNo 
					AND msp2.wCageCodeIn = c.wCageCodeIn 
					AND msp2.wYear + msp2.wMonth = @sNextYearMth
				WHERE 
					(wDrinkShareExpirePeriod > @pYearMth OR wDrinkNonShareExpirePeriod > @pYearMth)
					AND ROUND(wDrinkShare+wDrinkNonShare-wDrinkShareSettle-wDrinkNonShareSettle,0) >0
				GROUP BY 
					c.wCompNo, 
					c.wCageCodeIn, 
					c.wAgentCodeIn, 
					c.wCurrCode, 
					wDrinkShareExpirePeriod,
					wDrinkNonShareExpirePeriod, 
					msp.wPeriodCodeIn, 
					msp2.wPeriodCodeIn
				---

				-------------------------------------------------------------------------------------
				--- Create BF Drink Settle (eBFTran - wItemGrp='BFEXP')
				SELECT @sRecCount = COUNT(*) + 1 FROM #sBFDrinkList WHERE wBFDrinkShareSettle >0 OR wBFDrinkNonShareSettle > 0;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount-1)
					
				UPDATE s 
				SET wSettleRID = s1.wRecRID
				FROM #sBFDrinkList s 
				LEFT JOIN
					(SELECT wRID, (@sStartRID + (ROW_NUMBER() OVER (ORDER BY wAgentCodeIn))) AS wRecRID
						FROM #sBFDrinkList WHERE wBFDrinkShareSettle >0 OR wBFDrinkNonShareSettle > 0) AS s1 ON s1.wRID = s.wRID;


				--print 'Step 5:' +CAST (sysdatetime() AS VARCHAR)
				---
				Insert INTO eBFTran
						(RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn,
							wFrAgentCodeIn, wCurrCode, wFxRate, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark,
							wSettleInstantTranNo, wTotSetAmt, wLastSettleDate, wPeriodCodeIn_Process, wStatus,
							wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wUpdBy, wUpdDt)
				SELECT wSettleRID,
						d.wCompNo, d.wCageCodeIn, ISNULL(msp.wPeriodCodeIn, CAST(d.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'), @sSettleDate, @sShift,
						@sCurDateTime, wSettleRID, d.wAgentCodeIn, '',
						d.wCurrCode, d.wFxRate,
						0 AS wInAmt,
						ROUND((wBFDrinkShareSettle + wBFDrinkNonShareSettle), 4, 1) AS wOutAmt,
						'' AS wExpirePeriod, 'ADJ' AS wActionType, 'DRINK', '['+@sAgentCode+@sAgentCName+N'於'+@sCompCName +N'即出]' +
						(CASE WHEN (wBFDrinkShareSettle + wBFDrinkNonShareSettle)>0 AND wGlobalUse>=1 THEN
						N', 扣減其他區積分 (積分以'+ @sCompCurrCode+ N'計算),'+
						N'(貨幣兌換率:'+FORMAT(d.wPointFxRate ,'##0.######') +')'+
						N'(折扣比率:'+FORMAT(d.wDeductRatio ,'##0.######') +')'+
						N', 當作'+@sCompCName+ ' ' + FORMAT(ISNULL((wBFDrinkShareSettle + wBFDrinkNonShareSettle)* d.wPointFxRate * d.wDeductRatio ,0) ,'##0.######') + N'積分使用'
						ELSE
							''
						END) AS wRemark,
						@sSettleTranNo,
						0, NULL AS wLastSettleDate, ISNULL(msp.wPeriodCodeIn, CAST(d.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
						'O',
						0 AS wInAmtHKD, (ROUND(((wBFDrinkShareSettle + wBFDrinkNonShareSettle)), 4, 1) * d.wCurFxRate_InHKD) AS wOutAmtHKD,
						0 AS wTotSetAmtHKD,
						@pUpdBy, @sCurDateTime
				FROM #sBFDrinkList d					
				LEFT JOIN dbo.mSettlePeriod msp 
					ON msp.wCompNo = d.wCompNo 
					AND msp.wCageCodeIn = d.wCageCodeIn 
					AND msp.wYear + msp.wMonth = @pYearMth
				WHERE 
					wBFDrinkShareSettle > 0 
					OR wBFDrinkNonShareSettle > 0


				--- Create eBFTranSettle Record
				SELECT @sRecCount = COUNT(*) + 1 FROM #sBFDrinkList WHERE wBFDrinkShareSettle > 0 OR wBFDrinkNonShareSettle > 0;
				EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTranSettle', @sRecCount, @sRID OUTPUT;
				SET @sStartRID = @sRID - (@sRecCount-1)

				---
				INSERT INTO eBFTranSettle
						(RowID, wCompNo, wCageCodeIn, wBFRID, wCurrCode, wFxRate, wSettleRID, wAmount, wAmountHKD, wUpdBy, wUpdDt,wSettleInstantTranNo)
				SELECT 
					@sStartRID + (ROW_NUMBER() OVER (ORDER BY wSettleRID)),
					d.wCompNo, d.wCageCodeIn, wBFDrinkRID, d.wCurrCode, d.wFxRate , wSettleRID,
					ROUND((wBFDrinkShareSettle + wBFDrinkNonShareSettle), 4, 1),
					ROUND((wBFDrinkShareSettle + wBFDrinkNonShareSettle) * d.wCurFxRate_InHKD, 4, 1),
					@pUpdBy, @sCurDateTime, @sSettleTranNo
				FROM #sBFDrinkList d
				WHERE wBFDrinkShareSettle > 0 OR wBFDrinkNonShareSettle > 0;


				UPDATE e 
				SET 
					wTotSetAmt = wTotSetAmt + (ROUND(((ISNULL(b.wBFDrinkShareSettle,0) + ISNULL(b.wBFDrinkNonShareSettle,0))), 4, 1)),
					wTotSetAmtHKD = (wTotSetAmt + (ROUND((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle) * b.wCurFxRate_InHKD * b.wDeductRatio, 4, 1))),
					wLastSettleDate = @sSettleDate,  wStatus = (CASE WHEN wTotSetAmt + ROUND(((b.wBFDrinkShareSettle + b.wBFDrinkNonShareSettle)), 4, 1) = wInAmt THEN 'C' ELSE 'O' END)
				FROM dbo.eBFTran e
				inner JOIN #sBFDrinkList b 
					ON b.wBFDrinkRID = e.RowID


				-- Checking wTotSetAmt IS NULL OR not
				IF EXISTS (SELECT RowID FROM dbo.eBFTran e WHERE e.RowID IN (SELECT wBFDrinkRID FROM #sBFDrinkList) AND e.wTotSetAmt IS NULL)
				BEGIN
					--Not accepted CASE
					SET @sRtnStatus = 'Error in eBFTran==>wTotSetAmt is null==>#sBFDrinkList==>' + CAST((SELECT * FROM #sBFDrinkList FOR XML AUTO) AS NVARCHAR(max))
					RAISERROR (@sRtnStatus, 11, 1)
				END
		
				-- #32 Add eExpTran
				-------------------------------------------------------------------------------------
				-- Add (-)ve Transactions at eExpTran
				-- Settle 卡消費 (外External)
				SELECT @sRecCount = COUNT(*) + 1 FROM (SELECT s.wCompNo, s.wCageCodeIn FROM #sMthEndLst s WHERE wCurTotExp_Card <> 0 AND s.wTranType = 'H' GROUP BY s.wCompNo, s.wCageCodeIn) AS s
				IF @sRecCount >0
				BEGIN
					-- Internal / External for UO
					SELECT @sRecCount = COUNT(*) + 1 FROM #sExpList WHERE wExpGroup IN ('UOE', 'UOI') AND (wExpShareSettle + wExpNonShareSettle) <> 0
					EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sRecCount, @sRID OUTPUT;
					SET @sStartRID = @sRID - (@sRecCount-1)

					INSERT INTO #sExpTranInsertList
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wTranNo,
					    wDate,
					    wCurDateTime,
					    wShift,
					    wAgentCodeIn,
					    wCardCodeIn,
					    wCurrCode,
					    wPrice,
					    wAmount,
					    wRemark,
					    wPeriodCodeIn,
					    wExpType,
					    wExpGroup,
					    wDeductType,
					    wSettleInstantTranNo,
					    wIsAdj,
					    wRequestAgentCodeIn
					)
					SELECT	
						@sStartRID + (ROW_NUMBER() OVER (ORDER BY s.wCompNo)) AS RowID,
						s.wCompNo, 
						s.wCageCodeIn, 
						@sStartRID + (ROW_NUMBER() OVER (ORDER BY s.wCompNo)) AS wTranNo, 
						@sSettleDate, 
						@sCurDateTime,	
						@sShift,
						s.wAgentCodeIn, 
						s.wCardCodeIn,
						s.wCurrCode,
						ISNULL(SUM(s.wExpShareSettle +s.wExpNonShareSettle),0) * -1 AS wPrice,
						ISNULL(SUM(s.wExpShareSettle +s.wExpNonShareSettle),0) * -1 AS wAmount,
						'[' + @sAgentCode + @sAgentCName + N'於' + @sCompCName + N'即出己付]-轉扣 ' + @sExpCard2CName + N' 卡消費支',
						ISNULL(msp.wPeriodCodeIn, CAST(s.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001') AS wPeriodCodeIn,
						CASE WHEN s.wExpGroup = 'UOE' THEN 'E' ELSE 'I' END,
						'UO',
						'DC', 
						@sSettleTranNo, 
						'Y', 
						s.wRequestAgentCodeIn
					FROM #sExpList s
					LEFT JOIN dbo.mSettlePeriod msp 
						ON msp.wCompNo = s.wCompNo 
						AND msp.wCageCodeIn = s.wCageCodeIn 
						AND msp.wYear + msp.wMonth = @pYearMth
					WHERE
						s.wExpGroup IN ('UOE', 'UOI')
						AND (s.wExpShareSettle + s.wExpNonShareSettle) <> 0
					GROUP BY
						s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, s.wCardCodeIn, s.wCurrCode, msp.wPeriodCodeIn, s.wRequestAgentCodeIn, s.wExpGroup
				END

				-----------------------------
				-- Settle 內消費 (內Internal)
				SELECT  @sRecCount = COUNT(*) + 1 FROM (SELECT wCompNo, s.wCageCodeIn FROM #sMthEndLst s WHERE wCurTotExp <> 0 AND s.wTranType = 'H' GROUP BY s.wCompNo, s.wCageCodeIn) AS s
				IF @sRecCount >0
				BEGIN
					EXEC spa.GetRowID_Mut @sCompNoMain, 'eExpTran', @sRecCount, @sRID OUTPUT;
					SET @sStartRID = @sRID - (@sRecCount-1)

					INSERT INTO #sExpTranInsertList
					(
					    RowID,
					    wCompNo,
					    wCageCodeIn,
					    wTranNo,
					    wDate,
					    wCurDateTime,
					    wShift,
					    wAgentCodeIn,
					    wCardCodeIn,
					    wCurrCode,
					    wPrice,
					    wAmount,
					    wRemark,
					    wPeriodCodeIn,
					    wExpType,
					    wExpGroup,
					    wDeductType,
					    wSettleInstantTranNo,
					    wIsAdj,
					    wRequestAgentCodeIn
					)					
					SELECT
						@sStartRID +(ROW_NUMBER() OVER (ORDER BY s.wCompNo)) AS RowID,
						s.wCompNo, 
						s.wCageCodeIn, 
						@sStartRID +(ROW_NUMBER() OVER (ORDER BY s.wCompNo)) AS wTranNo, 
						@sSettleDate, 
						@sCurDateTime, 
						@sShift,
						s.wAgentCodeIn, 
						'' AS wCardCodeIn,
						s.wCurrCode,
						SUM(s.wExpShareSettle +s.wExpNonShareSettle) * -1 AS wPrice,
						SUM(s.wExpShareSettle +s.wExpNonShareSettle) * -1 AS wAmount,						
						'['+@sAgentCode+@sAgentCName + N'於' + @sCompCName + N'即出己付]-轉扣 ' + @sExpCard2CName + N'卡消費支' AS wRemark,
						ISNULL(msp.wPeriodCodeIn, CAST(s.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001') AS wPeriodCodeIn,
						'I',
						'RCRM',
						'', 
						@sSettleTranNo, 
						'Y', 
						s.wRequestAgentCodeIn
					FROM #sExpList s
					LEFT JOIN dbo.mSettlePeriod msp 
						ON msp.wCompNo = s.wCompNo 
						AND msp.wCageCodeIn = s.wCageCodeIn 
						AND msp.wYear + msp.wMonth = @pYearMth
					WHERE
						s.wExpGroup = ''
						AND (s.wExpShareSettle + s.wExpNonShareSettle) <> 0
					GROUP BY
						s.wCompNo, s.wCageCodeIn, s.wAgentCodeIn, wCurrCode, msp.wPeriodCodeIn, s.wRequestAgentCodeIn
				END

				-- Insert eExpTran
				IF (SELECT COUNT(1) FROM #sExpTranInsertList setl) > 0
				BEGIN
					Insert into eExpTran(
						RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wCurDateTime, wShift,
						wAgentCodeIn, wCardCodeIn, wCustName, wShopName,
						wExpTypeCode, wExpTargetCode, wExpCode,	wExpSubCode1, wCurCode,
						wRoomNo, wRoomCfmCode, wRoomBookDt, wRoomCheckInDt,	wRoomDeptDt, wNight, wUnit,
						wPrice,	wRoomExpAmt, wAmount, wExpLocation, wVoucherNo,	wVoucherDt,	wRemark,
						wPeriodCodeIn, wExpType, wExpGroup, wDeductType, wPrtPage, wPrtRow, wTotSetAmt, wUpdBy, wUpdDt,
						wRefRid, wReferId, wExpSite, wReferUpdBy, wSettleInstantTranNo,	wEliteCodeIn, wIsAdj, wRequestAgentCodeIn)
					SELECT 
						setl.RowID, setl.wCompNo, setl.wCageCodeIn, setl.wTranNo, setl.wDate, setl.wCurDateTime, setl.wShift,
						setl.wAgentCodeIn, setl.wCardCodeIn, '', '', NULL, NULL, NULL, NULL, setl.wCurrCode,
						'', '', NULL, NULL, NULL, 0, 1,
						setl.wPrice, 0, setl.wAmount, '', '', setl.wDate, setl.wRemark,
						setl.wPeriodCodeIn, setl.wExpType, setl.wExpGroup, setl.wDeductType, 0, 0, 0, @pUpdBy, @sCurDateTime,
						NULL, NULL, '', NULL, setl.wSettleInstantTranNo, NULL, setl.wIsAdj, setl.wRequestAgentCodeIn 
					FROM #sExpTranInsertList setl
				END

				SELECT @sRecCount = COUNT(*) FROM (SELECT s.wCompNo, s.wCageCodeIn FROM #sMthEndLst s WHERE (wCurTotExp_Card <>0 OR wCurTotExp <>0) AND s.wTranType='H' GROUP BY s.wCompNo, s.wCageCodeIn) AS s
				IF @sRecCount >0
				BEGIN		
					-- UPDATE 消費按金	
					UPDATE eet
					SET eet.wIsDepositExposed = 'Y', eet.wUpdBy = @pUpdBy, eet.wUpdDt = @sCurDateTime
					FROM #sExpDepositLst sedl
					INNER JOIN dbo.eExpTran eet 
						ON eet.RowID = sedl.RowID
				END


				-- #33 Sync Records WITH CRM System
				IF (SELECT COUNT(1) FROM #sExpTranInsertList setl WHERE setl.wExpGroup = 'RCRM') > 0
				BEGIN
					DECLARE @eXML	XML;
            
					SELECT @eXML= ( 
						SELECT 
							   setl.wCompNo,
							   setl.wDate,
							   setl.wAgentCodeIn,
							   setl.RowID AS wExpTranRid,
							   setl.wCurrCode,
							   setl.wAmount,
							   setl.wRemark 
						FROM #sExpTranInsertList setl
						WHERE setl.wExpGroup = 'RCRM'
					FOR XML RAW('Record'), ROOT('DataSet'))

					DECLARE @pErrCode INT,
							@pErrMsg NVARCHAR(200);
					EXEC spa.SetQueProcsSettleInstantSyncExp @pXML = @eXML,                 -- xml
															 @pErrCode = @pErrCode OUTPUT, -- int
															 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				END

				-- #34 Add BFTran, CurPoint
				IF (@pHavePoint = 'Y') AND (SELECT SUM(smel.wDrinkRemain) FROM #sMthEndLst smel WHERE smel.wTranType = 'H' AND smel.wDrinkRemain <> 0) > 0
				BEGIN
					EXEC spa.GetRowID_Mut @sCompNoMain, 'eBFTran', @sRecCount, @sRID OUTPUT;
					SET @sStartRID = @sRID - (@sRecCount-1)

					INSERT INTO dbo.eBFTran
							( RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wDate, wShift, wCurDateTime, wTranNo, wAgentCodeIn, wFrAgentCodeIn,
								wCurrCode, wInAmt, wOutAmt, wExpirePeriod, wActionType, wItemGrp, wRemark, wTotSetAmt, wLastSettleDate,
								wStatus, wUpdBy, wUpdDt, wSettleTranNo, wPeriodCodeIn_Process, wBFRID, wSettleInstantTranNo, wFxRate,
								wInAmtHKD, wOutAmtHKD, wTotSetAmtHKD, wExpGroup, wGuid, wPointType, wMonthlyInterestRID, wIsTransfer )
					SELECT 
						@sStartRID +(ROW_NUMBER() OVER (ORDER BY smel.wCompNo)) AS RowID, smel.wCompNo, smel.wCageCodeIn, ISNULL(msp.wPeriodCodeIn, CAST(smel.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'),
						@sCurDateTime, @sShift, @sCurDateTime, @sStartRID +(ROW_NUMBER() OVER (ORDER BY smel.wCompNo)), smel.wAgentCodeIn, '', smel.wCurrCode, smel.wDrinkRemain, 0, smel.wExpirePeriod,
						'', 'DRINK', @pYearMth + N'即出', 0, NULL, 'O', @pUpdBy, @sCurDateTime, NULL, ISNULL(msp.wPeriodCodeIn, CAST(smel.wCompNo AS VARCHAR(2)) +'_' + @pYearMth + '_001'), NULL, @sSettleTranNo, 1, 
						smel.wDrinkRemain, 0, 0, NULL, NULL, smel.wPointType, NULL, 'N'
					FROM #sMthEndLst smel
					LEFT JOIN dbo.mSettlePeriod msp 
						ON msp.wCompNo = smel.wCompNo 
						AND msp.wCageCodeIn = smel.wCageCodeIn 
						AND msp.wYear + msp.wMonth = @pYearMth
					WHERE 
						smel.wTranType = 'H'
						AND smel.wDrinkRemain > 0
				END

				----------------------------------------------------------------------------------------------------
				DECLARE 
					@cuChip_Key						VARCHAR(2), 
					@cuChip_CompNo					BIGINT, 
					@cuChip_CageCodeIn				VARCHAR(14), 
					@cuChip_CurrCode				VARCHAR(3),
					@cuChip_Depositor				NVARCHAR(50), 
					@cuChip_Amount					NUMERIC(18,4),  
					@cuChip_AgentCodeIn				VARCHAR(14),
					@cuChip_Remark					NVARCHAR(1500),	
					@cuChip_CustomerRid				BIGINT,
					@cuChip_ToCompNo				INT, 
					@cuChip_ToCurrCode				VARCHAR(3), 
					@cuChip_ToDepositor				NVARCHAR(50),	
					@cuChip_ToAmount				NUMERIC(18,4),
					@cuChip_ToAgentCodeIn			VARCHAR(14),	
					@cuChip_ToRemark				NVARCHAR(1500), 
					@cuChip_ToCustomerRID			BIGINT,
					@cuChip_InstantTranNo			VARCHAR(20), 
					@cuChip_Guid					VARCHAR(30)

				-- #35 Call Transfer Centre
				UPDATE sctftg 
				SET sctftg.wCageCodeIn = @pCageCodeIn
				FROM #sChipTranFromToGrp sctftg
				WHERE sctftg.wTransferTranType = 'TO'
				AND sctftg.wCompNo = @pCompNo

				DECLARE @sTransferCentreInfo NVARCHAR(max);
				DECLARE cuChipTran CURSOR local static read_only
					FOR
						SELECT
							wGuid, wKey, wSettleInstantTranNo, wCompNo, wCageCodeIn, wCurrCode, wDepositor, wAmount, wAgentCodeIn, wRemark, wCustomerRid
						FROM #sChipTranFromToGrp
						WHERE
							wTransferTranType = 'FROM'

					OPEN cuChipTran
					FETCH NEXT FROM cuChipTran INTO @cuChip_Guid, @cuChip_Key, @cuChip_InstantTranNo, @cuChip_CompNo, @cuChip_CageCodeIn, @cuChip_CurrCode, @cuChip_Depositor, @cuChip_Amount, @cuChip_AgentCodeIn, @cuChip_Remark, @cuChip_CustomerRid

					WHILE (@@FETCH_STATUS = 0)
					BEGIN
						SET @sXMLStr = '';
						--SELECT @cuChip_CageCodeIn = MIN(mc.wCageCodeIn) FROM dbo.mCage mc WHERE mc.wCompNo = @cuChip_CompNo

						SET @sXMLStr = (SELECT
						(SELECT
						wMainCompNo	= @sCompNoMain
						,wMainCageCodeIn = @sCageCodeInMain
						,wMainCounter = '1'
						,wCompNo = @cuChip_CompNo
						,wCageCodeIn = CASE WHEN @cuChip_CompNo = @pCompNo THEN @pCageCodeIn ELSE @cuChip_CageCodeIn END
						,wCounter = '1'
						,wUpdBy	= @pUpdBy
						,wAuthBy = @pAuthBy
						,wDepositor = ''
						,wWithStore = 'Y'
						,wSearchOverSea = 'Y'
						,wCustomerRid = 0
						,wIDNo = ''
						,wFuncCd = 'spa.SetSettleInstantV2'
						FOR XML RAW('TransferModel'), TYPE) ,

						(  SELECT
								RunData = 'Y'
								,TranID = '1'
								,DtlID = RID
								,wTranSeq = RID
								,RowID = RID
								,wAgentCodeIn = wAgentCodeIn
								,wTransferTranType = wTransferTranType
								,wTransferType = 'CHIP'
								,wType = 'B'
								,wCompNo = CASE WHEN wTransferTranType = 'FROM' THEN 0 ELSE cft.wCompNo END 
								,wCageCodeIn = CASE WHEN wTransferTranType = 'FROM' THEN '' ELSE cft.wCageCodeIn END
								,wCounter = CASE WHEN wTransferTranType = 'FROM' THEN '' ELSE '1' END
								,wAmount = ABS(wAmount)
								,wCurrCode = wCurrCode
								,wFxRate = 1
								,wRefNo = ''
								,wRemark = @sChipTranDefaultRemark
								,wSysRemark = wRemark
							FROM #sChipTranFromToGrp cft
							WHERE
								wGUID = @cuChip_Guid
							FOR XML RAW('TransferModelDtl'), TYPE),

						(
						SELECT
							DtlID = RID
							,wStoreType = CASE WHEN wTransferTranType = 'FROM' THEN 'WIN' ELSE @sStoreType END
							,wSettleInstantTranNo =@cuChip_InstantTranNo
						FROM #sChipTranFromToGrp
						WHERE
							wGUID = @cuChip_Guid
						FOR XML RAW('ChipTranDtl'), TYPE)

					FOR XML PATH('DataSet'))
				
				
					SELECT @sLogXML = (
						SELECT 
							@pCompNo AS wCompNo,
							@pCageCodeIn AS wCageCodeIn,
							'SetSettleInstantV3' AS wPage,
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
							@sSettleTranNo AS wSettleTranNo,
							@pUpdBy AS wUpdBy,
							@pDeductExpOpt AS wDeductExpOpt,
							@pInstantCardCodeIn AS wInstantCardCodeIn,
							@pLocationGrp AS wLocationGrp,
							@pGlobalPointFxRate AS wGlobalPointFxRate,
							@pCustomerRid AS wCustomerRid,
							ISNULL(@pRemark, '') AS wRemark,
							@pCounter AS wCounter,
							ISNULL(CAST(@pCurrLst AS NVARCHAR(MAX)), '') AS wCurrLst,
							ISNULL(CAST(@pCommLst AS NVARCHAR(MAX)), '') AS wCommLst,
							CAST(@sXMLStr AS NVARCHAR(MAX)) AS wTransferCentreDataSet,
							@pGUID AS wGuid	
					FOR XML RAW('Record'), ROOT('DataSet'));
	 
					IF (@sTestMode = 'N') BEGIN
						EXEC spa.SetSettleInstantLog @pXML = @sLogXML, @pActionType = 'I', @pMainCompNo = 10, @pNonceToken = NULL, @pErrCode = 0, @pErrMsg = N''
					END

					EXEC spa.SetTransferCentre @sXMLStr,'N','', 'N', @cuChip_Guid OUTPUT, @sTransferCtrRtnCode OUTPUT, @sTransferCtrErrMessage OUTPUT

					IF @sTransferCtrRtnCode > 0 BEGIN
						SET @sRtnStatus= @sTransferCtrErrMessage
						RAISERROR (@sTransferCtrErrMessage, 16, 1);
					END

					FETCH NEXT FROM cuChipTran INTO @cuChip_Guid, @cuChip_Key, @cuChip_InstantTranNo, @cuChip_CompNo, @cuChip_CageCodeIn, @cuChip_CurrCode, @cuChip_Depositor, @cuChip_Amount, @cuChip_AgentCodeIn, @cuChip_Remark, @cuChip_CustomerRid
				END
				CLOSE cuChipTran
				DEALLOCATE cuChipTran


				-- #36 對扣Rolling
				-- Pass Guid INTO RollInsertXML
				;WITH cteRoll AS (
					SELECT *,
						ROW_NUMBER() OVER (ORDER BY wCompNo) AS wRowNo
					FROM #sRollTranDtl
				)
				UPDATE r SET r.wGuidDateTime = DATEADD(ms, r.wRowNo+@sLastGuidRowNo, @sRollXMLDateTime)
				FROM cteRoll r

				-- Set Guid Format
				--UPDATE
				--	r SET r.wGUID = dbo.fnGetGuid(@sCompNoMain,'INS')
				--FROM #sRollTranDtl r

				-- OP#38420, 永利1 永利2 永利皇宮(61, 18, 70), AA844 (5000013343) / JK844 (9500026451) 轉JK840 (9500026263)				
				IF (@sInstCardCodeIn = @sAgentCodeIn_AA844) OR (@sInstCardCodeIn = @sAgentCodeIn_JK844) BEGIN					
					UPDATE srtd SET srtd.wAgentCodeIn = @sAgentCodeIn_JK840
					FROM #sRollTranDtl srtd
					WHERE 
						srtd.wAgentCodeIn = @sInstCardCodeIn
						AND srtd.wCompNo IN (18, 61, 70)

					UPDATE srtd SET srtd.wCName = ma.wCName, srtd.wLineGrp = ma.wLineGrp
					FROM #sRollTranDtl srtd
					INNER JOIN dbo.mAgent ma
						ON ma.wAgentCodeIn = srtd.wAgentCodeIn
					WHERE 
						srtd.wAgentCodeIn = @sAgentCodeIn_JK840
						AND srtd.wCompNo IN (18, 61, 70)
				END

				-- Get Shift List
				INSERT INTO #sShiftList
				(
				    wCompNo,
				    wCageCodeIn,
				    wDate
				)
				SELECT 
					ecs.wCompNo, ecs.wCageCodeIn, MAX(ecs.wDate) AS wDate
				FROM dbo.eCompShift ecs
				WHERE 
					ecs.wEndDateTime IS NULL
					AND ecs.wStartDateTime < @sCurDateTime
				GROUP BY 
					ecs.wCompNo, 
					ecs.wCageCodeIn
				
				UPDATE s
				SET s.wXML = RollTranXML.wXML 
				FROM #sRollTranDtl s
				CROSS APPLY
				(
				   SELECT 
					  (
						 SELECT 
							RowID = 0,
                            wCompNo = t.wCompNo,
                            wCageCodeIn = t.wCageCodeIn,
                            wTranNo = t.wTranNo,
							wSeqNo = 1,
							wDate = ISNULL(ecs.wDate, @sSettleDate),
							wShift = @sShift,
							wRollDateTime = @sCurDateTime,
							wCashType = 'N',
                            wChipCode = t.wChipCode,
                            wCurrCode = t.wCurrCode,
                            wSettleCurrCode = t.wSettleCurrCode,
                            wCardCode = t.wCardCode,
                            wRolling = t.wRolling,
							wDailyBal = 0,
							wMthBal = 0,
                            wCashAmt = t.wRoll_C,
                            wCapitalAmt = t.wRoll_S,
                            wIOUAmt = t.wRoll_I,
                            wCIOUAmt = t.wRoll_CI,
                            wMIOUAmt = t.wRoll_MI,
                            wRemark = t.wRemark,
                            wSetType = t.wSetType,
                            wPeriodCodeIn = t.wPeriodCodeIn,
                            wAgentCodeIn = t.wAgentCodeIn,
                            wCName = t.wCName,
							wAgentStaffName = '',
                            wLineGrp = t.wLineGrp,
                            wCageCName = t.wCageCName,                            
                            wFxRate = t.wFxRate,
                            wShowType = t.wShowType,
                            wPlayType = t.wPlayType,
                            wIsMthInterestRoll = t.wIsMthInterestRoll,
                            wIsLocalCapital = t.wIsLocalCapital,
                            wPrtPage = 1,
							wPrtRow = 1,
							wMIORatioAmt = 0,
							wMIORatio = 0,
							wCounter = '1',
							wUpdBy = @pUpdBy,
							wUpdDt = @sCurDateTime,
							wRollSource = '',
							wRefNoBPlay = t.wRefNoBPlay,
                            wOperateRefNo = '',
							wSettleInstantTranNo = @sSettleTranNo,
                            wGuid = '', -- Loop to insert Gen
                            wFxRateChip = t.wFxRateChip,
                            wTelbSessionID = t.wTelbSessionID,
                            wSettleInstantRefNo = t.wSettleInstantRefNo 
						 FROM #sRollTranDtl t
						 LEFT JOIN #sShiftList ecs
							ON ecs.wCompNo = t.wCompNo
							AND ecs.wCageCodeIn = t.wCageCodeIn							
						 WHERE 
							t.wRowNum = s.wRowNum
						 FOR XML RAW('Record'), ROOT('DataSet')
					  ) wXML
				) RollTranXML 

				--print 'Step 8.1:Start Insert Rolling ' +CAST (sysdatetime() AS VARCHAR)

				DECLARE 
					@sKeyNo					INT,
					@sCurrIsLocalCapital	VARCHAR(1),
					@sIsLocalCapital		VARCHAR(1),
					@sNewRollTranNo			VARCHAR(14),
					@sNewRollRowID			BIGINT,
					@cuAgentCodeIn			VARCHAR(14)

				SET @sCurrIsLocalCapital = ''
				-- Loop for inserting eRollTranDtl
				DECLARE cuTran CURSOR local static read_only
				FOR
					SELECT
						wAgentCodeIn, wXML, wSortKey, wIsLocalCapital
					FROM #sRollTranDtl
					ORDER BY
						wAgentCodeIn, wCompNo, wCageCodeIn, wCardCode,wChipCode, wCurrCode, wPlayType, wSortKey, wIsLocalCapital

				OPEN cuTran
				FETCH NEXT FROM cuTran INTO @cuAgentCodeIn, @cuXML, @sKeyNo, @sIsLocalCapital
				WHILE (@@FETCH_STATUS = 0)
				BEGIN
					IF @sCurrIsLocalCapital=''
					BEGIN
						SET @sCurrIsLocalCapital = @sIsLocalCapital
					END
					-- Force to close
					ELSE IF @sCurrIsLocalCapital <> @sIsLocalCapital AND ISNULL(@sNewRollTranNo,'') <> ''
					BEGIN
						SET @sCurrIsLocalCapital=@sIsLocalCapital
						UPDATE e
						SET 
							e.wStatus = 'C',
							e.wOutDateTime = SYSDATETIME()
						FROM dbo.eRollTran e WITH (ROWLOCK)
						WHERE
							e.wTranNo = @sNewRollTranNo
					END

					SET @sRollDtlRtnCode = 0
					SET @sRollDtlErrMsg = ''
					SET @sRollTranDtlRID = 0
					SET @sRollTranRID = 0
					SET @cuXML = replace(@cuXML,'wTelbSessionID=""', '')
					SET @sRollDtlXML = CONVERT(xml, replace(@cuXML,'wGuid=""', 'wGuid="' + dbo.fnGetGuid(@sCompNoMain,'INS') + '"' ))
				
					INSERT INTO #sRtnRollTranDtl ( wRollTranDtlRid )
					EXEC spa.SetRolling @sCompNoMain, @sRollDtlXML, NULL, @sRollDtlRtnCode OUTPUT, @sRollDtlErrMsg OUTPUT, @sRollTranRID OUTPUT, @sRollTranDtlRID OUTPUT

					IF (@sRollDtlErrMsg <> 'OK' AND @sRollDtlErrMsg <> '') BEGIN
						--ROLLBACK TRAN
						SET @sRtnStatus=@sRollDtlErrMsg + ', Fail IN Insert eRollTranDtl:' + @sRollDtlErrMsg + CHAR(10) + CHAR(13) + @cuXML
						RAISERROR(@sRtnStatus, 11, 1)
					END					

					-- 加入Close Tmp List
					IF (SELECT COUNT(*) FROM #sTmpCloseRollList stcrl WHERE stcrl.RollTranRID = @sRollTranRID) = 0 
					BEGIN
						INSERT INTO #sTmpCloseRollList ( RollTranRID )
						SELECT @sRollTranRID
					END 

					FETCH NEXT FROM cuTran INTO @cuAgentCodeIn, @cuXML, @sKeyNo, @sIsLocalCapital
				END
				CLOSE cuTran
				DEALLOCATE cuTran

				-- Dtl只有即出數就Close
				;WITH cteNoneCloseList AS (
					SELECT DISTINCT ert.RowID
					FROM dbo.eRollTran ert
					INNER JOIN dbo.eRollTranDtl ertd
						ON ertd.wTranNo = ert.wTranNo
					INNER JOIN #sTmpCloseRollList stcrl
						ON ert.RowID = stcrl.RollTranRID
					WHERE 
						ISNULL(ertd.wSettleInstantTranNo, '') = ''
				)
				DELETE stcrl
				FROM #sTmpCloseRollList stcrl
				INNER JOIN cteNoneCloseList cncl
					ON cncl.RowID = stcrl.RollTranRID

				UPDATE ert SET ert.wStatus = 'C', ert.wStatus_Place = 'C', ert.wStatus_SMS = 'C', ert.wOutDateTime = dbo.fnUTC8Now()
				FROM dbo.eRollTran ert
				INNER JOIN #sTmpCloseRollList stcrl
					ON ert.RowID = stcrl.RollTranRID

	-- 'TH'
	--RAISERROR ('Test Handle', 11,1)

			-- #37 Checking Process & COMMIT TRAN
			IF (SELECT COUNT(*) FROM dbo.eSettleInstant_Lock esil WHERE esil.wAgentCodeIn = @pAgentCodeIn AND esil.wGuid = @pGUID) = 0
			BEGIN
				SET @sRtnStatus = N'轉碼不能重複即出'
				RAISERROR(@sRtnStatus, 11, 1)
			END
			 
			IF @sBeginTranCount = 0 AND @@trancount > 0
			BEGIN
				COMMIT TRANSACTION InstantTran
			END
			ELSE
				RAISERROR ('Unexpected Error', 11,1)
		END TRY
		BEGIN CATCH
			IF @@TRANCOUNT - @sBeginTranCount > 0 ROLLBACK TRAN InstantTran
			
			IF (@sTransferCtrRtnCode = 0) BEGIN
				SET @sRtnStatus=@sRtnStatus+ 'Unexpected Error:' + cast(ERROR_NUMBER() as nvarchar) +'=>'+ ERROR_MESSAGE()
			END

			DECLARE
				@vLogInfo 			NVARCHAR(MAX),
    			@vApiRtnCode		INT,
				@vApiLogRtnErrMsg	NVARCHAR(MAX)

			SET @vLogInfo = @sRtnStatus+ ','+ cast(ERROR_NUMBER() AS NVARCHAR) + ':' + ERROR_MESSAGE() + ', eRollTranXML:' + ISNULL(@cuXML ,'')

			EXEC spa.WriteErrorLog @sCompNoMain, @pCompNo, N'SetSettleInstantV3', @vLogInfo, @vApiRtnCode OUTPUT, @vApiLogRtnErrMsg OUTPUT
			GOTO ErrorHandle
		END CATCH
		--------------------------------------------------------------------
		-- Add Log when update
		DECLARE @sOldAgentRid	BIGINT,
				@sContentNew	NVARCHAR(1000),
				@sUpdDt			DATETIME2(7),
				@sLogRtnCode	INT,
				@sLogErrMsg		NVARCHAR(2000)

		SET @sContentNew = 'pCompNo:' + fns.ToString(@pCompNo) + ','  +
							    'pDate:' + fns.ToString(@pDate)  + ',' +
								'pShift:' + fns.ToString(@sShift)  + ',' +
								'pYearMth:' + fns.ToString(@pYearMth)  + ',' +
								'pAgentCodeIn:' + fns.ToString(@pAgentCodeIn)  + ',' +
								'pLineGrp:' + fns.ToString(@pLineGrp) + ','  +
								'pShowType: ' + fns.ToString(@pShowType) + ',' +
								'pCreateRec:' + fns.ToString(@pCreateRec)+ ',' +
								'pMode:' +fns.ToString (@pMode)+ ','+
								'pSettleTranNo:' +fns.ToString (@pSettleTranNo) +','+
								'pUpdBy:' + fns.ToString(@pUpdBy)+','+
								'pSettleTranNo:' +fns.ToString (@pSettleTranNo) +','+
								'pDeductExpOpt:' +fns.ToString (@pDeductExpOpt) +','+
								'pInstantCardCodeIn:' +fns.ToString(@pInstantCardCodeIn)
		
		SET @sUpdDt = dbo.fnUTC8Now()
		IF (@pAgentCodeIn != '')
		BEGIN
			SELECT @sOldAgentRid = RowId FROM dbo.mAgent WITH (NOLOCK) WHERE wAgentCodeIn=@pAgentCodeIn
		END
		--
		EXEC spa.WriteTableLog 10, N'1000000001', @pAgentCodeIn, @sOldAgentRid, N'SetSettleInstantV3', NULL, @sContentNew, 'u', 1000000000, @sUpdDt,
									   @sLogRtnCode OUTPUT, @sLogErrMsg OUTPUT
			
ErrorHandle:
        IF @@error <> 0 AND @sTransferCtrRtnCode = 0
			SET @sRtnStatus = @sRtnStatus + ', error no:' + CAST(@@error AS VARCHAR)
		ELSE IF ISNULL(@sRtnStatus,'')=''
			SET @sRtnStatus='OK'


		INSERT INTO #sInstantResult (wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName,
						wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll, wC_Roll, wC_Comm, wC_Drink,
						wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink,
						wMI_Roll, wMI_Comm, wMI_Drink,
						wBFDrink,
						wBFExp, wBFExpDeduct, wPenaltyDeduct, wPenalty, wBFPenalty, wCurTotComm, wCurTotDrink, wCurTotExp, wCurTotExp_Card,
						wCurTotDrinkRemain_Share, wCurTotDrinkRemain_NonShare, wDrinkRemain, wDrinkToNextMonth, wDrinkToCash, wDrinkPeriod,
						wExpRemain, wCommission, wCommissionCutoff, wTranType, wCommRate, wDrinkRate, wInstCardCodeIn,	wInstCardCode,
						wInstCardCName, wExpCard2CodeIn, wExpCard2Code,	wExpCard2CName,
						wBFExpCardCodeIn, wBFExpCardCode, wBFExpCardCName, wRtnStatus, wRtnSettleTran,
						wDrinkGrp,  wSettleLevel, wCurDateTime, wDeductExpOpt, 
						wGlobalPointFxRateToLocal, wGlobalPoint_InHKD, wGlobalPoint_InForeignCurr, wLocationGrp, wCommissionHKD, wCommissionCutoffHKD,
						wInstantCardCodeInBPlay)
		SELECT  0 AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, '' AS wCompCName, '' AS wAgentCode, '' AS wAgentCName, '' AS wDnAgentCode, '' AS wDnAgentCName,
				0 AS wCompNo, '' AS wCageCodeIn, '' AS wCageCName, @pAgentCodeIn AS wAgentCodeIn, '' AS wDnAgentCodeIn, '' AS wCurrCode, 0 AS w_TotalRoll, 0 AS wC_Roll, 0 AS wC_Comm, 0 AS wC_Drink,
				0 AS wS_Roll, 0 AS wS_Comm, 0 AS wS_Drink, 	0 AS wI_Roll, 0 AS wI_Comm, 0 AS wI_Drink, 0 AS wCI_Roll, 0 AS wCI_Comm, 0 AS wCI_Drink,
				0 AS wMI_Roll, 0 AS wMI_Comm, 0 AS wMI_Drink,
				0 AS wBFDrink,
				0 AS wBFExp, 0 AS wBFExpDeduct, 0 AS wPenaltyDeduct, 0 AS wPenalty, 0 AS wBFPenalty, 0 AS wCurTotComm, 0 AS	wCurTotDrink, 0 AS wCurTotExp, 0 AS	wCurTotExp_Card,
				0 AS wCurTotDrinkRemain_Share, 0 AS	wCurTotDrinkRemain_NonShare, 0 AS wDrinkRemain, 0 AS wDrinkToNextMonth, 0 AS wDrinkToCash, 0 AS	wDrinkPeriod,
				0 AS wExpRemain, 0 AS wCommission, 0 AS	wCommissionCutoff, '' AS wTranType,	0 AS wCommRate, 0 AS wDrinkRate, @sInstCardCodeIn AS wInstCardCodeIn, '' AS wInstCardCode,
				'' AS wInstCardCName, '' AS wExpCard2CodeIn, '' AS wExpCard2Code,	'' AS wExpCard2CName,
				'' AS wBFExpCardCodeIn,	'' AS wBFExpCardCode,'' AS wBFExpCardCName,	CONVERT(NVARCHAR(100), @sRtnStatus) AS wRtnStatus, ISNULL(@sSettleTranNo,'')  AS wRtnSettleTran,
				0  AS wDrinkGrp, 0 AS wSettleLevel,	NULL AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt, 
				@pGlobalPointFxRate, 0 AS wGlobalPoint_InHKD, 0 AS wGlobalPoint_InForeignCurr, @pLocationGrp, 0 AS wCommissionHKD, 0 AS wCommissionCutoffHKD,
				'' AS wInstantCardCodeInBPlay
		GOTO ResultHandle		
	END
	ELSE IF @pMode = 'V'
	BEGIN
		-- #38 Preview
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
					0  AS wDrinkGrp, 0 AS wSettleLevel,	NULL AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt, 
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
			wSettleCurrCode AS wCurrCode,
			ROUND(SUM(wComm), 0, 1) as wComm
		FROM #sCommListDtlSum
		WHERE wTranType = 'HD'
		GROUP BY
			wSettleCurrCode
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
		SELECT TOP 1 
			@sFirstCompNo_Share=e.wCompNo 
		FROM #sLocCompList c
		INNER JOIN #sMthEndLst e 
			ON c.wCompNo = e.wCompNo
		WHERE 
			c.wDrinkGrp = 0 
			AND (e.wC_Roll <> 0 OR e.wS_Roll <> 0 OR e.wI_Roll <> 0 OR e.wCI_Roll <> 0 OR e.wMI_Roll <> 0) 
			AND e.wTranType = 'H'
		ORDER BY 
			wSortSeq

		IF ISNULL(@sFirstCompNo_Share, 0) = 0 
		BEGIN
			SELECT TOP 1 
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
			ORDER BY 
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
				LEFT join #sLocCompList c 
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
			LEFT join cteTotalAmt d 
				ON e.wCompNo =d.wCompNo
			WHERE 
				e.wCompNo = @sFirstCompNo_Share 
				AND e.wTranType ='H'
		END

		SET @sFirstCompNo_NonShare = 0
		SELECT TOP 1 
			@sFirstCompNo_NonShare = e.wCompNo
		FROM #sMthEndLst e
		LEFT JOIN #sLocCompList c 
			ON c.wCompNo = e.wCompNo 
			AND c.wCageCodeIn = e.wCageCodeIn -- #1
		WHERE 
			c.wDrinkGrp =1 
			AND (e.wC_Roll <> 0 OR e.wS_Roll <> 0 OR e.wI_Roll <> 0 OR e.wCI_Roll <> 0 OR e.wMI_Roll <> 0)  
			AND e.wTranType ='H'
		ORDER BY wSortSeq


		IF ISNULL(@sFirstCompNo_NonShare,0) = 0 BEGIN
			SELECT TOP 1 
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

		IF ISNULL(@sFirstCompNo_NonShare,0) > 0 BEGIN
			;WITH cteTotalAmt AS (
				SELECT 
					@sFirstCompNo_NonShare AS wCompNo, 
					SUM(wBFDrink) AS wBFDrink,
					SUM(wCurTotExp) AS wCurTotExp,
					SUM(wCurTotExp_Card) AS wCurTotExp_Card,
					SUM(wDrinkRemain) AS wDrinkRemain,
					SUM(wExpRemain) AS wExpRemain
				FROM #sMthEndLst s
				LEFT join #sLocCompList c 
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
			LEFT join cteTotalAmt d 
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
				SET @sBPlayCardCodeIn = ''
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
						wInstantCardCodeInBPlay, wRpt_ItemCode, 
						wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, 
						wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, 
						wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
						wRpt_Korea_KRW, wRpt_Korea_CNY, 
						wRpt_Viet_HKD, wRpt_Viet_CNY, 
						--2023-07-03 Osborn add Viet_VND, Viet_USD
						wRpt_Viet_VND,wRpt_Viet_USD,
						wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
						wCurrRateLst_Display, wHavePoint )				
			SELECT  
				@sCompNoMain AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, c.wCName AS wCompCName, m.wAgentCode AS wAgentCode, m.wCName AS wAgentCName,
			 	m1.wAgentCode AS wDnAgentCode, m1.wCName AS wDnAgentCName, e.wCompNo, e.wCageCodeIn, c.wCageCName AS wCageCName, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode,
				(e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) AS w_TotalRoll,
				e.wC_Roll, e.wC_Comm, e.wC_Drink, e.wS_Roll, e.wS_Comm, e.wS_Drink, e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink,
				e.wMI_Roll, e.wMI_Comm, e.wMI_Drink, e.wBFDrink, e.wBFExp, e.wBFExpDeduct, e.wPenaltyDeduct, e.wPenalty, e.wBFPenalty,
				e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card,	e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, 
				e.wDrinkRemain, e.wDrinkToNextMonth , e.wDrinkToCash, e.wDrinkPeriod, e.wExpRemain, e.wCommission, 0 AS wCommissionCutoff,
				'H' AS wTranType, 0 AS wCommRate, 0 AS wDrinkRate,
				ISNULL(@sInstCardCodeIn,'') AS wInstCardCodeIn, ISNULL(@sInstCardCode,'') AS wInstCardCode, ISNULL(@sInstCardCName,'') AS wInstCardCName,				
				ISNULL(@sExpCard2CodeIn,'') AS wExpCard2CodeIn, ISNULL(@sExpCard2Code,'') AS wExpCard2Code, ISNULL(@sExpCard2CName,'') AS wExpCard2CName,
				ISNULL(@sBFExpCardCodeIn,'') AS wBFExpCardCodeIn, ISNULL(@sBFExpCardCode,'') AS wBFExpCardCode, ISNULL(@sBFExpCardCName,'') AS wBFExpCardCName,
				'OK' AS wRtnStatus, @sProcessType AS wRtnSettleTran, 0 AS wDrinkGrp, 0 AS wSettleLevel, @sCurDateTime AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt,
				e.wCurrCodeLocal, e.wCommissionHKD, 0 AS wCommissionCutoffHKD, e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD,
				@pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, @pLocationGrp, '' AS wCustomerCName, NULL AS wUpdDt, 1000000000,
				ISNULL(@sCommByCurrLst,''), @sBPlayCardCodeIn, '' AS wRpt_ItemCode, 
				0 AS wRpt_Macau_Share_HKD, 0 AS wRpt_Macau_Share_CNY, 0 AS wRpt_Macau_WynnShare_HKD, 0 AS wRpt_Macau_WynnShare_CNY, 0 AS wRpt_Macau_NonShare_HKD, 0 AS wRpt_Macau_NonShare_CNY, 
				0 AS wRpt_Philip_HKD, 0 AS wRpt_Philip_CNY, 0 AS wRpt_Philip_PHP, 0 AS wRpt_Philip_TWD, 
				0 AS wRpt_Aust_AUD, 0 AS wRpt_Aust_HKD, 0 AS wRpt_Aust_CNY, 
				0 AS wRpt_Korea_KRW, 0 AS wRpt_Korea_CNY, 
				0 AS wRpt_Viet_HKD, 0 AS wRpt_Viet_CNY,
				--2023-07-03 Osborn add Viet_VND, Viet_USD
				0 AS wRpt_Viet_VND, 0 AS wRpt_Viet_USD,
				0 AS wRpt_Camb_HKD, 0 AS wRpt_Camb_CNY, 0 AS wRpt_Camb_USD, 
				ISNULL(@sCurrRateLst,''), @pHavePoint AS wHavePoint
			FROM #sLocCompList c
			LEFT JOIN cteMthEnd e 
				ON c.wCompNo = e.wCompNo 
				AND e.wCageCodeIn = c.wCageCodeIn -- #1
			LEFT JOIN mAgent m WITH (NOLOCK) 
				ON m.wAgentCodeIn = e.wAgentCodeIn
			LEFT JOIN mAgent m1 WITH (NOLOCK) 
				ON m1.wAgentCodeIn = e.wDnAgentCodeIn
			WHERE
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
						wInstantCardCodeInBPlay, wRpt_ItemCode, 
						wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, 
						wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, 
						wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
						wRpt_Korea_KRW, wRpt_Korea_CNY, 
						wRpt_Viet_HKD, wRpt_Viet_CNY,
						--2023-07-03 Osborn add Viet_VND, Viet_USD
						wRpt_Viet_VND,wRpt_Viet_USD,
						wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
						wCurrRateLst_Display, wHavePoint )				
			SELECT  
				@sCompNoMain AS wCompNoMain, @pYearMth AS wYearMth, 0 AS wConfirm, c.wCName AS wCompCName, m.wAgentCode AS wAgentCode, m.wCName AS wAgentCName,
			 	m1.wAgentCode AS wDnAgentCode, m1.wCName AS wDnAgentCName, e.wCompNo, e.wCageCodeIn, mc.wCName AS wCageCName, e.wAgentCodeIn, e.wDnAgentCodeIn, e.wCurrCode,
				(e.wC_Roll + e.wS_Roll + e.wI_Roll + e.wCI_Roll + e.wMI_Roll) AS w_TotalRoll, e.wC_Roll, e.wC_Comm, e.wC_Drink,
				e.wS_Roll, e.wS_Comm, e.wS_Drink, e.wI_Roll, e.wI_Comm, e.wI_Drink, e.wCI_Roll, e.wCI_Comm, e.wCI_Drink, e.wMI_Roll, e.wMI_Comm, e.wMI_Drink,
				e.wBFDrink,	e.wBFExp, e.wBFExpDeduct, e.wPenaltyDeduct,	e.wPenalty, e.wBFPenalty, e.wCurTotComm, e.wCurTotDrink, e.wCurTotExp, e.wCurTotExp_Card,
				e.wCurTotDrinkRemain_Share, e.wCurTotDrinkRemain_NonShare, e.wDrinkRemain, e.wDrinkToNextMonth, e.wDrinkToCash, e.wDrinkPeriod,
				e.wExpRemain, e.wCommission,
				(CASE WHEN CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(e.wCommission AS BIGINT)),2) AS INT) < 50
					THEN e.wCommission - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(e.wCommission AS BIGINT)),2) AS INT)
					ELSE e.wCommission - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(e.wCommission AS BIGINT)),2) AS INT) +50 END) AS wCommissionCutoff,
				'H' AS wTranType, 0 AS wCommRate, 0 AS wDrinkRate,
				ISNULL(@sInstCardCodeIn,'') AS wInstCardCodeIn, ISNULL(@sInstCardCode,'') AS wInstCardCode, ISNULL(@sInstCardCName,'') AS wInstCardCName,					
				ISNULL(@sExpCard2CodeIn,'') AS wExpCard2CodeIn, ISNULL(@sExpCard2Code,'')	AS wExpCard2Code, ISNULL(@sExpCard2CName,'') AS wExpCard2CName,
				ISNULL(@sBFExpCardCodeIn,'') AS wBFExpCardCodeIn,	ISNULL(@sBFExpCardCode,'') AS wBFExpCardCode, ISNULL(@sBFExpCardCName,'') AS wBFExpCardCName,
				'OK' AS wRtnStatus, CAST(@sProcessType AS NVARCHAR(100)) AS wRtnSettleTran, 0 AS wDrinkGrp, 0 AS wSettleLevel, @sCurDateTime AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt, 
				e.wCurrCodeLocal, e.wCommissionHKD,
				(CASE WHEN CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(e.wCommissionHKD AS BIGINT)),2) AS INT) < 50
					THEN e.wCommissionHKD - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(e.wCommissionHKD AS BIGINT)),2) AS INT)
					ELSE e.wCommissionHKD - CAST(RIGHT(CONVERT(NVARCHAR(20), CAST(e.wCommissionHKD AS BIGINT)),2) AS INT) +50 END) AS wCommissionCutoffHKD,
				e.wFxRateCurrToHKD, e.wFxRateDivideCurrToHKD, @pGlobalPointFxRate, e.wGlobalPoint_InHKD, e.wGlobalPoint_InForeignCurr, 
				@pLocationGrp, '' AS wCustomerCName, NULL AS wUpdDt, 1000000000,
				ISNULL(@sCommByCurrLst,''), @sBPlayCardCodeIn, '' AS wRpt_ItemCode, 
				0 AS wRpt_Macau_Share_HKD, 0 AS wRpt_Macau_Share_CNY, 0 AS wRpt_Macau_WynnShare_HKD, 0 AS wRpt_Macau_WynnShare_CNY, 0 AS wRpt_Macau_NonShare_HKD, 0 AS wRpt_Macau_NonShare_CNY, 
				0 AS wRpt_Philip_HKD, 0 AS wRpt_Philip_CNY, 0 AS wRpt_Philip_PHP, 0 AS wRpt_Philip_TWD, 
				0 AS wRpt_Aust_AUD, 0 AS wRpt_Aust_HKD, 0 AS wRpt_Aust_CNY, 
				0 AS wRpt_Korea_KRW, 0 AS wRpt_Korea_CNY, 
				0 AS wRpt_Viet_HKD, 0 AS wRpt_Viet_CNY, 
				--2023-07-03 Osborn add Viet_VND, Viet_USD
				0 AS wRpt_Viet_VND, 0 AS wRpt_Viet_USD, 
				0 AS wRpt_Camb_HKD, 0 AS wRpt_Camb_CNY, 0 AS wRpt_Camb_USD, 
				ISNULL(@sCurrRateLst, ''), @pHavePoint AS wHavePoint
			FROM #sLocCompList c
			LEFT JOIN #sMthEndLst e 
				ON c.wCompNo = e.wCompNo 
				AND e.wCageCodeIn = c.wCageCodeIn -- #1
			LEFT JOIN mAgent m WITH (NOLOCK) 
				ON m.wAgentCodeIn = e.wAgentCodeIn
			LEFT JOIN mAgent m1 WITH (NOLOCK) 
				ON m1.wAgentCodeIn = e.wDnAgentCodeIn
			LEFT JOIN dbo.mCage mc WITH (NOLOCK) 
				ON mc.wCompNo = e.wCompNo 
				AND mc.wCageCodeIn = e.wCageCodeIn
			WHERE 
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
					lc.wCName AS wCompCName, c.wCurrCode,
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
					SUM(CASE WHEN c.wRollTypeCode = 'MI' THEN c.wCommOrg ELSE 0 END ) AS wMI_Comm,

					SUM(CASE WHEN c.wRollTypeCode = 'C' THEN c.wDrinkShareOrg + c.wDrinkNonShareOrg ELSE 0 END ) AS wC_Drink,
					SUM(CASE WHEN c.wRollTypeCode = 'S' THEN c.wDrinkShareOrg + c.wDrinkNonShareOrg ELSE 0 END ) AS wS_Drink,
					SUM(CASE WHEN c.wRollTypeCode = 'I' THEN c.wDrinkShareOrg + c.wDrinkNonShareOrg ELSE 0 END ) AS wI_Drink,
					SUM(CASE WHEN c.wRollTypeCode = 'CI' THEN c.wDrinkShareOrg + c.wDrinkNonShareOrg ELSE 0 END ) AS wCI_Drink,
					SUM(CASE WHEN c.wRollTypeCode = 'MI' THEN c.wDrinkShareOrg + c.wDrinkNonShareOrg ELSE 0 END ) AS wMI_Drink
				FROM #sCommList c
				INNER JOIN #sLocCompList lc 
					ON lc.wCompNo = c.wCompNo 
					AND lc.wCageCodeIn = c.wCageCodeIn -- #1
				GROUP BY
					c.wCompNo, lc.wCName, c.wCageCodeIn, lc.wCageCName, c.wCurrCode
			)
			INSERT INTO #sInstantResult (wCurDateTime, wCompNoMain, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wCageCName, wTranType, wRpt_ItemCode,
										wCompCName, wCurrCode, w_TotalRoll, wCommission, wC_Roll, wS_Roll, wI_Roll, wCI_Roll, wMI_Roll, wC_Comm, wS_Comm, wI_Comm, wCI_Comm, wMI_Comm,
										wC_Drink, wS_Drink, wI_Drink, wCI_Drink, wMI_Drink)
			SELECT
				wCurDateTime, wCompNoMain, wAgentCodeIn, wAgentCode, wAgentCName, wCompNo, wCageCodeIn, wCageCName, wTranType, wRpt_ItemCode,
				wCompCName, wCurrCode, w_TotalRoll, ROUND(wCommission, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)), 
				wC_Roll, wS_Roll, wI_Roll, wCI_Roll, wMI_Roll,
				ROUND(wC_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wS_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wI_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wCI_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wMI_Comm, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),

				ROUND(wC_Drink, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wS_Drink, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wI_Drink, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wCI_Drink, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END)),
				ROUND(wMI_Drink, 0, (CASE WHEN @sIsDeductExpByComm = 'Y' THEN 0 ELSE 1 END))
			FROM cteCommList


			INSERT INTO #sInstantResult 
				( wCurDateTime, wAgentCodeIn, wAgentCode, wAgentCName, wCompNoMain, wTranType, wRpt_ItemCode,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
				wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY,
				--2023-07-03 Osborn add Viet_VND, Viet_USD
				wRpt_Viet_VND,wRpt_Viet_USD,
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD)
			SELECT 
				@sCurDateTime, @pAgentCodeIn, @sAgentCode, @sAgentCName, 0, 'RPP', wRpt_ItemCode,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,	
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
				wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, 
				--2023-07-03 Osborn add Viet_VND, Viet_USD
				wRpt_Viet_VND,wRpt_Viet_USD,
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD
			FROM #sPointExpenseList
		END

		INSERT INTO #sInstantResult
				( wCurDateTime, wAgentCodeIn, wAgentCode, wAgentCName, wCompNoMain, wTranType, wRpt_ItemCode,
				wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
				wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, 
				wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
				wRpt_Korea_KRW, wRpt_Korea_CNY, 
				wRpt_Viet_HKD, wRpt_Viet_CNY, 
				--2023-07-03 Osborn add Viet_VND, Viet_USD
				wRpt_Viet_VND, wRpt_Viet_USD, 
				wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD,
				wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount, wPt_SettleLocationGrp,
				wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, wPt_IsWynnShare)
		SELECT 
			@sCurDateTime, @pAgentCodeIn, @sAgentCode, @sAgentCName, 0, wTranType, wItemCode,
			wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
			wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD,	
			wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
			wRpt_Korea_KRW, wRpt_Korea_CNY, 
			wRpt_Viet_HKD, wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			wRpt_Viet_VND, wRpt_Viet_USD, 
			wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD,
			wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount, wPt_SettleLocationGrp,
			wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, sstids.wPt_IsWynnShare
		FROM #sSettleTranInstantDtlSum sstids
		WHERE sstids.wTranType = 'PT'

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


		--UPDATE Header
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
					wInstantCardCodeInBPlay, wRpt_ItemCode, 
					wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY,	wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY, 
					wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, 
					wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, 
					wRpt_Korea_KRW, wRpt_Korea_CNY, 
					wRpt_Viet_HKD, wRpt_Viet_CNY, 
					--2023-07-03 Osborn add Viet_VND, Viet_USD
					wRpt_Viet_VND, wRpt_Viet_USD,
					wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, 
					wCurrRateLst_Display, wHavePoint )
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
			'OK' AS wRtnStatus,	CAST('' AS NVARCHAR(100)) AS wRtnSettleTran, 0 AS wDrinkGrp, 0 AS wSettleLevel, @sCurDateTime AS wCurDateTime, @pDeductExpOpt AS wDeductExpOpt,
			max(e.wCurrCodeLocal), SUM(e.wCommissionHKD) AS wCommissionHKD, SUM(e.wCommissionCutoffHKD) AS wCommissionCutoffHKD,
			max(e.wFxRateCurrToHKD), max(e.wFxRateDivideCurrToHKD),	@pGlobalPointFxRate, SUM(e.wGlobalPoint_InHKD) AS wGlobalPoint_InHKD, 
			SUM(e.wGlobalPoint_InForeignCurr) AS wGlobalPoint_InForeignCurr, @pLocationGrp, '' AS wCustomerCName, NULL AS wUpdDt, 1000000000,
			@sCommByCurrLst , @sBPlayCardCodeIn, '' AS wRpt_ItemCode, 
			0 AS wRpt_Macau_Share_HKD, 0 AS wRpt_Macau_Share_CNY, 0 AS wRpt_Macau_WynnShare_HKD, 0 AS wRpt_Macau_WynnShare_CNY, 0 AS wRpt_Macau_NonShare_HKD, 0 AS wRpt_Macau_NonShare_CNY, 
			0 AS wRpt_Philip_HKD, 0 AS wRpt_Philip_CNY, 0 AS wRpt_Philip_PHP, 0 AS wRpt_Philip_TWD, 
			0 AS wRpt_Aust_AUD, 0 AS wRpt_Aust_HKD, 0 AS wRpt_Aust_CNY, 
			0 AS wRpt_Korea_KRW, 0 AS wRpt_Korea_CNY, 
			0 AS wRpt_Viet_HKD,	0 AS wRpt_Viet_CNY,
			--2023-07-03 Osborn add Viet_VND, Viet_USD
			0 AS wRpt_Viet_VND, 0 AS wRpt_Viet_USD,
			0 AS wRpt_Camb_HKD, 0 AS wRpt_Camb_CNY, 0 AS wRpt_Camb_USD, 
			@sCurrRateLst, @pHavePoint AS wHavePoint
		FROM #sMthEndLst e
		LEFT JOIN mAgent m 
			ON m.wAgentCodeIn = e.wAgentCodeIn
		WHERE 
			e.wTranType = 'H'
		GROUP BY 
			e.wAgentCodeIn, m.wAgentCode, m.wCName


		GOTO ResultHandle
	END


ResultHandle:
	
	-- Return Final Records
	SELECT 
		wCompNoMain, wYearMth, wConfirm, wCompCName, wAgentCode, wAgentCName,wDnAgentCode, wDnAgentCName,
		wCompNo, wCageCodeIn, wCageCName, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, w_TotalRoll,
		wC_Roll, wC_Comm, wC_Drink, wS_Roll, wS_Comm, wS_Drink, wI_Roll, wI_Comm, wI_Drink, wCI_Roll, wCI_Comm, wCI_Drink,
		wMI_Roll, wMI_Comm, wMI_Drink, wBFDrink,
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
		wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Macau_NonShare_HKD, wRpt_Macau_NonShare_CNY,
	   	wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, 
		wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY,
		wRpt_Korea_KRW, wRpt_Korea_CNY, 
		wRpt_Viet_HKD, wRpt_Viet_CNY,
		--2023-07-03 Osborn add Viet_VND, Viet_USD
		wRpt_Viet_VND, wRpt_Viet_USD,
		wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD,
		wCurrRateLst_Display, wHavePoint,
		wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount, wPt_SettleLocationGrp,
		wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, wPt_IsWynnShare
	FROM #sInstantResult
	ORDER BY wTranType, wAgentCode, wDnAgentCode, wDrinkGrp

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList

	IF OBJECT_ID('tempdb..#sSettleCommLst') IS NOT NULL
		DROP TABLE #sSettleCommLst

	IF OBJECT_ID('tempdb..#sRollTranOpenStatusList') IS NOT NULL
		DROP TABLE #sRollTranOpenStatusList
		
	IF OBJECT_ID('tempdb..#sRollTranDtl') IS NOT NULL
		DROP TABLE #sRollTranDtl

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

	IF OBJECT_ID('tempdb..#sTmpRollTranDtl') IS NOT NULL
		DROP TABLE #sTmpRollTranDtl

	IF OBJECT_ID('tempdb..#sRtnRollTranDtl') IS NOT NULL
		DROP TABLE #sRtnRollTranDtl

	IF OBJECT_ID('tempdb..#sBPlaySettleList') IS NOT NULL
		DROP TABLE #sBPlaySettleList

	IF OBJECT_ID('tempdb..#sEasyBetBPlayLst') IS NOT NULL
		DROP TABLE #sEasyBetBPlayLst

	IF OBJECT_ID('tempdb..#sEasyBetNewFlowLst') IS NOT NULL
		DROP TABLE #sEasyBetNewFlowLst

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

	IF OBJECT_ID('tempdb..#sChipTran') IS NOT NULL
		DROP TABLE #sChipTran

	IF OBJECT_ID('tempdb..#sChipTranFromTo') IS NOT NULL
		DROP TABLE #sChipTranFromTo

	IF OBJECT_ID('tempdb..#sChipTranFromToGrp') IS NOT NULL
		DROP TABLE #sChipTranFromToGrp

	IF OBJECT_ID('tempdb..#sSettleTranInstant') IS NOT NULL
		DROP TABLE #sSettleTranInstant

	IF OBJECT_ID('tempdb..#sSettleTranInstantDtl') IS NOT NULL
		DROP TABLE #sSettleTranInstantDtl

	IF OBJECT_ID('tempdb..#sSettleTranInstantDtlSum') IS NOT NULL
		DROP TABLE #sSettleTranInstantDtlSum

	IF OBJECT_ID('tempdb..#sCardSet') IS NOT NULL
		DROP TABLE #sCardSet

	IF OBJECT_ID('tempdb..#sInstant_BX_List') IS NOT NULL
		DROP TABLE #sInstant_BX_List

	IF OBJECT_ID('tempdb..#sShiftList') IS NOT NULL
		DROP TABLE #sShiftList

	IF OBJECT_ID('tempdb..#sTmpCloseRollList') IS NOT NULL
		DROP TABLE #sTmpCloseRollList

	IF OBJECT_ID('tempdb..#sEasyBetV3Lst') IS NOT NULL
		DROP TABLE #sEasyBetV3Lst

	IF OBJECT_ID('tempdb..#sInstantTelebetList') IS NOT NULL
		DROP TABLE #sInstantTelebetList

	IF OBJECT_ID('tempdb..#tmpCardCodeLst') IS NOT NULL
		DROP TABLE #tmpCardCodeLst

	IF OBJECT_ID('tempdb..#sExpTranInsertList') IS NOT NULL
		DROP TABLE #sExpTranInsertList
END





GO
