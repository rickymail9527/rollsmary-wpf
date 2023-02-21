SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetLivePitRequestList]
(
/*
	Finance App
	13.3 Get Live Pit Request List  戶口交易-獲取戶口交易服務列表

	EXEC [apiGet].[Finance_GetLivePitRequestList] '1000031235',  '',  '',  5, '1900-01-01 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'
	EXEC [apiGet].[Finance_GetLivePitRequestList] '1000031235',  '',  '',  5, '2020-09-07 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'
	EXEC [apiGet].[Finance_GetLivePitRequestList] '1000031235',  '',  '',  5, '1900-01-01 00:00:00.0000000',  '2020-09-07 00:00:00.0000000'
	EXEC [apiGet].[Finance_GetLivePitRequestList] '1000031235',  '',  '',  5, '',  ''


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
	WHERE falpr.RecStatus = 'A' AND falpr.RequestType = 'LIVE'
		AND (falpr.UpdDT < @pStartDate OR @pStartDate ='1900-01-01 00:00:00.0000000')
		AND (falpr.UpdDT > @pEndDate OR @pEndDate ='9999-12-31 23:59:59.9999999')	
		AND (falpr.CreateAgentCodeIn = @pCreateAgentCodeIn )
		AND (falpr.CreateDialCode = @pCreateDialCode  OR　ISNULL(@pCreateDialCode,'') = '')
		AND (falpr.CreateTel = @pCreateTel OR　ISNULL(@pCreateTel,'') = '')
	ORDER BY
		CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate ='9999-12-31 23:59:59.9999999'  THEN falpr.UpdDT END DESC,
		CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate <> '9999-12-31 23:59:59.9999999' THEN falpr.UpdDT END ASC,
		CASE WHEN @pEndDate ='9999-12-31 23:59:59.9999999' AND @pStartDate <> '1900-01-01 00:00:00.0000000' THEN falpr.UpdDT END DESC,
		CASE WHEN @pStartDate <> '1900-01-01 00:00:00.0000000' AND @pEndDate <>'9999-12-31 23:59:59.9999999'  THEN falpr.UpdDT END DESC
	
	
END



GO
