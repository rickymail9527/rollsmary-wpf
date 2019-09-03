SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchDeptNotification]
    /*
		eDeptNotification
	*/

    -- Add the parameters for the stored procedure here
    @pCutOffDate DATETIME2,
    @pErrCode INT OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET ANSI_WARNINGS OFF;

    ----------------------------------------

    DECLARE @sContext_info VARBINARY(128),
            @sTableName VARCHAR(50),
            @sBeginTranCount INT = 0;

    SET @sContext_info = CAST('skipLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    SET @sContext_info = CAST('skiptableLog' AS VARBINARY(128));
    SET CONTEXT_INFO @sContext_info;

    ----------------------------------------

    PRINT 'eDeptNotification';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eDeptNotification';

        INSERT INTO RollsMaryArch.dbo.eDeptNotification
        (
            RowID,
            wFunctionCd,
            wCompNo,
            wToCompNo,
            wAgentCodeIn,
            wCageCodeIn,
            wCounter,
            wRefNo,
            wRefRid,
            wRefTable,
            wFmDeptRid,
            wToDeptRid,
            wStatus,
            wData,
            wCurDateTime,
            wUpdDt,
            wUpdBy,
            wCreateBy
        )
        SELECT edn.RowID,
               edn.wFunctionCd,
               edn.wCompNo,
               edn.wToCompNo,
               edn.wAgentCodeIn,
               edn.wCageCodeIn,
               edn.wCounter,
               edn.wRefNo,
               edn.wRefRid,
               edn.wRefTable,
               edn.wFmDeptRid,
               edn.wToDeptRid,
               edn.wStatus,
               edn.wData,
               edn.wCurDateTime,
               edn.wUpdDt,
               edn.wUpdBy,
               edn.wCreateBy
        FROM RollsMary.dbo.eDeptNotification AS edn
            LEFT JOIN RollsMaryArch.dbo.eDeptNotification yedn
                ON edn.RowID = yedn.RowID
        WHERE edn.wUpdDt < @pCutOffDate
              AND yedn.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eDeptNotification
        WHERE wUpdDt < @pCutOffDate;

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            COMMIT;
        END;
    END TRY
    BEGIN CATCH
        DECLARE @xstate INT;

        SELECT @pErrCode = ERROR_NUMBER(),
               @pErrMsg = CONCAT(@pErrMsg, CHAR(10), @sTableName, ' - ', '(', ERROR_NUMBER(), ') ', ERROR_MESSAGE()),
               @xstate = XACT_STATE();

        IF @sBeginTranCount = 0
           AND
           (
               @xstate = 1
               OR @xstate = -1
           )
        BEGIN
            -- transaction created within this sp
            ROLLBACK;
        END;
    END CATCH;
END;




GO
