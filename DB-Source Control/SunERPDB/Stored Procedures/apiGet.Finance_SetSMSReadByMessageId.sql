SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_SetSMSReadByMessageId]
(
		
	@pAgentCodeIn		VARCHAR(14),
	@pDialCode 			VARCHAR(5),
	@pTel	  			VARCHAR(20),		
	@pCompNo			INT,					--公司編號
	@pMessageId			VARCHAR(14)	
	
	/*
	   Finance App
	   10.4 Set SMS Read By MessageId 訊息功能-設置已讀訊息

	   EXEC [apiGet].[Finance_SetSMSReadByMessageId] '1000010016', '90' , '62290222', 1234567892, '123'
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pJsonData				NVARCHAR(MAX),
			@pTotalUnread			BIGINT,
			@pUnreadRowID			BIGINT;

	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200),
	        @pReturnRID BIGINT;

	/* DBML*/
	--SELECT * FROM dbo.FinanceAppsSMS 

	SET @pJsonData =  (
		SELECT
			wDialCode = @pDialCode,
			wTel = @pTel,
			wAgentCodeIn = @pAgentCodeIn,
			wCompNo = @pCompNo,
			wMessageId = @pMessageId,
			wIsReaded = 'Y',
			wReadDT = dbo.fnUTC8Now()	
		FOR JSON PATH
	);


	 EXEC SUNERP.spa.SetProcessFinanceAppsSMS @pActionType = 'UPDATE_SMS_AS_READ',               -- char(30)
	                                          @pJsonData = @pJsonData,                -- nvarchar(max)
	                                          @pErrCode = @pErrCode OUTPUT,    -- int
	                                          @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
	                                          @pReturnRID = @pReturnRID OUTPUT -- bigint

	
	--------Undate Total Unread----------
	SET @pTotalUnread = (SELECT COUNT(fasms.RowID) FROM FinanceAppsSMS fasms WHERE fasms.DialCode = @pDialCode AND fasms.Tel = @pTel AND fasms.CompNo = @pCompNo AND fasms.AgentCodeIn = @pAgentCodeIn);

	IF ((SELECT COUNT(fasmscb.RowID) FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.DialCode = @pDialCode AND fasmscb.Tel = @pTel AND fasmscb.CompNo = @pCompNo AND fasmscb.AgentCodeIn = @pAgentCodeIn)> 0)
	BEGIN

		SET @pUnreadRowID = (SELECT TOP 1 fasmscb.RowID FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.DialCode = @pDialCode AND fasmscb.Tel = @pTel AND fasmscb.CompNo = @pCompNo AND fasmscb.AgentCodeIn = @pAgentCodeIn)
		--Update

		SET @pJsonData =  (
		SELECT
			wRowID = @pUnreadRowID,
			wTotUnreadCnt = @pUnreadRowID
			FOR JSON PATH
		);

		EXEC SUNERP.spa.SetFinanceAppsSMSCntBal @pActionType = 'R',                -- char(1)
		                                        @pJsonData = @pJsonData,                 -- nvarchar(max)
		                                        @pErrCode = @pErrCode OUTPUT,    -- int
		                                        @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
		                                        @pReturnRID = @pReturnRID OUTPUT -- bigint


			
	END
	ELSE
	BEGIN
		--Create 

		SET @pJsonData =  (
			SELECT
				wDialCode = @pDialCode,
				wTel = @pTel,
				wAgentCodeIn = @pAgentCodeIn,
				wCompNo = @pCompNo,
				wTotUnreadCnt = @pUnreadRowID
				FOR JSON PATH
		);

		EXEC SUNERP.spa.SetFinanceAppsSMSCntBal @pActionType = 'I',                -- char(1)
												@pJsonData = @pJsonData,                 -- nvarchar(max)
												@pErrCode = @pErrCode OUTPUT,    -- int
												@pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
												@pReturnRID = @pReturnRID OUTPUT -- bigint
	END

	------------------
	SELECT RowID,
           DialCode,
           Tel,
           AgentCodeIn,
           CompNo,
           CrtTimestamp,
           MessageId,
           IsReaded,
           Acknowledge,
           ReadDT,
           AcknowledgeDT 
	FROM dbo.FinanceAppsSMS fasms 
	WHERE fasms.DialCode = @pDialCode
		   AND fasms.Tel = @pTel 
		   AND fasms.CompNo = @pCompNo 
		   AND fasms.AgentCodeIn = @pAgentCodeIn
		   AND fasms.MessageId = @pMessageId;
	 	

	IF object_id('tempdb..#sDataSet_FinanceAppsSMS') IS NOT NULL
	DROP TABLE #sDataSet_FinanceAppsSMS

END

GO
