SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessAgentStatusChangeSMS](
/*
	版面:  OP#21575,戶口監控特別處理
	Remark: 直接Insert到eApiLog,url用sunpeople的url即可

	DECLARE @pErrCode INT,@pErrMsg NVARCHAR(200);
    EXEC [spa].[SetProcessAgentStatusChangeSMS] 10,'1000049898',10000000019738,10000000019739,@pErrCode OUTPUT,@pErrMsg OUTPUT
*/
	@pMainCompNo	INT,
	@pAgentCodeIn   VARCHAR(14),
	@pUpdBy			BIGINT,
	@pAuthBy		BIGINT,
	@pErrCode		INT = 0 OUTPUT,
	@pErrMsg		NVARCHAR(200) OUTPUT
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
	    @sBeginTranCount			INT = 0,
		@sURL						NVARCHAR(3000),
		@sPostData					NVARCHAR(MAX) = '',
		@sContent					NVARCHAR(MAX) = '',
		@sNewLine					CHAR(2) = CHAR(13) + CHAR(10),
		@sIndent					CHAR(2) = CHAR(9),
		@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
		@sUpdByADAccount			VARCHAR(40),
		@sAuthByADAccount			VARCHAR(40),
		@sAgentCode_Display			NVARCHAR(30),
		@sAgentCName				NVARCHAR(30),
		@sStatus					CHAR(1)

	SET @sBeginTranCount = @@trancount;
	SELECT @pErrCode = 0, @pErrMsg = '';

	IF @sBeginTranCount = 0 BEGIN
		BEGIN TRAN
	END

	BEGIN TRY
		/* OP#21575,戶口監控特別處理
		3. 如(1) / (2) 儲存時經手人和二次授權人都會收到SunPeople 發出訊息 (使用audit.sunpeople發送)
			{"names":"luis.loi",
			"token":"XXXXXXXXXXXXXXXXXXXX",
			"sender":"audit.sunpeople@suncity-group.com",
			"text":"XXXXXXXXXXXXXXXXXX"
			}

			訊息內容TEMPLATE
			---------------------------------------------
			你的帳戶剛{ACTIVE} / {INACTIVE} 以下戶口:
			{DATETIME}
			{AGENTCODE_DISPLAY} - {AGENT_NAME}

			SAMPLE
			你的帳戶剛ACTIVE以下戶口:
			2018-08-29 23:54
			(AA) 001組 9999 - 戶口測試
		*/

		--用sunpeople的url,參數sp：SetSMSDtl
		SELECT TOP 1 @sURL = wValue 
		FROM dbo.mSysTable 
		WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_SUNPEOPLE_URL'

		SELECT @sUpdByADAccount = wADAccount
		FROM dbo.mUsr
		WHERE RowID = @pUpdBy

		SELECT @sAuthByADAccount = wADAccount
		FROM dbo.mUsr
		WHERE RowID = @pAuthBy

		IF (ISNULL(@pAgentCodeIn, '') <> '')
		BEGIN
			SELECT @sAgentCode_Display = ma.wAgentCode_Display,
				   @sAgentCName = ma.wCName,
				   @sStatus = ma.wStatus
			FROM dbo.mAgent ma WITH(NOLOCK)
			WHERE ma.wAgentCodeIn = @pAgentCodeIn
			

			SET @sContent = CONCAT(N'你的帳戶剛',IIF(@sStatus = 'A','ACTIVE','INACTIVE'), N'以下戶口:',@sNewLine, 
									FORMAT(@sNow,'yyyy-MM-dd hh:mm'),@sNewLine,
									@sAgentCode_Display,' - ',@sAgentCName
							);
						

			IF (ISNULL(@sUpdByADAccount, '') <> '')
			BEGIN 
				SET @sPostData = CONCAT('text=',@sContent,'&group_id=','','&names=',@sUpdByADAccount,'&token=007f6c988553e05a49e129099e969a90&sender=audit.sunpeople@suncity-group.com')
				EXEC [spa].[WriteApiLog] @pCompNo = @pMainCompNo, @pApiName = N'AgentStatusChangeSMS', @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;

				IF(@pErrCode<>0)
				BEGIN
					RAISERROR(@pErrMsg,11,1)
				END
			END
			
			IF (ISNULL(@sAuthByADAccount, '') <> '')
			BEGIN                                           
				SET @sPostData = CONCAT('text=',@sContent,'&group_id=','','&names=',@sAuthByADAccount,'&token=007f6c988553e05a49e129099e969a90&sender=audit.sunpeople@suncity-group.com')
				EXEC [spa].[WriteApiLog] @pCompNo = @pMainCompNo, @pApiName = N'AgentStatusChangeSMS', @pQueryStr = @sURL, @pPostData = @sPostData, @pTranType = 'O', @pSrc = 'MARY', @pResponse = N'', @pFailCnt = 0, @pReferRID = 0, @pStatus = 'O', @pActionDt = NULL, @pType = 'SYNC', @pRtnCode = @pErrCode OUTPUT, @pErrMsg = @pErrMsg OUTPUT;

				IF(@pErrCode<>0)
				BEGIN
					RAISERROR(@pErrMsg,11,1)
				END
			END;
		END

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
			COMMIT
		END
			
	END TRY
	BEGIN CATCH
		DECLARE 
	        @sErrorNum INT, 
	        @sCatchErrorMessage NVARCHAR(4000), 
	        @xstate INT,
	        @sProcedureName VARCHAR(100),
	        @sRtnCodeLog INT,
	        @sErrMessageLog NVARCHAR(4000)
	        
		SELECT 
	        @sErrorNum = ERROR_NUMBER(), 
	        @sCatchErrorMessage = ERROR_MESSAGE(), 
	        @xstate = XACT_STATE(), 
	        @sProcedureName = OBJECT_NAME(@@PROCID)
			
	    IF ISNULL(@pErrCode, 0) = 0 BEGIN
	        SET @pErrCode = 999;
	    END
	    SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
	    IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
	        ROLLBACK;
		END
	        
	    -- Write Log
	  	EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	END CATCH
END
GO
