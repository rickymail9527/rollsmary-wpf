SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAppointmentPitRequestList]
(
/*
		Finance App
		13.5 Get Appointment Pit Request List 戶口交易-獲取戶口預約服務列表

		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  5, '1900-01-01 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'
		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  5, '2020-09-07 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'	
		EXEC [apiGet].[Finance_GetAppointmentPitRequestList]  5, '1900-01-01 00:00:00.0000000',  '2020-09-07 00:00:00.0000000'

*/
		@pAgentCodeIn			VARCHAR(14) = '',
		@pCustReferRID			BIGINT = 0,
		@pTop					INT = 5,
		@pStartDate				DATETIME2(7) = '1900-01-01 00:00:00.0000000',
		@pEndDate				DATETIME2(7) = '9999-12-31 23:59:59.9999999',
		@pStartDateMin			CHAR(1) = 'Y',
		@pEndDateMax			CHAR(1) = 'Y'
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

	SELECT	TOP (@pTop)
			ptra.RowID,
            ptra.CompNo,
            ptra.CageCodeIn,
            ptra.TicketNumber,
            ptra.AgentCodeIn,
            ptra.CustType,
            ptra.CustReferRID,
            ptra.CustName,
            ptra.CustTel,
            ptra.TranType,
            ptra.RecStatus,
            ptra.ResponseRemark,
            ptra.UUID,
            ptra.IVRPwd,
            ptra.SeqNo,
            ptra.AuthAgentCodeIn,
            ptra.ImportRID,
            ptra.IVRType,
            ptra.AppointmentDT,
            ptra.RequestID,
            ptra.TableTranRID,
            ptra.AppointmentCode,
            ptra.Title,
            ptra.AppointmentContent,
            ptra.ShowType,
            ptra.CurrCode,
            ptra.Amt,
            ptra.CancelReason,
            ptra.LoginAppAgentCodeIn,
            ptra.UpdBy,
            ptra.UpdDT,
			mc.wCName AS CompCName ,
			(CASE WHEN ptra.RecStatus = 'C' 
				  THEN 'E'
				  WHEN  ptra.AppointmentDT <= dateadd(minute,+15,getdate())
				  THEN 'E'
				  ELSE 'A'
			 END
			) AS RequestStatus
	FROM dbo.PitTranRequest_Api ptra 
	INNER JOIN RollsMary.dbo.mCompany mc ON mc.wCompNo = ptra.CompNo
	WHERE ptra.RecStatus = 'A' OR  ptra.RecStatus = 'C'
			AND (ptra.UpdDT < @pStartDate OR @pStartDate ='1900-01-01 00:00:00.0000000')
			AND (ptra.UpdDT > @pEndDate OR @pEndDate ='9999-12-31 23:59:59.9999999')	
			AND (ptra.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
			AND (ptra.CustReferRID = @pCustReferRID)
	ORDER BY
			CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate ='9999-12-31 23:59:59.9999999'  THEN ptra.UpdDT END DESC,
			CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate <> '9999-12-31 23:59:59.9999999' THEN ptra.UpdDT END ASC,
			CASE WHEN @pEndDate ='9999-12-31 23:59:59.9999999' AND @pStartDate <> '1900-01-01 00:00:00.0000000' THEN ptra.UpdDT END DESC,
			CASE WHEN @pStartDate <> '1900-01-01 00:00:00.0000000' AND @pEndDate <>'9999-12-31 23:59:59.9999999'  THEN ptra.UpdDT END DESC
		
END



GO
