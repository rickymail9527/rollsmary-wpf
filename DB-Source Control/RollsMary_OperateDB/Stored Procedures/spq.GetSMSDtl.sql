SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetSMSDtl]
/*
	版面:	SMS查詢(營運)
	Remark:  用於初始化數據		@LoadSMSDtl  function
*/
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



GO
