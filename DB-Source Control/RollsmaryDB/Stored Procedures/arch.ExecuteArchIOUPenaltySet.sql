SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchIOUPenaltySet]
    /*
		eIOUPenaltySet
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

    PRINT 'eIOUPenaltySet';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eIOUPenaltySet';

        INSERT INTO RollsMaryArch.dbo.eIOUPenaltySet
        (
            RowID,
            wCompNo,
            wCageCodeIn,
            wCurDateTime,
            wAgentCodeIn_Group,
            wAgentCodeIn_Share,
            wCreditDay_Share,
            wPenaltyRate_Share,
            wAgentCodeIn,
            wCreditDay,
            wPenaltyRate,
            wType,
            wStatus,
            wRemark,
            wUpdBy,
            wUpdDt,
            wCurrCode,
            wRollSource
        )
        SELECT eioups.RowID,
               eioups.wCompNo,
               eioups.wCageCodeIn,
               eioups.wCurDateTime,
               eioups.wAgentCodeIn_Group,
               eioups.wAgentCodeIn_Share,
               eioups.wCreditDay_Share,
               eioups.wPenaltyRate_Share,
               eioups.wAgentCodeIn,
               eioups.wCreditDay,
               eioups.wPenaltyRate,
               eioups.wType,
               eioups.wStatus,
               eioups.wRemark,
               eioups.wUpdBy,
               eioups.wUpdDt,
               eioups.wCurrCode,
               eioups.wRollSource
        FROM RollsMary.dbo.eIOUPenaltySet AS eioups
            LEFT JOIN RollsMaryArch.dbo.eIOUPenaltySet yeioups
                ON eioups.RowID = yeioups.RowID
        WHERE eioups.wCurDateTime < @pCutOffDate
              AND eioups.wStatus = 'C'
              AND yeioups.RowID IS NULL;



        DELETE FROM RollsMary.dbo.eIOUPenaltySet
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
