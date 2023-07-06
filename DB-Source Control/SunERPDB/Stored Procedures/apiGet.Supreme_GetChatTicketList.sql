SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetChatTicketList](
	@pGroupType VARCHAR(20)
)

AS
BEGIN
	SET NOCOUNT ON;

	SELECT car.RowID, car.DialCode, car.Tel, sacr.UserName, sacr.ChatUserId, car.RoomId, car.CrtTimestamp AS TicketStartDT, ct.TicketStatus, ct.UpdDT
	FROM dbo.ChatTicket AS ct
	INNER JOIN dbo.ChatAccountRoom AS car ON ct.ChatAccountRoomRID = car.RowID AND car.GroupType = @pGroupType
	INNER JOIN dbo.SupremeAgentChatRoom AS sacr ON car.ChatUserId = sacr.ChatUserId
	WHERE ct.TicketStatus <> 'COMPLETED'
	ORDER BY ct.CrtTimestamp

END

GO
