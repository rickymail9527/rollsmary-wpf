CREATE PROCEDURE [spa].[ActionRoomBookingDetails]
	@pXMLBooking XML = NULL,
	@pXMLRoomBookingDetail XML = NULL,      
	@pXMLAdditionalExpense XML = NULL,    
	@pXMLPassengerDetail XML = NULL,       
	@pXMLPassengerTravelDoc XML = NULL,   
	@pXMLHotelCheckIn XML = NULL,  
	@pActionType CHAR(1), 
	@pMainCompNo INT,
	@pNonceToken VARCHAR(64),
	@pRoomBookingDetailRid BigINT = 0,
	@pRoomBookingId BIGINT = 0 OUTPUT,
	@pBookingRid BIGINT = 0 OUTPUT,
	@pSeqNo INT OUTPUT,
	@pErrCode INT = 0 OUTPUT,
	@pErrMsg NVARCHAR(200) = '' OUTPUT	
AS
BEGIN
	SET NOCOUNT ON;
	
	--SELECT COUNT(*) AS wRecordCount  FROM eBookingRoom

	DECLARE @sBeginTranCount INT = 0	
		 
	SET @sBeginTranCount = @@trancount;
		SELECT  @pErrCode = 0 ,
				@pErrMsg = '';

	 BEGIN TRY
			-- Try to make the transaction scope as small as possible to reduce locking
	
			IF @sBeginTranCount = 0
			BEGIN
				BEGIN TRAN;
			END
								
				DECLARE @pClientTicketId BigINT = 0;
				DECLARE @pAirPassengerInfoId BIGINT = 0;
				DECLARE @pTempRid BIGINT = 0;
				
				DECLARE @pResetAllotment VARCHAR(1) = 'N', @sInsertCheckInFirst VARCHAR(1) = 'N';
				IF(@pRoomBookingDetailRid > 0 )
					SELECT @pResetAllotment = (CASE WHEN wBookingStatus IN ('C','CI', 'RF') THEN 'Y' ELSE 'N' END) FROM dbo.eBookingRoom WHERE RowID = @pRoomBookingDetailRid;
				IF @pActionType = 'U' AND @pXMLHotelCheckIn IS NOT NULL AND 
					( NOT EXISTS(SELECT 1 FROM dbo.eHotelCheckIn WHERE wRoomBookingRid = @pRoomBookingDetailRid AND wStatus = 'A') OR
					  NOT EXISTS(SELECT 1 FROM dbo.eHotelChange WHERE wRoomBookingRid = @pRoomBookingDetailRid AND wAction = 'C')
					)
					SET @sInsertCheckInFirst = 'Y';

				IF @pXMLBooking IS NOT NULL						
					EXEC [spa].[SetBooking] @pXMLBooking, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;

				IF @sInsertCheckInFirst = 'Y'
					EXEC [spa].[SetHotelCheckIn] @pXMLHotelCheckIn, @pActionType, @pMainCompNo, @pNonceToken, @pResetAllotment, 'N', @pRoomBookingDetailRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				IF @pXMLRoomBookingDetail IS NOT NULL
					EXEC [spa].[SetRoomBookingDetails] @pXMLRoomBookingDetail, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pRoomBookingDetailRid OUTPUT, @pSeqNo OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				
				IF @pBookingRid IS NOT NULL AND @pSeqNo IS NOT NULL
					UPDATE dbo.eBooking SET wRefNo = CONCAT(SUBSTRING(wRefNo, 0, CASE WHEN CHARINDEX('-', wRefNo) = 0 THEN LEN(wRefNo) + 2 ELSE CHARINDEX('-', wRefNo) END ), '-', FORMAT(@pSeqNo, '000')) WHERE RowID = @pBookingRid;
				
				IF @pXMLPassengerDetail IS NOT NULL
					EXEC [spa].[SetPassengerDetailsRoomBooking] @pXMLPassengerDetail, @pActionType, @pMainCompNo, @pNonceToken, 'N',@pRoomBookingDetailRid, 0, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT
				IF @pXMLPassengerTravelDoc IS NOT NULL
					EXEC [spa].[SetPassengerTravelDocRoomBooking] @pXMLPassengerTravelDoc,'I', @pMainCompNo, @pNonceToken, 'N',@pRoomBookingDetailRid, @pErrCode OUTPUT, @pErrMsg OUTPUT
				IF @sInsertCheckInFirst = 'N' AND @pXMLHotelCheckIn IS NOT NULL
					EXEC [spa].[SetHotelCheckIn] @pXMLHotelCheckIn, @pActionType, @pMainCompNo, @pNonceToken, @pResetAllotment, 'N', @pRoomBookingDetailRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				-- EXEC [spa].[SetActivityLog] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pRoomBookingDetailRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
			
				SET @pRoomBookingId = @pRoomBookingDetailRid

				--- Need to call below procedue to update amount in rolls mary
				/*EXEC PROCEDURE [apiSet].[CRM_SetExpTran]
				 @pRowID			BIGINT,				-- ACS RowID
				 @pCRMRefSysId		VARCHAR(40),		-- CRM Record ID
				 @pCompNo			INT,
				 @pAgentCodeIn		VARCHAR(14),
				 @pCustName			NVARCHAR(30),
				 @pExpenseDateTime	DATETIME2(7),
				 @pInvoiceDatetime	DATETIME2(7),
				 @pExpType			VARCHAR(2),
				 @pRoomNo			VARCHAR(200),
				 @pUnit				INT,
				 @pPrice			NUMERIC(18,4),
				 @pExpDesc			NVARCHAR(200),
				 @pAmount			NUMERIC(18,4),
				 @pAmountActual_CRM	NUMERIC(18,4),		-- CRM Actual expense Amount
				 @pVoucherNo		NVARCHAR(400),
				 @pCardNo			VARCHAR(100),
				 @pExtUpdBy			NVARCHAR(50),
				 @pRemark			NVARCHAR(500),
				 @pAuthorizerName	NVARCHAR(200)='',
				 @pAcsId_In			bigint OUTPUT,		-- return ACS Rowid
				 @pErrCode_In		INT = 0 OUTPUT,
				 @pErrMsg_In		NVARCHAR(200) OUTPUT
				 */	

				 IF @sBeginTranCount = 0
					 AND @@trancount > 0
				BEGIN
					COMMIT;		
				END;
					
			RETURN ;
		END TRY
		BEGIN CATCH
			DECLARE @sErrorNum INT ,
				@sCatchErrorMessage NVARCHAR(4000) ,
				@xstate INT ,
				@sProcedureName VARCHAR(100) ,
				@sRtnCodeLog INT ,
				@sErrMessageLog NVARCHAR(4000);
			
			SELECT  @sErrorNum = ERROR_NUMBER() ,
					@sCatchErrorMessage = ERROR_MESSAGE() ,
					@xstate = XACT_STATE() ,
					@sProcedureName = OBJECT_NAME(@@PROCID);
			
			IF ISNULL(@pErrCode, 0) = 0
			BEGIN
				SET @pErrCode = 999;
			END;
			SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
								  @sCatchErrorMessage);
			PRINT @pErrMsg
			IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1)
			BEGIN
				-- transaction created within this sp
				ROLLBACK;
			END;
			
			-- Write Log
			EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
				@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END CATCH;
END;