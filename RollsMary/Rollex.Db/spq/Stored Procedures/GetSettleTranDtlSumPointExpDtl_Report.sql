
CREATE PROCEDURE [spq].[GetSettleTranDtlSumPointExpDtl_Report] (
	/*	
		exec [spq].[GetSettleTranDtlSumPointExpDtl_Report] '201404', '1000010276'
		exec [spq].[GetSettleTranDtlSumPointExpDtl_Report] '201601', '4000029818'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1)= 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sSettleTranNo VARCHAR(14)

	/*
	-- edmx
	SELECT cast(0 AS BIGINT) AS RowID,
		cast('' AS VARCHAR(14)) AS wAgentCodeIn,
		cast('' AS VARCHAR(20)) AS wLocationGrp,
		cast('' AS VARCHAR(20)) AS wProcessType,
		cast('' AS VARCHAR(20)) AS wDataType,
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
		cast(0 AS NUMERIC(22, 4)) AS wKorea_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wVietnam_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wVietnam_CNY

	RETURN;
	--*/

	CREATE TABLE #sRtnList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wProcessType VARCHAR(20),
		wDataType VARCHAR(20),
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
		wKorea_CNY NUMERIC(22, 4) DEFAULT(0),
		wVietnam_HKD NUMERIC(22, 4) DEFAULT(0),
		wVietnam_CNY NUMERIC(22, 4) DEFAULT(0)
		)

	----------------------------------------------------------------------
	-- Transform and insert point data in temp table
	if @pTryRunMode = 'Y' 
	BEGIN
		--'BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT'
		INSERT INTO #sRtnList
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
		SELECT estds.wAgentCodeIn,
			estds.wProcessType,
			'POINT',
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
			AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType

		----------------------------------------------------------------------
		-- Transform and insert expense data in temp table
		INSERT INTO #sRtnList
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
		SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		'EXP',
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
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType

		----------------------------------------------------------------------
		-- Transform and insert expense data in temp table
		INSERT INTO #sRtnList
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
		SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		'EXP',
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
			AND estds.wProcessType IN ('BPOINT_EXP')
			AND estds.wTranType = 'H_PointDeExp'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType	
	END
	ELSE
	BEGIN

		INSERT INTO #sRtnList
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
		SELECT estds.wAgentCodeIn,
			estds.wProcessType,
			'POINT',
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
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType

		----------------------------------------------------------------------
		-- Transform and insert expense data in temp table
		INSERT INTO #sRtnList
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
		SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		'EXP',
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
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'NEGPOINT_EXP')
			AND estds.wTranType = 'H_PointExpDtl'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType

		----------------------------------------------------------------------
		-- Transform and insert expense data in temp table
		INSERT INTO #sRtnList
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
		SELECT estds.wAgentCodeIn,
		estds.wProcessType,
		'EXP',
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
		WHERE esttr.wYearMth = @pYearMth
			AND esttr.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BPOINT_EXP')
			AND estds.wTranType = 'H_PointDeExp'
		GROUP BY estds.wAgentCodeIn,
			estds.wProcessType
	END
	
	----------------------------------------------------------------------
	-- Sub_Total_Point
	INSERT INTO #sRtnList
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
	SELECT wAgentCodeIn ,
           '',
           'Sub_Total_Point' ,
           sum(wMacau_HKD_Share),
           sum(wMacau_HKD_NonShare),
           sum(wMacau_CNY_Share),
           sum(wMacau_CNY_NonShare),
           sum(wPhilips_PHP),
           sum(wPhilips_HKD),
           sum(wPhilips_CNY),
           sum(wAust_AUD),
           sum(wAust_HKD),
           sum(wAust_CNY),
           sum(wKorea_KRW),
           sum(wKorea_CNY),
           sum(wVietnam_HKD),
           sum(wVietnam_CNY)
	FROM #sRtnList
	WHERE wDataType = 'POINT'
	GROUP BY wAgentCodeIn

	-- Sub_Total_Exp
	INSERT INTO #sRtnList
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
	SELECT wAgentCodeIn ,
           '',
           'Sub_Total_Exp' ,
           sum(wMacau_HKD_Share),
           sum(wMacau_HKD_NonShare),
           sum(wMacau_CNY_Share),
           sum(wMacau_CNY_NonShare),
           sum(wPhilips_PHP),
           sum(wPhilips_HKD),
           sum(wPhilips_CNY),
           sum(wAust_AUD),
           sum(wAust_HKD),
           sum(wAust_CNY),
           sum(wKorea_KRW),
           sum(wKorea_CNY),
           sum(wVietnam_HKD),
           sum(wVietnam_CNY)
	FROM #sRtnList
	WHERE wDataType = 'EXP'
	GROUP BY wAgentCodeIn

	-- GrandTotal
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
					AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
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
					AND estds.wProcessType IN ('BPOINT_EXP')
					AND estds.wTranType = 'H_PointDeExp'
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
					AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
					AND est.wStatus <> 'X'
					AND (
							estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
							OR estds2.wCurrCode <> estds2.wSettleCurrCode
							OR estds.wDrinkGrp <> estds2.wDrinkGrp
							)
					AND ISNULL(estds.wRelateKey, '') <> ''
				GROUP BY estds.wAgentCodeIn
			---
		)
		INSERT INTO #sRtnList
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
			SUM(ISNULL(cpgts.wMacau_HKD_Share, 0)) AS wMacau_HKD_Share,
			SUM(ISNULL(cpgts.wMacau_HKD_NonShare, 0)) AS wMacau_HKD_NonShare,
			SUM(ISNULL(cpgts.wMacau_CNY_Share, 0)) AS wMacau_CNY_Share,
			SUM(ISNULL(cpgts.wMacau_CNY_NonShare, 0))AS wMacau_CNY_NonShare ,
			SUM(ISNULL(cpgts.wPhilips_PHP, 0)) AS wPhilips_PHP,
			SUM(ISNULL(cpgts.wPhilips_HKD, 0)) AS wPhilips_HKD,
			SUM(ISNULL(cpgts.wPhilips_CNY, 0)) AS wPhilips_CNY,
			SUM(ISNULL(cpgts.wAust_AUD, 0)) AS wAust_AUD,
			SUM(ISNULL(cpgts.wAust_HKD, 0)) AS wAust_HKD,
			SUM(ISNULL(cpgts.wAust_CNY, 0)) AS wAust_CNY,
			SUM(ISNULL(cpgts.wKorea_KRW, 0)) AS wKorea_KRW,
			SUM(ISNULL(cpgts.wKorea_CNY, 0)) AS wKorea_CNY,
			SUM(ISNULL(cpgts.wVietnam_HKD, 0)) AS wVietnam_HKD,
			SUM(ISNULL(cpgts.wVietnam_CNY, 0)) AS wVietnam_CNY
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
					AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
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
					AND estds.wProcessType IN ('BPOINT_EXP')
					AND estds.wTranType = 'H_PointDeExp'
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
					AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_TELB_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
					AND est.wStatus <> 'X'
					AND (
							estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
							OR estds2.wCurrCode <> estds2.wSettleCurrCode
							OR estds.wDrinkGrp <> estds2.wDrinkGrp
							)
					AND ISNULL(estds.wRelateKey, '') <> ''
				GROUP BY estds.wAgentCodeIn
			---
		)
		INSERT INTO #sRtnList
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
			SUM(ISNULL(cpgts.wMacau_HKD_Share, 0)) AS wMacau_HKD_Share,
			SUM(ISNULL(cpgts.wMacau_HKD_NonShare, 0)) AS wMacau_HKD_NonShare,
			SUM(ISNULL(cpgts.wMacau_CNY_Share, 0)) AS wMacau_CNY_Share,
			SUM(ISNULL(cpgts.wMacau_CNY_NonShare, 0))AS wMacau_CNY_NonShare ,
			SUM(ISNULL(cpgts.wPhilips_PHP, 0)) AS wPhilips_PHP,
			SUM(ISNULL(cpgts.wPhilips_HKD, 0)) AS wPhilips_HKD,
			SUM(ISNULL(cpgts.wPhilips_CNY, 0)) AS wPhilips_CNY,
			SUM(ISNULL(cpgts.wAust_AUD, 0)) AS wAust_AUD,
			SUM(ISNULL(cpgts.wAust_HKD, 0)) AS wAust_HKD,
			SUM(ISNULL(cpgts.wAust_CNY, 0)) AS wAust_CNY,
			SUM(ISNULL(cpgts.wKorea_KRW, 0)) AS wKorea_KRW,
			SUM(ISNULL(cpgts.wKorea_CNY, 0)) AS wKorea_CNY,
			SUM(ISNULL(cpgts.wVietnam_HKD, 0)) AS wVietnam_HKD,
			SUM(ISNULL(cpgts.wVietnam_CNY, 0)) AS wVietnam_CNY
		FROM ctePointGrandTotalSum cpgts
		GROUP BY cpgts.wAgentCodeIn
	END
    
	----------------------------------------------------------------------
	-- Output result set
	SELECT RowID,
		wAgentCodeIn,
	    '' AS wLocationGrp,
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
	FROM #sRtnList

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
END