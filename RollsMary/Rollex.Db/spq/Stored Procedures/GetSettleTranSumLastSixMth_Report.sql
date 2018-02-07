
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
	SET NOCOUNT ON

	DECLARE @sRtn TABLE (
		RowID BIGINT IDENTITY(1,1) NOT NULL,
		wDataType VARCHAR(20),
		wYearMth VARCHAR(6),
		wAmount DECIMAL(18, 4)
	)
	------------------------

	DECLARE @sCurrCodeDedault TABLE (
		wCurrCode VARCHAR(3)
	)
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'HKD' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'CNY' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'PHP' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'AUD' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'KRW' )
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateDivide NUMERIC(12,6),
		wFxRateDaily NUMERIC(12,6),
		wFxRateDivideDaily NUMERIC(12,6)
	)
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,
	       emefr.wToCurrCode ,
	       emefr.wFxRate ,
	       emefr.wFxRateDivide ,
	       emefr.wFxRateDaily ,
	       emefr.wFxRateDivideDaily
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
		
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,emefr.wCurrCode ,1,1,1,1
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
	GROUP BY emefr.wCurrCode

	------------------------

	DECLARE @sLastSixYearMth VARCHAR(6)

	SELECT @sLastSixYearMth = CONVERT(NVARCHAR(6), DATEADD(MONTH, - 6, convert(DATETIME, @pYearMth + '01')), 112)

	DECLARE @sYearMthDefault TABLE (
		wYearMth VARCHAR(6)
	)
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - 6, convert(DATETIME, @pYearMth + '01')), 112) )
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - 5, convert(DATETIME, @pYearMth + '01')), 112) )
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - 4, convert(DATETIME, @pYearMth + '01')), 112) )
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - 3, convert(DATETIME, @pYearMth + '01')), 112) )
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - 2, convert(DATETIME, @pYearMth + '01')), 112) )
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( CONVERT(NVARCHAR(6), DATEADD(MONTH, - 1, convert(DATETIME, @pYearMth + '01')), 112) )
	INSERT INTO @sYearMthDefault ( wYearMth ) VALUES  ( @pYearMth )

	IF (@pTryRunMode = 'Y')
	BEGIN
		--ROLLING-----
		;WITH cteRollingAmt AS (
			SELECT est.wYearMth,
				(ISNULL(SUM((estd.wC_RollOrg / smefr.wFxRateDivide) + (estd.wS_RollOrg / smefr.wFxRateDivide) + (estd.wI_RollOrg / smefr.wFxRateDivide) + (estd.wCI_RollOrg / smefr.wFxRateDivide)), 0)/100000000) AS wAllAgent_RollOrg
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtl_TryRun estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND est.wSettleTranNo = estd.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estd.wCurrCode
				 AND smefr.wToCurrCode = 'HKD'
			WHERE est.wYearMth BETWEEN @sLastSixYearMth AND @pYearMth
				AND est.wStatus <> 'X'
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
			GROUP BY est.wYearMth
		) 
		INSERT INTO @sRtn
		        ( wDataType, wYearMth, wAmount )
		SELECT 'ROLLING', s.wYearMth, ISNULL(c.wAllAgent_RollOrg, 0)
		FROM @sYearMthDefault s 
		LEFT JOIN cteRollingAmt c ON c.wYearMth = s.wYearMth
		
		--COMMISSION-----
		;WITH cteCommAmt AS (
			SELECT est.wYearMth,
				(ISNULL(SUM((estd.wC_CommOrg / smefr.wFxRateDivide) + (estd.wS_CommOrg / smefr.wFxRateDivide) + (estd.wI_CommOrg / smefr.wFxRateDivide) + (estd.wCI_CommOrg / smefr.wFxRateDivide)), 0) / 10000) AS wAllAgent_CommOrg
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtl_TryRun estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND est.wSettleTranNo = estd.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estd.wCurrCode
				 AND smefr.wToCurrCode = 'HKD'
			WHERE est.wYearMth BETWEEN @sLastSixYearMth AND @pYearMth
				AND est.wStatus <> 'X'
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
			GROUP BY est.wYearMth
		)

		INSERT INTO @sRtn
		        ( wDataType, wYearMth, wAmount )
		SELECT 'COMMISSION', s.wYearMth, ISNULL(c.wAllAgent_CommOrg, 0)
		FROM @sYearMthDefault s 
		LEFT JOIN cteCommAmt c ON c.wYearMth = s.wYearMth		
			
		--EXPENSE-----
		;WITH cteExpAmt AS (
			SELECT esttr.wYearMth,
				(SUM((CASE WHEN estds.wPoint = 0 THEN (estds.wExpense / smefr.wFxRateDivide) 
						  WHEN estds.wPoint < 0 THEN ((estds.wPoint * -1)/ smefr.wFxRateDivide) 
						  ELSE 0 END)) / 10000) AS wExpAmt
			FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estds.wCurrCode
				 AND smefr.wToCurrCode = 'HKD'
			WHERE esttr.wYearMth BETWEEN @sLastSixYearMth AND @pYearMth
				AND esttr.wStatus <> 'X'
				AND esttr.wSettleLineGrp = ''
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
				AND estds.wTranType = 'H_PointExpDtl'
			GROUP BY esttr.wYearMth
		)
		INSERT INTO @sRtn
		        ( wDataType, wYearMth, wAmount )
		SELECT 'EXPENSE', s.wYearMth, ISNULL(c.wExpAmt, 0)
		FROM @sYearMthDefault s 
		LEFT JOIN cteExpAmt c ON c.wYearMth = s.wYearMth		
		
	END
	ELSE
	BEGIN
		
		--ROLLING-----
		;WITH cteRollingAmt AS (
			SELECT est.wYearMth,
				(ISNULL(SUM((estd.wC_RollOrg / smefr.wFxRateDivide) + (estd.wS_RollOrg / smefr.wFxRateDivide) + (estd.wI_RollOrg / smefr.wFxRateDivide) + (estd.wCI_RollOrg / smefr.wFxRateDivide)), 0)/100000000) AS wAllAgent_RollOrg
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtl estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND est.wSettleTranNo = estd.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estd.wCurrCode
				 AND smefr.wToCurrCode = 'HKD'
			WHERE est.wYearMth BETWEEN @sLastSixYearMth AND @pYearMth
				AND est.wStatus <> 'X'
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
			GROUP BY est.wYearMth
		) 
		INSERT INTO @sRtn
		        ( wDataType, wYearMth, wAmount )
		SELECT 'ROLLING', s.wYearMth, ISNULL(c.wAllAgent_RollOrg, 0)
		FROM @sYearMthDefault s 
		LEFT JOIN cteRollingAmt c ON c.wYearMth = s.wYearMth
		
		--COMMISSION-----
		;WITH cteCommAmt AS (
			SELECT est.wYearMth,
				(ISNULL(SUM((estd.wC_CommOrg / smefr.wFxRateDivide) + (estd.wS_CommOrg / smefr.wFxRateDivide) + (estd.wI_CommOrg / smefr.wFxRateDivide) + (estd.wCI_CommOrg / smefr.wFxRateDivide)), 0) / 10000) AS wAllAgent_CommOrg
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtl estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND est.wSettleTranNo = estd.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estd.wCurrCode
				 AND smefr.wToCurrCode = 'HKD'
			WHERE est.wYearMth BETWEEN @sLastSixYearMth AND @pYearMth
				AND est.wStatus <> 'X'
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
			GROUP BY est.wYearMth
		)

		INSERT INTO @sRtn
		        ( wDataType, wYearMth, wAmount )
		SELECT 'COMMISSION', s.wYearMth, ISNULL(c.wAllAgent_CommOrg, 0)
		FROM @sYearMthDefault s 
		LEFT JOIN cteCommAmt c ON c.wYearMth = s.wYearMth		
			
		--EXPENSE-----
		;WITH cteExpAmt AS (
			SELECT esttr.wYearMth,
				(SUM((CASE WHEN estds.wPoint = 0 THEN (estds.wExpense / smefr.wFxRateDivide) 
						  WHEN estds.wPoint < 0 THEN ((estds.wPoint * -1)/ smefr.wFxRateDivide) 
						  ELSE 0 END)) / 10000) AS wExpAmt
			FROM dbo.eSettleTran esttr WITH (NOLOCK)
			INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			LEFT JOIN @sMthEndFxRate smefr
				ON smefr.wCurrCode = estds.wCurrCode
				 AND smefr.wToCurrCode = 'HKD'
			WHERE esttr.wYearMth BETWEEN @sLastSixYearMth AND @pYearMth
				AND esttr.wStatus <> 'X'
				AND esttr.wSettleLineGrp = ''
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
				AND estds.wTranType = 'H_PointExpDtl'
			GROUP BY esttr.wYearMth
		)
		INSERT INTO @sRtn
		        ( wDataType, wYearMth, wAmount )
		SELECT 'EXPENSE', s.wYearMth, ISNULL(c.wExpAmt, 0)
		FROM @sYearMthDefault s 
		LEFT JOIN cteExpAmt c ON c.wYearMth = s.wYearMth		
		
	END
	
    
	SELECT * FROM @sRtn sr
END