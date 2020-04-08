SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCreditControlBookmark]
    /*
		eCreditControlBookmark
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

    PRINT 'eCreditControlBookmark';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCreditControlBookmark';

        INSERT INTO RollsMaryArch.dbo.eCreditControlBookmark
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wPeriodCodeIn,
            wType,
            wAgentCodeIn,
            wRefNo,
            wBookmarkStaff,
            wBookmarkTeam,
            wRemark,
            wActive,
            wUpdBy,
            wUpdDt
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wCurDateTime,
               ert.wDate,
               ert.wShift,
               ert.wPeriodCodeIn,
               ert.wType,
               ert.wAgentCodeIn,
               ert.wRefNo,
               ert.wBookmarkStaff,
               ert.wBookmarkTeam,
               ert.wRemark,
               ert.wActive,
               ert.wUpdBy,
               ert.wUpdDt
        FROM RollsMary.dbo.eCreditControlBookmark AS ert
            LEFT JOIN RollsMaryArch.dbo.eCreditControlBookmark yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND yert.RowID IS NULL
              AND ert.wActive = 'A';

        DELETE FROM RollsMary.dbo.eCreditControlBookmark
        WHERE wCurDateTime < @pCutOffDate
              AND wActive = 'A';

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
