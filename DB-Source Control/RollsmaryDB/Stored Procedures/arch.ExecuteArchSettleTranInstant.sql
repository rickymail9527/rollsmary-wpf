SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSettleTranInstant]
    /*
		eSettleTranInstant
		eSettleTranInstantDtl
		eSettleTranInstantDtlSum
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

    PRINT 'eSettleTranInstant, eSettleTranInstantDtl, eSettleTranInstantDtlSum';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSettleTranInstantDtlSum';

        INSERT INTO RollsMaryArch.dbo.eSettleTranInstantDtlSum
        (
            RowID,
            wSettleTranNo,
            wAgentCodeIn,
            wTranType,
            wSettleCompNo,
            wRollType,
            wTableType,
            wPlayType,
            wChipCode,
            wCurrCode,
            wCardCode,
            wShowType,
            wRolling,
            wComm,
            wCommCutOff,
            wCommDiff,
            wExpDeduct,
            wBFExpDeduct,
            wReferRID,
            wType,
            wIsMthInterestRoll,
            wIsLocalCapital,
            wFxRate,
            wRefNoBPlay,
            wGuid,
            wItemCode,
            wRpt_Macau_Share_HKD,
            wRpt_Macau_Share_CNY,
            wRpt_Macau_NonShare_HKD,
            wRpt_Macau_NonShare_CNY,
            wRpt_Philip_HKD,
            wRpt_Philip_CNY,
            wRpt_Philip_PHP,
            wRpt_Aust_AUD,
            wRpt_Aust_HKD,
            wRpt_Aust_CNY,
            wRpt_Korea_KRW,
            wRpt_Korea_CNY,
            wPt_LocationGrp,
            wPt_CurrCode,
            wPt_ShareAmount,
            wPt_NonShareAmount,
            wPt_SettleLocationGrp,
            wPt_FxRateDaily,
            wPt_DeductRatio,
            wPt_SettleCurrCode,
            wPt_ShareSettleAmount,
            wPt_NonShareSettleAmount,
            wCC_ToAgentCodeIn,
            wCC_ToSettleCompNo,
            wCC_ToCurrCode,
            wCC_ToAmount,
            wCommOrg,
            wCommRate,
            wDrinkRate,
            wRpt_Viet_HKD,
            wRpt_Viet_CNY,
            wTelbSessionID,
            wFxRateChip,
            wSettleCageCodeIn,
            wCC_ToSettleCageCodeIn,
            wRpt_Philip_TWD,
            wDrink,
            wDrinkCutOff,
            wDrinkDiff,
            wRpt_Camb_HKD,
            wRpt_Camb_CNY,
            wRpt_Camb_USD
        )
        SELECT estids.RowID,
               estids.wSettleTranNo,
               estids.wAgentCodeIn,
               estids.wTranType,
               estids.wSettleCompNo,
               estids.wRollType,
               estids.wTableType,
               estids.wPlayType,
               estids.wChipCode,
               estids.wCurrCode,
               estids.wCardCode,
               estids.wShowType,
               estids.wRolling,
               estids.wComm,
               estids.wCommCutOff,
               estids.wCommDiff,
               estids.wExpDeduct,
               estids.wBFExpDeduct,
               estids.wReferRID,
               estids.wType,
               estids.wIsMthInterestRoll,
               estids.wIsLocalCapital,
               estids.wFxRate,
               estids.wRefNoBPlay,
               estids.wGuid,
               estids.wItemCode,
               estids.wRpt_Macau_Share_HKD,
               estids.wRpt_Macau_Share_CNY,
               estids.wRpt_Macau_NonShare_HKD,
               estids.wRpt_Macau_NonShare_CNY,
               estids.wRpt_Philip_HKD,
               estids.wRpt_Philip_CNY,
               estids.wRpt_Philip_PHP,
               estids.wRpt_Aust_AUD,
               estids.wRpt_Aust_HKD,
               estids.wRpt_Aust_CNY,
               estids.wRpt_Korea_KRW,
               estids.wRpt_Korea_CNY,
               estids.wPt_LocationGrp,
               estids.wPt_CurrCode,
               estids.wPt_ShareAmount,
               estids.wPt_NonShareAmount,
               estids.wPt_SettleLocationGrp,
               estids.wPt_FxRateDaily,
               estids.wPt_DeductRatio,
               estids.wPt_SettleCurrCode,
               estids.wPt_ShareSettleAmount,
               estids.wPt_NonShareSettleAmount,
               estids.wCC_ToAgentCodeIn,
               estids.wCC_ToSettleCompNo,
               estids.wCC_ToCurrCode,
               estids.wCC_ToAmount,
               estids.wCommOrg,
               estids.wCommRate,
               estids.wDrinkRate,
               estids.wRpt_Viet_HKD,
               estids.wRpt_Viet_CNY,
               estids.wTelbSessionID,
               estids.wFxRateChip,
               estids.wSettleCageCodeIn,
               estids.wCC_ToSettleCageCodeIn,
               estids.wRpt_Philip_TWD,
               estids.wDrink,
               estids.wDrinkCutOff,
               estids.wDrinkDiff,
               estids.wRpt_Camb_HKD,
               estids.wRpt_Camb_CNY,
               estids.wRpt_Camb_USD
        FROM RollsMary.dbo.eSettleTranInstantDtlSum AS estids
            INNER JOIN RollsMary.dbo.eSettleTranInstant AS est
                ON est.wSettleTranNo = estids.wSettleTranNo
            LEFT JOIN RollsMaryArch.dbo.eSettleTranInstantDtlSum yert
                ON estids.RowID = yert.RowID
        WHERE est.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;

        SET @sTableName = 'eSettleTranInstantDtl';


        INSERT INTO RollsMaryArch.dbo.eSettleTranInstantDtl
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wSettleTranNo,
            wYearMth,
            wDate,
            wCurDateTime,
            wShift,
            wSettleType,
            wSettleCompNo,
            wAgentCodeIn,
            wDnAgentCodeIn,
            wCurrCode,
            wC_Roll,
            wC_CommRate,
            wC_DrinkRate,
            wC_Comm,
            wC_Drink,
            wS_Roll,
            wS_CommRate,
            wS_DrinkRate,
            wS_Comm,
            wS_Drink,
            wI_Roll,
            wI_CommRate,
            wI_DrinkRate,
            wI_Comm,
            wI_Drink,
            wCI_CommRate,
            wCI_DrinkRate,
            wCI_Roll,
            wCI_Comm,
            wCI_Drink,
            wBFDrink,
            wBFDrinkDeduct,
            wBFExp,
            wBFExpDeduct,
            wPenalty,
            wPenaltyDeduct,
            wCurTotComm,
            wCurTotDrink,
            wCurTotExp,
            wDrinkToNextMonth,
            wDrinkToCash,
            wDrinkRemain,
            wExpRemain,
            wCommission,
            wCommissionCutoff,
            wTranType,
            wStatus,
            wUpdBy,
            wUpdDt,
            wCurTotExp_Card,
            wDrinkGrp,
            wSettleLevel,
            wSettleLineGrp,
            wBonusType,
            wCondition,
            wCurTotDrinkRemain,
            wRefRowID,
            wFxRate,
            wLocationGrp,
            wGlobalPointFxRateToLocal,
            wGlobalPoint_InHKD,
            wGlobalPoint_InForeignCurr,
            wTableType,
            wCurrCodeLocal,
            wFxRateCurrToLocal,
            wFxRateDivideCurrToLocal,
            wFxRateCurrToHKD,
            wFxRateDivideCurrToHKD,
            wCommissionHKD,
            wCommissionCutoffHKD,
            wCardCode,
            wC_Roll_A_Play,
            wC_Comm_A_Play,
            wC_Roll_B_Play,
            wC_Comm_B_Play,
            wC_Roll_BX_Play,
            wC_Comm_BX_Play,
            wC_Roll_B_BX_Play,
            wC_Comm_B_BX_Play,
            wPlayType,
            wIsMthInterestRoll,
            wIsLocalCapital,
            wRefNoBPlay,
            wMI_Roll,
            wMI_DrinkRate,
            wMI_Drink,
            wMI_CommRate,
            wMI_Comm,
            wMI_Roll_A_Play,
            wMI_Comm_A_Play,
            wMI_Roll_B_Play,
            wMI_Comm_B_Play,
            wMI_Roll_BX_Play,
            wMI_Comm_BX_Play,
            wMI_Roll_B_BX_Play,
            wMI_Comm_B_BX_Play,
            wTelbSessionID,
            wFxRateChip
        )
        SELECT estid.RowID,
               estid.wCompNo,
               estid.wCageCodeIn,
               estid.wSettleTranNo,
               estid.wYearMth,
               estid.wDate,
               estid.wCurDateTime,
               estid.wShift,
               estid.wSettleType,
               estid.wSettleCompNo,
               estid.wAgentCodeIn,
               estid.wDnAgentCodeIn,
               estid.wCurrCode,
               estid.wC_Roll,
               estid.wC_CommRate,
               estid.wC_DrinkRate,
               estid.wC_Comm,
               estid.wC_Drink,
               estid.wS_Roll,
               estid.wS_CommRate,
               estid.wS_DrinkRate,
               estid.wS_Comm,
               estid.wS_Drink,
               estid.wI_Roll,
               estid.wI_CommRate,
               estid.wI_DrinkRate,
               estid.wI_Comm,
               estid.wI_Drink,
               estid.wCI_CommRate,
               estid.wCI_DrinkRate,
               estid.wCI_Roll,
               estid.wCI_Comm,
               estid.wCI_Drink,
               estid.wBFDrink,
               estid.wBFDrinkDeduct,
               estid.wBFExp,
               estid.wBFExpDeduct,
               estid.wPenalty,
               estid.wPenaltyDeduct,
               estid.wCurTotComm,
               estid.wCurTotDrink,
               estid.wCurTotExp,
               estid.wDrinkToNextMonth,
               estid.wDrinkToCash,
               estid.wDrinkRemain,
               estid.wExpRemain,
               estid.wCommission,
               estid.wCommissionCutoff,
               estid.wTranType,
               estid.wStatus,
               estid.wUpdBy,
               estid.wUpdDt,
               estid.wCurTotExp_Card,
               estid.wDrinkGrp,
               estid.wSettleLevel,
               estid.wSettleLineGrp,
               estid.wBonusType,
               estid.wCondition,
               estid.wCurTotDrinkRemain,
               estid.wRefRowID,
               estid.wFxRate,
               estid.wLocationGrp,
               estid.wGlobalPointFxRateToLocal,
               estid.wGlobalPoint_InHKD,
               estid.wGlobalPoint_InForeignCurr,
               estid.wTableType,
               estid.wCurrCodeLocal,
               estid.wFxRateCurrToLocal,
               estid.wFxRateDivideCurrToLocal,
               estid.wFxRateCurrToHKD,
               estid.wFxRateDivideCurrToHKD,
               estid.wCommissionHKD,
               estid.wCommissionCutoffHKD,
               estid.wCardCode,
               estid.wC_Roll_A_Play,
               estid.wC_Comm_A_Play,
               estid.wC_Roll_B_Play,
               estid.wC_Comm_B_Play,
               estid.wC_Roll_BX_Play,
               estid.wC_Comm_BX_Play,
               estid.wC_Roll_B_BX_Play,
               estid.wC_Comm_B_BX_Play,
               estid.wPlayType,
               estid.wIsMthInterestRoll,
               estid.wIsLocalCapital,
               estid.wRefNoBPlay,
               estid.wMI_Roll,
               estid.wMI_DrinkRate,
               estid.wMI_Drink,
               estid.wMI_CommRate,
               estid.wMI_Comm,
               estid.wMI_Roll_A_Play,
               estid.wMI_Comm_A_Play,
               estid.wMI_Roll_B_Play,
               estid.wMI_Comm_B_Play,
               estid.wMI_Roll_BX_Play,
               estid.wMI_Comm_BX_Play,
               estid.wMI_Roll_B_BX_Play,
               estid.wMI_Comm_B_BX_Play,
               estid.wTelbSessionID,
               estid.wFxRateChip
        FROM RollsMary.dbo.eSettleTranInstantDtl AS estid
            INNER JOIN RollsMary.dbo.eSettleTranInstant AS est
                ON est.wSettleTranNo = estid.wSettleTranNo
            LEFT JOIN RollsMaryArch.dbo.eSettleTranInstantDtl yert
                ON estid.RowID = yert.RowID
        WHERE est.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;

        SET @sTableName = 'eSettleTranInstant';


        INSERT INTO RollsMaryArch.dbo.eSettleTranInstant
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wSettleTranNo,
            wYearMth,
            wDate,
            wCurDateTime,
            wShift,
            wSettleType,
            wAgentCodeIn,
            wCurrCode,
            wC_Roll,
            wC_Comm,
            wC_Drink,
            wS_Roll,
            wS_Comm,
            wS_Drink,
            wI_Roll,
            wI_Comm,
            wI_Drink,
            wCI_Roll,
            wCI_Comm,
            wCI_Drink,
            wBFDrink,
            wBFDrinkDeduct,
            wBFExp,
            wBFExpDeduct,
            wPenalty,
            wPenaltyDeduct,
            wCurTotComm,
            wCurTotDrink,
            wCurTotExp,
            wCurTotExp_Card,
            wDrinkToNextMonth,
            wDrinkToCash,
            wDrinkRemain,
            wExpRemain,
            wCommission,
            wCommissionCutoff,
            wSettleCurrCode,
            wSettleFxRate,
            wSettleCommissionCutoff,
            wStatus,
            wPaidCompNo,
            wPaidDate,
            wPaidShift,
            wPaidBy,
            wPaidDt,
            wUpdBy,
            wUpdDt,
            wSettleLineGrp,
            wCurTotDrinkRemain,
            wToAgentCodeIn,
            wRemark,
            wRefSettleTranNo,
            wToExpCardCodeIn,
            wType,
            wVoidCompNo,
            wVoidDate,
            wVoidDateTime,
            wVoidUpdBy,
            wVoidUpdDt,
            wVoidShift,
            wReferRID,
            wDeductExpOpt,
            wToExpCard1CodeIn,
            wToExpCard2CodeIn,
            wToBFExpCardCodeIn,
            wToDiffCardCodeIn,
            wRefChipMoveTranNo,
            wFxRate,
            wPaidAtMacau,
            wLocationGrp,
            wGlobalPointFxRateToLocal,
            wGlobalPoint_InHKD,
            wGlobalPoint_InForeignCurr,
            wCommissionHKD,
            wCommissionCutoffHKD,
            wCustomerRid,
            wRemarkCancel,
            wEliteMember,
            wToBPlayAgentCodeIn,
            wBPlayChipTranRid,
            wBPlaySettleRidLst,
            wC_Roll_A_Play,
            wC_Comm_A_Play,
            wC_Roll_B_Play,
            wC_Comm_B_Play,
            wC_Roll_BX_Play,
            wC_Comm_BX_Play,
            wC_Roll_B_BX_Play,
            wC_Comm_B_BX_Play,
            wMI_Roll,
            wMI_Drink,
            wMI_Comm,
            wMI_Roll_A_Play,
            wMI_Comm_A_Play,
            wMI_Roll_B_Play,
            wMI_Comm_B_Play,
            wMI_Roll_BX_Play,
            wMI_Comm_BX_Play,
            wMI_Roll_B_BX_Play,
            wMI_Comm_B_BX_Play,
            wAuthBy,
            wVoidAuthBy,
            wUpLvlAgentCodeIn,
            wToEasyBetAgentCodeIn
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wSettleTranNo,
               ert.wYearMth,
               ert.wDate,
               ert.wCurDateTime,
               ert.wShift,
               ert.wSettleType,
               ert.wAgentCodeIn,
               ert.wCurrCode,
               ert.wC_Roll,
               ert.wC_Comm,
               ert.wC_Drink,
               ert.wS_Roll,
               ert.wS_Comm,
               ert.wS_Drink,
               ert.wI_Roll,
               ert.wI_Comm,
               ert.wI_Drink,
               ert.wCI_Roll,
               ert.wCI_Comm,
               ert.wCI_Drink,
               ert.wBFDrink,
               ert.wBFDrinkDeduct,
               ert.wBFExp,
               ert.wBFExpDeduct,
               ert.wPenalty,
               ert.wPenaltyDeduct,
               ert.wCurTotComm,
               ert.wCurTotDrink,
               ert.wCurTotExp,
               ert.wCurTotExp_Card,
               ert.wDrinkToNextMonth,
               ert.wDrinkToCash,
               ert.wDrinkRemain,
               ert.wExpRemain,
               ert.wCommission,
               ert.wCommissionCutoff,
               ert.wSettleCurrCode,
               ert.wSettleFxRate,
               ert.wSettleCommissionCutoff,
               ert.wStatus,
               ert.wPaidCompNo,
               ert.wPaidDate,
               ert.wPaidShift,
               ert.wPaidBy,
               ert.wPaidDt,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wSettleLineGrp,
               ert.wCurTotDrinkRemain,
               ert.wToAgentCodeIn,
               ert.wRemark,
               ert.wRefSettleTranNo,
               ert.wToExpCardCodeIn,
               ert.wType,
               ert.wVoidCompNo,
               ert.wVoidDate,
               ert.wVoidDateTime,
               ert.wVoidUpdBy,
               ert.wVoidUpdDt,
               ert.wVoidShift,
               ert.wReferRID,
               ert.wDeductExpOpt,
               ert.wToExpCard1CodeIn,
               ert.wToExpCard2CodeIn,
               ert.wToBFExpCardCodeIn,
               ert.wToDiffCardCodeIn,
               ert.wRefChipMoveTranNo,
               ert.wFxRate,
               ert.wPaidAtMacau,
               ert.wLocationGrp,
               ert.wGlobalPointFxRateToLocal,
               ert.wGlobalPoint_InHKD,
               ert.wGlobalPoint_InForeignCurr,
               ert.wCommissionHKD,
               ert.wCommissionCutoffHKD,
               ert.wCustomerRid,
               ert.wRemarkCancel,
               ert.wEliteMember,
               ert.wToBPlayAgentCodeIn,
               ert.wBPlayChipTranRid,
               ert.wBPlaySettleRidLst,
               ert.wC_Roll_A_Play,
               ert.wC_Comm_A_Play,
               ert.wC_Roll_B_Play,
               ert.wC_Comm_B_Play,
               ert.wC_Roll_BX_Play,
               ert.wC_Comm_BX_Play,
               ert.wC_Roll_B_BX_Play,
               ert.wC_Comm_B_BX_Play,
               ert.wMI_Roll,
               ert.wMI_Drink,
               ert.wMI_Comm,
               ert.wMI_Roll_A_Play,
               ert.wMI_Comm_A_Play,
               ert.wMI_Roll_B_Play,
               ert.wMI_Comm_B_Play,
               ert.wMI_Roll_BX_Play,
               ert.wMI_Comm_BX_Play,
               ert.wMI_Roll_B_BX_Play,
               ert.wMI_Comm_B_BX_Play,
               ert.wAuthBy,
               ert.wVoidAuthBy,
               ert.wUpLvlAgentCodeIn,
               ert.wToEasyBetAgentCodeIn
        FROM RollsMary.dbo.eSettleTranInstant ert
            LEFT JOIN RollsMaryArch.dbo.eSettleTranInstant yert
                ON ert.RowID = yert.RowID
        WHERE ert.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSettleTranInstantDtlSum';

        DELETE FROM estids
        FROM RollsMary.dbo.eSettleTranInstantDtlSum AS estids
            INNER JOIN RollsMary.dbo.eSettleTranInstant AS est
                ON est.wSettleTranNo = estids.wSettleTranNo
        WHERE est.wYearMth < @pCutOffDate;

        SET @sTableName = 'eSettleTranInstantDtl';

        DELETE FROM estid
        FROM RollsMary.dbo.eSettleTranInstantDtl AS estid
            INNER JOIN RollsMary.dbo.eSettleTranInstant AS est
                ON est.wSettleTranNo = estid.wSettleTranNo
        WHERE est.wYearMth < @pCutOffDate;

        SET @sTableName = 'eSettleTranInstant';

        DELETE FROM RollsMary.dbo.eSettleTranInstant
        WHERE wYearMth < @pCutOffDate;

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
