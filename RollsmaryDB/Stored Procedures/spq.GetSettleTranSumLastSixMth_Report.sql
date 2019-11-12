SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleTranSumLastSixMth_Report] (
	/*	
		exec [spq].[GetSettleTranSumLastSixMth_Report] '201601', '1000010180'
		exec [spq].[GetSettleTranSumLastSixMth_Report] '201604', '4000029818', 'Y'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE (
	   RowID	   BIGINT IDENTITY(1, 1) NOT NULL,
	   wDataType VARCHAR(20),
	   wYearMth  VARCHAR(6),
	   wAmount   DECIMAL(18, 4)
    );
    ------------------------

    --DECLARE @sCurrCodeDedault TABLE (
    --	wCurrCode VARCHAR(3)
    --)
    --INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'HKD' )
    --INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'CNY' )
    --INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'PHP' )
    --INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'AUD' )
    --INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'KRW' )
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
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchMthEndFxRate VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eMthEndFxRate';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchMthEndFxRate OUTPUT;	--varchar(1)		

		SET @sTable = 'eSettleTran';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran OUTPUT;	--varchar(1)

    ;WITH cteAllMthEndFxRate AS (
	   SELECT
		  emefr.wCurrCode,
		  emefr.wToCurrCode,
		  emefr.wFxRate,
		  emefr.wFxRateDivide,
		  emefr.wFxRateDaily,
		  emefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp,
		  wType
	   FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT
		  vmefr.wCurrCode,
		  vmefr.wToCurrCode,
		  vmefr.wFxRate,
		  vmefr.wFxRateDivide,
		  vmefr.wFxRateDaily,
		  vmefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp,
		  wType
	   FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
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
    WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE';

    WITH cteAllMthEndFxRate AS (
	   SELECT wCurrCode, wYearMth, wLineGrp, wType FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT wCurrCode, wYearMth, wLineGrp, wType FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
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
    WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
    GROUP BY emefr.wCurrCode;

    ------------------------

    DECLARE @sLastSixYearMth VARCHAR(6);

    SELECT @sLastSixYearMth = CONVERT(NVARCHAR(6), DATEADD(MONTH, -6, CONVERT(DATETIME, @pYearMth + '01')), 112);

    CREATE TABLE #sYearMthDefault (wYearMth VARCHAR(6));
    INSERT INTO #sYearMthDefault (wYearMth)
    VALUES
    (CONVERT(NVARCHAR(6), DATEADD(MONTH, -6, CONVERT(DATETIME, @pYearMth + '01')), 112)),
    (CONVERT(NVARCHAR(6), DATEADD(MONTH, -5, CONVERT(DATETIME, @pYearMth + '01')), 112)),
    (CONVERT(NVARCHAR(6), DATEADD(MONTH, -4, CONVERT(DATETIME, @pYearMth + '01')), 112)),
    (CONVERT(NVARCHAR(6), DATEADD(MONTH, -3, CONVERT(DATETIME, @pYearMth + '01')), 112)),
    (CONVERT(NVARCHAR(6), DATEADD(MONTH, -2, CONVERT(DATETIME, @pYearMth + '01')), 112)),
    (CONVERT(NVARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATETIME, @pYearMth + '01')), 112)),
    (@pYearMth);

    IF (@pTryRunMode = 'Y')
    BEGIN
	   --ROLLING-----

		--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sLastSixYearMth, '01'))
		DECLARE @sUseArchSettleTran_TryRun VARCHAR(1);
				

		SET @sTable = 'eSettleTran_TryRun';
				SET @sDateTime = CONCAT(@sLastSixYearMth, '01');
				EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
									@pDateTime = @sDateTime,	 -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

	   ;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wTranType
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wTranType 
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus, wSettleLineGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus, wSettleLineGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	    ), cteRollingAmt AS
	    (
		   SELECT
			  est.wYearMth,
			  (ISNULL(SUM((estd.wC_RollOrg / smefr.wFxRateDivide) + (estd.wS_RollOrg / smefr.wFxRateDivide) + (estd.wI_RollOrg / smefr.wFxRateDivide) + (estd.wCI_RollOrg / smefr.wFxRateDivide)), 0)
			   / 100000000
			  ) AS wAllAgent_RollOrg
		   FROM cteAllSettleTran_TryRun est
		   INNER JOIN cteAllSettleTranDtl_TryRun estd ON estd.wAgentCodeIn = est.wAgentCodeIn
											   AND est.wSettleTranNo = estd.wSettleTranNo
		   LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
									  AND smefr.wToCurrCode = 'HKD'
		   WHERE est.wYearMth
			    BETWEEN @sLastSixYearMth AND @pYearMth
			    AND est.wStatus <> 'X'
			    AND est.wAgentCodeIn = @pAgentCodeIn
			    AND est.wSettleLineGrp = ''
			    AND estd.wTranType = 'D'
		   GROUP BY est.wYearMth
	    )
	   INSERT INTO @sRtn (	wDataType,
						wYearMth,
						wAmount
					 )
	   SELECT
		  'ROLLING',
		  s.wYearMth,
		  ISNULL(c.wAllAgent_RollOrg, 0)
	   FROM #sYearMthDefault s
	   LEFT JOIN cteRollingAmt c ON c.wYearMth = s.wYearMth

	   --COMMISSION-----
	   ;
	   WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wTranType
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wTranType 
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
	   ), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus, wSettleLineGrp FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus, wSettleLineGrp FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	    ), cteCommAmt AS
	   (
		  SELECT
			 est.wYearMth,
			 (ISNULL(SUM((estd.wC_CommOrg / smefr.wFxRateDivide) + (estd.wS_CommOrg / smefr.wFxRateDivide) + (estd.wI_CommOrg / smefr.wFxRateDivide) + (estd.wCI_CommOrg / smefr.wFxRateDivide)), 0)
			  / 10000
			 ) AS wAllAgent_CommOrg
		  FROM cteAllSettleTran_TryRun est
		  INNER JOIN cteAllSettleTranDtl_TryRun estd ON estd.wAgentCodeIn = est.wAgentCodeIn
											  AND est.wSettleTranNo = estd.wSettleTranNo
		  LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
									 AND smefr.wToCurrCode = 'HKD'
		  WHERE est.wYearMth
			   BETWEEN @sLastSixYearMth AND @pYearMth
			   AND est.wStatus <> 'X'
			   AND est.wAgentCodeIn = @pAgentCodeIn
			   AND est.wSettleLineGrp = ''
			   AND estd.wTranType = 'D'
		  GROUP BY est.wYearMth
	   )
	   INSERT INTO @sRtn (	wDataType,
						wYearMth,
						wAmount
					 )
	   SELECT
		  'COMMISSION',
		  s.wYearMth,
		  ISNULL(c.wAllAgent_CommOrg, 0)
	   FROM #sYearMthDefault s
	   LEFT JOIN cteCommAmt c ON c.wYearMth = s.wYearMth

	   --EXPENSE-----
	   ;
	   WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wPoint, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wCurrCode, wProcessType, wTranType 
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wPoint, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wCurrCode, wProcessType, wTranType  
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus, wSettleLineGrp, wGuid FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus, wSettleLineGrp, wGuid FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArchSettleTran_TryRun = 'Y'
	    ), cteExpAmt AS
	   (
		  SELECT
			 esttr.wYearMth,
			 (SUM((CASE WHEN estds.wPoint = 0 THEN (estds.wExpense / smefr.wFxRateDivide) WHEN estds.wPoint < 0 THEN ((estds.wPoint * -1) / smefr.wFxRateDivide) ELSE 0 END)) / 10000) AS wExpAmt
		  FROM cteAllSettleTran_TryRun esttr
		  INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
															AND estds.wAgentCodeIn = esttr.wAgentCodeIn
															AND estds.wSettleTranNo = esttr.wSettleTranNo
		  LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estds.wCurrCode
									 AND smefr.wToCurrCode = 'HKD'
		  WHERE esttr.wYearMth
			   BETWEEN @sLastSixYearMth AND @pYearMth
			   AND esttr.wStatus <> 'X'
			   AND esttr.wSettleLineGrp = ''
			   AND esttr.wAgentCodeIn = @pAgentCodeIn
			   AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			   AND estds.wTranType = 'H_PointExpDtl'
		  GROUP BY esttr.wYearMth
	   )
	   INSERT INTO @sRtn (	wDataType,
						wYearMth,
						wAmount
					 )
	   SELECT
		  'EXPENSE',
		  s.wYearMth,
		  ISNULL(c.wExpAmt, 0)
	   FROM #sYearMthDefault s
	   LEFT JOIN cteExpAmt c ON c.wYearMth = s.wYearMth;

    END;
    ELSE
    BEGIN
	   --ROLLING-----
	   ;WITH cteAllSettleTran AS (
		 SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM dbo.eSettleTran AS est
		 UNION ALL
		 SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	   ), cteAllSettleTranDtl AS (
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wTranType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wTranType 
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		),
	   cteRollingAmt AS
	    (
		   SELECT
			  est.wYearMth,
			  (ISNULL(SUM((estd.wC_RollOrg / smefr.wFxRateDivide) + (estd.wS_RollOrg / smefr.wFxRateDivide) + (estd.wI_RollOrg / smefr.wFxRateDivide) + (estd.wCI_RollOrg / smefr.wFxRateDivide)), 0)
			   / 100000000
			  ) AS wAllAgent_RollOrg
		   FROM cteAllSettleTran est
		   INNER JOIN cteAllSettleTranDtl estd ON estd.wAgentCodeIn = est.wAgentCodeIn
										 AND est.wSettleTranNo = estd.wSettleTranNo
		   LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
									  AND smefr.wToCurrCode = 'HKD'
		   WHERE est.wYearMth
			    BETWEEN @sLastSixYearMth AND @pYearMth
			    AND est.wStatus <> 'X'
			    AND est.wAgentCodeIn = @pAgentCodeIn
			    AND est.wSettleLineGrp = ''
			    AND estd.wTranType = 'D'
		   GROUP BY est.wYearMth
	    )
	   INSERT INTO @sRtn (	wDataType,
						wYearMth,
						wAmount
					 )
	   SELECT
		  'ROLLING',
		  s.wYearMth,
		  ISNULL(c.wAllAgent_RollOrg, 0)
	   FROM #sYearMthDefault s
	   LEFT JOIN cteRollingAmt c ON c.wYearMth = s.wYearMth

	   --COMMISSION-----
	   ;
	   WITH cteAllSettleTran AS (
		 SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM dbo.eSettleTran AS est
		 UNION ALL
		 SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	   ), cteAllSettleTranDtl AS (
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wTranType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wSettleTranNo, wCurrCode, wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wTranType 
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		),
	   cteCommAmt AS
	   (
		  SELECT
			 est.wYearMth,
			 (ISNULL(SUM((estd.wC_CommOrg / smefr.wFxRateDivide) + (estd.wS_CommOrg / smefr.wFxRateDivide) + (estd.wI_CommOrg / smefr.wFxRateDivide) + (estd.wCI_CommOrg / smefr.wFxRateDivide)), 0)
			  / 10000
			 ) AS wAllAgent_CommOrg
		  FROM cteAllSettleTran est
		  INNER JOIN cteAllSettleTranDtl estd ON estd.wAgentCodeIn = est.wAgentCodeIn
										AND est.wSettleTranNo = estd.wSettleTranNo
		  LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estd.wCurrCode
									 AND smefr.wToCurrCode = 'HKD'
		  WHERE est.wYearMth
			   BETWEEN @sLastSixYearMth AND @pYearMth
			   AND est.wStatus <> 'X'
			   AND est.wAgentCodeIn = @pAgentCodeIn
			   AND est.wSettleLineGrp = ''
			   AND estd.wTranType = 'D'
		  GROUP BY est.wYearMth
	   )
	   INSERT INTO @sRtn (	wDataType,
						wYearMth,
						wAmount
					 )
	   SELECT
		  'COMMISSION',
		  s.wYearMth,
		  ISNULL(c.wAllAgent_CommOrg, 0)
	   FROM #sYearMthDefault s
	   LEFT JOIN cteCommAmt c ON c.wYearMth = s.wYearMth

	   --EXPENSE-----
	   ;
	   WITH cteAllSettleTran AS (
		 SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp, wGuid FROM dbo.eSettleTran AS est WITH (NOLOCK)
		 UNION ALL
		 SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wSettleLineGrp, wGuid FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArchSettleTran = 'Y'
	   ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wPoint, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wCurrCode, wProcessType, wTranType 
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wPoint, wExpense, wGuid, wAgentCodeIn, wSettleTranNo, wCurrCode, wProcessType, wTranType  
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
	   ), cteExpAmt AS
	   (
		  SELECT
			 esttr.wYearMth,
			 (SUM((CASE WHEN estds.wPoint = 0 THEN (estds.wExpense / smefr.wFxRateDivide) WHEN estds.wPoint < 0 THEN ((estds.wPoint * -1) / smefr.wFxRateDivide) ELSE 0 END)) / 10000) AS wExpAmt
		  FROM cteAllSettleTran esttr
		  INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK) ON esttr.wGuid = estds.wGuid
													   AND estds.wAgentCodeIn = esttr.wAgentCodeIn
													   AND estds.wSettleTranNo = esttr.wSettleTranNo
		  LEFT JOIN #sMthEndFxRate smefr ON smefr.wCurrCode = estds.wCurrCode
									 AND smefr.wToCurrCode = 'HKD'
		  WHERE esttr.wYearMth
			   BETWEEN @sLastSixYearMth AND @pYearMth
			   AND esttr.wStatus <> 'X'
			   AND esttr.wSettleLineGrp = ''
			   AND esttr.wAgentCodeIn = @pAgentCodeIn
			   AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			   AND estds.wTranType = 'H_PointExpDtl'
		  GROUP BY esttr.wYearMth
	   )
	   INSERT INTO @sRtn (	wDataType,
						wYearMth,
						wAmount
					 )
	   SELECT
		  'EXPENSE',
		  s.wYearMth,
		  ISNULL(c.wExpAmt, 0)
	   FROM #sYearMthDefault s
	   LEFT JOIN cteExpAmt c ON c.wYearMth = s.wYearMth;

    END;


    SELECT * FROM @sRtn sr;

    IF OBJECT_ID('tempdb..#sMthEndFxRate') IS NOT NULL
	   DROP TABLE #sMthEndFxRate;
    IF OBJECT_ID('tempdb..#sYearMthDefault') IS NOT NULL
	   DROP TABLE #sYearMthDefault;

END;
GO
