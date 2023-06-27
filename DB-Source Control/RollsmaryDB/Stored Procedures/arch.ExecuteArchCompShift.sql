SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCompShift]
    /*
		eCompShift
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

    PRINT 'eCompShift';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCompShift';


        INSERT INTO RollsMaryArch.dbo.eCompShift
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wDate,
            wShift,
            wStartDateTime,
            wEndDateTime,
            wComplete,
            wUpdBy,
            wUpdDt,
            wLineGrp
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wCageCodeIn,
               ert.wDate,
               ert.wShift,
               ert.wStartDateTime,
               ert.wEndDateTime,
               ert.wComplete,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wLineGrp
        FROM RollsMary.dbo.eCompShift AS ert
            LEFT JOIN RollsMaryArch.dbo.eCompShift yert
                ON ert.RowID = yert.RowID
        WHERE ert.wDate < @pCutOffDate
              AND ert.wComplete = 1
              AND yert.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eCompShift
        WHERE wDate < @pCutOffDate
              AND wComplete = 1;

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
