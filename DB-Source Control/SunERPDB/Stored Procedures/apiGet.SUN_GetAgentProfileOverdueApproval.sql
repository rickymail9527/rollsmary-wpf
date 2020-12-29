SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUN_GetAgentProfileOverdueApproval]
(
    @pAgentCodeIn VARCHAR(14)
	/*
	    ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
       版面:個人化設定API-下線過期貸款批示

	   EXEC [apiGet].[SUN_GetAgentProfileOverdueApproval]  '1000010180'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT  AgentCodeIn,
	        EnableOverdueApproval, 
			ConditionOverdueDay, 
			ConditionOverAmout, 
			ApproveRolling, 
			ApproveWithdrawal 
	FROM  dbo.AgentProfileExt
	WHERE RecStatus = 'A' AND AgentCodeIn = @pAgentCodeIn

END
GO
