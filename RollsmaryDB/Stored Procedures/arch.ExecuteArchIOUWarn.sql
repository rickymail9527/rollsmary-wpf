SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchIOUWarn]
    /*
		eIOUWarn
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

    PRINT 'eIOUWarn';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eIOUWarn';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUWarn ON;
        INSERT INTO RollsMaryArch.dbo.eIOUWarn
        (
            RowID,
            wDate,
            wReportType,
            wRecType,
            wAgentCodeIn,
            wShowOverDue,
            wShowSubLevel,
            wOverDueDays,
            wMessage,
            wSendDateTime,
            wStatus,
            wUpdBy,
            wUpdDt,
            wNeedNotSend,
            wMType
        )
        SELECT eiouw.RowID,
               eiouw.wDate,
               eiouw.wReportType,
               eiouw.wRecType,
               eiouw.wAgentCodeIn,
               eiouw.wShowOverDue,
               eiouw.wShowSubLevel,
               eiouw.wOverDueDays,
               eiouw.wMessage,
               eiouw.wSendDateTime,
               eiouw.wStatus,
               eiouw.wUpdBy,
               eiouw.wUpdDt,
               eiouw.wNeedNotSend,
               eiouw.wMType
        FROM RollsMary.dbo.eIOUWarn AS eiouw
            LEFT JOIN RollsMaryArch.dbo.eIOUWarn yeiouw
                ON eiouw.RowID = yeiouw.RowID
        WHERE eiouw.wDate < @pCutOffDate
              AND yeiouw.RowID IS NULL;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUWarn OFF;
        DELETE FROM RollsMary.dbo.eIOUWarn
        WHERE wDate < @pCutOffDate;
        COMMIT;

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
