SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchTelebetTranInfo_EasyBet]
    /*
		eTelebetTranInfo_EasyBet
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

    PRINT 'eTelebetTranInfo_EasyBet';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eTelebetTranInfo_EasyBet';

        INSERT INTO RollsMaryArch.dbo.eTelebetTranInfo_EasyBet
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wType,
            wDate,
            wYearMth,
            wSessionID,
            wSeqNo,
            wCapital,
            wCapital_C,
            wCapital_S,
            wCapital_I,
            wCapital_CI,
            wCapital_MI,
            wRolling,
            wTableCheckOutAmt,
            wWinLoss,
            wHasBet,
            wHasFundIn,
            wTips,
            wPropsChipRollTranRid,
            wWithdrawal_Capital,
            wWithdrawal_Win
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wCurDateTime,
               ert.wType,
               ert.wDate,
               ert.wYearMth,
               ert.wSessionID,
               ert.wSeqNo,
               ert.wCapital,
               ert.wCapital_C,
               ert.wCapital_S,
               ert.wCapital_I,
               ert.wCapital_CI,
               ert.wCapital_MI,
               ert.wRolling,
               ert.wTableCheckOutAmt,
               ert.wWinLoss,
               ert.wHasBet,
               ert.wHasFundIn,
               ert.wTips,
               ert.wPropsChipRollTranRid,
               ert.wWithdrawal_Capital,
               ert.wWithdrawal_Win
        FROM RollsMary.dbo.eTelebetTranInfo_EasyBet ert
            LEFT JOIN RollsMaryArch.dbo.eTelebetTranInfo_EasyBet yert
                ON ert.RowID = yert.RowID
        WHERE ert.wYearMth < @pCutOffDate
              AND yert.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eTelebetTranInfo_EasyBet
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
