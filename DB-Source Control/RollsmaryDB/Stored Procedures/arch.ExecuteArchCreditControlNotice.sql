SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchCreditControlNotice]
    /*
		eCreditControlNotice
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

    PRINT 'eCreditControlNotice';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eCreditControlNotice';


        INSERT INTO RollsMaryArch.dbo.eCreditControlNotice
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wDate,
            wShift,
            wPeriodCodeIn,
            wAgentCodeIn,
            wTitle,
            wTelNo,
            wCreditAmt,
            wCreditDate,
            wIOUOutstanding,
            wIOUOutstandingExpire,
            wLastExpireDay,
            wPenalty,
            wResponse,
            wSolution,
            wCenterRemark,
            wCEORemark,
            wUpdBy,
            wUpdDt,
            wLastReturnDate,
            wLastReturnAmt,
            wNotice
        )
        SELECT eccn.RowID,
               eccn.wCompNo,
               eccn.wCageCodeIn,
               eccn.wCurDateTime,
               eccn.wDate,
               eccn.wShift,
               eccn.wPeriodCodeIn,
               eccn.wAgentCodeIn,
               eccn.wTitle,
               eccn.wTelNo,
               eccn.wCreditAmt,
               eccn.wCreditDate,
               eccn.wIOUOutstanding,
               eccn.wIOUOutstandingExpire,
               eccn.wLastExpireDay,
               eccn.wPenalty,
               eccn.wResponse,
               eccn.wSolution,
               eccn.wCenterRemark,
               eccn.wCEORemark,
               eccn.wUpdBy,
               eccn.wUpdDt,
               eccn.wLastReturnDate,
               eccn.wLastReturnAmt,
               eccn.wNotice
        FROM RollsMary.dbo.eCreditControlNotice AS eccn
            LEFT JOIN RollsMaryArch.dbo.eCreditControlNotice yeccn
                ON eccn.RowID = yeccn.RowID
        WHERE eccn.wCurDateTime < @pCutOffDate
              AND yeccn.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eCreditControlNotice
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
