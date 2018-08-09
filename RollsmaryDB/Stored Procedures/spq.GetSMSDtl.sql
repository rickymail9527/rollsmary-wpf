SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDtl]
	@pRefRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;

	WITH cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wSendSMS, wTranID, wReportDateTime, wDoneDateTime,
		wLang, wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSMSProvider
		from eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wSendSMS, wTranID, wReportDateTime, wDoneDateTime,
		wLang, wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSMSProvider 
		from arch.vwSMSDtl WITH (nolock)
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
		FROM cteAllSMSDtl AS el
		WHERE ISNULL(el.wAppsID,'') = '' AND
			  (el.wRefRowID = @pRefRowID)
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData
			)
	SELECT * FROM cteData,cteCnt
END

GO
