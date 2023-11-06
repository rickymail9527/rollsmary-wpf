SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetChatUserActivity](
	@pGroupType VARCHAR(20),
	@pUserRID BIGINT
)

AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteLastChatUserActivity AS (
		SELECT cua.UserRID, cua.GroupType, MAX(cua.RowID) AS RowID, MAX(cua.CrtTimestamp) AS CrtTimestamp
		FROM dbo.ChatUserActivity AS cua
		WHERE cua.GroupType = @pGroupType AND cua.UserRID = @pUserRID
		GROUP BY cua.UserRID, cua.GroupType
	)
	SELECT cua.UserRID, cua.GroupType, cua.ActivityStatus, cua.CrtTimestamp
	FROM dbo.ChatUserActivity AS cua
	INNER JOIN cteLastChatUserActivity AS lcua ON lcua.CrtTimestamp = cua.CrtTimestamp AND lcua.GroupType = cua.GroupType AND lcua.UserRID = cua.UserRID
	WHERE cua.GroupType = @pGroupType AND cua.UserRID = @pUserRID

END

GO
