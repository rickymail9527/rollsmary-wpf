SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCurrList_All]
(
	/*
		exec [spq].[GetCurrList_All] '', 'HKD', '', ''
		exec [spq].[GetCurrList_All] 'CNY', 'HKD', '', ''
	*/
	@pCurrCode varchar(3),
	@pToCurrCode varchar(3) = 'HKD',
    @pYearMth varchar(6),
	@pLineGrp nvarchar(10)
)
AS
BEGIN
	--dtml for Api
	/*
	DECLARE @sRateList TABLE (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)
	SELECT * FROM @sRateList;
	RETURN
    */
	CREATE TABLE #sRateList (
		wCurrCode VARCHAR(3),
		wCName NVARCHAR(30),
		wEName VARCHAR(30),
		wFxRate DECIMAL(18, 6),
		wFxRateDivide DECIMAL(18, 6),
		wFxRate_Mth DECIMAL(18, 6),
		wFxRateDivide_Mth DECIMAL(18, 6),
		wToCurrCode VARCHAR(3),
		wCurrCodeAvailable CHAR(1)
	)

	DECLARE @sYearMth VARCHAR(6)

	IF ISNULL(@pYearMth, '') = ''
	BEGIN
		SET @sYearMth = convert(VARCHAR(6), dbo.fnUTC8Now(), 112);
	END
	ELSE
	BEGIN
		SET @sYearMth = @pYearMth;
	END

	--------------------------------------------------------------------------------------		
	IF ( @pCurrCode != '' AND @pCurrCode = @pToCurrCode)
	BEGIN
		-- @pCurrCode = @pToCurrCode
		Insert into #sRateList
		SELECT TOP 1 c.wCurrCode
			,c.wCName
			,c.wEName
			,convert(NUMERIC(12, 6), 1) AS wFxRate
			,convert(NUMERIC(12, 6), 1) AS wFxRateDivide
			,convert(NUMERIC(12, 6), 1) AS wFxRate_Mth
			,convert(NUMERIC(12, 6), 1) AS wFxRateDivide_Mth
			,c.wCurrCode AS wToCurrCode
			,CONVERT(CHAR(1),'Y') AS wCurrCodeAvailable
		FROM mCurrency c
		WHERE wCurrCode = @pCurrCode
	END
	ELSE
	BEGIN

		SELECT wCurr,
			wCName,
			wEName,
			wFxRate = NULL,
			wFxRateDivide = NULL,
			wFxRate_Mth = wFxRate,
			wFxRateDivide_Mth = wFxRateDivide,
			wToCurr
		INTO #sMthRate
		FROM dbo.fnGetCurrList(@pCurrCode, @pToCurrCode, @sYearMth, '', '')

		SELECT wCurr,
			wCName,
			wEName,
			wFxRate,
			wFxRateDivide,
			wFxRate_Mth = NULL,
			wFxRateDivide_Mth = NULL,
			wToCurr
		INTO #sDayRate
		FROM dbo.fnGetCurrListByDate(@pCurrCode, @pToCurrCode, dbo.fnUTC8Now())

		-------------------------------
		;WITH cteCurrAva_All
		AS (
			SELECT wCurrCodeAvailable = item
			FROM dbo.fnSplit((
						SELECT ',' + wCurrCodeAvailable
						FROM dbo.mCompany
						GROUP BY wCurrCodeAvailable
						FOR XML PATH('')
						), ',')
			WHERE item != ''
			GROUP BY item
		)
		, cteResult
		AS (
			SELECT mthR.wCurr AS wCurrCode,
				mthR.wCName,
				mthR.wEName,
				ISNULL(dayR.wFxRate, mthR.wFxRate_Mth) AS wFxRate,
				ISNULL(dayR.wFxRateDivide, mthR.wFxRateDivide_Mth) AS wFxRateDivide,
				mthR.wFxRate_Mth,
				mthR.wFxRateDivide_Mth,
				mthR.wToCurr AS wToCurrCode
			FROM #sMthRate mthR
			FULL OUTER JOIN #sDayRate dayR
				ON mthR.wCurr = dayR.wCurr
					AND mthR.wToCurr = dayR.wToCurr
			WHERE mthR.wToCurr IS NOT NULL
				AND dayR.wToCurr IS NOT NULL
		)
		INSERT INTO #sRateList
		SELECT result.wCurrCode,
			result.wCName,
			result.wEName,
			result.wFxRate,
			result.wFxRateDivide,
			result.wFxRate_Mth,
			result.wFxRateDivide_Mth,
			result.wToCurrCode,
			wCurrCodeAvailable = CASE WHEN ava.wCurrCodeAvailable IS NULL THEN 'N' ELSE 'Y' END
		FROM cteResult result
		LEFT JOIN cteCurrAva_All ava
			ON result.wCurrCode = ava.wCurrCodeAvailable
	END

	-- Return table
	SELECT wCurrCode,
		wCName,
		wEName,
		wFxRate,
		wFxRateDivide,
		wFxRate_Mth,
		wFxRateDivide_Mth,
		wToCurrCode,
		wCurrCodeAvailable
	FROM #sRateList

    IF OBJECT_ID('tempdb..#sMthRate') IS NOT NULL
        DROP TABLE #sMthRate;
    IF OBJECT_ID('tempdb..#sDayRate') IS NOT NULL
        DROP TABLE #sDayRate;
    IF OBJECT_ID('tempdb..#sRateList') IS NOT NULL
        DROP TABLE #sRateList;
END

GO
