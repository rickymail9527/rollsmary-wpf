SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [test1].[GetAgentProfileExt]
(
   /*
    ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
    版面：個人化設定->積分設定/即出設定/B數設定/簽碼設定/下線過期貸款批示

    EXEC [spq].[GetAgentProfileExt] '1000010183'
   */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;

SELECT    ISNULL(ape.RowID,0) AS RowID,ma.wAgentCodeIn as AgentCodeIn, ISNULL(ape.CrtTimestamp,GETDATE()) as CrtTimestamp, ISNULL(ape.PointExpiryPeriod,0) AS PointExpiryPeriod, 
     ISNULL(ape.PointDiscount,0.7) as PointDiscount, 
		 ISNULL(ape.InstHavePoint,'N') AS InstHavePoint, ISNULL(ape.InstIncludeShareArchive,'N') AS InstIncludeShareArchive, ISNULL(ape.InstMthCommLocationGrp,'N') AS InstMthCommLocationGrp, 
		 ISNULL(ape.CanBPlayMaxRatio,'N') AS CanBPlayMaxRatio, 
		  ISNULL(ape.IsBPlaySecretPlay,'') AS IsBPlaySecretPlay, ISNULL(ape.BPlayMaxLimitMultiple,0) AS  BPlayMaxLimitMultiple, ISNULL(ape.CreditDay,0) AS CreditDay, ISNULL(ape.PenaltyRate,0) AS PenaltyRate, 
		  ISNULL(ape.EnableAppsSetting,'N') AS EnableAppsSetting, ISNULL(ape.NotifyBeforeDueDate,0) AS NotifyBeforeDueDate, ISNULL(ape.EnableOverdueApproval,'N') AS EnableOverdueApproval, ISNULL(ape.ConditionOverdueDay,0) AS ConditionOverdueDay, 
		  ISNULL(ape.ConditionOverAmout,0) AS ConditionOverAmout, ISNULL(ape.ApproveRolling,'N') AS ApproveRolling, ISNULL(ape.ApproveWithdrawal,'N') AS ApproveWithdrawal, ISNULL(ape.RecStatus,'A') AS RecStatus, 
		  ISNULL(ape.UpdBy,0) AS UpdBy, ISNULL(ape.UpdDT,GETDATE()) AS UpdDT
 FROM RollsMary.dbo.mAgent ma 
 LEFT JOIN  [dbo].[AgentProfileExt] ape ON ma.wAgentCodeIn = ape.AgentCodeIn AND ISNULL(ape.RecStatus,'A') = 'A'
 WHERE ma.wStatus = 'A' AND ma.wType = 'AGENT' 
   AND ma.wAgentCodeIn = @pAgentCodeIn
END
GO
