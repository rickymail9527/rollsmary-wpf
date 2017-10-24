
CREATE PROCEDURE [spa].[ActionBookingAirTicket] 
	@pXMLBooking XML=NULL,      
	@pXMLBookingAirTicket XML=NULL,      
	@pXMLTicketCollection XML=NULL,      
	@pXMLPassengerDetailsForAir XML=NULL,      
	@pXMLAirTicketRouteDtl XML=NULL,      
	@pXMLPassengerTravelDoc XML=NULL,      
	@pXMLVoucher XML=NULL,     
	@pXMLAdditionalExpenses XML=NULL,     
	@pActionType CHAR(1) , 
	@pMainCompNo INT ,
	@pNonceToken VARCHAR(64) ,
	@pBookingRid BIGINT = 0 OUTPUT,
	@pErrCode INT = 0 OUTPUT ,
	@pErrMsg NVARCHAR(200) = '' OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0, @pTicketCollRId BIGINT = 0;

	---SELECT COUNT(*) AS wRecordCount  from eBookingAirTicket
	 
	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,@pErrMsg = '';

	BEGIN TRY
	-- Try to make the transaction scope as small as possible to reduce locking
		IF @sBeginTranCount = 0
        BEGIN
			BEGIN TRAN;
		END;
				
		DECLARE @pClientTicketId BigINT = 0, @sTicketCollectionActionType CHAR(1);		
		
        IF @pXMLBooking IS NOT NULL	
			EXEC [spa].[SetBooking] @pXMLBooking, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT; 		

		SET @sTicketCollectionActionType = CASE WHEN EXISTS (SELECT 1 FROM dbo.eTicketCollection tc WHERE tc.wBookingRid = @pBookingRid) THEN 'U' ELSE 'I' END;
		
		IF @pXMLBookingAirTicket IS NOT NULL
			EXEC [spa].[SetBookingAirTicket] @pXMLBookingAirTicket, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid, @pClientTicketId  OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
		
		IF @pActionType<>'D'
		BEGIN
			
		    IF @pXMLTicketCollection IS NOT NULL
				EXEC [spa].[SetTicketCollection] @pXMLTicketCollection, @sTicketCollectionActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pTicketCollRId OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT; 

			IF @pXMLPassengerDetailsForAir IS NOT NULL
				EXEC [spa].[SetPassengerDetails_ForAir] @pXMLPassengerDetailsForAir, @pActionType, @pMainCompNo, @pNonceToken ,'N', @pBookingRid,'AIRTICKET',0, @pErrCode OUTPUT, @pErrMsg OUTPUT;  -- temp
			
			IF @pXMLAirTicketRouteDtl IS NOT NULL
				EXEC [spa].[SetAirTicketRouteDtl] @pXMLAirTicketRouteDtl, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid,'AIRTICKET', @pErrCode OUTPUT, @pErrMsg OUTPUT;
			
			IF @pXMLAirTicketRouteDtl IS NOT NULL 
				EXEC [spa].[SetUpdateAirTicketRouteLineSeq] @pXMLAirTicketRouteDtl, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid,'AIRTICKET', @pErrCode OUTPUT, @pErrMsg OUTPUT;

			IF @pXMLPassengerTravelDoc IS NOT NULL
				EXEC [spa].[SetPassengerTravelDoc] @pXMLPassengerTravelDoc,'I', @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
			
			IF @pXMLVoucher IS NOT NULL
				EXEC [spa].[SeteVoucher] @pXMLVoucher, @pActionType, @pMainCompNo, @pNonceToken, 'N' ,@pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 	
			
			IF @pXMLAdditionalExpenses IS NOT NULL
				EXEC [spa].[SetAdditionalExpenses] @pXMLAdditionalExpenses, @pActionType, @pMainCompNo, @pNonceToken,'N',@pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
		END
		IF @sBeginTranCount = 0 AND @@trancount > 0
        BEGIN
			COMMIT;		
        END;		
         			
        RETURN ;
	END TRY
    BEGIN CATCH
		DECLARE @sErrorNum INT,@sCatchErrorMessage NVARCHAR(4000),@xstate INT,@sProcedureName VARCHAR(100),@sRtnCodeLog INT,@sErrMessageLog NVARCHAR(4000);
		SELECT  @sErrorNum = ERROR_NUMBER(),@sCatchErrorMessage = ERROR_MESSAGE(),@xstate = XACT_STATE(),@sProcedureName = OBJECT_NAME(@@PROCID);
	
		IF ISNULL(@pErrCode, 0) = 0
		BEGIN
			SET @pErrCode = 999;
		END;
    
		SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',@sCatchErrorMessage);
		IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1)
		BEGIN
		-- transaction created within this sp
			ROLLBACK;
		END;
	
		-- Write Log
		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,
		@pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
    END CATCH;
END