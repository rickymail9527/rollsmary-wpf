SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSDtl_Queue]
	@pRowId bigint
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
	BEGIN TRANSACTION;

	WITH cteAllSMSDtl AS
	(
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang,
			   wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider
		from eSMSDtl WITH (nolock)
		UNION ALL
		Select RowID, wRefRowID, wAgentCodeIn, wTel, wSendDateTime, wStatus, wTranID, wReportDateTime, wDoneDateTime, wLang,
			   wSeqNo, wAppsID, wAppsStatus, wAppReadStatus, wSendSMS, wSMSProvider 
		from arch.vwSMSDtl WITH (nolock)
	)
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
	FROM cteAllSMSDtl WITH (nolock) WHERE RowID = @pRowId

	COMMIT
END
GO
