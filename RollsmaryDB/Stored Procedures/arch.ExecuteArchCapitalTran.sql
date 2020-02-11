SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCapitalTran]
    /*
		eCapitalTran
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

    PRINT 'eCapitalTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = '';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eCapitalTran ON;
        INSERT INTO RollsMaryArch.dbo.eCapitalTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wCurDateTime,
            wShift,
            wCounter,
            wOrgDate,
            wTranType,
            wAgentCodeIn,
            wDepositor,
            wRefNo,
            wChipCode,
            wAmount,
            wAmount_ToNew,
            wDayIssueInterest,
            wType,
            wSysRemark,
            wRemark,
            wStatus,
            wLastSettleDate,
            wTotSetAmt,
            wGrpTotAmt,
            wPeriodCodeIn,
            wPrtPage,
            wPrtRow,
            wLinkRefNo,
            wGuid,
            wUpdBy,
            wUpdDt,
            wIsInternal,
            wIsInterest,
            wInterestYearMth,
            wAuthBy,
            wCustomerRid,
            wRate,
            wIsIncludeCredit,
            wVoidRid,
            wIsVoid,
            wIOURid,
            wIOUType,
            wIOURefNo,
            wFreezeType,
            wOperateRefNo,
            wForeignRefNo,
            wForeignTourNo,
            wCurrCode,
            wFxRate,
            wAmountHKD,
            wAmount_ToNewHKD,
            wTotSetAmtHKD,
            wGrpTotAmtHKD,
            wToken,
            wMType,
            wBPlayRefNo,
            wFBPlayRefNo,
            wTelbSessionID,
            wLineGrp,
            wTelebetRid,
            wTelebetSessionID
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wDate,
               ert.wCurDateTime,
               ert.wShift,
               ert.wCounter,
               ert.wOrgDate,
               ert.wTranType,
               ert.wAgentCodeIn,
               ert.wDepositor,
               ert.wRefNo,
               ert.wChipCode,
               ert.wAmount,
               ert.wAmount_ToNew,
               ert.wDayIssueInterest,
               ert.wType,
               ert.wSysRemark,
               ert.wRemark,
               ert.wStatus,
               ert.wLastSettleDate,
               ert.wTotSetAmt,
               ert.wGrpTotAmt,
               ert.wPeriodCodeIn,
               ert.wPrtPage,
               ert.wPrtRow,
               ert.wLinkRefNo,
               ert.wGuid,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wIsInternal,
               ert.wIsInterest,
               ert.wInterestYearMth,
               ert.wAuthBy,
               ert.wCustomerRid,
               ert.wRate,
               ert.wIsIncludeCredit,
               ert.wVoidRid,
               ert.wIsVoid,
               ert.wIOURid,
               ert.wIOUType,
               ert.wIOURefNo,
               ert.wFreezeType,
               ert.wOperateRefNo,
               ert.wForeignRefNo,
               ert.wForeignTourNo,
               ert.wCurrCode,
               ert.wFxRate,
               ert.wAmountHKD,
               ert.wAmount_ToNewHKD,
               ert.wTotSetAmtHKD,
               ert.wGrpTotAmtHKD,
               ert.wToken,
               ert.wMType,
               ert.wBPlayRefNo,
               ert.wFBPlayRefNo,
               ert.wTelbSessionID,
               ert.wLineGrp,
               ert.wTelebetRid,
               ert.wTelebetSessionID
        FROM RollsMary.dbo.eCapitalTran AS ert
            LEFT JOIN RollsMaryArch.dbo.eCapitalTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND ert.wStatus = 'C'
              AND ert.wType IN ( 'F', 'H', 'M' )
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eCapitalTran OFF;
        DELETE FROM RollsMary.dbo.eCapitalTran
        WHERE wCurDateTime < @pCutOffDate
              AND wStatus = 'C'
              AND wType IN ( 'F', 'H', 'M' );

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
