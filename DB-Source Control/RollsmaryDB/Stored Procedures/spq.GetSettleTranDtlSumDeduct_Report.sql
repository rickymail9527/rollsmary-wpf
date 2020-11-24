SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleTranDtlSumDeduct_Report] (
	/*	
		exec [spq].[GetSettleTranDtlSumDeduct_Report] '201902', ''
		exec [spq].[GetSettleTranDtlSumDeduct_Report] '201601', '3000013387','Y','','N'

		2019-05-04  糧單修改第六部分-> 調配積分的記錄(wDataType == "POINT") 如果那一行的所有金額<1 不SHOW
		(RollsMary.Data.ReportTemplate.ActiveReport.AtRptSalaryStatement_PointExpDtl)
		2019-06-03 糧單修改第六部分-> 加上調配佣金的記錄, 如果那一行的所有金額<1 不SHOW
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1)= 'N', --'Y' is use eSettleTranDtl_TryRun
	@pLang VARCHAR(6) = 'zh-TW',
	@pIsRewards VARCHAR(1) = 'N'
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sSettleTranNo VARCHAR(14)

	DECLARE @sWynnPoint_Special_EffectYearMth VARCHAR(6) = '201902' --OP#25787,[尊華會]糧單layout 修改,新增永利不通用及永利通用分於糧單裡

	SELECT @sWynnPoint_Special_EffectYearMth = ISNULL(wValue,'201902')
	FROM dbo.mSysTable WITH(NOLOCK)
	WHERE wItemCode = 'WYNNPOINT_SPECIAL_EFFECTYEARMTH'

	/*
	-- dbml
	SELECT cast(0 AS BIGINT) AS RowID,
		cast('' AS VARCHAR(14)) AS wAgentCodeIn,
		cast('' AS NVARCHAR(20)) AS wProcessType,
		cast('' AS VARCHAR(20)) AS wDataType,
		cast('' AS VARCHAR(3)) AS wCurrCode,
		cast('' AS VARCHAR(3)) AS wSettleCurrCode,
		cast(0 AS NUMERIC(12, 6)) AS wFxRate,
		cast('N' AS CHAR(1)) AS wIsCardExp,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_HKD_Share,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_HKD_WynnShare,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_HKD_NonShare,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_CNY_Share,
		cast(0 AS NUMERIC(22, 4)) AS wMacau_CNY_WynnShare,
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
		cast(0 AS NUMERIC(22, 4)) AS wVietnam_USD,
		cast(0 AS NUMERIC(22, 4)) AS wCambodia_HKD,
		cast(0 AS NUMERIC(22, 4)) AS wCambodia_CNY,
		cast(0 AS NUMERIC(22, 4)) AS wCambodia_USD

	RETURN;
	--*/

	CREATE TABLE #sRtnList (
		RowID BIGINT IDENTITY(1, 1) NOT NULL,
		wAgentCodeIn VARCHAR(14),
		wProcessType NVARCHAR(20),
		wDataType VARCHAR(20),
		wCurrCode VARCHAR(3),
		wSettleCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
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

	CREATE TABLE #ProcessTypeList (
		
		wFieldName VARCHAR(30),
		wProcessType NVARCHAR(100)
	)

	INSERT INTO #ProcessTypeList (wFieldName, wProcessType)
	SELECT wFieldName, wValue FROM dbo.mRptLang 
		WHERE  wLang = @pLang 
		AND wType ='AtRptSalaryStatement_PointExp'
		AND wFieldName IN ('txtDiscountPoints','txtDispatchPoints','txtExpiredMthPoint','txtExpiredPoints','txtExpiredTelebPoint','txtDispatchCommission')

	DECLARE @txtDiscountPoints NVARCHAR(50), @txtDispatchPoints NVARCHAR(50),@txtExpiredMthPoint NVARCHAR(50),@txtExpiredPoints NVARCHAR(50),@txtExpiredTelebPoint NVARCHAR(50),@txtDispatchCommission NVARCHAR(50)
	SELECT @txtDiscountPoints = wProcessType FROM #ProcessTypeList WHERE wFieldName = 'txtDiscountPoints'
	SELECT @txtDispatchPoints = wProcessType FROM #ProcessTypeList WHERE wFieldName = 'txtDispatchPoints'
	SELECT @txtExpiredMthPoint = wProcessType FROM #ProcessTypeList WHERE wFieldName = 'txtExpiredMthPoint'
	SELECT @txtExpiredPoints = wProcessType FROM #ProcessTypeList WHERE wFieldName = 'txtExpiredPoints'
	SELECT @txtExpiredTelebPoint = wProcessType FROM #ProcessTypeList WHERE wFieldName = 'txtExpiredTelebPoint'
	SELECT @txtDispatchCommission = wProcessType FROM #ProcessTypeList WHERE wFieldName = 'txtDispatchCommission'

	IF(@pYearMth < @sWynnPoint_Special_EffectYearMth)
	BEGIN
		----------------------------------------------------------------------
		-- Transform and insert point data in temp table
		if @pTryRunMode = 'Y' 
		BEGIN
			----------------------------------------------------------------------
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配佣金' , -- wProcessType - varchar(20)
					  @txtDispatchCommission,
					  'COMM' , -- wDataType - varchar(20)
					  '',
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)
			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different currency in same location)
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND estds2.wSettleTranNo = estds2.wRelateSettleTranNo
				AND estds2.wCurrCode <> estds2.wSettleCurrCode
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey

			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different location)
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD ,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND (estds2.wSettleTranNo <> estds2.wRelateSettleTranNo)
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			----------------------------------------------------------------------

			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode, 
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY  ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配積分' , -- wProcessType - varchar(20)
					  @txtDispatchPoints,
					  'POINT' , -- wDataType - varchar(20)
					  '', 
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)

			----------------------------------------------------------------------
			-- Transform and insert Point deduct data in temp table (Different currency, Different location, Different Drink Group)
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'POINT',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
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
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
				+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND (
					estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
					OR estds2.wCurrCode <> estds2.wSettleCurrCode
					OR estds.wDrinkGrp <> estds2.wDrinkGrp
					OR estds.wProcessType = 'BF_WYNN_POINT'
					)
				AND ISNULL(estds2.wRelateKey, '') <> ''
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			ORDER BY ISNULL(estds2.wRelateKey, '')

			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'積分折現',
				@txtDiscountPoints,
				'POINT_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr													
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期電投積分
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期電投積分',
				@txtExpiredTelebPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)														
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_TELB_POINT', 'CUR_TELB_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期月息積分
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期月息積分',
				@txtExpiredMthPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr													
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('MTHINT_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期積分
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期積分',
				@txtExpiredPoints,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr													
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD ,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) AS wAust_AUD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn,
				estds.wProcessType
		END
		ELSE
		BEGIN
			----------------------------------------------------------------------
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配佣金' , -- wProcessType - varchar(20)
					  @txtDispatchCommission,
					  'COMM' , -- wDataType - varchar(20)
					  '',
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)
			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different currency in same location)
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND estds2.wSettleTranNo = estds2.wRelateSettleTranNo
				AND estds2.wCurrCode <> estds2.wSettleCurrCode
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey

			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different location)
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn 
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND (estds2.wSettleTranNo <> estds2.wRelateSettleTranNo)
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			----------------------------------------------------------------------

			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode, 
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配積分' , -- wProcessType - varchar(20)
					  @txtDispatchPoints,
					  'POINT' , -- wDataType - varchar(20)
					  '', 
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)

			----------------------------------------------------------------------
			-- Transform and insert Point deduct data in temp table (Different currency, Different location, Different Drink Group)
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'POINT',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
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
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND (
					estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
					OR estds2.wCurrCode <> estds2.wSettleCurrCode
					OR estds.wDrinkGrp <> estds2.wDrinkGrp
					OR estds.wProcessType = 'BF_WYNN_POINT'
					)
				AND ISNULL(estds2.wRelateKey, '') <> ''
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			ORDER BY ISNULL(estds2.wRelateKey, '')

			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'積分折現',
				@txtDiscountPoints,
				'POINT_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期電投積分
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期電投積分',
				@txtExpiredTelebPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_TELB_POINT', 'CUR_TELB_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期月息積分
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期月息積分',
				@txtExpiredMthPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('MTHINT_POINT')
			GROUP BY estds.wAgentCodeIn
		
			----------------------------------------------------------------------
			-- 已過期積分
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期積分',
				@txtExpiredPoints,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_POINT')
			GROUP BY estds.wAgentCodeIn
			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) AS wAust_AUD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn,
				estds.wProcessType

		END
	END
	ELSE
	BEGIN --OP#25787,[尊華會]糧單layout 修改,新增永利不通用及永利通用分於糧單裡
		----------------------------------------------------------------------
		-- Transform and insert point data in temp table
		if @pTryRunMode = 'Y' 
		BEGIN
			----------------------------------------------------------------------
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配佣金' , -- wProcessType - varchar(20)
					  @txtDispatchCommission,
					  'COMM' , -- wDataType - varchar(20)
					  '',
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)
			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different currency in same location)
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND estds2.wSettleTranNo = estds2.wRelateSettleTranNo
				AND estds2.wCurrCode <> estds2.wSettleCurrCode
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey

			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different location)
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND (estds2.wSettleTranNo <> estds2.wRelateSettleTranNo)
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			----------------------------------------------------------------------

			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode, 
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY  ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配積分' , -- wProcessType - varchar(20)
					  @txtDispatchPoints,
					  'POINT' , -- wDataType - varchar(20)
					  '', 
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)

			----------------------------------------------------------------------
			-- Transform and insert Point deduct data in temp table (Different currency, Different location, Different Drink Group)
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_WynnShare,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_WynnShare,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'POINT',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum(0
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_WynnShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum(0
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_WynnShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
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
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran_TryRun est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT', 'BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND (
					estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
					OR estds2.wCurrCode <> estds2.wSettleCurrCode
					OR estds.wDrinkGrp <> estds2.wDrinkGrp
					OR estds.wProcessType = 'BF_WYNN_POINT'
					)
				AND ISNULL(estds2.wRelateKey, '') <> ''
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			ORDER BY ISNULL(estds2.wRelateKey, '')

			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'積分折現',
				@txtDiscountPoints,
				'POINT_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr													
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期電投積分
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期電投積分',
				@txtExpiredTelebPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)														
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_TELB_POINT', 'CUR_TELB_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期月息積分
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期月息積分',
				@txtExpiredMthPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr													
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('MTHINT_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期積分
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期積分',
				@txtExpiredPoints,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr													
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum_TryRun AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock)
			),
			cteAllSettleTran_TryRun AS (
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr WITH (NOLOCK)
				 UNION ALL
				 SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_WynnShare ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_WynnShare ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_WynnShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_WynnShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) AS wAust_AUD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wCambodia_USD
			FROM cteAllSettleTran_TryRun esttr
			INNER JOIN cteAllSettleTranDtlSum_TryRun estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn,
				estds.wProcessType
		END
		ELSE
		BEGIN
			----------------------------------------------------------------------
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配佣金' , -- wProcessType - varchar(20)
					  @txtDispatchCommission,
					  'COMM' , -- wDataType - varchar(20)
					  '',
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)
			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different currency in same location)
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND estds2.wSettleTranNo = estds2.wRelateSettleTranNo
				AND estds2.wCurrCode <> estds2.wSettleCurrCode
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey

			----------------------------------------------------------------------
			-- Transform and insert commission deduct data in temp table (Different location)
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wComm, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND ISNULL(estds2.wDrinkGrp, '0') = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wComm ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'AUD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_AUD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'aust01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'KRW' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN est2.wLocationGrp = 'kor01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn 
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND (
						(
							estds.wProcessType IN ('CUR_COMM_REWARDS')
							AND @pIsRewards = 'Y'
							)
						OR (
							estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
							AND @pIsRewards = 'N'
							)
						)
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND estds2.wProcessType NOT IN ('PENALTY')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND (estds2.wSettleTranNo <> estds2.wRelateSettleTranNo)
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			----------------------------------------------------------------------

			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode, 
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
					  --N'調配積分' , -- wProcessType - varchar(20)
					  @txtDispatchPoints,
					  'POINT' , -- wDataType - varchar(20)
					  '', 
					  '',
					  NULL , -- wFxRate - numeric
					  NULL ,
					  NULL , -- wMacau_HKD_Share - numeric
					  NULL , -- wMacau_HKD_NonShare - numeric
					  NULL , -- wMacau_CNY_Share - numeric
					  NULL , -- wMacau_CNY_NonShare - numeric
					  NULL , -- wPhilips_PHP - numeric
					  NULL , -- wPhilips_HKD - numeric
					  NULL , -- wPhilips_CNY - numeric
					  NULL , -- wPhilips_TWD - numeric
					  NULL , -- wAust_AUD - numeric
					  NULL , -- wAust_HKD - numeric
					  NULL , -- wAust_CNY - numeric
					  NULL , -- wKorea_KRW - numeric
					  NULL , -- wKorea_CNY - numeric
					  NULL , -- wVietnam_HKD - numeric
					  NULL , -- wVietnam_CNY - numeric
					  NULL , -- wVietnam_USD - numeric
					  NULL , -- wCambodia_HKD - numeric
					  NULL , -- wCambodia_CNY - numeric
					  NULL  -- wCambodia_USD - numeric
					)

			----------------------------------------------------------------------
			-- Transform and insert Point deduct data in temp table (Different currency, Different location, Different Drink Group)
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wSettleCurrCode, wFxRate, wProcessType, wCurrCode, wDrinkGrp, wPoint, wExpense,
				wSettleTranNo, wGuid, wRelateKey, wRelateSettleTranNo  
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_WynnShare ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_WynnShare ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'POINT',
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wFxRate,
				CASE WHEN estds2.wProcessType IN ('BF_EXP_CARD', 'CUR_EXP_CARD') THEN 'Y' ELSE 'N' END,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum(0
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '0' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_WynnShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'HKD' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wDrinkGrp = '1' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '0' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum(0
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '0' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_WynnShare,
				sum((CASE WHEN est2.wLocationGrp = 'mac01' AND estds2.wCurrCode = 'CNY' AND estds2.wDrinkGrp = '1' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wDrinkGrp = '1' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'PHP' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN est2.wLocationGrp IN ('philip01', 'philip02') AND estds2.wCurrCode = 'TWD' THEN estds2.wExpense * -1  ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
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
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'viet01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'HKD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'CNY' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN est2.wLocationGrp = 'camb01' AND estds2.wCurrCode = 'USD' THEN estds2.wExpense * -1 ELSE 0 END)
					+
					(CASE WHEN est.wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
					AND estds.wGuid = est.wGuid
			LEFT JOIN cteAllSettleTranDtlSum estds2 WITH (NOLOCK)
				ON estds.wRelateKey = estds2.wRelateKey
					AND estds.wProcessType != estds2.wProcessType
			LEFT JOIN cteAllSettleTran est2
				ON estds2.wAgentCodeIn = est2.wAgentCodeIn
					AND estds2.wSettleTranNo = est2.wSettleTranNo
					AND estds2.wGuid = est2.wGuid
			WHERE est.wYearMth = @pYearMth
				AND est.wAgentCodeIn = @pAgentCodeIn
				AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT', 'BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT')
				AND est.wStatus <> 'X'
				AND est2.wStatus <> 'X'
				AND est2.wYearMth = @pYearMth
				AND est2.wAgentCodeIn = @pAgentCodeIn
				AND (
					estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
					OR estds2.wCurrCode <> estds2.wSettleCurrCode
					OR estds.wDrinkGrp <> estds2.wDrinkGrp
					OR estds.wProcessType = 'BF_WYNN_POINT'
					)
				AND ISNULL(estds2.wRelateKey, '') <> ''
			GROUP BY estds.wAgentCodeIn,
				estds2.wFxRate,
				estds2.wProcessType,
				estds2.wCurrCode,
				estds2.wSettleCurrCode,
				estds2.wRelateKey
			ORDER BY ISNULL(estds2.wRelateKey, '')

			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wTranType, wCurrCode, wDrinkGrp, wPoint, wSettleTranNo, wGuid
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'積分折現',
				@txtDiscountPoints,
				'POINT_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期電投積分
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType 
				FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期電投積分',
				@txtExpiredTelebPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_TELB_POINT', 'CUR_TELB_POINT')
			GROUP BY estds.wAgentCodeIn

			----------------------------------------------------------------------
			-- 已過期月息積分
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期月息積分',
				@txtExpiredMthPoint,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('MTHINT_POINT')
			GROUP BY estds.wAgentCodeIn
		
			----------------------------------------------------------------------
			-- 已過期積分
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wPoint, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp,
					  wMacau_HKD_Share ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				--N'已過期積分',
				@txtExpiredPoints,
				'POINT_PointExpire',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '0' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND ISNULL(estds.wDrinkGrp, '0') = '1' THEN estds.wPoint ELSE 0 END)) * -1 AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wPoint ELSE 0 END)) * -1 AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wPoint ELSE 0 END)) * -1 AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)											
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_PointExpire'
				AND estds.wProcessType IN ('BF_POINT')
			GROUP BY estds.wAgentCodeIn
			----------------------------------------------------------------------
			;WITH cteAllSettleTranDtlSum AS (
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM dbo.eSettleTranDtlSum AS estds WITH (nolock)
				UNION ALL
				SELECT RowID, wAgentCodeIn, wCurrCode, wDrinkGrp, wComm, wGuid, wSettleTranNo, wTranType, wProcessType FROM arch.vwSettleTranDtlSum AS vstds WITH (nolock)
			),
			cteAllSettleTran AS (
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran AS est WITH (NOLOCK)
				UNION ALL
				SELECT wLocationGrp, wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran AS vst WITH (NOLOCK)
			)
			INSERT INTO #sRtnList
					( wAgentCodeIn ,
					  wProcessType ,
					  wDataType ,
					  wCurrCode,
					  wSettleCurrCode,
					  wFxRate ,
					  wIsCardExp ,
					  wMacau_HKD_Share ,
					  wMacau_HKD_WynnShare ,
					  wMacau_HKD_NonShare ,
					  wMacau_CNY_Share ,
					  wMacau_CNY_WynnShare ,
					  wMacau_CNY_NonShare ,
					  wPhilips_PHP ,
					  wPhilips_HKD ,
					  wPhilips_CNY ,
					  wPhilips_TWD ,
					  wAust_AUD ,
					  wAust_HKD ,
					  wAust_CNY ,
					  wKorea_KRW ,
					  wKorea_CNY ,
					  wVietnam_HKD ,
					  wVietnam_CNY ,
					  wVietnam_USD,
					  wCambodia_HKD ,
					  wCambodia_CNY ,
					  wCambodia_USD
					)
			SELECT estds.wAgentCodeIn,
				'',
				'COMM_DrinkToCash',
				'',
				'',
				1,
				'N',
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_WynnShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'HKD' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_HKD_NonShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wProcessType NOT IN('BF_WYNN_POINT','BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_Share,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wProcessType IN('BF_WYNN_POINT') THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_WynnShare,
				sum((CASE WHEN wLocationGrp = 'mac01' AND estds.wCurrCode = 'CNY' AND estds.wProcessType IN ('BF_WYNN_NONSHARE_PT','CUR_WYNN_NONSHARE_PT') THEN estds.wComm ELSE 0 END)) AS wMacau_CNY_NonShare,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'PHP' THEN estds.wComm ELSE 0 END)) AS wPhilips_PHP,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wPhilips_HKD,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wPhilips_CNY,
				sum((CASE WHEN wLocationGrp IN ('philip01', 'philip02') AND estds.wCurrCode = 'TWD' THEN estds.wComm ELSE 0 END)) AS wPhilips_TWD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) AS wAust_AUD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wAust_HKD,
				sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wAust_CNY,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) AS wKorea_KRW,
				sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wKorea_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wVietnam_HKD,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wVietnam_CNY,
				sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wVietnam_USD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wCambodia_HKD,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wCambodia_CNY,
				sum((CASE WHEN wLocationGrp = 'camb01' AND estds.wCurrCode = 'USD' THEN estds.wComm ELSE 0 END)) AS wCambodia_USD
			FROM cteAllSettleTran esttr
			INNER JOIN cteAllSettleTranDtlSum estds WITH (NOLOCK)
				ON esttr.wGuid = estds.wGuid
					AND estds.wAgentCodeIn = esttr.wAgentCodeIn
					AND estds.wSettleTranNo = esttr.wSettleTranNo
			WHERE esttr.wStatus <> 'X'
				AND esttr.wYearMth = @pYearMth
				AND esttr.wAgentCodeIn = @pAgentCodeIn
				AND estds.wTranType = 'H_DrinkToCash'
			GROUP BY estds.wAgentCodeIn,
				estds.wProcessType

		END
	END
	
	--2019-05-04  糧單修改第六部分-> 調配積分的記錄(wDataType == "POINT") 如果那一行的所有金額<1 不SHOW
	--2019-06-03 糧單修改第六部分-> 加上調配佣金的記錄wDataType IN('POINT','COMM'), 如果那一行的所有金額<1 不SHOW
	DELETE #sRtnList WHERE wDataType IN('POINT','COMM') AND ISNULL(wCurrCode,'') <> '' AND wMacau_HKD_Share < 1 AND 
		wMacau_HKD_WynnShare < 1 AND 
	    wMacau_HKD_NonShare < 1 AND 
	    wMacau_CNY_Share < 1 AND 
		wMacau_CNY_WynnShare < 1 AND 
	    wMacau_CNY_NonShare < 1 AND 
	    wPhilips_PHP < 1 AND 
	    wPhilips_HKD < 1 AND 
	    wPhilips_CNY < 1 AND 
		wPhilips_TWD < 1 AND 
	    wAust_AUD < 1 AND 
	    wAust_HKD < 1 AND 
	    wAust_CNY < 1 AND 
	    wKorea_KRW < 1 AND 
	    wKorea_CNY < 1 AND 
		wVietnam_HKD < 1 AND 
		wVietnam_CNY < 1 AND 	
		wVietnam_USD < 1 AND 	
		wCambodia_HKD  < 1 AND 
		wCambodia_CNY < 1 AND 
		wCambodia_USD < 1 ;

	----------------------------------------------------------------------
	-- Output result set
	SELECT RowID,
		wAgentCodeIn,
	    wProcessType,
		wDataType,
		wCurrCode,
		wSettleCurrCode,
		wFxRate,
		wIsCardExp,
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
		wCambodia_HKD ,
		wCambodia_CNY ,
		wCambodia_USD
	FROM #sRtnList

	IF OBJECT_ID('tempdb..#sRtnList') IS NOT NULL
		DROP TABLE #sRtnList
	IF OBJECT_ID('tempdb..#ProcessTypeList') IS NOT NULL
		DROP TABLE #ProcessTypeList
		
END



GO
