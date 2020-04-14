SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

Create PROCEDURE [spq].[GetVIPServiceStaffList] (
	    @pTableRowId BIGINT,
		@pTableName VARCHAR(15)

)


AS
BEGIN
	SET NOCOUNT ON

	SELECT vs.RowID, vs.wTableRid, vs.wTableName, vs.wUsrRID, u.wUsrId, u.wCName, u.wTitle
	FROM dbo.eVIPServiceStaff vs
	INNER JOIN mUsr u
	ON u.RowID = vs.wUsrRID
	WHERE wTableName = @pTableName 
	AND vs.wTableRid = @pTableRowId


	

	
END



GO
