SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchIOUNewCreditDayUpdateHistory]
    /*
		eIOUNewCreditDayUpdateHistory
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

    PRINT 'eIOUNewCreditDayUpdateHistory';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eIOUNewCreditDayUpdateHistory';
        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUNewCreditDayUpdateHistory ON;
        INSERT INTO RollsMaryArch.dbo.eIOUNewCreditDayUpdateHistory
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wCustomerRid,
            wCustomerCName,
            wCustomerIDNo,
            wCustomerIDType,
            wRollTranNo,
            wOutDateTime,
            wIOURefNo,
            wIOURefTable,
            wIOURefRid,
            wPendingAmount,
            wOrgCreditDay,
            wNewCreditDay,
            wIsUpdate,
            wIsCertification,
            wUpdDt,
            wUpdBy
        )
        SELECT eiouh.RowID,
               eiouh.wCompNo,
               eiouh.wCageCodeIn,
               eiouh.wDate,
               eiouh.wCustomerRid,
               eiouh.wCustomerCName,
               eiouh.wCustomerIDNo,
               eiouh.wCustomerIDType,
               eiouh.wRollTranNo,
               eiouh.wOutDateTime,
               eiouh.wIOURefNo,
               eiouh.wIOURefTable,
               eiouh.wIOURefRid,
               eiouh.wPendingAmount,
               eiouh.wOrgCreditDay,
               eiouh.wNewCreditDay,
               eiouh.wIsUpdate,
               eiouh.wIsCertification,
               eiouh.wUpdDt,
               eiouh.wUpdBy
        FROM RollsMary.dbo.eIOUNewCreditDayUpdateHistory AS eiouh
            LEFT JOIN RollsMaryArch.dbo.eIOUNewCreditDayUpdateHistory yeiouh
                ON eiouh.RowID = yeiouh.RowID
        WHERE eiouh.wDate < @pCutOffDate
              AND yeiouh.RowID IS NULL;

        SET IDENTITY_INSERT RollsMaryArch.dbo.eIOUNewCreditDayUpdateHistory OFF;
        DELETE FROM RollsMary.dbo.eIOUNewCreditDayUpdateHistory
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
