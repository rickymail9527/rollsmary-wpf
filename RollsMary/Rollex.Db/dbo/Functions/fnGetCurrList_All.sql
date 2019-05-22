CREATE FUNCTION [dbo].[fnGetCurrList_All]
(
	/*
		Select * from dbo.fnGetCurrList('', '', '201307', '', 'mac01')
		Select * from dbo.fnGetCurrList('RMB', 'HKD', '201307', '', '')
		Select * from dbo.fnGetCurrList('AUD', 'HKD', '201307', '', 'aust01')		
	*/
	@pCurrCode varchar(3),
	@pToCurrCode varchar(3) = 'HKD',
    @pYearMth varchar(6),
	@pLineGrp nvarchar(10)
)
RETURNS
@sRateList Table
	(
		wCurrCode VARCHAR(3)
		,wCName NVARCHAR(30)
		,wEName VARCHAR(30)
		,wFxRate DECIMAL(18,6)
		,wFxRateDivide DECIMAL(18,6)
		,wFxRate_Mth DECIMAL(18,6)
		,wFxRateDivide_Mth DECIMAL(18,6)
		,wToCurrCode VARCHAR(3)
		,wCurrCodeAvailable CHAR(1)
	)
AS
BEGIN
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
		Insert into @sRateList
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

		WITH cteCurrAva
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
		), cteMthRate AS (
		SELECT 
		wCurr
		,wCName
		,wEName
		,wFxRate = null
		,wFxRateDivide = null
		,wFxRate_Mth = wFxRate
		,wFxRateDivide_Mth = wFxRateDivide
		,wToCurr FROM dbo.fnGetCurrList(@pCurrCode,@pToCurrCode,@sYearMth,'','') 
		), ctwDayRate AS (
		SELECT 
		wCurr
		,wCName
		,wEName
		,wFxRate
		,wFxRateDivide
		,wFxRate_Mth = null
		,wFxRateDivide_Mth = null
		,wToCurr  FROM dbo.fnGetCurrListByDate(@pCurrCode,@pToCurrCode, dbo.fnUTC8Now())  
		), cteResult AS (
		SELECT 
		mthR.wCurr AS wCurrCode
		,mthR.wCName
		,mthR.wEName
		,ISNULL(dayR.wFxRate,mthR.wFxRate_Mth) as wFxRate
		,ISNULL(dayR.wFxRateDivide,mthR.wFxRateDivide_Mth) AS wFxRateDivide
		,mthR.wFxRate_Mth 
		,mthR.wFxRateDivide_Mth 
		,mthR.wToCurr AS wToCurrCode
		FROM cteMthRate mthR
		FULL OUTER JOIN ctwDayRate dayR
			ON mthR.wCurr = dayR.wCurr AND mthR.wToCurr = dayR.wToCurr
		WHERE mthR.wToCurr IS NOT NULL AND dayR.wToCurr IS NOT NULL)
		Insert into @sRateList
		SELECT 
			result.wCurrCode,
			result.wCName,
			result.wEName,
			result.wFxRate,
			result.wFxRateDivide,
			result.wFxRate_Mth,
			result.wFxRateDivide_Mth,
			result.wToCurrCode, 
			wCurrCodeAvailable = CASE WHEN ava.wCurrCodeAvailable IS NULL THEN 'N' ELSE 'Y' END   
		FROM cteResult result 
		LEFT JOIN cteCurrAva ava 
			ON result.wCurrCode = ava.wCurrCodeAvailable

	END
	RETURN;
END