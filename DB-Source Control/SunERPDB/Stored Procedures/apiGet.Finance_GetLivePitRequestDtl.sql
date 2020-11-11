SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetLivePitRequestDtl]
(
/*
	Finance App
	13.4 Get Live Pit Request Detail  戶口交易-獲取戶口交易服務詳情

	EXEC [apiGet].[Finance_GetLivePitRequestDtl] @pUUID = '20200915091606777_9700_PIT'
*/
	@pUUID					VARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT falpr.RowID,
           falpr.QRCodeID,
           falpr.CompNo,
           falpr.CageCodeIn,
           falpr.AgentCodeIn,
           falpr.CustReferRID,
           falpr.CustName,
           falpr.CustTel,
           falpr.TranType,
           falpr.ResponseRemark,
           falpr.AppointmentCode,
           falpr.Title,
           falpr.CurrCode,
           falpr.Amt,
           falpr.UpdBy,
           falpr.UpdDT,
           falpr.RecStatus,
           falpr.UUID,
           ma.wAgentCode,
           ma.wCName,
		   falpr.LoginAgentCodeIn
	FROM dbo.FinanceAppLivePitRequest falpr 
	LEFT JOIN RollsMary.dbo.mAgent ma ON falpr.AgentCodeIn = ma.wAgentCodeIn
	WHERE falpr.UUID = @pUUID AND falpr.RecStatus = 'A'
	
END



GO
