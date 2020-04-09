SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE FUNCTION [dbo].[fnGetCurrListByDate] (
	/*
		Select * from dbo.fnGetCurrListByDate('', 'HKD', null)
		Select * from dbo.fnGetCurrListByDate('', 'HKD', '2014-07-03')
		Select * from dbo.fnGetCurrListByDate('HKD', 'CNY', '2014-01-01')
	*/
	@pCurrCode varchar(3),
	@pToCurrCode varchar(3) = 'HKD',
	@pDate DATE = null
	)
RETURNS @sRateList TABLE (
	wCurr varchar(3),
	wCName NVARCHAR(20),
	wEName VARCHAR(20),
	wFxRate NUMERIC(12,6) DEFAULT 0,
	wFxRateDivide NUMERIC(12,6) DEFAULT 0,
	wToCurr varchar(3)
	)
AS
BEGIN
	DECLARE @sDate DATE

	IF (@pDate IS NULL)
	BEGIN
		SET @sDate = CONVERT(DATE, getdate());
	END
	ELSE
	BEGIN
		SET @sDate = @pDate
	END

	--------------------------------------------------------------------------------------	
	IF (
			@pCurrCode != ''
			AND @pCurrCode = @pToCurrCode
			)
	BEGIN
		-- @pCurrCode = @pToCurrCode
		INSERT INTO @sRateList
		SELECT TOP 1 c.wCurrCode,
			c.wCName,
			c.wEName,
			1 AS wFxRate,
			1 AS wFxRateDivide,
			c.wCurrCode
		FROM mCurrency c
		WHERE wCurrCode = @pCurrCode
	END
	ELSE
	BEGIN
		-- if mCurrencyPeriod - wYearMth='', it is default value of currency
		
		;WITH TmpCurrPeriod
		AS (
			SELECT wCurrCode,
				wToCurrCode,
				Max(wDate) AS wDate 
			FROM mCurrencyPeriod
			WHERE wType = 'DATE'
				AND wDate <= @sDate
			GROUP BY wCurrCode,
				wToCurrCode
			),
		TmpCurrPeriodSet
		AS (
			SELECT cs.wCurrCode,
				cs.wFxRate,
				cs.wFxRateDivide,
				cs.wToCurrCode
			FROM mCurrencyPeriod cs
			INNER JOIN TmpCurrPeriod cp
				ON cp.wCurrCode = cs.wCurrCode
					AND cp.wToCurrCode = cs.wToCurrCode
					AND cp.wDate = cs.wDate
			where cs.wType = 'DATE'
			)
		INSERT INTO @sRateList
		SELECT c.wCurrCode,
			c.wCName,
			c.wEName,
			isnull(cp.wFxRate, convert(NUMERIC(12, 6), 0)) AS wFxRate,
			isnull(cp.wFxRateDivide, convert(NUMERIC(12, 6), 0)) AS wFxRateDivide,
			cp.wToCurrCode
		FROM mCurrency c
		LEFT JOIN TmpCurrPeriodSet cp
			ON cp.wCurrCode = c.wCurrCode
		WHERE (
				@pCurrCode = ''
				OR c.wCurrCode = @pCurrCode
				)
			AND (
				@pToCurrCode = ''
				OR cp.wToCurrCode = @pToCurrCode
				)
	END

	RETURN;
END



GO
