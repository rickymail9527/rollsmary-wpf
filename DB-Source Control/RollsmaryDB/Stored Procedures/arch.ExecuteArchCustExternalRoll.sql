SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCustExternalRoll]
    /*
		eCustExternalRollDtl
		eCustExternalRoll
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

    PRINT 'eCustExternalRollDtl, eCustExternalRoll';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCustExternalRollDtl';

        INSERT INTO RollsMaryArch.dbo.eCustExternalRollDtl
        (
            RowID,
            wCustExternalRollRid,
            wCurDateTime,
            wType,
            wAmount,
            wSysStatus,
            wResponseStatus,
            wHoldRefNo,
            wUpdBy,
            wUpdDt
        )
        SELECT ecerd.RowID,
               ecerd.wCustExternalRollRid,
               ecerd.wCurDateTime,
               ecerd.wType,
               ecerd.wAmount,
               ecerd.wSysStatus,
               ecerd.wResponseStatus,
               ecerd.wHoldRefNo,
               ecerd.wUpdBy,
               ecerd.wUpdDt
        FROM RollsMary.dbo.eCustExternalRollDtl AS ecerd
            INNER JOIN RollsMary.dbo.eCustExternalRoll ecer
                ON ecerd.wCustExternalRollRid = ecer.RowID
            LEFT JOIN RollsMaryArch.dbo.eCustExternalRollDtl yecerd
                ON ecerd.RowID = yecerd.RowID
        WHERE ecer.wDate < @pCutOffDate
              AND yecerd.RowID IS NULL;


        SET @sTableName = 'eCustExternalRoll';

        INSERT INTO RollsMaryArch.dbo.eCustExternalRoll
        (
            RowID,
            wCompNo,
            wDate,
            wShift,
            wCurDateTime,
            wAgentCodeIn,
            wCustomerRid,
            wRollTranRid,
            wCurrCode,
            wTotRollingAmt,
            wTotWinLoss,
            wStatus,
            wSysStage,
            wUpdBy,
            wUpdDt
        )
        SELECT ecer.RowID,
               ecer.wCompNo,
               ecer.wDate,
               ecer.wShift,
               ecer.wCurDateTime,
               ecer.wAgentCodeIn,
               ecer.wCustomerRid,
               ecer.wRollTranRid,
               ecer.wCurrCode,
               ecer.wTotRollingAmt,
               ecer.wTotWinLoss,
               ecer.wStatus,
               ecer.wSysStage,
               ecer.wUpdBy,
               ecer.wUpdDt
        FROM RollsMary.dbo.eCustExternalRoll AS ecer
            LEFT JOIN RollsMaryArch.dbo.eCustExternalRoll yecer
                ON ecer.RowID = yecer.RowID
        WHERE ecer.wDate < @pCutOffDate
              AND yecer.RowID IS NULL;

        SET @sTableName = 'eCustExternalRollDtl';

        DELETE FROM ecerd
        FROM RollsMary.dbo.eCustExternalRollDtl AS ecerd
            INNER JOIN RollsMary.dbo.eCustExternalRoll ecer
                ON ecerd.wCustExternalRollRid = ecer.RowID
        WHERE ecer.wDate < @pCutOffDate;

        SET @sTableName = 'eCustExternalRoll';

        DELETE FROM RollsMary.dbo.eCustExternalRoll
        WHERE wDate < @pCutOffDate;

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
