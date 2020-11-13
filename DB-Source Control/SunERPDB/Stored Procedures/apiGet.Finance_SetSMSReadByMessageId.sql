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
	@pMessageId			VARCHAR(14)	,

	@pErrCode			INT				OUTPUT,
    @pErrMsg			NVARCHAR(200)	OUTPUT
	/*
	   Finance App
	   10.4 Set SMS Read By MessageId 訊息功能-設置已讀訊息

	   EXEC [apiGet].[Finance_SetSMSReadByMessageId] '1000010016', '90' , '62290222', 1234567892, '123' , 0, ''
	*/
)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

	DECLARE @pJsonData				NVARCHAR(MAX),
			@pTotalUnread			BIGINT,
			@pUnreadRowID			BIGINT;

	DECLARE @pReturnRID BIGINT;

	/* DBML*/
	--SELECT * FROM dbo.FinanceAppsSMS 

		------------------
	/* Checking Parm */
	IF ISNULL(@pAgentCodeIn,'') = '' OR ISNULL(@pDialCode,'') = '' OR ISNULL(@pTel,'') = '' OR ISNULL(@pCompNo,'') = ''
	BEGIN
		SET @pErrCode = 1000;
		SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
		RAISERROR(@pErrMsg,16,1);
	END	
	ELSE IF (SELECT COUNT(ma.wAgentCodeIn) FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @pAgentCodeIn) < 1
	BEGIN
		SET @pErrCode = 4004;
		SET @pErrMsg = 'ERR_AGENT_NOT_FOUND';
		RAISERROR(@pErrMsg,16,1);
	END	
	ELSE IF (SELECT COUNT(mc.wCompNo) FROM RollsMary.dbo.mCompany mc WHERE mc.wCompNo = @pCompNo) < 1
	BEGIN
		SET @pErrCode = 9042;
		SET @pErrMsg = 'ERR_COMPNO_NOT_EXISTS';
		RAISERROR(@pErrMsg,16,1);
	END	
	------------------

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
	SET @pTotalUnread = (SELECT COUNT(fasms.RowID) FROM FinanceAppsSMS fasms WHERE fasms.DialCode = @pDialCode AND fasms.Tel = @pTel AND fasms.CompNo = @pCompNo AND fasms.AgentCodeIn = @pAgentCodeIn AND fasms.IsReaded ='N');

	IF ((SELECT COUNT(fasmscb.RowID) FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.DialCode = @pDialCode AND fasmscb.Tel = @pTel AND fasmscb.CompNo = @pCompNo AND fasmscb.AgentCodeIn = @pAgentCodeIn)> 0)
	BEGIN

		SET @pUnreadRowID = (SELECT TOP 1 fasmscb.RowID FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.DialCode = @pDialCode AND fasmscb.Tel = @pTel AND fasmscb.CompNo = @pCompNo AND fasmscb.AgentCodeIn = @pAgentCodeIn)
		--Update

		SET @pJsonData =  (
		SELECT
			wRowID = @pUnreadRowID,
			wTotUnreadCnt = @pTotalUnread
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
				wTotUnreadCnt = @pTotalUnread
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
