SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUserDisplayByUsrId]
( 
	/*
		PitPad拎員工Display
	*/
	@pUsrId			VARCHAR(15),
	@pLineGrp		NVARCHAR(10) = ''
)
WITH RECOMPILE
AS
BEGIN

	SET NOCOUNT ON

	Select 
		mu.RowID AS UsrRID,
		wCName + ' ' + wUsrId AS UsrDisplay
	FROM dbo.mUsr mu 
	WHERE 
		(mu.wUsrId = @pUsrId)
	AND (mu.wLineGrp = @pLineGrp)
	
END
GO
