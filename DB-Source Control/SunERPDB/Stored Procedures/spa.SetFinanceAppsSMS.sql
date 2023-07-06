SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetFinanceAppsSMS]
(
/*
   Table: FinanceAppsSMS (Insert/Update/Delete)


	EXEC [spa].[SetFinanceAppsSMS]
	"I",
	N'{
		
		"wDialCode"	: "90",
		"wTel": "62290222",
		"wAgentCodeIn": "1000010016",
		"wCompNo": "1234567892",
		"wMessageId": "123",
		"wSMSType" : "123"
	}',
	0, "error",0

	
	EXEC [spa].[SetFinanceAppsSMS]
	"U",
	N'{
		
		"wMessageId": "123",
		"wSMSType" : "123",
		"wIsReaded": "Y",
		"wAcknowledge": "N",
		"wReadDT": "",
		"wAcknowledgeDT": ""
	}',
	0, "error",0


*/
	@pActionType			CHAR(1), -- I/U/D
	@pJsonData				NVARCHAR(MAX),
	@pAppType				VARCHAR(20),
	@pErrCode				INT = 0 OUTPUT ,
	@pErrMsg				NVARCHAR(200) OUTPUT,
	@pReturnRID				BIGINT OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;
	
	DECLARE	@sRowID					BIGINT,
			@sDialCode				VARCHAR(5),
			@sTel					VARCHAR(20),
			@sAgentCodeIn			VARCHAR(14),
			@sCompNo				INT,
			@sIsReaded				CHAR(1),
			@sAcknowledge			CHAR(1),
			@sMessageId				VARCHAR(14),
			@sSMSType				VARCHAR(50),
			@sReadDT				DATETIME2(7),
			@sAcknowledgeDT			DATETIME2(7),
			@sNow					DATETIME2(7)

	DECLARE @sBeginTranCount		INT = 0,
	        @sMainCompNo			INT = 33;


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

		/* FinanceAppsSMS - (Insert) */ 
		IF @pActionType = 'I' 
		BEGIN
			SET @sNow = dbo.fnUTC8Now()

			INSERT dbo.FinanceAppsSMS
			(
			    DialCode,
			    Tel,
			    AgentCodeIn,
			    CompNo,
			    CrtTimestamp,
			    MessageId,
				SMSType,
			    IsReaded,
			    Acknowledge,
			    ReadDT,
			    AcknowledgeDT,
				UpdDT
			)
			SELECT 	
				sdsfas.wDialCode,
				sdsfas.wTel,
				sdsfas.wAgentCodeIn,
				sdsfas.wCompNo,
				@sNow,
				sdsfas.wMessageId,
				sdsfas.wSMSType,
				'N',
				'N',
				@sNow,
				@sNow,
				@sNow
			FROM #sDataSet_FinanceAppsSMS sdsfas
			

			SET @pReturnRID = (SELECT SCOPE_IDENTITY() AS RowID);

		END
		/* FinanceAppsSMS - (Update) */ 
		ELSE IF  @pActionType = 'U' 
		BEGIN
			
			UPDATE 
				 SUNERP.dbo.FinanceAppsSMS 
			SET IsReaded = sdsfas.wIsReaded,
			    Acknowledge = sdsfas.wAcknowledge,
			    ReadDT = sdsfas.wReadDT,
			    AcknowledgeDT = sdsfas.wAcknowledgeDT,
				UpdDT = dbo.fnUTC8Now()
			FROM #sDataSet_FinanceAppsSMS sdsfas
			WHERE MessageId = sdsfas.wMessageId AND SMSType = sdsfas.wSMSType;

			SET @pReturnRID = (SELECT TOP 1 sdsfas.wRowID FROM #sDataSet_FinanceAppsSMS sdsfas) 

		END

		ELSE IF  @pActionType = 'R' 
		BEGIN
			SELECT TOP 1
				@sRowID = fasms.wRowID,
				@sIsReaded = fasms.wIsReaded,
				@sAcknowledge = fasms.wAcknowledge,
				@sMessageId = fasms.wMessageId,
				@sSMSType = fasms.wSMSType,
				@sReadDT = fasms.wReadDT,
			    @sAcknowledgeDT = fasms.wAcknowledgeDT,
				@sDialCode = fasms.wDialCode,
				@sTel= fasms.wTel,
				@sAgentCodeIn= fasms.wAgentCodeIn,
				@sCompNo= fasms.wCompNo
			FROM 
				#sDataSet_FinanceAppsSMS fasms;

			IF ISNULL(@sReadDT,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMS 
				SET ReadDT = @sReadDT, UpdDT = dbo.fnUTC8Now()
				WHERE (MessageId = @sMessageId OR ISNULL(@sMessageId,'') = '')
					AND (DialCode = @sDialCode OR ISNULL(@sDialCode,'') = '')  
					AND (SMSType = @sSMSType OR ISNULL(@sSMSType,'') = '')  
					AND (Tel = @sTel OR ISNULL(@sTel,'') = '')  
					AND (CASE WHEN SMSType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
								WHEN SMSType IN ('SMS_IOUWARN') THEN 9991
								WHEN SMSType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
								WHEN SMSType IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
								ELSE CompNo 
						END = @sCompNo OR ISNULL(@sCompNo,0) = 0)  
					AND IsReaded <> 'Y'
					AND (@pAppType = 'INTERNATIONAL' OR SMSType NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))
			END

			IF ISNULL(@sIsReaded,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMS 
				SET IsReaded = @sIsReaded
				WHERE (MessageId = @sMessageId OR ISNULL(@sMessageId,'') = '')  
					AND (SMSType = @sSMSType OR ISNULL(@sSMSType,'') = '')  
					AND (DialCode = @sDialCode OR ISNULL(@sDialCode,'') = '')  
					AND (Tel = @sTel OR ISNULL(@sTel,'') = '')  
					AND (CASE WHEN SMSType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
								WHEN SMSType IN ('SMS_IOUWARN') THEN 9991
								WHEN SMSType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
								WHEN SMSType IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
								ELSE CompNo 
						END = @sCompNo OR ISNULL(@sCompNo,0) = 0)
					AND (@pAppType = 'INTERNATIONAL' OR SMSType NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))
			END

			
			IF ISNULL(@sAcknowledge,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMS 
				SET Acknowledge = @sAcknowledge, UpdDT = dbo.fnUTC8Now()
				WHERE (MessageId = @sMessageId OR ISNULL(@sMessageId,'') = '')  
					AND (DialCode = @sDialCode OR ISNULL(@sDialCode,'') = '')  
					AND (SMSType = @sSMSType OR ISNULL(@sSMSType,'') = '')  
					AND (Tel = @sTel OR ISNULL(@sTel,'') = '')  
					AND (CASE WHEN SMSType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
								WHEN SMSType IN ('SMS_IOUWARN') THEN 9991
								WHEN SMSType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
								WHEN SMSType IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
								ELSE CompNo 
						END = @sCompNo OR ISNULL(@sCompNo,0) = 0) 
					AND (@pAppType = 'INTERNATIONAL' OR SMSType NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))    			
			END

			IF ISNULL(@sAcknowledgeDT,'') <> ''
			BEGIN
				UPDATE SUNERP.dbo.FinanceAppsSMS 
				SET AcknowledgeDT = @sAcknowledgeDT
				WHERE (MessageId = @sMessageId OR ISNULL(@sMessageId,'') = '')
					AND (SMSType = @sSMSType OR ISNULL(@sSMSType,'') = '')  
					AND (DialCode = @sDialCode OR ISNULL(@sDialCode,'') = '')  
					AND (Tel = @sTel OR ISNULL(@sTel,'') = '')  
					AND (CASE WHEN SMSType IN ('SMS_TRANSFER_CENTRE') THEN 9990 
								WHEN SMSType IN ('SMS_IOUWARN') THEN 9991
								WHEN SMSType IN ('SMS_IOU','SMS_IOURTN','SMS_IOURTN_FOREIGN','SMS_IOURTN_OPERATE','SMS_IOU_HOLDCARD','SMS_IOURTN_HOLDCARD') THEN 9992
								WHEN SMSType IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT') THEN 9994
								ELSE CompNo 
						END = @sCompNo OR ISNULL(@sCompNo,0) = 0)
					AND (@pAppType = 'INTERNATIONAL' OR SMSType NOT IN ('MTB_TELB_STARTBET', 'MTB_TELB_RESETPW','MTB_TELB_NEWCUSTOMER','MTB_TELB_AGENT_WEBPW','MTB_TELB_WALLET_AGENT_ASSIGN_POINT','MTB_TELB_WALLET_CUST_FUND_OUT','MTB_TELB_WALLET','MTB_TELB_FUND_IN_FROM_EASYBET','MTB_TELB_FUND_OUT_TO_EASYBET','MTB_TELB_AGENT_DAILY_SUM','MTB_EASYBET_AGENT_DAILY','MTB_TELB_AGENT_BUYPOINT'))    
			END


		END

		/* FinanceAppsSMS - (Delete) */ 
		ELSE IF  @pActionType = 'D' 
		BEGIN
			SET @pErrCode = 1;
			RAISERROR ('Deleted operation is not allowed', 16, 1);
		END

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
	 END CATCH

	IF object_id('tempdb..#sDataSet_FinanceAppsSMS') IS NOT NULL
	DROP TABLE #sDataSet_FinanceAppsSMS

END

--SELECT '[SetFinanceAppsSMS]' , @pErrMsg, @pReturnRID



GO
