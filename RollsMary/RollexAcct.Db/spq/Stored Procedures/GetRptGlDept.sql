--spqGetGlDept
CREATE  PROCEDURE [spq].[GetRptGlDept]
(
 @pDeptCode AS varchar(25)
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT w.RowID,wDeptCode,wDeptName,wDeptEName,wUpdBy,wUpdDt,wOrdering
	 FROM dbo.GlDept AS w
	  WHERE w.wDeptCode = @pDeptCode OR @pDeptCode = ''
END