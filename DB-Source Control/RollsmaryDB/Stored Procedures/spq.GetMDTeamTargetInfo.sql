SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDTeamTargetInfo](
	/*
		版面: 其他-->市場部代理管理-->目標

		exec [spq].[GetMDTeamTargetInfo]  10, 10000000010003,'201510'
	*/
	@pMainCompNo	INT,
	@pMainCageCodeIn varchar(14),
	@pYearMth		VARCHAR(6),
	@pDeptRid		BIGINT,
	@pTeamRid		BIGINT,
	@pIsCurMth		CHAR(1),
	@pLineGrp       NVARCHAR(10) --2017-05-17 R#30577 加上wLineGrp處理
	)
AS
BEGIN
	SET NOCOUNT ON;

	--DECLARE @sUseArch VARCHAR(1)
	
	-- For Dbml
	/*
	DECLARE @sRtn TABLE (
		wRecordType VARCHAR(10),
		wCurMthCashRolling DECIMAL(18, 4),
		wCurMthMarkerRolling DECIMAL(18, 4),
		wCurMthCNYRolling DECIMAL(18, 4),
		wCurMthOperateRolling DECIMAL(18, 4),
		wCurMthTotalRolling_Credit DECIMAL(18, 4),
		wPrevMthCashRolling DECIMAL(18, 4),
		wPrevMthTotalRolling DECIMAL(18, 4),
		wCurMthWinLoss DECIMAL(18, 4),
		wCurMthTotalRolling_Cash DECIMAL(18, 4),
		wPrevMthWinLoss DECIMAL(18, 4),
		wPrevMthTotalRolling_Cash DECIMAL(18, 4),
		wCurYearWinLoss DECIMAL(18, 4),
		wCurYearTotalRolling_Cash DECIMAL(18, 4),
		wPrevYearWinLoss DECIMAL(18, 4),
		wPrevYearTotalRolling_Cash DECIMAL(18, 4),
		wBeforeLastYearWinLoss DECIMAL(18, 4),
		wBeforeLastYearTotalRolling_Cash DECIMAL(18, 4)
		)

	SELECT * FROM @sRtn
	RETURN;
	--*/

	------------------------------------------------------------
	DECLARE @sPrevYearMth		VARCHAR(6)
	DECLARE @sCurYear			VARCHAR(4)
	DECLARE @sPrevYear			VARCHAR(4)
	DECLARE @sBeforeLastYear	VARCHAR(4)
	DECLARE @sLastDate			DATE

	SET @sPrevYearMth = ( CONVERT(NVARCHAR(6), DATEADD(MONTH, -1, convert(DATETIME, @pYearMth + '01')), 112) )
	SET @sCurYear = ( CONVERT(NVARCHAR(4), convert(DATETIME, @pYearMth + '01'), 112) )
	SET @sPrevYear = ( CONVERT(NVARCHAR(4), DATEADD(YEAR, -1, convert(DATETIME, @pYearMth + '01')), 112) )
	SET @sBeforeLastYear = ( CONVERT(NVARCHAR(4), DATEADD(YEAR, -2, convert(DATETIME, @pYearMth + '01')), 112) )
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheIOUTran VARCHAR(1);		

	SET @sTable = 'eIOUTran';
	SET @sDateTime = CONCAT(@sBeforeLastYear, '0101');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheIOUTran OUTPUT;	

	IF (@pIsCurMth = 'N')
	BEGIN
		SELECT TOP 1 @sLastDate = msp.wEndDate
		FROM dbo.mSettlePeriod msp
		WHERE msp.wCompNo = @pMainCompNo
			AND msp.wCageCodeIn = @pMainCageCodeIn
			AND msp.wYear + msp.wMonth = @pYearMth

		SELECT @sLastDate = MAX(mac.wDate)
		FROM dbo.mAgentCredit mac
		WHERE mac.wDate <= @sLastDate
			AND mac.wType = 'DATE'

	END
	------------------------------------------------------------
	DECLARE 
		@sTargetCurMthCashRolling DECIMAL(18, 4),
		@sTargetCurMthMarkerRolling DECIMAL(18, 4),
		@sTargetCurMthCNYRolling DECIMAL(18, 4),
		@sTargetCurMthOperateRolling DECIMAL(18, 4),
		@sTargetCurMthTotalRolling_Credit DECIMAL(18, 4),
		@sTargetPrevMthCashRolling DECIMAL(18, 4),
		@sTargetPrevMthTotalRolling DECIMAL(18, 4),
		@sTargetCurMthWinLoss DECIMAL(18, 4),
		@sTargetCurMthTotalRolling_Cash DECIMAL(18, 4),
		@sTargetPrevMthWinLoss DECIMAL(18, 4),
		@sTargetPrevMthTotalRolling_Cash DECIMAL(18, 4),
		@sTargetCurYearWinLoss DECIMAL(18, 4),
		@sTargetCurYearTotalRolling_Cash DECIMAL(18, 4),
		@sTargetPrevYearWinLoss DECIMAL(18, 4),
		@sTargetPrevYearTotalRolling_Cash DECIMAL(18, 4),
		@sTargetBeforeLastYearWinLoss DECIMAL(18, 4),
		@sTargetBeforeLastYearTotalRolling_Cash DECIMAL(18, 4)

	------------------------------------------------------------
	CREATE TABLE #sRtn (
		wYearMth VARCHAR(6),
		wRecordType VARCHAR(10),
		wCurMthCashRolling DECIMAL(18, 4),
		wCurMthMarkerRolling DECIMAL(18, 4),
		wCurMthCNYRolling DECIMAL(18, 4),
		wCurMthOperateRolling DECIMAL(18, 4),
		wCurMthTotalRolling_Credit DECIMAL(18, 4),
		wPrevMthCashRolling DECIMAL(18, 4),
		wPrevMthTotalRolling DECIMAL(18, 4),

		wCurMthWinLoss DECIMAL(18, 4),
		wCurMthTotalRolling_Cash DECIMAL(18, 4),
		wPrevMthWinLoss DECIMAL(18, 4),
		wPrevMthTotalRolling_Cash DECIMAL(18, 4),
		wCurYearWinLoss DECIMAL(18, 4),
		wCurYearTotalRolling_Cash DECIMAL(18, 4),
		wPrevYearWinLoss DECIMAL(18, 4),
		wPrevYearTotalRolling_Cash DECIMAL(18, 4),
		wBeforeLastYearWinLoss DECIMAL(18, 4),
		wBeforeLastYearTotalRolling_Cash DECIMAL(18, 4)
	)

	--Get Currency Rate-----------------------------------------
	CREATE TABLE #tmpCurrRate (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
		)

	INSERT INTO #tmpCurrRate (
		wCurrCode,
		wCName,
		wEName,
		wFxRate,
		wFxRateDivide,
		wFxRate_Mth,
		wFxRateDivide_Mth,
		wToCurrCode,
		wCurrCodeAvailable
		)
	SELECT wCurrCode,
		wCName,
		wEName,
		wFxRate,
		wFxRateDivide,
		wFxRate_Mth,
		wFxRateDivide_Mth,
		wToCurrCode,
		wCurrCodeAvailable
	FROM dbo.fnGetCurrList_All('', 'HKD', '', '')

	------------------------------------------------------------
	CREATE TABLE #sRespAgentList_CreditAcc (
		wAgentCodeIn VARCHAR(14)
	)

	INSERT INTO #sRespAgentList_CreditAcc ( wAgentCodeIn )
	SELECT maf.wAgentCodeIn
	FROM dbo.mAgentFollow maf
	LEFT JOIN dbo.mAgentCredit mac
		ON mac.wAgentCodeIn = maf.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = maf.wAgentCodeIn
	WHERE maf.wDeptRid = @pDeptRid
		AND maf.wTeamRid = @pTeamRid
		AND ((maf.wYearMth = '' AND @pIsCurMth = 'Y') OR (maf.wYearMth = @pYearMth AND @pIsCurMth = 'N'))
		AND ((mac.wType = 'LIVE' AND @pIsCurMth = 'Y') OR (mac.wDate = @sLastDate AND @pIsCurMth = 'N'))
		AND (ISNULL(mac.wCapitalAmt, 0) + ISNULL(mac.wMthInterestAmt, 0) + ISNULL(mac.wCreditAmt, 0) + ISNULL(mac.wCreditCapitalAmt, 0) + ISNULL(mac.wMasterCasinoCreditAmt, 0)) > 0
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-17 R#30577 加上wLineGrp處理

	------------------------------------------------------------
	CREATE TABLE #sRespAgentList_CashAcc (
		wAgentCodeIn VARCHAR(14)
	)

	INSERT INTO #sRespAgentList_CashAcc ( wAgentCodeIn )
	SELECT maf.wAgentCodeIn
	FROM dbo.mAgentFollow maf
	LEFT JOIN dbo.mAgentCredit mac
		ON mac.wAgentCodeIn = maf.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma
		ON ma.wAgentCodeIn = maf.wAgentCodeIn
	WHERE maf.wDeptRid = @pDeptRid
		AND maf.wTeamRid = @pTeamRid
		AND ((maf.wYearMth = '' AND @pIsCurMth = 'Y') OR (maf.wYearMth = @pYearMth AND @pIsCurMth = 'N'))
		AND ((mac.wType = 'LIVE' AND @pIsCurMth = 'Y') OR (mac.wDate = @sLastDate AND @pIsCurMth = 'N'))
		AND (ISNULL(mac.wCapitalAmt, 0) + ISNULL(mac.wMthInterestAmt, 0) + ISNULL(mac.wCreditAmt, 0) + ISNULL(mac.wCreditCapitalAmt, 0) + ISNULL(mac.wMasterCasinoCreditAmt, 0)) = 0
		AND (@pLineGrp = '' OR @pLineGrp IN (ma.wLineGrp,ma.wViewGrp)) --2017-05-17 R#30577 加上wLineGrp處理

	------------------------------------------------------------
	;WITH cteAllTeamTarget AS (
		SELECT RowID, wDeptRid, wTeamRid, wType, wYearMth, wTarget, wStatus FROM dbo.eTeamTarget AS ett WITH (nolock)
		UNION ALL
		SELECT RowID, wDeptRid, wTeamRid, wType, wYearMth, wTarget, wStatus FROM arch.vwTeamTarget AS vtt WITH (nolock)
	)
	SELECT
		@sTargetCurMthCashRolling = SUM(CASE WHEN (ett.wType = 'CASH_ROLLING' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetCurMthMarkerRolling = SUM(CASE WHEN (ett.wType = 'IOU_ROLLING' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetCurMthCNYRolling = SUM(CASE WHEN (ett.wType = 'CNY_ROLLING' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetCurMthOperateRolling = SUM(CASE WHEN (ett.wType = 'OPERATE_ROLLING' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetCurMthTotalRolling_Credit = SUM(CASE WHEN (ett.wType = 'CREDIT_TOTAL_ROLLING' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),

		@sTargetPrevMthCashRolling = SUM(CASE WHEN (ett.wType = 'CASH_ROLLING' AND ett.wYearMth = @sPrevYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetPrevMthTotalRolling = SUM(CASE WHEN (ett.wType = 'CREDIT_TOTAL_ROLLING' AND ett.wYearMth = @sPrevYearMth) THEN ett.wTarget ELSE 0 END),

		@sTargetCurMthWinLoss = SUM(CASE WHEN (ett.wType = 'WIN_LOSS' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetCurMthTotalRolling_Cash = SUM(CASE WHEN (ett.wType = 'CASH_TOTAL_ROLLING' AND ett.wYearMth = @pYearMth) THEN ett.wTarget ELSE 0 END),

		@sTargetPrevMthWinLoss = SUM(CASE WHEN (ett.wType = 'WIN_LOSS' AND ett.wYearMth = @sPrevYearMth) THEN ett.wTarget ELSE 0 END),
		@sTargetPrevMthTotalRolling_Cash = SUM(CASE WHEN (ett.wType = 'CASH_TOTAL_ROLLING' AND ett.wYearMth = @sPrevYearMth) THEN ett.wTarget ELSE 0 END),

		@sTargetCurYearWinLoss = SUM(CASE WHEN (ett.wType = 'WIN_LOSS') AND LEFT(ett.wYearMth, 4) = @sCurYear THEN ett.wTarget ELSE 0 END),
		@sTargetCurYearTotalRolling_Cash = SUM(CASE WHEN (ett.wType = 'CASH_TOTAL_ROLLING') AND LEFT(ett.wYearMth, 4) = @sCurYear THEN ett.wTarget ELSE 0 END),

		@sTargetPrevYearWinLoss = SUM(CASE WHEN (ett.wType = 'WIN_LOSS') AND LEFT(ett.wYearMth, 4) = @sPrevYear THEN ett.wTarget ELSE 0 END),
		@sTargetPrevYearTotalRolling_Cash = SUM(CASE WHEN (ett.wType = 'CASH_TOTAL_ROLLING') AND LEFT(ett.wYearMth, 4) = @sPrevYear THEN ett.wTarget ELSE 0 END),

		@sTargetBeforeLastYearWinLoss = SUM(CASE WHEN (ett.wType = 'WIN_LOSS') AND LEFT(ett.wYearMth, 4) = @sBeforeLastYear THEN ett.wTarget ELSE 0 END),
		@sTargetBeforeLastYearTotalRolling_Cash = SUM(CASE WHEN (ett.wType = 'CASH_TOTAL_ROLLING') AND LEFT(ett.wYearMth, 4) = @sBeforeLastYear THEN ett.wTarget ELSE 0 END)
		
	FROM cteAllTeamTarget ett
	WHERE ett.wStatus = 'A'
		AND ett.wDeptRid = @pDeptRid
		AND ett.wTeamRid = @pTeamRid
	GROUP BY ett.wDeptRid,
		ett.wTeamRid

	INSERT INTO #sRtn
		    ( wYearMth ,
		        wRecordType ,
		        wCurMthCashRolling ,
		        wCurMthMarkerRolling ,
		        wCurMthCNYRolling ,
		        wCurMthOperateRolling ,
		        wCurMthTotalRolling_Credit ,
		        wPrevMthCashRolling ,
		        wPrevMthTotalRolling ,
		        wCurMthWinLoss ,
		        wCurMthTotalRolling_Cash ,
		        wPrevMthWinLoss ,
		        wPrevMthTotalRolling_Cash ,
		        wCurYearWinLoss ,
		        wCurYearTotalRolling_Cash ,
		        wPrevYearWinLoss ,
		        wPrevYearTotalRolling_Cash ,
		        wBeforeLastYearWinLoss ,
		        wBeforeLastYearTotalRolling_Cash
		    )
	VALUES  ( @pYearMth , -- wYearMth - varchar(6)
		        'TARGET' , -- wRecordType - varchar(10)
		        @sTargetCurMthCashRolling ,
		        @sTargetCurMthMarkerRolling ,
		        @sTargetCurMthCNYRolling ,
		        @sTargetCurMthOperateRolling ,
		        @sTargetCurMthTotalRolling_Credit ,
		        @sTargetPrevMthCashRolling ,
		        @sTargetPrevMthTotalRolling ,
		        @sTargetCurMthWinLoss ,
		        @sTargetCurMthTotalRolling_Cash ,
		        @sTargetPrevMthWinLoss ,
		        @sTargetPrevMthTotalRolling_Cash ,
		        @sTargetCurYearWinLoss ,
		        @sTargetCurYearTotalRolling_Cash ,
		        @sTargetPrevYearWinLoss ,
		        @sTargetPrevYearTotalRolling_Cash ,
		        @sTargetBeforeLastYearWinLoss ,
		        @sTargetBeforeLastYearTotalRolling_Cash
		    )
		
	------------------------------------------------------------
	
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sBeforeLastYear, '0101'))

	;WITH cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wCurrCode, wCustWinLoss, wPeriodCodeIn from arch.vwRollTran WITH (nolock) WHERE @sUseArcheIOUTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wCustWinLoss, wPeriodCodeIn from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl 
	AS (
		Select RowID, wAgentCodeIn, wCurrCode, wYear, wMonth, wRolling, wFxRate, wFxRateChip, wSetType 
		from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheIOUTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wCurrCode, wYear, wMonth, wRolling, wFxRate, wFxRateChip, wSetType 
		from dbo.eRollTranDtl WITH (nolock)
	),
	cteAllOperateTranDtl AS (
	   SELECT eotd.wRolling, eotd.wMutiplyPercentage, eotd.wCustFxRate, eotd.wCustFxRateDiv, eotd.wAgentCodeIn, eotd.wPeriodCodeIn, eotd.wCustCurrCode, eotd.wStatusOperate FROM dbo.eOperateTranDtl AS eotd
	--    UNION ALL
	--    SELECT votd.wRolling, votd.wMutiplyPercentage, votd.wCustFxRate, votd.wCustFxRateDiv, votd.wAgentCodeIn, votd.wPeriodCodeIn, votd.wCustCurrCode, votd.wStatusOperate FROM arch.vwOperateTranDtl AS votd
	), 
	cteAllRollTranDtlRatio AS (
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM dbo.eRollTranDtlRatio AS ertdr
		UNION ALL
		SELECT wRollTypeCode, wReferRID, wRollRatio FROM arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheIOUTran = 'Y'
	),
	cteRollingInfo
	AS (
		--Get Rolling (Cash, IOU, CNY)
		SELECT 'RECORD' AS wType,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @sPrevYearMth AND (ertdr.wRollTypeCode = 'C') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wPrevCashRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @sPrevYearMth AND (ertdr.wRollTypeCode IN ('I', 'CI')) THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wPrevMarkerRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @sPrevYearMth AND (ertd.wCurrCode = 'CNY') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wPrevCNYRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @pYearMth AND (ertdr.wRollTypeCode = 'C') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wCurCashRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @pYearMth AND (ertdr.wRollTypeCode IN ('I', 'CI')) THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wCurMarkerRolling,
			SUM(CASE WHEN (ertd.wYear + ertd.wMonth) = @pYearMth AND (ertd.wCurrCode = 'CNY') THEN (ISNULL(ertdr.wRollRatio, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0)) ELSE 0 END) AS wCurCNYRolling
		FROM #sRespAgentList_CreditAcc sral
		LEFT JOIN cteAllRollTranDtl ertd
			ON ertd.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN cteAllRollTranDtlRatio ertdr
			ON ertdr.wReferRID = ertd.RowID
		WHERE (ertd.wYear + ertd.wMonth) IN (@pYearMth, @sPrevYearMth)
	),
	cteOperateRollingInfo
	AS (
		--Get Rolling (Operate)
		SELECT 'RECORD' AS wType,
			SUM(CASE WHEN (msp.wYear + msp.wMonth) = @sPrevYearMth THEN ISNULL(eotd.wRolling, 0) * (ISNULL(eotd.wMutiplyPercentage, 0) / 100) * ISNULL(curr.wFxRate_Mth, (ISNULL(eotd.wCustFxRate, 0) / ISNULL(eotd.wCustFxRateDiv, 0))) ELSE 0 END) AS wPrevOperateRolling,
			SUM(CASE WHEN (msp.wYear + msp.wMonth) = @pYearMth THEN ISNULL(eotd.wRolling, 0) * (ISNULL(eotd.wMutiplyPercentage, 0) / 100) * ISNULL(curr.wFxRate_Mth, (ISNULL(eotd.wCustFxRate, 0) / ISNULL(eotd.wCustFxRateDiv, 0))) ELSE 0 END) AS wCurOperateRolling
		FROM #sRespAgentList_CreditAcc sral
		LEFT JOIN cteAllOperateTranDtl eotd
			ON eotd.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = eotd.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate curr
			ON eotd.wCustCurrCode = curr.wCurrCode
		WHERE eotd.wStatusOperate NOT IN ('4', '9')
			AND eotd.wAgentCodeIn <> ''
			AND eotd.wRolling <> 0
			AND (msp.wYear + msp.wMonth) IN (@pYearMth, @sPrevYearMth)
		GROUP BY sral.wAgentCodeIn
		),
	cteYearRollingList AS (
		--Get 3 Year Rolling amount
		SELECT 'RECORD' AS wType,
			SUM(CASE WHEN (msp.wYear = @sCurYear) THEN ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + (ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) * -1) + (ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0) * -1)  ELSE 0 END) AS wCurYearRolling,
			SUM(CASE WHEN (msp.wYear = @sPrevYear) THEN ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + (ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) * -1) + (ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0) * -1)  ELSE 0 END) AS wPrevYearRolling,
			SUM(CASE WHEN (msp.wYear = @sBeforeLastYear) THEN ISNULL(mabrm.wRollingAPlayHKD, 0) + ISNULL(mabrm.wRollingBPlayHKD, 0) + (ISNULL(mabrm.wRollingInstantSettledAPlayHKD, 0) * -1) + (ISNULL(mabrm.wRollingInstantSettledBPlayHKD, 0) * -1) ELSE 0 END) AS wBeforeLastYearRolling
		FROM #sRespAgentList_CashAcc sral
		LEFT JOIN dbo.mAgentBalRollingMonth mabrm
			ON mabrm.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON mabrm.wYearMth = (msp.wYear + msp.wMonth)
				AND msp.wCompNo = mabrm.wCompNo
				AND msp.wCageCodeIn = mabrm.wCageCodeIn
		WHERE msp.wYear BETWEEN @sCurYear AND @sBeforeLastYear
	),
	cteYearWinlossList AS (
		--Get 3 Year Winloss Amount
		SELECT 'RECORD' AS wType,
			SUM(CASE WHEN (msp.wYear = @sCurYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wCurYearWinLoss,
			SUM(CASE WHEN (msp.wYear = @sPrevYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wPrevYearWinLoss,
			SUM(CASE WHEN (msp.wYear = @sBeforeLastYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wBeforeLastYearWinLoss
		FROM #sRespAgentList_CashAcc sral
		LEFT JOIN cteAllRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = ert.wCurrCode
		WHERE msp.wYear BETWEEN @sCurYear AND @sBeforeLastYear
	),
	cteMonthRolling AS (
		--Get month Rolling, RollingKey
		SELECT 'RECORD' AS wType,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @sPrevYear AND ertd.wSetType = 'KEY') THEN ISNULL(ertd.wRolling, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0) ELSE 0 END) AS wPrevRollingKey,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @pYearMth AND ertd.wSetType = 'KEY') THEN ISNULL(ertd.wRolling, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0) ELSE 0 END) AS wCurRollingKey,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @sPrevYear) THEN ISNULL(ertd.wRolling, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0) ELSE 0 END) AS wPrevTotRolling,
			SUM(CASE WHEN ((ertd.wYear + ertd.wMonth) = @pYearMth) THEN ISNULL(ertd.wRolling, 0) * isnull(ertd.wFxRate, 0) * isnull(ertd.wFxRateChip, 0) ELSE 0 END) AS wCurTotRolling
		FROM #sRespAgentList_CashAcc sral
		LEFT JOIN cteAllRollTranDtl ertd
			ON ertd.wAgentCodeIn = sral.wAgentCodeIn
		WHERE (ertd.wYear + ertd.wMonth) IN (@pYearMth, @sPrevYear)
	),
	cteMonthRollCount AS (
		--Get month RollingCount, Winloss
		SELECT 'RECORD' AS wType,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @sPrevYear) THEN 1 ELSE 0 END) AS wPrevMthRollingCnt,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @pYearMth) THEN 1 ELSE 0 END) AS wCurMthRollingCnt,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @sPrevYear) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wPrevMthCustWinLoss,
			SUM(CASE WHEN ((msp.wYear + msp.wMonth) = @pYearMth) THEN ISNULL(ert.wCustWinLoss, 0) * ISNULL(tcr.wFxRate_Mth, 1) ELSE 0 END) AS wCurMthCustWinLoss
		FROM #sRespAgentList_CashAcc sral
		LEFT JOIN cteAllRollTran ert
			ON ert.wAgentCodeIn = sral.wAgentCodeIn
		LEFT JOIN dbo.mSettlePeriod msp
			ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		LEFT JOIN #tmpCurrRate tcr
			ON tcr.wCurrCode = ert.wCurrCode
		WHERE (msp.wYear + msp.wMonth) IN (@pYearMth, @sPrevYear)
	)
	INSERT INTO #sRtn (
		wYearMth,
		wRecordType,
		wCurMthCashRolling,
		wCurMthMarkerRolling,
		wCurMthCNYRolling,
		wCurMthOperateRolling,
		wCurMthTotalRolling_Credit,
		wPrevMthCashRolling,
		wPrevMthTotalRolling,
		wCurMthWinLoss,
		wCurMthTotalRolling_Cash,
		wPrevMthWinLoss,
		wPrevMthTotalRolling_Cash,
		wCurYearWinLoss,
		wCurYearTotalRolling_Cash,
		wPrevYearWinLoss,
		wPrevYearTotalRolling_Cash,
		wBeforeLastYearWinLoss,
		wBeforeLastYearTotalRolling_Cash
		)
	SELECT @pYearMth,
		cri.wType,
		ISNULL(cri.wCurCashRolling, 0),
		ISNULL(cri.wCurMarkerRolling, 0),
		ISNULL(cri.wCurCNYRolling, 0),
		ISNULL(cori.wCurOperateRolling, 0),
		(ISNULL(cri.wCurCashRolling, 0) + ISNULL(cri.wCurMarkerRolling, 0) + ISNULL(cri.wCurCNYRolling, 0) + ISNULL(cori.wCurOperateRolling, 0)),
		ISNULL(cri.wPrevCashRolling, 0),
		(ISNULL(cri.wPrevCashRolling, 0) + ISNULL(cri.wPrevMarkerRolling, 0) + ISNULL(cri.wPrevCNYRolling, 0) + ISNULL(cori.wPrevOperateRolling, 0)),
		ISNULL(cmrc.wCurMthCustWinLoss, 0),
		ISNULL(cmr.wCurTotRolling, 0),
		ISNULL(cmrc.wPrevMthCustWinLoss, 0),
		ISNULL(cmr.wPrevTotRolling, 0),
		ISNULL(cywll.wCurYearWinLoss, 0),
		ISNULL(cyrl.wCurYearRolling, 0),
		ISNULL(cywll.wPrevYearWinLoss, 0),
		ISNULL(cyrl.wPrevYearRolling, 0),
		ISNULL(cywll.wBeforeLastYearWinLoss, 0),
		ISNULL(cyrl.wBeforeLastYearRolling, 0)
	FROM cteRollingInfo cri
	LEFT JOIN cteOperateRollingInfo cori
		ON cori.wType = cri.wType
	LEFT JOIN cteYearRollingList cyrl
		ON cyrl.wType = cri.wType
	LEFT JOIN cteYearWinlossList cywll
		ON cywll.wType = cri.wType
	LEFT JOIN cteMonthRolling cmr
		ON cmr.wType = cri.wType
	LEFT JOIN cteMonthRollCount cmrc
		ON cmrc.wType = cri.wType

	INSERT INTO #sRtn
	        ( wYearMth,
			  wRecordType ,
	          wCurMthCashRolling ,
	          wCurMthMarkerRolling ,
	          wCurMthCNYRolling ,
	          wCurMthOperateRolling ,
	          wCurMthTotalRolling_Credit ,
	          wPrevMthCashRolling ,
	          wPrevMthTotalRolling ,
	          wCurMthWinLoss ,
	          wCurMthTotalRolling_Cash ,
	          wPrevMthWinLoss ,
	          wPrevMthTotalRolling_Cash ,
	          wCurYearWinLoss ,
	          wCurYearTotalRolling_Cash ,
	          wPrevYearWinLoss ,
	          wPrevYearTotalRolling_Cash ,
	          wBeforeLastYearWinLoss ,
	          wBeforeLastYearTotalRolling_Cash
	        )
	SELECT  sr.wYearMth,
		'COMPRATIO',
        CASE WHEN (@sTargetCurMthCashRolling <> 0) THEN sr.wCurMthCashRolling / @sTargetCurMthCashRolling * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurMthMarkerRolling <> 0) THEN sr.wCurMthMarkerRolling / @sTargetCurMthMarkerRolling * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurMthCNYRolling <> 0) THEN sr.wCurMthCNYRolling / @sTargetCurMthCNYRolling * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurMthOperateRolling <> 0) THEN sr.wCurMthOperateRolling / @sTargetCurMthOperateRolling * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurMthTotalRolling_Credit <> 0) THEN sr.wCurMthTotalRolling_Credit / @sTargetCurMthTotalRolling_Credit * 100 ELSE 0 END,
        CASE WHEN (@sTargetPrevMthCashRolling <> 0) THEN sr.wPrevMthCashRolling / @sTargetPrevMthCashRolling * 100 ELSE 0 END,
        CASE WHEN (@sTargetPrevMthTotalRolling <> 0) THEN sr.wPrevMthTotalRolling / @sTargetPrevMthTotalRolling * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurMthWinLoss <> 0) THEN sr.wCurMthWinLoss / @sTargetCurMthWinLoss * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurMthTotalRolling_Cash <> 0) THEN sr.wCurMthTotalRolling_Cash / @sTargetCurMthTotalRolling_Cash * 100 ELSE 0 END,
        CASE WHEN (@sTargetPrevMthWinLoss <> 0) THEN sr.wPrevMthWinLoss / @sTargetPrevMthWinLoss * 100 ELSE 0 END,
        CASE WHEN (@sTargetPrevMthTotalRolling_Cash <> 0) THEN sr.wPrevMthTotalRolling_Cash / @sTargetPrevMthTotalRolling_Cash * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurYearWinLoss <> 0) THEN sr.wCurYearWinLoss / @sTargetCurYearWinLoss * 100 ELSE 0 END,
        CASE WHEN (@sTargetCurYearTotalRolling_Cash <> 0) THEN sr.wCurYearTotalRolling_Cash / @sTargetCurYearTotalRolling_Cash * 100 ELSE 0 END,
        CASE WHEN (@sTargetPrevYearWinLoss <> 0) THEN sr.wPrevYearWinLoss / @sTargetPrevYearWinLoss * 100 ELSE 0 END,
        CASE WHEN (@sTargetPrevYearTotalRolling_Cash <> 0) THEN sr.wPrevYearTotalRolling_Cash / @sTargetPrevYearTotalRolling_Cash * 100 ELSE 0 END,
        CASE WHEN (@sTargetBeforeLastYearWinLoss <> 0) THEN sr.wBeforeLastYearWinLoss / @sTargetBeforeLastYearWinLoss * 100 ELSE 0 END,
        CASE WHEN (@sTargetBeforeLastYearTotalRolling_Cash <> 0) THEN sr.wBeforeLastYearTotalRolling_Cash / @sTargetBeforeLastYearTotalRolling_Cash * 100 ELSE 0 END
	FROM #sRtn sr
	WHERE sr.wRecordType = 'RECORD' 

	SELECT wRecordType ,
           wCurMthCashRolling ,
           wCurMthMarkerRolling ,
           wCurMthCNYRolling ,
           wCurMthOperateRolling ,
           wCurMthTotalRolling_Credit ,
           wPrevMthCashRolling ,
           wPrevMthTotalRolling ,
           wCurMthWinLoss ,
           wCurMthTotalRolling_Cash ,
           wPrevMthWinLoss ,
           wPrevMthTotalRolling_Cash ,
           wCurYearWinLoss ,
           wCurYearTotalRolling_Cash ,
           wPrevYearWinLoss ,
           wPrevYearTotalRolling_Cash ,
           wBeforeLastYearWinLoss ,
           wBeforeLastYearTotalRolling_Cash 
	FROM #sRtn
	
	IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
		DROP TABLE #sRtn
	IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
		DROP TABLE #tmpCurrRate
	IF OBJECT_ID('tempdb..#sRespAgentList_CreditAcc') IS NOT NULL
		DROP TABLE #sRespAgentList_CreditAcc
	IF OBJECT_ID('tempdb..#sRespAgentList_CashAcc') IS NOT NULL
		DROP TABLE #sRespAgentList_CashAcc
		
END
GO
