SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[LIMO_GetPointCommInfo] (
	/*
		exec [apiGet].[LIMO_GetPointCommInfo] '1000048831'
	*/
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	
	--DECLARE @rtn TABLE(
	--	wType VARCHAR(20),
	--	wCurrCode VARCHAR(3),
	--	wAmount_Share NUMERIC(18, 4),
	--	wAmount_NonShare NUMERIC(18, 4)
	--)
	--SELECT * FROM @rtn r
	--RETURN;
	
	--------------------------------------------------------------
	DECLARE @sYear VARCHAR(4)
	DECLARE @sMonth VARCHAR(4)

	--------------------------------------------------------------
	CREATE TABLE #sPointRemainTable (
		[wAgentCodeIn] VARCHAR(14),
		[wYearMth] VARCHAR(6),
		[wExpirePeriod] VARCHAR(6),
		[wHKD_Point] NUMERIC(18, 4),
		[wCNY_Point] NUMERIC(18, 4),
		[wPHP_Point] NUMERIC(18, 4),
		[wTWD_Point] NUMERIC(18, 4),
		[wAUD_AustPoint] NUMERIC(18, 4),
		[wHKD_AustPoint] NUMERIC(18, 4),
		[wCNY_AustPoint] NUMERIC(18, 4),
		[wKRW_KorPoint] NUMERIC(18, 4),
		[wCNY_KorPoint] NUMERIC(18, 4),
		[wUSD_CambPoint] NUMERIC(18, 4),
		[wPointType] VARCHAR(20),
		[wDrinkGrp] INT
		)

	CREATE TABLE #sRtnTable (
		wType VARCHAR(20),
		wCurrCode VARCHAR(3),
		wAmount_Share NUMERIC(18, 4),
		wAmount_NonShare NUMERIC(18, 4)
		)

	--------------------------------------------------------------
	-- Get Current Year month
	SELECT @sYear = p.wYear,
		@sMonth = p.wMonth
	FROM (
		SELECT TOP 1 wCompNo,
			wDate,
			wShift,
			wLineGrp
		FROM eCompShift
		WHERE wCompNo = 95
			AND wCageCodeIn = '9500000001'
			AND wLineGrp = ''
		ORDER BY wDate DESC,
			wShift DESC
		) e
	LEFT JOIN mSettlePeriod p
		ON p.wCompNo = e.wCompNo
			AND e.wDate BETWEEN p.wStartDate AND p.wEndDate

	--DECLARE @sUseArch VARCHAR(1) = 'N'
	--SELECT @sUseArch =  dbo.fnGetUseArch(@sYear+@sMonth+'01')

	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArchRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = @sYear+@sMonth+'01';
	EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                        @pDateTime = @sDateTime, -- varchar(20)
								@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	--------------------------------------------------------------
	-- Get point remain
	INSERT INTO #sPointRemainTable (
		wAgentCodeIn,
	    wYearMth,
	    wExpirePeriod,
	    wHKD_Point,
	    wCNY_Point,
	    wPHP_Point,
	    wTWD_Point,
	    wAUD_AustPoint,
	    wHKD_AustPoint,
	    wCNY_AustPoint,
	    wKRW_KorPoint,
	    wCNY_KorPoint,
	    wUSD_CambPoint,
	    wPointType,
	    wDrinkGrp
		)
	EXEC spq.GetBFPointSummary_ByAgentCodeIn 
		@pAgentCodeIn,
		@sYear,
		@sMonth

	IF (SELECT COUNT(1) FROM #sPointRemainTable) = 0
	BEGIN 
		INSERT INTO #sPointRemainTable
		        ( wAgentCodeIn ,
		          wYearMth ,
		          wExpirePeriod ,
		          wHKD_Point ,
		          wCNY_Point ,
		          wPHP_Point ,
		          wAUD_AustPoint ,
		          wHKD_AustPoint ,
		          wCNY_AustPoint ,
		          wKRW_KorPoint ,
		          wCNY_KorPoint ,
		          wPointType ,
		          wDrinkGrp
		        )
		VALUES  ( @pAgentCodeIn , -- wAgentCodeIn - varchar(14)
		          @sYear+@sMonth , -- wYearMth - varchar(6)
		          '' , -- wExpirePeriod - varchar(6)
		          0 , -- wHKD_Point - numeric
		          0 , -- wCNY_Point - numeric
		          0 , -- wPHP_Point - numeric
		          0 , -- wAUD_AustPoint - numeric
		          0 , -- wHKD_AustPoint - numeric
		          0 , -- wCNY_AustPoint - numeric
		          0 , -- wKRW_KorPoint - numeric
		          0 , -- wCNY_KorPoint - numeric
		          '' , -- wPointType - varchar(20)
		          0  -- wDrinkGrp - int
		        )
	END 

	;WITH ctePoint
	AS (
		SELECT sprt.wAgentCodeIn,
			sprt.wDrinkGrp,
			SUM(sprt.wHKD_Point) AS POINT_HKD,
			SUM(sprt.wCNY_Point) AS POINT_CNY,
			SUM(sprt.wPHP_Point) AS POINT_PHP,
			SUM(sprt.wAUD_AustPoint) AS POINT_AUST_AUD,
			SUM(sprt.wHKD_AustPoint) AS POINT_AUST_HKD,
			SUM(sprt.wCNY_AustPoint) AS POINT_AUST_CNY,
			SUM(sprt.wKRW_KorPoint) AS POINT_KOR_KRW,
			SUM(sprt.wCNY_KorPoint) AS POINT_KOR_CNY
		FROM #sPointRemainTable sprt   
		GROUP BY sprt.wAgentCodeIn,
			sprt.wDrinkGrp
		),
	ctePointDtl AS (
		SELECT wType,
			'' AS wCurrCode,
			unpiv.wDrinkGrp,
			wAmount
		FROM ctePoint sprt
		UNPIVOT(wAmount FOR wType IN (
		            sprt.POINT_HKD ,
		            sprt.POINT_CNY ,
		            sprt.POINT_PHP ,
		            sprt.POINT_AUST_AUD ,
		            sprt.POINT_AUST_HKD ,
		            sprt.POINT_AUST_CNY ,
		            sprt.POINT_KOR_KRW ,
		            sprt.POINT_KOR_CNY
					)) unpiv
	)
	INSERT INTO #sRtnTable
	        ( wType ,
	          wCurrCode ,
	          wAmount_Share ,
	          wAmount_NonShare
	        )
	SELECT cpd.wType, 
		'',
		SUM(CASE WHEN (cpd.wDrinkGrp = 0) THEN cpd.wAmount ELSE 0 END) AS wAmount_Share, 
		SUM(CASE WHEN (cpd.wDrinkGrp = 1) THEN cpd.wAmount ELSE 0 END) AS wAmount_NonShare
	FROM ctePointDtl cpd
	GROUP BY cpd.wType

	UPDATE #sRtnTable
	SET wCurrCode = RIGHT(RTRIM(wType), 3)
	FROM #sRtnTable srt
	
	--------------------------------------------------------------
	-- Get current commission
	;With cteAllRollTran AS
	(
		Select RowID, wTranNo, wCurrCode from arch.vwRollTran WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wCurrCode from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth from arch.vwRollTranDtl WITH (nolock) WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth from dbo.eRollTranDtl WITH (nolock)
	),
	cteAvailableCurrency
	AS (
		SELECT DISTINCT ert.wCurrCode
		FROM cteAllRollTran ert
		INNER JOIN cteAllRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE ertd.wYear = @sYear
			AND ertd.wMonth = @sMonth
		),
	cteAgentSalaryPaid 
	AS (
		SELECT estdstr.wAgentCodeIn,
			estdstr.wSettleCurrCode AS wCurrCode,
			SUM(estdstr.wComm) as wPaidComm
		FROM dbo.eSettleTran_TryRun esttr
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estdstr
		ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn 
			AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			AND estdstr.wGuid = esttr.wGuid
		WHERE esttr.wYearMth = @sYear + @sMonth
			AND estdstr.wAgentCodeIn = @pAgentCodeIn
			AND esttr.wStatus <> 'X'
			AND estdstr.wTranType = 'H_Paid'
		GROUP BY 
			estdstr.wAgentCodeIn,
			estdstr.wSettleCurrCode
		)
	INSERT INTO #sRtnTable
	        ( wType ,
	          wCurrCode ,
	          wAmount_Share ,
	          wAmount_NonShare
	        )
	SELECT 'COMMISSION',
		cac.wCurrCode,
		ISNULL(casp.wPaidComm, 0) AS wPaidComm,
		0
	FROM cteAvailableCurrency cac
	LEFT JOIN cteAgentSalaryPaid casp
		ON casp.wCurrCode = cac.wCurrCode
	
	--------------------------------------------------------------
	-- Get current ChipTran
	INSERT INTO #sRtnTable
	        ( wType ,
	          wCurrCode ,
	          wAmount_Share ,
	          wAmount_NonShare
	        )
    SELECT 'CHIPB',
		'HKD',
		ISNULL(SUM(mab.wStoreCashChip * cl.wFxRate), 0) AS wTotAmount,
		0
	FROM dbo.mAgentBal mab
	LEFT JOIN (
		SELECT *
		FROM dbo.fnGetCurrListByDate('', 'HKD', NULL)
		) cl
		ON mab.wCurrCode = cl.wCurr
	WHERE mab.wAgentCodeIn = @pAgentCodeIn
	AND mab.wLineGrp = ''

	--------------------------------------------------------------
	-- Return result
	SELECT srt.wType ,
           srt.wCurrCode ,
           srt.wAmount_Share ,
           srt.wAmount_NonShare
	FROM #sRtnTable srt

	--------------------------------------------------------------
	IF OBJECT_ID('tempdb..#sPointRemainTable') IS NOT NULL
		DROP TABLE #sPointRemainTable
END

GO
