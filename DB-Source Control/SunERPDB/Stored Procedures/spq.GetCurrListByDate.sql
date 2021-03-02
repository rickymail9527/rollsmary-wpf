SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCurrListByDate] (
	--exec [spq].[GetCurrListByDate] 'USD', 'HKD', null
	@pCurrCode varchar(3),
	@pToCurrCode varchar(3) = 'HKD',
	@pDate DATE = null
	)

AS
BEGIN
	/*
			

			CREATE TABLE @resultTable(
				CurrCode VARCHAR(3),
				CName nvarchar(20),
				EName  nvarchar(20),
				FxRate numeric(12, 6),
				FxRateDivide numeric(12, 6),
				ToCurr VARCHAR(3)
			)
	*/
	
	DECLARE @sCurrCode varchar(3) = @pCurrCode,
	@sToCurrCode varchar(3) = @pToCurrCode,
	@sDate DATE = isnull(@pDate, CONVERT(DATE, getdate()))

	--------------------------------------------------------------------------------------	
	IF (
			@sCurrCode != ''
			AND @sCurrCode = @sToCurrCode
			)
	BEGIN
		-- @pCurrCode = @pToCurrCode
		
		SELECT TOP 1 c.wCurrCode,
			c.wCName,
			c.wEName,
			1 AS wFxRate,
			1 AS wFxRateDivide,
			c.wCurrCode
		FROM RollsMary.dbo.mCurrency c
		WHERE wCurrCode = @sCurrCode
	END
	ELSE
	BEGIN
		-- if mCurrencyPeriod - wYearMth='', it is default value of currency
		
		;WITH TmpCurrPeriod
		AS (
			SELECT wCurrCode,
				wToCurrCode,
				Max(wDate) AS wDate 
			FROM RollsMary.dbo.mCurrencyPeriod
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
			FROM RollsMary.dbo.mCurrencyPeriod cs
			INNER JOIN TmpCurrPeriod cp
				ON cp.wCurrCode = cs.wCurrCode
					AND cp.wToCurrCode = cs.wToCurrCode
					AND cp.wDate = cs.wDate
			where cs.wType = 'DATE'
			)
		
		SELECT c.wCurrCode AS CurrCode,
			isnull(c.wCName, '') AS CName,
			isnull(c.wEName, '') AS EName,
			isnull(cp.wFxRate, convert(NUMERIC(12, 6), 0)) AS FxRate,
			isnull(cp.wFxRateDivide, convert(NUMERIC(12, 6), 0)) AS FxRateDivide,
			cp.wToCurrCode AS ToCurr
		FROM RollsMary.dbo.mCurrency c
		LEFT JOIN TmpCurrPeriodSet cp
			ON cp.wCurrCode = c.wCurrCode
		WHERE (
				@sCurrCode = ''
				OR c.wCurrCode = @sCurrCode
				)
			AND (
				@sToCurrCode = ''
				OR cp.wToCurrCode = @sToCurrCode
				)
	END

	
END


GO
