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
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang,
			   wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider
		from eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang,
			   wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider 
		from arch.vwSMSDtl WITH (nolock)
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
			  ,wSource='RollsMary'
		FROM cteAllSMSDtl AS el
		WHERE (el.wAppsID IS NULL OR el.wAppsID='') AND
			  (el.RowID = @pRowId)
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData
			)
	SELECT * FROM cteData,cteCnt;
END

GO
