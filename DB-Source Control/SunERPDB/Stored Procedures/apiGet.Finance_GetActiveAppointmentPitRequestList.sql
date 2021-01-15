SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetActiveAppointmentPitRequestList]
(
/*
		Finance App
		13.8 Get Active Appointment Pit Request Service List 戶口交易-獲取生效中戶口預約服務列表

		EXEC [apiGet].[Finance_GetActiveAppointmentPitRequestList]  '1000031235', '853', '123456789'
		EXEC [apiGet].[Finance_GetActiveAppointmentPitRequestList]  '1000031235', '853', '123456789'
		EXEC [apiGet].[Finance_GetActiveAppointmentPitRequestList]  '1000031235', '853', '123456789'
		EXEC [apiGet].[Finance_GetActiveAppointmentPitRequestList]  '1000010856', '853', '66660000'

*/
		@pCreateAgentCodeIn		VARCHAR(14),
		@pCreateDialCode		VARCHAR(5),
		@pCreateTel				VARCHAR(20)
)
AS
BEGIN
	SET NOCOUNT ON;

	;WITH cteActiveFinanceAppsPitRequest AS(
	SELECT
			falpr.RowID,
            falpr.CreateAgentCodeIn,
            falpr.CreateDialCode,
            falpr.CreateTel,
            falpr.Title,
            falpr.CompNo,
            falpr.CageCodeIn,
            falpr.CrtTimestamp,
            falpr.AgentCodeIn,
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
            ISNULL(ptra.TicketNumber,'') AS TicketNumber,
            falpr.RecStatus,
            falpr.UpdBy,
            falpr.UpdDT,
			mc.wCName AS CompCName ,
			(CASE WHEN (falpr.RecStatus = 'C' OR dateadd(minute,+15,falpr.AppointmentDT) < dbo.fnUTC8Now())
					THEN 'E'
				  ELSE 
					'A'
			 END
			)  AS RequestStatus
	FROM dbo.FinanceAppsPitRequest falpr 
	LEFT JOIN SUNERP.dbo.PitTranRequest_Api ptra ON falpr.RowID = ptra.ImportRID
	LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = falpr.CompNo
	WHERE   falpr.RequestType = 'APPOINTMENT'
			AND falpr.RecStatus <> 'T'
			AND (falpr.CreateAgentCodeIn = @pCreateAgentCodeIn )
			AND (falpr.CreateDialCode = @pCreateDialCode )
			AND (falpr.CreateTel = @pCreateTel )	

	),cteTotalCount AS(
		SELECT COUNT(*) AS TotalActive FROM cteActiveFinanceAppsPitRequest  WHERE RequestStatus = 'A'
	)
	SELECT * FROM cteActiveFinanceAppsPitRequest cafaapr
	LEFT JOIN  cteTotalCount ON 1 = 1
	WHERE cafaapr.RequestStatus = 'A'
	
		
END

GO
