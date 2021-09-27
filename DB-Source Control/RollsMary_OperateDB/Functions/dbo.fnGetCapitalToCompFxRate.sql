SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCapitalToCompFxRate]
(
	@RowID BIGINT
)
RETURNS NUMERIC(18,4)
AS
BEGIN

	DECLARE @rtnValue NUMERIC(18,4);
	SELECT @rtnValue = dbo.fnZeroThanOneElseValue(wCapitalToCompFxRate) * dbo.fnZeroThanOneElseValue(wCustToCompFxRate) / 
							 dbo.fnZeroThanOneElseValue(wCapitalToCompFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustToCompFxRateDiv)					
	FROM dbo.eOperateTranDtl WHERE RowID = @RowID

	RETURN @rtnValue;
END


GO
