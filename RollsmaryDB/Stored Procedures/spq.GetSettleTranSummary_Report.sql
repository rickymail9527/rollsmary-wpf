SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranSummary_Report] (
	/*	
		exec [spq].[GetSettleTranSummary_Report] '201510', '1000010180'
		exec [spq].[GetSettleTranSummary_Report] '201601', '4000029818'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON
	---------------
	DECLARE @sRtn TABLE (
		RowID BIGINT IDENTITY(1,1) NOT NULL,
		wDataType VARCHAR(20),
		wCurrCode VARCHAR(3),
		wFxRate DECIMAL(12, 6),
		wAmount DECIMAL(18, 4),
		wAmountHKD DECIMAL(18, 4)
	)
	---------------
	DECLARE @sCurrCodeDedault TABLE (
		wCurrCode VARCHAR(3)
	)
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'HKD' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'CNY' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'PHP' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'AUD' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'KRW' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'TWD' )
	INSERT INTO @sCurrCodeDedault ( wCurrCode ) VALUES  ( 'USD' )
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateDivide NUMERIC(12,6),
		wFxRateDaily NUMERIC(12,6),
		wFxRateDivideDaily NUMERIC(12,6)
	);

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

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
	   FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArch = 'Y'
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
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE';
		
     WITH cteAllMthEndFxRate AS (
	    SELECT wCurrCode, wYearMth, wLineGrp, wType FROM dbo.eMthEndFxRate AS emefr
	    UNION ALL
	    SELECT wCurrCode, wYearMth, wLineGrp, wType FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArch = 'Y'
     ) 
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,emefr.wCurrCode ,1,1,1,1
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
	GROUP BY emefr.wCurrCode

	-------
	CREATE TABLE #sTempRecordList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wMacau_HKD_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_NonShare NUMERIC(22, 4) DEFAULT(0),
		wPhilips_PHP NUMERIC(22, 4) DEFAULT(0),
		wPhilips_HKD NUMERIC(22, 4) DEFAULT(0),
		wPhilips_CNY NUMERIC(22, 4) DEFAULT(0),
		wPhilips_TWD NUMERIC(22, 4) DEFAULT(0), 
		wAust_AUD NUMERIC(22, 4) DEFAULT(0),
		wAust_HKD NUMERIC(22, 4) DEFAULT(0),
		wAust_CNY NUMERIC(22, 4) DEFAULT(0),
		wKorea_KRW NUMERIC(22, 4) DEFAULT(0),
		wKorea_CNY NUMERIC(22, 4) DEFAULT(0),
		wVietnam_HKD NUMERIC(22, 4) DEFAULT(0),
		wVietnam_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_HKD NUMERIC(22, 4) DEFAULT(0),
		wCambodia_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_USD NUMERIC(22, 4) DEFAULT(0)
		)

	CREATE TABLE #sSettleTranDtlSumPointExpDtl (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(20),
		wProcessType VARCHAR(20),
		wDataType VARCHAR(20),
		wMacau_HKD_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_NonShare NUMERIC(22, 4) DEFAULT(0),
		wPhilips_PHP NUMERIC(22, 4) DEFAULT(0),
		wPhilips_HKD NUMERIC(22, 4) DEFAULT(0),
		wPhilips_CNY NUMERIC(22, 4) DEFAULT(0),
		wPhilips_TWD NUMERIC(22, 4) DEFAULT(0),
		wAust_AUD NUMERIC(22, 4) DEFAULT(0),
		wAust_HKD NUMERIC(22, 4) DEFAULT(0),
		wAust_CNY NUMERIC(22, 4) DEFAULT(0),
		wKorea_KRW NUMERIC(22, 4) DEFAULT(0),
		wKorea_CNY NUMERIC(22, 4) DEFAULT(0),
		wVietnam_HKD NUMERIC(22, 4) DEFAULT(0),
		wVietnam_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_HKD NUMERIC(22, 4) DEFAULT(0),
		wCambodia_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_USD NUMERIC(22, 4) DEFAULT(0)
		)

	CREATE TABLE #sSettleTranDtlSumDeduct (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wProcessType NVARCHAR(20),
		wDataType VARCHAR(20),
		wCurrCode VARCHAR(3),
		wSettleCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wIsCardExp CHAR(1),
		wMacau_HKD_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_NonShare NUMERIC(22, 4) DEFAULT(0),
		wPhilips_PHP NUMERIC(22, 4) DEFAULT(0),
		wPhilips_HKD NUMERIC(22, 4) DEFAULT(0),
		wPhilips_CNY NUMERIC(22, 4) DEFAULT(0),
		wPhilips_TWD NUMERIC(22, 4) DEFAULT(0),
		wAust_AUD NUMERIC(22, 4) DEFAULT(0),
		wAust_HKD NUMERIC(22, 4) DEFAULT(0),
		wAust_CNY NUMERIC(22, 4) DEFAULT(0),
		wKorea_KRW NUMERIC(22, 4) DEFAULT(0),
		wKorea_CNY NUMERIC(22, 4) DEFAULT(0),
		wVietnam_HKD NUMERIC(22, 4) DEFAULT(0),
		wVietnam_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_HKD NUMERIC(22, 4) DEFAULT(0),
		wCambodia_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_USD NUMERIC(22, 4) DEFAULT(0)
		)

	-------

	---------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		--------------------

		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArch = 'Y'
	     ), cteComm AS (
			SELECT estds.wSettleCurrCode AS wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wComm
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Comm'
			GROUP BY estds.wSettleCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'COMM', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wComm, 0), ISNULL(cpc.wComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteComm cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArch = 'Y'
	     ), cteDrinkToCash AS (
			SELECT estds.wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wComm
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'DrinkToCash', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wComm, 0), ISNULL(cpc.wComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteDrinkToCash cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArch = 'Y'
	     ), ctePenalty AS (
			SELECT estds.wCurrCode, SUM(ISNULL(estds.wExpense, 0)) AS wPenatly
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			GROUP BY estds.wCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'PENALTY', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wPenatly, 0), ISNULL(cpc.wPenatly, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN ctePenalty cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArch = 'Y'
	     ), ctePaidComm AS (
			SELECT estds.wSettleCurrCode AS wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wPaidComm
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Paid'
			GROUP BY estds.wSettleCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'PAIDCOMM', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wPaidComm, 0), ISNULL(cpc.wPaidComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN ctePaidComm cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran_TryRun AS (
		  SELECT wCurrCode, wDrinkToNextMonth, wAgentCodeIn, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wCurrCode, wDrinkToNextMonth, wAgentCodeIn, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArch = 'Y'
	     ), cteDrinkRemain AS (
			SELECT est.wCurrCode, SUM(ISNULL(est.wDrinkToNextMonth, 0)) AS wDrinkRemain
			FROM cteAllSettleTran_TryRun est
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			GROUP BY est.wCurrCode
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'DRINKREMAIN', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wDrinkRemain, 0), ISNULL(cpc.wDrinkRemain, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteDrinkRemain cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

	END
	ELSE
	BEGIN
		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		),  cteComm AS (
			SELECT estds.wSettleCurrCode AS wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wComm
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Comm'
			GROUP BY estds.wSettleCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'COMM', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wComm, 0), ISNULL(cpc.wComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteComm cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), cteDrinkToCash AS (
			SELECT estds.wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wComm
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'DrinkToCash', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wComm, 0), ISNULL(cpc.wComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteDrinkToCash cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), ctePenalty AS (
			SELECT estds.wCurrCode, SUM(ISNULL(estds.wExpense, 0)) AS wPenatly
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			GROUP BY estds.wCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'PENALTY', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wPenatly, 0), ISNULL(cpc.wPenatly, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN ctePenalty cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), ctePaidComm AS (
			SELECT estds.wSettleCurrCode AS wCurrCode, SUM(ISNULL(estds.wComm, 0)) AS wPaidComm
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_Paid'
			GROUP BY estds.wSettleCurrCode 
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'PAIDCOMM', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wPaidComm, 0), ISNULL(cpc.wPaidComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN ctePaidComm cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wStatus, wCurrCode, wDrinkToNextMonth FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wStatus, wCurrCode, wDrinkToNextMonth FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
	     ), cteDrinkRemain AS (
			SELECT est.wCurrCode, SUM(ISNULL(est.wDrinkToNextMonth, 0)) AS wDrinkRemain
			FROM cteAllSettleTran est
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			GROUP BY est.wCurrCode
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'DRINKREMAIN', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpc.wDrinkRemain, 0), ISNULL(cpc.wDrinkRemain, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteDrinkRemain cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

	END

	-----
	-- Expense
	INSERT INTO #sSettleTranDtlSumPointExpDtl
	EXEC spq.GetSettleTranDtlSumPointExpDtl_Report @pYearMth, @pAgentCodeIn, @pTryRunMode

	INSERT INTO #sSettleTranDtlSumDeduct
	EXEC spq.GetSettleTranDtlSumDeduct_Report @pYearMth, @pAgentCodeIn, @pTryRunMode

	;WITH ctePointGrandTotalSum
	AS (
		SELECT wAgentCodeIn,
			wMacau_HKD_Share,
			wMacau_HKD_NonShare,
			wMacau_CNY_Share,
			wMacau_CNY_NonShare,
			wPhilips_PHP,
			wPhilips_HKD,
			wPhilips_CNY,
			wPhilips_TWD,
			wAust_AUD,
			wAust_HKD,
			wAust_CNY,
			wKorea_KRW,
			wKorea_CNY,
			wVietnam_HKD,
			wVietnam_CNY,
			wCambodia_HKD,
			wCambodia_CNY,
			wCambodia_USD
		FROM #sSettleTranDtlSumPointExpDtl
		WHERE wDataType = 'GrandTotal'
	
		UNION ALL
	
		SELECT wAgentCodeIn,
			wMacau_HKD_Share,
			wMacau_HKD_NonShare,
			wMacau_CNY_Share,
			wMacau_CNY_NonShare,
			wPhilips_PHP,
			wPhilips_HKD,
			wPhilips_CNY,
			wPhilips_TWD,
			wAust_AUD,
			wAust_HKD,
			wAust_CNY,
			wKorea_KRW,
			wKorea_CNY,
			wVietnam_HKD,
			wVietnam_CNY,
			wCambodia_HKD,
			wCambodia_CNY,
			wCambodia_USD
		FROM #sSettleTranDtlSumDeduct
		WHERE wDataType = 'COMM'
			AND wProcessType = ''
	)
	INSERT INTO #sTempRecordList
	(
		wAgentCodeIn,
		wMacau_HKD_Share,
		wMacau_HKD_NonShare,
		wMacau_CNY_Share,
		wMacau_CNY_NonShare,
		wPhilips_PHP,
		wPhilips_HKD,
		wPhilips_CNY,
		wPhilips_TWD,
		wAust_AUD,
		wAust_HKD,
		wAust_CNY,
		wKorea_KRW,
		wKorea_CNY,
		wVietnam_HKD,
		wVietnam_CNY,
		wCambodia_HKD,
		wCambodia_CNY,
		wCambodia_USD
	)
	SELECT cpgts.wAgentCodeIn ,
		SUM(cpgts.wMacau_HKD_Share) AS wMacau_HKD_Share,
		SUM(cpgts.wMacau_HKD_NonShare) AS wMacau_HKD_NonShare,
		SUM(cpgts.wMacau_CNY_Share) AS wMacau_CNY_Share,
		SUM(cpgts.wMacau_CNY_NonShare)AS wMacau_CNY_NonShare ,
		SUM(cpgts.wPhilips_PHP) AS wPhilips_PHP,
		SUM(cpgts.wPhilips_HKD) AS wPhilips_HKD,
		SUM(cpgts.wPhilips_CNY) AS wPhilips_CNY,
		SUM(cpgts.wPhilips_TWD) AS wPhilips_TWD,
		SUM(cpgts.wAust_AUD) AS wAust_AUD,
		SUM(cpgts.wAust_HKD) AS wAust_HKD,
		SUM(cpgts.wAust_CNY) AS wAust_CNY,
		SUM(cpgts.wKorea_KRW) AS wKorea_KRW,
		SUM(cpgts.wKorea_CNY) AS wKorea_CNY,
		SUM(cpgts.wVietnam_HKD) AS wVietnam_HKD,
		SUM(cpgts.wVietnam_CNY) AS wVietnam_CNY,
		SUM(cpgts.wCambodia_HKD) AS wCambodia_HKD,
		SUM(cpgts.wCambodia_CNY) AS wCambodia_CNY,
		SUM(cpgts.wCambodia_USD) AS wCambodia_USD
	FROM ctePointGrandTotalSum cpgts
	GROUP BY cpgts.wAgentCodeIn
	/*
	IF (@pTryRunMode = 'Y' )
    BEGIN
		;WITH ctePointGrandTotalSum AS (
			SELECT estds.wAgentCodeIn,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_Share,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_NonShare,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_Share,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_NonShare,
					sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) AS wPhilips_PHP,
					sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_HKD,
					sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wPhilips_CNY,
					sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) AS wAust_AUD,
					sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wAust_HKD,
					sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wAust_CNY,
					sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) AS wKorea_KRW,
					sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY,
					sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wVietnam_HKD,
					sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wVietnam_CNY
				FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
				INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
					ON esttr.wGuid = estds.wGuid
						AND estds.wAgentCodeIn = esttr.wAgentCodeIn
						AND estds.wSettleTranNo = esttr.wSettleTranNo
				WHERE esttr.wStatus <> 'X'
					AND esttr.wYearMth = @pYearMth
					AND esttr.wAgentCodeIn = @pAgentCodeIn
					AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					AND estds.wTranType = 'H_PointExpDtl'
				GROUP BY estds.wAgentCodeIn
			----
			UNION ALL
		    SELECT estds.wAgentCodeIn,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense
						  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wVietnam_CNY
				FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
				INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
					ON esttr.wGuid = estds.wGuid
						AND estds.wAgentCodeIn = esttr.wAgentCodeIn
						AND estds.wSettleTranNo = esttr.wSettleTranNo
				WHERE esttr.wStatus <> 'X'
					AND esttr.wYearMth = @pYearMth
					AND esttr.wAgentCodeIn = @pAgentCodeIn
					AND estds.wProcessType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP')
					AND estds.wTranType = 'H_PointExpDtl'
				GROUP BY estds.wAgentCodeIn
			----
			UNION ALL
			--卡消費 需要拎返真正減的大數
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_CNY
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wStatus <> 'X'
				AND estds.wTranType = 'H_PointExpDtl'
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
			GROUP BY estds.wAgentCodeIn

			UNION ALL
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wVietnam_CNY
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wStatus <> 'X'
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp') 
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
			GROUP BY estds.wAgentCodeIn
			
			UNION ALL
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wVietnam_CNY
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN dbo.eSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
				AND est.wStatus <> 'X'
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp') 
				AND estds.wSettleTranNo = estds.wRelateSettleTranNo
				AND estds.wCurrCode = estds.wSettleCurrCode
			GROUP BY estds.wAgentCodeIn

			UNION ALL
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_CNY
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN dbo.eSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
				AND est.wStatus <> 'X'
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp') 
				AND (
						estds.wSettleTranNo <> estds.wRelateSettleTranNo
						OR estds.wCurrCode <> estds.wSettleCurrCode
						)
			GROUP BY estds.wAgentCodeIn
			---
			UNION ALL
			--積分借用
		    SELECT estds.wAgentCodeIn,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) * -1AS wMacau_HKD_NonShare,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
					sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
					sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
					sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
					sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,
					sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
					sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
					sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
					sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
					sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
					sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
				FROM dbo.eSettleTran_TryRun est
				INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
					ON estds.wAgentCodeIn = est.wAgentCodeIn
						AND estds.wSettleTranNo = est.wSettleTranNo
						AND estds.wGuid = est.wGuid
				LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2
					ON estds.wRelateKey = estds2.wRelateKey
						AND estds.wProcessType != estds2.wProcessType
				LEFT JOIN dbo.eSettleTran_TryRun est2
				    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
						AND estds2.wSettleTranNo = est2.wSettleTranNo
						AND estds2.wGuid = est2.wGuid
				WHERE est.wYearMth = @pYearMth
					AND est.wAgentCodeIn = @pAgentCodeIn
					AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					AND est.wStatus <> 'X'
					AND (estds2.wCurrCode <> estds2.wSettleCurrCode OR estds2.wSettleTranNo <> estds2.wRelateSettleTranNo)
					AND estds.wDrinkGrp = estds2.wDrinkGrp
				GROUP BY estds.wAgentCodeIn
			---
			UNION ALL
			--加回借通用分減不通用的數
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_NonShare,
				0 AS wPhilips_PHP,
				0 AS wPhilips_HKD,
				0 AS wPhilips_CNY,
				0 AS wAust_AUD,
				0 AS wAust_HKD,
				0 AS wAust_CNY,
				0 AS wKorea_KRW,
				0 AS wKorea_CNY,
				0 AS wVietnam_HKD,
				0 AS wVietnam_CNY
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN dbo.eSettleTran_TryRun est2
			    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wStatus <> 'X'
				AND estds.wDrinkGrp <> estds2.wDrinkGrp
				AND ISNULL(estds.wRelateKey, '') <> ''
			GROUP BY estds.wAgentCodeIn
		)
		INSERT INTO #sTempRecordList
		(
			wAgentCodeIn,
			wProcessType,
			wDataType,
			wMacau_HKD_Share,
			wMacau_HKD_NonShare,
			wMacau_CNY_Share,
			wMacau_CNY_NonShare,
			wPhilips_PHP,
			wPhilips_HKD,
			wPhilips_CNY,
			wAust_AUD,
			wAust_HKD,
			wAust_CNY,
			wKorea_KRW,
			wKorea_CNY,
			wVietnam_HKD,
			wVietnam_CNY
		)
		SELECT cpgts.wAgentCodeIn ,
			'',
			'GrandTotal' ,
			SUM(cpgts.wMacau_HKD_Share) AS wMacau_HKD_Share,
			SUM(cpgts.wMacau_HKD_NonShare) AS wMacau_HKD_NonShare,
			SUM(cpgts.wMacau_CNY_Share) AS wMacau_CNY_Share,
			SUM(cpgts.wMacau_CNY_NonShare)AS wMacau_CNY_NonShare ,
			SUM(cpgts.wPhilips_PHP) AS wPhilips_PHP,
			SUM(cpgts.wPhilips_HKD) AS wPhilips_HKD,
			SUM(cpgts.wPhilips_CNY) AS wPhilips_CNY,
			SUM(cpgts.wAust_AUD) AS wAust_AUD,
			SUM(cpgts.wAust_HKD) AS wAust_HKD,
			SUM(cpgts.wAust_CNY) AS wAust_CNY,
			SUM(cpgts.wKorea_KRW) AS wKorea_KRW,
			SUM(cpgts.wKorea_CNY) AS wKorea_CNY,
			SUM(cpgts.wVietnam_HKD) AS wVietnam_HKD,
			SUM(cpgts.wVietnam_CNY) AS wVietnam_CNY
		FROM ctePointGrandTotalSum cpgts
		GROUP BY cpgts.wAgentCodeIn
		
	END
	ELSE
	BEGIN
		;WITH ctePointGrandTotalSum AS (
			SELECT estds.wAgentCodeIn,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_Share,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_NonShare,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_Share,
					sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_NonShare,
					sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) AS wPhilips_PHP,
					sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_HKD,
					sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wPhilips_CNY,
					sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) AS wAust_AUD,
					sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wAust_HKD,
					sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wAust_CNY,
					sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) AS wKorea_KRW,
					sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY,
					sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wVietnam_HKD,
					sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wVietnam_CNY
				FROM dbo.eSettleTran esttr WITH (NOLOCK)
				INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
					ON esttr.wGuid = estds.wGuid
						AND estds.wAgentCodeIn = esttr.wAgentCodeIn
						AND estds.wSettleTranNo = esttr.wSettleTranNo
				WHERE esttr.wStatus <> 'X'
					AND esttr.wYearMth = @pYearMth
					AND esttr.wAgentCodeIn = @pAgentCodeIn
					AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					AND estds.wTranType = 'H_PointExpDtl'
				GROUP BY estds.wAgentCodeIn
			----
			UNION ALL
		    SELECT estds.wAgentCodeIn,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1 
						  ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense
						  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
						  WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
						  ELSE 0 END)) * -1 AS wVietnam_CNY
				FROM dbo.eSettleTran esttr WITH (NOLOCK)
				INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
					ON esttr.wGuid = estds.wGuid
						AND estds.wAgentCodeIn = esttr.wAgentCodeIn
						AND estds.wSettleTranNo = esttr.wSettleTranNo
				WHERE esttr.wStatus <> 'X'
					AND esttr.wYearMth = @pYearMth
					AND esttr.wAgentCodeIn = @pAgentCodeIn
					AND estds.wProcessType IN ('BF_EXP', 'CUR_EXP', 'NEGPOINT_EXP')
					AND estds.wTranType = 'H_PointExpDtl'
				GROUP BY estds.wAgentCodeIn
			----
			UNION ALL
			--卡消費 需要拎返真正減的大數
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_CNY
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wStatus <> 'X'
				AND estds.wTranType = 'H_PointExpDtl'
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
			GROUP BY estds.wAgentCodeIn

			UNION ALL
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wVietnam_CNY
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wStatus <> 'X'
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp') 
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
			GROUP BY estds.wAgentCodeIn
			
			UNION ALL
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN ((estds2.wComm / estds2.wFxRate) + (estds2.wPoint / estds2.wFxRate)) ELSE 0 END)) * -1 AS wVietnam_CNY
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN dbo.eSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
				AND est.wStatus <> 'X'
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp') 
				AND estds.wSettleTranNo = estds.wRelateSettleTranNo
				AND estds.wCurrCode = estds.wSettleCurrCode
			GROUP BY estds.wAgentCodeIn

			UNION ALL
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wExpense ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_PHP,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_HKD,
				SUM((CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wPhilips_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_AUD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wAust_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_KRW,
				SUM((CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wKorea_CNY,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_HKD,
				SUM((CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) * -1 AS wVietnam_CNY
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN dbo.eSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD')
				AND est.wStatus <> 'X'
				AND estds.wTranType IN ('H_PointDeExp', 'H_CommDeExp') 
				AND (
						estds.wSettleTranNo <> estds.wRelateSettleTranNo
						OR estds.wCurrCode <> estds.wSettleCurrCode
						)
			GROUP BY estds.wAgentCodeIn
			---
			UNION ALL
			--積分借用
		    SELECT estds.wAgentCodeIn,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) * -1AS wMacau_HKD_NonShare,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
					sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
					sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
					sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
					sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
					sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,
					sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
					sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
					sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
					sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
					sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
					sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
						+
						(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
				FROM dbo.eSettleTran est
				INNER JOIN dbo.eSettleTranDtlSum estds
					ON estds.wAgentCodeIn = est.wAgentCodeIn
						AND estds.wSettleTranNo = est.wSettleTranNo
						AND estds.wGuid = est.wGuid
				LEFT JOIN dbo.eSettleTranDtlSum estds2
					ON estds.wRelateKey = estds2.wRelateKey
						AND estds.wProcessType != estds2.wProcessType
				LEFT JOIN dbo.eSettleTran est2
				    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
						AND estds2.wSettleTranNo = est2.wSettleTranNo
						AND estds2.wGuid = est2.wGuid
				WHERE est.wYearMth = @pYearMth
					AND est.wAgentCodeIn = @pAgentCodeIn
					AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
					AND est.wStatus <> 'X'
					AND (estds2.wCurrCode <> estds2.wSettleCurrCode OR estds2.wSettleTranNo <> estds2.wRelateSettleTranNo)
					AND estds.wDrinkGrp = estds2.wDrinkGrp
				GROUP BY estds.wAgentCodeIn
			---
			UNION ALL
			--加回借通用分減不通用的數
			SELECT estds.wAgentCodeIn,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_NonShare,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				SUM((CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_NonShare,
				0 AS wPhilips_PHP,
				0 AS wPhilips_HKD,
				0 AS wPhilips_CNY,
				0 AS wAust_AUD,
				0 AS wAust_HKD,
				0 AS wAust_CNY,
				0 AS wKorea_KRW,
				0 AS wKorea_CNY,
				0 AS wVietnam_HKD,
				0 AS wVietnam_CNY
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN dbo.eSettleTran est2
			    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND est.wStatus <> 'X'
				AND estds.wDrinkGrp <> estds2.wDrinkGrp
				AND ISNULL(estds.wRelateKey, '') <> ''
			GROUP BY estds.wAgentCodeIn
		)
		INSERT INTO #sTempRecordList
		(
			wAgentCodeIn,
			wProcessType,
			wDataType,
			wMacau_HKD_Share,
			wMacau_HKD_NonShare,
			wMacau_CNY_Share,
			wMacau_CNY_NonShare,
			wPhilips_PHP,
			wPhilips_HKD,
			wPhilips_CNY,
			wAust_AUD,
			wAust_HKD,
			wAust_CNY,
			wKorea_KRW,
			wKorea_CNY,
			wVietnam_HKD,
			wVietnam_CNY
		)
		SELECT cpgts.wAgentCodeIn ,
			'',
			'GrandTotal' ,
			SUM(cpgts.wMacau_HKD_Share) AS wMacau_HKD_Share,
			SUM(cpgts.wMacau_HKD_NonShare) AS wMacau_HKD_NonShare,
			SUM(cpgts.wMacau_CNY_Share) AS wMacau_CNY_Share,
			SUM(cpgts.wMacau_CNY_NonShare)AS wMacau_CNY_NonShare ,
			SUM(cpgts.wPhilips_PHP) AS wPhilips_PHP,
			SUM(cpgts.wPhilips_HKD) AS wPhilips_HKD,
			SUM(cpgts.wPhilips_CNY) AS wPhilips_CNY,
			SUM(cpgts.wAust_AUD) AS wAust_AUD,
			SUM(cpgts.wAust_HKD) AS wAust_HKD,
			SUM(cpgts.wAust_CNY) AS wAust_CNY,
			SUM(cpgts.wKorea_KRW) AS wKorea_KRW,
			SUM(cpgts.wKorea_CNY) AS wKorea_CNY,
			SUM(cpgts.wVietnam_HKD) AS wVietnam_HKD,
			SUM(cpgts.wVietnam_CNY) AS wVietnam_CNY
		FROM ctePointGrandTotalSum cpgts
		GROUP BY cpgts.wAgentCodeIn
	END
	*/
	------
	--Expense amount
	;WITH cteExp AS (
		SELECT 'HKD' AS wCurrCode, SUM(CASE WHEN wMacau_HKD_Share < 0 THEN wMacau_HKD_Share ELSE 0 END
										 + CASE WHEN wMacau_HKD_NonShare < 0 THEN wMacau_HKD_NonShare ELSE 0 END
										 + CASE WHEN wPhilips_HKD < 0 THEN wPhilips_HKD ELSE 0 END
										 + CASE WHEN wAust_HKD < 0 THEN wAust_HKD ELSE 0 END
										 + CASE WHEN strl.wVietnam_HKD < 0 THEN wVietnam_HKD ELSE 0 END
										 + CASE WHEN strl.wCambodia_HKD < 0 THEN wCambodia_HKD ELSE 0 END
										 ) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'CNY' AS wCurrCode, SUM(CASE WHEN wMacau_CNY_Share < 0 THEN wMacau_CNY_Share ELSE 0 END
										 + CASE WHEN wMacau_CNY_NonShare < 0 THEN wMacau_CNY_NonShare ELSE 0 END
										 + CASE WHEN wPhilips_CNY < 0 THEN wPhilips_CNY ELSE 0 END
										 + CASE WHEN wAust_CNY < 0 THEN wAust_CNY ELSE 0 END
										 + CASE WHEN wKorea_CNY < 0 THEN wKorea_CNY ELSE 0 END
										 + CASE WHEN strl.wVietnam_CNY < 0 THEN wVietnam_CNY ELSE 0 END
										 + CASE WHEN strl.wCambodia_CNY < 0 THEN wCambodia_CNY ELSE 0 END
										 ) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'PHP' AS wCurrCode, SUM(CASE WHEN wPhilips_PHP < 0 THEN wPhilips_PHP ELSE 0 END) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'AUD' AS wCurrCode, SUM(CASE WHEN wAust_AUD < 0 THEN wAust_AUD ELSE 0 END) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'KRW' AS wCurrCode, SUM(CASE WHEN wKorea_KRW < 0 THEN wKorea_KRW ELSE 0 END) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'TWD' AS wCurrCode, SUM(CASE WHEN wPhilips_TWD < 0 THEN wPhilips_TWD ELSE 0 END) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'USD' AS wCurrCode, SUM(CASE WHEN wCambodia_USD < 0 THEN wCambodia_USD ELSE 0 END) AS wExpense  FROM #sTempRecordList strl
	)
	INSERT INTO @sRtn
	        ( wDataType ,
	          wCurrCode ,
	          wFxRate ,
	          wAmount ,
	          wAmountHKD
	        )
	SELECT 'EXP', cccd.wCurrCode, smefr.wFxRateDivideDaily, ISNULL(cpc.wExpense, 0) * -1, (ISNULL(cpc.wExpense, 0) * -1) / smefr.wFxRateDivideDaily
	FROM @sCurrCodeDedault cccd
	LEFT JOIN cteExp cpc ON cpc.wCurrCode = cccd.wCurrCode
	LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'
    

	SELECT * FROM @sRtn sr

	IF OBJECT_ID('tempdb..#sSettleTranDtlSumPointExpDtl') IS NOT NULL
	DROP TABLE #sSettleTranDtlSumPointExpDtl

	IF OBJECT_ID('tempdb..#sSettleTranDtlSumDeduct') IS NOT NULL
	DROP TABLE #sSettleTranDtlSumDeduct

END
GO
