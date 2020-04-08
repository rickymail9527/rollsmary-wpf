SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSysRetryProcessDone]
    /*
		eSysRetryProcessDone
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

    PRINT 'eSysRetryProcessDone';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSysRetryProcessDone';

        INSERT INTO RollsMaryArch.dbo.eSysRetryProcessDone
        (
            wCurDateTime,
            wType,
            wProcessName,
            wState,
            wTranNo,
            wRefNo,
            wQueryStr,
            wPostData,
            wResponse,
            wFailCnt,
            wStatus,
            wUpdDt
        )
        SELECT ert.wCurDateTime,
               ert.wType,
               ert.wProcessName,
               ert.wState,
               ert.wTranNo,
               ert.wRefNo,
               ert.wQueryStr,
               ert.wPostData,
               ert.wResponse,
               ert.wFailCnt,
               ert.wStatus,
               ert.wUpdDt
        FROM RollsMary.dbo.eSysRetryProcessDone ert
            LEFT JOIN RollsMaryArch.dbo.eSysRetryProcessDone yert
                ON ert.wCurDateTime = yert.wCurDateTime
                   AND ert.wType = yert.wType
        WHERE ert.wCurDateTime < @pCutOffDate
              AND yert.wCurDateTime IS NULL
              AND yert.wType IS NULL;

        DELETE FROM RollsMary.dbo.eSysRetryProcessDone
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
