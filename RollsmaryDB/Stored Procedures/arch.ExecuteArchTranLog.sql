SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchTranLog]
    /*
		eTranLog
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

    PRINT 'eTranLog';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eTranLog';

        INSERT INTO RollsMaryArch.dbo.eTranLog
        (
            RowID,
            wCurDateTime,
            wCompNo,
            wCageCodeIn,
            wAgentCodeIn,
            wRecRid,
            wDataCode,
            wLogDesc,
            wOperation,
            wStatus,
            wRemark,
            wUpdBy,
            wUpdDt,
            wAuthBy
        )
        SELECT ert.RowID,
               ert.wCurDateTime,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wAgentCodeIn,
               ert.wRecRid,
               ert.wDataCode,
               ert.wLogDesc,
               ert.wOperation,
               ert.wStatus,
               ert.wRemark,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wAuthBy
        FROM RollsMary.dbo.eTranLog ert
            LEFT JOIN RollsMaryArch.dbo.eTranLog yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND yert.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eTranLog
        WHERE wCurDateTime < @pCutOffDate;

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
