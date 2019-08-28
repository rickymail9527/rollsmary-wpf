SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchForeignTran]
    /*
		eForeignTran
		eForeignTranAgent
		eForeignTranDtl
		eForeignTranDtlInOut
		eForeignTranDtlPhoto
		eForeignTranDtlRoll
		eForeignTranSettle
		eForeignTranSMS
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

    PRINT 'eForeignTran, eForeignTranAgent, eForeignTranDtl, eForeignTranDtlInOut, eForeignTranDtlPhoto, eForeignTranDtlRoll, eForeignTranSettle, eForeignTranSMS';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eForeignTranAgent';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranAgent ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTranAgent
        (
            wForeignTranRID,
            wAgentCodeIn,
            wParticipantName,
            wParticipantType,
            wRatio,
            wCommRate,
            wUpdBy,
            wUpdDt
        )
        SELECT efta.wForeignTranRID,
               efta.wAgentCodeIn,
               efta.wParticipantName,
               efta.wParticipantType,
               efta.wRatio,
               efta.wCommRate,
               efta.wUpdBy,
               efta.wUpdDt
        FROM RollsMary.dbo.eForeignTranAgent AS efta
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON efta.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranAgent OFF;
        SET @sTableName = 'eForeignTranSMS';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranSMS ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTranSMS
        (
            wDate,
            wSMSType,
            wRecType,
            wAgentCodeIn,
            wForeignTranRID,
            wForeignTranDtlRID,
            wSMSRID,
            wMessage,
            wSendDateTime,
            wStatus,
            wUpdBy,
            wUpdDt,
            wNeedNotSend
        )
        SELECT eftsms.wDate,
               eftsms.wSMSType,
               eftsms.wRecType,
               eftsms.wAgentCodeIn,
               eftsms.wForeignTranRID,
               eftsms.wForeignTranDtlRID,
               eftsms.wSMSRID,
               eftsms.wMessage,
               eftsms.wSendDateTime,
               eftsms.wStatus,
               eftsms.wUpdBy,
               eftsms.wUpdDt,
               eftsms.wNeedNotSend
        FROM RollsMary.dbo.eForeignTranSMS AS eftsms
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftsms.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranSMS OFF;
        SET @sTableName = 'eForeignTranSettle';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranSettle ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTranSettle
        (
            wCompNo,
            wCurDateTime,
            wDate,
            wShift,
            wAgentCodeIn,
            wCapitalType,
            wCommRate,
            wRatio,
            wCapitalCurrCode,
            wCapitalCommission,
            wCapitalDrink,
            wCapitalExpense,
            wCapitalCashOut,
            wCapitalCashIn,
            wCapitalRedEnv,
            wCapitalPettyCash,
            wCapitalExpRebate,
            wCapitalDiscountRebate,
            wCapitalRealWinLoss,
            wCustCurrCode,
            wCustCommission,
            wCustDrink,
            wCustDiscountRebate,
            wCustRealWinLoss,
            wSettleCurrCode,
            wSettleCommission,
            wSettleDrink,
            wSettleDiscountRebate,
            wSettleRealWinLoss,
            wSettleRealWinLossDiff,
            wSettleCommissionDiff,
            wSettleDrinkDiff,
            wSettleExchangeDiff,
            wCommissionHKD,
            wDrinkHKD,
            wRealWinLossHKD,
            wRealWinLossDiffHKD,
            wCommissionDiffHKD,
            wDrinkDiffHKD,
            wExchangeDiffHKD,
            wSettleDateTime,
            wType,
            wUpdBy,
            wUpdDt,
            wForeignTourNo,
            wForeignTranRID,
            wTranDate,
            wForeignAgentCodeIn,
            wParticipantName,
            wDrinkRate,
            wFxRate,
            wDiscountRebateRate,
            wAirTicketRebate,
            wCapitalAirTicketRebate,
            wCustAirTicketRebate,
            wSettleExpense,
            wSettleCashOut,
            wSettleCashIn,
            wSettleRedEnv,
            wSettlePettyCash,
            wSettleExpRebate,
            wSettleAirTicketRebate,
            wCapitalQuickRepayCommRebate,
            wCustQuickRepayCommRebate,
            wSettleQuickRepayCommRebate,
            wCapitalFCashRollQuickRepayRebate,
            wCustFCashRollQuickRepayRebate,
            wSettleFCashRollQuickRepayRebate,
            wRemark,
            wCapitalTips,
            wDateFxRate,
            wDateFxRateDiv
        )
        SELECT efts.wCompNo,
               efts.wCurDateTime,
               efts.wDate,
               efts.wShift,
               efts.wAgentCodeIn,
               efts.wCapitalType,
               efts.wCommRate,
               efts.wRatio,
               efts.wCapitalCurrCode,
               efts.wCapitalCommission,
               efts.wCapitalDrink,
               efts.wCapitalExpense,
               efts.wCapitalCashOut,
               efts.wCapitalCashIn,
               efts.wCapitalRedEnv,
               efts.wCapitalPettyCash,
               efts.wCapitalExpRebate,
               efts.wCapitalDiscountRebate,
               efts.wCapitalRealWinLoss,
               efts.wCustCurrCode,
               efts.wCustCommission,
               efts.wCustDrink,
               efts.wCustDiscountRebate,
               efts.wCustRealWinLoss,
               efts.wSettleCurrCode,
               efts.wSettleCommission,
               efts.wSettleDrink,
               efts.wSettleDiscountRebate,
               efts.wSettleRealWinLoss,
               efts.wSettleRealWinLossDiff,
               efts.wSettleCommissionDiff,
               efts.wSettleDrinkDiff,
               efts.wSettleExchangeDiff,
               efts.wCommissionHKD,
               efts.wDrinkHKD,
               efts.wRealWinLossHKD,
               efts.wRealWinLossDiffHKD,
               efts.wCommissionDiffHKD,
               efts.wDrinkDiffHKD,
               efts.wExchangeDiffHKD,
               efts.wSettleDateTime,
               efts.wType,
               efts.wUpdBy,
               efts.wUpdDt,
               efts.wForeignTourNo,
               efts.wForeignTranRID,
               efts.wTranDate,
               efts.wForeignAgentCodeIn,
               efts.wParticipantName,
               efts.wDrinkRate,
               efts.wFxRate,
               efts.wDiscountRebateRate,
               efts.wAirTicketRebate,
               efts.wCapitalAirTicketRebate,
               efts.wCustAirTicketRebate,
               efts.wSettleExpense,
               efts.wSettleCashOut,
               efts.wSettleCashIn,
               efts.wSettleRedEnv,
               efts.wSettlePettyCash,
               efts.wSettleExpRebate,
               efts.wSettleAirTicketRebate,
               efts.wCapitalQuickRepayCommRebate,
               efts.wCustQuickRepayCommRebate,
               efts.wSettleQuickRepayCommRebate,
               efts.wCapitalFCashRollQuickRepayRebate,
               efts.wCustFCashRollQuickRepayRebate,
               efts.wSettleFCashRollQuickRepayRebate,
               efts.wRemark,
               efts.wCapitalTips,
               efts.wDateFxRate,
               efts.wDateFxRateDiv
        FROM RollsMary.dbo.eForeignTranSettle AS efts
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON efts.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranSettle OFF;
        SET @sTableName = 'eForeignTranDtlRoll';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranDtlRoll ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTranDtlRoll
        (
            wForeignTranDtlRID,
            wCapitalType,
            wCapital,
            wRolling,
            wCommRate,
            wUpdBy,
            wUpdDt
        )
        SELECT eftdr.wForeignTranDtlRID,
               eftdr.wCapitalType,
               eftdr.wCapital,
               eftdr.wRolling,
               eftdr.wCommRate,
               eftdr.wUpdBy,
               eftdr.wUpdDt
        FROM RollsMary.dbo.eForeignTranDtlRoll AS eftdr
            INNER JOIN RollsMary.dbo.eForeignTranDtl eftd
                ON eftd.RowID = eftdr.wForeignTranDtlRID
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranDtlRoll OFF;
        SET @sTableName = 'eForeignTranDtlPhoto';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranDtlPhoto ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTranDtlPhoto
        (
            wForeignTranDtlRID,
            wSeqNo,
            wPhoto,
            wStatus,
            wUpdBy,
            wUpdDt
        )
        SELECT eftdp.wForeignTranDtlRID,
               eftdp.wSeqNo,
               eftdp.wPhoto,
               eftdp.wStatus,
               eftdp.wUpdBy,
               eftdp.wUpdDt
        FROM RollsMary.dbo.eForeignTranDtlPhoto AS eftdp
            INNER JOIN RollsMary.dbo.eForeignTranDtl eftd
                ON eftd.RowID = eftdp.wForeignTranDtlRID
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranDtlPhoto OFF;
        SET @sTableName = 'eForeignTranDtlInOut';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranDtlInOut ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTranDtlInOut
        (
            wForeignTranDtlRID,
            wCurDateTime,
            wInOutType,
            wAmount,
            wCustFxRate,
            wCustFxRateDiv,
            wCustToCompFxRate,
            wCustToCompFxRateDiv,
            wRemark,
            wUpdBy,
            wUpdDt,
            wCustomerRID,
            wCustExtID,
            wCustExtName,
            wForeignTourNo,
            wCustName,
            wCustToForeignSiteFxRate,
            wCustToForeignSiteFxRateDiv,
            wExpType
        )
        SELECT eftdio.wForeignTranDtlRID,
               eftdio.wCurDateTime,
               eftdio.wInOutType,
               eftdio.wAmount,
               eftdio.wCustFxRate,
               eftdio.wCustFxRateDiv,
               eftdio.wCustToCompFxRate,
               eftdio.wCustToCompFxRateDiv,
               eftdio.wRemark,
               eftdio.wUpdBy,
               eftdio.wUpdDt,
               eftdio.wCustomerRID,
               eftdio.wCustExtID,
               eftdio.wCustExtName,
               eftdio.wForeignTourNo,
               eftdio.wCustName,
               eftdio.wCustToForeignSiteFxRate,
               eftdio.wCustToForeignSiteFxRateDiv,
               eftdio.wExpType
        FROM RollsMary.dbo.eForeignTranDtlInOut AS eftdio
            INNER JOIN RollsMary.dbo.eForeignTranDtl eftd
                ON eftd.RowID = eftdio.wForeignTranDtlRID
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTranDtlInOut OFF;
        SET @sTableName = 'eForeignTranDtl';

        INSERT INTO RollsMaryArch.dbo.eForeignTranDtl
        (
            RowID,
            wForeignTranRID,
            wSeqNo,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wGunterID,
            wPeriodCodeIn,
            wGameSite,
            wGameSiteTax,
            wAgentCodeIn,
            wRollTranNo,
            wCommType,
            wCommRate,
            wDrinkRate,
            wDiscountRebateRate,
            wTableName,
            wPlayType,
            wRemark,
            wStatusPlace,
            wStatusForeign,
            wStatusSMS,
            wCapitalType,
            wCapital,
            wCapitalTypeTemp,
            wCapitalTemp,
            wCapitalTempSMS,
            wCapitalCurrCode,
            wCapitalFxRate,
            wCapitalFxRateDiv,
            wDateFxRate,
            wDateFxRateDiv,
            wCustAmount,
            wCustCurrCode,
            wCustFxRate,
            wCustFxRateDiv,
            wSettleCurrCode,
            wAmount,
            wCapitalToCompFxRate,
            wCapitalToCompFxRateDiv,
            wCustToCompFxRate,
            wCustToCompFxRateDiv,
            wRolling,
            wWinLoss,
            wSendAgentSMS,
            wOpenBalance,
            wOpenBalanceRemark,
            wStartBy,
            wEndBy,
            wUpdBy,
            wUpdDt,
            wGunterLogin,
            wGunterPassword,
            wExternalAgentCodeName,
            wFollowStaff,
            wCapitalTempRemark,
            wMainDailySeqNo,
            wOnTableCapitalAmt,
            wExpense,
            wCashOut,
            wCreditDay,
            wAirTicketRebate,
            wOutDateTime,
            wAuthBy,
            wPoint,
            wFollowStaffTel,
            wCapitalThisGame,
            wCreditExpireDate,
            wQuickRepayDay,
            wQuickRepayExpireDate,
            wQuickRepayCommRebateRate,
            wForeignCashRollQuickRepayRebateRate,
            wGambleTableDownAmt,
            wGambleTableUpAmt,
            wCapitalTmpStr,
            wIsTourFinish
        )
        SELECT eftd.RowID,
               eftd.wForeignTranRID,
               eftd.wSeqNo,
               eftd.wCompNo,
               eftd.wCageCodeIn,
               eftd.wCurDateTime,
               eftd.wDate,
               eftd.wShift,
               eftd.wGunterID,
               eftd.wPeriodCodeIn,
               eftd.wGameSite,
               eftd.wGameSiteTax,
               eftd.wAgentCodeIn,
               eftd.wRollTranNo,
               eftd.wCommType,
               eftd.wCommRate,
               eftd.wDrinkRate,
               eftd.wDiscountRebateRate,
               eftd.wTableName,
               eftd.wPlayType,
               eftd.wRemark,
               eftd.wStatusPlace,
               eftd.wStatusForeign,
               eftd.wStatusSMS,
               eftd.wCapitalType,
               eftd.wCapital,
               eftd.wCapitalTypeTemp,
               eftd.wCapitalTemp,
               eftd.wCapitalTempSMS,
               eftd.wCapitalCurrCode,
               eftd.wCapitalFxRate,
               eftd.wCapitalFxRateDiv,
               eftd.wDateFxRate,
               eftd.wDateFxRateDiv,
               eftd.wCustAmount,
               eftd.wCustCurrCode,
               eftd.wCustFxRate,
               eftd.wCustFxRateDiv,
               eftd.wSettleCurrCode,
               eftd.wAmount,
               eftd.wCapitalToCompFxRate,
               eftd.wCapitalToCompFxRateDiv,
               eftd.wCustToCompFxRate,
               eftd.wCustToCompFxRateDiv,
               eftd.wRolling,
               eftd.wWinLoss,
               eftd.wSendAgentSMS,
               eftd.wOpenBalance,
               eftd.wOpenBalanceRemark,
               eftd.wStartBy,
               eftd.wEndBy,
               eftd.wUpdBy,
               eftd.wUpdDt,
               eftd.wGunterLogin,
               eftd.wGunterPassword,
               eftd.wExternalAgentCodeName,
               eftd.wFollowStaff,
               eftd.wCapitalTempRemark,
               eftd.wMainDailySeqNo,
               eftd.wOnTableCapitalAmt,
               eftd.wExpense,
               eftd.wCashOut,
               eftd.wCreditDay,
               eftd.wAirTicketRebate,
               eftd.wOutDateTime,
               eftd.wAuthBy,
               eftd.wPoint,
               eftd.wFollowStaffTel,
               eftd.wCapitalThisGame,
               eftd.wCreditExpireDate,
               eftd.wQuickRepayDay,
               eftd.wQuickRepayExpireDate,
               eftd.wQuickRepayCommRebateRate,
               eftd.wForeignCashRollQuickRepayRebateRate,
               eftd.wGambleTableDownAmt,
               eftd.wGambleTableUpAmt,
               eftd.wCapitalTmpStr,
               eftd.wIsTourFinish
        FROM RollsMary.dbo.eForeignTranDtl AS eftd
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTran';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTran ON;
        INSERT INTO RollsMaryArch.dbo.eForeignTran
        (
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wPeriodCodeIn,
            wForeignTourNo,
            wRefNo,
            wSPIOURefNo,
            wAgentCodeIn,
            wCustomerRID,
            wCustCName,
            wForeignType,
            wStatus,
            wStatusSMS,
            wCurrCode,
            wCapital,
            wRolling,
            wWinLoss,
            wStartDate,
            wEndDate,
            wLastSeqNo,
            wUpdBy,
            wUpdDt,
            wGameSiteCode,
            wCountryCode,
            wCustExtID,
            wCustExtName,
            wCompCommRate,
            wCompDrinkRate,
            wCompDiscountRebateRate
        )
        SELECT wCompNo,
               wCageCodeIn,
               wCurDateTime,
               wDate,
               wShift,
               wPeriodCodeIn,
               wForeignTourNo,
               wRefNo,
               wSPIOURefNo,
               wAgentCodeIn,
               wCustomerRID,
               wCustCName,
               wForeignType,
               wStatus,
               wStatusSMS,
               wCurrCode,
               wCapital,
               wRolling,
               wWinLoss,
               wStartDate,
               wEndDate,
               wLastSeqNo,
               wUpdBy,
               wUpdDt,
               wGameSiteCode,
               wCountryCode,
               wCustExtID,
               wCustExtName,
               wCompCommRate,
               wCompDrinkRate,
               wCompDiscountRebateRate
        FROM RollsMary.dbo.eForeignTran AS eft
        WHERE eft.wCurDateTime < @pCutOffDate;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eForeignTran OFF;
        SET @sTableName = 'eForeignTranAgent';

        DELETE FROM efta
        FROM RollsMary.dbo.eForeignTranAgent AS efta
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON efta.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTranSMS';

        DELETE FROM eftsms
        FROM RollsMary.dbo.eForeignTranSMS AS eftsms
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftsms.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTranSettle';

        DELETE FROM efts
        FROM RollsMary.dbo.eForeignTranSettle AS efts
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON efts.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTranDtlRoll';

        DELETE FROM eftdr
        FROM RollsMary.dbo.eForeignTranDtlRoll AS eftdr
            INNER JOIN RollsMary.dbo.eForeignTranDtl eftd
                ON eftd.RowID = eftdr.wForeignTranDtlRID
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTranDtlPhoto';

        DELETE FROM eftdp
        FROM RollsMary.dbo.eForeignTranDtlPhoto AS eftdp
            INNER JOIN RollsMary.dbo.eForeignTranDtl eftd
                ON eftd.RowID = eftdp.wForeignTranDtlRID
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTranDtlInOut';

        DELETE FROM eftdio
        FROM RollsMary.dbo.eForeignTranDtlInOut AS eftdio
            INNER JOIN RollsMary.dbo.eForeignTranDtl eftd
                ON eftd.RowID = eftdio.wForeignTranDtlRID
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTranDtl';

        DELETE FROM eftd
        FROM RollsMary.dbo.eForeignTranDtl AS eftd
            INNER JOIN RollsMary.dbo.eForeignTran eft
                ON eftd.wForeignTranRID = eft.RowID
        WHERE eft.wCurDateTime < @pCutOffDate;

        SET @sTableName = 'eForeignTran';

        DELETE FROM RollsMary.dbo.eForeignTran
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
