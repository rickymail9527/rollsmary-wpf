SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCustomerChipTran]
    /*
		eCustomerChipTran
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

    PRINT 'eCustomerChipTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCustomerChipTran';

        INSERT INTO RollsMaryArch.dbo.eCustomerChipTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wCurDateTime,
            wShift,
            wOrgDate,
            wCounter,
            wTranType,
            wAgentCodeIn,
            wRefNo,
            wChipCode,
            wCashChip,
            wNNChip,
            wCashChip_ToNew,
            wNNChip_ToNew,
            wStoreType,
            wType,
            wRemark,
            wStatus,
            wLastSettleDate,
            wTotSetAmt_Cash,
            wTotSetAmt_NN,
            wPeriodCodeIn,
            wPrtPage,
            wPrtRow,
            wLinkRefNo,
            wGuid,
            wUpdBy,
            wUpdDt,
            wGrpTotAmt_Cash,
            wIsInternal,
            wIsInterest,
            wInterestYearMth,
            wAuthBy,
            wIOURefNo,
            wGuidType,
            wCustomerRid,
            wSettleInstantTranNo,
            wCurrCode,
            wFxRate,
            wMonthlyRowID,
            wToken,
            wIsTransfer
        )
        SELECT ecct.RowID,
               ecct.wCompNo,
               ecct.wCageCodeIn,
               ecct.wDate,
               ecct.wCurDateTime,
               ecct.wShift,
               ecct.wOrgDate,
               ecct.wCounter,
               ecct.wTranType,
               ecct.wAgentCodeIn,
               ecct.wRefNo,
               ecct.wChipCode,
               ecct.wCashChip,
               ecct.wNNChip,
               ecct.wCashChip_ToNew,
               ecct.wNNChip_ToNew,
               ecct.wStoreType,
               ecct.wType,
               ecct.wRemark,
               ecct.wStatus,
               ecct.wLastSettleDate,
               ecct.wTotSetAmt_Cash,
               ecct.wTotSetAmt_NN,
               ecct.wPeriodCodeIn,
               ecct.wPrtPage,
               ecct.wPrtRow,
               ecct.wLinkRefNo,
               ecct.wGuid,
               ecct.wUpdBy,
               ecct.wUpdDt,
               ecct.wGrpTotAmt_Cash,
               ecct.wIsInternal,
               ecct.wIsInterest,
               ecct.wInterestYearMth,
               ecct.wAuthBy,
               ecct.wIOURefNo,
               ecct.wGuidType,
               ecct.wCustomerRid,
               ecct.wSettleInstantTranNo,
               ecct.wCurrCode,
               ecct.wFxRate,
               ecct.wMonthlyRowID,
               ecct.wToken,
               ecct.wIsTransfer
        FROM RollsMary.dbo.eCustomerChipTran AS ecct
            LEFT JOIN RollsMaryArch.dbo.eCustomerChipTran yecct
                ON ecct.RowID = yecct.RowID
        WHERE ecct.wCurDateTime < @pCutOffDate
              AND yecct.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eCustomerChipTran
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
