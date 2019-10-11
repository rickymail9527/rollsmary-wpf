SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchQueProcsDone]
    /*
		eQueProcsDone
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

    PRINT 'eQueProcsDone';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eQueProcsDone';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eQueProcsDone ON;
        INSERT INTO RollsMaryArch.dbo.eQueProcsDone
        (
            RowID,
            wCompNo,
            wProcsType,
            wSpName,
            wSpParam,
            wStatus,
            wCrtDt,
            wCrtBy,
            wUpdDt,
            wUpdBy,
            wOrigRowID,
            wResponse,
            wPriority
        )
        SELECT eqpd.RowID,
               eqpd.wCompNo,
               eqpd.wProcsType,
               eqpd.wSpName,
               eqpd.wSpParam,
               eqpd.wStatus,
               eqpd.wCrtDt,
               eqpd.wCrtBy,
               eqpd.wUpdDt,
               eqpd.wUpdBy,
               eqpd.wOrigRowID,
               eqpd.wResponse,
               eqpd.wPriority
        FROM RollsMary.dbo.eQueProcsDone eqpd
            LEFT JOIN RollsMaryArch.dbo.eQueProcsDone yeqpd
                ON eqpd.RowID = yeqpd.RowID
        WHERE eqpd.wUpdDt < @pCutOffDate
              AND yeqpd.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eQueProcsDone OFF;

        DELETE FROM RollsMary.dbo.eQueProcsDone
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
