CREATE PROCEDURE [spq].[GetFxRate_ByRowID]
(
--會計 -> 貨幣匯率 -> Dtl
	@pRowID  AS bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT RowID, wYear, wMonth, wCurrCode, wCurrRate, wUpdBy, wUpdDt, wCurrRateDivide, wToCurrCode
		 FROM [dbo].[FxRate]
		 WHERE RowID = @pRowID;
	
END