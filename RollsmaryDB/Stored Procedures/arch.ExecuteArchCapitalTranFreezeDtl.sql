SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCapitalTranFreezeDtl]
    /*
		eCapitalTranFreezeDtl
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

    PRINT 'eCapitalTranFreezeDtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCapitalTranFreezeDtl';

        SET IDENTITY_INSERT RollsMaryArch.dbo.eCapitalTranFreezeDtl ON;
        INSERT INTO RollsMaryArch.dbo.eCapitalTranFreezeDtl
        (
            RowID,
            wAgentCodeIn,
            wIOUAgentCodeIn,
            wIOURid,
            wIOUType,
            wIOURefNo,
            wStartDate,
            wFreezeAmt,
            wSettleAmt,
            wEndDate,
            wCurrCode,
            wFxRate,
            wFreezeAmtHKD,
            wSettleAmtHKD,
            wOrgDate,
            wOrgRowID
        )
        SELECT ert.RowID,
               ert.wAgentCodeIn,
               ert.wIOUAgentCodeIn,
               ert.wIOURid,
               ert.wIOUType,
               ert.wIOURefNo,
               ert.wStartDate,
               ert.wFreezeAmt,
               ert.wSettleAmt,
               ert.wEndDate,
               ert.wCurrCode,
               ert.wFxRate,
               ert.wFreezeAmtHKD,
               ert.wSettleAmtHKD,
               ert.wOrgDate,
               ert.wOrgRowID
        FROM RollsMary.dbo.eCapitalTranFreezeDtl AS ert
            LEFT JOIN RollsMaryArch.dbo.eCapitalTranFreezeDtl yert
                ON ert.RowID = yert.RowID
        WHERE ert.wEndDate < @pCutOffDate
              AND ert.wIOURid IS NOT NULL
              AND yert.RowID IS NULL;
        SET IDENTITY_INSERT RollsMaryArch.dbo.eCapitalTranFreezeDtl OFF;
        DELETE FROM RollsMary.dbo.eCapitalTranFreezeDtl
        WHERE wEndDate < @pCutOffDate
              AND wIOURid IS NOT NULL;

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
