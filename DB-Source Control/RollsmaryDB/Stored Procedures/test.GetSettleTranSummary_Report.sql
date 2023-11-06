SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetSettleTranSummary_Report] (
	/*	
	版面:糧單->第一部分
		2019-08-14 OP#32688 UE糧單(佣金單 - 業績概況)添加轉碼 ***h***
		2019-09-04 23:17:22 Fix UE糧單 OP#32688 轉碼跟spq.GetMthEndRpt_V2下線收益 Logic 不一致的Bug: 1.要用wCurrCodeLocal 2.wLocationGrp='mac01'才用w?_RollOrg否則用w?_Roll ***s***
		2019-09-05 10:08:31 UE糧單 轉碼用wCommSettleCurrCode  &  w?_RollOrg(最終決定改spq.GetMthEndRpt_V2下線收益跟第一部分) ***s***

		exec [spq].[GetSettleTranSummary_Report] '201808', '2300029879','N'
		exec [spq].[GetSettleTranSummary_Report] '201601', '4000029818','Y'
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
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

		SET @sTable = 'eSettleTran';
		SET @sDateTime = @pYearMth + '01';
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
		AND NOT EXISTS (SELECT 1 FROM dbo.eMthEndFxRate AS m WHERE m.wCurrCode = emefr.wCurrCode AND wFxRateDaily = 1 AND wFxRateDivideDaily = 1) -- 5-6-2023 David
	GROUP BY emefr.wCurrCode

	-------
	CREATE TABLE #sTempRecordList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wMacau_HKD_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_WynnShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_WynnShare NUMERIC(22, 4) DEFAULT(0),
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
		wVietnam_USD NUMERIC(22, 4) DEFAULT(0),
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
		wMacau_HKD_WynnShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_WynnShare NUMERIC(22, 4) DEFAULT(0),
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
		wVietnam_USD NUMERIC(22, 4) DEFAULT(0),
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
		wMacau_HKD_WynnShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_WynnShare NUMERIC(22, 4) DEFAULT(0),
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
		wVietnam_USD NUMERIC(22, 4) DEFAULT(0),
		wCambodia_HKD NUMERIC(22, 4) DEFAULT(0),
		wCambodia_CNY NUMERIC(22, 4) DEFAULT(0),
		wCambodia_USD NUMERIC(22, 4) DEFAULT(0)
		)


		SELECT * FROM @sMthEndFxRate AS smefr;

	-------

	---------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		--------------------
		--2019-08-14 OP#32688 UE糧單(佣金單 - 業績概況)添加轉碼
		--2019-09-04 23:17:22 Fix UE糧單 OP#32688 轉碼跟spq.GetMthEndRpt_V2下線收益 Logic 不一致的Bug: 1.要用wCurrCodeLocal 2.wLocationGrp='mac01'才用w?_RollOrg否則用w?_Roll
		--2019-09-05 10:08:31 最終決定改spq.GetMthEndRpt_V2下線收益,用wCommSettleCurrCode  &  w?_RollOrg
	   ;WITH cteSettleTranDtl AS (
	     SELECT wCurrCode = estd.wCommSettleCurrCode, --estd.wCurrCodeLocal AS wCurrCode,
				wComm = (estd.wC_RollOrg + estd.wS_RollOrg + estd.wI_RollOrg + estd.wCI_RollOrg + estd.wMI_RollOrg)
			     --wComm = (CASE WHEN estd.wLocationGrp='mac01' THEN estd.wC_RollOrg + estd.wS_RollOrg + estd.wI_RollOrg + estd.wCI_RollOrg + estd.wMI_RollOrg
							 -- ELSE estd.wC_Roll + estd.wS_Roll + estd.wI_Roll + estd.wCI_Roll + estd.wMI_Roll END) 
            FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
	        WHERE estd.wYearMth = @pYearMth
			AND estd.wSettleLineGrp = ''
			AND estd.wAgentCodeIn = @pAgentCodeIn
			AND estd.wTranType = 'D'
			AND estd.wIsRewards = 'N'
		UNION ALL
	    SELECT  wCurrCode = vstd.wCommSettleCurrCode ,
				wComm = (vstd.wC_RollOrg + vstd.wS_RollOrg + vstd.wI_RollOrg + vstd.wCI_RollOrg + vstd.wMI_RollOrg)
				--vstd.wCurrCodeLocal AS wCurrCode,
				--wComm = (CASE WHEN vstd.wLocationGrp='mac01' THEN  vstd.wC_RollOrg + vstd.wS_RollOrg + vstd.wI_RollOrg + vstd.wCI_RollOrg + vstd.wMI_RollOrg
				--		ELSE vstd.wC_Roll + vstd.wS_Roll + vstd.wI_Roll + vstd.wCI_Roll + vstd.wMI_Roll END)
            FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
		    WHERE vstd.wYearMth = @pYearMth
			AND vstd.wSettleLineGrp = ''
			AND vstd.wAgentCodeIn = @pAgentCodeIn
			AND vstd.wTranType = 'D'
			AND vstd.wIsRewards = 'N'
	   ),
	    cteRoll AS (
		   SELECT  estdtr.wCurrCode AS wCurrCode,SUM(ISNULL(estdtr.wComm,0)) AS wComm 
            FROM cteSettleTranDtl estdtr 
			GROUP BY estdtr.wCurrCode
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'Roll', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpr.wComm, 0), ISNULL(cpr.wComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteRoll cpr ON cpr.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'
		------------------------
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
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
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
			LEFT JOIN cteAllSettleTranDtlSum_TryRun castds
				ON castds.wRelateKey = estds.wRelateKey
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			AND castds.wProcessType <> 'CUR_COMM_REWARDS'
			AND castds.RowID <> estds.RowID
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
		SELECT 'PAIDCOMM', cccd.wCurrCode, IIF(cpc.wCurrCode IN ('AUD','KRW') AND ISNULL(cpc.wPaidComm,0) < 0,smefr.wFxRateDivideDaily,smefr.wFxRateDivide), ISNULL(cpc.wPaidComm, 0), ISNULL(cpc.wPaidComm, 0) / (IIF(cpc.wCurrCode IN ('AUD','KRW') AND ISNULL(cpc.wPaidComm,0) < 0,smefr.wFxRateDivideDaily,smefr.wFxRateDivide)) --OP#24462, AUD和KRW 是正數用月Rate,負數用日Rate
		FROM @sCurrCodeDedault cccd
		LEFT JOIN ctePaidComm cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran_TryRun AS (
		  SELECT wCurrCode, wDrinkToNextMonth, wAgentCodeIn, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
		  UNION ALL
		  SELECT wCurrCode, wDrinkToNextMonth, wAgentCodeIn, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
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
		--------------------
	END
	ELSE
	BEGIN
		--------------------
		--2019-08-14 OP#32688 UE糧單(佣金單 - 業績概況)添加轉碼
		--2019-09-04 23:17:22 Fix UE糧單 OP#32688 轉碼跟spq.GetMthEndRpt_V2下線收益 Logic 不一致的Bug: 1.要用wCurrCodeLocal 2.wLocationGrp='mac01'才用w?_RollOrg否則用w?_Roll
		--2019-09-05 10:08:31 最終決定改spq.GetMthEndRpt_V2下線收益,用wCommSettleCurrCode  &  w?_RollOrg
	   ;WITH cteSettleTranDtl AS (
	     SELECT 
				wCurrCode = estd.wCommSettleCurrCode,
				wComm = (estd.wC_RollOrg + estd.wS_RollOrg + estd.wI_RollOrg + estd.wCI_RollOrg + estd.wMI_RollOrg)
				-- estd.wCurrCodeLocal AS wCurrCode,
			     --wComm = (CASE WHEN estd.wLocationGrp='mac01' THEN estd.wC_RollOrg + estd.wS_RollOrg + estd.wI_RollOrg + estd.wCI_RollOrg + estd.wMI_RollOrg
							 -- ELSE estd.wC_Roll + estd.wS_Roll + estd.wI_Roll + estd.wCI_Roll + estd.wMI_Roll END) 
            FROM dbo.eSettleTranDtl AS estd WITH (nolock)
	        WHERE estd.wYearMth = @pYearMth
			AND estd.wSettleLineGrp = ''
			AND estd.wAgentCodeIn = @pAgentCodeIn
			AND estd.wTranType = 'D'
			AND estd.wIsRewards = 'N'
		UNION ALL
	    SELECT 
				wCurrCode = vstd.wCommSettleCurrCode,
				wComm = (vstd.wC_RollOrg + vstd.wS_RollOrg + vstd.wI_RollOrg + vstd.wCI_RollOrg + vstd.wMI_RollOrg)
				--vstd.wCurrCodeLocal AS wCurrCode,
				--wComm = (CASE WHEN vstd.wLocationGrp='mac01' THEN  vstd.wC_RollOrg + vstd.wS_RollOrg + vstd.wI_RollOrg + vstd.wCI_RollOrg + vstd.wMI_RollOrg
				--		ELSE vstd.wC_Roll + vstd.wS_Roll + vstd.wI_Roll + vstd.wCI_Roll + vstd.wMI_Roll END)
            FROM arch.vwSettleTranDtl AS vstd WITH (nolock)
		    WHERE vstd.wYearMth = @pYearMth
			AND vstd.wSettleLineGrp = ''
			AND vstd.wAgentCodeIn = @pAgentCodeIn
			AND vstd.wTranType = 'D'
			AND vstd.wIsRewards = 'N'
	   ),
	    cteRoll AS (
		   SELECT  estdtr.wCurrCode AS wCurrCode,SUM(ISNULL(estdtr.wComm,0)) AS wComm 
            FROM cteSettleTranDtl estdtr 
			GROUP BY estdtr.wCurrCode
		)
		INSERT INTO @sRtn
		        ( wDataType ,
		          wCurrCode ,
		          wFxRate ,
		          wAmount ,
		          wAmountHKD
		        )
		SELECT 'Roll', cccd.wCurrCode, smefr.wFxRateDivide, ISNULL(cpr.wComm, 0), ISNULL(cpr.wComm, 0) / smefr.wFxRateDivide
		FROM @sCurrCodeDedault cccd
		LEFT JOIN cteRoll cpr ON cpr.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'
		------------------------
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
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wCurrCode, wComm, wAgentCodeIn, wSettleTranNo, wGuid, wTranType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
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
			SELECT wYearMth, wAgentCodeIn, wSettleTranNo, wStatus, wGuid FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
	     ), cteAllSettleTranDtlSum AS (
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wRelatekey FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wProcessType, wCurrCode, wExpense, wAgentCodeIn, wSettleTranNo, wGuid, wTranType, wRelatekey FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArchSettleTran = 'Y'
		), ctePenalty AS (
			SELECT estds.wCurrCode, SUM(ISNULL(estds.wExpense, 0)) AS wPenatly
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum castds
				ON castds.wRelateKey = estds.wRelateKey
			WHERE est.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYearMth
			AND est.wStatus <> 'X'
			AND estds.wProcessType = 'PENALTY'
			AND castds.wProcessType <> 'CUR_COMM_REWARDS'
			AND castds.RowID <> estds.RowID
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
		SELECT 'PAIDCOMM', cccd.wCurrCode, IIF(cpc.wCurrCode IN ('AUD','KRW') AND ISNULL(cpc.wPaidComm,0) < 0,smefr.wFxRateDivideDaily,smefr.wFxRateDivide), ISNULL(cpc.wPaidComm, 0), ISNULL(cpc.wPaidComm, 0) / (IIF(cpc.wCurrCode IN ('AUD','KRW') AND ISNULL(cpc.wPaidComm,0) < 0,smefr.wFxRateDivideDaily,smefr.wFxRateDivide)) --OP#24462, AUD和KRW 是正數用月Rate,負數用日Rate
		FROM @sCurrCodeDedault cccd
		LEFT JOIN ctePaidComm cpc ON cpc.wCurrCode = cccd.wCurrCode
		LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD'

		--------------------
		;WITH cteAllSettleTran AS (
			SELECT wYearMth, wAgentCodeIn, wStatus, wCurrCode, wDrinkToNextMonth FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wYearMth, wAgentCodeIn, wStatus, wCurrCode, wDrinkToNextMonth FROM arch.vwSettleTran AS vst WHERE @sUseArchSettleTran = 'Y'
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
			wMacau_HKD_WynnShare,
			wMacau_HKD_NonShare,
			wMacau_CNY_Share,
			wMacau_CNY_WynnShare,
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
			wVietnam_USD,
			wCambodia_HKD,
			wCambodia_CNY,
			wCambodia_USD
		FROM #sSettleTranDtlSumPointExpDtl
		WHERE wDataType = 'GrandTotal'
	
		UNION ALL
	
		SELECT wAgentCodeIn,
			wMacau_HKD_Share,
			wMacau_HKD_WynnShare,
			wMacau_HKD_NonShare,
			wMacau_CNY_Share,
			wMacau_CNY_WynnShare,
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
			wVietnam_USD,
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
		wMacau_HKD_WynnShare,
		wMacau_HKD_NonShare,
		wMacau_CNY_Share,
		wMacau_CNY_WynnShare,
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
		wVietnam_USD,
		wCambodia_HKD,
		wCambodia_CNY,
		wCambodia_USD
	)
	SELECT cpgts.wAgentCodeIn ,
		SUM(cpgts.wMacau_HKD_Share) AS wMacau_HKD_Share,
		SUM(cpgts.wMacau_HKD_WynnShare) AS wMacau_HKD_WynnShare,
		SUM(cpgts.wMacau_HKD_NonShare) AS wMacau_HKD_NonShare,
		SUM(cpgts.wMacau_CNY_Share) AS wMacau_CNY_Share,
		SUM(cpgts.wMacau_CNY_WynnShare) AS wMacau_CNY_WynnShare,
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
		SUM(cpgts.wVietnam_USD) AS wVietnam_USD,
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
										 + CASE WHEN wMacau_HKD_WynnShare < 0 THEN wMacau_HKD_WynnShare ELSE 0 END
										 + CASE WHEN wMacau_HKD_NonShare < 0 THEN wMacau_HKD_NonShare ELSE 0 END
										 + CASE WHEN wPhilips_HKD < 0 THEN wPhilips_HKD ELSE 0 END
										 + CASE WHEN wAust_HKD < 0 THEN wAust_HKD ELSE 0 END
										 + CASE WHEN strl.wVietnam_HKD < 0 THEN wVietnam_HKD ELSE 0 END
										 + CASE WHEN strl.wCambodia_HKD < 0 THEN wCambodia_HKD ELSE 0 END
										 ) AS wExpense  FROM #sTempRecordList strl
		UNION ALL
		SELECT 'CNY' AS wCurrCode, SUM(CASE WHEN wMacau_CNY_Share < 0 THEN wMacau_CNY_Share ELSE 0 END
										 + CASE WHEN wMacau_CNY_WynnShare < 0 THEN wMacau_CNY_WynnShare ELSE 0 END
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
	LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = cccd.wCurrCode AND smefr.wToCurrCode = 'HKD';
    
	-- M特批佣金 ----------------------------
	--2018-10-22 OP#22639 Feature 優化糧單特批佣金顯示->第一部份分拆[本月] & [上月] 金應收特批佣金差
	DECLARE @sLastMonDay DATE,--
			@sLastMonYearMth VARCHAR(6);---上月
	--取得上月的月份
	SET @sLastMonDay = DATEADD( DAY,-1,@pYearMth + '01');
	SET @sLastMonYearMth = CONVERT(VARCHAR(6),DATEPART(YEAR,@sLastMonDay)) + RIGHT('0'+CONVERT(VARCHAR(2),DATEPART(MONTH,@sLastMonDay)),2);
	--2018-10-25 增加到4個Column: 1.所有單總數 /2.今月保留 /3.本月扣減 /4.本月實得
	IF @pTryRunMode = 'Y'
	BEGIN
		/*
		1.所有單的總數: 上月加本月的所有佣差的總額
		2.今個月保留Hold_Comm
		3.過期(包本月和上月)BF_EXPIRE_COMM & EXPIRE_COMM
		4.本月實得(本月加上月 ) CUR_COMM + BF_COMM

		dbo.eSettleTranIOUSpecialComm wRecType:		BF_COMM/BF_EXPIRE_COMM/CUR_COMM/EXPIRE_COMM/HOLD_COMM
		*/

	 	  --2.今月保留 
		  ;WITH cteLastMonHold AS (
				SELECT 
						 esti.wCurrCode,
						 SUM(esti.wSpecialComm) AS wSpecialComm
					FROM  dbo.eSettleTranIOUSpecialComm_TryRun esti WITH(NOLOCK) 
					WHERE 	
						esti.wAgentCodeIn = @pAgentCodeIn
					AND 
						esti.wYearMth = @pYearMth
					AND 
						esti.wRecType = 'HOLD_COMM'
					GROUP BY esti.wAgentCodeIn,esti.wRecType,esti.wCurrCode	
			)
		  INSERT  INTO @sRtn
					( wDataType ,
					  wCurrCode ,
					  wFxRate ,
					  wAmount ,
					  wAmountHKD
					)
			SELECT 'EXTRACOMM_CUR_HOLD' AS wDateType,
				  cccd.wCurrCode,
				   MAX(smefr.wFxRateDivideDaily) AS wFxRate ,
				  ISNULL(SUM(estig.wSpecialComm),0) AS wAmount,
				  SUM((estig.wSpecialComm) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
				 FROM @sCurrCodeDedault cccd 
				 LEFT JOIN cteLastMonHold estig  on cccd.wCurrCode = estig.wCurrCode  
				 LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = estig.wCurrCode AND smefr.wToCurrCode = 'HKD'
				GROUP BY cccd.wCurrCode
		
		    --3.過期(包本月和上月)_BF_EXPIRE_COMM & EXPIRE_COMM
		    ;WITH cteLastMonHold AS (
				SELECT 
						 esti.wCurrCode,
						 SUM(esti.wSpecialComm) AS wSpecialComm
					FROM  dbo.eSettleTranIOUSpecialComm_TryRun esti WITH(NOLOCK) 
					WHERE 	
						esti.wAgentCodeIn = @pAgentCodeIn
					AND 
						esti.wYearMth = @pYearMth
					AND 
						esti.wRecType IN('BF_EXPIRE_COMM', 'EXPIRE_COMM')
					GROUP BY esti.wAgentCodeIn,esti.wRecType,esti.wCurrCode	
			)
		  INSERT  INTO @sRtn
					( wDataType ,
					  wCurrCode ,
					  wFxRate ,
					  wAmount ,
					  wAmountHKD
					)
			SELECT 'EXTRACOMM_EXPIRE' AS wDateType,
				  cccd.wCurrCode,
				   MAX(smefr.wFxRateDivideDaily) AS wFxRate ,
				  ISNULL(SUM(estig.wSpecialComm),0) AS wAmount,
				  SUM((estig.wSpecialComm) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
				 FROM @sCurrCodeDedault cccd 
				 LEFT JOIN cteLastMonHold estig  on cccd.wCurrCode = estig.wCurrCode  
				 LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = estig.wCurrCode AND smefr.wToCurrCode = 'HKD'
				GROUP BY cccd.wCurrCode

			--4.本月實得(本月加上月 ) CUR_COMM + BF_COMM
			;WITH cteEsti AS (
				SELECT 
					 esti.wCurrCode,
					 SUM(esti.wSpecialComm) AS wSpecialComm
				FROM  dbo.eSettleTranIOUSpecialComm_TryRun esti WITH(NOLOCK) 
				WHERE 	
					esti.wAgentCodeIn = @pAgentCodeIn
				AND 
					esti.wYearMth = @pYearMth
				AND esti.wRecType IN('CUR_COMM', 'BF_COMM')
				GROUP BY  esti.wCurrCode	
			)
		  INSERT  INTO @sRtn
					( wDataType ,
					  wCurrCode ,
					  wFxRate ,
					  wAmount ,
					  wAmountHKD
					)
			SELECT 'EXTRACOMM_COMM' AS wDateType,
				  cccd.wCurrCode,
				   MAX(smefr.wFxRateDivideDaily) AS wFxRate ,
				  ISNULL(SUM(estig.wSpecialComm),0) AS wAmount,
				  SUM((estig.wSpecialComm) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
				 FROM @sCurrCodeDedault cccd  
				 LEFT JOIN cteEsti estig ON cccd.wCurrCode = estig.wCurrCode
				 LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = estig.wCurrCode AND smefr.wToCurrCode = 'HKD'
				GROUP BY cccd.wCurrCode
	END
	ELSE
	BEGIN
		 	  --2.今月保留 
		  ;WITH cteLastMonHold AS (
				SELECT 
						 esti.wCurrCode,
						 SUM(esti.wSpecialComm) AS wSpecialComm
					FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
					WHERE 	
						esti.wAgentCodeIn = @pAgentCodeIn
					AND 
						esti.wYearMth = @pYearMth
					AND 
						esti.wRecType = 'HOLD_COMM'
					GROUP BY esti.wAgentCodeIn,esti.wRecType,esti.wCurrCode	
			)
		  INSERT  INTO @sRtn
					( wDataType ,
					  wCurrCode ,
					  wFxRate ,
					  wAmount ,
					  wAmountHKD
					)
			SELECT 'EXTRACOMM_CUR_HOLD' AS wDateType,
				  cccd.wCurrCode,
				   MAX(smefr.wFxRateDivideDaily) AS wFxRate ,
				  ISNULL(SUM(estig.wSpecialComm),0) AS wAmount,
				  SUM((estig.wSpecialComm) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
				 FROM @sCurrCodeDedault cccd 
				 LEFT JOIN cteLastMonHold estig  on cccd.wCurrCode = estig.wCurrCode  
				 LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = estig.wCurrCode AND smefr.wToCurrCode = 'HKD'
				GROUP BY cccd.wCurrCode
		
		    --3.過期(包本月和上月)_BF_EXPIRE_COMM & EXPIRE_COMM
		    ;WITH cteLastMonHold AS (
				SELECT 
						 esti.wCurrCode,
						 SUM(esti.wSpecialComm) AS wSpecialComm
					FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
					WHERE 	
						esti.wAgentCodeIn = @pAgentCodeIn
					AND 
						esti.wYearMth = @pYearMth
					AND 
						esti.wRecType IN('BF_EXPIRE_COMM', 'EXPIRE_COMM')
					GROUP BY esti.wAgentCodeIn,esti.wRecType,esti.wCurrCode	
			)
		  INSERT  INTO @sRtn
					( wDataType ,
					  wCurrCode ,
					  wFxRate ,
					  wAmount ,
					  wAmountHKD
					)
			SELECT 'EXTRACOMM_EXPIRE' AS wDateType,
				  cccd.wCurrCode,
				   MAX(smefr.wFxRateDivideDaily) AS wFxRate ,
				  ISNULL(SUM(estig.wSpecialComm),0) AS wAmount,
				  SUM((estig.wSpecialComm) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
				 FROM @sCurrCodeDedault cccd 
				 LEFT JOIN cteLastMonHold estig  on cccd.wCurrCode = estig.wCurrCode  
				 LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = estig.wCurrCode AND smefr.wToCurrCode = 'HKD'
				GROUP BY cccd.wCurrCode

			--4.本月實得(本月加上月 ) CUR_COMM + BF_COMM
			;WITH cteEsti AS (
				SELECT 
					 esti.wCurrCode,
					 SUM(esti.wSpecialComm) AS wSpecialComm
				FROM  dbo.eSettleTranIOUSpecialComm esti WITH(NOLOCK) 
				WHERE 	
					esti.wAgentCodeIn = @pAgentCodeIn
				AND 
					esti.wYearMth = @pYearMth
				AND esti.wRecType IN('CUR_COMM', 'BF_COMM')
				GROUP BY  esti.wCurrCode	
			)
		  INSERT  INTO @sRtn
					( wDataType ,
					  wCurrCode ,
					  wFxRate ,
					  wAmount ,
					  wAmountHKD
					)
			SELECT 'EXTRACOMM_COMM' AS wDateType,
				  cccd.wCurrCode,
				   MAX(smefr.wFxRateDivideDaily) AS wFxRate ,
				  ISNULL(SUM(estig.wSpecialComm),0) AS wAmount,
				  SUM((estig.wSpecialComm) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
				 FROM @sCurrCodeDedault cccd  
				 LEFT JOIN cteEsti estig ON cccd.wCurrCode = estig.wCurrCode
				 LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = estig.wCurrCode AND smefr.wToCurrCode = 'HKD'
				GROUP BY cccd.wCurrCode

	END

	--1.所有單的總數: 上月加本月的所有佣差的總額
	;WITH cteAllExtraComm AS (
		SELECT  
               r.wCurrCode,
               MAX(ISNULL(r.wFxRate, 0)) AS wFxRate,
               SUM(ISNULL(r.wAmount, 0)) AS wAmount,
               SUM(ISNULL(r.wAmountHKD, 0)) AS wAmountHKD
			FROM @sRtn AS r
			WHERE r.wDataType IN ('EXTRACOMM_CUR_HOLD', 'EXTRACOMM_EXPIRE', 'EXTRACOMM_COMM')
			GROUP BY r.wCurrCode
	)
	INSERT INTO @sRtn ( wDataType,
	                    wCurrCode,
	                    wFxRate,
	                    wAmount,
	                    wAmountHKD )
		SELECT  'EXTRACOMM_ALL_TOTAL' wDataType,
				a.wCurrCode, 
				a.wFxRate, 
				a.wAmount, 
				a.wAmountHKD
			FROM cteAllExtraComm AS	a

	
	/*
	WITH cteAllSettleTranDtl AS (
			SELECT wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, wS_CommOrgIOUSpecial
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			WHERE @pTryRunMode ='Y' AND estd.wYearMth=@pYearMth AND estd.wAgentCodeIn=@pAgentCodeIn AND estd.wDnAgentCodeIn <> ''
			UNION ALL
			SELECT wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, wS_CommOrgIOUSpecial
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
			WHERE @pTryRunMode ='Y' AND vstd.wYearMth=@pYearMth AND vstd.wAgentCodeIn=@pAgentCodeIn AND vstd.wDnAgentCodeIn <> ''
			UNION ALL 
			SELECT wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, wS_CommOrgIOUSpecial
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			WHERE @pTryRunMode !='Y' AND estd.wYearMth=@pYearMth AND estd.wAgentCodeIn=@pAgentCodeIn AND estd.wDnAgentCodeIn <> ''
			UNION ALL
			SELECT wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, wS_CommOrgIOUSpecial
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock)
			WHERE @pTryRunMode !='Y' AND vstd.wYearMth=@pYearMth AND vstd.wAgentCodeIn=@pAgentCodeIn AND vstd.wDnAgentCodeIn <> ''
		)
    INSERT  INTO @sRtn
            ( wDataType ,
              wCurrCode ,
              wFxRate ,
              wAmount ,
              wAmountHKD
	        )
            SELECT  'EXTRACOMM' AS wDateType ,
                    d.wCurrCode AS wCurrCode ,
                    MAX(ISNULL(smefr.wFxRateDivideDaily,0)) AS wFxRate ,
                    SUM(d.wI_CommOrgIOUSpecial + d.wCI_CommOrgIOUSpecial + d.wS_CommOrgIOUSpecial) AS wAmount ,
                    SUM((d.wI_CommOrgIOUSpecial + d.wCI_CommOrgIOUSpecial + d.wS_CommOrgIOUSpecial) / ISNULL(smefr.wFxRateDivideDaily,0)) AS wAmountHKD
			FROM cteAllSettleTranDtl d
            LEFT JOIN @sMthEndFxRate smefr ON smefr.wCurrCode = d.wCurrCode AND smefr.wToCurrCode = 'HKD'
			GROUP BY d.wCurrCode
		*/
	-------------------------


	SELECT * FROM @sRtn sr

	IF OBJECT_ID('tempdb..#sSettleTranDtlSumPointExpDtl') IS NOT NULL
	DROP TABLE #sSettleTranDtlSumPointExpDtl

	IF OBJECT_ID('tempdb..#sSettleTranDtlSumDeduct') IS NOT NULL
	DROP TABLE #sSettleTranDtlSumDeduct

END

GO
