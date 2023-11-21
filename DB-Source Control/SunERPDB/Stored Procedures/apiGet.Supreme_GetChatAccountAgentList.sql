SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetChatAccountAgentList](
	@pTicketRowID VARCHAR(20)
)

AS
BEGIN
	SET NOCOUNT ON;

	SELECT eust.wAgentCodeIn AS AgentCodeIn, ma.wAgentCode_Display AS AgentCode_Display, ma.wCName AS AgentCName, IIF(eust.wType = 'AGENT', 'AGENT', ma.wAuthIdentity) AS AuthIdentity 
	FROM dbo.ChatTicket AS ct
	INNER JOIN dbo.ChatAccountRoom AS car ON car.RowID = ct.ChatAccountRoomRID
	INNER JOIN RollsMary.dbo.eUsrSMSTel AS eust ON car.DialCode = eust.wDialCode AND car.Tel = eust.wTel AND eust.wStatus = 'A' AND eust.wSMSGrp = 'TEL_GRP_APP'
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = eust.wAgentCodeIn AND ma.wStatus = 'A'
	WHERE ct.RowID = @pTicketRowID
	
	--SELECT DISTINCT(ma.wAuthIdentity) FROM RollsMary.dbo.mAgent AS ma 

END



GO
