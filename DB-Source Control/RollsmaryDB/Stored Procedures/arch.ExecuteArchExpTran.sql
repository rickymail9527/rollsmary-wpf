SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchExpTran]
    /*
		eExpTran
		eExpTranSettle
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

    PRINT 'eExpTranSettle, eExpTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eExpTranSettle';

        INSERT INTO RollsMaryArch.dbo.eExpTranSettle
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wExpRID,
            wSettleRID,
            wAmount,
            wType,
            wUpdBy,
            wUpdDt
        )
        SELECT ets.RowID,
               ets.wCompNo,
               ets.wCageCodeIn,
               ets.wExpRID,
               ets.wSettleRID,
               ets.wAmount,
               ets.wType,
               ets.wUpdBy,
               ets.wUpdDt
        FROM RollsMary.dbo.eExpTranSettle AS ets
            INNER JOIN RollsMary.dbo.eExpTran ext
                ON ets.wSettleRID = ext.RowID
            LEFT JOIN RollsMaryArch.dbo.eExpTranSettle yets
                ON ets.RowID = yets.RowID
        WHERE ext.wCurDateTime < @pCutOffDate
              AND yets.RowID IS NULL;


        SET @sTableName = 'eExpTran';


        INSERT INTO RollsMaryArch.dbo.eExpTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wTranNo,
            wDate,
            wCurDateTime,
            wShift,
            wAgentCodeIn,
            wCardCodeIn,
            wCustName,
            wRequestAgentCodeIn,
            wShopName,
            wExpTypeCode,
            wExpTargetCode,
            wExpCode,
            wExpSubCode1,
            wCurCode,
            wRoomNo,
            wRoomCfmCode,
            wRoomBookDt,
            wRoomCheckInDt,
            wRoomDeptDt,
            wNight,
            wUnit,
            wPrice,
            wRoomExpAmt,
            wAmount,
            wExpLocation,
            wVoucherNo,
            wVoucherDt,
            wRemark,
            wPeriodCodeIn,
            wExpType,
            wExpGroup,
            wDeductType,
            wPrtPage,
            wPrtRow,
            wTotSetAmt,
            wUpdBy,
            wUpdDt,
            wRefRid,
            wReferId,
            wExpSite,
            wReferUpdBy,
            wEliteCodeIn,
            wSettleInstantTranNo,
            wIsAdj,
            wForeignTranRefNo,
            wFxRateHKD,
            wFxRateRMB,
            wExpDesc,
            wExtUpdBy,
            wInvoiceDateTime_CRM,
            wAmountActual_CRM,
            wCardNo_CRM,
            wAuthorizer_CRM,
            wExpCategory,
            wGuid,
            wIsDeposit,
            wIsDepositDone,
            wProductCategory,
            wProductDetail,
            wBookingRid,
            wBookingActionRid,
            wIsDepositExposed,
            wBookingStatus
        )
        SELECT ext.RowID,
               ext.wCompNo,
               ext.wCageCodeIn,
               ext.wTranNo,
               ext.wDate,
               ext.wCurDateTime,
               ext.wShift,
               ext.wAgentCodeIn,
               ext.wCardCodeIn,
               ext.wCustName,
               ext.wRequestAgentCodeIn,
               ext.wShopName,
               ext.wExpTypeCode,
               ext.wExpTargetCode,
               ext.wExpCode,
               ext.wExpSubCode1,
               ext.wCurCode,
               ext.wRoomNo,
               ext.wRoomCfmCode,
               ext.wRoomBookDt,
               ext.wRoomCheckInDt,
               ext.wRoomDeptDt,
               ext.wNight,
               ext.wUnit,
               ext.wPrice,
               ext.wRoomExpAmt,
               ext.wAmount,
               ext.wExpLocation,
               ext.wVoucherNo,
               ext.wVoucherDt,
               ext.wRemark,
               ext.wPeriodCodeIn,
               ext.wExpType,
               ext.wExpGroup,
               ext.wDeductType,
               ext.wPrtPage,
               ext.wPrtRow,
               ext.wTotSetAmt,
               ext.wUpdBy,
               ext.wUpdDt,
               ext.wRefRid,
               ext.wReferId,
               ext.wExpSite,
               ext.wReferUpdBy,
               ext.wEliteCodeIn,
               ext.wSettleInstantTranNo,
               ext.wIsAdj,
               ext.wForeignTranRefNo,
               ext.wFxRateHKD,
               ext.wFxRateRMB,
               ext.wExpDesc,
               ext.wExtUpdBy,
               ext.wInvoiceDateTime_CRM,
               ext.wAmountActual_CRM,
               ext.wCardNo_CRM,
               ext.wAuthorizer_CRM,
               ext.wExpCategory,
               ext.wGuid,
               ext.wIsDeposit,
               ext.wIsDepositDone,
               ext.wProductCategory,
               ext.wProductDetail,
               ext.wBookingRid,
               ext.wBookingActionRid,
               ext.wIsDepositExposed,
               ext.wBookingStatus
        FROM RollsMary.dbo.eExpTran AS ext
            LEFT JOIN RollsMaryArch.dbo.eExpTran yext
                ON ext.RowID = yext.RowID
        WHERE ext.wCurDateTime < @pCutOffDate
              AND yext.RowID IS NULL;

        SET @sTableName = 'eExpTranSettle';

        DELETE FROM ets
        FROM RollsMary.dbo.eExpTranSettle AS ets
            INNER JOIN RollsMary.dbo.eExpTran ext
                ON ets.wSettleRID = ext.RowID
        WHERE ext.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eExpTran';

        DELETE FROM RollsMary.dbo.eExpTran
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
