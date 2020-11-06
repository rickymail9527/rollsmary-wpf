SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE  PROC [spq].[GetAgentProfileRollingRelated]
(
  /*
    ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
    版面：個人化設定->業績連結設定

    EXEC [spq].[GetAgentProfileRollingRelated] '1000010180'
  */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;

SELECT ap.RowID, ap.CrtTimestamp, ap.AgentCodeIn, 
       ap.RelatedAgentCodeIn,  ma.wCName AS RelatedAgentCName, ma.wAgentCode_Display AS RelatedAgentCodeDisplay,
	   ap.RollTypeCode, ap.RecStatus, ap.UpdBy, ap.UpdDT
FROM [dbo].[AgentProfileRollingRelated] ap
INNER JOIN  RollsMary.dbo.mAgent ma ON ap.RelatedAgentCodeIn = ma.wAgentCodeIn 
WHERE ma.wStatus = 'A' AND ma.wType = 'AGENT' AND ap.RecStatus = 'A' 
     AND ap.AgentCodeIn = @pAgentCodeIn

END
GO
