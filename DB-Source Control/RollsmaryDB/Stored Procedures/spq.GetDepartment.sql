SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDepartment]
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT RowID, wCode, wCName, wEName, wDescr, wCreateDate, wUserLineGrp, wSeqNo, wIsRealDept, wIsForAgentRemark, wDeptCode_CRM
	FROM dbo.mDepartment md WHERE md.wActive = 'A'
END

GO
