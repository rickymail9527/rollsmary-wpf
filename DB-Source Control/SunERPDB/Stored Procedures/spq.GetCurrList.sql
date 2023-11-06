SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCurrList] (
	/*
		exec [spq].[GetCurrList] '', '', '', ''
		exec [spq].[GetCurrList] '', '', '201308', ''
		exec [spq].[GetCurrList] '', 'HKD', '201301', ''
		exec [spq].[GetCurrList] '', 'RMB', '201308', ''
		exec [spq].[GetCurrList] 'RMB', 'HKD', '201307', ''
	*/
	@pCurrCode VARCHAR(3) = ''
	,@pToCurrCode VARCHAR(3) = 'HKD'
	,@pYearMth VARCHAR(6) = ''
	,@pLineGrp NVARCHAR(10) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sYearMth		VARCHAR(6),
			@sCurrCode		VARCHAR(3) = @pCurrCode,
			@sToCurrCode	VARCHAR(3) = @pToCurrCode,
			@sLineGrp		NVARCHAR(10) = @pLineGrp


	--DECLARE @sResult TABLE (
	--	CurrCode			VARCHAR(3), 
	--	CName				NVARCHAR(20),
	--	EName				VARCHAR(20),
	--	FxRate				NUMERIC(12,6),
	--	FxRateDivide		NUMERIC(12,6),
	--	FxRate_Mth			NUMERIC(12,6),
	--	FxRateDivide_Mth	NUMERIC(12,6),
	--	ToCurrCode			VARCHAR(3), 
	--	CurrCodeAvailable	VARCHAR(1)
	--)	
	--SELECT * FROM @sResult
	--RETURN

	IF ISNULL(@pYearMth, '') = ''
	BEGIN
		SET @sYearMth = convert(VARCHAR(6), dbo.fnUTC8Now(), 112);
	END
	ELSE
	BEGIN
		SET @sYearMth = @pYearMth;
	END

	--------------------------------------------------------------------------------------		
	IF (
			@pCurrCode != ''
			AND @pCurrCode = @sToCurrCode
			)
	BEGIN
		-- @pCurrCode = @pToCurrCode
		SELECT TOP 1 c.wCurrCode
			,c.wCName
			,c.wEName
			,convert(NUMERIC(12, 6), 1) AS wFxRate
			,convert(NUMERIC(12, 6), 1) AS wFxRateDivide
			,convert(NUMERIC(12, 6), 1) AS wFxRate_Mth
			,convert(NUMERIC(12, 6), 1) AS wFxRateDivide_Mth
			,c.wCurrCode AS wToCurrCode
			,CONVERT(CHAR(1),'Y') AS wCurrCodeAvailable
		FROM RollsMary.dbo.mCurrency c
		WHERE wCurrCode = @pCurrCode
	END
	ELSE
	BEGIN
	    
		SELECT 
			wCurr
			,wCName
			,wEName
			,wFxRate = null
			,wFxRateDivide = null
			,wFxRate_Mth = wFxRate
			,wFxRateDivide_Mth = wFxRateDivide
			,wToCurr 
		INTO #sMthRate
		FROM RollsMary.dbo.fnGetCurrList(@pCurrCode,@sToCurrCode,@sYearMth,'','') 
		
		SELECT 
			wCurr
			,wCName
			,wEName
			,wFxRate
			,wFxRateDivide
			,wFxRate_Mth = null
			,wFxRateDivide_Mth = null
			,wToCurr  
		INTO #sDayRate
		FROM RollsMary.dbo.fnGetCurrListByDate(@pCurrCode,@sToCurrCode, dbo.fnUTC8Now())  

		-------------------------------
		;WITH cteCurrAva
		AS (
			SELECT CurrCodeAvailable = item
			FROM dbo.fnSplit((
						SELECT ',' + wCurrCodeAvailable
						FROM RollsMary.dbo.mCompany
						GROUP BY wCurrCodeAvailable
						FOR XML PATH('')
						), ',')
			WHERE item != ''
			GROUP BY item
		)
		, cteResult AS (
			SELECT 
				mthR.wCurr AS CurrCode
				,mthR.wCName AS CName
				,mthR.wEName AS EName
				,ISNULL(dayR.wFxRate,mthR.wFxRate_Mth) as FxRate
				,ISNULL(dayR.wFxRateDivide,mthR.wFxRateDivide_Mth) AS FxRateDivide
				,mthR.wFxRate_Mth AS FxRate_Mth
				,mthR.wFxRateDivide_Mth AS FxRateDivide_Mth
				,mthR.wToCurr AS ToCurrCode
			FROM #sMthRate mthR
			FULL OUTER JOIN #sDayRate dayR
				ON mthR.wCurr = dayR.wCurr AND mthR.wToCurr = dayR.wToCurr
			WHERE mthR.wToCurr IS NOT NULL AND dayR.wToCurr IS NOT NULL
		)
		
		SELECT 
			result.CurrCode,
            result.CName,
            result.EName,
            result.FxRate,
            result.FxRateDivide,
            result.FxRate_Mth,
            result.FxRateDivide_Mth,
            result.ToCurrCode, 
			CurrCodeAvailable = CASE WHEN ava.CurrCodeAvailable IS NULL THEN 'N' ELSE 'Y' END   
		FROM cteResult result 
		LEFT JOIN cteCurrAva ava 
		ON result.CurrCode = ava.CurrCodeAvailable

	END

    IF OBJECT_ID('tempdb..#sMthRate') IS NOT NULL
        DROP TABLE #sMthRate;
    IF OBJECT_ID('tempdb..#sDayRate') IS NOT NULL
        DROP TABLE #sDayRate;
END




GO
