CREATE PROCEDURE [spq].[GetGlDept_ByRowID]
(
	@pRowId bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT g.RowID, g.wDeptCode, g.wDeptName, g.wOrdering, g.wUpdBy, g.wUpdDt,g.wDeptEName
		FROM [dbo].[GlDept] AS g WITH(NOLOCK)
		WHERE g.RowID = @pRowId;
END