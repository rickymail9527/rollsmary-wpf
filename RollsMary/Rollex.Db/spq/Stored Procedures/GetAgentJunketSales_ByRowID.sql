CREATE PROCEDURE [spq].[GetAgentJunketSales_ByRowID]
	@pRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
	   RowID
      ,wCompNo
      ,wJunketID
      ,wAgentCodeIn
      ,wYearMth
      ,wRolling
      ,wWinLoss
      ,wUpdBy
      ,wUpdDt
	FROM [dbo].[eAgentJunketSales]
	WHERE RowID = @pRowID
END
