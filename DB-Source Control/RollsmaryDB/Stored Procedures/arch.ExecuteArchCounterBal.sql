SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCounterBal]
    /*
		eCounterBalDtl
		eCounterBal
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

    PRINT 'eCounterBalDtl, eCounterBal';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCounterBalDtl';


        INSERT INTO RollsMaryArch.dbo.eCounterBalDtl
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wTranNo,
            wCurDateTime,
            wItemCode,
            wChipCode,
            wAmount,
            wUpdBy,
            wUpdDt,
            wPeriodCodeIn,
            wRemark,
            wCurrCode,
            wFxRate
        )
        SELECT ecbd.RowID,
               ecbd.wCompNo,
               ecbd.wCageCodeIn,
               ecbd.wTranNo,
               ecbd.wCurDateTime,
               ecbd.wItemCode,
               ecbd.wChipCode,
               ecbd.wAmount,
               ecbd.wUpdBy,
               ecbd.wUpdDt,
               ecbd.wPeriodCodeIn,
               ecbd.wRemark,
               ecbd.wCurrCode,
               ecbd.wFxRate
        FROM RollsMary.dbo.eCounterBalDtl AS ecbd
            INNER JOIN RollsMary.dbo.eCounterBal AS ecb
                ON ecb.wTranNo = ecbd.wTranNo
            LEFT JOIN RollsMaryArch.dbo.eCounterBalDtl yecbd
                ON ecbd.RowID = yecbd.RowID
        WHERE ecb.wDate < @pCutOffDate
              AND yecbd.RowID IS NULL;


        SET @sTableName = 'eCounterBal';

        INSERT INTO RollsMaryArch.dbo.eCounterBal
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wTranNo,
            wDate,
            wCurDateTime,
            wShift,
            wCounter,
            wCompCapital,
            wCompCapital_Lend,
            wNNChip_Cur,
            wNNChip_Safes,
            wNNChip_BF,
            wNNChip_Buy,
            wCChip_Cur,
            wCChip_Safes,
            wCChip_BF,
            wCash,
            wCheque,
            wRolling_Cur,
            wIOU,
            wStoreChip_CC,
            wStoreChip_NN,
            wStoreChip_Lend,
            wRollingBalAmt,
            wCounterBalAmt,
            wLineGrp,
            wLastUpdateTime,
            wUpdBy,
            wUpdDt,
            wPeriodCodeIn,
            wCurrCode,
            wFxRate,
            wShowType,
            wChipCode,
            wCounterChipCode
        )
        SELECT ecb.RowID,
               ecb.wCompNo,
               ecb.wCageCodeIn,
               ecb.wTranNo,
               ecb.wDate,
               ecb.wCurDateTime,
               ecb.wShift,
               ecb.wCounter,
               ecb.wCompCapital,
               ecb.wCompCapital_Lend,
               ecb.wNNChip_Cur,
               ecb.wNNChip_Safes,
               ecb.wNNChip_BF,
               ecb.wNNChip_Buy,
               ecb.wCChip_Cur,
               ecb.wCChip_Safes,
               ecb.wCChip_BF,
               ecb.wCash,
               ecb.wCheque,
               ecb.wRolling_Cur,
               ecb.wIOU,
               ecb.wStoreChip_CC,
               ecb.wStoreChip_NN,
               ecb.wStoreChip_Lend,
               ecb.wRollingBalAmt,
               ecb.wCounterBalAmt,
               ecb.wLineGrp,
               ecb.wLastUpdateTime,
               ecb.wUpdBy,
               ecb.wUpdDt,
               ecb.wPeriodCodeIn,
               ecb.wCurrCode,
               ecb.wFxRate,
               ecb.wShowType,
               ecb.wChipCode,
               ecb.wCounterChipCode
        FROM RollsMary.dbo.eCounterBal ecb
            LEFT JOIN RollsMaryArch.dbo.eCounterBal yecb
                ON ecb.RowID = yecb.RowID
        WHERE ecb.wDate < @pCutOffDate
              AND yecb.RowID IS NULL;


        SET @sTableName = 'eCounterBalDtl';

        DELETE FROM ecbd
        FROM RollsMary.dbo.eCounterBalDtl AS ecbd
            INNER JOIN RollsMary.dbo.eCounterBal AS ecb
                ON ecb.wTranNo = ecbd.wTranNo
        WHERE ecb.wDate < @pCutOffDate;

        SET @sTableName = 'eCounterBal';

        DELETE FROM RollsMary.dbo.eCounterBal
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
