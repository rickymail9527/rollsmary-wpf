
CREATE PROCEDURE [spa].[ActionBookingShowTicket]   
	@pXMLBooking XML ,        
	@pXMLShowTicketBooking XML ,  
	@pXMLBookingShowTicket XML ,  
	@pXMLTicketCollection XML ,  
	@pXMLVoucher XML ,  
	@pActionType CHAR(1) ,   
	@pMainCompNo INT ,  
	@pNonceToken VARCHAR(64) ,  
	@pBookingRid BIGINT = 0,
	@pBookingRidOut BIGINT = 0 OUTPUT,  
	@pBookingShowRid BIGINT = 0 OUTPUT,
	@pErrCode INT = 0 OUTPUT ,  
	@pErrMsg NVARCHAR(200) = '' OUTPUT
AS  
BEGIN  
    SET NOCOUNT ON;  
  
	DECLARE @sBeginTranCount INT = 0, @pTicketCollRId BIGINT = 0;  
  
   -- Select CAST(Count(*) as BIGINT) as wBookingRid, CAST(Count(*) as BIGINT) as wBookingShowRid  from eBookingAirTicket  
    
	 SET @sBeginTranCount = @@trancount;  
			SELECT  @pErrCode = 0 ,  
					@pErrMsg = '';  
  
	 BEGIN TRY  
     -- Try to make the transaction scope as small as possible to reduce locking  
   
            IF @sBeginTranCount = 0  
                BEGIN  
                    BEGIN TRAN;  
                END;     
				
				IF @pXmlBooking IS NOT NULL
					EXEC [spa].[SetBooking] @pXmlBooking, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
				
				IF @pXMLShowTicketBooking IS NOT NULL
					EXEC [spa].[SetShowTicketBooking] @pXMLShowTicketBooking, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pBookingRid, @pBookingShowRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;  

				IF @pXMLBookingShowTicket IS NOT NULL BEGIN
					-- Operate with xml, to put the @pBookingShowRid back to the xml, so that can remove the param In @pBookingShowRid in future
					DECLARE @vExist BIT;
					SET @vExist = @pXMLBookingShowTicket.exist('/DataSet/Record[@wBookingShowRid!=sql:variable("@pBookingShowRid")]');
					
					WHILE @vExist = 1 BEGIN
						SET @pXMLBookingShowTicket.modify('replace value of (DataSet/Record[@wBookingShowRid!=sql:variable("@pBookingShowRid")]/@wBookingShowRid)[1] with sql:variable("@pBookingShowRid")');
						SET @vExist = @pXMLBookingShowTicket.exist('/DataSet/Record[@wBookingShowRid!=sql:variable("@pBookingShowRid")]');
					END;

					EXEC [spa].[SetBookingShowTicket] @pXMLBookingShowTicket, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingShowRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
				END
				
				IF @pXMLTicketCollection IS NOT NULL
					EXEC [spa].[SetTicketCollection] @pXMLTicketCollection, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid, @pTicketCollRId OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT; 
				
				IF @pXMLVoucher IS NOT NULL
					EXEC [spa].[SeteVoucher] @pXMLVoucher, @pActionType, @pMainCompNo, @pNonceToken,'N', @pBookingRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;				
				
				SET  @pBookingRidOut = @pBookingRid
   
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