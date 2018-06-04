SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCurrRate]
(
	@pCurrCode		varchar(3),
	@pToCurrCode	varchar(3) = 'HKD',
	@pIsWaring		BIT = 1
)
RETURNS NUMERIC(12,6)
AS
BEGIN
	DECLARE @sCurrRate NUMERIC(12,6) = 1,
			@sCnt		INT;
	SELECT @sCnt = COUNT(*)
		FROM dbo.mCurrencyPeriod AS cp INNER JOIN 
			 dbo.mCurrency AS c ON cp.wCurrCode = c.wCurrCode
		WHERE cp.wCurrCode = @pCurrCode AND CP.wToCurrCode = @pToCurrCode;
	IF @sCnt > 0
	BEGIN
		SELECT TOP 1 @sCurrRate  = ISNULL(cp.wFxRate,0)
			FROM dbo.mCurrencyPeriod AS cp INNER JOIN 
				 dbo.mCurrency AS c ON cp.wCurrCode = c.wCurrCode
			WHERE cp.wCurrCode = @pCurrCode AND CP.wToCurrCode = @pToCurrCode
			ORDER BY cp.wYearMth DESC;
	END
	ELSE
	BEGIN		
		SET @sCurrRate = 0;
		IF NOT EXISTS (SELECT RowID FROM dbo.mCurrency WHERE wCurrCode = @pCurrCode) AND @pIsWaring = 1
			SET @sCurrRate = -1;  -- throw exception '沒有此貨幣'
	END
	RETURN @sCurrRate;
END
GO
