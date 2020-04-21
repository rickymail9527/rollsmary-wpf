SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAllDepartmentCodeLst]
	/*
		exec [spq].[GetAllDepartmentCodeLst] 
	*/


AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
/*
	DECLARE @sResult TABLE (
		DeptCode	varchar(30),
		DeptCName  nvarchar(50)
	)	
	--*/
	
	
		SELECT 
               md.wCode AS DeptCode,
               md.wCName AS DeptCName
              FROM RollsMary.dbo.mDepartment md
		WHERE md.wActive = 'A'
		AND md.wUserLineGrp = '' ORDER BY md.wSeqNo ASC
	

		



END



GO
