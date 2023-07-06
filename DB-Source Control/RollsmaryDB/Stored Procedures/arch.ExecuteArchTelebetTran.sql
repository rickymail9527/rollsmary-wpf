SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchTelebetTran]
    /*
		eTelebetTran
		eTelebetTranCheckOut
		eTelebetTranDtl
		eTelebetTranSettle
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

    PRINT 'eTelebetTran, eTelebetTranCheckOut, eTelebetTranDtl, eTelebetTranSettle';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eTelebetTranCheckOut';

        INSERT INTO RollsMaryArch.dbo.eTelebetTranCheckOut
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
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
            wTips,
            wPropsChipRollTranRid,
            wFundInAmt,
            wWithdrawal_Capital,
            wWithdrawal_Win,
            wIsExit,
            wType
        )
        SELECT ettc.RowID,
               ettc.wCompNo,
               ettc.wCageCodeIn,
               ettc.wCurDateTime,
               ettc.wSessionID,
               ettc.wSeqNo,
               ettc.wCapital,
               ettc.wCapital_C,
               ettc.wCapital_S,
               ettc.wCapital_I,
               ettc.wCapital_CI,
               ettc.wCapital_MI,
               ettc.wRolling,
               ettc.wTableCheckOutAmt,
               ettc.wWinLoss,
               ettc.wTips,
               ettc.wPropsChipRollTranRid,
               ettc.wFundInAmt,
               ettc.wWithdrawal_Capital,
               ettc.wWithdrawal_Win,
               ettc.wIsExit,
               ettc.wType
        FROM RollsMary.dbo.eTelebetTranCheckOut AS ettc
            INNER JOIN RollsMary.dbo.eTelebetTranDtl AS ettd
                ON ettd.wCageCodeIn = ettc.wCageCodeIn
            INNER JOIN RollsMary.dbo.eTelebetTran AS est
                ON est.RowID = ettd.wTelebetTranRid
            LEFT JOIN RollsMaryArch.dbo.eTelebetTranCheckOut yert
                ON ettc.RowID = yert.RowID
        WHERE est.wCurDateTime < @pCutOffDate
              AND est.wStatus = 'C'
              AND yert.RowID IS NULL;

        SET @sTableName = 'eTelebetTranSettle';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eTelebetTranSettle ON;
        INSERT INTO RollsMaryArch.dbo.eTelebetTranSettle
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wType,
            wSessionID,
            wYearMth,
            wAgentCodeIn,
            wSettleCurrCode,
            wRollTypeCode,
            wRollingAmt,
            wCommRate,
            wDrinkRate,
            wSettleCommission,
            wSettleDrink,
            wSettleInstantTranNo
        )
        SELECT etts.RowID,
               etts.wCompNo,
               etts.wCageCodeIn,
               etts.wCurDateTime,
               etts.wType,
               etts.wSessionID,
               etts.wYearMth,
               etts.wAgentCodeIn,
               etts.wSettleCurrCode,
               etts.wRollTypeCode,
               etts.wRollingAmt,
               etts.wCommRate,
               etts.wDrinkRate,
               etts.wSettleCommission,
               etts.wSettleDrink,
               etts.wSettleInstantTranNo
        FROM RollsMary.dbo.eTelebetTranSettle AS etts
            INNER JOIN RollsMary.dbo.eTelebetTranDtl AS ettd
                ON ettd.wCageCodeIn = etts.wCageCodeIn
            INNER JOIN RollsMary.dbo.eTelebetTran AS est
                ON est.RowID = ettd.wTelebetTranRid
            LEFT JOIN RollsMaryArch.dbo.eTelebetTranSettle yert
                ON etts.RowID = yert.RowID
        WHERE est.wCurDateTime < @pCutOffDate
              AND est.wStatus = 'C'
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eTelebetTranSettle OFF;

        SET @sTableName = 'eTelebetTranDtl';

        INSERT INTO RollsMaryArch.dbo.eTelebetTranDtl
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wTelebetTranRid,
            wCurDateTime,
            wType,
            wAmount,
            wAmount_C,
            wAmount_S,
            wAmount_I,
            wAmount_CI,
            wAmount_MI,
            wSysStatus,
            wResponseStatus,
            wHoldRefNo,
            wBPlayRefNo,
            wIOUGuid,
            wGuid,
            wUpdBy,
            wUpdDt,
            wAgentTotCustCurTableBal_HKD,
            wAgentTotCustCurTableBal_CNY,
            wAgentTotCustCurTableBal_PHP,
            wWithdrawal_Capital,
            wWithdrawal_Win,
            wRefRid,
            wCustCurTableBal
        )
        SELECT ettd.RowID,
               ettd.wCompNo,
               ettd.wCageCodeIn,
               ettd.wTelebetTranRid,
               ettd.wCurDateTime,
               ettd.wType,
               ettd.wAmount,
               ettd.wAmount_C,
               ettd.wAmount_S,
               ettd.wAmount_I,
               ettd.wAmount_CI,
               ettd.wAmount_MI,
               ettd.wSysStatus,
               ettd.wResponseStatus,
               ettd.wHoldRefNo,
               ettd.wBPlayRefNo,
               ettd.wIOUGuid,
               ettd.wGuid,
               ettd.wUpdBy,
               ettd.wUpdDt,
               ettd.wAgentTotCustCurTableBal_HKD,
               ettd.wAgentTotCustCurTableBal_CNY,
               ettd.wAgentTotCustCurTableBal_PHP,
               ettd.wWithdrawal_Capital,
               ettd.wWithdrawal_Win,
               ettd.wRefRid,
               ettd.wCustCurTableBal
        FROM RollsMary.dbo.eTelebetTranDtl AS ettd
            INNER JOIN RollsMary.dbo.eTelebetTran AS est
                ON est.RowID = ettd.wTelebetTranRid
            LEFT JOIN RollsMaryArch.dbo.eTelebetTranDtl yert
                ON ettd.RowID = yert.RowID
        WHERE est.wCurDateTime < @pCutOffDate
              AND est.wStatus = 'C'
              AND yert.RowID IS NULL;

        SET @sTableName = 'eTelebetTran';

        INSERT INTO RollsMaryArch.dbo.eTelebetTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wShift,
            wCurDateTime,
            wAgentCodeIn,
            wCustomerRid,
            wTelbTranVer,
            wSessionID,
            wRollTranRid,
            wCurrCode,
            wChipCode,
            wTotRollingAmt,
            wTotWinLoss,
            wStatus,
            wSysStage,
            wUpdBy,
            wUpdDt,
            wRatio
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wDate,
               ert.wShift,
               ert.wCurDateTime,
               ert.wAgentCodeIn,
               ert.wCustomerRid,
               ert.wTelbTranVer,
               ert.wSessionID,
               ert.wRollTranRid,
               ert.wCurrCode,
               ert.wChipCode,
               ert.wTotRollingAmt,
               ert.wTotWinLoss,
               ert.wStatus,
               ert.wSysStage,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wRatio
        FROM RollsMary.dbo.eTelebetTran ert
            LEFT JOIN RollsMaryArch.dbo.eTelebetTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND ert.wStatus = 'C'
              AND yert.RowID IS NULL;;

        SET @sTableName = 'eTelebetTranCheckOut';

        DELETE FROM ettc
        FROM RollsMary.dbo.eTelebetTranCheckOut AS ettc
            INNER JOIN RollsMary.dbo.eTelebetTranDtl AS ettd
                ON ettd.wCageCodeIn = ettc.wCageCodeIn
            INNER JOIN RollsMary.dbo.eTelebetTran AS est
                ON est.RowID = ettd.wTelebetTranRid
        WHERE est.wCurDateTime < @pCutOffDate
              AND est.wStatus = 'C';

        SET @sTableName = 'eTelebetTranSettle';

        DELETE FROM etts
        FROM RollsMary.dbo.eTelebetTranSettle AS etts
            INNER JOIN RollsMary.dbo.eTelebetTranDtl AS ettd
                ON ettd.wCageCodeIn = etts.wCageCodeIn
            INNER JOIN RollsMary.dbo.eTelebetTran AS est
                ON est.RowID = ettd.wTelebetTranRid
        WHERE est.wCurDateTime < @pCutOffDate
              AND est.wStatus = 'C';

        SET @sTableName = 'eTelebetTranDtl';

        DELETE FROM ettd
        FROM RollsMary.dbo.eTelebetTranDtl AS ettd
            INNER JOIN RollsMary.dbo.eTelebetTran AS est
                ON est.RowID = ettd.wTelebetTranRid
        WHERE est.wCurDateTime < @pCutOffDate
              AND est.wStatus = 'C';

        SET @sTableName = 'eTelebetTran';

        DELETE FROM RollsMary.dbo.eTelebetTran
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
