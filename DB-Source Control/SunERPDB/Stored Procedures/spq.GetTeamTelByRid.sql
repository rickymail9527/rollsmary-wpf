SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetTeamTelByRid]
(
    @pTeamRid BIGINT = 0
/*
		exec spq.GetUsrSMSTel '1000010180', 0, 'AGENT', '', 'SMS_STORE'
	*/
)
AS

BEGIN
    SET NOCOUNT ON;

    SELECT RowID,
           AgentCodeIn,
           CustomerRID,
		   FlowType,
		   UserLineGrp,
		   DialCode,
	       Tel,
	       SMSGrp,
	       ManageLvlAgentCodeIn,
		   Seq,
	       CountryCode,
	       SunBinding,
	       Lang,
	       RefTable,
	       RefRID,
	       RecipientType,
		   IsHoldable ,
		   RecordState=''
	FROM dbo.UsrSMSTel ust
	WHERE ust.RefRID = @pTeamRid AND ust.RefTable = 'mTeam' AND ust.SMSGrp = ''

END;



GO
