SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE FUNCTION [dbo].[fnGetCapitalFxRate]
(
	@RowID BIGINT
)
RETURNS NUMERIC(18,4)
AS
BEGIN

	DECLARE @rtnValue NUMERIC(18,4);
	
	SELECT @rtnValue =dbo.fnZeroThanOneElseValue(wCapitalFxRate) * dbo.fnZeroThanOneElseValue(wCustFxRate) / 
							dbo.fnZeroThanOneElseValue(wCapitalFxRateDiv) / dbo.fnZeroThanOneElseValue(wCustFxRateDiv)
	FROM dbo.eOperateTranDtl WHERE RowID = @RowID

	RETURN @rtnValue;
END




GO
