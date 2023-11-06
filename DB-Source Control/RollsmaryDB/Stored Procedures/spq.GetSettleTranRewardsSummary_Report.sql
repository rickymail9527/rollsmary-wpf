SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSettleTranRewardsSummary_Report] (
	/*	
		exec [spq].[GetSettleTranRewardsSummary_Report] '201510', '1000010180'
		exec [spq].[GetSettleTranRewardsSummary_Report] '201601', '4000029818'
		exec [spq].[GetSettleTranRewardsSummary_Report] '201601', '4000029818'　,'Y'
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchMthEndFxRate VARCHAR(1),
				@sUseArchSettleTran_TryRun VARCHAR(1),
				@sUseArchSettleTran VARCHAR(1);

		SET @sTable = 'eMthEndFxRate';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchMthEndFxRate OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = CONCAT(@pYearMth, '01');
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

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
	    SELECT wCurrCode, wYearMth, wLineGrp, wType FROM arch.vwMthEndFxRate AS vmefr WHERE @sUseArchMthEndFxRate = 'Y'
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

	---------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		--------------------

		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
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
			SELECT RowID, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wProcessType, wRelateKey FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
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
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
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

		-- Expense
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wSettleCurrCode, wCurrCode, wComm, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wProcessType, wRelateKey FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wCurrCode, wComm, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wProcessType, wRelateKey FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
			SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
			UNION ALL
			SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	     ), cteRelList AS (
			SELECT wRelateKey
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'CUR_COMM_REWARDS'
		), cteCurExp AS (
			SELECT estds.wCurrCode, SUM(ISNULL(wExpense, 0)) AS wExpense
			FROM cteAllSettleTranDtlSum_TryRun estds
			INNER JOIN cteRelList crl
				ON crl.wRelateKey = estds.wRelateKey
			WHERE estds.wProcessType IN ('CUR_EXP', 'CUR_EXP_CARD')
			GROUP BY estds.wCurrCode
		)
		INSERT INTO @sRtn
	        ( wDataType ,
	          wCurrCode ,
	          wFxRate ,
	          wAmount ,
	          wAmountHKD
	        )
		SELECT 'EXP', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cce.wExpense, 0), ISNULL(cce.wExpense, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteCurExp cce ON cce.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		--OP#42456, 月結加入額外支出
		INSERT INTO @sRtn
		( 
			wDataType ,
			wCurrCode ,
			wFxRate ,
			wAmount ,
			wAmountHKD
		)
		SELECT 'ADDITIONALFEE', estds.wCurrCode, estds.wFxRate, SUM(ISNULL(estds.wExpense, 0)), SUM(ISNULL(estds.wExpense * estds.wFxRate, 0))
		FROM dbo.eSettleTran_TryRun est
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_CommDeAddFee'
			AND estds.wProcessType = 'ADDITIONAL_FEE'
		GROUP BY estds.wCurrCode, estds.wFxRate

	END
	ELSE
	BEGIN
		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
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
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wRelateKey FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wRelateKey FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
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
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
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

		-- Expense
		;WITH cteAllSettleTranDtlSum AS (
			SELECT RowID, wSettleCurrCode, wCurrCode, wComm, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wProcessType, wRelateKey FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wSettleCurrCode, wCurrCode, wComm, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wProcessType, wRelateKey FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		), cteAllSettleTran AS (
			SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS esttr
			UNION ALL
			SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vsttr WHERE @sUseArchSettleTran = 'Y'
	     ), cteRelList AS (
			SELECT wRelateKey
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'CUR_COMM_REWARDS'
		), cteCurExp AS (
			SELECT estds.wCurrCode, SUM(ISNULL(wExpense, 0)) AS wExpense
			FROM cteAllSettleTranDtlSum estds
			INNER JOIN cteRelList crl
				ON crl.wRelateKey = estds.wRelateKey
			WHERE estds.wProcessType IN ('CUR_EXP', 'CUR_EXP_CARD')
			GROUP BY estds.wCurrCode
		)
		INSERT INTO @sRtn
	        ( wDataType ,
	          wCurrCode ,
	          wFxRate ,
	          wAmount ,
	          wAmountHKD
	        )
		SELECT 'EXP', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cce.wExpense, 0), ISNULL(cce.wExpense, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteCurExp cce ON cce.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		--OP#42456, 月結加入額外支出
		INSERT INTO @sRtn
		( 
			wDataType ,
			wCurrCode ,
			wFxRate ,
			wAmount ,
			wAmountHKD
		)
		SELECT 'ADDITIONALFEE', estds.wCurrCode, estds.wFxRate, SUM(ISNULL(estds.wExpense, 0)), SUM(ISNULL(estds.wExpense * estds.wFxRate, 0))
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wTranType = 'H_CommDeAddFee'
			AND estds.wProcessType = 'ADDITIONAL_FEE'
		GROUP BY estds.wCurrCode, estds.wFxRate
		--------------------
	END

	
	SELECT * FROM @sRtn sr

END

GO
