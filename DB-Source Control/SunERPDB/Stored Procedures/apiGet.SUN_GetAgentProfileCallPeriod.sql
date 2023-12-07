SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileCallPeriod](
	@pAgentCodeIn	VARCHAR(14) = ''
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		版面：個人化設定Api-->14.Get Agent Profile Call Period接收電話時段getAgentProfileCallPeriod
		
		EXEC [apiGet].[SUN_GetAgentProfileCallPeriod] '1000050200'
	*/
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT apcp.RowID AS AgentProfileCallPeriodRID, apcp.AgentCodeIn, apcp.AuthAgentCodeIn, ma.wCName AS AuthAgentName, 
	apcp.UsrSMSTelRID,CONCAT('+',eust.wDialCode,eust.wTel)  AS Tel, apcp.WeekDayList, apcp.StartTime, apcp.EndTime, apcp.TelStatus
	FROM dbo.AgentProfileCallPeriod apcp WITH(NOLOCK)
	INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = apcp.AuthAgentCodeIn
	INNER JOIN RollsMary.dbo.eUsrSMSTel eust WITH(NOLOCK) ON eust.RowID = apcp.UsrSMSTelRID 
	WHERE apcp.AgentCodeIn = @pAgentCodeIn AND apcp.RecStatus = 'A' AND eust.wStatus <> 'T' 

END


GO
