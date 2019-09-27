SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE  PROCEDURE [test].[SetTranTest]
	/*
	
	DECLARE @pErrCode INT =0, @pErrMsg NVARCHAR(200)=''
	EXEC qa.SetTranTest 0, @pErrCode output, @pErrMsg output
	SELECT @pErrCode, @pErrMsg

	*/

	@pTestMode   INT = 0,		-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode    INT = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
	--DBML
    SET NOCOUNT ON;
	DECLARE @sBeginTranCount INT = 0;

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;


		--UPDATE ut SET ut.wMaxSec=5
		--FROM qa.mUnitTest ut WHERE RowID in (7863)


		SET @pErrCode = 123456;
		RAISERROR ('Deleted operation is not allowed', 16, 1);

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

			PRINT 'In catch: @sBeginTranCount is Zero';
            ---- Write Log
            --EXEC spa.WriteErrorLog @pMainCompNo,
            --                       @pMainCompNo,
            --                       'DB',
            --                       'ERROR',
            --                       @sProcedureName,
            --                       @pErrMsg,
            --                       @sRtnCodeLog OUTPUT,
            --                       @sErrMessageLog OUTPUT;
        END;
        ELSE
		BEGIN
			PRINT 'In catch: @sBeginTranCount > Zero';					
            THROW;
		END
    END CATCH;

END;



GO
