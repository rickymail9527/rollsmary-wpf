SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileSet]
(
	/*
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		## 6. Get Agent Profile Set 下線戶口設定
		取得下線戶口設定(zeplin:Taro-個人化設定-下線戶口設定-預設條件關)

		exec [apiGet].[SUN_GetAgentProfileSet] '1000010180'
		 exec [apiGet].[SUN_GetAgentProfileSet]  '1000010181'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	
	IF EXISTS(SELECT * FROM dbo.AgentProfileOthers  WHERE AgentCodeIn = @pAgentCodeIn and UseDefaultSet = 'N' AND RecStatus = 'A')
	BEGIN
		SELECT 
			   @pAgentCodeIn AS AgentCodeIn,
			   'N' AS UseDefaultSet ,
			   apo.CallBeforeIOU,
			   apo.CreditAmt,
			   apo.CreditDay,
			   apo.ReceivePromoSMS,
			   apo.AllowChipInvoice,
			   apo.AllowWithdrawWin,
			   apo.NotifyRollingCash
			FROM RollsMary.dbo.mAgent AS ma LEFT JOIN
				dbo.AgentProfileOthers apo ON ma.wAgentCodeIn = apo.AgentCodeIn 
			WHERE ma.wAgentCodeIn = @pAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','I') AND apo.UseDefaultSet = 'N'   AND apo.RecStatus = 'A'
	END
	ELSE
	BEGIN
	   --
       SELECT 
			   @pAgentCodeIn AS AgentCodeIn,
			   'Y' AS UseDefaultSet ,
			   apo.CallBeforeIOU,
			   apo.CreditAmt,
			   apo.CreditDay,
			   apo.ReceivePromoSMS,
			   apo.AllowChipInvoice,
			   apo.AllowWithdrawWin,
			   apo.NotifyRollingCash
			FROM RollsMary.dbo.mAgent AS ma LEFT JOIN
				dbo.AgentProfileOthers apo ON ma.wUpLvlAgentCodeIn = apo.AgentCodeIn 
			WHERE ma.wAgentCodeIn= @pAgentCodeIn AND ma.wType = 'AGENT' AND ma.wStatus IN('A','I') AND apo.UseDefaultSet = 'Y' AND apo.RecStatus = 'A'

	END
END
GO
