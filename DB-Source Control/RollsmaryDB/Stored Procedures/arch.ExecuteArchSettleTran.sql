SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSettleTran]
    /*
		eSettleTran
		eSettleTranDtl
		eSettleTranDtlSum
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

    PRINT 'eSettleTran, eSettleTranDtl, eSettleTranDtlSum';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSettleTranDtlSum';


        INSERT INTO RollsMaryArch.dbo.eSettleTranDtlSum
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
            wRelatekey,
            wSettleCageCodeIn
        )
        SELECT estds.RowID,
               estds.wSettleTranNo,
               estds.wAgentCodeIn,
               estds.wTranType,
               estds.wSettleCompNo,
               estds.wRollType,
               estds.wPlayType,
               estds.wChipCode,
               estds.wCurrCode,
               estds.wShowType,
               estds.wRolling,
               estds.wComm,
               estds.wPoint,
               estds.wSettleCurrCode,
               estds.wFxRate,
               estds.wCustType,
               estds.wRemark,
               estds.wCurDateTime,
               estds.wGuid,
               estds.wRelateSettleTranNo,
               estds.wFxRateType,
               estds.wExpense,
               estds.wDrinkGrp,
               estds.wProcessType,
               estds.wRelatekey,
               estds.wSettleCageCodeIn
        FROM RollsMary.dbo.eSettleTranDtlSum AS estds
            INNER JOIN RollsMary.dbo.eSettleTran AS est
                ON est.wGuid = estds.wGuid
                   AND est.wAgentCodeIn = estds.wAgentCodeIn
                   AND est.wSettleTranNo = estds.wSettleTranNo
            LEFT JOIN RollsMaryArch.dbo.eSettleTranDtlSum yert
                ON estds.RowID = yert.RowID
        WHERE est.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSettleTranDtl';


        INSERT INTO RollsMaryArch.dbo.eSettleTranDtl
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
        SELECT estd.RowID,
               estd.wCompNo,
               estd.wCageCodeIn,
               estd.wSettleTranNo,
               estd.wYearMth,
               estd.wDate,
               estd.wCurDateTime,
               estd.wShift,
               estd.wSettleType,
               estd.wSettleCompNo,
               estd.wAgentCodeIn,
               estd.wDnAgentCodeIn,
               estd.wCurrCode,
               estd.wCurrCodeLocal,
               estd.wFxRateCurrToLocal,
               estd.wFxRateDivideCurrToLocal,
               estd.wC_RollOrg,
               estd.wC_Roll,
               estd.wC_CommRate,
               estd.wC_DrinkRate,
               estd.wC_CommOrg,
               estd.wC_DrinkOrg,
               estd.wC_Comm,
               estd.wC_Drink,
               estd.wS_RollOrg,
               estd.wS_Roll,
               estd.wS_CommRate,
               estd.wS_DrinkRate,
               estd.wS_CommOrg,
               estd.wS_DrinkOrg,
               estd.wS_Comm,
               estd.wS_Drink,
               estd.wI_RollOrg,
               estd.wI_Roll,
               estd.wI_CommRate,
               estd.wI_DrinkRate,
               estd.wI_CommOrg,
               estd.wI_DrinkOrg,
               estd.wI_Comm,
               estd.wI_Drink,
               estd.wCI_RollOrg,
               estd.wCI_Roll,
               estd.wCI_CommRate,
               estd.wCI_DrinkRate,
               estd.wCI_CommOrg,
               estd.wCI_DrinkOrg,
               estd.wCI_Comm,
               estd.wCI_Drink,
               estd.wBFDrink,
               estd.wBFDrinkDeduct,
               estd.wBFExp,
               estd.wBFExpDeduct,
               estd.wPenalty,
               estd.wPenaltyDeduct,
               estd.wCurTotComm,
               estd.wCurTotDrink,
               estd.wCurTotExp,
               estd.wDrinkToNextMonth,
               estd.wDrinkToCash,
               estd.wDrinkRemain,
               estd.wExpRemain,
               estd.wCommission,
               estd.wCommissionCutoff,
               estd.wTranType,
               estd.wStatus,
               estd.wUpdBy,
               estd.wUpdDt,
               estd.wCurTotExp_Card,
               estd.wDrinkGrp,
               estd.wSettleLevel,
               estd.wSettleLineGrp,
               estd.wBonusType,
               estd.wCondition,
               estd.wCurTotDrinkRemain,
               estd.wDrinkToCashRate,
               estd.wLocationGrp,
               estd.wTableType,
               estd.wCurTotExp_Org,
               estd.wCurTotExp_CardOrg,
               estd.wCurTotExpFxRate,
               estd.wGlobalPoint_InHKD,
               estd.wGlobalPointUse_InHKD,
               estd.wGlobalPointUse_InForeignCurr,
               estd.wGlobalPointFxRateToLocal,
               estd.wFxRateCurrToHKD,
               estd.wFxRateDivideCurrToHKD,
               estd.wCommissionCutoffHKD,
               estd.wExpRemainFinal_Normal,
               estd.wExpRemainFinal_Card,
               estd.wPlayType,
               estd.wChipCode,
               estd.wShowType,
               estd.wCustType,
               estd.wBFExpRemain,
               estd.wBFExpRemainFinal_Normal,
               estd.wBFExpRemainFinal_Card,
               estd.wMI_RollOrg,
               estd.wMI_Roll,
               estd.wMI_CommRate,
               estd.wMI_DrinkRate,
               estd.wMI_CommOrg,
               estd.wMI_DrinkOrg,
               estd.wMI_Comm,
               estd.wMI_Drink,
               estd.wIsLocalCapital,
               estd.wSettleCageCodeIn,
               estd.wIsTelbRolling,
               estd.wIsSCGunner,
               estd.wPointSettleType,
               estd.wIsRewards,
               estd.wCommSettleCurrCode,
               estd.wC_CommSettle,
               estd.wS_CommSettle,
               estd.wI_CommSettle,
               estd.wCI_CommSettle,
               estd.wMI_CommSettle
        FROM RollsMary.dbo.eSettleTranDtl AS estd
            INNER JOIN RollsMary.dbo.eSettleTran AS est
                ON estd.wAgentCodeIn = est.wAgentCodeIn
                   AND estd.wSettleTranNo = est.wSettleTranNo
            LEFT JOIN RollsMaryArch.dbo.eSettleTranDtl yert
                ON est.RowID = yert.RowID
        WHERE est.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSettleTran';
        INSERT INTO RollsMaryArch.dbo.eSettleTran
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
            wGuid,
            wGuidSettle,
            wGuidSettleVoid,
            wBFExpRemain,
            wBFExpRemainFinal_Normal,
            wBFExpRemainFinal_Card,
            wMI_Roll,
            wMI_Comm,
            wMI_Drink,
            wPaidCageCodeIn,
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
               ert.wGuid,
               ert.wGuidSettle,
               ert.wGuidSettleVoid,
               ert.wBFExpRemain,
               ert.wBFExpRemainFinal_Normal,
               ert.wBFExpRemainFinal_Card,
               ert.wMI_Roll,
               ert.wMI_Comm,
               ert.wMI_Drink,
               ert.wPaidCageCodeIn,
               ert.wRewardsC_Comm,
               ert.wRewardsS_Comm,
               ert.wRewardsI_Comm,
               ert.wRewardsCI_Comm,
               ert.wRewardsMI_Comm
        FROM RollsMary.dbo.eSettleTran ert
            LEFT JOIN RollsMaryArch.dbo.eSettleTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSettleTranDtlSum';

        DELETE FROM estds
        FROM RollsMary.dbo.eSettleTranDtlSum AS estds
            INNER JOIN RollsMary.dbo.eSettleTran AS est
                ON est.wGuid = estds.wGuid
                   AND est.wAgentCodeIn = estds.wAgentCodeIn
                   AND est.wSettleTranNo = estds.wSettleTranNo
        WHERE est.wYearMth < @pCutOffDate;

        SET @sTableName = 'eSettleTranDtl';

        DELETE FROM estd
        FROM RollsMary.dbo.eSettleTranDtl AS estd
            INNER JOIN RollsMary.dbo.eSettleTran AS est
                ON estd.wAgentCodeIn = est.wAgentCodeIn
                   AND estd.wSettleTranNo = est.wSettleTranNo
        WHERE est.wYearMth < @pCutOffDate;

        SET @sTableName = 'eSettleTran';

        DELETE FROM RollsMary.dbo.eSettleTran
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
