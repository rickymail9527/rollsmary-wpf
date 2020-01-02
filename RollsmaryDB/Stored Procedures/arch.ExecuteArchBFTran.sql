SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchBFTran]
    /*
		eBFTranSettle,
		eBFTran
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

    PRINT 'eBFTranSettle, eBFTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eBFTranSettle';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eBFTranSettle ON;
        INSERT INTO RollsMaryArch.dbo.eBFTranSettle
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wBFRID,
            wSettleRID,
            wAmount,
            wUpdBy,
            wUpdDt,
            wSettleInstantTranNo,
            wCurrCode,
            wFxRate,
            wAmountHKD,
            wGuid
        )
        SELECT ebfts.RowID,
               ebfts.wCompNo,
               ebfts.wCageCodeIn,
               ebfts.wBFRID,
               ebfts.wSettleRID,
               ebfts.wAmount,
               ebfts.wUpdBy,
               ebfts.wUpdDt,
               ebfts.wSettleInstantTranNo,
               ebfts.wCurrCode,
               ebfts.wFxRate,
               ebfts.wAmountHKD,
               ebfts.wGuid
        FROM RollsMary.dbo.eBFTranSettle AS ebfts
            INNER JOIN RollsMary.dbo.eBFTran eBFT
                ON ebfts.wSettleRID = eBFT.RowID
            LEFT JOIN RollsMaryArch.dbo.eBFTranSettle yebfts
                ON ebfts.RowID = yebfts.RowID
        WHERE eBFT.wPeriodCodeIn < @pCutOffDate
              AND yebfts.RowID IS NULL
              AND wStatus = 'C';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eBFTranSettle OFF;

        SET @sTableName = 'eBFTran';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eBFTran ON;
        INSERT INTO RollsMaryArch.dbo.eBFTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wPeriodCodeIn,
            wDate,
            wShift,
            wCurDateTime,
            wTranNo,
            wAgentCodeIn,
            wFrAgentCodeIn,
            wCurrCode,
            wInAmt,
            wOutAmt,
            wExpirePeriod,
            wActionType,
            wItemGrp,
            wRemark,
            wTotSetAmt,
            wLastSettleDate,
            wStatus,
            wUpdBy,
            wUpdDt,
            wSettleTranNo,
            wPeriodCodeIn_Process,
            wBFRID,
            wSettleInstantTranNo,
            wFxRate,
            wInAmtHKD,
            wOutAmtHKD,
            wTotSetAmtHKD,
            wExpGroup,
            wGuid,
            wPointType,
            wMonthlyInterestRID,
            wIsTransfer
        )
        SELECT eBFT.RowID,
               eBFT.wCompNo,
               eBFT.wCageCodeIn,
               eBFT.wPeriodCodeIn,
               eBFT.wDate,
               eBFT.wShift,
               eBFT.wCurDateTime,
               eBFT.wTranNo,
               eBFT.wAgentCodeIn,
               eBFT.wFrAgentCodeIn,
               eBFT.wCurrCode,
               eBFT.wInAmt,
               eBFT.wOutAmt,
               eBFT.wExpirePeriod,
               eBFT.wActionType,
               eBFT.wItemGrp,
               eBFT.wRemark,
               eBFT.wTotSetAmt,
               eBFT.wLastSettleDate,
               eBFT.wStatus,
               eBFT.wUpdBy,
               eBFT.wUpdDt,
               eBFT.wSettleTranNo,
               eBFT.wPeriodCodeIn_Process,
               eBFT.wBFRID,
               eBFT.wSettleInstantTranNo,
               eBFT.wFxRate,
               eBFT.wInAmtHKD,
               eBFT.wOutAmtHKD,
               eBFT.wTotSetAmtHKD,
               eBFT.wExpGroup,
               eBFT.wGuid,
               eBFT.wPointType,
               eBFT.wMonthlyInterestRID,
               eBFT.wIsTransfer
        FROM RollsMary.dbo.eBFTran AS eBFT
            LEFT JOIN RollsMaryArch.dbo.eBFTran yeBFT
                ON eBFT.RowID = yeBFT.RowID
        WHERE eBFT.wPeriodCodeIn < @pCutOffDate
              AND yeBFT.RowID IS NULL
              AND eBFT.wStatus = 'C';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eBFTran OFF;
        SET @sTableName = 'eBFTranSettle';

        DELETE FROM ebfts
        FROM RollsMary.dbo.eBFTranSettle AS ebfts
            INNER JOIN RollsMary.dbo.eBFTran eBFT
                ON ebfts.wSettleRID = eBFT.RowID
        WHERE eBFT.wPeriodCodeIn < @pCutOffDate
              AND wStatus = 'C';

        SET @sTableName = 'eBFTran';

        DELETE FROM RollsMary.dbo.eBFTran
        WHERE wPeriodCodeIn < @pCutOffDate
              AND wStatus = 'C';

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
