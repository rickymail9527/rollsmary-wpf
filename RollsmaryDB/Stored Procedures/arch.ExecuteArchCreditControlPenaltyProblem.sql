SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCreditControlPenaltyProblem]
    /*
		eCreditControlPenaltyProblem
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

    PRINT 'eCreditControlPenaltyProblem';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCreditControlPenaltyProblem';

        INSERT INTO RollsMaryArch.dbo.eCreditControlPenaltyProblem
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wPeriodCodeIn,
            wAgentCodeIn,
            wInputDate,
            wPenaltyProblem,
            wRemark,
            wUpdBy,
            wUpdDt
        )
        SELECT eccpp.RowID,
               eccpp.wCompNo,
               eccpp.wCageCodeIn,
               eccpp.wCurDateTime,
               eccpp.wDate,
               eccpp.wShift,
               eccpp.wPeriodCodeIn,
               eccpp.wAgentCodeIn,
               eccpp.wInputDate,
               eccpp.wPenaltyProblem,
               eccpp.wRemark,
               eccpp.wUpdBy,
               eccpp.wUpdDt
        FROM RollsMary.dbo.eCreditControlPenaltyProblem AS eccpp
            LEFT JOIN RollsMaryArch.dbo.eCreditControlPenaltyProblem yeccpp
                ON eccpp.RowID = yeccpp.RowID
        WHERE eccpp.wCurDateTime < @pCutOffDate
              AND yeccpp.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eCreditControlPenaltyProblem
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
