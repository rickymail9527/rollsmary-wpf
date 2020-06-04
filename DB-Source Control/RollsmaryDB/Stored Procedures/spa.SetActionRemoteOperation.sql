SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetActionRemoteOperation]
( 
	@pRowID			bigint,
	@pUpdateUserRid	bigint,
	@pStatus		char(1),
	@pUpdDt			datetime
)
AS
BEGIN
	SET NOCOUNT ON;
	UPDATE [dbo].[eRemoteOperation] SET wUpdBy = @pUpdateUserRid , wStatus = @pStatus, wUpdDt = @pUpdDt WHERE RowID = @pRowID
END
GO
