SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetFoodDrinkBalSummary_V2] (
	/*	
		exec [spq].[GetFoodDrinkBalSummary_V2] '201510', '1000010180'
		exec [spq].[GetFoodDrinkBalSummary_V2] '201510', '2800023698'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sLatestGuid VARCHAR(30)

	SELECT @sLatestGuid = MAX(esttr.wGuid)
	FROM dbo.eSettleTran_TryRun esttr
	WHERE esttr.wAgentCodeIn = @pAgentCodeIn
		AND esttr.wYearMth = @pYearMth

	/*
	-- edmx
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
		cast(0 AS NUMERIC(22, 4)) AS wPhilips_TWD,
		cast(0 AS NUMERIC(22, 4)) AS wAust_AUD,
		cast(0 AS NUMERIC(22, 4)) AS wAust_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wAust_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wKorea_KRW,
		cast(0 AS NUMERIC(22, 4)) AS wKorea_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wVietnam_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wVietnam_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wCambodia_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wCambodia_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wCambodia_USD

	RETURN;
	--*/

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

	----------------------------------------------------------------------
	-- Transform and insert point data in temp table
	
	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran_TryRun VARCHAR(1);

	SET @sTable = 'eSettleTran_TryRun';
	SET @sDateTime = CONCAT(@pYearMth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran_TryRun OUTPUT;
							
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
	SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_TWD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY,
		sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wVietnam_HKD,
		sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wVietnam_CNY,
		sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wCambodia_HKD,
		sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wCambodia_CNY,
		sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) AS wCambodia_USD
	FROM cteAllSettleTran_TryRun esttr
	INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	WHERE esttr.wYearMth = @pYearMth
		AND esttr.wAgentCodeIn = @pAgentCodeIn
		AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
		AND estds.wTranType = 'H_PointExpDtl'
		AND esttr.wGuid = @sLatestGuid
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
	SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1 
				  ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' AND estds.wPoint = 0 THEN estds.wExpense
				  WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wPhilips_TWD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wKorea_CNY,
		sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wVietnam_HKD,
		sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wVietnam_CNY,
		sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wCambodia_HKD,
		sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wCambodia_CNY,
		sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' AND estds.wPoint = 0 THEN estds.wExpense 
				  WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' AND estds.wPoint < 0 THEN estds.wPoint * -1  
				  ELSE 0 END)) AS wCambodia_USD
	FROM cteAllSettleTran_TryRun esttr
	INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	WHERE esttr.wYearMth = @pYearMth
		AND esttr.wAgentCodeIn = @pAgentCodeIn
		AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
		AND estds.wTranType = 'H_PointExpDtl'
		AND esttr.wGuid = @sLatestGuid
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
	),
	cteAllSettleTran_TryRun AS (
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
			AND esttr.wGuid = @sLatestGuid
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
			AND esttr.wGuid = @sLatestGuid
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
	SELECT cbde.wAgentCodeIn,
		'EXP_REMAIN' AS wProcessType,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'TWD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wPhilips_TWD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wKorea_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'viet01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wVietnam_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'viet01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wVietnam_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'camb01' AND cbde.wCurrCode = 'HKD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wCambodia_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'camb01' AND cbde.wCurrCode = 'CNY' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wCambodia_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'camb01' AND cbde.wCurrCode = 'USD' THEN cbde.wExpense - isnull(cde.wExpense, 0) ELSE 0 END)) AS wCambodia_USD
	FROM cteBeforeDeduceExp cbde WITH (NOLOCK)
	LEFT JOIN cteDeduceExp cde WITH (NOLOCK)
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
			AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
			AND esttr.wGuid = @sLatestGuid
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
			AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT')
			AND estds.wTranType = 'H_PointDeExp'
			AND esttr.wSettleTranNo = estds.wRelateSettleTranNo
			AND esttr.wGuid = @sLatestGuid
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
	SELECT cbde.wAgentCodeIn,
		'POINT_REMAIN' AS wProcessType,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'HKD' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '0' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN cbde.wLocationGrp = 'mac01' AND cbde.wCurrCode = 'CNY' AND cbde.wDrinkGrp = '1' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'PHP' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN cbde.wLocationGrp IN ('philip01', 'philip02') AND cbde.wCurrCode = 'TWD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wPhilips_TWD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'AUD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'aust01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'KRW' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN cbde.wLocationGrp = 'kor01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wKorea_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'viet01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wVietnam_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'viet01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wVietnam_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'camb01' AND cbde.wCurrCode = 'HKD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wCambodia_HKD,
		sum((CASE WHEN cbde.wLocationGrp = 'camb01' AND cbde.wCurrCode = 'CNY' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wCambodia_CNY,
		sum((CASE WHEN cbde.wLocationGrp = 'camb01' AND cbde.wCurrCode = 'USD' THEN cbde.wPoint - ISNULL(cde.wPoint, 0) ELSE 0 END)) AS wCambodia_USD
	FROM cteBeforeDeduceExp cbde WITH (NOLOCK)
	LEFT JOIN cteDeduceExp cde WITH (NOLOCK)
		ON cbde.wAgentCodeIn = cde.wAgentCodeIn
			and cbde.wLocationGrp = cde.wLocationGrp
			AND cbde.wProcessType = cde.wProcessType
			AND cbde.wDrinkGrp = cde.wDrinkGrp
			AND cbde.wCurrCode = cde.wCurrCode
	GROUP BY cbde.wAgentCodeIn
	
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
	FROM #sRtnList WITH (NOLOCK)

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
END
GO
