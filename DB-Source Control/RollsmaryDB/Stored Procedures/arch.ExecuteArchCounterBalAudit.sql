SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCounterBalAudit]
    /*
		eCounterBalAudit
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

    PRINT 'eCounterBalAudit';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCounterBalAudit';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eCounterBalAudit ON;
        INSERT INTO RollsMaryArch.dbo.eCounterBalAudit
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wShift,
            wLineGrp,
            wCashAmt,
            wCashChipAmt,
            wNNChipAmt,
            wNNChipForeignAmt,
            wPromissoryNoteAmt,
            wBalToBeSettledAmt,
            wUpdBy,
            wUpdDt,
            wType,
            wCurrCode,
            wFxRate
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wDate,
               ert.wShift,
               ert.wLineGrp,
               ert.wCashAmt,
               ert.wCashChipAmt,
               ert.wNNChipAmt,
               ert.wNNChipForeignAmt,
               ert.wPromissoryNoteAmt,
               ert.wBalToBeSettledAmt,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wType,
               ert.wCurrCode,
               ert.wFxRate
        FROM RollsMary.dbo.eCounterBalAudit AS ert
            LEFT JOIN RollsMaryArch.dbo.eCounterBalAudit yert
                ON ert.RowID = yert.RowID
        WHERE ert.wDate < @pCutOffDate
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eCounterBalAudit OFF;

        DELETE FROM RollsMary.dbo.eCounterBalAudit
        WHERE wDate < @pCutOffDate;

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
