SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUN_GetAgentProfileDefaultSet]
    (
        /*	
		******test1 SCHEMA  2019-06-19即將刪除 舊的AgentProfile SP,  已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
		SUN API V2
	 3. Get Agent Profile DefaultSet 下線預設條件
	 取得下線預設條件(zeplin:Taro-個人化設定-下線預設條件)

	 exec [apiGet].[SUN_GetAgentProfileDefaultSet] '1000010180'
*/
        @pAgentCodeIn VARCHAR(14)
    )
AS
BEGIN
    SET NOCOUNT ON;

    SELECT apo.AgentCodeIn,
           apo.CallBeforeIOU,
           apo.NotifyRollingCash,
		   apo.ReceivePromoSMS,
		   apo.AllowChipInvoice,
		   apo.AllowWithdrawWin,
		   apo.CreditAmt,
		   apo.CreditDay,
		   apo.MthEndComm,
		   apo.MthEndSharePoint,
		   apo.MthEndNoSharePoint
    FROM   dbo.AgentProfileOthers apo
    WHERE  apo.AgentCodeIn = @pAgentCodeIn
		   AND apo.UseDefaultSet = 'Y'
           AND RecStatus = 'A';


END;
GO
