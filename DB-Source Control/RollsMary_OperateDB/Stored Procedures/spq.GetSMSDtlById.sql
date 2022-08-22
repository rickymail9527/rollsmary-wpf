SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetSMSDtlById]
/*
	版面:	SMS查詢(營運)
	Remark:  重發		@OnResendSMS  function
*/
	@pRowId BIGINT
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
		FROM [dbo].[eSMSDtl] AS el
		WHERE (el.wAppsID IS NULL OR el.wAppsID='') AND
			  (el.RowID = @pRowId)
		),cteCnt as(
			SELECT COUNT(*) AS wRecordCount FROM cteData
			)
	SELECT * FROM cteData,cteCnt;
END



GO
