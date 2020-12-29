SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [telb].[SCMv3_GetSMSTelbExit] (
	/*
		版面：R#52774,OP#23490,[API] V1 客人離場SMS"離場(電投戶口)", 用QUEUE 發    （聯盟E城）

		exec [telb].[SCMv3_GetSMSTelbExit] 10010107
	*/
	@pAdmissionID BIGINT
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sRollingAmt NUMERIC(18,4)

	SELECT @sRollingAmt = SUM(ttds.Rolling)
	FROM SUNERP.dbo.TelebetTranDailySettlement ttds
	WHERE ttds.AdmissionID = @pAdmissionID

	SELECT tt.AdmissionID AS wAdmissionID, 
		   tt.CompNo AS wCompNo, 
		   tt.CustomerRID AS wCustomerRID, 
		   ttco.FundInAmt AS wCapitalAmt, --本金
		   ttco.WinLoss AS wWinLossAmt, --上下數
		   (ttco.FundInAmt + ttco.WinLoss - ttco.WithdrawalCapital - ttco.WithdrawalWin - ttco.Tips) AS  wTableCheckOutAmt, --離檯數
		   ISNULL(@sRollingAmt,0) AS wRollingAmt
	FROM SUNERP.dbo.TelebetTran tt WITH(NOLOCK)
	INNER JOIN SUNERP.dbo.TelebetTranCheckOut ttco WITH(NOLOCK) ON ttco.AdmissionID = tt.AdmissionID
	WHERE tt.AdmissionID = @pAdmissionID
END
GO
