SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetChatTicketFollowInfo]
(@pTicketRowID VARCHAR(20))
AS
BEGIN
    SET NOCOUNT ON;

    ;WITH cteTicketUser
    AS (SELECT MAX(ctu.CrtTimestamp) AS FollowingDT,
               ctu.ChatTicketRID,
               MAX(ctu.RowID) AS ChatTicketUserRID
        FROM dbo.ChatTicket AS ct
            LEFT JOIN dbo.ChatTicketUser AS ctu
                ON ctu.ChatTicketRID = ct.RowID
                   AND ctu.TickUserStatus = 'START'
            LEFT JOIN dbo.ChatTicketUser AS ctuEnd
                ON ctuEnd.StartChatTicketUserRID = ctu.RowID
                   AND ctuEnd.TickUserStatus = 'END'
        WHERE ctuEnd.RowID IS NULL
              AND ct.RowID = @pTicketRowID
        GROUP BY ctu.ChatTicketRID)
    SELECT ct.RowID,
           sacr.DialCode,
           sacr.Tel,
           sacr.UserName,
           sacr.ChatUserId,
           car.RoomId,
           ct.CrtTimestamp AS TicketStartDT,
           ct.TicketStatus,
           ct.UpdDT,
           ctu.CrtTimestamp AS FollowingDT,
           mu.wCName AS FollowingUserName,
           ctu.UserRID AS FollowingUserRID
    FROM dbo.ChatTicket AS ct
        INNER JOIN dbo.ChatAccountRoom AS car
            ON car.RowID = ct.ChatAccountRoomRID
        INNER JOIN dbo.SupremeAgentChatRoom AS sacr
            ON car.ChatUserId = sacr.ChatUserId
        LEFT JOIN cteTicketUser AS ctetu
            ON ctetu.ChatTicketRID = ct.RowID
        LEFT JOIN dbo.ChatTicketUser AS ctu
            ON ctu.ChatTicketRID = ctetu.ChatTicketRID
               AND ctu.RowID = ctetu.ChatTicketUserRID
        LEFT JOIN RollsMary.dbo.mUsr AS mu
            ON mu.RowID = ctu.UserRID
    WHERE ct.RowID = @pTicketRowID;

END;




GO
