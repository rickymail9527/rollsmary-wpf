SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUserByUsrId]
(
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
		@sUsrId			VARCHAR(15) = @pUsrId,
		@sCName			NVARCHAR(30) = @pCName,
		@sLineGrp		NVARCHAR(10) = ISNULL(@pLineGrp, ''), 
		@sStatus		VARCHAR(10) = ISNULL(@pStatus, '')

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
		RowID, 
		wUsrId AS UsrId, 
		wRoleCd AS RoleCd, 
		wCName AS CName, 
		wName AS UsrName, 
		wLineGrp AS LineGrp
	FROM RollsMary.dbo.mUsr mu 
	WHERE 
		(mu.wUsrId = @sUsrId OR @sUsrId = '')
		AND (mu.wCName = @sCName OR @sCName = '')
		AND (mu.wLineGrp = @sLineGrp OR @sLineGrp = '')
		AND (mu.wStatus = @sStatus OR @sStatus = '')
END
GO
