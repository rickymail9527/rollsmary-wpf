SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	借貸到期/過期SMS
*/
CREATE PROCEDURE [dbo].[spqGetOperateSMS]
(
	/*		
		exec spqGetOperateSMS '', 'DAILY', '2013/02/06'
		exec spqGetOperateSMS '1000010180', 'DAILY', '2013/02/06'
	*/
	@pAgentCodeIn 		AS 			varchar(14) = null,	
	@pSMSType			as			varchar(50)=null,
	@pDate				AS			DATETIME = NULL
)
AS
BEGIN
	SET NOCOUNT ON	
	--SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;        
	-------------------------------------------------------------------------------
	--- Status (S [Send], CS [Can Send], NS [Not Send])
	Select s.RowID, s.wSMSType, s.wAgentCodeIn, ag.wAgentCode, ag.wCName as wAgentCName, ag.wTelSMS, wOperateTranRID, s.wOperateTranDtlRID,
			s.wMessage, s.wNeedNotSend, 0 as wIsSelect, (CASE WHEN s.wStatus = 'C' THEN 'Y' ELSE 'N' END) as wSend,	
		    s.wStatus, s.wSendDateTime, u.wCName as wUserName, ag.wAgentCode_Display
	From eOperateTranSMS s
		inner join mAgent ag on ag.wAgentCodeIn = s.wAgentCodeIn
		inner join mUsr u on u.RowID = s.wUpdBy
	Where s.wStatus In ('O','C')
		And s.wDate = @pDate
		And (@pAgentCodeIn = '' Or s.wAgentCodeIn = @pAgentCodeIn)
		And (wSMSType = @pSMSType)
END    







GO
