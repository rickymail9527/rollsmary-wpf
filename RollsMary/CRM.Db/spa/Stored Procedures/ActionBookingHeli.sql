
CREATE PROCEDURE [spa].[ActionBookingHeli]    
	@pXMLBooking XML = NULL,      
	@pXMLBookingHeli XML = NULL,      
	@pXMLPassengerDetailsCheckInService XML = NULL ,      
	@pXMLPassengerTravelDocCheckInService XML = NULL,      
	@pXMLAdditionalExpense XML =NULL,     
	@pXMLVoucher XML = NULL,
	@pActionType CHAR(1) , 
	@pMainCompNo INT ,
	@pNonceToken VARCHAR(64) ,
	@pBookingRid bigint = 0 OUTPUT,
	@pErrCode INT = 0 OUTPUT,	  
	@pErrMsg NVARCHAR(200) = '' OUTPUT	
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sBeginTranCount INT = 0

	--Select CAST(Count(*) as BIGINT) as wBookingRid  from eBookingHeli

	SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

	 BEGIN TRY
		    -- Try to make the transaction scope as small as possible to reduce locking
	
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

				DECLARE @pTicketId BigINT = 0
				DECLARE @pHeliPassengerInfoId BIGINT = 0
				DECLARE @pRecRid BIGINT = 0
				DECLARE @errorMsg varchar(max);
				DECLARE @pAddRecord bit=0;

				IF @pXMLBooking IS NOT NULL
				BEGIN
					
					-- Validate Status Management Update Booking field Start		
					 EXEC @errorMsg= [dbo].[fnValidateUpdateBookingHeliByStatus] @pXml=@pXMLBooking,@pActionType= @pActionType
					 IF @errorMsg <> ''
						THROW 50001, @errorMsg, 1;	
					-- Validate Status Management Update Booking field End

					EXEC [spa].[SetBooking] @pXMLBooking, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
				END

				IF @pXMLBookingHeli IS NOT NULL
					EXEC [spa].[SetBookingHeli] @pXMLBookingHeli, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pTicketId OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;				

				IF @pActionType = 'I'
				BEGIN
					IF @pXMLPassengerDetailsCheckInService IS NOT NULL
						SET @pAddRecord =1
					IF @pXMLPassengerTravelDocCheckInService IS NOT NULL							
					   	SET @pAddRecord =1
					IF @pXMLVoucher IS NOT NULL
						SET @pAddRecord =1
				END

				IF @pAddRecord = 1
					THROW 50001, 'Not insert passenger, passenger travel doc or voucher before save heli booking', 1;	

				IF @pActionType='I' AND @pXMLPassengerDetailsCheckInService IS NOT NULL AND @pXMLPassengerTravelDocCheckInService IS NULL 
					THROW 50001, 'Travel Doc is Missing', 1;	


				--IF @pXMLPassengerDetailsCheckInService IS NOT NULL
				 EXEC [spa].[SetPassengerDetailsCheckInServices] @pXMLPassengerDetailsCheckInService, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, 0, 0, @pErrCode OUTPUT, @pErrMsg OUTPUT
				
				IF @pXMLPassengerTravelDocCheckInService IS NOT NULL
					EXEC [spa].[SetPassengerTravelDocCheckInServices] @pXMLPassengerTravelDocCheckInService,'I', @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT
				
				IF @pXMLVoucher IS NOT NULL
					EXEC [spa].[SeteVoucher] @pXMLVoucher, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT; 			    				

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