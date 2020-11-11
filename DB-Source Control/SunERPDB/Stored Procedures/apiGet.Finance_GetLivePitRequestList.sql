SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetLivePitRequestList]
(
/*
	Finance App
	13.3 Get Live Pit Request List  戶口交易-獲取戶口交易服務列表

	EXEC [apiGet].[Finance_GetLivePitRequestList] '', 0, 5, '1900-01-01 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'
	EXEC [apiGet].[Finance_GetLivePitRequestList] '', 0, 5, '2020-09-07 00:00:00.0000000',  '9999-12-31 23:59:59.9999999'
	EXEC [apiGet].[Finance_GetLivePitRequestList] '', 0, 5, '1900-01-01 00:00:00.0000000',  '2020-09-07 00:00:00.0000000'
	EXEC [apiGet].[Finance_GetLivePitRequestList] '', 0, 5, '',  ''
	EXEC [apiGet].[Finance_GetLivePitRequestList] '', 1000049257, 5, '',  ''
	EXEC [apiGet].[Finance_GetLivePitRequestList] '', 0, 5, '',  ''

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


	--SELECT TOP (@pTop)
	SELECT 
		   falpr.RowID,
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
		   falpr.UUID
	FROM dbo.FinanceAppLivePitRequest falpr
	WHERE falpr.RecStatus = 'A'
		AND (falpr.UpdDT < @pStartDate OR @pStartDate ='1900-01-01 00:00:00.0000000')
		AND (falpr.UpdDT > @pEndDate OR @pEndDate ='9999-12-31 23:59:59.9999999')	
		AND (falpr.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
		AND (falpr.CustReferRID = @pCustReferRID AND @pCustReferRID <> 0)
	ORDER BY
		CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate ='9999-12-31 23:59:59.9999999'  THEN falpr.UpdDT END DESC,
		CASE WHEN @pStartDate ='1900-01-01 00:00:00.0000000' AND @pEndDate <> '9999-12-31 23:59:59.9999999' THEN falpr.UpdDT END ASC,
		CASE WHEN @pEndDate ='9999-12-31 23:59:59.9999999' AND @pStartDate <> '1900-01-01 00:00:00.0000000' THEN falpr.UpdDT END DESC,
		CASE WHEN @pStartDate <> '1900-01-01 00:00:00.0000000' AND @pEndDate <>'9999-12-31 23:59:59.9999999'  THEN falpr.UpdDT END DESC
	


	
END



GO
