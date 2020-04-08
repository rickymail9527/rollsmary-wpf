SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchSpecialIOUTran]
    /*
		eSpecialIOUTran
		eSpecialIOUTranSource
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

    PRINT 'eSpecialIOUTran, eSpecialIOUTranSource';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eSpecialIOUTranSource';


        INSERT INTO RollsMaryArch.dbo.eSpecialIOUTranSource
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
        SELECT esiouts.RowID,
               esiouts.wCompNo,
               esiouts.wAgentCodeIn,
               esiouts.wCageCodeIn,
               esiouts.wCounter,
               esiouts.wOrgDate,
               esiouts.wDate,
               esiouts.wPeriodCodeIn,
               esiouts.wShift,
               esiouts.wCurDateTime,
               esiouts.wCheckOutDateTime,
               esiouts.wLastSettleDate,
               esiouts.wTranType,
               esiouts.wIOUType,
               esiouts.wReturnType,
               esiouts.wIOUSource,
               esiouts.wRefNo,
               esiouts.wRefRID,
               esiouts.wCurrCode,
               esiouts.wRateType,
               esiouts.wFxRate,
               esiouts.wAmount,
               esiouts.wAmountHKD,
               esiouts.wTotSetAmt,
               esiouts.wTotSetAmtHKD,
               esiouts.wMaxIOUHoldAmt,
               esiouts.wStatus,
               esiouts.wIsVoid,
               esiouts.wIOUContractNo,
               esiouts.wIOUContractNoAgentCodeIn,
               esiouts.wCreditAgentCodeIn,
               esiouts.wCashIOUContractNo,
               esiouts.wGuid,
               esiouts.wUpdBy,
               esiouts.wUpdDt,
               esiouts.wAuthBy
        FROM RollsMary.dbo.eSpecialIOUTranSource AS esiouts
            INNER JOIN RollsMary.dbo.eSpecialIOUTran AS esiout
                ON esiout.wAgentCodeIn = esiouts.wAgentCodeIn
            LEFT JOIN RollsMaryArch.dbo.eSpecialIOUTranSource yert
                ON esiouts.RowID = yert.RowID
        WHERE esiout.wCheckOutDateTime < @pCutOffDate
              AND esiout.wStatus = 'C'
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSpecialIOUTran';


        INSERT INTO RollsMaryArch.dbo.eSpecialIOUTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wLoanDateTime,
            wCurDateTime,
            wInputDateTime,
            wCheckOutDateTime,
            wShift,
            wCounter,
            wType,
            wTranType,
            wIOUType,
            wSite,
            wBetLocation,
            wAgentCodeIn,
            wAgentCodeInRoll,
            wAgentCodeInFroze,
            wAgentStaff,
            wGuarantorCodeIn,
            wCustomerRid,
            wOrgDate,
            wRefNo,
            wCurrCode,
            wFxRate,
            wAmountForeign,
            wAmount,
            wCreditDay,
            wPenaltyRate,
            wSysRemark,
            wRemark,
            wChqCodeIn,
            wStatus,
            wLastSettleDate,
            wTotSetAmt,
            wReferRID,
            wLinkRefNo,
            wPeriodCodeIn,
            wReturnType,
            wConditionType,
            wIsMthInterestIOU,
            wPenaltyRtnAmount,
            wPenaltyRtnRid,
            wUpdBy,
            wUpdDt,
            wFrozeDt,
            wAuthBy,
            wGroupTotal,
            wGroupAllTotal,
            wIsVoid,
            wVoidRid,
            wSettleCompNo,
            wBadDebt,
            wOperateRefNo,
            wForeignRefNo,
            wForeignTourNo,
            wSettleCurrCode,
            wFxRateHKD,
            wAmountHKD,
            wTotSetAmtHKD,
            wToken,
            wGuid,
            wRollSource,
            wRateType,
            wHoldStoreRate,
            wMaxIOUHoldAmt,
            wCreditAgentCodeIn,
            wSourceCurrCode,
            wSourceFxRate
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wDate,
               ert.wLoanDateTime,
               ert.wCurDateTime,
               ert.wInputDateTime,
               ert.wCheckOutDateTime,
               ert.wShift,
               ert.wCounter,
               ert.wType,
               ert.wTranType,
               ert.wIOUType,
               ert.wSite,
               ert.wBetLocation,
               ert.wAgentCodeIn,
               ert.wAgentCodeInRoll,
               ert.wAgentCodeInFroze,
               ert.wAgentStaff,
               ert.wGuarantorCodeIn,
               ert.wCustomerRid,
               ert.wOrgDate,
               ert.wRefNo,
               ert.wCurrCode,
               ert.wFxRate,
               ert.wAmountForeign,
               ert.wAmount,
               ert.wCreditDay,
               ert.wPenaltyRate,
               ert.wSysRemark,
               ert.wRemark,
               ert.wChqCodeIn,
               ert.wStatus,
               ert.wLastSettleDate,
               ert.wTotSetAmt,
               ert.wReferRID,
               ert.wLinkRefNo,
               ert.wPeriodCodeIn,
               ert.wReturnType,
               ert.wConditionType,
               ert.wIsMthInterestIOU,
               ert.wPenaltyRtnAmount,
               ert.wPenaltyRtnRid,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wFrozeDt,
               ert.wAuthBy,
               ert.wGroupTotal,
               ert.wGroupAllTotal,
               ert.wIsVoid,
               ert.wVoidRid,
               ert.wSettleCompNo,
               ert.wBadDebt,
               ert.wOperateRefNo,
               ert.wForeignRefNo,
               ert.wForeignTourNo,
               ert.wSettleCurrCode,
               ert.wFxRateHKD,
               ert.wAmountHKD,
               ert.wTotSetAmtHKD,
               ert.wToken,
               ert.wGuid,
               ert.wRollSource,
               ert.wRateType,
               ert.wHoldStoreRate,
               ert.wMaxIOUHoldAmt,
               ert.wCreditAgentCodeIn,
               ert.wSourceCurrCode,
               ert.wSourceFxRate
        FROM RollsMary.dbo.eSpecialIOUTran ert
            LEFT JOIN RollsMaryArch.dbo.eSpecialIOUTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCheckOutDateTime < @pCutOffDate
              AND ert.wStatus = 'C'
              AND yert.RowID IS NULL;


        SET @sTableName = 'eSpecialIOUTranSource';

        DELETE FROM esiouts
        FROM RollsMary.dbo.eSpecialIOUTranSource AS esiouts
            INNER JOIN RollsMary.dbo.eSpecialIOUTran AS esiout
                ON esiout.wAgentCodeIn = esiouts.wAgentCodeIn
        WHERE esiout.wCheckOutDateTime < @pCutOffDate
              AND esiout.wStatus = 'C';

        SET @sTableName = 'eSpecialIOUTran';

        DELETE FROM RollsMary.dbo.eSpecialIOUTran
        WHERE wCheckOutDateTime < @pCutOffDate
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
