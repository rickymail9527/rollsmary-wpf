SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROC [spq].[GetAgentProfileCommCondition]
(
  /*
  	 ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
     版面：個人化設定->特批轉碼條件設定

     EXEC [spq].[GetAgentProfileCommCondition] '1000010180'
  */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;

SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, ma.wCName AS AgentCName, ma.wAgentCode_Display AS AgentCodeDisplay,
       ap.RollTypeGroup, ap.ToRollingAmt AS RollingAmt, ap.CommCondition, ap.AdjComm, ap.ExpiryPeriod, 
       ap.RecStatus, ap.UpdBy, ap.UpdDT
FROM [dbo].[AgentProfileCommCondition] ap
INNER JOIN  RollsMary.dbo.mAgent ma ON ap.AgentCodeIn = ma.wAgentCodeIn
WHERE ma.wStatus = 'A' AND ma.wType = 'AGENT' AND ap.RecStatus = 'A' 
      AND ap.AgentCodeIn = @pAgentCodeIn
ORDER BY ap.RollTypeGroup,ap.ToRollingAmt

END
GO
