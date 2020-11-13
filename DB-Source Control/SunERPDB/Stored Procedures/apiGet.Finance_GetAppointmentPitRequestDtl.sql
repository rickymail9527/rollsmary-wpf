SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAppointmentPitRequestDtl]
(
/*
	Finance App
	13.6 Get Appointment Pit Request Service Detail 戶口交易-獲取戶口預約服務詳情

	EXEC [apiGet].[Finance_GetAppointmentPitRequestDtl] '20201020175915040_9700_PIT' , ''


*/
	@pUUID					VARCHAR(30),
	@pRowID					BIGINT = 0
)
AS
BEGIN

	DECLARE @sDialCode	NVARCHAR(14) = '',
			@sTel		NVARCHAR(14) = '',
			@sPlus		INT = 0,
			@sMinus		INT = 0;

	SET NOCOUNT ON;
	SELECT	falpr.RowID,
            falpr.CompNo,
            falpr.CageCodeIn,
            ISNULL(ptra.TicketNumber,'') AS TicketNumber,
            falpr.AgentCodeIn,
			ISNULL(ma.wAgentCode,'') AS AgentCode,
			ISNULL(ma.wAgentCode_Display,'') AS AgentCode_Display,
			falpr.AgentName	AS AgentCName,
            falpr.CustType,
            falpr.CustReferRID,
            falpr.CustName,
            falpr.CustTel,
            falpr.TranType,
            falpr.RecStatus,
            falpr.ResponseRemark,
            falpr.UUID,
            falpr.SeqNo,
            falpr.AuthAgentCodeIn,
			ISNULL(authma.wAgentCode,'')	AS AuthAgentCode,
			ISNULL(authma.wCName,'')		AS AuthAgentCName,
            falpr.AppointmentDT,
            falpr.RequestID,
            falpr.TableTranRID,
			mt.wRoomCName,
			mt.wTableCName,
            falpr.AppointmentCode,
            falpr.Title,
            ISNULL(ptra.AppointmentContent,'') AS AppointmentContent,
            falpr.ShowType,
            falpr.CurrCode,
            falpr.Amt,
            ISNULL( ptra.CancelReason,'') AS CancelReason,
            falpr.LoginAppAgentCodeIn,
            falpr.UpdBy,
            falpr.UpdDT,
			(CASE WHEN falpr.TableTranRID = 0 THEN 'PIT' ELSE 'VIPROOM' END) AS 'RoomType',
			(CASE 
				WHEN (SELECT CHARINDEX('+', falpr.CustTel)) > 0
				THEN (SUBSTRING(falpr.CustTel, (CHARINDEX('+', falpr.CustTel))+1, (CHARINDEX('-', falpr.CustTel))-2))
				ELSE ''
				END
			) AS DialCode,
			(CASE 
				WHEN (SELECT CHARINDEX('-', falpr.CustTel)) > 0
				THEN (SUBSTRING(falpr.CustTel, (CHARINDEX('-', falpr.CustTel))+1, (CHARINDEX('-', falpr.CustTel)+50)))
				ELSE 
				falpr.CustTel
				END
			) AS PhoneNo
	FROM dbo.FinanceAppsPitRequest falpr 
	LEFT JOIN RollsMary.dbo.mAgent ma ON falpr.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent authma ON falpr.AuthAgentCodeIn = authma.wAgentCodeIn
	LEFT JOIN SUNERP.dbo.PitTranRequest_Api ptra ON falpr.RowID = ptra.ImportRID
	LEFT JOIN (SELECT mt.wTableCodeIn, mt.wRoomCName, mt.wTableCName FROM  RollsMary.dbo.mTable mt) AS mt ON falpr.TableTranRID = mt.wTableCodeIn
	WHERE (falpr.UUID = @pUUID OR falpr.RowID = @pRowID )
		AND (falpr.RecStatus = 'A' OR falpr.RecStatus = 'C') 
		AND falpr.RequestType = 'APPOINTMENT'


END
GO
