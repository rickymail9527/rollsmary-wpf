SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDtl]
  (
	@pRefRowID BIGINT,
	@pSource as varchar(30)=''
  )
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wSendSMS, wTranID, wReportDateTime, wDoneDateTime,
		wLang, wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSMSProvider,wSource='RollsMary'
		from eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wSendSMS, wTranID, wReportDateTime, wDoneDateTime,
		wLang, wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSMSProvider,wSource='RollsMary'
		from arch.vwSMSDtl WITH (nolock)
		UNION ALL
	    Select RowID, RefRowID AS wRefRowID, AgentCodeIn AS wAgentCodeIn, Tel AS wTel, SendDateTime AS wSendDateTime, RecStatus AS wStatus, SendSMS AS wSendSMS, TranID AS wTranID, ReportDateTime AS wReportDateTime, DoneDateTime AS wDoneDateTime,
		Lang AS wLang, SeqNo AS wSeqNo, AppsID AS wAppsID, AppsStatus  AS wAppsStatus, AppReadStatus AS wAppReadStatus, SMSProvider AS wSMSProvide,wSource='SUNERP'
		from SUNERP.dbo.SMSDtl WITH (nolock)	
	),
	cteData AS
	(
		SELECT  [RowID]
			  ,[wRefRowID]
			  ,[wAgentCodeIn]
			  ,[wTel]
			  ,[wSendDateTime]
			  ,(CASE WHEN wStatus = 'O' AND el.wSendSMS = 'N' THEN 'N' ELSE el.wStatus END) AS wStatus
			  ,[wTranID]
			  ,[wReportDateTime]
			  ,[wDoneDateTime]
			  ,[wLang]
			  ,[wSeqNo]
			  ,[wAppsID]
			  ,[wAppsStatus]
			  ,[wAppReadStatus]
			  ,[wSendSMS]
			  ,[wSMSProvider] 
			  ,[wSource]
		FROM cteAllSMSDtl AS el
		WHERE ISNULL(el.wAppsID,'') = '' AND
			  (el.wRefRowID = @pRefRowID) AND(el.wSource = @pSource OR @pSource='')
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData
			)
	SELECT * FROM cteData,cteCnt
END

GO
