SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[ActionRoomAllotment]
    @pXML               XML ,
    @pActionType        CHAR(1) , -- I/U/D
    @pMainCompNo        INT ,
    @pRoomAllotmentRID  BIGINT OUTPUT ,
    @pErrCode           INT OUTPUT ,
    @pErrMsg            NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;                      

        -- dbml
        --------------------------------------
        --DECLARE @vResult TABLE (RowID BIGINT PRIMARY KEY);

        --SELECT * FROM @vResult;
        --------------------------------------
        DECLARE @sBeginTranCount INT,
                @sUpdBy          BIGINT;	
		
        SELECT  @sUpdBy = T.tmp.value('@wUpdBy', 'BIGINT')
        FROM @pXML.nodes('DataSet/SetRoomAllotmentResult') T(tmp);

        SET @pErrCode = 0 ;
        SET @pErrMsg = '';
        SET @sBeginTranCount = @@trancount;

        BEGIN TRY
            IF @sBeginTranCount = 0
            BEGIN
                BEGIN TRAN;
            END;

            EXEC spa.SetRoomAllotment @pXML, @pActionType, @pMainCompNo, 'N', @pRoomAllotmentRID OUTPUT, @pErrCode OUTPUT, @pErrMsg OUTPUT;
            
            EXEC spa.SetServiceCounterAllotment @pXML, @pActionType, @pMainCompNo, 'N', @pRoomAllotmentRID, @pErrCode OUTPUT, @pErrMsg OUTPUT;			    				
			    
            EXEC spa.SetTerminateAllotmentGroup @pRoomAllotmentRID, @sUpdBy, @pMainCompNo, @pErrCode OUTPUT, @pErrMsg OUTPUT;
            
            IF @sBeginTranCount = 0 AND @@trancount > 0
            BEGIN
                COMMIT;
            END;
        END TRY
        BEGIN CATCH
            DECLARE @sErrorNum          INT ,
                    @sCatchErrorMessage NVARCHAR(4000) ,
                    @xstate             INT ,
                    @sProcedureName     VARCHAR(100) ,
                    @sRtnCodeLog        INT ,
                    @sErrMessageLog     NVARCHAR(4000);
	        
            SELECT  @sErrorNum          = ERROR_NUMBER() ,
                    @sCatchErrorMessage = ERROR_MESSAGE() ,
                    @xstate             = XACT_STATE() ,
                    @sProcedureName     = OBJECT_NAME(@@PROCID);
			
            IF ISNULL(@pErrCode, 0) = 0
            BEGIN
                SET @pErrCode = 999;
            END;

            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND ( @xstate = 1 OR @xstate = -1 )
            BEGIN
                ROLLBACK;
            END;
	        
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
        END CATCH;
    END;
GO
