SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchMonthlyInterest]
    /*
		eMonthlyInterest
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

    PRINT 'eMonthlyInterest';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eMonthlyInterest';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eMonthlyInterest ON;
        INSERT INTO RollsMaryArch.dbo.eMonthlyInterest
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wShift,
            wAgentCodeIn,
            wCapitalTranRid,
            wCustomerRid,
            wRefNo,
            wDepositDateTime,
            wInterestDate,
            wCapitalAmount,
            wRate,
            wInterestAmount,
            wTtlPenalty,
            wChargePenalty,
            wRealPenalty,
            wRealInterestAmount,
            wConfrimInterestAmount,
            wConfrimPenalty,
            wPeriodCodeIn,
            wCurDateTime,
            wRemark,
            wStatus,
            wCrtBy,
            wUpdBy,
            wUpdDt,
            wPenaltyID,
            wCurrCode,
            wFxRate,
            wTtlRolling,
            wYearMth,
            wTtlCapitalAmount,
            wPoint,
            wIsPartialPoint,
            wPointID,
            wOrgInterestAmount,
            wConfrimPoint,
            wOrgPoint,
            wOrgChargePenalty,
            wGuid,
            wBFExpAmount,
            wRealBFExpAmount,
            wChargeBFExpAmount,
            wConfrimBFExpAmount,
            wBFExpCardAmount,
            wRealBFExpCardAmount,
            wChargeBFExpCardAmount,
            wConfrimBFExpCardAmount
        )
        SELECT emi.RowID,
               emi.wCompNo,
               emi.wCageCodeIn,
               emi.wShift,
               emi.wAgentCodeIn,
               emi.wCapitalTranRid,
               emi.wCustomerRid,
               emi.wRefNo,
               emi.wDepositDateTime,
               emi.wInterestDate,
               emi.wCapitalAmount,
               emi.wRate,
               emi.wInterestAmount,
               emi.wTtlPenalty,
               emi.wChargePenalty,
               emi.wRealPenalty,
               emi.wRealInterestAmount,
               emi.wConfrimInterestAmount,
               emi.wConfrimPenalty,
               emi.wPeriodCodeIn,
               emi.wCurDateTime,
               emi.wRemark,
               emi.wStatus,
               emi.wCrtBy,
               emi.wUpdBy,
               emi.wUpdDt,
               emi.wPenaltyID,
               emi.wCurrCode,
               emi.wFxRate,
               emi.wTtlRolling,
               emi.wYearMth,
               emi.wTtlCapitalAmount,
               emi.wPoint,
               emi.wIsPartialPoint,
               emi.wPointID,
               emi.wOrgInterestAmount,
               emi.wConfrimPoint,
               emi.wOrgPoint,
               emi.wOrgChargePenalty,
               emi.wGuid,
               emi.wBFExpAmount,
               emi.wRealBFExpAmount,
               emi.wChargeBFExpAmount,
               emi.wConfrimBFExpAmount,
               emi.wBFExpCardAmount,
               emi.wRealBFExpCardAmount,
               emi.wChargeBFExpCardAmount,
               emi.wConfrimBFExpCardAmount
        FROM RollsMary.dbo.eMonthlyInterest emi
            LEFT JOIN RollsMaryArch.dbo.eMonthlyInterest yemi
                ON emi.RowID = yemi.RowID
        WHERE emi.wYearMth < @pCutOffDate
              AND yemi.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eMonthlyInterest OFF;

        DELETE FROM RollsMary.dbo.eMonthlyInterest
        WHERE wYearMth < @pCutOffDate
              AND wStatus IN ( 'S', 'T' );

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
