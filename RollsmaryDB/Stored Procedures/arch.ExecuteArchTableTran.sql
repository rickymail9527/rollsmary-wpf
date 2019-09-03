SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchTableTran]
    /*
		eTableTran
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

    PRINT 'eTableTran';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eTableTran';


        INSERT INTO RollsMaryArch.dbo.eTableTran
        (
            RowID,
            wCompNo,
            wTableCodeIn,
            wCurDateTime,
            wAgentCodeIn,
            wCustName,
            wBookDateTime,
            wBookDateTimeTo,
            wInDateTime,
            wOutDateTime,
            wCapital,
            wRemark,
            wStatus,
            wUpdBy,
            wUpdDt,
            wCurrCode,
            wFxRate
        )
        SELECT ert.RowID,
               ert.wCompNo,
               ert.wTableCodeIn,
               ert.wCurDateTime,
               ert.wAgentCodeIn,
               ert.wCustName,
               ert.wBookDateTime,
               ert.wBookDateTimeTo,
               ert.wInDateTime,
               ert.wOutDateTime,
               ert.wCapital,
               ert.wRemark,
               ert.wStatus,
               ert.wUpdBy,
               ert.wUpdDt,
               ert.wCurrCode,
               ert.wFxRate
        FROM RollsMary.dbo.eTableTran ert
            LEFT JOIN RollsMaryArch.dbo.eTableTran yert
                ON ert.RowID = yert.RowID
        WHERE ert.wCurDateTime < @pCutOffDate
              AND ert.wStatus = 'C'
              AND yert.RowID IS NULL;

        DELETE FROM RollsMary.dbo.eTableTran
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
