SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	/****31- mBank ****/
	 CREATE PROCEDURE [spa].[SetSendSysSMS]
	(
	    @pRecipients		    varchar(200),
	    @sSubject				nvarchar(255),
	    @pMessage				nvarchar(max)
	)
	AS
	BEGIN
		SET NOCOUNT ON;

		DECLARE @lJson nvarchar(max) = '',@smsid nvarchar(100), @smspw nvarchar(500),@smsProviderUrl varchar(500),@sRoomId smallint,@sRowID	BIGINT = 0;
		DECLARE @pErrCode				INT = 0,
				@pErrMsg				NVARCHAR(200)

		DECLARE @sRtn TABLE
		(
			wErrCode INT
		)

		--SELECT * from @sRtn
		--RETURN

		DECLARE @sNow datetime2(7) = dbo.fnUTC8Now()

		SELECT TOP 1 @smsid = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_ID';
		SELECT TOP 1 @smspw = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PW';
		SELECT TOP 1 @smsProviderUrl = wValue FROM dbo.mSysTable WHERE wType IN ('SYS','COMP_CTRL') AND wItemCode = 'SMS_PROVIDER_URL';
		SELECT TOP 1 @sRoomId = wRoomId FROM dbo.mCompany WHERE wCompNo = 95;

		SET @lJson = ''
		SET @lJson = @lJson + '&type=1&returnMode=1&username='+ ISNULL(@smsid,'') + '&password='+ ISNULL(@smspw,'') +'&company=3&number='+ ISNULL(@pRecipients, '') +'&content='+ ISNULL(@pMessage,'')
			+ '&roomId='+ CAST(@sRoomId AS varchar(10)) + '&FromSQL=1&flag='+'0' + '&uuid=' + CAST(0 AS VARCHAR(20)); --+ '&content='+ ISNULL(@lSeqNoMessage,'');
		-- SET @lJson = dbo.fn_UrlEncode(@lJson);
                       
                       -- Temp Fix for encoding issue
                       -- SET @lJson = REPLACE(REPLACE(REPLACE(REPLACE(@lJson, '%3d', '='), '%26', '&'), '+', '%2B'), ' ', '+');
                       
		EXEC [spa].[WriteApiLog]
		--(
			@pCompNo = 95,
			@pApiName = 'sms',
			@pQueryStr = @smsProviderUrl,
			@pPostData = @lJson,
			@pTranType = 'O',
			@pSrc = 'MARY',
			@pResponse = '',
			@pFailCnt = 0,
			@pReferRID = 0,
			@pStatus = 'O',
			@pActionDt = @sNow,
			@pType = '',
			@pRtnCode = @pErrCode OUTPUT,
			@pErrMsg = @pErrMsg OUTPUT;

			SELECT * from @sRtn
	END
GO
