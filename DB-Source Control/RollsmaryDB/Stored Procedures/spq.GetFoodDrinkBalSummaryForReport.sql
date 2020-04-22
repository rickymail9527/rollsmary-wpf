SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFoodDrinkBalSummaryForReport] (
	/*	
		exec [spq].[GetFoodDrinkBalSummary_V2] '201404', '1000010276'
		exec [spq].[GetFoodDrinkBalSummary_V2] '201405', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1),
			@sUseArcheSettleTran VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;

	SET @sTable = 'eSettleTran';
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT;

	DECLARE @sSettleTranNo VARCHAR(14)

	/*
	-- edmx	--
	SELECT cast(0 AS BIGINT) AS RowID,
		cast('' AS VARCHAR(14)) AS wAgentCodeIn,
		cast('' AS VARCHAR(20)) AS wLocationGrp,
		cast('' AS VARCHAR(20)) AS wProcessType,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_HKD_Share,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_HKD_NonShare,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_CNY_Share,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_CNY_NonShare,
		cast(0 AS NUMERIC(22, 4)) AS wPhilips_PHP,
		cast(0 AS NUMERIC(22, 4)) AS wPhilips_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wPhilips_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wAust_AUD,
		cast(0 AS NUMERIC(22, 4)) AS wAust_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wAust_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wKorea_KRW,
		cast(0 AS NUMERIC(22, 4)) AS wKorea_CNY

	RETURN;
*/

	CREATE TABLE #sRtnList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wProcessType VARCHAR(20),
		wMacau_HKD_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_HKD_NonShare NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_Share NUMERIC(22, 4) DEFAULT(0),
		wMacau_CNY_NonShare NUMERIC(22, 4) DEFAULT(0),
		wPhilips_PHP NUMERIC(22, 4) DEFAULT(0),
		wPhilips_HKD NUMERIC(22, 4) DEFAULT(0),
		wPhilips_CNY NUMERIC(22, 4) DEFAULT(0),
		wAust_AUD NUMERIC(22, 4) DEFAULT(0),
		wAust_HKD NUMERIC(22, 4) DEFAULT(0),
		wAust_CNY NUMERIC(22, 4) DEFAULT(0),
		wKorea_KRW NUMERIC(22, 4) DEFAULT(0),
		wKorea_CNY NUMERIC(22, 4) DEFAULT(0)
		)

	----------------------------------------------------------------------
	-- Transform and insert point data in temp table
	IF @pTryRunMode = 'Y' BEGIN

		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType 
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType 
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		),
		cteAllSettleTran_TryRun AS (
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
		  UNION ALL
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     )
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT estds.wAgentCodeIn,
			estds.wProcessType,
			SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_Share,
			SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_NonShare,
			SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_Share,
			SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_NonShare,
			SUM((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) AS wPhilips_PHP,
			SUM((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_HKD,
			SUM((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wPhilips_CNY,
			SUM((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) AS wAust_AUD,
			SUM((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wAust_HKD,
			SUM((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wAust_CNY,
			SUM((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) AS wKorea_KRW,
			SUM((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY
		FROM cteAllSettleTran_TryRun esttr
		INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType

		----------------------------------------------------------------------
		-- Transform and insert expense data in temp table
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense, wGuid, wSettleTranNo, wTranType
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense, wGuid, wSettleTranNo, wTranType 
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		),
		cteAllSettleTran_TryRun AS (
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
		  UNION ALL
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     )
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_HKD_Share,
		SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_HKD_NonShare,
		SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_CNY_Share,
		SUM((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_CNY_NonShare,
		SUM((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wPhilips_PHP,
		SUM((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wPhilips_HKD,
		SUM((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wPhilips_CNY,
		SUM((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wAust_AUD,
		SUM((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wAust_HKD,
		SUM((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wAust_CNY,
		SUM((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wKorea_KRW,
		SUM((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wKorea_CNY
		FROM cteAllSettleTran_TryRun esttr
		INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType
		
		----------------------------------------------------------------------
		-- EXP_REMAIN
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wExpense, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo 
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wExpense, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo  
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
		  UNION ALL
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     ), cteBeforeDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wExpense) AS wExpense
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
				AND estds.wTranType = 'H_PointExpDtl'
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		), cteDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wExpense) AS wExpense
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
				AND estds.wTranType = 'H_PointDeExp'
				AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		)
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT cbde.wAgentCodeIn,
			'EXP_REMAIN' AS wProcessType,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_PHP,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_HKD,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_CNY
		FROM cteBeforeDeduceExp cbde
		LEFT JOIN cteDeduceExp cde
			ON cbde.wAgentCodeIn = cde.wAgentCodeIn
				and cbde.wLocationGrp = cde.wLocationGrp
				AND cbde.wProcessType = cde.wProcessType
				AND cbde.wDrinkGrp = cde.wDrinkGrp
				AND cbde.wCurrCode = cde.wCurrCode
		GROUP BY cbde.wAgentCodeIn

		----------------------------------------------------------------------
		-- POINT_REMAIN
		;WITH cteAllSettleTranDtlSum_TryRun AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wPoint, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo 
			FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wPoint, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo  
			FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArcheSettleTran_TryRun = 'Y'
		), cteAllSettleTran_TryRun AS (
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
		  UNION ALL
		  SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK) WHERE @sUseArcheSettleTran_TryRun = 'Y'
	     ), cteBeforeDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wPoint) AS wPoint
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
				AND estds.wTranType = 'H_PointExpDtl'
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		), cteDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wPoint) AS wPoint
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
				AND estds.wTranType = 'H_PointDeExp'
				AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		)
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT cbde.wAgentCodeIn,
			'POINT_REMAIN' AS wProcessType,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_PHP,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_HKD,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_CNY
		FROM cteBeforeDeduceExp cbde
		LEFT JOIN cteDeduceExp cde
			ON cbde.wAgentCodeIn = cde.wAgentCodeIn
				and cbde.wLocationGrp = cde.wLocationGrp
				AND cbde.wProcessType = cde.wProcessType
				AND cbde.wDrinkGrp = cde.wDrinkGrp
				AND cbde.wCurrCode = cde.wCurrCode
		GROUP BY cbde.wAgentCodeIn

	END
	ELSE
	BEGIN

		WITH cteAllSettleTran AS (
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran AS est WITH (NOLOCK)
			UNION ALL
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArcheSettleTran = 'Y'
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType 
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType 
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		)
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT estds.wAgentCodeIn,
			estds.wProcessType,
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
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY
		FROM cteAllSettleTran esttr
		INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType

		----------------------------------------------------------------------
		-- Transform and insert expense data in temp table
		;WITH cteAllSettleTran AS (
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran AS est WITH (NOLOCK)
			UNION ALL
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArcheSettleTran = 'Y'
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense, wGuid, wSettleTranNo, wTranType
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense, wGuid, wSettleTranNo, wTranType 
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		)
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT estds.wAgentCodeIn,
			estds.wProcessType,
			sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_Share,
			sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_NonShare,
			sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_Share,
			sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_NonShare,
			sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) AS wPhilips_PHP,
			sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wPhilips_HKD,
			sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wPhilips_CNY,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wKorea_CNY
		FROM cteAllSettleTran esttr
		INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
			ON esttr.wGuid = estds.wGuid
				AND estds.wAgentCodeIn = esttr.wAgentCodeIn
				AND estds.wSettleTranNo = esttr.wSettleTranNo
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType
		
		----------------------------------------------------------------------
		-- EXP_REMAIN
		;WITH cteAllSettleTran AS (
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran AS est WITH (NOLOCK)
			UNION ALL
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArcheSettleTran = 'Y'
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wExpense, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo 
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wExpense, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo  
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		),
		cteBeforeDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wExpense) AS wExpense
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
				AND estds.wTranType = 'H_PointExpDtl'
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		), cteDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wExpense) AS wExpense
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD')
				AND estds.wTranType = 'H_PointDeExp'
				AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		)
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT cbde.wAgentCodeIn,
			'EXP_REMAIN' AS wProcessType,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_PHP,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_HKD,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_CNY
		FROM cteBeforeDeduceExp cbde
		LEFT JOIN cteDeduceExp cde
			ON cbde.wAgentCodeIn = cde.wAgentCodeIn
				and cbde.wLocationGrp = cde.wLocationGrp
				AND cbde.wProcessType = cde.wProcessType
				AND cbde.wDrinkGrp = cde.wDrinkGrp
				AND cbde.wCurrCode = cde.wCurrCode
		GROUP BY cbde.wAgentCodeIn

		----------------------------------------------------------------------
		-- POINT_REMAIN
		;WITH cteAllSettleTran AS (
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM dbo.eSettleTran AS est WITH (NOLOCK)
			UNION ALL
			SELECT wLocationGrp, wGuid, wAgentCodeIn, wSettleTranNo, wYearMth FROM arch.vwSettleTran AS vst WITH (NOLOCK) WHERE @sUseArcheSettleTran = 'Y'
		), cteAllSettleTranDtlSum AS (
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wPoint, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo 
			FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wProcessType, wDrinkGrp, wCurrCode, wPoint, wGuid, wSettleTranNo, wTranType, wRelateSettleTranNo  
			FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
		),
		cteBeforeDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wPoint) AS wPoint
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
				AND estds.wTranType = 'H_PointExpDtl'
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		), cteDeduceExp AS (
			SELECT estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode,
				SUM(estds.wPoint) AS wPoint
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
				AND estds.wTranType = 'H_PointDeExp'
				AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
			GROUP BY estds.wAgentCodeIn,
				esttr.wLocationGrp,
				estds.wProcessType,
				estds.wDrinkGrp,
				estds.wCurrCode
		)
		INSERT INTO #sRtnList
		(
			wAgentCodeIn,
			wProcessType,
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
			wKorea_CNY
		)
		SELECT cbde.wAgentCodeIn,
			'POINT_REMAIN' AS wProcessType,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_Share,
			sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_PHP,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_HKD,
			sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_CNY
		FROM cteBeforeDeduceExp cbde
		LEFT JOIN cteDeduceExp cde
			ON cbde.wAgentCodeIn = cde.wAgentCodeIn
				and cbde.wLocationGrp = cde.wLocationGrp
				AND cbde.wProcessType = cde.wProcessType
				AND cbde.wDrinkGrp = cde.wDrinkGrp
				AND cbde.wCurrCode = cde.wCurrCode
		GROUP BY cbde.wAgentCodeIn
	END
	
	----------------------------------------------------------------------
	-- Output result set
	SELECT RowID,
		wAgentCodeIn,
	    '' AS wLocationGrp,
	    wProcessType,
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
	    wKorea_CNY
	FROM #sRtnList

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
END

GO
