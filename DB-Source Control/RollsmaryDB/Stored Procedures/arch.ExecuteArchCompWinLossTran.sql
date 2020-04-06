SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCompWinLossTran]
    /*
		eCompWinLossTranDtl
		eCompWinLossTran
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

    PRINT 'eCompWinLossTranDtl, eCompWinLossTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCompWinLossTranDtl';


        INSERT INTO RollsMaryArch.dbo.eCompWinLossTranDtl
        (
            RowID,
            wCompWLTranRowID,
            wCompName,
            wCurDateTime,
            wChipType,
            wWinLossAmt,
            wBuyChipAmt,
            wRollingAmt,
            wCasinoWinLossAmt,
            wCurrCode,
            wUpdBy,
            wUpdDt
        )
        SELECT ecwltd.RowID,
               ecwltd.wCompWLTranRowID,
               ecwltd.wCompName,
               ecwltd.wCurDateTime,
               ecwltd.wChipType,
               ecwltd.wWinLossAmt,
               ecwltd.wBuyChipAmt,
               ecwltd.wRollingAmt,
               ecwltd.wCasinoWinLossAmt,
               ecwltd.wCurrCode,
               ecwltd.wUpdBy,
               ecwltd.wUpdDt
        FROM RollsMary.dbo.eCompWinLossTranDtl AS ecwltd
            INNER JOIN RollsMary.dbo.eCompWinLossTran AS ecwlt
                ON ecwlt.RowID = ecwltd.wCompWLTranRowID
            LEFT JOIN RollsMaryArch.dbo.eCompWinLossTranDtl yecwltd
                ON ecwltd.RowID = yecwltd.RowID
        WHERE ecwlt.wCurDateTime < @pCutOffDate
              AND yecwltd.RowID IS NULL;


        SET @sTableName = 'eCompWinLossTran';


        INSERT INTO RollsMaryArch.dbo.eCompWinLossTran
        (
            RowID,
            wCompNo,
            wCurDateTime,
            wDate,
            wUpdBy,
            wUpdDt,
            wCageCodeIn
        )
        SELECT cwlt.RowID,
               cwlt.wCompNo,
               cwlt.wCurDateTime,
               cwlt.wDate,
               cwlt.wUpdBy,
               cwlt.wUpdDt,
               cwlt.wCageCodeIn
        FROM RollsMary.dbo.eCompWinLossTran cwlt
            LEFT JOIN RollsMaryArch.dbo.eCompWinLossTran ycwlt
                ON ycwlt.RowID = cwlt.RowID
        WHERE cwlt.wCurDateTime < @pCutOffDate
              AND ycwlt.RowID IS NULL;


        SET @sTableName = 'eCompWinLossTranDtl';

        DELETE FROM ecwltd
        FROM RollsMary.dbo.eCompWinLossTranDtl AS ecwltd
            INNER JOIN RollsMary.dbo.eCompWinLossTran AS ecwlt
                ON ecwlt.RowID = ecwltd.wCompWLTranRowID
        WHERE ecwlt.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eCompWinLossTran';

        DELETE FROM RollsMary.dbo.eCompWinLossTran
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
