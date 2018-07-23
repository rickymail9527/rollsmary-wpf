--spqGetGlDept
create  PROCEDURE [spq].[GetGlDept]
(
 @pDeptCode AS varchar(25)
)
AS
BEGIN
	SET NOCOUNT ON
	SELECT *
	 FROM dbo.GlDept AS w
	  WHERE w.wDeptCode = @pDeptCode OR @pDeptCode = ''
END