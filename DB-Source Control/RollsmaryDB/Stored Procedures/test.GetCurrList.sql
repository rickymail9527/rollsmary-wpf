SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[GetCurrList] (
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
	IF (
			@pCurrCode != ''
			AND @pCurrCode = @pToCurrCode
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
		FROM mCurrency c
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
		FROM dbo.fnGetCurrList(@pCurrCode,@pToCurrCode,@sYearMth,'','') 
		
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
		FROM dbo.fnGetCurrListByDate(@pCurrCode,@pToCurrCode, dbo.fnUTC8Now())  

		-------------------------------
		;WITH cteCurrAva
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
		, cteResult AS (
			SELECT 
				mthR.wCurr AS wCurrCode
				,mthR.wCName
				,mthR.wEName
				,ISNULL(dayR.wFxRate,mthR.wFxRate_Mth) as wFxRate
				,ISNULL(dayR.wFxRateDivide,mthR.wFxRateDivide_Mth) AS wFxRateDivide
				,mthR.wFxRate_Mth 
				,mthR.wFxRateDivide_Mth 
				,mthR.wToCurr AS wToCurrCode
			FROM #sMthRate mthR
			FULL OUTER JOIN #sDayRate dayR
				ON mthR.wCurr = dayR.wCurr AND mthR.wToCurr = dayR.wToCurr
			WHERE mthR.wToCurr IS NOT NULL AND dayR.wToCurr IS NOT NULL
		)
		
		SELECT 
			result.*, wCurrCodeAvailable = CASE WHEN ava.wCurrCodeAvailable IS NULL THEN 'N' ELSE 'Y' END   
		FROM cteResult result LEFT JOIN cteCurrAva ava ON result.wCurrCode = ava.wCurrCodeAvailable

	END

    IF OBJECT_ID('tempdb..#sMthRate') IS NOT NULL
        DROP TABLE #sMthRate;
    IF OBJECT_ID('tempdb..#sDayRate') IS NOT NULL
        DROP TABLE #sDayRate;
END




GO
