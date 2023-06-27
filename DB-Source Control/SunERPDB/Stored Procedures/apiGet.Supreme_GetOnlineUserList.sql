SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetOnlineUserList](
	@pGroupType VARCHAR(20)
)

AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteChatUserTicketCount AS (
		SELECT ctu.UserRID, COUNT(1) AS TicketCount
		FROM dbo.ChatTicket AS ct
		INNER JOIN dbo.ChatTicketUser AS ctu ON ct.RowID = ctu.ChatTicketRID
		LEFT JOIN dbo.ChatTicketUser AS ctuEnd ON ctuEnd.StartChatTicketUserRID = ctu.RowID AND ct.RowID = ctuEnd.ChatTicketRID
		INNER JOIN dbo.ChatUserActivity AS cua ON cua.UserRID = ctu.UserRID AND cua.GroupType = @pGroupType AND cua.OfflineChatUserActivityRID = 0
		INNER JOIN dbo.ChatAccountRoom AS car ON ct.ChatAccountRoomRID = car.RowID AND car.GroupType = @pGroupType
		WHERE ct.TicketStatus IN ('ASSIGNED', 'FOLLOWING') AND ctuEnd.RowID IS NULL
		GROUP BY ctu.UserRID
	)
	SELECT mu.wCName AS UserCName, mu.wName AS UserName, cu.ChatName AS UserChatName, cu.UserRID, cua.ActivityStatus, cua.CrtTimestamp AS OnlineDT, cutc.TicketCount
	FROM dbo.ChatUserActivity AS cua
	INNER JOIN dbo.ChatUser AS cu ON cua.UserRID = cu.UserRID AND cu.RecStatus = 'A'
	INNER JOIN RollsMary.dbo.mUsr AS mu ON mu.RowID = cu.UserRID
	INNER JOIN cteChatUserTicketCount cutc ON cutc.UserRID = cu.UserRID
	WHERE cua.GroupType = @pGroupType AND cua.OfflineChatUserActivityRID = 0

END

GO
