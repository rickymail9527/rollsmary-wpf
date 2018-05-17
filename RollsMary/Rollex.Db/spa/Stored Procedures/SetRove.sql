-- =============================================
-- Author:		David Tsang
-- Create date:	20/10/2016
-- Description:	大額 SET SP
-- =============================================
CREATE PROCEDURE [spa].[SetRove]
    (
      @pXMLRoveTran XML,
      @pXMLRoveTranDtl XML,
      @pActionType CHAR(1), -- I/U/D
      @pMainCompNo INT,
      @pUpdBy BIGINT,
	  @pRtnTable CHAR(1) = 'Y',
      @pErrCode INT = 0 OUTPUT,
      @pErrMsg NVARCHAR(200) OUTPUT
      
    )
AS
    BEGIN	
	/*
		版面：戶口 > 巨額報表管理
	*/
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;


        DECLARE
            @sBeginTranCount INT = 0,
            @sReturnRID BIGINT = 0;

		--select @sReturnRID
		--return

						
			SET @sBeginTranCount = @@trancount;
			SELECT @pErrCode = 0, @pErrMsg = '';

        BEGIN TRY
			
            IF @sBeginTranCount = 0
                BEGIN
                    BEGIN TRAN;
                END;

            EXEC spa.SetRoveTran @pXMLRoveTran, @pActionType, @pMainCompNo, @pUpdBy, @pErrCode OUTPUT, @pErrMsg OUTPUT,
                @sReturnRID OUTPUT;
			
			--PRINT @pErrMsg
		  --PRINT 'Reture RID: ' + @sReturnRID;

            EXEC spa.SetRoveTranDtl @pXMLRoveTranDtl, @pMainCompNo, @sReturnRID, @pUpdBy, @pErrCode OUTPUT,
                @pErrMsg OUTPUT;		  

            IF @sBeginTranCount = 0 AND
                @@trancount > 0
                BEGIN
                    COMMIT;
                END;
			
        END TRY
        BEGIN CATCH
            DECLARE
                @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);
	        
            SELECT
                @sErrorNum = ERROR_NUMBER(),
                @sCatchErrorMessage = ERROR_MESSAGE(),
                @xstate = XACT_STATE(),
                @sProcedureName = OBJECT_NAME(@@PROCID);

		  SELECT
                @sErrorNum,
                @sCatchErrorMessage,
                @xstate,
                @sProcedureName;
			
            IF ISNULL(@pErrCode, 0) = 0
                BEGIN
                    SET @pErrCode = 999;
                END;
            SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
			
            IF @sBeginTranCount = 0 AND
                (
                  @xstate = 1 OR
                  @xstate = -1
                )
                BEGIN
				-- transaction created within this sp
                    ROLLBACK;

				PRINT 'ROLLBACK';
                END;
	        
	        -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT,
                @sErrMessageLog OUTPUT;
        END CATCH;
    
    END;