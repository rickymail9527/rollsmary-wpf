SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSettleTran_TryRun]
    /*
		eSettleTran_TryRun
		eSettleTranDtl_TryRun
		eSettleTranDtlSum_TryRun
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

    PRINT 'eSettleTran_TryRun, eSettleTranDtl_TryRun, eSettleTranDtlSum_TryRun';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSettleTranDtlSum_TryRun';


        INSERT INTO RollsMaryArch.dbo.eSettleTranDtlSum_TryRun
        (
            RowID,
            wSettleTranNo,
            wAgentCodeIn,
            wTranType,
            wSettleCompNo,
            wRollType,
            wPlayType,
            wChipCode,
            wCurrCode,
            wShowType,
            wRolling,
            wComm,
            wPoint,
            wSettleCurrCode,
            wFxRate,
            wCustType,
            wRemark,
            wCurDateTime,
            wGuid,
            wRelateSettleTranNo,
            wFxRateType,
            wExpense,
            wDrinkGrp,
            wProcessType,
            wRelateKey,
            wSettleCageCodeIn
        )
        SELECT estds_tr.RowID,
               estds_tr.wSettleTranNo,
               estds_tr.wAgentCodeIn,
               estds_tr.wTranType,
               estds_tr.wSettleCompNo,
               estds_tr.wRollType,
               estds_tr.wPlayType,
               estds_tr.wChipCode,
               estds_tr.wCurrCode,
               estds_tr.wShowType,
               estds_tr.wRolling,
               estds_tr.wComm,
               estds_tr.wPoint,
               estds_tr.wSettleCurrCode,
               estds_tr.wFxRate,
               estds_tr.wCustType,
               estds_tr.wRemark,
               estds_tr.wCurDateTime,
               estds_tr.wGuid,
               estds_tr.wRelateSettleTranNo,
               estds_tr.wFxRateType,
               estds_tr.wExpense,
               estds_tr.wDrinkGrp,
               estds_tr.wProcessType,
               estds_tr.wRelateKey,
               estds_tr.wSettleCageCodeIn
        FROM RollsMary.dbo.eSettleTranDtlSum_TryRun AS estds_tr
            INNER JOIN RollsMary.dbo.eSettleTran_TryRun AS est_tr
                ON estds_tr.wAgentCodeIn = est_tr.wAgentCodeIn
            LEFT JOIN RollsMaryArch.dbo.eSettleTranDtlSum_TryRun yert
                ON estds_tr.RowID = yert.RowID
        WHERE est_tr.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;

        SET @sTableName = 'eSettleTranDtl_TryRun';


        INSERT INTO RollsMaryArch.dbo.eSettleTranDtl_TryRun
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
            wCurrCodeLocal,
            wFxRateCurrToLocal,
            wFxRateDivideCurrToLocal,
            wC_RollOrg,
            wC_Roll,
            wC_CommRate,
            wC_DrinkRate,
            wC_CommOrg,
            wC_DrinkOrg,
            wC_Comm,
            wC_Drink,
            wS_RollOrg,
            wS_Roll,
            wS_CommRate,
            wS_DrinkRate,
            wS_CommOrg,
            wS_DrinkOrg,
            wS_Comm,
            wS_Drink,
            wI_RollOrg,
            wI_Roll,
            wI_CommRate,
            wI_DrinkRate,
            wI_CommOrg,
            wI_DrinkOrg,
            wI_Comm,
            wI_Drink,
            wCI_RollOrg,
            wCI_Roll,
            wCI_CommRate,
            wCI_DrinkRate,
            wCI_CommOrg,
            wCI_DrinkOrg,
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
            wDrinkToCashRate,
            wLocationGrp,
            wTableType,
            wCurTotExp_Org,
            wCurTotExp_CardOrg,
            wCurTotExpFxRate,
            wGlobalPoint_InHKD,
            wGlobalPointUse_InHKD,
            wGlobalPointUse_InForeignCurr,
            wGlobalPointFxRateToLocal,
            wFxRateCurrToHKD,
            wFxRateDivideCurrToHKD,
            wCommissionCutoffHKD,
            wExpRemainFinal_Normal,
            wExpRemainFinal_Card,
            wDrinkShareExpirePeriod,
            wDrinkNonShareExpirePeriod,
            wPlayType,
            wChipCode,
            wShowType,
            wCustType,
            wBFExpRemain,
            wBFExpRemainFinal_Normal,
            wBFExpRemainFinal_Card,
            wMI_RollOrg,
            wMI_Roll,
            wMI_CommRate,
            wMI_DrinkRate,
            wMI_CommOrg,
            wMI_DrinkOrg,
            wMI_Comm,
            wMI_Drink,
            wIsLocalCapital,
            wSettleCageCodeIn,
            wIsTelbRolling,
            wIsSCGunner,
            wPointSettleType,
            wIsRewards,
            wCommSettleCurrCode,
            wC_CommSettle,
            wS_CommSettle,
            wI_CommSettle,
            wCI_CommSettle,
            wMI_CommSettle
        )
        SELECT estdsd_tr.RowID,
               estdsd_tr.wCompNo,
               estdsd_tr.wCageCodeIn,
               estdsd_tr.wSettleTranNo,
               estdsd_tr.wYearMth,
               estdsd_tr.wDate,
               estdsd_tr.wCurDateTime,
               estdsd_tr.wShift,
               estdsd_tr.wSettleType,
               estdsd_tr.wSettleCompNo,
               estdsd_tr.wAgentCodeIn,
               estdsd_tr.wDnAgentCodeIn,
               estdsd_tr.wCurrCode,
               estdsd_tr.wCurrCodeLocal,
               estdsd_tr.wFxRateCurrToLocal,
               estdsd_tr.wFxRateDivideCurrToLocal,
               estdsd_tr.wC_RollOrg,
               estdsd_tr.wC_Roll,
               estdsd_tr.wC_CommRate,
               estdsd_tr.wC_DrinkRate,
               estdsd_tr.wC_CommOrg,
               estdsd_tr.wC_DrinkOrg,
               estdsd_tr.wC_Comm,
               estdsd_tr.wC_Drink,
               estdsd_tr.wS_RollOrg,
               estdsd_tr.wS_Roll,
               estdsd_tr.wS_CommRate,
               estdsd_tr.wS_DrinkRate,
               estdsd_tr.wS_CommOrg,
               estdsd_tr.wS_DrinkOrg,
               estdsd_tr.wS_Comm,
               estdsd_tr.wS_Drink,
               estdsd_tr.wI_RollOrg,
               estdsd_tr.wI_Roll,
               estdsd_tr.wI_CommRate,
               estdsd_tr.wI_DrinkRate,
               estdsd_tr.wI_CommOrg,
               estdsd_tr.wI_DrinkOrg,
               estdsd_tr.wI_Comm,
               estdsd_tr.wI_Drink,
               estdsd_tr.wCI_RollOrg,
               estdsd_tr.wCI_Roll,
               estdsd_tr.wCI_CommRate,
               estdsd_tr.wCI_DrinkRate,
               estdsd_tr.wCI_CommOrg,
               estdsd_tr.wCI_DrinkOrg,
               estdsd_tr.wCI_Comm,
               estdsd_tr.wCI_Drink,
               estdsd_tr.wBFDrink,
               estdsd_tr.wBFDrinkDeduct,
               estdsd_tr.wBFExp,
               estdsd_tr.wBFExpDeduct,
               estdsd_tr.wPenalty,
               estdsd_tr.wPenaltyDeduct,
               estdsd_tr.wCurTotComm,
               estdsd_tr.wCurTotDrink,
               estdsd_tr.wCurTotExp,
               estdsd_tr.wDrinkToNextMonth,
               estdsd_tr.wDrinkToCash,
               estdsd_tr.wDrinkRemain,
               estdsd_tr.wExpRemain,
               estdsd_tr.wCommission,
               estdsd_tr.wCommissionCutoff,
               estdsd_tr.wTranType,
               estdsd_tr.wStatus,
               estdsd_tr.wUpdBy,
               estdsd_tr.wUpdDt,
               estdsd_tr.wCurTotExp_Card,
               estdsd_tr.wDrinkGrp,
               estdsd_tr.wSettleLevel,
               estdsd_tr.wSettleLineGrp,
               estdsd_tr.wBonusType,
               estdsd_tr.wCondition,
               estdsd_tr.wCurTotDrinkRemain,
               estdsd_tr.wDrinkToCashRate,
               estdsd_tr.wLocationGrp,
               estdsd_tr.wTableType,
               estdsd_tr.wCurTotExp_Org,
               estdsd_tr.wCurTotExp_CardOrg,
               estdsd_tr.wCurTotExpFxRate,
               estdsd_tr.wGlobalPoint_InHKD,
               estdsd_tr.wGlobalPointUse_InHKD,
               estdsd_tr.wGlobalPointUse_InForeignCurr,
               estdsd_tr.wGlobalPointFxRateToLocal,
               estdsd_tr.wFxRateCurrToHKD,
               estdsd_tr.wFxRateDivideCurrToHKD,
               estdsd_tr.wCommissionCutoffHKD,
               estdsd_tr.wExpRemainFinal_Normal,
               estdsd_tr.wExpRemainFinal_Card,
               estdsd_tr.wDrinkShareExpirePeriod,
               estdsd_tr.wDrinkNonShareExpirePeriod,
               estdsd_tr.wPlayType,
               estdsd_tr.wChipCode,
               estdsd_tr.wShowType,
               estdsd_tr.wCustType,
               estdsd_tr.wBFExpRemain,
               estdsd_tr.wBFExpRemainFinal_Normal,
               estdsd_tr.wBFExpRemainFinal_Card,
               estdsd_tr.wMI_RollOrg,
               estdsd_tr.wMI_Roll,
               estdsd_tr.wMI_CommRate,
               estdsd_tr.wMI_DrinkRate,
               estdsd_tr.wMI_CommOrg,
               estdsd_tr.wMI_DrinkOrg,
               estdsd_tr.wMI_Comm,
               estdsd_tr.wMI_Drink,
               estdsd_tr.wIsLocalCapital,
               estdsd_tr.wSettleCageCodeIn,
               estdsd_tr.wIsTelbRolling,
               estdsd_tr.wIsSCGunner,
               estdsd_tr.wPointSettleType,
               estdsd_tr.wIsRewards,
               estdsd_tr.wCommSettleCurrCode,
               estdsd_tr.wC_CommSettle,
               estdsd_tr.wS_CommSettle,
               estdsd_tr.wI_CommSettle,
               estdsd_tr.wCI_CommSettle,
               estdsd_tr.wMI_CommSettle
        FROM RollsMary.dbo.eSettleTranDtl_TryRun AS estdsd_tr
            INNER JOIN RollsMary.dbo.eSettleTran_TryRun AS est_tr
                ON estdsd_tr.wAgentCodeIn = est_tr.wAgentCodeIn
            LEFT JOIN RollsMaryArch.dbo.eSettleTranDtl_TryRun yert
                ON estdsd_tr.RowID = yert.RowID
        WHERE est_tr.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSettleTran_TryRun';


        INSERT INTO RollsMaryArch.dbo.eSettleTran_TryRun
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
            wRecBy,
            wRemark,
            wRemarkCancel,
            wDrinkToCashRate,
            wLocationGrp,
            wCurTotExp_Org,
            wCurTotExp_CardOrg,
            wCurTotExpFxRate,
            wGlobalPoint_InHKD,
            wGlobalPointUse_InHKD,
            wGlobalPointUse_InForeignCurr,
            wGlobalPointFxRateToLocal,
            wCommissionCutoffHKD,
            wCentralUpdBy,
            wAuthBy,
            wIVRAuthBy,
            wIVRAuthDt,
            wExpRemainFinal_Normal,
            wExpRemainFinal_Card,
            wCustomerRid,
            wDrinkShareExpirePeriod,
            wDrinkNonShareExpirePeriod,
            wGuid,
            wGuidSettle,
            wGuidSettleVoid,
            wBFExpRemain,
            wBFExpRemainFinal_Normal,
            wBFExpRemainFinal_Card,
            wNeedGen,
            wMI_Roll,
            wMI_Comm,
            wMI_Drink,
            wRewardsC_Comm,
            wRewardsS_Comm,
            wRewardsI_Comm,
            wRewardsCI_Comm,
            wRewardsMI_Comm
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
               ert.wRecBy,
               ert.wRemark,
               ert.wRemarkCancel,
               ert.wDrinkToCashRate,
               ert.wLocationGrp,
               ert.wCurTotExp_Org,
               ert.wCurTotExp_CardOrg,
               ert.wCurTotExpFxRate,
               ert.wGlobalPoint_InHKD,
               ert.wGlobalPointUse_InHKD,
               ert.wGlobalPointUse_InForeignCurr,
               ert.wGlobalPointFxRateToLocal,
               ert.wCommissionCutoffHKD,
               ert.wCentralUpdBy,
               ert.wAuthBy,
               ert.wIVRAuthBy,
               ert.wIVRAuthDt,
               ert.wExpRemainFinal_Normal,
               ert.wExpRemainFinal_Card,
               ert.wCustomerRid,
               ert.wDrinkShareExpirePeriod,
               ert.wDrinkNonShareExpirePeriod,
               ert.wGuid,
               ert.wGuidSettle,
               ert.wGuidSettleVoid,
               ert.wBFExpRemain,
               ert.wBFExpRemainFinal_Normal,
               ert.wBFExpRemainFinal_Card,
               ert.wNeedGen,
               ert.wMI_Roll,
               ert.wMI_Comm,
               ert.wMI_Drink,
               ert.wRewardsC_Comm,
               ert.wRewardsS_Comm,
               ert.wRewardsI_Comm,
               ert.wRewardsCI_Comm,
               ert.wRewardsMI_Comm
        FROM RollsMary.dbo.eSettleTran_TryRun ert
            LEFT JOIN RollsMaryArch.dbo.eSettleTran_TryRun yert
                ON ert.RowID = yert.RowID
        WHERE ert.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSettleTranDtlSum_TryRun';

        DELETE FROM estds_tr
        FROM RollsMary.dbo.eSettleTranDtlSum_TryRun AS estds_tr
            INNER JOIN RollsMary.dbo.eSettleTran_TryRun AS est_tr
                ON estds_tr.wAgentCodeIn = est_tr.wAgentCodeIn
        WHERE est_tr.wYearMth < @pCutOffDate;

        SET @sTableName = 'eSettleTranDtl_TryRun';

        DELETE FROM estdsd_tr
        FROM RollsMary.dbo.eSettleTranDtl_TryRun AS estdsd_tr
            INNER JOIN RollsMary.dbo.eSettleTran_TryRun AS est_tr
                ON estdsd_tr.wAgentCodeIn = est_tr.wAgentCodeIn
        WHERE est_tr.wYearMth < @pCutOffDate;

        SET @sTableName = 'eSettleTranDtlSum_TryRun';
        DELETE FROM RollsMary.dbo.eSettleTran_TryRun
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
