SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE VIEW [arch].[vwSMSDtl] AS 

SELECT
[RowID]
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
FROM RollsMary.dbo.eSMSDtl
WHERE 1=0







GO
