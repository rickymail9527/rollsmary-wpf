SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDtlById]
	@pRowId BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteAllSMSDtl AS
	(
		Select  sd.RowID,
                sd.RefRowID AS wRefRowID,
                sd.AgentCodeIn AS wAgentCodeIn,
                sd.Tel AS wTel,
                sd.SendDateTime AS wSendDateTime,
                sd.RecStatus AS wStatus,
                sd.TranID AS wTranID,
                sd.ReportDateTime AS wReportDateTime,
                sd.DoneDateTime AS wDoneDateTime,
                sd.Lang AS wLang,
                sd.SeqNo AS wSeqNo,
                sd.AppsID AS wAppsID,
                sd.AppsStatus AS wAppsStatus,
                sd.AppReadStatus AS wAppReadStatus,
                sd.SendSMS AS wSendSMS,
                sd.SMSProvider AS wSMSProvider,
				es.Sender AS wSender
		from SMSDtl sd WITH (nolock)
		INNER JOIN dbo.SMS es WITH (NOLOCK)
		ON sd.RefRowID = es.RowID
	),
	cteData AS
	(
		SELECT  [RowID]
			  ,[wRefRowID]
			  ,[wAgentCodeIn]
			  ,[wTel]
			  ,[wSendDateTime]
			  ,[wStatus]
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
			  ,wSource='SUNERP'
			  ,wSender
		FROM cteAllSMSDtl AS el
		WHERE (el.wAppsID IS NULL OR el.wAppsID='') AND
			  (el.RowID = @pRowId)
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData
			)
	SELECT * FROM cteData,cteCnt;
END

GO
