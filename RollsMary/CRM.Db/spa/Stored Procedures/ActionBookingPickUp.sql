CREATE PROCEDURE [spa].[ActionBookingPickUp]   
	@pXMLBooking XML = NULL ,        
	@pXMLBookingPickUp XML = NULL ,        
	@pXMLPassengerDetail XML = NULL ,        
	@pXMLPassengerTravelDoc XML = NULL ,        
	@pXMLVoucher XML = NULL ,       
	@pActionType CHAR(1) ,   
	@pMainCompNo INT ,  
	@pNonceToken VARCHAR(64),
	@pBookingRid BIGINT = 0 OUTPUT,  
	@pBookingTourRid BIGINT = 0 OUTPUT,
	@pErrCode INT = 0 OUTPUT ,  
	@pErrMsg NVARCHAR(200) = '' OUTPUT 
AS  
BEGIN  
    SET NOCOUNT ON;  
  
	DECLARE @sBeginTranCount INT = 0   
  
	 --Select CAST(Count(*) as BIGINT) as wBookingRid, CAST(Count(*) as BIGINT) as wBookingTourRid  from eBookingAirTicket  
    
	 SET @sBeginTranCount = @@trancount;  
			SELECT  @pErrCode = 0 ,  
					@pErrMsg = '';  
  
	  BEGIN TRY  
      -- Try to make the transaction scope as small as possible to reduce locking  
   
            IF @sBeginTranCount = 0  
                BEGIN  
                    BEGIN TRAN;  
                END;  

				DECLARE @errorMsg varchar(max);
				DECLARE @pAddRecord bit=0;
				
				IF @pXMLBooking IS NOT NULL
				
				BEGIN
				 -- Validate Status Management Update Booking field Start		
					 EXEC @errorMsg= [dbo].[fnValidateBookingPickUpServiceByStatus] @pXml=@pXMLBooking,@pActionType= @pActionType
					 IF @errorMsg <> ''
						THROW 50001, @errorMsg, 1;	
					-- Validate Status Management Update Booking field End
				END

				IF @pXMLBooking IS NOT NULL
					EXEC [spa].[SetBooking] @pXMLBooking, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				IF @pXMLBookingPickUp IS NOT NULL
					EXEC [spa].[SetBookingPickUp] @pXMLBookingPickUp, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pBookingTourRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;  				
				
				IF @pActionType = 'I'
				BEGIN
					IF @pXMLPassengerDetail IS NOT NULL
						SET @pAddRecord =1
					IF @pXMLPassengerTravelDoc IS NOT NULL							
					   	SET @pAddRecord =1
					IF @pXMLVoucher IS NOT NULL
						SET @pAddRecord =1
				END

				IF @pAddRecord = 1
					THROW 50001, 'Can Not Insert Passenger, Passenger Travel Doc or Voucher before save PickUp booking', 1;	

				IF @pActionType='I' AND @pXMLPassengerDetail IS NOT NULL AND @pXMLPassengerTravelDoc IS NULL 
					THROW 50001, 'Travel Doc is Missing', 1;


				IF @pXMLPassengerDetail IS NOT NULL
					EXEC [spa].[SetPassengerDetailsCheckInServices] @pXMLPassengerDetail, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, 0, -1, @pErrCode OUTPUT, @pErrMsg OUTPUT                 
				IF @pXMLPassengerTravelDoc IS NOT NULL
					EXEC [spa].[SetPassengerTravelDocCheckInServices] @pXMLPassengerTravelDoc,'I', @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT   
				--EXEC [spa].[SetAdditionalExpenses] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;   
				IF @pXMLVoucher IS NOT NULL
					EXEC [spa].[SeteVoucher] @pXMLVoucher, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;		
				--EXEC [spa].[SetActivityLog] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
								   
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
     
            IF @sBeginTranCount = 0  
                AND ( @xstate = 1  
                      OR @xstate = -1  
                    )  
                BEGIN  
				 -- transaction created within this sp  
                    ROLLBACK;  
                END;  
           
         -- Write Log  
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName,  
                @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;  
        END CATCH;  
  
END