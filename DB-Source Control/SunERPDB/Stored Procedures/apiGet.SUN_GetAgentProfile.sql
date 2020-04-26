SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfile]
(
/*
 ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
SUN API
1.Get Agent Profile 個人化設定

exec [apiGet].[SUN_GetAgentProfile] '1000010180'
*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	DECLARE @sCustCreditCount INT,--獨立客人批額 
			@sCallPeriodCount INT  --接收電話時段 

	--取得獨立客人批額 
	SELECT @sCustCreditCount = COUNT(1) 
		FROM dbo.AgentProfileCustCredit pc
		INNER JOIN dbo.Customer c ON c.RowID = pc.CustomerRID
	    WHERE pc.AgentCodeIn = @pAgentCodeIn  AND pc.RecStatus = 'A' AND c.RecStatus = 'A'

	--取得接收電話時段 
	SELECT @sCallPeriodCount = COUNT(1)
		FROM dbo.AgentProfileCallPeriod pc
		INNER JOIN RollsMary.dbo.mAgent ma ON ma.wAgentCodeIn = pc.AuthAgentCodeIn
	    INNER JOIN RollsMary.dbo.eUsrSMSTel eust ON eust.RowID = pc.UsrSMSTelRID
		WHERE pc.AgentCodeIn = @pAgentCodeIn AND pc.RecStatus = 'A' AND eust.wStatus <> 'T'

	SELECT
		  AgentCodeIn, 		  
		  NotifyBeforeDueDate,--貸款到期前通知 (天)  
		  EnableOverdueApproval, --下線過期貸款批示 Y/N (Y需要, N不需要)  
		  @sCustCreditCount AS CustCreditCount,
		  @sCallPeriodCount AS CallPeriodCount
		FROM dbo.AgentProfileExt WHERE AgentCodeIn = @pAgentCodeIn


END
GO
