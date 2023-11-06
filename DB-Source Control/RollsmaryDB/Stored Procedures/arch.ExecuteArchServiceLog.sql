SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchServiceLog]
    /*
		eServiceLog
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

    PRINT 'eServiceLog';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eServiceLog';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eServiceLog ON;
        INSERT INTO RollsMaryArch.dbo.eServiceLog
        (
            RowID,
            wProcessName,
            wLocationGrp,
            wTryRun,
            wLineGrp,
            wYearMth,
            wStartDateTime,
            wEndDateTime,
            wUpdBy,
            wAgentCodeIn
        )
        SELECT ert.RowID,
               ert.wProcessName,
               ert.wLocationGrp,
               ert.wTryRun,
               ert.wLineGrp,
               ert.wYearMth,
               ert.wStartDateTime,
               ert.wEndDateTime,
               ert.wUpdBy,
               ert.wAgentCodeIn
        FROM RollsMary.dbo.eServiceLog ert
            LEFT JOIN RollsMaryArch.dbo.eServiceLog esl
                ON ert.RowID = esl.RowID
        WHERE ert.wYearMth IS NOT NULL
              AND ert.wEndDateTime IS NOT NULL
              AND esl.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eServiceLog OFF;

        DELETE FROM RollsMary.dbo.eServiceLog
        WHERE wYearMth IS NOT NULL
              AND wEndDateTime IS NOT NULL;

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
