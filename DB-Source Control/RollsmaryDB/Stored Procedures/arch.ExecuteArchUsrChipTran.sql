SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchUsrChipTran]
    /*
		eUsrChipTran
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

    PRINT 'eUsrChipTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eUsrChipTran';
        INSERT INTO RollsMaryArch.dbo.eUsrChipTran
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
            wUsrRid,
            wAgentCodeIn,
            wDepositor,
            wCashChip,
            wType,
            wSysRemark,
            wRemark,
            wStatus,
            wTotSetAmt_Cash,
            wPeriodCodeIn,
            wGuid,
            wUpdBy,
            wUpdDt,
            wGrpTotAmt_Cash,
            wAuthBy,
            wCurrCode,
            wFxRate,
            wLocGrpTotAmt_Cash,
            wLineGrp,
            wActualAmount
        )
        SELECT euct.RowID,
               euct.wCompNo,
               euct.wCageCodeIn,
               euct.wDate,
               euct.wCurDateTime,
               euct.wShift,
               euct.wOrgDate,
               euct.wCounter,
               euct.wTranType,
               euct.wUsrRid,
               euct.wAgentCodeIn,
               euct.wDepositor,
               euct.wCashChip,
               euct.wType,
               euct.wSysRemark,
               euct.wRemark,
               euct.wStatus,
               euct.wTotSetAmt_Cash,
               euct.wPeriodCodeIn,
               euct.wGuid,
               euct.wUpdBy,
               euct.wUpdDt,
               euct.wGrpTotAmt_Cash,
               euct.wAuthBy,
               euct.wCurrCode,
               euct.wFxRate,
               euct.wLocGrpTotAmt_Cash,
               euct.wLineGrp,
               euct.wActualAmount
        FROM RollsMary.dbo.eUsrChipTran AS euct
            LEFT JOIN RollsMaryArch.dbo.eUsrChipTran yert
                ON euct.RowID = yert.RowID
        WHERE euct.wCurDateTime < @pCutOffDate
              AND yert.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eUsrChipTran
        WHERE wCurDateTime < @pCutOffDate;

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
