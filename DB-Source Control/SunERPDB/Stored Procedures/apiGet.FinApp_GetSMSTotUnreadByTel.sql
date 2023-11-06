SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[FinApp_GetSMSTotUnreadByTel]
(
	@pAgentCodeIns		VARCHAR(MAX) = '[]',
	@pDialCode 			VARCHAR(5),
	@pTel	  			VARCHAR(20)	
	
	/*
	   Finance App
	   2.5 Get SMS Total Unread By Tel 訊息功能-獲取未讀訊息總數

	   EXEC [apiGet].[FinApp_GetSMSTotUnreadByTel] '["1000010856"]', '853' , '66663300'
	   EXEC [apiGet].[FinApp_GetSMSTotUnreadByTel] '[""]', '853' , '66660000'
	   EXEC [apiGet].[FinApp_GetSMSTotUnreadByTel] '', '853' , '66660000'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pReturnRID BIGINT;

	SELECT DISTINCT
		mUSG.wSMSType, mUSG.wSMSGrp
	INTO #sDataSet_FilterSMSType
	FROM RollsMary.dbo.mUsrSMSGroup mUSG WITH (NOLOCK) 
	WHERE mUSG.wSMSGrp <> 'SMS_GRP_TELEBET'  -- NOT Display TELEBET @20200112
	--mUSG.wDesc NOT LIKE '%?%'
	AND mUSG.wType = 'AGENT'
	AND mUSG.wSMSGrp IN (
		SELECT wCode FROM RollsMary.dbo.mLookUp mLU WHERE mLU.wType = 'ACCT_SMSTELTYPE'
	)

	SELECT COUNT(fas.RowID) AS wTotUnreadCnt 
	FROM dbo.FinanceAppsSMS fas
	INNER JOIN #sDataSet_FilterSMSType mUSG WITH (NOLOCK) ON fas.SMSType = mUSG.wSMSType
	WHERE fas.IsReaded = 'N' 
	AND fas.DialCode = @pDialCode 
	AND fas.Tel = @pTel
	AND (@pAgentCodeIns = '' OR fas.AgentCodeIn IN (SELECT VALUE FROM OPENJSON (@pAgentCodeIns)))

	DROP TABLE IF EXISTS #sDataSet_FilterSMSType
END
GO
