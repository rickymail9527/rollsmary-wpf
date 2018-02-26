CREATE PROCEDURE [spa].[ActionAllotmentHotel]    
    @pXML XML ,      
    @pActionType CHAR(1) , 
    @pMainCompNo INT ,
    @pNonceToken VARCHAR(64) ,
    @pwAllotmentHotelRid BigINT = 0 OUTPUT,
    @pErrCode INT = 0 OUTPUT ,
    @pErrMsg NVARCHAR(200) = '' OUTPUT 	
AS
BEGIN
    SET NOCOUNT ON;	

    --Select Count(*) as wRecordCount from eAllotmentHotel

    DECLARE @sBeginTranCount INT = 0	

     
    SET @sBeginTranCount = @@trancount;
        SELECT  @pErrCode = 0 ,
                @pErrMsg = '';

     BEGIN TRY
            -- Try to make the transaction scope as small as possible to reduce locking
    
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;										
                            
                EXEC [spa].[SetAllotmentHotel] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N', @pwAllotmentHotelRid OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
                EXEC [spa].[SetAllotmentHotelDtl] @pXML, @pActionType, @pMainCompNo, @pNonceToken, 'N' , @pwAllotmentHotelRid, @pErrCode OUTPUT, @pErrMsg OUTPUT;
                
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
                    IF @sErrorNum <> 50000 
                        SET @pErrCode = 999;
                    ELSE
                        SET @pErrCode=50000;

                END;
            --SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ',
            --                      @sCatchErrorMessage);
            
            SET @pErrMsg = CONCAT(@pErrMsg,@sCatchErrorMessage);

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