SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchRemittanceTran]
    /*
		eRemittanceTran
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

    PRINT 'eRemittanceTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eRemittanceTran';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eRemittanceTran ON;
        INSERT INTO RollsMaryArch.dbo.eRemittanceTran
        (
            RowID,
            wRefNo,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wAgentCodeIn,
            wTranType,
            wFromCurrCode,
            wAmount,
            wFromFxRate,
            wFromFxRateDiv,
            wToCurrCode,
            wHandlingRate,
            wHandlingAmt,
            wTrasferredAmt,
            wSysRemark,
            wPeriodCodeIn,
            wUpdBy,
            wUpdDt,
            wInputDate,
            wLocation,
            wStore,
            wRemark,
            wIsVoid,
            wExchangeStatus,
            wAuthBy,
            wGuid
        )
        SELECT ert.RowID,
               ert.wRefNo,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wCurDateTime,
               ert.wDate,
               ert.wShift,
               ert.wAgentCodeIn,
               ert.wTranType,
               ert.wFromCurrCode,
               ert.wAmount,
               ert.wFromFxRate,
               ert.wFromFxRateDiv,
               ert.wToCurrCode,
               ert.wHandlingRate,
               ert.wHandlingAmt,
               ert.wTrasferredAmt,
               ert.wSysRemark,
               ert.wPeriodCodeIn,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wInputDate,
               ert.wLocation,
               ert.wStore,
               ert.wRemark,
               ert.wIsVoid,
               ert.wExchangeStatus,
               ert.wAuthBy,
               ert.wGuid
        FROM RollsMary.dbo.eRemittanceTran ert
            LEFT JOIN RollsMaryArch.dbo.eRemittanceTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eRemittanceTran OFF;
        DELETE FROM RollsMary.dbo.eRemittanceTran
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
