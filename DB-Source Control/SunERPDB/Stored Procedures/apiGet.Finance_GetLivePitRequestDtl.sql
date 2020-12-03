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
           falpr.RequestType,
           falpr.CreateAgentCodeIn,
           falpr.CreateDialCode,
           falpr.CreateTel,
           falpr.Title,
           falpr.CompNo,
           falpr.CageCodeIn,
           falpr.CrtTimestamp,
           falpr.AgentCodeIn,
		   ma.wAgentCode AS AgentCode,
		   ma.wAgentCode_Display AS AgentCode_Display,
           falpr.AgentName,
           falpr.CustType,
           falpr.CustReferRID,
           falpr.CustName,
           falpr.CustTel,
           falpr.LoginAppAgentCodeIn,
           falpr.TranType,
           falpr.SeqNo,
           falpr.TableTranRID,
           falpr.ShowType,
           falpr.CurrCode,
           falpr.Amt,
           falpr.ResponseRemark,
           falpr.AppointmentCode,
           falpr.AppointmentDT,
           falpr.RequestID,
           falpr.AuthAgentCodeIn,
           falpr.IVRType,
           falpr.IVRPwd,
           falpr.UUID,
           falpr.TicketNumber,
           falpr.RecStatus,
           falpr.UpdBy,
           falpr.UpdDT
	FROM dbo.FinanceAppsPitRequest falpr 
	LEFT JOIN RollsMary.dbo.mAgent ma ON falpr.AgentCodeIn = ma.wAgentCodeIn
	WHERE falpr.UUID = @pUUID AND falpr.RecStatus = 'A' AND  falpr.RequestType = 'LIVE'
	
END



GO
