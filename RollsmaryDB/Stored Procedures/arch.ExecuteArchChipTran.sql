SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchChipTran]
    /*
		eChipTranMapping
		eChipTran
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

    PRINT 'eChipTranMapping, eChipTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eChipTranMapping';


        INSERT INTO RollsMaryArch.dbo.eChipTranMapping
        (
            RowID,
            wChipTranRid,
            wType,
            wRefRid,
            wRefNo
        )
        SELECT ectm.RowID,
               ectm.wChipTranRid,
               ectm.wType,
               ectm.wRefRid,
               ectm.wRefNo
        FROM RollsMary.dbo.eChipTranMapping AS ectm
            INNER JOIN RollsMary.dbo.eChipTran AS ect
                ON ect.RowID = ectm.wChipTranRid
            LEFT JOIN RollsMaryArch.dbo.eChipTranMapping yectm
                ON ectm.RowID = yectm.RowID
        WHERE ect.wCurDateTime < @pCutOffDate
              AND ect.wStatus = 'C'
              AND ect.wType = 'I'
              AND yectm.RowID IS NULL;


        SET @sTableName = 'eChipTran';

        INSERT INTO RollsMaryArch.dbo.eChipTran
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wCurDateTime,
            wShift,
            wOrgDate,
            wCounter,
            wTranType,
            wAgentCodeIn,
            wDepositor,
            wRefNo,
            wChipCode,
            wCashChip,
            wNNChip,
            wCashChip_ToNew,
            wNNChip_ToNew,
            wStoreType,
            wType,
            wSysRemark,
            wRemark,
            wStatus,
            wLastSettleDate,
            wTotSetAmt_Cash,
            wTotSetAmt_NN,
            wPeriodCodeIn,
            wPrtPage,
            wPrtRow,
            wLinkRefNo,
            wGuid,
            wUpdBy,
            wUpdDt,
            wGrpTotAmt_Cash,
            wIsInternal,
            wIsInterest,
            wInterestYearMth,
            wAuthBy,
            wIOURefNo,
            wGuidType,
            wCustomerRid,
            wSettleInstantTranNo,
            wCurrCode,
            wFxRate,
            wMonthlyRowID,
            wToken,
            wIsTransfer,
            wLocGrpTotAmt_Cash,
            wTotAmt_Store,
            wGrpTotAmt_Store,
            wLocTotAmt_Store,
            wTotAmt_Win,
            wGrpTotAmt_Win,
            wLocTotAmt_Win,
            wLineGrp
        )
        SELECT ect.RowID,
               ect.wCompNo,
               ect.wCageCodeIn,
               ect.wDate,
               ect.wCurDateTime,
               ect.wShift,
               ect.wOrgDate,
               ect.wCounter,
               ect.wTranType,
               ect.wAgentCodeIn,
               ect.wDepositor,
               ect.wRefNo,
               ect.wChipCode,
               ect.wCashChip,
               ect.wNNChip,
               ect.wCashChip_ToNew,
               ect.wNNChip_ToNew,
               ect.wStoreType,
               ect.wType,
               ect.wSysRemark,
               ect.wRemark,
               ect.wStatus,
               ect.wLastSettleDate,
               ect.wTotSetAmt_Cash,
               ect.wTotSetAmt_NN,
               ect.wPeriodCodeIn,
               ect.wPrtPage,
               ect.wPrtRow,
               ect.wLinkRefNo,
               ect.wGuid,
               ect.wUpdBy,
               ect.wUpdDt,
               ect.wGrpTotAmt_Cash,
               ect.wIsInternal,
               ect.wIsInterest,
               ect.wInterestYearMth,
               ect.wAuthBy,
               ect.wIOURefNo,
               ect.wGuidType,
               ect.wCustomerRid,
               ect.wSettleInstantTranNo,
               ect.wCurrCode,
               ect.wFxRate,
               ect.wMonthlyRowID,
               ect.wToken,
               ect.wIsTransfer,
               ect.wLocGrpTotAmt_Cash,
               ect.wTotAmt_Store,
               ect.wGrpTotAmt_Store,
               ect.wLocTotAmt_Store,
               ect.wTotAmt_Win,
               ect.wGrpTotAmt_Win,
               ect.wLocTotAmt_Win,
               ect.wLineGrp
        FROM RollsMary.dbo.eChipTran ect
            LEFT JOIN RollsMaryArch.dbo.eChipTran yect
                ON ect.RowID = yect.RowID
        WHERE ect.wCurDateTime < @pCutOffDate
              AND ect.wStatus = 'C'
              AND ect.wType = 'I'
              AND yect.RowID IS NULL;


        SET @sTableName = 'eChipTranMapping';

        DELETE FROM ectm
        FROM RollsMary.dbo.eChipTranMapping AS ectm
            INNER JOIN RollsMary.dbo.eChipTran AS ect
                ON ect.RowID = ectm.wChipTranRid
        WHERE ect.wCurDateTime < @pCutOffDate
              AND ect.wStatus = 'C'
              AND ect.wType = 'I';

        SET @sTableName = 'eChipTran';

        DELETE FROM RollsMary.dbo.eChipTran
        WHERE wCurDateTime < @pCutOffDate
              AND wStatus = 'C'
              AND wType = 'I';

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
