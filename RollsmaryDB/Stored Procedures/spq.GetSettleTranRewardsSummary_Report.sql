SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranRewardsSummary_Report] (
	/*	
		exec [spq].[GetSettleTranRewardsSummary_Report] '201510', '1000010180'
		exec [spq].[GetSettleTranRewardsSummary_Report] '201601', '4000029818'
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

	--for dbml
	--SELECT * FROM @sRtn; RETURN;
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
			AND estds.wTranType = 'H_Comm_Rewards'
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
			SELECT RowID, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wProcessType, wRelateKey FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wProcessType, wRelateKey FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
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
			LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			AND estds2.wProcessType = 'CUR_COMM_REWARDS'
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
			AND estds.wTranType = 'H_Paid_Rewards'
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
			AND estds.wTranType = 'H_Comm_Rewards'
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
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wRelateKey FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wRelateKey FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArch = 'Y'
		), ctePenalty AS (
			SELECT estds.wCurrCode, SUM(ISNULL(estds.wExpense, 0)) AS wPenatly
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN dbo.eSettleTranDtlSum estds2
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			AND estds2.wProcessType = 'CUR_COMM_REWARDS'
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
			AND estds.wTranType = 'H_Paid_Rewards'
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

	END

	-----
	-- Expense
	INSERT INTO #sSettleTranDtlSumDeduct
	EXEC spq.GetSettleTranDtlSumDeduct_Report @pYearMth, @pAgentCodeIn, @pTryRunMode, 'zh-TW', 'Y'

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
