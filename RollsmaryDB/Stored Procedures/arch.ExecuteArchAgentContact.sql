SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchAgentContact]
    /*
		eAgentContact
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

    PRINT 'eAgentContact';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eAgentContact';

        INSERT INTO RollsMaryArch.dbo.eAgentContact
        (
            RowID,
            wAgentCodeIn,
            wCurDateTime,
            wDeptRid,
            wTeamRid,
            wContactMethod,
            wContactCategory,
            wContactPersonRid,
            wContactNumber,
            wContactLocation,
            wContactDateTime,
            wContactContent,
            wCurrCode,
            wExpenseAmt,
            wTeamShare,
            wDeptShare,
            wRemark,
            wStatus,
            wUpdBy,
            wUpdDt,
            wCrtBy,
            wContactStatus
        )
        SELECT eac.RowID,
               eac.wAgentCodeIn,
               eac.wCurDateTime,
               eac.wDeptRid,
               eac.wTeamRid,
               eac.wContactMethod,
               eac.wContactCategory,
               eac.wContactPersonRid,
               eac.wContactNumber,
               eac.wContactLocation,
               eac.wContactDateTime,
               eac.wContactContent,
               eac.wCurrCode,
               eac.wExpenseAmt,
               eac.wTeamShare,
               eac.wDeptShare,
               eac.wRemark,
               eac.wStatus,
               eac.wUpdBy,
               eac.wUpdDt,
               eac.wCrtBy,
               eac.wContactStatus
        FROM RollsMary.dbo.eAgentContact AS eac
            LEFT JOIN RollsMaryArch.dbo.eAgentContact yeac
                ON eac.RowID = yeac.RowID
        WHERE eac.wContactDateTime < @pCutOffDate
              AND yeac.RowID IS NULL;


        DELETE FROM RollsMary.dbo.eAgentContact
        WHERE wContactDateTime < @pCutOffDate;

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
