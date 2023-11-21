SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [apiGet].[RS_APP_GetAccountList]
	@pDialCode VARCHAR(5),
	@pTel VARCHAR(20)
AS
BEGIN
	
	SET NOCOUNT ON;
   
	SELECT ma.wAgentCodeIn AS AgentCodeIn, ma.wAgentCode AS AgentCode
		FROM Rollsmary.dbo.eUsrSMSTel eust
			INNER JOIN Rollsmary.dbo.mAgent ma 
				ON ma.wAgentCodeIn = eust.wAgentCodeIn
			WHERE eust.wSMSGrp = 'TEL_GRP_APP' AND
				eust.wDialCode = @pDialCode AND
				eust.wTel = @pTel AND
				eust.wStatus = 'A' AND
				ma.wStatus IN ('A', 'I') AND
				ma.wType = 'AGENT'

END
GO
