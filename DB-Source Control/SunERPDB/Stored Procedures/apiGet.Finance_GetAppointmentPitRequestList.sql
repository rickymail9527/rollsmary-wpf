SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAppointmentPitRequestList]
(
/*
		Finance App
		13.5 Get Appointment Pit Request List 戶口交易-獲取戶口預約服務列表

		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  '1000031235', '853', '123456789', 5, '1900-01-01 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'
		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  '1000031235', '853', '123456789', 5, '2020-09-07 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'	
		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  '1000031235', '853', '123456789', 5, '1900-01-01 00:00:00.0000000',  '2020-09-07 00:00:00.0000000'

		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  '1000010856', '853', '66660000', 99, '1900-01-01 00:00:00.0000000',  '2020-09-07 00:00:00.0000000'

*/
		@pCreateAgentCodeIn		VARCHAR(14),
		@pCreateDialCode		VARCHAR(5),
		@pCreateTel				VARCHAR(20),
		@pTop					INT = 5,
		@pStartDate				DATETIME2(7) = '1900-01-01 00:00:00.0000000',
		@pEndDate				DATETIME2(7) = '9999-12-31 23:59:59.9999999',
		@pStartDateMin			CHAR(1) = 'N',
		@pEndDateMax			CHAR(1) = 'N'
)
AS
BEGIN
	SET NOCOUNT ON;

	IF (@pStartDateMin = 'Y')
	BEGIN
		SET @pStartDate = '1900-01-01 00:00:00.0000000';
	END

		IF (@pEndDateMax = 'Y')
	BEGIN
		SET @pEndDate = '9999-12-31 23:59:59.9999999';
	END

	SELECT TOP (@pTop)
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
			) AS RequestStatus
	FROM dbo.FinanceAppsPitRequest falpr 
	LEFT JOIN SUNERP.dbo.PitTranRequest_Api ptra ON falpr.RowID = ptra.ImportRID
	LEFT JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = falpr.CompNo
	WHERE   falpr.RequestType = 'APPOINTMENT'
			AND (falpr.RecStatus = 'A' OR  falpr.RecStatus = 'C')
			AND (falpr.UpdDT < @pStartDate OR @pStartDate ='1900-01-01 00:00:00.0000000')
			AND (falpr.UpdDT > @pEndDate OR @pEndDate ='9999-12-31 23:59:59.9999999')	
			AND (falpr.CreateAgentCodeIn = @pCreateAgentCodeIn )
			AND (falpr.CreateDialCode = @pCreateDialCode )
			AND (falpr.CreateTel = @pCreateTel )	
	ORDER BY
			CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate ='9999-12-31 23:59:59.9999999'  THEN falpr.UpdDT END DESC,
			CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate <> '9999-12-31 23:59:59.9999999' THEN falpr.UpdDT END ASC,
			CASE WHEN @pEndDate ='9999-12-31 23:59:59.9999999' AND @pStartDate <> '1900-01-01 00:00:00.0000000' THEN falpr.UpdDT END DESC,
			CASE WHEN @pStartDate <> '1900-01-01 00:00:00.0000000' AND @pEndDate <>'9999-12-31 23:59:59.9999999'  THEN falpr.UpdDT END DESC
		
END

GO
