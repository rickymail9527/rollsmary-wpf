SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetMyChatTicketList](
	@pGroupType VARCHAR(20),
	@pUserRID bigint
)

AS
BEGIN
	SET NOCOUNT ON;

	SELECT car.RowID, car.DialCode, car.Tel, sacr.UserName, sacr.ChatUserId, car.RoomId, car.CrtTimestamp AS TicketStartDT, ct.TicketStatus, ct.UpdDT
	FROM dbo.ChatTicket AS ct
	INNER JOIN dbo.ChatAccountRoom AS car ON ct.ChatAccountRoomRID = car.RowID AND car.GroupType = @pGroupType
	INNER JOIN dbo.SupremeAgentChatRoom AS sacr ON car.ChatUserId = sacr.ChatUserId
	INNER JOIN dbo.ChatTicketUser AS ctu ON ctu.ChatTicketRID = ct.RowID AND ctu.UserRID = @pUserRID AND ctu.TickUserStatus = 'START'
	LEFT JOIN dbo.ChatTicketUser AS ctuEnd ON ctuEnd.StartChatTicketUserRID = ctu.RowID AND ctuEnd.TickUserStatus = 'END'
	WHERE ct.TicketStatus <> 'COMPLETED' AND ctuEnd.RowID IS NULL
	ORDER BY ct.CrtTimestamp

END

GO
