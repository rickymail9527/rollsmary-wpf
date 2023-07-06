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
		SELECT sd.RowID,
			   sd.wRefRowID,
			   sd.wAgentCodeIn,
			   sd.wTel,
			   sd.wSendDateTime,
			   sd.wStatus,
			   sd.wSendSMS,
			   sd.wTranID,
			   sd.wReportDateTime,
			   sd.wDoneDateTime,
			   sd.wLang,
			   sd.wSeqNo,
			   sd.wAppsID,
			   sd.wAppsStatus,
			   sd.wAppReadStatus,
			   sd.wSMSProvider,
			   wSource = 'RollsMary',
			   wSender = ''
		FROM dbo.eSMSDtl sd WITH (NOLOCK)
		UNION ALL
	    SELECT 
		   ssd.RowID,
		   ssd.RefRowID AS wRefRowID,
		   ssd.AgentCodeIn AS wAgentCodeIn,
		   ssd.Tel AS wTel,
		   ssd.SendDateTime AS wSendDateTime,
		   ssd.RecStatus AS wStatus,
		   ssd.SendSMS AS wSendSMS,
		   ssd.TranID AS wTranID,
		   ssd.ReportDateTime AS wReportDateTime,
		   ssd.DoneDateTime AS wDoneDateTime,
		   ssd.Lang AS wLang,
		   ssd.SeqNo AS wSeqNo,
		   ssd.AppsID AS wAppsID,
		   ssd.AppsStatus AS wAppsStatus,
		   ssd.AppReadStatus AS wAppReadStatus,
		   ssd.SMSProvider AS wSMSProvide,
		   wSource = 'SUNERP',
		   ses.Sender AS wSender
		FROM SUNERP.dbo.SMSDtl ssd WITH (NOLOCK)
		INNER JOIN SUNERP.dbo.SMS ses WITH (NOLOCK)
		ON ses.RowID = ssd.RefRowID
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
			  ,[wSender]
		FROM cteAllSMSDtl AS el
		WHERE ISNULL(el.wAppsID,'') = '' 
			AND (el.wRefRowID = @pRefRowID) 
			AND (el.wSource = @pSource OR @pSource='')		
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData 
			)
	SELECT * FROM cteData,cteCnt
	ORDER BY wSendDateTime;
END

GO
