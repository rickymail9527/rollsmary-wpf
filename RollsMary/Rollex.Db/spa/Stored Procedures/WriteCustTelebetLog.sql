CREATE PROCEDURE [spa].[WriteCustTelebetLog]

/*
	EXEC [spa].[WriteCustTelebetLog] -1, NULL, NULL, NULL, NULL, 'Test_SP_Insert', -1, -1, 'TEST_SP', NULL, NULL, NULL, 0, NULL, 0, NULL,'C', 'IOU', 123123, '852-1234134', 'CNY', 1000000001
*/

	@pRowID			 BIGINT = -1, -- -1 = insert; has RowID = update
	@pDate			 DATE,
	@pShift			 CHAR(1),
	@pCurDateTime	 DATETIME2(7),
	@pAgentCodeIn	 varchar(14),
	@pCustomerID	 VARCHAR(25),
	@pSessionID		 BIGINT,
	@pRollTranID	 BIGINT,
	@pType			 VARCHAR(20),
	@pRequestStatus	 CHAR(1),
	@pRollingStatus	 CHAR(1),
	@pResponse		 NVARCHAR(MAX),
	@pRolling		 NUMERIC(18,4),
	@pExtNo			 VARCHAR(10),
	@pCompNo		 INT,
	@pCageCodeIn	 VARCHAR(14),
	@pOperateType	 VARCHAR(10),
	@pCallBackStatus CHAR(1),
	@pCreditType	 VARCHAR(10),
	@pCustomerRid	 BIGINT,
	@pTelSMS		 VARCHAR(200),
	@pCurrCode		 VARCHAR(3),
	@pUpdBy			 BIGINT,
	@pInProgress	 CHAR(1),
	@pActivationDt   DATETIME2(7),
	@pReservationRid BIGINT,

    @pRtnCode		BIGINT = 0 output,
    @pErrMessage		nvarchar(2000) = '' Output
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE
		@sDbName AS 		VARCHAR(100),
	    @sSql AS			NVARCHAR(MAX),
    	@sTableName AS		VARCHAR(100) = 'mCustomerTelebetLog',
        @sActionDtStr AS	VARCHAR(100),
		@sRID AS			BIGINT
    
    SELECT @sDbName = DB_NAME();

	
	SET @pRtnCode = 0; 	
	SET @pErrMessage = 'Success'
	BEGIN TRY
	    IF (@pRowID = -1) 
		BEGIN
			EXEC spaGetRowID 0, @sTableName, 1, @sRID OUTPUT;
			INSERT INTO [dbo].[mCustomerTelebetLog]
						  ([RowID]
						  ,[wDate]
						  ,[wShift]
						  ,[wCurDateTime]
						  ,[wAgentCodeIn]
						  ,[wCustomerID]
						  ,[wSessionID]
						  ,[wRollTranID]
						  ,[wType]
						  ,[wRequestStatus]
						  ,[wRollingStatus]
						  ,[wResponse]
						  ,[wUpdDt]
						  ,[wRolling]
						  ,[wExtNo]
						  ,[wCompNo]
						  ,[wCageCodeIn]
						  ,[wOperateType]
						  ,[wCallBackStatus]
						  ,[wCreditType]
						  ,[wCustomerRid]
						  ,[wTelSMS]
						  ,[wCurrCode]
						  ,[wUpdBy]
						  ,[wInProgress]
						  ,[wActivationDt]
						  ,[wReservationRid]
						  )
						VALUES
						   (@sRID
						  , @pDate
						  , @pShift
						  , @pCurDateTime
						  , @pAgentCodeIn
						  , @pCustomerID
						  , @pSessionID
						  , @pRollTranID
						  , @pType
						  , @pRequestStatus
						  , @pRollingStatus
						  , @pResponse
						  , GETDATE()
						  , @pRolling
						  , @pExtNo
						  , @pCompNo
						  , @pCageCodeIn
						  , @pOperateType
						  , @pCallBackStatus
						  , @pCreditType
						  , @pCustomerRid
						  , @pTelSMS
						  , @pCurrCode
						  , @pUpdBy
						  , @pInProgress
						  , @pActivationDt
						  , @pReservationRid
						  )
		END
		ELSE
		BEGIN
			SET @sRid = @pRowID
   			UPDATE [dbo].[mCustomerTelebetLog]
				 SET [wDate] = CASE WHEN @pDate IS NOT NULL THEN @pDate ELSE wDate END
				,[wShift] = CASE WHEN @pShift IS NOT NULL THEN @pShift ELSE wShift END
				--,[wCurDateTime] = CASE WHEN @pCurDateTime IS NOT NULL THEN @pCurDateTime ELSE wCurDateTime END
				,[wAgentCodeIn] = CASE WHEN @pAgentCodeIn IS NOT NULL THEN @pAgentCodeIn ELSE wAgentCodeIn END
				,[wCustomerID] = CASE WHEN @pCustomerID IS NOT NULL THEN @pCustomerID ELSE wCustomerID END
				,[wSessionID] = CASE WHEN @pSessionID IS NOT NULL THEN @pSessionID ELSE wSessionID END
				,[wRollTranID] = CASE WHEN @pRollTranID IS NOT NULL THEN @pRollTranID ELSE wRollTranID END
				,[wType] = CASE WHEN @pType IS NOT NULL THEN @pType ELSE wType END
				,[wRequestStatus] = CASE WHEN @pRequestStatus IS NOT NULL THEN @pRequestStatus ELSE wRequestStatus END
				,[wRollingStatus] = CASE WHEN @pRollingStatus IS NOT NULL THEN @pRollingStatus ELSE wRollingStatus END
				,[wResponse] = CASE WHEN @pResponse IS NOT NULL THEN @pResponse ELSE wResponse END 
				,[wUpdDt] = dbo.fnUTC8Now()
				,[wRolling] = CASE WHEN @pRolling IS NOT NULL THEN @pRolling ELSE wRolling END
				,[wExtNo] = CASE wHEN @pExtNo IS NOT NULL THEN @pExtNo ELSE wExtNo END
				,[wCompNo] = CASE WHEN @pCompNo IS NOT NULL THEN @pCompNo ELSE wCompNo END
				,[wCageCodeIn] = CASE WHEN @pCageCodeIn IS NOT NULL THEN @pCageCodeIn ELSE wCageCodeIn END
				,[wOperateType] = CASE WHEN @pOperateType IS NOT NULL THEN @pOperateType ELSE wOperateType END
				,[wCallBackStatus] = CASE WHEN @pCallBackStatus IS NOT NULL THEN @pCallBackStatus ELSE wCallBackStatus END
				,[wCreditType] = CASE WHEN @pCreditType IS NOT NULL THEN @pCreditType ELSE wCreditType END
				,[wCustomerRid] = CASE WHEN @pCustomerRid IS NOT NULL THEN @pCustomerRid ELSE wCustomerRid END
				,[wTelSMS] = CASE WHEN @pTelSMS IS NOT NULL THEN @pTelSMS ELSE wTelSMS END
				,[wCurrCode] = CASE WHEN @pCurrCode IS NOT NULL THEN @pCurrCode ELSE wCurrCode END
				,[wUpdBy] = CASE WHEN @pUpdBy IS NOT NULL THEN @pUpdBy ELSE wUpdBy END
				,[wInProgress] = CASE WHEN @pInProgress IS NOT NULL THEN @pInProgress ELSE wInProgress END
				,[wActivationDt] = CASE WHEN @pActivationDt IS NOT NULL THEN @pActivationDt ELSE wActivationDt END
				,[wReservationRid] = CASE WHEN @pReservationRid IS NOT NULL THEN @pReservationRid ELSE wReservationRid END
			   WHERE RowID = @sRid
		END

		SET @pRtnCode = @sRid
	End Try
	Begin Catch
		 Set @pRtnCode = -1
		 RaisError(@pErrMessage, 10, 1) with NoWait;  -- Write The Error Message in The Windows Application Event Log
	End Catch
	ExitWrite:

END