SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUserByUsrId]
(
	@pUsrRid		BIGINT,
	@pUsrId			VARCHAR(15),
	@pCName			NVARCHAR(30),
	@pLineGrp		NVARCHAR(10) = NULL, 
	@pStatus		VARCHAR(10) = NULL
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON
	DECLARE
		@sUsrRid		BIGINT = @pUsrRid,
		@sUsrId			VARCHAR(15) = @pUsrId,
		@sCName			NVARCHAR(30) = @pCName,
		@sLineGrp		NVARCHAR(10) = ISNULL(@pLineGrp, ''), 
		@sStatus		VARCHAR(10) = ISNULL(@pStatus, '');

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		UsrId			VARCHAR(15),
		RoleCd			VARCHAR(15),
		CName			NVARCHAR(30),
		UsrName			NVARCHAR(40),
		LineGrp			NVARCHAR(10)
	)
	--*/

	SELECT 
		mu.RowID, 
		wUsrId AS UsrId, 
		wRoleCd AS RoleCd, 
		mu.wCName AS CName, 
		wName AS UsrName, 
		wLineGrp AS LineGrp,
		md.wCode AS DeptCd,
		md.wCName AS DeptCName
	FROM RollsMary.dbo.mUsr mu
	INNER JOIN RollsMary.dbo.mDepartment md
	ON md.wCode = mu.wDept AND md.wUserLineGrp = mu.wLineGrp
	WHERE 
		(mu.RowID = @sUsrRid OR @sUsrRid = '')
		AND (mu.wUsrId = @sUsrId OR @sUsrId = '')		
		AND (mu.wCName = @sCName OR @sCName = '')
		AND (mu.wLineGrp = @sLineGrp OR @sLineGrp = '')
		AND (mu.wStatus = @sStatus OR @sStatus = '')
END
GO
