SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetFollowUserByUsrId]
(
	@pUsrId			varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sRtn TABLE (
		RowID BIGINT,
		wUsrId VARCHAR(15),
		wCName NVARCHAR(30)
	)

	INSERT INTO @sRtn ( RowID, wUsrId, wCName )
	Select RowID, mu.wUsrId, mu.wCName
	FROM dbo.mUsr mu 
	WHERE (mu.wUsrId = @pUsrId)
	

	SELECT sr.RowID,
		sr.wUsrId,
		sr.wCName
	FROM @sRtn sr

END
GO
