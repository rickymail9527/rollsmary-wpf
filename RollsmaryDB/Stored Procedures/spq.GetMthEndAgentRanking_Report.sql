SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetMthEndAgentRanking_Report] (
    /*	
		exec [spq].[GetMthEndAgentRanking_Report] '201612', '4000029818', 'N'
		exec [spq].[GetMthEndAgentRanking_Report] '201604', '4000029818', 'Y'
	*/
    @pYearMth	   VARCHAR(6),
    @pAgentCodeIn VARCHAR(14),
    @pTryRunMode  VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE
	   @sYearMth	  VARCHAR(6),
	   @sAgentCodeIn VARCHAR(14),
	   @sTryRunMode  VARCHAR(1);

    SET @sYearMth = @pYearMth;
    SET @sAgentCodeIn = @pAgentCodeIn;
    SET @sTryRunMode = @pTryRunMode;

    CREATE TABLE #sCompAccLst (wAgentCodeIn VARCHAR(14));

    DECLARE
	   @sPrevRollingAmt DECIMAL(22, 6),
	   @sCurrRollingAmt DECIMAL(22, 6),
	   @sRollingRank	INT,
	   @sPercentage	DECIMAL(18, 4);
    DECLARE @sPreviousYearMth VARCHAR(6);

    SELECT @sPreviousYearMth = CONVERT(NVARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATETIME, @sYearMth + '01')), 112);

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheMthEndFxRate VARCHAR(1),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eMthEndFxRate';
	SET @sDateTime = CONCAT(@sYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheMthEndFxRate OUTPUT;

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@sPreviousYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	SET @sDateTime = CONCAT(@sYearMth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;
    ------------------------
    --DECLARE @sCurrCodeDedault TABLE (wCurrCode VARCHAR(3))

    --INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('HKD')
    --INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('CNY')
    --INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('PHP')
    --INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('AUD')
    --INSERT INTO @sCurrCodeDedault (wCurrCode) VALUES ('KRW')

    ---------------
    CREATE TABLE #sMthEndFxRate (
	   wCurrCode		  VARCHAR(3),
	   wToCurrCode		  VARCHAR(3),
	   wFxRate		  NUMERIC(12, 6),
	   wFxRateDivide	  NUMERIC(12, 6),
	   wFxRateDaily	  NUMERIC(12, 6),
	   wFxRateDivideDaily NUMERIC(12, 6)
    );

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

    ;WITH cteAllMthEndFxRate AS (
	   SELECT emefr.wCurrCode, emefr.wToCurrCode, emefr.wFxRate, emefr.wFxRateDivide, emefr.wFxRateDaily, emefr.wFxRateDivideDaily, emefr.wYearMth, emefr.wLineGrp 
	   FROM dbo.eMthEndFxRate AS emefr

	   UNION ALL

	   SELECT vmefr.wCurrCode, vmefr.wToCurrCode, vmefr.wFxRate, vmefr.wFxRateDivide, vmefr.wFxRateDaily, vmefr.wFxRateDivideDaily, vmefr.wYearMth, vmefr.wLineGrp 
	   FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArcheMthEndFxRate = 'Y'
    )
    INSERT INTO #sMthEndFxRate (	wCurrCode,
							wToCurrCode,
							wFxRate,
							wFxRateDivide,
							wFxRateDaily,
							wFxRateDivideDaily
						 )
    SELECT
	   emefr.wCurrCode,
	   emefr.wToCurrCode,
	   emefr.wFxRate,
	   emefr.wFxRateDivide,
	   emefr.wFxRateDaily,
	   emefr.wFxRateDivideDaily
    FROM cteAllMthEndFxRate emefr
    WHERE emefr.wYearMth = @sYearMth
		AND emefr.wLineGrp = '';

    WITH cteAllMthEndFxRate AS (
	   SELECT emefr.wCurrCode, emefr.wYearMth, emefr.wLineGrp FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT vmefr.wCurrCode, vmefr.wYearMth, vmefr.wLineGrp FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArcheMthEndFxRate = 'Y'
    )
    INSERT INTO #sMthEndFxRate (	wCurrCode,
							wToCurrCode,
							wFxRate,
							wFxRateDivide,
							wFxRateDaily,
							wFxRateDivideDaily
						 )
    SELECT
	   emefr.wCurrCode,
	   emefr.wCurrCode,
	   1,
	   1,
	   1,
	   1
    FROM cteAllMthEndFxRate emefr
    WHERE emefr.wYearMth = @sYearMth
		AND emefr.wLineGrp = ''
    GROUP BY emefr.wCurrCode;

    ---------------------------------------------------------------------
    --Add company account list in temp table.
    INSERT INTO #sCompAccLst (wAgentCodeIn)
    SELECT mac.wValue FROM dbo.mAgentCategory mac WHERE mac.wType = 'COMP_ACC' AND mac.wYearMth = @sYearMth;

    ------------------------
    IF (@sTryRunMode = 'Y')
    BEGIN
	   --ROLLING-----

		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPreviousYearMth, '01'))

	   ;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType 
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType  
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		),
	   cteAllSettleTran_TryRun AS (
		  SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArcheSettleTran_TryRun = 'Y'
	   )
	   SELECT
		  @sPrevRollingAmt
		  = SUM(	 CASE
					 WHEN (est.wYearMth = @sPreviousYearMth) THEN
				 (ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide)
				 + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
					 ELSE 0
				 END
			  ),
		  @sCurrRollingAmt
			 = SUM(	CASE
						WHEN (est.wYearMth = @sYearMth) THEN
					(ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide)
					+ (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
						ELSE 0
					END
				 )
	   FROM cteAllSettleTran_TryRun est
	   INNER JOIN cteAllSettleTranDtl_TryRun estd ON estd.wAgentCodeIn = est.wAgentCodeIn
										   AND est.wSettleTranNo = estd.wSettleTranNo
	   LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
								  AND smefr.wToCurrCode = 'HKD'
	   WHERE est.wYearMth
		    BETWEEN @sPreviousYearMth AND @sYearMth
		    AND est.wStatus <> 'X'
		    AND est.wAgentCodeIn = @sAgentCodeIn
		    AND est.wSettleLineGrp = ''
		    AND estd.wTranType = 'D'
	   GROUP BY est.wAgentCodeIn

	   --Ranking----
		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))
		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@sYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
							@pDateTime = @sDateTime,  -- varchar(20)
							@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;
	   ;
	   WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType 
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType 
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArcheSettleTran_TryRun = 'Y'
	   ), cteRolling AS
	   (
		  SELECT
			 (ROW_NUMBER() OVER (ORDER BY SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide)
									    + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
									   ) DESC
							)
			 ) AS wRanking,
			 est.wAgentCodeIn,
			 SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide)
				+ (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
			    ) AS wRollingAmt
		  FROM cteAllSettleTran_TryRun est
		  INNER JOIN cteAllSettleTranDtl_TryRun estd ON estd.wAgentCodeIn = est.wAgentCodeIn
											  AND est.wSettleTranNo = estd.wSettleTranNo
		  LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
									 AND smefr.wToCurrCode = 'HKD'
		  LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
		  WHERE est.wYearMth = @sYearMth
			   AND est.wStatus <> 'X'
			   AND est.wSettleLineGrp = ''
			   AND estd.wTranType = 'D'
			   AND ma.wType = 'AGENT'
			   AND ma.wAgentLevel >= 3
			   AND est.wAgentCodeIn NOT IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)
		  GROUP BY est.wAgentCodeIn
	   )
	   SELECT @sRollingRank = cteRolling.wRanking FROM cteRolling WHERE cteRolling.wAgentCodeIn = @sAgentCodeIn;
    END;
    ELSE
    BEGIN
	   --ROLLING-----

		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'))

	   ;WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wStatus, wSettleLineGrp FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wStatus, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
	   ), cteAllSettleTranDtl AS (
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType 
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		)
	   SELECT
		  @sPrevRollingAmt
		  = SUM(	 CASE
					 WHEN (est.wYearMth = @sPreviousYearMth) THEN
				 (ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide)
				 + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
					 ELSE 0
				 END
			  ),
		  @sCurrRollingAmt
			 = SUM(	CASE
						WHEN (est.wYearMth = @sYearMth) THEN
					(ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide)
					+ (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
						ELSE 0
					END
				 )
	   FROM cteAllSettleTran est
	   INNER JOIN cteAllSettleTranDtl estd ON estd.wAgentCodeIn = est.wAgentCodeIn
									 AND est.wSettleTranNo = estd.wSettleTranNo
	   LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
								  AND smefr.wToCurrCode = 'HKD'
	   WHERE est.wYearMth
		    BETWEEN @sPreviousYearMth AND @sYearMth
		    AND est.wStatus <> 'X'
		    AND est.wAgentCodeIn = @sAgentCodeIn
		    AND est.wSettleLineGrp = ''
		    AND estd.wTranType = 'D'
	   GROUP BY est.wAgentCodeIn

	   --Ranking----
	   ;
	   WITH cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wStatus, wSettleLineGrp FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth, wStatus, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
	   ), cteAllSettleTranDtl AS (
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wAgentCodeIn, wSettleTranNo, wCurrCode, wTranType
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		),
	   cteRolling AS
	   (
		  SELECT
			 (ROW_NUMBER() OVER (ORDER BY SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide)
									    + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
									   ) DESC
							)
			 ) AS wRanking,
			 est.wAgentCodeIn,
			 SUM((ISNULL(estd.wC_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wS_RollOrg, 0) / smefr.wFxRateDivide) + (ISNULL(estd.wI_RollOrg, 0) / smefr.wFxRateDivide)
				+ (ISNULL(estd.wCI_RollOrg, 0) / smefr.wFxRateDivide)
			    ) AS wRollingAmt
		  FROM cteAllSettleTran est
		  INNER JOIN cteAllSettleTranDtl estd ON estd.wAgentCodeIn = est.wAgentCodeIn
										AND est.wSettleTranNo = estd.wSettleTranNo
		  LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
									 AND smefr.wToCurrCode = 'HKD'
		  LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = est.wAgentCodeIn
		  WHERE est.wYearMth = @sYearMth
			   AND est.wStatus <> 'X'
			   AND est.wSettleLineGrp = ''
			   AND estd.wTranType = 'D'
			   AND ma.wType = 'AGENT'
			   AND ma.wAgentLevel >= 3
			   AND est.wAgentCodeIn NOT IN (SELECT scal.wAgentCodeIn FROM #sCompAccLst scal)
		  GROUP BY est.wAgentCodeIn
	   )
	   SELECT @sRollingRank = cteRolling.wRanking FROM cteRolling WHERE cteRolling.wAgentCodeIn = @sAgentCodeIn;
    END;

    IF (@sPrevRollingAmt = 0)
    BEGIN
	   SET @sPercentage = 100;
    END;
    ELSE IF (@sCurrRollingAmt = 0)
    BEGIN
	   SET @sPercentage = 0;
    END;
    ELSE
    BEGIN
	   SELECT @sPercentage = ((@sCurrRollingAmt - @sPrevRollingAmt) / @sCurrRollingAmt) * 100;
    END;

    SELECT @sAgentCodeIn AS wAgentCodeIn, @sRollingRank AS wRollingRank, @sPercentage AS wPercentage;

END;
GO
