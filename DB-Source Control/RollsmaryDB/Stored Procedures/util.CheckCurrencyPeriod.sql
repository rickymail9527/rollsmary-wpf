SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [util].[CheckCurrencyPeriod] '','','','','Y'
CREATE PROCEDURE [util].[CheckCurrencyPeriod]
(
	 @pCurrCode VARCHAR(3) = ''
	,@pToCurrCode VARCHAR(3) = ''
	,@pYearMth VARCHAR(6) = ''
	,@pLineGrp NVARCHAR(10) = ''
	,@pShowMissing CHAR(1)= 'N'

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

	  SELECT distinct wType
		INTO #sType
		FROM mCurrencyPeriod

		-------------------------------
		;WITH cteResult AS (
			SELECT 
			'MONTH' AS wType
			,wCurr
			,wCName
			,wEName
			,wFxRate = null
			,wFxRateDivide = null
			,wFxRate_Mth = wFxRate
			,wFxRateDivide_Mth = wFxRateDivide
			,wToCurr 
			
			FROM dbo.fnGetCurrList(@pCurrCode,@pToCurrCode,@sYearMth,'','') 
			UNION
			SELECT
				'DATE' AS wType
				,wCurr
				,wCName
				,wEName
				,wFxRate
				,wFxRateDivide
				,wFxRate_Mth = null
				,wFxRateDivide_Mth = null
				,wToCurr  
			FROM dbo.fnGetCurrListByDate(@pCurrCode,@pToCurrCode, @vNow)  
			UNION
			SELECT 
				'DEFAULT' AS wTYPE
				,cp.wCurrCode AS wCurr
				,wCName
				,wEName
				,wFxRate
				,wFxRateDivide
				,wFxRate_Mth = null
				,wFxRateDivide_Mth = null
				,wToCurrCode AS wToCurr
			FROM mCurrencyPeriod cp
			INNER JOIN mCurrency c
			ON c.wCurrCode = cp.wCurrCode
			WHERE wType = 'Default' AND wToCurrCode IS NOT NULL
		), cteCurrCombine AS (
			
			SELECT frmcurr.wCurrCodeAvailable AS wFrmCurrCode, tocurr.wCurrCodeAvailable AS wToCurrCode, t.wType
					FROM #sCurrAva_ToCurr frmcurr 
					cross join #sCurrAva_ToCurr tocurr
					cross join #sType t
		)
		SELECT 
			result.wCurr, result.wCName, result.wEName, result.wFxRate, result.wFxRateDivide, wFxRate_Mth, wFxRateDivide_Mth, wToCurr,
		    wCurrCodeAvailable = CASE WHEN ava.wCurrCodeAvailable IS NULL THEN 'N' ELSE 'Y' END,
			mc.wCName AS wToCName,
			mc.wEName AS wToEName,
			com.wType, com.wFrmCurrCode, com.wToCurrCode
		FROM 
		cteCurrCombine com
		LEFT JOIN cteResult result 
		ON com.wFrmCurrCode = result.wCurr AND com.wToCurrCode = result.wToCurr AND com.wType = result.wType
		LEFT JOIN dbo.mCurrency mc ON result.wToCurr = mc.wCurrCode
		LEFT JOIN #sCurrAva_ToCurr ava ON result.wCurr = ava.wCurrCodeAvailable
		--cteResult result 
		--INNER JOIN dbo.mCurrency mc ON result.wToCurr = mc.wCurrCode
		--LEFT JOIN #sCurrAva_ToCurr ava ON result.wCurr = ava.wCurrCodeAvailable
		--FULL JOIN cteCurrCombine com
		--ON com.wFrmCurrCode = result.wCurr AND com.wToCurrCode = result.wToCurr AND com.wType = result.wType
	    WHERE ISNULL(com.wType, '') <> '' 
		AND (@pShowMissing = 'N' OR (@pShowMissing = 'Y' AND ISNULL(result.wCurr, '') = '' ))
		AND (com.wFrmCurrCode = @pCurrCode OR ISNULL(@pCurrCode,'') = '')
		AND (com.wToCurrCode = @pToCurrCode OR ISNULL(@pToCurrCode,'') = '')
		ORDER BY com.wType,com.wFrmCurrCode

	IF OBJECT_ID('tempdb..#sCurrAva_ToCurr') IS NOT NULL
		DROP TABLE #sCurrAva_ToCurr;
	IF OBJECT_ID('tempdb..#sType') IS NOT NULL
		DROP TABLE #sType;



END
GO
