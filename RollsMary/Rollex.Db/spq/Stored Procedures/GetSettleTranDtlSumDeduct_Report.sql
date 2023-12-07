
CREATE PROCEDURE [spq].[GetSettleTranDtlSumDeduct_Report] (
	/*	
		exec [spq].[GetSettleTranDtlSumDeduct_Report] '201404', '1000010276'
		exec [spq].[GetSettleTranDtlSumDeduct_Report] '201601', '3000013387'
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
		wProcessType NVARCHAR(20),
		wDataType VARCHAR(20),
		wCurrCode VARCHAR(3),
		wSettleCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wIsCardExp CHAR(1),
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
		          N'調配佣金' , -- wProcessType - varchar(20)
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
		          NULL , -- wAust_AUD - numeric
		          NULL , -- wAust_HKD - numeric
		          NULL , -- wAust_CNY - numeric
		          NULL , -- wKorea_KRW - numeric
		          NULL , -- wKorea_CNY - numeric
		          NULL , -- wVietnam_HKD - numeric
		          NULL  -- wVietnam_CNY - numeric
		        )
		----------------------------------------------------------------------
		-- Transform and insert commission deduct data in temp table (Different currency in same location)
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
				(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran_TryRun est WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
			ON estds.wRelateKey = estds2.wRelateKey
				AND estds.wProcessType != estds2.wProcessType
		LEFT JOIN dbo.eSettleTran_TryRun est2 WITH (NOLOCK)
		    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
				AND estds2.wSettleTranNo = est2.wSettleTranNo
				AND estds2.wGuid = est2.wGuid
		WHERE est.wYearMth = @pYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
			AND est2.wYearMth = @pYearMth
			AND est2.wAgentCodeIn = @pAgentCodeIn
			AND estds2.wProcessType NOT IN ('PENALTY')
			AND est.wStatus <> 'X'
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
				(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran_TryRun est WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
			ON estds.wRelateKey = estds2.wRelateKey
				AND estds.wProcessType != estds2.wProcessType
		LEFT JOIN dbo.eSettleTran_TryRun est2 WITH (NOLOCK)
		    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
				AND estds2.wSettleTranNo = est2.wSettleTranNo
				AND estds2.wGuid = est2.wGuid
		WHERE est.wYearMth = @pYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
			AND est2.wYearMth = @pYearMth
			AND est2.wAgentCodeIn = @pAgentCodeIn
			AND estds2.wProcessType NOT IN ('PENALTY')
			AND est.wStatus <> 'X'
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
		          N'調配積分' , -- wProcessType - varchar(20)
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
		          NULL , -- wAust_AUD - numeric
		          NULL , -- wAust_HKD - numeric
		          NULL , -- wAust_CNY - numeric
		          NULL , -- wKorea_KRW - numeric
		          NULL , -- wKorea_CNY - numeric
		          NULL , -- wVietnam_HKD - numeric
		          NULL  -- wVietnam_CNY - numeric
		        )

		----------------------------------------------------------------------
		-- Transform and insert Point deduct data in temp table (Different currency, Different location, Different Drink Group)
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
		FROM dbo.eSettleTran_TryRun est WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		LEFT JOIN dbo.eSettleTranDtlSum_TryRun estds2 WITH (NOLOCK)
			ON estds.wRelateKey = estds2.wRelateKey
				AND estds.wProcessType != estds2.wProcessType
		LEFT JOIN dbo.eSettleTran_TryRun est2 WITH (NOLOCK)
		    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
				AND estds2.wSettleTranNo = est2.wSettleTranNo
				AND estds2.wGuid = est2.wGuid
		WHERE est.wYearMth = @pYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
			AND est.wStatus <> 'X'
			AND est2.wYearMth = @pYearMth
			AND est2.wAgentCodeIn = @pAgentCodeIn
			AND (
				estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
				OR estds2.wCurrCode <> estds2.wSettleCurrCode
				OR estds.wDrinkGrp <> estds2.wDrinkGrp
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		SELECT estds.wAgentCodeIn,
			N'積分折現',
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)														
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		SELECT estds.wAgentCodeIn,
			N'已過期電投積分',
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)														
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		SELECT estds.wAgentCodeIn,
			N'已過期月息積分',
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)														
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)											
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wVietnam_CNY
		FROM dbo.eSettleTran_TryRun esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estds WITH (NOLOCK)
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
		          N'調配佣金' , -- wProcessType - varchar(20)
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
		          NULL , -- wAust_AUD - numeric
		          NULL , -- wAust_HKD - numeric
		          NULL , -- wAust_CNY - numeric
		          NULL , -- wKorea_KRW - numeric
		          NULL , -- wKorea_CNY - numeric
		          NULL , -- wVietnam_HKD - numeric
		          NULL  -- wVietnam_CNY - numeric
		        )
		----------------------------------------------------------------------
		-- Transform and insert commission deduct data in temp table (Different currency in same location)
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
				(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran est WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		LEFT JOIN dbo.eSettleTranDtlSum estds2 WITH (NOLOCK)
			ON estds.wRelateKey = estds2.wRelateKey
				AND estds.wProcessType != estds2.wProcessType
		LEFT JOIN dbo.eSettleTran est2 WITH (NOLOCK)
		    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
				AND estds2.wSettleTranNo = est2.wSettleTranNo
				AND estds2.wGuid = est2.wGuid
		WHERE est.wYearMth = @pYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
			AND est2.wYearMth = @pYearMth
			AND est2.wAgentCodeIn = @pAgentCodeIn
			AND estds2.wProcessType NOT IN ('PENALTY')
			AND est.wStatus <> 'X'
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
				(CASE WHEN est.wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran est WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
			ON estds.wAgentCodeIn = est.wAgentCodeIn 
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		LEFT JOIN dbo.eSettleTranDtlSum estds2 WITH (NOLOCK)
			ON estds.wRelateKey = estds2.wRelateKey
				AND estds.wProcessType != estds2.wProcessType
		LEFT JOIN dbo.eSettleTran est2 WITH (NOLOCK)
		    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
				AND estds2.wSettleTranNo = est2.wSettleTranNo
				AND estds2.wGuid = est2.wGuid
		WHERE est.wYearMth = @pYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('CUR_COMM', 'DRINKTOCASH')
			AND est2.wYearMth = @pYearMth
			AND est2.wAgentCodeIn = @pAgentCodeIn
			AND estds2.wProcessType NOT IN ('PENALTY')
			AND est.wStatus <> 'X'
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
		          N'調配積分' , -- wProcessType - varchar(20)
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
		          NULL , -- wAust_AUD - numeric
		          NULL , -- wAust_HKD - numeric
		          NULL , -- wAust_CNY - numeric
		          NULL , -- wKorea_KRW - numeric
		          NULL , -- wKorea_CNY - numeric
		          NULL , -- wVietnam_HKD - numeric
		          NULL  -- wVietnam_CNY - numeric
		        )

		----------------------------------------------------------------------
		-- Transform and insert Point deduct data in temp table (Different currency, Different location, Different Drink Group)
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
		FROM dbo.eSettleTran est WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
				AND estds.wGuid = est.wGuid
		LEFT JOIN dbo.eSettleTranDtlSum estds2 WITH (NOLOCK)
			ON estds.wRelateKey = estds2.wRelateKey
				AND estds.wProcessType != estds2.wProcessType
		LEFT JOIN dbo.eSettleTran est2 WITH (NOLOCK)
		    ON estds2.wAgentCodeIn = est2.wAgentCodeIn
				AND estds2.wSettleTranNo = est2.wSettleTranNo
				AND estds2.wGuid = est2.wGuid
		WHERE est.wYearMth = @pYearMth
			AND est.wAgentCodeIn = @pAgentCodeIn
			AND estds.wProcessType IN ('BONUS_POINT', 'BF_TELB_POINT', 'MTHINT_POINT', 'BF_POINT', 'CURRENT_POINT', 'CUR_TELB_POINT', 'FREE_POINT')
			AND est.wStatus <> 'X'
			AND est2.wYearMth = @pYearMth
			AND est2.wAgentCodeIn = @pAgentCodeIn
			AND (
				estds2.wSettleTranNo <> estds2.wRelateSettleTranNo
				OR estds2.wCurrCode <> estds2.wSettleCurrCode
				OR estds.wDrinkGrp <> estds2.wDrinkGrp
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		SELECT estds.wAgentCodeIn,
			N'積分折現',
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran esttr WITH (NOLOCK)														
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)											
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		SELECT estds.wAgentCodeIn,
			N'已過期電投積分',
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran esttr WITH (NOLOCK)														
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)											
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
		        )
		SELECT estds.wAgentCodeIn,
			N'已過期月息積分',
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_AUD,	   
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wPoint ELSE 0 END)) * -1 AS wVietnam_CNY
		FROM dbo.eSettleTran esttr WITH (NOLOCK)														
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)											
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
		          wAust_AUD ,
		          wAust_HKD ,
		          wAust_CNY ,
		          wKorea_KRW ,
		          wKorea_CNY ,
		          wVietnam_HKD ,
		          wVietnam_CNY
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
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'AUD' THEN estds.wComm ELSE 0 END)) AS wAust_AUD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wAust_HKD,
			sum((CASE WHEN wLocationGrp = 'aust01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wAust_CNY,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'KRW' THEN estds.wComm ELSE 0 END)) AS wKorea_KRW,
			sum((CASE WHEN wLocationGrp = 'kor01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wKorea_CNY,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'HKD' THEN estds.wComm ELSE 0 END)) AS wVietnam_HKD,
			sum((CASE WHEN wLocationGrp = 'viet01' AND estds.wCurrCode = 'CNY' THEN estds.wComm ELSE 0 END)) AS wVietnam_CNY
		FROM dbo.eSettleTran esttr WITH (NOLOCK)
		INNER JOIN dbo.eSettleTranDtlSum estds WITH (NOLOCK)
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