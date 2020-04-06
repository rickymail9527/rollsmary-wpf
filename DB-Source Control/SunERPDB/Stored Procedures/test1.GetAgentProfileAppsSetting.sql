SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROC [test1].[GetAgentProfileAppsSetting]
(
   /*
   	 ******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
    版面：RollsMary -> 获取個人化設定AppsSetting

    EXEC [spq].[GetAgentProfileAppsSetting] '1000010209'
   */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
SET NOCOUNT ON;

;WITH cteIOU AS (
	SELECT wAgentCodeIn,miou.wAmount,  --貸款金額 
		  DATEDIFF(DAY,ISNULL(miou.wCheckOutDateTime,miou.wCurDateTime),dbo.fnUTC8Now()) + 1 - miou.wCreditDay AS wOverdueDays --過期天數
	FROM RollsMary.dbo.mAgentIOU miou
),cteAppsSetting AS (
SELECT    ma.wAgentCodeIn as AgentCodeIn
			  ,ISNULL(ape.EnableAppsSetting,'N') AS EnableAppsSetting
			  ,ISNULL(ape.NotifyBeforeDueDate,0) AS NotifyBeforeDueDate
			  ,ISNULL(ape.EnableOverdueApproval,'N') AS EnableOverdueApproval
			  ,ISNULL(ape.ConditionOverdueDay,0) AS ConditionOverdueDay 
			  ,ISNULL(ape.ConditionOverAmout,0) AS ConditionOverAmout
			  ,ISNULL(ape.ApproveRolling,'N') AS ApproveRolling
			  ,ISNULL(ape.ApproveWithdrawal,'N') AS ApproveWithdrawal 
			  ,CallBeforeIOU = ISNULL(apo1.CallBeforeIOU,ISNULL(apo2.CallBeforeIOU,'N')) 
			  ,CreditAmt = ISNULL(apo1.CreditAmt,ISNULL(apo2.CreditAmt,0)) 
			  ,CreditDay = ISNULL(apo1.CreditDay,ISNULL(apo2.CreditDay,0)) 
			  ,ReceivePromoSMS = ISNULL(apo1.ReceivePromoSMS,ISNULL(apo2.ReceivePromoSMS,'N')) 
			  ,AllowChipInvoice = ISNULL(apo1.AllowChipInvoice,ISNULL(apo2.AllowChipInvoice,'N')) 
			,AllowWithdrawWin = ISNULL(apo1.AllowWithdrawWin,ISNULL(apo2.AllowWithdrawWin,'N')) 
			,NotifyRollingCash = ISNULL(apo1.NotifyRollingCash,ISNULL(apo2.NotifyRollingCash,'N')) 
			,MthEndComm = ISNULL(apo1.MthEndComm,ISNULL(apo2.MthEndComm,0)) 
			,MthEndSharePoint = ISNULL(apo1.MthEndSharePoint,ISNULL(apo2.MthEndSharePoint,0)) 
			,MthEndNoSharePoint = ISNULL(apo1.MthEndNoSharePoint,ISNULL(apo2.MthEndNoSharePoint,0))
	 FROM RollsMary.dbo.mAgent ma 
	 LEFT JOIN  dbo.AgentProfileExt ape ON ma.wUpLvlAgentCodeIn = ape.AgentCodeIn AND ape.RecStatus = 'A'
	 LEFT JOIN  dbo.AgentProfileOthers apo1 ON ma.wAgentCodeIn = apo1.AgentCodeIn AND apo1.UseDefaultSet = 'N' AND apo1.RecStatus = 'A'
	 LEFT JOIN  dbo.AgentProfileOthers apo2 ON ma.wUpLvlAgentCodeIn = apo2.AgentCodeIn AND apo2.UseDefaultSet = 'Y' AND apo2.RecStatus = 'A'
	 WHERE ma.wStatus IN('A','I') AND ma.wType = 'AGENT' AND ma.wAgentCodeIn = @pAgentCodeIn
)
SELECT ast.*, 
       IsOverCondition = CASE WHEN ast.EnableAppsSetting = 'Y' AND ISNULL(iou.wAmount,0) > ast.ConditionOverAmout 
	                          THEN 'Y' ELSE 'N' END  --是否超出設定的貸款過期天期 & 貸款金額
FROM cteAppsSetting ast
LEFT JOIN (
	SELECT wAgentCodeIn,SUM(wAmount) AS wAmount 
	FROM cteIOU WHERE wOverdueDays > (SELECT ConditionOverdueDay FROM cteAppsSetting) 
	GROUP BY wAgentCodeIn
) iou ON iou.wAgentCodeIn = ast.AgentCodeIn

END
GO
