SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SCM_GetTelebet_Agent_WalletBal] (
	/*
		2018-03-28 R#46140,OP#17393  需要有一個API 比SCM 拎每個AGENT 的錢包金額, 分貨幣

		exec [apiGet].[SCM_GetTelebet_Agent_WalletBal] N'1000010180'
	*/
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT wAgentCodeIn, wCurrCode, wRatio, SUM(ISNULL(wAmount,0)) AS wStoreCashChip
	FROM telb.eTelebetAgentWalletBal WITH(NOLOCK)
	WHERE (wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	GROUP BY wAgentCodeIn, wCurrCode, wRatio
END
GO
