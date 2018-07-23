SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetFoodDrinkBalSummary] (
	/*	
		exec test.GetFoodDrinkBalSummary '201404', '1000010276'
		exec test.GetFoodDrinkBalSummary '201405', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sSettleTranNo VARCHAR(14)

	--/*
	-- edmx
	SELECT cast(0 AS BIGINT) AS RowID,
		cast('' AS VARCHAR(14)) AS wAgentCodeIn,
		cast('' AS VARCHAR(20)) AS wProcessType,
		cast('' AS VARCHAR(15)) AS wLocationGrp,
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
	--*/

	CREATE TABLE #sRtnList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wLocationGrp VARCHAR(15),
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
	INSERT INTO #sRtnList
	(
	    wAgentCodeIn,
	    wLocationGrp,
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
		esttr.wLocationGrp,
		estds.wProcessType,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wPoint ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND esttr.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND esttr.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND esttr.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN wLocationGrp = 'aust01' AND esttr.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND esttr.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND esttr.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN wLocationGrp = 'kor01' AND esttr.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN wLocationGrp = 'kor01' AND esttr.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) AS wKorea_CNY
	FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
	INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	WHERE esttr.wYearMth = @pYearMth
		AND esttr.wAgentCodeIn = @pAgentCodeIn
		AND estds.wProcessType IN ('BONUS_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'POINT_REMAIN')
	GROUP BY estds.wAgentCodeIn,
		esttr.wLocationGrp,
		estds.wProcessType

	----------------------------------------------------------------------
	-- Transform and insert expense data in temp table
	INSERT INTO #sRtnList
	(
	    wAgentCodeIn,
	    wLocationGrp,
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
		esttr.wLocationGrp,
		estds.wProcessType,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_HKD_NonShare,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_Share,
		sum((CASE WHEN wLocationGrp = 'mac01' AND esttr.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' THEN estds.wExpense ELSE 0 END)) AS wMacau_CNY_NonShare,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND esttr.wCurrCode = 'PHP' THEN estds.wExpense ELSE 0 END)) AS wPhilips_PHP,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND esttr.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wPhilips_HKD,
		sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND esttr.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wPhilips_CNY,
		sum((CASE WHEN wLocationGrp = 'aust01' AND esttr.wCurrCode = 'AUD' THEN estds.wExpense ELSE 0 END)) AS wAust_AUD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND esttr.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wAust_HKD,
		sum((CASE WHEN wLocationGrp = 'aust01' AND esttr.wCurrCode = 'CNY' THEN estds.wExpense ELSE 0 END)) AS wAust_CNY,
		sum((CASE WHEN wLocationGrp = 'kor01' AND esttr.wCurrCode = 'KRW' THEN estds.wExpense ELSE 0 END)) AS wKorea_KRW,
		sum((CASE WHEN wLocationGrp = 'kor01' AND esttr.wCurrCode = 'HKD' THEN estds.wExpense ELSE 0 END)) AS wKorea_CNY
	FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
	INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
		ON esttr.wGuid = estds.wGuid
			AND estds.wAgentCodeIn = esttr.wAgentCodeIn
			AND estds.wSettleTranNo = esttr.wSettleTranNo
	WHERE esttr.wYearMth = @pYearMth
		AND esttr.wAgentCodeIn = @pAgentCodeIn
		AND estds.wProcessType IN ('BF_EXP', 'BF_EXP_CARD', 'CUR_EXP', 'CUR_EXP_CARD', 'H_ExpRemain')
	GROUP BY estds.wAgentCodeIn,
		esttr.wLocationGrp,
		estds.wProcessType
		
	----------------------------------------------------------------------
	-- Output result set
	SELECT RowID,
		wAgentCodeIn,
	    wLocationGrp,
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
