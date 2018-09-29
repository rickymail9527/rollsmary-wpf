SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCurrListToCurr] (
	/*
		exec [spq].[GetCurrListToCurr] '', '', '', ''
		exec [spq].[GetCurrListToCurr] '', '', '201308', ''
		exec [spq].[GetCurrListToCurr] '', 'HKD', '201301', ''
		exec [spq].[GetCurrListToCurr] '', 'RMB', '201308', ''
		exec [spq].[GetCurrListToCurr] 'RMB', 'HKD', '201307', ''
	*/
	@pCurrCode VARCHAR(3) = ''
	,@pToCurrCode VARCHAR(3) = 'HKD'
	,@pYearMth VARCHAR(6) = ''
	,@pLineGrp NVARCHAR(10) = ''
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL SNAPSHOT;

	DECLARE 
		@sYearMth VARCHAR(6),
		@vNow DATETIME2;

	SET @vNow = dbo.fnUTC8Now();

	IF ISNULL(@pYearMth, '') = ''
	BEGIN
		SET @sYearMth = convert(VARCHAR(6), @vNow, 112);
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
			,c.wCName AS wToCName
			,c.wEName AS wToEName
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
		FROM dbo.fnGetCurrListByDate(@pCurrCode,@pToCurrCode, @vNow)  

		SELECT wCurrCodeAvailable = item
		INTO #sCurrAva_ToCurr
		FROM dbo.fnSplit((
					SELECT ',' + wCurrCodeAvailable
					FROM dbo.mCompany
					GROUP BY wCurrCodeAvailable
					FOR XML PATH('')
					), ',')
		WHERE item != ''
		GROUP BY item

		-------------------------------
		;WITH cteCurrCombineAllRate AS (
			SELECT mthR.wCurr, mthR.wToCurr FROM #sMthRate mthR
			UNION
			SELECT dayR.wCurr, dayR.wToCurr FROM #sDayRate dayR
		),cteCurrCombine AS ( 
			SELECT cccar.wCurr,cccar.wToCurr 
			FROM 
				cteCurrCombineAllRate cccar
			GROUP BY cccar.wCurr,cccar.wToCurr
		),cteResult AS (
			SELECT 
				ccc.wCurr AS wCurrCode
				,ISNULL(dayR.wCName, mthR.wCName) as wCName
				,ISNULL(dayR.wEName,mthR.wEName) as wEName
				,ISNULL(dayR.wFxRate,mthR.wFxRate_Mth) as wFxRate
				,ISNULL(dayR.wFxRateDivide,mthR.wFxRateDivide_Mth) AS wFxRateDivide
				,mthR.wFxRate_Mth
				,mthR.wFxRateDivide_Mth
				,ccc.wToCurr AS wToCurrCode
			FROM cteCurrCombine ccc
			LEFT JOIN #sMthRate mthR ON ccc.wCurr = mthR.wCurr AND ccc.wToCurr = mthR.wToCurr
			LEFT JOIN #sDayRate dayR ON ccc.wCurr = dayR.wCurr AND ccc.wToCurr = dayR.wToCurr
		)
		SELECT 
			result.*, wCurrCodeAvailable = CASE WHEN ava.wCurrCodeAvailable IS NULL THEN 'N' ELSE 'Y' END,
			mc.wCName AS wToCName,
			mc.wEName AS wToEName
		FROM cteResult result 
		INNER JOIN dbo.mCurrency mc ON result.wToCurrCode = mc.wCurrCode
		LEFT JOIN #sCurrAva_ToCurr ava ON result.wCurrCode = ava.wCurrCodeAvailable
	END

    IF OBJECT_ID('tempdb..#sMthRate') IS NOT NULL
        DROP TABLE #sMthRate;
    IF OBJECT_ID('tempdb..#sDayRate') IS NOT NULL
        DROP TABLE #sDayRate;
END



GO
