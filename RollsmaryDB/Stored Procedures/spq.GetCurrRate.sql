SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCurrRate]
(
	@pCurrCode		CHAR(3),
	@pToCurrCode	CHAR(3) = 'HKD',
	@pIsWaring		BIT = 1,
	@pFxRate		NUMERIC(12,6)	OUTPUT  -- Return = -1, Not find CurrCode
)
AS
BEGIN
	SET @pFxRate = dbo.fnGetCurrRate(@pCurrCode, 'HKD', @pIsWaring);
END
GO
