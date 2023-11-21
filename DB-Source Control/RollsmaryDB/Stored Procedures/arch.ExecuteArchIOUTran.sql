SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchIOUTran]
    /*
		eIOUTran
		eIOUTranSource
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

    PRINT 'eIOUTran, eIOUTranSource';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eIOUTranSource';

        INSERT INTO RollsMaryArch.dbo.eIOUTranSource
        (
            RowID,
            wCompNo,
            wAgentCodeIn,
            wCageCodeIn,
            wCounter,
            wOrgDate,
            wDate,
            wPeriodCodeIn,
            wShift,
            wCurDateTime,
            wCheckOutDateTime,
            wLastSettleDate,
            wTranType,
            wIOUType,
            wReturnType,
            wIOUSource,
            wRefNo,
            wRefRID,
            wCurrCode,
            wRateType,
            wFxRate,
            wAmount,
            wAmountHKD,
            wTotSetAmt,
            wTotSetAmtHKD,
            wMaxIOUHoldAmt,
            wStatus,
            wIsVoid,
            wIOUContractNo,
            wIOUContractNoAgentCodeIn,
            wCreditAgentCodeIn,
            wCashIOUContractNo,
            wGuid,
            wUpdBy,
            wUpdDt,
            wAuthBy
        )
        SELECT eiots.RowID,
               eiots.wCompNo,
               eiots.wAgentCodeIn,
               eiots.wCageCodeIn,
               eiots.wCounter,
               eiots.wOrgDate,
               eiots.wDate,
               eiots.wPeriodCodeIn,
               eiots.wShift,
               eiots.wCurDateTime,
               eiots.wCheckOutDateTime,
               eiots.wLastSettleDate,
               eiots.wTranType,
               eiots.wIOUType,
               eiots.wReturnType,
               eiots.wIOUSource,
               eiots.wRefNo,
               eiots.wRefRID,
               eiots.wCurrCode,
               eiots.wRateType,
               eiots.wFxRate,
               eiots.wAmount,
               eiots.wAmountHKD,
               eiots.wTotSetAmt,
               eiots.wTotSetAmtHKD,
               eiots.wMaxIOUHoldAmt,
               eiots.wStatus,
               eiots.wIsVoid,
               eiots.wIOUContractNo,
               eiots.wIOUContractNoAgentCodeIn,
               eiots.wCreditAgentCodeIn,
               eiots.wCashIOUContractNo,
               eiots.wGuid,
               eiots.wUpdBy,
               eiots.wUpdDt,
               eiots.wAuthBy
        FROM RollsMary.dbo.eIOUTranSource AS eiots
            INNER JOIN RollsMary.dbo.eIOUTran eiot
                ON eiots.wRefRID = eiot.RowID
            LEFT JOIN RollsMaryArch.dbo.eIOUTranSource yeiots
                ON eiots.RowID = yeiots.RowID
        WHERE eiot.wCurDateTime < @pCutOffDate
              AND yeiots.RowID IS NULL;


        SET @sTableName = 'eIOUTran';

        INSERT INTO RollsMaryArch.dbo.eIOUTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wCurDateTime,
            wShift,
            wCounter,
            wTranType,
            wIOUType,
            wAgentCodeIn,
            wAgentCodeInRoll,
            wAgentStaff,
            wBorrower,
            wOrgDate,
            wRefNo,
            wCurrCode,
            wAmount,
            wAmount_ToNew,
            wCreditDay,
            wPenaltyRate,
            wRemark,
            wGuarantorCodeIn,
            wChqCodeIn,
            wStatus,
            wLastSettleDate,
            wTotSetAmt,
            wReferRID,
            wLinkRefNo,
            wPeriodCodeIn,
            wUpdBy,
            wUpdDt,
            wReturnType,
            wAuthBy,
            wConditionType,
            wIsMthInterestIOU,
            wAgentCodeInFroze,
            wFrozeDt,
            wPenaltyRtnAmount,
            wPenaltyRtnRid,
            wCustomerRid,
            wVoidRid,
            wIsVoid,
            wCageTotal,
            wGroupTotal,
            wGroupAllTotal,
            wEliteCodeIn,
            wSettleCompNo,
            wSPIOURefNo,
            wBadDebt,
            wFxRate,
            wAmountHKD,
            wAmount_ToNewHKD,
            wTotSetAmtHKD,
            wPenaltyRtnAmountHKD,
            wToken,
            wIOUContractNo,
            wIOUContractNoAgentCodeIn,
            wCashIOUContractNo,
            wSettleInstantTranNo,
            wCheckOutDateTime,
            wBPlayRefNo,
            wFBPlayRefNo,
            wTelbSessionID,
            wSysRemark,
            wGuid,
            wRollSource,
            wRateType,
            wTelebetRid,
            wTelebetSessionID,
            wHoldStoreRate,
            wMaxIOUHoldAmt,
            wCreditAgentCodeIn,
            wRoveRefNo,
            wRoveUpdBy,
            wRoveUpdDt,
            wSourceCurrCode,
            wSourceFxRate
        )
        SELECT eiot.RowID,
               eiot.wCompNo,
               eiot.wCageCodeIn,
               eiot.wDate,
               eiot.wCurDateTime,
               eiot.wShift,
               eiot.wCounter,
               eiot.wTranType,
               eiot.wIOUType,
               eiot.wAgentCodeIn,
               eiot.wAgentCodeInRoll,
               eiot.wAgentStaff,
               eiot.wBorrower,
               eiot.wOrgDate,
               eiot.wRefNo,
               eiot.wCurrCode,
               eiot.wAmount,
               eiot.wAmount_ToNew,
               eiot.wCreditDay,
               eiot.wPenaltyRate,
               eiot.wRemark,
               eiot.wGuarantorCodeIn,
               eiot.wChqCodeIn,
               eiot.wStatus,
               eiot.wLastSettleDate,
               eiot.wTotSetAmt,
               eiot.wReferRID,
               eiot.wLinkRefNo,
               eiot.wPeriodCodeIn,
               eiot.wUpdBy,
               eiot.wUpdDt,
               eiot.wReturnType,
               eiot.wAuthBy,
               eiot.wConditionType,
               eiot.wIsMthInterestIOU,
               eiot.wAgentCodeInFroze,
               eiot.wFrozeDt,
               eiot.wPenaltyRtnAmount,
               eiot.wPenaltyRtnRid,
               eiot.wCustomerRid,
               eiot.wVoidRid,
               eiot.wIsVoid,
               eiot.wCageTotal,
               eiot.wGroupTotal,
               eiot.wGroupAllTotal,
               eiot.wEliteCodeIn,
               eiot.wSettleCompNo,
               eiot.wSPIOURefNo,
               eiot.wBadDebt,
               eiot.wFxRate,
               eiot.wAmountHKD,
               eiot.wAmount_ToNewHKD,
               eiot.wTotSetAmtHKD,
               eiot.wPenaltyRtnAmountHKD,
               eiot.wToken,
               eiot.wIOUContractNo,
               eiot.wIOUContractNoAgentCodeIn,
               eiot.wCashIOUContractNo,
               eiot.wSettleInstantTranNo,
               eiot.wCheckOutDateTime,
               eiot.wBPlayRefNo,
               eiot.wFBPlayRefNo,
               eiot.wTelbSessionID,
               eiot.wSysRemark,
               eiot.wGuid,
               eiot.wRollSource,
               eiot.wRateType,
               eiot.wTelebetRid,
               eiot.wTelebetSessionID,
               eiot.wHoldStoreRate,
               eiot.wMaxIOUHoldAmt,
               eiot.wCreditAgentCodeIn,
               eiot.wRoveRefNo,
               eiot.wRoveUpdBy,
               eiot.wRoveUpdDt,
               eiot.wSourceCurrCode,
               eiot.wSourceFxRate
        FROM RollsMary.dbo.eIOUTran AS eiot
            LEFT JOIN RollsMaryArch.dbo.eIOUTran yeiot
                ON eiot.RowID = yeiot.RowID
        WHERE eiot.wCurDateTime < @pCutOffDate
              AND eiot.wStatus = 'C'
              AND yeiot.RowID IS NULL;


        SET @sTableName = 'eIOUTranSource';

        DELETE FROM eiots
        FROM RollsMary.dbo.eIOUTranSource AS eiots
            INNER JOIN RollsMary.dbo.eIOUTran eiot
                ON eiots.wRefRID = eiot.RowID
        WHERE eiot.wCurDateTime < @pCutOffDate
              AND eiot.wStatus = 'C';

        SET @sTableName = 'eIOUTran';

        DELETE FROM RollsMary.dbo.eIOUTran
        WHERE wCurDateTime < @pCutOffDate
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
