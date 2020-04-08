SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetAgentSummary_AmountByCurrCode] (
	/*		
		exec [test].[GetAgentSummary_AmountByCurrCode] '1000010180', '2015', '10', '', 'N', '',0	,'1000000001'		-- AA1
		exec [test].[GetAgentSummary_AmountByCurrCode] '1000048718', '2014', '06', '', 'N', '',0
		exec [test].[GetAgentSummary_AmountByCurrCode] '1000011604', '2015', '10', '', 'Y', '',0	

	*/
	@pAgentCodeIn AS VARCHAR(14)
	,@pYear AS VARCHAR(4)
	,@pMonth AS VARCHAR(2)
	,@pCardCodeIn AS VARCHAR(14)
	,@pShowCommDrink AS VARCHAR(1) = 'N'
	,@pLocation AS VARCHAR(50) = 'MACAU'
	,@pCompNo AS INT
	,@pCageCodeIn AS VARCHAR(14)
	,@pConditionXML AS XML
	-- 'global' = SHOW 環球概況
	--@pCurrCode AS NVARCHAR(5) = 'HKD'
	)
AS
BEGIN
	SET NOCOUNT ON
	
	-- Jay: Clone for VS get DataStructure ------
	/*
    DECLARE @sRtnLst TABLE
    (
    	RowID				BIGINT,
		wCurrCode			VARCHAR(3),
		wCurrCName			NVARCHAR(10),
        wAgentCodeIn		VARCHAR(14),
        wIOUAmount			NUMERIC (18,4) DEFAULT 0,
        wIOUExpireAmount	NUMERIC (18,4) DEFAULT 0,
		wIOUPenalty			NUMERIC (18,4) DEFAULT 0,
        wIAmount			NUMERIC (18,4) DEFAULT 0,
        wBAmount			NUMERIC (18,4) DEFAULT 0,
        wRollingAmount		NUMERIC (22,4) DEFAULT 0,
        wExpAmount			NUMERIC (18,4) DEFAULT 0,
        wExpAmountUO		NUMERIC (18,4) DEFAULT 0,
		wBFExpAmount		NUMERIC (18,4) DEFAULT 0,
		wBFDrinkAmount		NUMERIC (18,4) DEFAULT 0,
		wDrinkShareAmount	NUMERIC (18,4) DEFAULT 0,
		wDrinkNonShareAmount NUMERIC (18,4) DEFAULT 0,
		wPoints				NUMERIC (18,4) DEFAULT 0,
		wCommAmount			NUMERIC (18,4) DEFAULT 0,
		wHoldChipAmt		NUMERIC (18,4) DEFAULT 0,
		wIOUAmount_M_ALL	NUMERIC (18,4) DEFAULT 0,
		wIOUAmount_M_P		NUMERIC (18,4) DEFAULT 0,
		wRollingAmount_Instant NUMERIC(18, 4) DEFAULT 0
		--wEntryStatus			NVARCHAR(30),
		--wIntroducer			NVARCHAR(100),
		--wLstEntryDate		DATETIME2,
		--wMthEntryCount			INT,
		--wLst30DayEntryCount INT
	)
	SELECT * FROM @sRtnLst
	RETURN;
	*/
	-- End ---------------------------------------
	CREATE TABLE #RtnList (
		RowID BIGINT
		,wCompNo INT 
		,wCageCodeIn VARCHAR(14)
		,wLocation VARCHAR(50)
		,wCurrCode VARCHAR(3)
		,wCurrCName	NVARCHAR(20)
		,wAgentCodeIn VARCHAR(14)
		,wIOUAmount NUMERIC(18, 4) DEFAULT 0
		,wIOUAmountHKD NUMERIC(18, 4) DEFAULT 0
		,wIOUExpireAmount NUMERIC(18, 4) DEFAULT 0
		,wIOUPenalty NUMERIC(18, 4) DEFAULT 0
		,wIAmount NUMERIC(18, 4) DEFAULT 0
		,wBAmount NUMERIC(18, 4) DEFAULT 0
		,wRollingAmount NUMERIC(22, 4) DEFAULT 0
		,wExpAmount NUMERIC(18, 4) DEFAULT 0
		,wExpAmountUO NUMERIC(18, 4) DEFAULT 0
		,wBFExpAmount NUMERIC(18, 4) DEFAULT 0
		,wBFDrinkAmount NUMERIC(18, 4) DEFAULT 0
		,wPoints NUMERIC(18, 4) DEFAULT 0
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		,wIOUAmount_M_ALL NUMERIC(18, 4) DEFAULT 0
		,wIOUAmount_M_P NUMERIC(18, 4) DEFAULT 0
		,wRollingAmount_Instant NUMERIC(18, 4) DEFAULT 0
		);

	CREATE TABLE #ResultCredit_UpLvl
	(
		wAgentCodeIn		varchar(14)
		,wAgentCode			NVARCHAR(40)
		,wAgentCode_Display	NVARCHAR(60)
		,wCName				NVARCHAR(60)
		,wAgentLevel		int
		,wIsDirectCreditAcc		char(1)
		,wUpLvlAgentCodeIn		varchar(14)
		,wUpLvlAgentCode_Display	NVARCHAR(60)
		,wUpLvlCName				NVARCHAR(60)
		,wURemark				VARCHAR(20)
		,wCreditAmt				numeric(18,4)
		,wCapitalAmt				numeric(18,4)
		,wMthInterestAmt			numeric(18,4)
		,wCreditCapitalAmt		numeric(18,4)
		,wCashLoanAmt			numeric(18,4)
		,wMasterCasinoCreditAmt	numeric(18,4)
		,wEXPCreditAmt	numeric(18,4)
		,wTTLEXPCreditAmt	numeric(18,4)
		,wCreditAmtYellow	numeric(18,4)
		,wCreditAmtForeign	numeric(18,4)
		,wFreezeAmt	numeric(18,4)
		,wTTLFreezeAmt	numeric(18,4)
		,wIOUFreezeAmt	numeric(18,4)
		,wIOUFreezeAmt_OD	numeric(18,4)
		,wTTLIOUFreezeAmt	numeric(18,4)
		,wTTLIOUFreezeAmt_OD numeric(18,4)
		,wOutstanding_CAP	numeric(18,4)
		,wOutstanding_MTH	numeric(18,4)
		,wOutstanding_MASTER	numeric(18,4)
		,wOutstanding_CREDIT	numeric(18,4)
		,wOutstanding_IOU	numeric(18,4)
		,wOutstanding_CIO	numeric(18,4)
		,wOutstanding_CH	numeric(18,4)
		,wOutstanding_Y	numeric(18,4)
		,wOutstanding_Y_loan	 numeric(18,4)
		,wOutstanding_Y_Store	numeric(18,4)
		,wOutstanding_Y_NSettle	numeric(18,4)
		,wOutstanding_F	numeric(18,4)
		,wOutstanding_F_loan	numeric(18,4)
		,wOutstanding_F_Store	numeric(18,4)
		,wOutstanding_F_NSettle	numeric(18,4)
		,wOutstanding_CAP_N	numeric(18,4)
		,wOutstanding_MTH_N	numeric(18,4)
		,wOutstanding_MASTER_N	numeric(18,4)
		,wOutstanding_CREDIT_N	numeric(18,4)
		,wOutstanding_IOU_N	numeric(18,4)
		,wOutstanding_CIO_N	numeric(18,4)
		,wOutstanding_CH_N	numeric(18,4)
		,wOutstanding_Y_N	numeric(18,4)
		,wOutstanding_Y_N_loan	numeric(18,4)
		,wOutstanding_F_N	numeric(18,4)
		,wOutstanding_F_N_loan	numeric(18,4)
		,wOutstanding_CAP_OD	numeric(18,4)
		,wOutstanding_MTH_OD	numeric(18,4)
		,wOutstanding_MASTER_OD	numeric(18,4)
		,wOutstanding_CREDIT_OD	numeric(18,4)
		,wOutstanding_IOU_OD	numeric(18,4)
		,wOutstanding_CIO_OD	numeric(18,4)
		,wOutstanding_CH_OD	numeric(18,4)
		,wOutstanding_Y_OD	numeric(18,4)
		,wOutstanding_Y_OD_loan	numeric(18,4)
		,wOutstanding_F_OD	numeric(18,4)
		,wOutstanding_F_OD_loan	numeric(18,4)
		,wTTLOutstanding_CAP	numeric(18,4)
		,wTTLOutstanding_MTH	numeric(18,4)
		,wTTLOutstanding_MASTER	numeric(18,4)
		,wTTLOutstanding_CREDIT	numeric(18,4)
		,wTTLOutstanding_IOU	numeric(18,4)
		,wTTLOutstanding_CIO	numeric(18,4)
		,wTTLOutstanding_CH	numeric(18,4)
		,wTTLOutstanding_Y	numeric(18,4)
		,wTTLOutstanding_Y_loan	numeric(18,4)
		,wTTLOutstanding_Y_Store	numeric(18,4)
		,wTTLOutstanding_Y_NSettle	numeric(18,4)
		,wTTLOutstanding_F	numeric(18,4)
		,wTTLOutstanding_F_loan	numeric(18,4)
		,wTTLOutstanding_F_Store	numeric(18,4)
		,wTTLOutstanding_F_NSettle	numeric(18,4)
		,wTTLOutstanding_CAP_N	numeric(18,4)
		,wTTLOutstanding_MTH_N	numeric(18,4)
		,wTTLOutstanding_MASTER_N	numeric(18,4)
		,wTTLOutstanding_CREDIT_N	numeric(18,4)
		,wTTLOutstanding_IOU_N	numeric(18,4)
		,wTTLOutstanding_CIO_N	numeric(18,4)
		,wTTLOutstanding_CH_N	numeric(18,4)
		,wTTLOutstanding_Y_N	numeric(18,4)
		,wTTLOutstanding_Y_N_loan	numeric(18,4)
		,wTTLOutstanding_F_N	numeric(18,4)
		,wTTLOutstanding_F_N_loan	numeric(18,4)
		,wTTLOutstanding_CAP_OD	numeric(18,4)
		,wTTLOutstanding_MTH_OD	numeric(18,4)
		,wTTLOutstanding_MASTER_OD	numeric(18,4)
		,wTTLOutstanding_CREDIT_OD	numeric(18,4)
		,wTTLOutstanding_IOU_OD	numeric(18,4)
		,wTTLOutstanding_CIO_OD	numeric(18,4)
		,wTTLOutstanding_CH_OD	numeric(18,4)
		,wTTLOutstanding_Y_OD	numeric(18,4)
		,wTTLOutstanding_Y_OD_loan	numeric(18,4)
		,wTTLOutstanding_F_OD	numeric(18,4)
		,wTTLOutstanding_F_OD_loan	numeric(18,4)
		,wRealOutstanding_CAP	numeric(18,4)
		,wRealOutstanding_MTH	numeric(18,4)
		,wRealOutstanding_MASTER	numeric(18,4)
		,wRealOutstanding_CREDIT	numeric(18,4)
		,wRealOutstanding_IOU	numeric(18,4)
		,wRealOutstanding_CIO	numeric(18,4)
		,wRealOutstanding_CH	numeric(18,4)
		,wRealOutstanding_Y	numeric(18,4)
		,wRealOutstanding_F	numeric(18,4)
		,wRealOutstanding_CAP_N	numeric(18,4)
		,wRealOutstanding_MTH_N	numeric(18,4)
		,wRealOutstanding_MASTER_N	numeric(18,4)
		,wRealOutstanding_CREDIT_N	numeric(18,4)
		,wRealOutstanding_IOU_N	numeric(18,4)
		,wRealOutstanding_CIO_N	numeric(18,4)
		,wRealOutstanding_CH_N	numeric(18,4)
		,wRealOutstanding_Y_N	numeric(18,4)
		,wRealOutstanding_F_N	numeric(18,4)
		,wRealOutstanding_CAP_OD	numeric(18,4)
		,wRealOutstanding_MTH_OD numeric(18,4)
		,wRealOutstanding_MASTER_OD numeric(18,4)	
		,wRealOutstanding_CREDIT_OD	numeric(18,4)
		,wRealOutstanding_IOU_OD	numeric(18,4)
		,wRealOutstanding_CIO_OD	numeric(18,4)
		,wRealOutstanding_CH_OD	numeric(18,4)
		,wRealOutstanding_Y_OD	numeric(18,4)
		,wRealOutstanding_F_OD	numeric(18,4)
		,wIOUPenalty	numeric(18,4)
		,wIOUPenalty_Y	numeric(18,4)
		,wIOUPenalty_F	numeric(18,4)
		,wTTLIOUPenalty	numeric(18,4)
		,wTTLIOUPenalty_Y	numeric(18,4)
		,wTTLIOUPenalty_F	numeric(18,4)
		,wDnLvlAgentCodeIn varchar(14)

	)
	CREATE TABLE #sCredit_UpLvl_ByCurrCode (					
		wCurrCode VARCHAR(3),
		wIOUAmount_M_ALL numeric(18,4),
		wIOUAmount_M_P numeric(18,4)
	)
	CREATE TABLE #sSettleTranInstant (					
		wAgentCodeIn VARCHAR(14),
		wCurrCode VARCHAR(3),
		wRolling numeric(18,4),
		wRollingHKD numeric(18,4)
	)

	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED
	
	
	--信貸額概況V2
	declare @sIOUAmount_M_ALL numeric(18,4), @sIOUAmount_M_P numeric(18,4)

	--本月已即出轉碼
	declare @sRollingAmount_Instant numeric(18,4)

	--SELECT * FROM @sRtnLst
	-- SHR_MODE ----------------------------------------------------------------	
	CREATE TABLE #sTmpLevelList (wAgentCodeIn varchar(14))

	DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N'
		,@sIntroducer NVARCHAR(100) = ''
		,@sHoldChipAmt NUMERIC(18, 4) = 0
		,@sBonusPoints NUMERIC(18, 4) = 0

	CREATE TABLE #sCurrRate(
	wCurrCode varchar(3),
	wFxRate numeric(12,6),
	wFxRateMonth numeric(12,6),
	wFxRateDefault numeric(12,6)
	) 

	IF dbo.fnSHRInterfaceOn(@pAgentCodeIn) = 'Y'
	BEGIN
		SET @pShowCommDrink = 'N';
		SET @sSHRInterfaceOn = 'Y';

		INSERT INTO #sTmpLevelList
		SELECT wAgentCodeIn
		FROM dbo.fnGetLevelListWithFilter(NULL, @pYear + @pMonth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y')
	END
	ELSE
	BEGIN
		INSERT INTO #sTmpLevelList
		SELECT @pAgentCodeIn
	END


	--Get Agent 
	CREATE TABLE #tmpAgentLvl(
		wAgentCodeIn VARCHAR(14)
		,wAgentLevel INT
		,wUpLvlAgentCodeIn VARCHAR(14)
	)
	CREATE INDEX tmpAgentLvl_idx ON #tmpAgentLvl (wAgentCodeIn ASC,wAgentLevel ASC)

	INSERT INTO #tmpAgentLvl
	SELECT lv.wAgentCodeIn, ag.wAgentLevel, ag.wUpLvlAgentCodeIn
	FROM dbo.mAgentLevel lv
	INNER JOIN dbo.mAgent ag
	ON lv.wAgentCodeIn = ag.wAgentCodeIn
	WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn 	
	AND lv.wExpireYearMth = ''

	----------------------------------------------------------------------------
	----------wHoldChipAmt
	CREATE TABLE #tmpHoldChipAmt (
		wAgentCodeIn VARCHAR(14)
		,wCurrCode VARCHAR(3)
		,wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
		)

	INSERT INTO #tmpHoldChipAmt
	SELECT wAgentCodeIn
		,wCurrCode
		,Sum(wHoldChipAmt) AS wHoldChipAmt
	FROM mAgentBal
	WHERE wAgentCodeIn = @pAgentCodeIn
	GROUP BY wAgentCodeIn
		,wCurrCode

	--SELECT * FROM #tmpHoldChipAmt thca
	----------------------------------------------------------------------------
	---------@sIntroducer
	SELECT @sIntroducer = isnull(ma2.wAgentCode, '') + isnull(ma2.wCName, '') + CASE WHEN ma3.wAgentCode IS NOT NULL THEN ',' END + isnull(ma3.wAgentCode, '') + isnull(ma3.wCName, '')
	FROM (
		SELECT wAgentCodeIn
			,wIntroducerCodeIn
			,wIntroducerCodeIn2
		FROM mAgent
		WHERE wAgentCodeIn = @pAgentCodeIn
		) AS ma1
	LEFT JOIN mAgent ma2
		ON ma1.wIntroducerCodeIn = ma2.wAgentCodeIn
	LEFT JOIN mAgent ma3
		ON ma1.wIntroducerCodeIn2 = ma3.wAgentCodeIn
	--------------------------------------------------------------------------------------
	-- All Roll Tran Data
	;With cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wRolling, wCurrCode, wFxRateChip, wYear, wMonth, wSettleInstantTranNo
		from arch.vwRollTranDtl WITH (nolock)
		UNION
		Select RowID, wTranNo, wAgentCodeIn, wCompNo, wCageCodeIn, wRolling, wCurrCode, wFxRateChip, wYear, wMonth, wSettleInstantTranNo 
		from dbo.eRollTranDtl WITH (nolock)
	)
	Select rtd.* Into #sAllRollTranDtl
	From cteAllRollTranDtl rtd
	WHERE rtd.wAgentCodeIn = @pAgentCodeIn AND rtd.wYear = wYear AND rtd.wMonth = wMonth

	;With cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wShowType, wCompNo, wCurrCode, wTranNo, wPeriodCodeIn, wUpdDt 
		from arch.vwRollTran WITH (nolock)
		UNION
		Select RowID, wAgentCodeIn, wInDateTime, wOutDateTime, wShowType, wCompNo, wCurrCode, wTranNo, wPeriodCodeIn, wUpdDt  
		from dbo.eRollTran WITH (nolock)
	)
	Select Distinct rt.* Into #sAllRollTran
	From cteAllRollTran rt WITH (NOLOCK)
	INNER JOIN #sAllRollTranDtl rtd WITH (NOLOCK) ON rtd.wTranNo = rt.wTranNo
	--------------------------------------------------------------------------------------------------------------------------------
	DECLARE @sShowIOU VARCHAR(1)
		,@sShowIOU_DnLv VARCHAR(1)
		,@sShowDeposit VARCHAR(1)
		,@sShowDepositCard VARCHAR(1)
		,@sShowRoll VARCHAR(1)
		,@sShowRoll_DnLv VARCHAR(1)
	DECLARE @sShowExp VARCHAR(1)
		,@sShowComm VARCHAR(1)
		,@sShowDrink VARCHAR(1)
		,@sYearMth VARCHAR(6)
	DECLARE @sPrvYearMth VARCHAR(6)
		,@sPrvMthEndExist VARCHAR(1)
		,@sLineGrp NVARCHAR(10)
	DECLARE @sCutOffDate DATETIME

	--
	SET @sYearMth = @pYear + @pMonth;

	--- In ('V','P','Q','F')		
	--Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
	--		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
	SELECT @sLineGrp = g.wLineGrp
	FROM mAgent m
	INNER JOIN (
		SELECT wLineGrp
		FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
		) g
		ON g.wLineGrp = m.wLineGrp
	WHERE wAgentCodeIn = @pAgentCodeIn

	IF (@sLineGrp IS NULL)
	BEGIN
		SET @sLineGrp = '';
	END

	-- If CardCodeIn is not empty, check which info can show
	SELECT @sShowIOU = 'Y'
		,@sShowIOU_DnLv = 'Y'
		,@sShowDeposit = 'Y'
		,@sShowDepositCard = 'Y'
		,@sShowRoll = 'Y'
		,@sShowRoll_DnLv = 'Y'
		,@sShowExp = 'Y'
		,@sShowComm = 'Y'
		,@sShowDrink = 'Y';

	IF (@pCardCodeIn != '')
	BEGIN
		SELECT @sShowIOU = wShowIOU
			,@sShowIOU_DnLv = wShowIOU_DnLv
			,@sShowDeposit = wShowDeposit
			,@sShowDepositCard = wShowDepositCard
			,@sShowRoll = wShowRoll
			,@sShowRoll_DnLv = wShowRoll_DnLv
			,@sShowExp = wShowExp
			,@sShowComm = wShowComm
			,@sShowDrink = wShowDrink
		FROM mAgentCard
		WHERE wCardCodeIn = @pCardCodeIn
	END

	--- Check Month End Exist 
	-- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
	SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)

	IF (@sYearMth <= '201206')
		SET @sPrvMthEndExist = 'Y'
	ELSE
	BEGIN
		SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
		FROM eSettleTran
		WHERE wYearMth = @sPrvYearMth
			AND wSettleLineGrp = @sLineGrp

		-- For V Line, because no settlement Tran until now
		IF @sLineGrp = 'V'
			SET @sPrvMthEndExist = 'Y'
	END

	-- Get Current Date of Shift
	--Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
	SET @sCutOffDate = CONVERT(DATE, Getdate())

	INSERT INTO #sCurrRate
	SELECT mc.wCurrCode,
		(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wDate <= @sCutOffDate 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'DATE'
		ORDER BY mcp.wDate DESC), 
		(SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wYearMth <= @sYearMth 
		AND mcp.wToCurrCode = 'HKD'
		AND mcp.wType = 'MONTH'
		ORDER BY mcp.wYearMth DESC), 
		isnull( (SELECT TOP 1 wFxRate FROM dbo.mCurrencyPeriod mcp
		WHERE mc.wCurrCode = mcp.wCurrCode 
		AND mcp.wType = 'DEFAULT'
		ORDER BY mcp.wYearMth DESC),1) 	
	FROM dbo.mCurrency mc

	--------------------------------------------------------------------------------------------------------------------------------
	PRINT @sShowRoll;

	WITH TmpAllIOUTranDtl
	AS (
		SELECT e.wCompNo, e.wCageCodeIn
			,e.wCurrCode AS wCurrCode
			,sum(isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) AS wAmount
			,sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, ISNULL(e.wCheckOutDateTime, e.wCurDateTime))) < @sCutOffDate THEN isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0) ELSE 0 END)) AS wIOUExpireAmount
			,sum((isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) * (CASE WHEN ISNULL(e.wRateType,'D') = 'D' THEN ISNULL(scr.wFxRate,1) ELSE e.wFxRate END)) AS wAmountHKD
		FROM eIOUTran e
		LEFT JOIN #sCurrRate scr ON e.wCurrCode = scr.wCurrCode
		WHERE e.wTranType IN ('SO', 'IO', 'CIO')
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			--AND e.wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			AND wAgentCodeIn = @pAgentCodeIn
		GROUP BY e.wCompNo, e.wCageCodeIn
			,e.wCurrCode

		UNION ALL

		SELECT e.wCompNo, e.wCageCodeIn
			,e.wCurrCode AS wCurrCode
			,sum(isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) AS wAmount
			,sum((CASE WHEN DateAdd(d, e.wCreditDay - 1, Convert(DATE, e.wCurDateTime)) < @sCutOffDate THEN isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0) ELSE 0 END)) AS wIOUExpireAmount
			,sum((isnull(e.wAmount, 0) - isnull(e.wTotSetAmt, 0)) * (CASE WHEN ISNULL(e.wRateType,'D') = 'D' THEN ISNULL(scr.wFxRate,1) ELSE e.wFxRate END)) AS wAmountHKD
		FROM eSpecialIOUTran e
		LEFT JOIN #sCurrRate scr ON e.wCurrCode = scr.wCurrCode
		WHERE e.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO')
			AND e.wType IN ('F', 'Y')
			AND @sShowIOU = 'Y'
			AND e.wStatus = 'O'
			--AND e.wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			AND wAgentCodeIn = @pAgentCodeIn
			AND @sSHRInterfaceOn = 'Y'
		GROUP BY e.wCompNo, e.wCageCodeIn, e.wCurrCode
		)
		,TmpAllIOUTran
	AS (
		SELECT e.wCompNo, e.wCageCodeIn
			,e.wCurrCode
			,sum(isnull(e.wAmount, 0)) AS wAmount
			,sum(isnull(e.wIOUExpireAmount, 0)) AS wIOUExpireAmount
			,sum(isnull(e.wAmountHKD, 0)) AS wAmountHKD
		FROM TmpAllIOUTranDtl e
		GROUP BY e.wCompNo, e.wCageCodeIn
			,e.wCurrCode
		)
		,comp (
		wCompNo
		,wCageCodeIn
		,wLocation
		,wCName
		,wCageCName
		,wStatus
		,wSortSeq
		,wCurrCode
		,wCurrCodeAvailable
		)
	AS (
		SELECT mc.wCompNo
			,cg.wCageCodeIn
			,wLocation
			,mc.wCName
			,cg.wCName
			,cg.wStatus
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM mCompany mc
		INNER JOIN mCage cg
		ON cg.wCompNo = mc.wCompNo
		WHERE (@pCompNo = 0 OR @pCompNo = mc.wCompNo)
		AND (@pCageCodeIn = '' OR @pCageCodeIn = cg.wCageCodeIn)
		AND (@pLocation = '' OR @pLocation = mc.wLocation)

		UNION ALL

		SELECT wCompNo
			,wCageCodeIn
			,wLocation
			,wCName
			,wCageCName
			,wStatus
			,wSortSeq
			,CAST(LEFT(wCurrCodeAvailable, CHARINDEX(',', wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX))
			,STUFF(wCurrCodeAvailable, 1, CHARINDEX(',', wCurrCodeAvailable + ','), '')
		FROM comp
		WHERE wCurrCodeAvailable > ''
		)
	--SELECT * FROM TmpAllIOUTran tai
	--RETURN
		--SELECT * FROM comp
	INSERT INTO #RtnList (RowID,wCompNo, wCageCodeIn, wLocation, wCurrCode,wCurrCName,wAgentCodeIn,wIOUAmount,wIOUAmountHKD,wIOUExpireAmount,wIOUPenalty
						  ,wIAmount,wBAmount,wRollingAmount,wExpAmount,wExpAmountUO,wBFExpAmount,wBFDrinkAmount,wPoints,wHoldChipAmt
						  )
	SELECT ROW_NUMBER() OVER (
			ORDER BY comp.wSortSeq
			) AS RowID
		,comp.wCompNo
		,comp.wCageCodeIn
		,comp.wLocation
		,comp.wCurrCode
		,mcc.wCName AS wCurrCName 
		,@pAgentCodeIn AS wAgentCodeIn
		,iou.wAmount AS wIOUAmount
		,iou.wAmountHKD AS wIOUAmountHKD
		,iou.wIOUExpireAmount AS wIOUExpireAmount
		,0 AS wIOUPenalty
		,chip.wIAmount AS wIAmount
		,chipb.wBAmount AS wBAmount
		,rolling.wAmount AS wRollingAmount
		,exp.wAmount AS wExpAmount
		,exp.wUOAmount AS wExpAmountUO
		,bfExp.wBFExpAmount AS wBFExpAmount
		,bfdrink.wBFDrinkAmount AS wBFDrinkAmount
		------,dks.wDrink_Share AS wDrink_Share
		------,dkns.wDrink_NonShare AS wDrink_NonShare
		--,crl.wDrinkRate AS wPoints
		, 0 AS wPoints
		, 0 AS wHoldChipAmt
		--,0
		--,comm.wComm AS wComm
	FROM comp comp
	--INNER JOIN mCage cage
		--ON comp.wCompNo = cage.wCompNo
	--	AND cage.wCageCode = '001' -- tmp edit by jacky...del it when param add pCageCodein
	LEFT JOIN dbo.mCurrency mcc
		ON mcc.wCurrCode = comp.wCurrCode
	--LEFT JOIN 
	--	(
	--	Select wCompNo, wCurrCode, Sum(wDrinkRate) AS wDrinkRate FROM dbo.fnGetCommRateList(0, @sYearMth, @pAgentCodeIn, '', '', 'Y')
	--	WHERE wAgentCodeIn = @pAgentCodeIn
	--	GROUP BY wCompNo, wCurrCode
	--	) AS crl
	--	ON crl.wCurrCode = comp.wCurrCode 
	--	AND crl.wCompNo = comp.wCompNo
	--LEFT JOIN 
	--	(
	--	SELECT wCompNo, wCurrCode
	--		,Sum(wHoldChipAmt) AS wHoldChipAmt
	--	FROM mAgentBal
	--	WHERE wAgentCodeIn = @pAgentCodeIn
	--	GROUP BY wCompNo, wCurrCode
	--	) AS thca
	--	ON thca.wCurrCode = comp.wCurrCode 
	--	AND thca.wCompNo = comp.wCompNo
	LEFT JOIN
		-- Get IOU (Expire eg. 8月7日, 15天, 到期日是8月21日, 如到22日就是過期)
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode
			,SUM(wAmount) AS wAmount
			,SUM(wAmountHKD) AS wAmountHKD
			,SUM(wIOUExpireAmount) AS wIOUExpireAmount
		FROM TmpAllIOUTran
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS iou
		ON iou.wCurrCode = comp.wCurrCode
		AND iou.wCompNo = comp.wCompNo
		AND iou.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (I)
		(
		SELECT wCompNo, wCageCodeIn, wCurrCode AS wCurrCode
			,SUM(isnull(wCashChip, 0) + isnull(wNNChip, 0) - isnull(wTotSetAmt_Cash, 0) - isnull(wTotSetAmt_NN, 0)) AS wIAmount
		FROM eChipTran
		WHERE 
			--wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			 wAgentCodeIn = @pAgentCodeIn
			AND wTranType = 'CS'
			AND wStatus = 'O'
			AND (
				@sShowDeposit = 'Y'
				AND wType = 'I'
				)
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS chip
		ON chip.wCurrCode = comp.wCurrCode
		AND chip.wCompNo = comp.wCompNo
		AND chip.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Deposit (B)
		(
		SELECT mab.wCompNo, mab.wCageCodeIn, wCurrCode AS wCurrCode
			,SUM(mab.wStoreCashChip) AS wBAmount
		FROM dbo.mAgentBal mab
		WHERE 
		--wAgentCodeIn IN (
		--		SELECT wAgentCodeIn
		--		FROM #sTmpLevelList
		--		)
		--	AND (@sShowDepositCard = 'Y')
		mab.wAgentCodeIn = @pAgentCodeIn
		GROUP BY wCompNo, wCageCodeIn, wCurrCode
		) AS chipb
		ON chipb.wCurrCode = comp.wCurrCode
		AND chipb.wCompNo = comp.wCompNo
		AND chipb.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Rolling
		(
			SELECT rd.wCompNo, rd.wCageCodeIn
				, rd.wCurrCode AS wCurrCode
				,sum(rd.wRolling*rd.wFxRateChip) AS wAmount
			FROM #sAllRollTranDtl rd WITH (NOLOCK)
			INNER JOIN #sAllRollTran t WITH (NOLOCK)
				ON t.wTranNo = rd.wTranNo
			WHERE 
				--t.wAgentCodeIn IN (
				--	SELECT wAgentCodeIn
				--	FROM #sTmpLevelList
				--	)
				rd.wAgentCodeIn = @pAgentCodeIn
				AND rd.wYear = @pYear
				AND rd.wMonth = @pMonth
				AND @sShowRoll = 'Y'
				AND ISNULL(t.wShowType, '') IN ('', 'BX', 'E')
		GROUP BY rd.wCompNo, rd.wCageCodeIn, rd.wCurrCode
		) AS rolling
		ON rolling.wCurrCode = comp.wCurrCode
		AND rolling.wCompNo = comp.wCompNo
		AND rolling.wCageCodeIn = comp.wCageCodeIn
	LEFT JOIN
		-- Get Expense ('' - 食飛)
		(
		SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode AS wCurrCode
			,SUM(CASE WHEN wExpGroup != 'UO' THEN tmp.wAmount ELSE 0 END) AS wAmount
			,SUM(CASE WHEN wExpGroup = 'UO' THEN tmp.wAmount ELSE 0 END) AS wUOAmount
		FROM mSettlePeriod s
		INNER JOIN eExpTran tmp
			ON tmp.wPeriodCodeIn = s.wPeriodCodeIn
		WHERE 
			--wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			 wAgentCodeIn = @pAgentCodeIn
			AND s.wYear = @pYear
			AND s.wMonth = @pMonth
			--AND
			--	(wExpGroup = '' OR wExpGroup = 'UO')
			AND @sShowExp = 'Y'
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurCode
		) AS exp
		ON exp.wCurrCode = comp.wCurrCode
		AND exp.wCompNo = comp.wCompNo
		AND exp.wCageCodeIn = comp.wCageCodeIn
	-- Get B/F Expense (BFExp - 其他欠費)
	-- 因為是前月欠費, 當月月結之欠費及歸還不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	LEFT JOIN (
		SELECT tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode AS wCurrCode
			,SUM(tmp.wInAmt - tmp.wOutAmt) AS wBFExpAmount
		FROM mSettlePeriod s
		INNER JOIN eBFTran tmp
			ON tmp.wPeriodCodeIn_Process = s.wPeriodCodeIn
		WHERE 
			--wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			wAgentCodeIn = @pAgentCodeIn
			AND wItemGrp = 'BFEXP'
			AND s.wYear + s.wMonth <= @pYear + @pMonth
			AND NOT (
				tmp.wActionType = 'ADJ'
				AND s.wYear + s.wMonth = @pYear + @pMonth
				AND (isnull(tmp.wSettleTranNo, '') <> '')
				)
			--AND
			--	wExpGroup = 'BFEXP'
			AND @sShowExp = 'Y'
		GROUP BY tmp.wCompNo, tmp.wCageCodeIn, tmp.wCurrCode
		) AS bfExp
		ON bfExp.wCurrCode = comp.wCurrCode
		AND bfExp.wCompNo = comp.wCompNo
		AND bfexp.wCageCodeIn = comp.wCageCodeIn
	-- Get B/F Drink (BF Drink)
	-- 因為是前月食累, 當月月結之食累及扣數不顯示 (use wPeriodCodeIn_Process), 只是月結, 即出照扣
	-- When @sPrvMthEndExist ='Y', 先顯示  -- So will not show when 未月結, 但又到左下一個月 (eg. 31號-5號)
	LEFT JOIN (
		SELECT e.wCompNo, e.wCageCodeIn, e.wCurrCode AS wCurrCode
			,SUM(e.wInAmt - isnull(bfs.wSettleAmt, 0)) AS wBFDrinkAmount
		FROM mSettlePeriod s
		INNER JOIN eBFTran e
			ON e.wPeriodCodeIn_Process = s.wPeriodCodeIn
		LEFT JOIN (
			SELECT b.wBFRID
				,e.wAgentCodeIn AS wAgentCodeIn
				,SUM(b.wAmount) AS wSettleAmt
			FROM eBFTranSettle b
			INNER JOIN eBFTran e
				ON e.RowID = b.wSettleRID
			INNER JOIN mSettlePeriod s
				ON s.wPeriodCodeIn = e.wPeriodCodeIn_Process
			WHERE e.wItemGrp = 'DRINK'
				AND e.wActionType != ''
				AND e.wAgentCodeIn IN (
					SELECT wAgentCodeIn
					FROM #sTmpLevelList
					)
				AND s.wYear + s.wMonth <= @pYear + @pMonth
				-- Add this to filter all deduct which is create at current month monthend and instant settle,
				-- it is different from 食津累數表, it include the deduct of current month monthend and instant settle
				AND NOT (
					e.wActionType = 'ADJ'
					AND s.wYear + s.wMonth = @pYear + @pMonth
					AND (isnull(e.wSettleTranNo, '') <> '')
					)
			GROUP BY b.wBFRID
				,e.wAgentCodeIn
			) AS bfs
			ON bfs.wBFRID = e.RowID
				AND bfs.wAgentCodeIn = e.wAgentCodeIn
		WHERE wItemGrp = 'DRINK'
			AND wActionType = ''
			--AND e.wAgentCodeIn IN (
			--	SELECT wAgentCodeIn
			--	FROM #sTmpLevelList
			--	)
			AND e.wAgentCodeIn = @pAgentCodeIn
			AND s.wYear + s.wMonth <= @pYear + @pMonth
			AND (
				e.wExpirePeriod = ''
				OR e.wExpirePeriod >= @pYear + @pMonth
				)
			AND @sPrvMthEndExist = 'Y'
		GROUP BY e.wCompNo, e.wCageCodeIn, e.wCurrCode
		) AS bfDrink
		ON bfDrink.wCompNo = comp.wCompNo 
			AND bfDrink.wCageCodeIn = comp.wCageCodeIn
			AND bfDrink.wCurrCode = comp.wCurrCode
	LEFT JOIN mLookUp ml
		ON comp.wLocation = ml.wCode
			AND ml.wType = 'COUNTRY'
	WHERE comp.wStatus <> 'T'
	--*/
	--ORDER BY comp.wSortSeq;
	--SELECT * FROM #RtnList
	--------------------------------------------------------------------------------------------------------------
	--BEGIN
		CREATE TABLE #tmpIOUPenalty (
			wLocation VARCHAR(50),
			wCurrCode VARCHAR(3),
			wIOUPenalty NUMERIC(18, 4) DEFAULT 0,
			wIOUPenaltyHKD NUMERIC(18, 4) DEFAULT 0,
			wCompNo int,
			wCageCodeIn varchar(14)
			)

		IF @sSHRInterfaceOn = 'Y'
		BEGIN
			INSERT INTO #tmpIOUPenalty
			SELECT mc.wLocation AS wLocation, ip.wCurrCode
				,wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0))
				,wIOUPenaltyHKD = sum(isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0))
				,ip.wCompNo, cg.wCageCodeIn
			FROM eIOUPenalty ip
			INNER JOIN #sTmpLevelList v
				ON v.wAgentCodeIn = ip.wAgentCodeIn
			INNER JOIN mCompany mc
				ON ip.wCompNo = mc.wCompNo
			INNER JOIN mCage cg
				ON mc.wCompNo = cg.wCompNo
				AND cg.wCageCode = '001'
			WHERE ip.wActionType = ''
				AND ip.wDisable_Current != 1
				AND ip.wDisable_Permanent != 1
				AND ip.wStatus = 'O'
			GROUP BY mc.wLocation, ip.wCurrCode, ip.wCompNo, cg.wCageCodeIn
		END
		ELSE
		BEGIN
			INSERT INTO #tmpIOUPenalty
			SELECT mc.wLocation AS wLocation, ip.wCurrCode
				,wIOUPenalty = sum(isnull(ip.wCurPenalty, 0) - isnull(ip.wTotSettleAmt, 0))
				,wIOUPenaltyHKD = sum(isnull(ip.wCurPenaltyHKD, 0) - isnull(ip.wTotSettleAmtHKD, 0))
				, ip.wCompNo, cg.wCageCodeIn
			FROM eIOUPenalty ip
			INNER JOIN mCompany mc
				ON ip.wCompNo = mc.wCompNo
			INNER JOIN mCage cg
				ON mc.wCompNo = cg.wCompNo
				AND cg.wCageCode = '001'
			WHERE ip.wActionType = ''
				AND ip.wDisable_Current != 1
				AND ip.wDisable_Permanent != 1
				AND ip.wStatus = 'O'
				AND ip.wAgentCodeIn = @pAgentCodeIn
			GROUP BY mc.wLocation, ip.wCurrCode, ip.wCompNo, cg.wCageCodeIn

		END

		--SELECT * FROM #tmpIOUPenalty

		UPDATE rl
		SET rl.wIOUPenalty = ip.wIOUPenalty
		FROM #RtnList rl
		INNER JOIN
		#tmpIOUPenalty ip ON rl.wCurrCode = ip.wCurrCode AND rl.wCompNo = ip.wCompNo
		AND rl.wCageCodeIn = ip.wCageCodeIn

		--SELECT * FROM #RtnList
		--RETURN


		--信貸額概況V2
		-------------------------------------------------------------------------------------
		insert into #ResultCredit_UpLvl (
				wAgentCodeIn , wAgentCode , wAgentCode_Display ,wCName,wAgentLevel ,wIsDirectCreditAcc,wUpLvlAgentCodeIn ,wUpLvlAgentCode_Display ,wUpLvlCName ,wURemark 

				,wCreditAmt	,wCapitalAmt ,wMthInterestAmt,wCreditCapitalAmt ,wCashLoanAmt ,wMasterCasinoCreditAmt,wEXPCreditAmt ,wTTLEXPCreditAmt ,wCreditAmtYellow	,wCreditAmtForeign 

				,wFreezeAmt ,wTTLFreezeAmt 
		
				--凍M(自己)
				,wIOUFreezeAmt	,wIOUFreezeAmt_OD 
				--凍M(下線)
				,wTTLIOUFreezeAmt ,wTTLIOUFreezeAmt_OD 
				--個人 未扣凍M 借貸
				,wOutstanding_CAP 	,wOutstanding_MTH 	,wOutstanding_MASTER 	,wOutstanding_CREDIT 	,wOutstanding_IOU 	,wOutstanding_CIO 	,wOutstanding_CH 	,wOutstanding_Y 
				,wOutstanding_Y_loan ,wOutstanding_Y_Store 	,wOutstanding_Y_NSettle ,wOutstanding_F ,wOutstanding_F_loan 	,wOutstanding_F_Store 	,wOutstanding_F_NSettle 

				--個人 未扣凍M 借貸 -- 未過期
				,wOutstanding_CAP_N ,wOutstanding_MTH_N ,wOutstanding_MASTER_N ,wOutstanding_CREDIT_N ,wOutstanding_IOU_N ,wOutstanding_CIO_N ,wOutstanding_CH_N ,wOutstanding_Y_N 
				,wOutstanding_Y_N_loan 	,wOutstanding_F_N ,wOutstanding_F_N_loan 

				--個人 未扣凍M 借貸 -- 已過期
				,wOutstanding_CAP_OD ,wOutstanding_MTH_OD ,wOutstanding_MASTER_OD ,wOutstanding_CREDIT_OD ,wOutstanding_IOU_OD 	,wOutstanding_CIO_OD 	,wOutstanding_CH_OD ,wOutstanding_Y_OD 
				,wOutstanding_Y_OD_loan ,wOutstanding_F_OD 	,wOutstanding_F_OD_loan 

			----------------------------------------------------------------------

				--連下線 總 借貸
				,wTTLOutstanding_CAP ,wTTLOutstanding_MTH 	,wTTLOutstanding_MASTER ,wTTLOutstanding_CREDIT ,wTTLOutstanding_IOU ,wTTLOutstanding_CIO 	,wTTLOutstanding_CH ,wTTLOutstanding_Y 
				,wTTLOutstanding_Y_loan ,wTTLOutstanding_Y_Store ,wTTLOutstanding_Y_NSettle ,wTTLOutstanding_F ,wTTLOutstanding_F_loan ,wTTLOutstanding_F_Store ,wTTLOutstanding_F_NSettle 
	
				--連下線 總 借貸 -- 未過期
				,wTTLOutstanding_CAP_N 	,wTTLOutstanding_MTH_N 	,wTTLOutstanding_MASTER_N 	,wTTLOutstanding_CREDIT_N 	,wTTLOutstanding_IOU_N 	,wTTLOutstanding_CIO_N 	,wTTLOutstanding_CH_N 
				,wTTLOutstanding_Y_N ,wTTLOutstanding_Y_N_loan 	,wTTLOutstanding_F_N ,wTTLOutstanding_F_N_loan 	
		
				--連下線 總 借貸 -- 已過期
				,wTTLOutstanding_CAP_OD ,wTTLOutstanding_MTH_OD ,wTTLOutstanding_MASTER_OD 	,wTTLOutstanding_CREDIT_OD 	,wTTLOutstanding_IOU_OD ,wTTLOutstanding_CIO_OD 
				,wTTLOutstanding_CH_OD 	,wTTLOutstanding_Y_OD 	,wTTLOutstanding_Y_OD_loan 	,wTTLOutstanding_F_OD 	,wTTLOutstanding_F_OD_loan 

	

				--連下線 已扣凍M 借貸
				,wRealOutstanding_CAP ,wRealOutstanding_MTH ,wRealOutstanding_MASTER ,wRealOutstanding_CREDIT 
				,wRealOutstanding_IOU ,wRealOutstanding_CIO ,wRealOutstanding_CH ,wRealOutstanding_Y 
				,wRealOutstanding_F 
			
				--連下線 已扣凍M 借貸 -- 未過期
				,wRealOutstanding_CAP_N ,wRealOutstanding_MTH_N ,wRealOutstanding_MASTER_N 	,wRealOutstanding_CREDIT_N 	,wRealOutstanding_IOU_N 
				,wRealOutstanding_CIO_N ,wRealOutstanding_CH_N 	,wRealOutstanding_Y_N 	,wRealOutstanding_F_N 

				--連下線 已扣凍M 借貸 -- 已過期
				,wRealOutstanding_CAP_OD ,wRealOutstanding_MTH_OD 	,wRealOutstanding_MASTER_OD ,wRealOutstanding_CREDIT_OD ,wRealOutstanding_IOU_OD 
				,wRealOutstanding_CIO_OD ,wRealOutstanding_CH_OD 	,wRealOutstanding_Y_OD 	,wRealOutstanding_F_OD 

				----------------------------------------------------------------------

				--罰息
				,wIOUPenalty ,wIOUPenalty_Y ,wIOUPenalty_F 	,wTTLIOUPenalty ,wTTLIOUPenalty_Y ,wTTLIOUPenalty_F 
		
				,  wDnLvlAgentCodeIn
			)
								
		 	 exec spq.GetAgentSummaryCredit_UpLvl_V2 @pAgentCodeIn, 'Y', 'A'

		Select Top 1 
			-- 全線 (包括自己)
			@sIOUAmount_M_All = wTTLOutstanding_CAP + wTTLOutstanding_MTH + wTTLOutstanding_MASTER + wTTLOutstanding_CREDIT+
							wTTLOutstanding_IOU + wTTLOutstanding_CIO +
							wTTLOutstanding_CH +
							wTTLOutstanding_Y +
							wTTLOutstanding_F,
			-- 個人
			@sIOUAmount_M_P = wOutstanding_CAP + wOutstanding_MTH + wOutstanding_MASTER + wOutstanding_CREDIT+
							wOutstanding_IOU + wOutstanding_CIO +
							wOutstanding_CH +
							wOutstanding_Y +
							wOutstanding_F 
		 from #ResultCredit_UpLvl 

		 set @sIOUAmount_M_ALL =isnull(@sIOUAmount_M_ALL, 0) 
		 set @sIOUAmount_M_P=isnull(@sIOUAmount_M_P, 0)

		-- 信貸額概況V2 - By CurrCode
		------------------------------------------------------------------
		insert into #sCredit_UpLvl_ByCurrCode (wCurrCode, wIOUAmount_M_ALL, wIOUAmount_M_P)
			Select 
				iou.wCurrCode, 
				sum(isnull(wOutstanding,0)) as wIOUAmount_M_ALL,
				sum((case when lv.wAgentCodeIn = @pAgentCodeIn and wMType!='CH' then isnull(wOutstanding,0) else 0 end)) as wIOUAmount_M_P
			from 
				dbo.mAgentIOU iou 
			inner join 
				#tmpAgentLvl lv on lv.wAgentCodeIn=iou.wAgentCodeIn
			where 
				wOutstanding<>0
			group by 
				 wCurrCode
		
		------------------------------------------------------------------------------
		-- 本月已即出轉碼
		------------------------------------------------------------------------------
		 insert into #sSettleTranInstant (wAgentCodeIn , wCurrCode, wRolling, wRollingHKD)
			Select 
				rd.wAgentCodeIn, rd.wCurrCode, 
				sum(rd.wRolling * rd.wFxRateChip * -1),
				sum(rd.wRolling * rd.wFxRateChip * mcp.wFxRateMonth *  -1)
			from
				dbo.eSettleTranInstant inst with (nolock)
			inner join 
				#sAllRollTranDtl rd with (nolock) on rd.wSettleInstantTranNo =inst.wSettleTranNo and rd.wAgentCodeIn=inst.wAgentCodeIn
			inner join 
				dbo.mCompany mc on mc.wCompNo=rd.wCompNo
			inner join
				dbo.mCage cg ON cg.wCageCodeIn = rd.wCageCodeIn
			inner join 
				dbo.eRollTran rt with (nolock) on rt.wTranNo =rd.wTranNo 
			left join 
				#sCurrRate mcp ON rd.wCurrCode = mcp.wCurrCode
			where
				inst.wYearMth=@sYearMth
				and rd.wYear+rd.wMonth=@sYearMth
				and inst.wAgentCodeIn=@pAgentCodeIn
				and inst.wType ='NORMAL'				-- 正常即出交易, 而並非取消
				and isnull(rt.wShowType,'') IN ('', 'BX', 'E')
				and (@pLocation = '' OR @pLocation = mc.wLocation)
			group by
				rd.wAgentCodeIn, rd.wCurrCode
		
			-- 折算港幣總和(即出轉碼)
			Select 
				@sRollingAmount_Instant=sum(wRollingHKD)
			from
				#sSettleTranInstant 


		-------------------------------------------------------------------------------------------------------------------------
		SELECT @sHoldChipAmt = SUM(thca.wHoldChipAmt * ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) FROM  #tmpHoldChipAmt thca LEFT JOIN #sCurrRate mcp ON thca.wCurrCode = mcp.wCurrCode 


		INSERT INTO #RtnList (RowID,wCompNo, wCageCodeIn, wLocation, wCurrCode,wCurrCName,wAgentCodeIn,wIOUAmount,wIOUAmountHKD,wIOUExpireAmount,wIOUPenalty
						  ,wIAmount,wBAmount,wRollingAmount,wExpAmount,wExpAmountUO,wBFExpAmount,wBFDrinkAmount,wPoints,wHoldChipAmt
						  ,wIOUAmount_M_ALL, wIOUAmount_M_P)
		SELECT (select count(*) FROM #RtnList)
		,0 AS wCompNo
		,'' AS wCageCodeIn
		,NULL AS wLocation
		,'' AS wCurrCode
		,N'折算港幣總和' AS wCurrCName
		,@pAgentCodeIn AS wAgentCodeIn
		,SUM(wIOUAmountHKD) AS wIOUAmount
		,SUM(wIOUAmountHKD) AS wIOUAmountHKD
		,SUM(wIOUExpireAmount* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wIOUExpireAmount
		,(SELECT SUM(wIOUPenaltyHKD) FROM #tmpIOUPenalty) AS wIOUPenalty
		,SUM(ISNULL(wIAmount,0)* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wIAmount
		,SUM(wBAmount* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wBAmount
		,SUM(wRollingAmount* ISNULL(mcp.wFxRateMonth,mcp.wFxRateDefault)) AS wRollingAmount
		,SUM(wExpAmount* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wExpAmount
		,SUM(wExpAmountUO* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wExpAmountUO
		,SUM(wBFExpAmount* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wBFExpAmount
		,SUM(wBFDrinkAmount* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wBFDrinkAmount
		,SUM(wPoints* ISNULL(mcp.wFxRate,mcp.wFxRateDefault)) AS wPoints
		--,SUM(wHoldChipAmt * mcp.wFxRate) AS wHoldChipAmt
		,@sHoldChipAmt AS wHoldChipAmt
		,@sIOUAmount_M_ALL as wIOUAmount_M_ALL
		,@sIOUAmount_M_P as wIOUAmount_M_P		
		FROM #RtnList rl
		LEFT JOIN #sCurrRate mcp
			ON rl.wCurrCode = mcp.wCurrCode
		--LEFT JOIN #tmpIOUPenalty ip
		--	ON rl.wCurrCode = ip.wCurrCode

		--SELECT * FROM #RtnList
		--RETURN
	
		insert into #RtnList (wCurrCode, wCurrCName, wAgentCodeIn, wIOUAmount_M_ALL, wIOUAmount_M_P)
			Select 
				iou.wCurrCode, mcc.wCName, @pAgentCodeIn, 0, 0
			from 
				#sCredit_UpLvl_ByCurrCode iou 
			inner join 
				dbo.mCurrency mcc on mcc.wCurrCode=iou.wCurrCode
			where 
				not exists (Select wCurrCode from #RtnList where wCurrCode=iou.wCurrCode)

				
		-- Update M 大數
		update r set
			r.wIOUAmount_M_ALL=isnull(iou.wIOUAmount_M_ALL,0),
			r.wIOUAmount_M_P=isnull(iou.wIOUAmount_M_P,0)
		from 
			#RtnList r
		inner join 
			#sCredit_UpLvl_ByCurrCode iou on iou.wCurrCode =r.wCurrCode

		
		-------------------------------------------------------------------------------------------
		insert into #RtnList (wCurrCode, wCurrCName, wAgentCodeIn, wRollingAmount_Instant)
			Select 
				inst.wCurrCode, mcc.wCName, @pAgentCodeIn, 0
			from 
				#sSettleTranInstant inst 
			inner join 
				dbo.mCurrency mcc on mcc.wCurrCode=inst.wCurrCode
			where 
				not exists (Select wCurrCode from #RtnList where wCurrCode=inst.wCurrCode)

				
		---- Update 即出數
		--update r set
		--	r.wRollingAmount_Instant=isnull(inst.wRolling, 0)
		--from 
		--	#RtnList r
		--inner join 
		--	#sSettleTranInstant inst on inst.wCurrCode =r.wCurrCode
		--------------------------------------------------------------------------------------

		/***********************************Search Condition***********************************/
		SELECT * INTO #sCon FROM test.fnGetSearchCondition(@pConditionXML) AS fgsc;
		--SELECT * FROM #sCon;

	   DECLARE
		  @cCurrCode			   VARCHAR(3),
		  @cCurrCName		   NVARCHAR(10),
		  @cAgentCodeIn		   VARCHAR(14),
		  @cIOUAmount		   NUMERIC(18, 4),
		  @cIOUExpireAmount	   NUMERIC(18, 4),
		  @cIOUPenalty		   NUMERIC(18, 4),
		  @cIAmount			   NUMERIC(18, 4),
		  @cBAmount			   NUMERIC(18, 4),
		  @cRollingAmount		   NUMERIC(22, 4),
		  @cExpAmount		   NUMERIC(18, 4),
		  @cExpAmountUO		   NUMERIC(18, 4),
		  @cBFExpAmount		   NUMERIC(18, 4),
		  @cBFDrinkAmount		   NUMERIC(18, 4),
		  @cDrinkShareAmount	   NUMERIC(18, 4),
		  @cDrinkNonShareAmount   NUMERIC(18, 4),
		  @cPoints			   NUMERIC(18, 4),
		  @cCommAmount		   NUMERIC(18, 4),
		  @cHoldChipAmt		   NUMERIC(18, 4),
		  @cIOUAmount_M_ALL	   NUMERIC(18, 4),
		  @cIOUAmount_M_P		   NUMERIC(18, 4),
		  @cRollingAmount_Instant NUMERIC(18, 4);

	   DECLARE
		  @cCurrCodeCon			  VARCHAR(20),
		  @cCurrCNameCon			  VARCHAR(20),
		  @cAgentCodeInCon		  VARCHAR(20),
		  @cIOUAmountCon			  VARCHAR(20),
		  @cIOUExpireAmountCon	  VARCHAR(20),
		  @cIOUPenaltyCon		  VARCHAR(20),
		  @cIAmountCon			  VARCHAR(20),
		  @cBAmountCon			  VARCHAR(20),
		  @cRollingAmountCon		  VARCHAR(20),
		  @cExpAmountCon			  VARCHAR(20),
		  @cExpAmountUOCon		  VARCHAR(20),
		  @cBFExpAmountCon		  VARCHAR(20),
		  @cBFDrinkAmountCon		  VARCHAR(20),
		  @cDrinkShareAmountCon	  VARCHAR(20),
		  @cDrinkNonShareAmountCon	  VARCHAR(20),
		  @cPointsCon			  NUMERIC(18, 4),
		  @cCommAmountCon		  VARCHAR(20),
		  @cHoldChipAmtCon		  VARCHAR(20),
		  @cIOUAmount_M_ALLCon	  VARCHAR(20),
		  @cIOUAmount_M_PCon		  VARCHAR(20),
		  @cRollingAmount_InstantCon VARCHAR(20);

		SELECT @cCurrCode = CAST(sc.wValue AS VARCHAR(3)), @cCurrCodeCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCurrCode';
		SELECT @cCurrCName = CAST(sc.wValue AS NVARCHAR(10)), @cCurrCNameCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wCurrCName';
		SELECT @cAgentCodeIn = CAST(sc.wValue AS VARCHAR(14)), @cAgentCodeInCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'UC_AGENT';
		SELECT @cIOUAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cIOUAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIOUAmount';
		SELECT @cIOUExpireAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cIOUExpireAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIOUExpireAmount';
		SELECT @cIOUPenalty = CAST(sc.wValue AS NUMERIC(18, 4)), @cIOUPenaltyCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIOUPenalty';
		SELECT @cIAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cIAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIAmount';
		SELECT @cBAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cBAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wBAmount';
		SELECT @cRollingAmount = CAST(sc.wValue AS NUMERIC(22, 4)), @cRollingAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRollingAmount';
		SELECT @cExpAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cExpAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wExpAmount';
		SELECT @cExpAmountUO = CAST(sc.wValue AS NUMERIC(18, 4)), @cExpAmountUOCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wExpAmountUO';
		SELECT @cBFExpAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cBFExpAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wBFExpAmount';
		SELECT @cBFDrinkAmount = CAST(sc.wValue AS NUMERIC(18, 4)), @cBFDrinkAmountCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wBFDrinkAmount';
		SELECT @cPoints = CAST(sc.wValue AS NUMERIC(18, 4)), @cPointsCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'Points';
		SELECT @cHoldChipAmt = CAST(sc.wValue AS NUMERIC(18, 4)), @cHoldChipAmtCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wHoldChipAmt';
		SELECT @cIOUAmount_M_ALL = CAST(sc.wValue AS NUMERIC(18, 4)), @cIOUAmount_M_ALLCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIOUAmount_M_ALL';
		SELECT @cIOUAmount_M_P = CAST(sc.wValue AS NUMERIC(18, 4)), @cIOUAmount_M_PCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wIOUAmount_M_P';
		SELECT @cRollingAmount_Instant = CAST(sc.wValue AS NUMERIC(18, 4)), @cRollingAmount_InstantCon = sc.wCondition FROM #sCon AS sc WHERE sc.wFieldName = 'wRollingAmount_Instant';

		-----------------------------------------------------------------------------------------------------------------------------------

		-- Return
		;with cteTran as (
			SELECT ROW_NUMBER() OVER (
					ORDER BY rt.wCurrCode
					) AS RowID
				,rt.wCurrCode
				,rt.wCurrCName AS wCurrCName
				,@pAgentCodeIn AS wAgentCodeIn
				,SUM(wIOUAmount) AS wIOUAmount
				,SUM(wIOUExpireAmount) AS wIOUExpireAmount
				,SUM(wIOUPenalty) AS wIOUPenalty
				,SUM(wIAmount) AS wIAmount
				,SUM(wBAmount) AS wBAmount
				,SUM(wRollingAmount) AS wRollingAmount
				,SUM(wExpAmount) AS wExpAmount
				,SUM(wExpAmountUO) AS wExpAmountUO
				,SUM(wBFExpAmount) AS wBFExpAmount
				,SUM(wBFDrinkAmount) AS wBFDrinkAmount
				,NULL AS Points
				,SUM(wHoldChipAmt) AS wHoldChipAmt
				,SUM(wIOUAmount_M_ALL) as wIOUAmount_M_ALL
				,SUM(wIOUAmount_M_P) as wIOUAmount_M_P
				,SUM(wRollingAmount_Instant) as wRollingAmount_Instant
				--,Convert(NVARCHAR(30), '') AS wEntryStatus
				--,Convert(NVARCHAR(100), '') AS wIntroducer
				--,wLstEntryDate = NULL
				--,wMthEntryCount = 0
				--,wLst30DayEntryCount = 0
			FROM #RtnList rt
			--LEFT JOIN #tmpIOUPenalty ip
			--	ON rt.wCurrCode = ip.wCurrCode
			GROUP BY
				rt.wCurrCode, wCurrCName
				--SELECT * FROM @sRtnLst
		)
		Select 
			RowID
			,e.wCurrCode 
			,wCurrCName
			,e.wAgentCodeIn
			,wIOUAmount
			,wIOUExpireAmount
			,wIOUPenalty
			,wIAmount
			,wBAmount
			,wRollingAmount
			,wExpAmount
			,wExpAmountUO
			,wBFExpAmount
			,wBFDrinkAmount
			,Points
			,CASE WHEN e.wCurrCode = '' THEN ISNULL(e.wHoldChipAmt,0) ELSE ISNULL(thca.wHoldChipAmt,0) END AS wHoldChipAmt
			,(case when e.wCurrCode='' then e.wIOUAmount_M_ALL else isnull(iou.wIOUAmount_M_ALL,0) end) as wIOUAmount_M_ALL
			,(case when e.wCurrCode='' then e.wIOUAmount_M_P else isnull(iou.wIOUAmount_M_P,0) end) as wIOUAmount_M_P
			,(case when e.wCurrCode='' then isnull(@sRollingAmount_Instant,0) else isnull(inst.wRolling, 0) end) as wRollingAmount_Instant
		from 
			cteTran e
		left join 
			#sCredit_UpLvl_ByCurrCode iou on iou.wCurrCode =e.wCurrCode
		left join 
			#sSettleTranInstant inst on inst.wCurrCode =e.wCurrCode
		LEFT JOIN 
			#tmpHoldChipAmt thca ON e.wCurrCode = thca.wCurrCode
	     WHERE (ISNULL(@cCurrCode, '') = '' OR ((e.wCurrCode = @cCurrCode AND @cCurrCodeCon = 'EQUAL') OR (e.wCurrCode LIKE '%' + @cCurrCode + '%' AND @cCurrCodeCon = 'LIKE')))
		AND (ISNULL(@cCurrCName, '') = '' OR ((e.wCurrCName = @cCurrCName AND @cCurrCNameCon = 'EQUAL') OR (e.wCurrCName LIKE '%' + @cCurrCName + '%' AND @cCurrCNameCon = 'LIKE')))
		AND (ISNULL(@cAgentCodeIn, '') = '' OR ((e.wAgentCodeIn = @cAgentCodeIn AND @cAgentCodeInCon = 'EQUAL') OR (e.wAgentCodeIn LIKE '%' + @cAgentCodeIn + '%' AND @cAgentCodeInCon = 'LIKE')))
		AND (ISNULL(@cIOUAmount, 0) = 0 OR ((e.wIOUAmount = @cIOUAmount AND @cIOUAmountCon = 'EQUAL') OR (e.wIOUAmount > @cIOUAmount AND @cIOUAmountCon = 'MORETHAN') OR (e.wIOUAmount < @cIOUAmount AND @cIOUAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cIOUExpireAmount, 0) = 0 OR ((e.wIOUExpireAmount = @cIOUExpireAmount AND @cIOUExpireAmountCon = 'EQUAL') OR (e.wIOUExpireAmount > @cIOUExpireAmount AND @cIOUExpireAmountCon = 'MORETHAN') OR (e.wIOUExpireAmount < @cIOUExpireAmount AND @cIOUExpireAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cIOUPenalty, 0) = 0 OR ((e.wIOUPenalty = @cIOUPenalty AND @cIOUPenaltyCon = 'EQUAL') OR (e.wIOUPenalty > @cIOUPenalty AND @cIOUPenaltyCon = 'MORETHAN') OR (e.wIOUPenalty < @cIOUPenalty AND @cIOUPenaltyCon = 'LESSTHAN')))
		AND (ISNULL(@cIAmount, 0) = 0 OR ((e.wIAmount = @cIAmount AND @cIAmountCon = 'EQUAL') OR (e.wIAmount > @cIAmount AND @cIAmountCon = 'MORETHAN') OR (e.wIAmount < @cIAmount AND @cIAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cBAmount, 0) = 0 OR ((e.wBAmount = @cBAmount AND @cBAmountCon = 'EQUAL') OR (e.wBAmount > @cBAmount AND @cBAmountCon = 'MORETHAN') OR (e.wBAmount < @cBAmount AND @cBAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cRollingAmount, 0) = 0 OR ((e.wRollingAmount = @cRollingAmount AND @cRollingAmountCon = 'EQUAL') OR (e.wRollingAmount > @cRollingAmount AND @cRollingAmountCon = 'MORETHAN') OR (e.wRollingAmount < @cRollingAmount AND @cRollingAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cExpAmount, 0) = 0 OR ((e.wExpAmount = @cExpAmount AND @cExpAmountCon = 'EQUAL') OR (e.wExpAmount > @cExpAmount AND @cExpAmountCon = 'MORETHAN') OR (e.wExpAmount < @cExpAmount AND @cExpAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cExpAmountUO, 0) = 0 OR ((e.wExpAmountUO = @cExpAmountUO AND @cExpAmountUOCon = 'EQUAL') OR (e.wExpAmountUO > @cExpAmountUO AND @cExpAmountUOCon = 'MORETHAN') OR (e.wExpAmountUO < @cExpAmountUO AND @cExpAmountUOCon = 'LESSTHAN')))
		AND (ISNULL(@cBFExpAmount, 0) = 0 OR ((e.wBFExpAmount = @cBFExpAmount AND @cBFExpAmountCon = 'EQUAL') OR (e.wBFExpAmount > @cBFExpAmount AND @cBFExpAmountCon = 'MORETHAN') OR (e.wBFExpAmount < @cBFExpAmount AND @cBFExpAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cBFDrinkAmount, 0) = 0 OR ((e.wBFDrinkAmount = @cBFDrinkAmount AND @cBFDrinkAmountCon = 'EQUAL') OR (e.wBFDrinkAmount > @cBFDrinkAmount AND @cBFDrinkAmountCon = 'MORETHAN') OR (e.wBFDrinkAmount < @cBFDrinkAmount AND @cBFDrinkAmountCon = 'LESSTHAN')))
		AND (ISNULL(@cPoints, 0) = 0 OR ((e.Points = @cPoints AND @cPointsCon = 'EQUAL') OR (e.Points > @cPoints AND @cPointsCon = 'MORETHAN') OR (e.Points < @cPoints AND @cPointsCon = 'LESSTHAN')))
		AND (ISNULL(@cHoldChipAmt, 0) = 0 OR ((CASE WHEN e.wCurrCode = '' THEN ISNULL(e.wHoldChipAmt,0) ELSE ISNULL(thca.wHoldChipAmt,0) END = @cHoldChipAmt AND @cHoldChipAmtCon = 'EQUAL') OR (CASE WHEN e.wCurrCode = '' THEN ISNULL(e.wHoldChipAmt,0) ELSE ISNULL(thca.wHoldChipAmt,0) END > @cHoldChipAmt AND @cHoldChipAmtCon = 'MORETHAN') OR (CASE WHEN e.wCurrCode = '' THEN ISNULL(e.wHoldChipAmt,0) ELSE ISNULL(thca.wHoldChipAmt,0) END < @cHoldChipAmt AND @cHoldChipAmtCon = 'LESSTHAN')))
		AND (ISNULL(@cIOUAmount_M_ALL, 0) = 0 OR (((case when e.wCurrCode='' then e.wIOUAmount_M_ALL else isnull(iou.wIOUAmount_M_ALL,0) end) = @cIOUAmount_M_ALL AND @cIOUAmount_M_ALLCon = 'EQUAL') OR ((case when e.wCurrCode='' then e.wIOUAmount_M_ALL else isnull(iou.wIOUAmount_M_ALL,0) end) > @cIOUAmount_M_ALL AND @cIOUAmount_M_ALLCon = 'MORETHAN') OR ((case when e.wCurrCode='' then e.wIOUAmount_M_ALL else isnull(iou.wIOUAmount_M_ALL,0) end) < @cIOUAmount_M_ALL AND @cIOUAmount_M_ALLCon = 'LESSTHAN')))
		AND (ISNULL(@cIOUAmount_M_P, 0) = 0 OR (((case when e.wCurrCode='' then e.wIOUAmount_M_P else isnull(iou.wIOUAmount_M_P,0) end) = @cIOUAmount_M_P AND @cIOUAmount_M_PCon = 'EQUAL') OR ((case when e.wCurrCode='' then e.wIOUAmount_M_P else isnull(iou.wIOUAmount_M_P,0) end) > @cIOUAmount_M_P AND @cIOUAmount_M_PCon = 'MORETHAN') OR ((case when e.wCurrCode='' then e.wIOUAmount_M_P else isnull(iou.wIOUAmount_M_P,0) end) < @cIOUAmount_M_P AND @cIOUAmount_M_PCon = 'LESSTHAN')))
		AND (ISNULL(@cRollingAmount_Instant, 0) = 0 OR (((case when e.wCurrCode='' then isnull(@sRollingAmount_Instant,0) else isnull(inst.wRolling, 0) end) = @cRollingAmount_Instant AND @cRollingAmount_InstantCon = 'EQUAL') OR ((case when e.wCurrCode='' then isnull(@sRollingAmount_Instant,0) else isnull(inst.wRolling, 0) end) > @cRollingAmount_Instant AND @cRollingAmount_InstantCon = 'MORETHAN') OR ((case when e.wCurrCode='' then isnull(@sRollingAmount_Instant,0) else isnull(inst.wRolling, 0) end) < @cRollingAmount_Instant AND @cRollingAmount_InstantCon = 'LESSTHAN')))


	--END

	IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
		DROP TABLE #tmpIOUPenalty

	IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
		DROP TABLE #RtnList

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
		DROP TABLE #sCurrRate

	IF OBJECT_ID('tempdb..#CommList') IS NOT NULL
		DROP TABLE #CommList

	IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
		DROP TABLE #sTmpLevelList

	IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
		DROP TABLE #tmpHoldChipAmt

	IF OBJECT_ID('tempdb..#ResultCredit_UpLvl') IS NOT NULL
		DROP TABLE #ResultCredit_UpLvl
	
	IF object_id('tempdb..#tmpAgentLvl') IS NOT NULL
		DROP TABLE #tmpAgentLvl
	
	IF object_id('tempdb..#sCredit_UpLvl_ByCurrCode') IS NOT NULL
		DROP TABLE #sCredit_UpLvl_ByCurrCode

	IF object_id('tempdb..#sSettleTranInstant') IS NOT NULL
		DROP TABLE #sSettleTranInstant

	IF object_id('tempdb..#sCon') IS NOT NULL
		DROP TABLE #sCon
	
END

SET ANSI_NULLS ON


GO
