SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCreditTran]
    /*
		eCreditTran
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

    PRINT 'eCreditTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCreditTran';


        INSERT INTO RollsMaryArch.dbo.eCreditTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wAgentCodeIn,
            wType,
            wCreditDay,
            wCreditAmt,
            wCapitalAmt,
            wMthInterestAmt,
            wPercent,
            wGuarantorCodeIn,
            wCreateDate,
            wRemark,
            wUpdBy,
            wUpdDt,
            wCreditCapitalAmt,
            wStatus,
            wURemark,
            wMasterCasinoCreditAmt,
            wCashLoanAmt,
            wCreditAmtYellow,
            wCreditAmtForeign,
            wCreditYellow_Type,
            wCreditForeign_Type,
            wCreditAmtDiff,
            wCapitalAmtDiff,
            wMthInterestAmtDiff,
            wCreditCapitalAmtDiff,
            wMasterCasinoCreditAmtDiff,
            wCashLoanAmtDiff,
            wCreditAmtYellowDiff,
            wCreditAmtForeignDiff,
            wURemarkDiff,
            wCreditYellow_TypeDiff,
            wCreditForeign_TypeDiff,
            wIOUContractNo,
            wAuthBy,
            wLocationGrp,
            wCurrCode,
            wExpiryDateTime,
            wForeignCapitalAmt,
            wForeignCapitalAmtDiff,
            wFxRate,
            wShareDate,
            wCreditExpiryDate,
            wExtGrpCreditAmt,
            wExtGrpCreditAmtDiff,
            wCentralCreditUpdBy,
            wCentralCreditUpdDt
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wCurDateTime,
               ert.wAgentCodeIn,
               ert.wType,
               ert.wCreditDay,
               ert.wCreditAmt,
               ert.wCapitalAmt,
               ert.wMthInterestAmt,
               ert.wPercent,
               ert.wGuarantorCodeIn,
               ert.wCreateDate,
               ert.wRemark,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wCreditCapitalAmt,
               ert.wStatus,
               ert.wURemark,
               ert.wMasterCasinoCreditAmt,
               ert.wCashLoanAmt,
               ert.wCreditAmtYellow,
               ert.wCreditAmtForeign,
               ert.wCreditYellow_Type,
               ert.wCreditForeign_Type,
               ert.wCreditAmtDiff,
               ert.wCapitalAmtDiff,
               ert.wMthInterestAmtDiff,
               ert.wCreditCapitalAmtDiff,
               ert.wMasterCasinoCreditAmtDiff,
               ert.wCashLoanAmtDiff,
               ert.wCreditAmtYellowDiff,
               ert.wCreditAmtForeignDiff,
               ert.wURemarkDiff,
               ert.wCreditYellow_TypeDiff,
               ert.wCreditForeign_TypeDiff,
               ert.wIOUContractNo,
               ert.wAuthBy,
               ert.wLocationGrp,
               ert.wCurrCode,
               ert.wExpiryDateTime,
               ert.wForeignCapitalAmt,
               ert.wForeignCapitalAmtDiff,
               ert.wFxRate,
               ert.wShareDate,
               ert.wCreditExpiryDate,
               ert.wExtGrpCreditAmt,
               ert.wExtGrpCreditAmtDiff,
               ert.wCentralCreditUpdBy,
               ert.wCentralCreditUpdDt
        FROM RollsMary.dbo.eCreditTran AS ert
            LEFT JOIN RollsMaryArch.dbo.eCreditTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND ert.wStatus = 'C'
              AND yert.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eCreditTran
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
