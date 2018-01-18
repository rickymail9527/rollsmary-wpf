
CREATE PROCEDURE [spq].[GetMthEndAgentRanking_Report] (
	/*	
		exec [spq].[GetMthEndAgentRanking_Report] '201601', '1000010180'
		exec [spq].[GetMthEndAgentRanking_Report] '201604', '4000029818', 'Y'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	CREATE TABLE #sCompAccLst (
		wAgentCodeIn VARCHAR(14)
	)

	DECLARE @sPrevRollingAmt DECIMAL(22, 6),
		@sCurrRollingAmt DECIMAL(22, 6),
		@sRollingRank INT,
		@sPercentage DECIMAL(18, 4)
	DECLARE @sPreviousYearMth VARCHAR(6)

	SELECT @sPreviousYearMth = CONVERT(NVARCHAR(6), DATEADD(MONTH, - 1, convert(DATETIME, @pYearMth + '01')), 112)

	------------------------
	DECLARE @sCurrCodeDedault TABLE (wCurrCode VARCHAR(3))

	INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('HKD')
	INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('CNY')
	INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('PHP')
	INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('AUD')
	INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('KRW')

	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wFxRateDivide NUMERIC(12, 6),
		wFxRateDaily NUMERIC(12, 6),
		wFxRateDivideDaily NUMERIC(12, 6)
		)

	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wToCurrCode,
		emefr.wFxRate,
		emefr.wFxRateDivide,
		emefr.wFxRateDaily,
		emefr.wFxRateDivideDaily
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''

	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wCurrCode,
		1,
		1,
		1,
		1
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
	GROUP BY emefr.wCurrCode

	---------------------------------------------------------------------
	--Add company account list in temp table.
	INSERT INTO #sCompAccLst (wAgentCodeIn)
	SELECT mac.wValue
	FROM dbo.mAgentCategory mac
	WHERE mac.wType = 'COMP_ACC'
		AND mac.wYearMth = @pYearMth

	------------------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		--ROLLING-----
		SELECT @sPrevRollingAmt = SUM(CASE WHEN (est.wYearMth = @sPreviousYearMth) THEN (ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide) ELSE 0 END),
			@sCurrRollingAmt = SUM(CASE WHEN (est.wYearMth = @pYearMth) THEN (ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide) ELSE 0 END)
		FROM dbo.eSettleTran_TryRun est
		INNER JOIN dbo.eSettleTranDtl_TryRun estd
			ON estd.wAgentCodeIn = est.wAgentCodeIn
				AND est.wSettleTranNo = estd.wSettleTranNo
		LEFT JOIN @sMthEndFxRate smefr
			ON smefr.wCurrCode = estd.wCurrCode
				AND smefr.wToCurrCode = 'HKD'
		WHERE est.wYearMth BETWEEN @sPreviousYearMth AND @pYearMth
			AND est.wStatus <> 'X'
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wSettleLineGrp = ''
			AND estd.wTranType = 'D'
		GROUP BY est.wAgentCodeIn

		--Ranking----
		;WITH cteRolling
		AS (
			SELECT (
					ROW_NUMBER() OVER (
						ORDER BY SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)) DESC
						)
					) AS wRanking,
				est.wAgentCodeIn,
				SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)) AS wRollingAmt
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtl_TryRun estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND est.wSettleTranNo = estd.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estd.wCurrCode
					AND smefr.wToCurrCode = 'HKD'
			LEFT JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = est.wAgentCodeIn
			WHERE est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND est.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
				AND ma.wType = 'AGENT'
				AND ma.wAgentLevel >= 3
				AND est.wAgentCodeIn NOT IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)
			GROUP BY est.wAgentCodeIn
			)
		SELECT @sRollingRank = cteRolling.wRanking
		FROM cteRolling
		WHERE cteRolling.wAgentCodeIn = @pAgentCodeIn
	END
	ELSE
	BEGIN
		--ROLLING-----
		SELECT @sPrevRollingAmt = SUM(CASE WHEN (est.wYearMth = @sPreviousYearMth) THEN (ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide) ELSE 0 END),
			@sCurrRollingAmt = SUM(CASE WHEN (est.wYearMth = @pYearMth) THEN (ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide) ELSE 0 END)
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtl estd
			ON estd.wAgentCodeIn = est.wAgentCodeIn
				AND est.wSettleTranNo = estd.wSettleTranNo
		LEFT JOIN @sMthEndFxRate smefr
			ON smefr.wCurrCode = estd.wCurrCode
				AND smefr.wToCurrCode = 'HKD'
		WHERE est.wYearMth BETWEEN @sPreviousYearMth AND @pYearMth
			AND est.wStatus <> 'X'
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND est.wSettleLineGrp = ''
			AND estd.wTranType = 'D'
		GROUP BY est.wAgentCodeIn

		--Ranking----
		;WITH cteRolling
		AS (
			SELECT (
					ROW_NUMBER() OVER (
						ORDER BY SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)) DESC
						)
					) AS wRanking,
				est.wAgentCodeIn,
				SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)) AS wRollingAmt
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtl estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND est.wSettleTranNo = estd.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estd.wCurrCode
					AND smefr.wToCurrCode = 'HKD'
			LEFT JOIN dbo.mAgent ma
				ON ma.wAgentCodeIn = est.wAgentCodeIn
			WHERE est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND est.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
				AND ma.wType = 'AGENT'
				AND ma.wAgentLevel >= 3
				AND est.wAgentCodeIn NOT IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)
			GROUP BY est.wAgentCodeIn
			)
		SELECT @sRollingRank = cteRolling.wRanking
		FROM cteRolling
		WHERE cteRolling.wAgentCodeIn = @pAgentCodeIn
	END

	IF (@sPrevRollingAmt = 0)
	BEGIN
		SET @sPercentage = 100
	END
	ELSE IF (@sCurrRollingAmt = 0)
	BEGIN
		SET @sPercentage = 0
	END
	ELSE
	BEGIN
		SELECT @sPercentage = ((@sCurrRollingAmt - @sPrevRollingAmt) / @sCurrRollingAmt) * 100
	END

	SELECT @pAgentCodeIn AS wAgentCodeIn,
		@sRollingRank AS wRollingRank,
		@sPercentage AS wPercentage

END