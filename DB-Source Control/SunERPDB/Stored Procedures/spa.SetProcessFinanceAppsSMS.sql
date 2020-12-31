SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessFinanceAppsSMS]
(
/*
	/****** Sample  ******/
	EXEC [spa].[SetProcessFinanceAppsSMS]
	"SET_SMS_RECORD",
	N'{
		"wDialCode"	: "90",
		"wTel": "62290222",
		"wAgentCodeIn": "",
		"wCompNo": "10",
		"wMessageId": "18235"
	}',
	0, "error",0

	EXEC [spa].[SetProcessFinanceAppsSMS]
	"UPDATE_SMS_RECORD",
	N'{
		"wMessageId": "123",
		"wIsReaded": "Y",
		"wAcknowledge": "N",
		"wReadDT": "",
		"wAcknowledgeDT": ""
	}',
	0, "error",0


	EXEC [spa].[SetProcessFinanceAppsSMS]
	"UPDATE_SMS_AS_READ",
	N'{
		"wMessageId": "123",
		"wIsReaded": "Y"
	}',
	0, "error",0




*/
	@pActionType			CHAR(30), --
	@pJsonData				NVARCHAR(MAX),
	@pErrCode				INT = 0 OUTPUT,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;


	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;

	DECLARE	@sRowID					BIGINT,
			@sDialCode				VARCHAR(5),
			@sTel					VARCHAR(20),
			@sAgentCodeIn			VARCHAR(14),
			@sCompNo				INT,
			@sIsReaded				CHAR(1),
			@sAcknowledge			CHAR(1),
			@sMessageId				VARCHAR(14),
			@sSMSType				VARCHAR(50);


	SET @sBeginTranCount = @@trancount;
	SET @pErrCode = 0;
	SET @pErrMsg = '';

	BEGIN TRY

		SELECT
			*
		INTO
			#sDataSet_FinanceAppsSMS
		FROM OPENJSON(@pJsonData) 
		WITH (
			wRowID			BIGINT,
			wDialCode		VARCHAR(5),
			wTel			VARCHAR(20),
			wAgentCodeIn	VARCHAR(14),
			wCompNo			INT,
			wCrtTimestamp	DATETIME2(7),
			wMessageId		VARCHAR(14),
			wSMSType		VARCHAR(50),
			wIsReaded		CHAR(1),
			wAcknowledge	CHAR(1),
			wReadDT			DATETIME2(7),
			wAcknowledgeDT	DATETIME2(7)
		)

		SELECT TOP 1
			@sRowID = fasms.wRowID,
			@sDialCode = fasms.wDialCode,
	        @sTel = fasms.wTel,
			@sAgentCodeIn = fasms.wAgentCodeIn,
			@sCompNo = fasms.wCompNo,
			@sIsReaded = fasms.wIsReaded,
			@sAcknowledge = fasms.wAcknowledge,
			@sMessageId = fasms.wMessageId,
			@sSMSType = fasms.wSMSType
		FROM 
			#sDataSet_FinanceAppsSMS fasms;



		---------------------------------------

		/* AgentBankTransferLst - (SET_SMS_RECORD) */ 

		IF @pActionType = 'SET_SMS_RECORD' 
		BEGIN

			/* Checking Parm */
			IF ISNULL(@sDialCode,'') = '' OR ISNULL(@sTel,'') = '' OR ISNULL(@sCompNo,'') = '' 
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END	
			ELSE IF (SELECT COUNT(fasms.RowID) FROM SUNERP.dbo.FinanceAppsSMS fasms WHERE fasms.DialCode = @sDialCode AND fasms.Tel = @sTel AND fasms.CompNo = @sCompNo AND fasms.MessageId = @sMessageId AND fasms.SMSType = @sSMSType) > 0
			BEGIN
				SET @pErrCode = 8023;
				SET @pErrMsg = 'ERR_RECORDS_ALREADY_EXISTS';
				RAISERROR(@pErrMsg,16,1);
			END	


			EXEC SUNERP.spa.SetFinanceAppsSMS @pActionType = 'I',               -- char(1)
			                                  @pJsonData = @pJsonData,                -- nvarchar(max)
			                                  @pErrCode = @pErrCode OUTPUT,    -- int
			                                  @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                  @pReturnRID = @pReturnRID OUTPUT -- bigint
		
		

		END
		---------------------------------------
		ELSE IF  @pActionType = 'UPDATE_SMS_RECORD' 
		BEGIN

			EXEC SUNERP.spa.SetFinanceAppsSMS @pActionType = 'U',               -- char(1)
			                                  @pJsonData = @pJsonData,                -- nvarchar(max)
			                                  @pErrCode = @pErrCode OUTPUT,    -- int
			                                  @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                  @pReturnRID = @pReturnRID OUTPUT -- bigint
		END
		---------------------------------------
		ELSE IF  @pActionType = 'UPDATE_SMS_AS_READ' 
		BEGIN

			IF (SELECT COUNT(fasms.RowID) FROM SUNERP.dbo.FinanceAppsSMS fasms WHERE fasms.MessageId = @sMessageId AND fasms.SMSType = @sSMSType) <= 0
			BEGIN
				SET @pErrCode = 7017;
				SET @pErrMsg = 'ERR_REFRID_IS_NOT_EXIST';
				RAISERROR(@pErrMsg,16,1);
			END	
			
			EXEC SUNERP.spa.SetFinanceAppsSMS @pActionType = 'R',               -- char(1)
			                                  @pJsonData = @pJsonData,                -- nvarchar(max)
			                                  @pErrCode = @pErrCode OUTPUT,    -- int
			                                  @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                  @pReturnRID = @pReturnRID OUTPUT -- bigint
		END
		---------------------------------------
		ELSE IF  @pActionType = 'UPDATE_SMS_AS_READ_BY_COMPNO' 
		BEGIN
			IF ISNULL(@sDialCode,'') = '' OR ISNULL(@sTel,'') = '' OR ISNULL(@sCompNo,'') = '' 
			BEGIN
				SET @pErrCode = 1000;
				SET @pErrMsg = 'ERR_REQUIRED_ATTR_MISSING';
				RAISERROR(@pErrMsg,16,1);
			END	
			ELSE IF (SELECT COUNT(fasms.RowID) FROM SUNERP.dbo.FinanceAppsSMS fasms WHERE fasms.DialCode = @sDialCode AND fasms.Tel = @sTel AND fasms.CompNo = @sCompNo AND fasms.IsReaded = 'N') <= 0
			BEGIN
				SET @pErrCode = 1006;
				SET @pErrMsg = 'ERR_RECORD_NOT_EXIST';
				RAISERROR(@pErrMsg,16,1);
			END	

			EXEC SUNERP.spa.SetFinanceAppsSMS @pActionType = 'R',               -- char(1)
			                                  @pJsonData = @pJsonData,                -- nvarchar(max)
			                                  @pErrCode = @pErrCode OUTPUT,    -- int
			                                  @pErrMsg = @pErrMsg OUTPUT,      -- nvarchar(200)
			                                  @pReturnRID = @pReturnRID OUTPUT -- bigint
		END

		-------------------------------------------------
		DECLARE @pTotalUnread			BIGINT,
				@pUnreadRowID			BIGINT;


		--------Undate Total Unread----------
		SET @pTotalUnread = (SELECT COUNT(fasms.RowID) FROM FinanceAppsSMS fasms WHERE fasms.DialCode = @sDialCode AND fasms.Tel = @sTel AND fasms.CompNo = @sCompNo AND fasms.IsReaded ='N');

		IF ((SELECT COUNT(fasmscb.RowID) FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.DialCode = @sDialCode AND fasmscb.Tel = @sTel AND fasmscb.CompNo = @sCompNo)> 0)
		BEGIN

			SET @pUnreadRowID = (SELECT TOP 1 fasmscb.RowID FROM FinanceAppsSMSCntBal fasmscb WHERE fasmscb.DialCode = @sDialCode AND fasmscb.Tel = @sTel AND fasmscb.CompNo = @sCompNo )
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
					wDialCode = @sDialCode,
					wTel = @sTel,
					wCompNo = @sCompNo,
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
	
    END TRY
	BEGIN CATCH
			DECLARE @sErrorNum			INT,
					@sCatchErrorMessage NVARCHAR(4000),
					@xstate				INT,
					@sProcedureName		VARCHAR(100),
					@sRtnCodeLog		INT,
					@sErrMessageLog		NVARCHAR(4000);
        
            SET  @sErrorNum = ERROR_NUMBER();
            SET	 @sCatchErrorMessage = ERROR_MESSAGE();
			SET	 @xstate = XACT_STATE();
            SET  @sProcedureName = OBJECT_NAME(@@PROCID);
		
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT('(', @sErrorNum, ') ', @sCatchErrorMessage);
		
            IF @sBeginTranCount = 0
                BEGIN
                    IF @xstate <> 0
                        ROLLBACK;
		
                    -- Write Log
                    EXEC spa.WriteErrorLog 0, 0, 'DB', 'ERROR', @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
                END;
            ELSE
                THROW;
	 END CATCH;

	IF object_id('tempdb..#sDataSet_FinanceAppsSMS') IS NOT NULL
	DROP TABLE #sDataSet_FinanceAppsSMS

END

--SELECT '[SetProcessFinanceAppsSMS]' , @pErrMsg, @pReturnRID


GO
