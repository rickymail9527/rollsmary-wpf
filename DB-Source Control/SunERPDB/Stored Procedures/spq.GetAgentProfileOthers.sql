SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetAgentProfileOthers]
(
  /*
    ******test1 SCHEMA 2019-06-19即將刪除 舊的AgentProfile SP, 已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
    版面：個人化設定->戶口APPS個人化設定

    EXEC [spq].[GetAgentProfileOthers] '1000010020'
  */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;

SELECT    ma.wAgentCodeIn AS AgentCodeIn, ISNULL(ape.EnableAppsSetting,'N') AS EnableAppsSetting, 'Y' AS UseDefaultSet, 
          apo.CallBeforeIOU, 
		  apo.CreditAmt, 
		  apo.CreditDay, 
		  apo.ReceivePromoSMS, 
		  apo.AllowChipInvoice , 
		  apo.AllowWithdrawWin, 
		  apo.NotifyRollingCash
 FROM  RollsMary.dbo.mAgent ma
 LEFT JOIN [dbo].[AgentProfileExt] ape on ma.wAgentCodeIn = ape.AgentCodeIn
 LEFT JOIN  [dbo].[AgentProfileOthers] apo ON ma.wAgentCodeIn = apo.AgentCodeIn AND  apo.UseDefaultSet = 'Y' AND apo.RecStatus = 'A'
-- LEFT JOIN  [dbo].[AgentProfileOthers] apo2 ON ma.wUpLvlAgentCodeIn = apo2.AgentCodeIn AND  apo2.UseDefaultSet = 'Y' AND apo2.RecStatus = 'A'
 WHERE ma.wStatus IN('A','I') AND ma.wType = 'AGENT' 
   AND ma.wAgentCodeIn = @pAgentCodeIn
END
GO
