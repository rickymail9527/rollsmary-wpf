SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetAppointmentPitRequestDtl]
(
/*
	Finance App
	13.6 Get Appointment Pit Request Service Detail 戶口交易-獲取戶口預約服務詳情

	EXEC [apiGet].[Finance_GetAppointmentPitRequestDtl] '20200908084026087_9700_PIT'


*/
	@pUUID					VARCHAR(30)
)
AS
BEGIN

	DECLARE @sDialCode	NVARCHAR(14) = '',
			@sTel		NVARCHAR(14) = '',
			@sPlus		INT = 0,
			@sMinus		INT = 0;

	SET NOCOUNT ON;
	SELECT	ptra.RowID,
            ptra.CompNo,
            ptra.CageCodeIn,
            ptra.TicketNumber,
            ptra.AgentCodeIn,
			ma.wAgentCode	AS AgentCode,
			ma.wCName		AS AgentCName,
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
			authma.wAgentCode	AS AuthAgentCode,
			authma.wCName		AS AuthAgentCName,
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
			(CASE WHEN ptra.TableTranRID = 0 THEN 'PIT' ELSE 'VIPROOM' END) AS 'RoomType',
			(CASE 
				WHEN (SELECT CHARINDEX('+', ptra.CustTel)) > 0
				THEN (SUBSTRING(ptra.CustTel, (CHARINDEX('+', ptra.CustTel))+1, (CHARINDEX('-', ptra.CustTel))-2))
				ELSE ''
				END
			) AS DialCode,
			(CASE 
				WHEN (SELECT CHARINDEX('-', ptra.CustTel)) > 0
				THEN (SUBSTRING(ptra.CustTel, (CHARINDEX('-', ptra.CustTel))+1, (CHARINDEX('-', ptra.CustTel)+50)))
				ELSE 
				ptra.CustTel
				END
			) AS PhoneNo
	FROM dbo.PitTranRequest_Api ptra 
	LEFT JOIN RollsMary.dbo.mAgent ma ON ptra.AgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent authma ON ptra.AuthAgentCodeIn = authma.wAgentCodeIn
	WHERE ptra.UUID = @pUUID AND (ptra.RecStatus = 'A' OR  ptra.RecStatus = 'C')


END



GO
