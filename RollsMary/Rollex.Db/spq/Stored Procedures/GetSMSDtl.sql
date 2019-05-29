CREATE PROCEDURE [spq].[GetSMSDtl]
	@pRefRowID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
	WITH cteData AS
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
		FROM [dbo].[eSMSDtl] AS el
		WHERE ISNULL(el.wAppsID,'') = '' AND
			  (el.wRefRowID = @pRefRowID)
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData
			)
	SELECT * FROM cteData,cteCnt
END
