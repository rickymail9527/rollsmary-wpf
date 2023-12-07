SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentProfileOthers_ByAgentCodeIn]
(
  /*
	******test1 SCHEMA 2019-06-19即將刪除 舊的AgentProfile SP, 已經不用,刪除Code後就將這個sp 改爲 test1 SCHEMA ********
    版面：RollsMary穫取 個人化設定中上線給当前戶口的設定
		 OP#24155,[UI] 新增客戶關閉下線暫存提示 及 提取贏錢提示
	Remark：這個sp中，如果沒拿到当前戶口的設定，就是默認可以通過

    EXEC [spq].[GetAgentProfileOthers_ByAgentCodeIn] '1000010180'
  */

   @pAgentCodeIn  VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT ma.wAgentCodeIn AS AgentCodeIn,
			COALESCE(apo.UseDefaultSet,apoUpLvl.UseDefaultSet,'Y') AS UseDefaultSet,
			COALESCE(apo.CallBeforeIOU,apoUpLvl.CallBeforeIOU,'Y') AS CallBeforeIOU,
			COALESCE(apo.CreditAmt,apoUpLvl.CreditAmt,0) AS CreditAmt,
			COALESCE(apo.CreditDay,apoUpLvl.CreditDay,0) AS CreditDay,
			COALESCE(apo.ReceivePromoSMS,apoUpLvl.ReceivePromoSMS,'Y') AS ReceivePromoSMS,
			COALESCE(apo.AllowChipInvoice,apoUpLvl.AllowChipInvoice,'Y') AS AllowChipInvoice,
			COALESCE(apo.AllowWithdrawWin,apoUpLvl.AllowWithdrawWin,'Y') AS AllowWithdrawWin,
			COALESCE(apo.NotifyRollingCash,apoUpLvl.NotifyRollingCash,'Y') AS NotifyRollingCash
	FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
	LEFT JOIN dbo.AgentProfileOthers apo WITH(NOLOCK) ON apo.AgentCodeIn = ma.wAgentCodeIn AND apo.UseDefaultSet = 'N' AND apo.RecStatus = 'A'
	LEFT JOIN dbo.AgentProfileOthers apoUpLvl WITH(NOLOCK) ON apoUpLvl.AgentCodeIn = ma.wUpLvlAgentCodeIn AND apoUpLvl.UseDefaultSet = 'Y' AND apoUpLvl.RecStatus = 'A'
	WHERE ma.wAgentCodeIn = @pAgentCodeIn AND
			ma.wType = 'AGENT' AND
			ma.wStatus = 'A'
END
GO
