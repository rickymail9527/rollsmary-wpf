
CREATE PROCEDURE [spq].[GetAgentCategory_ByRowID] (@pRowID BIGINT)
AS
SET NOCOUNT ON;

BEGIN
	SELECT mac.RowID,
		mac.wType,
		mac.wValue,
		mac.wYearMth
	FROM [dbo].[mAgentCategory] [mac]
	WHERE RowID = @pRowID;
END