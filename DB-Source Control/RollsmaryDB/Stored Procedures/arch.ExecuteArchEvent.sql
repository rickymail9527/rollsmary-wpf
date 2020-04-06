SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE PROCEDURE [arch].[ExecuteArchEvent]
    /*
		eEvent
		eEventDtl
		eEventGift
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

    PRINT 'eEvent, eEventDtl, eEventGift';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eEventGift';

        INSERT INTO RollsMaryArch.dbo.eEventGift
        (
            RowID,
            wCurDateTime,
            wEventDtlRid,
            wGiftRid,
            wValue,
            wQuantity,
            wUsedQuantity,
            wStatus,
            wIsVoid,
            wUpdBy,
            wUpdDt
        )
        SELECT eeg.RowID,
               eeg.wCurDateTime,
               eeg.wEventDtlRid,
               eeg.wGiftRid,
               eeg.wValue,
               eeg.wQuantity,
               eeg.wUsedQuantity,
               eeg.wStatus,
               eeg.wIsVoid,
               eeg.wUpdBy,
               eeg.wUpdDt
        FROM RollsMary.dbo.eEventGift AS eeg
            INNER JOIN RollsMary.dbo.eEventDtl eed
                ON eeg.wEventDtlRid = eed.RowID
            INNER JOIN RollsMary.dbo.eEvent ev
                ON eed.wEventRid = ev.RowID
            LEFT JOIN RollsMaryArch.dbo.eEventGift yeeg
                ON eeg.RowID = yeeg.RowID
        WHERE ev.wEndDate < @pCutOffDate
              AND yeeg.RowID IS NULL;


        SET @sTableName = 'eEventDtl';

        INSERT INTO RollsMaryArch.dbo.eEventDtl
        (
            RowID,
            wCurDateTime,
            wEventRid,
            wEventRuleRid,
            wStatus,
            wUpdBy,
            wUpdDt
        )
        SELECT eed.RowID,
               eed.wCurDateTime,
               eed.wEventRid,
               eed.wEventRuleRid,
               eed.wStatus,
               eed.wUpdBy,
               eed.wUpdDt
        FROM RollsMary.dbo.eEventDtl AS eed
            INNER JOIN RollsMary.dbo.eEvent ev
                ON eed.wEventRid = ev.RowID
            LEFT JOIN RollsMaryArch.dbo.eEventGift yeed
                ON eed.RowID = yeed.RowID
        WHERE ev.wEndDate < @pCutOffDate
              AND yeed.RowID IS NULL;

        SET @sTableName = 'eEvent';

        INSERT INTO RollsMaryArch.dbo.eEvent
        (
            RowID,
            wName,
            wCurDateTime,
            wDeptRid,
            wStartDate,
            wEndDate,
            wGiftExpireDt,
            wStatus,
            wUpdBy,
            wUpdDt
        )
        SELECT ev.RowID,
               ev.wName,
               ev.wCurDateTime,
               ev.wDeptRid,
               ev.wStartDate,
               ev.wEndDate,
               ev.wGiftExpireDt,
               ev.wStatus,
               ev.wUpdBy,
               ev.wUpdDt
        FROM RollsMary.dbo.eEvent AS ev
            LEFT JOIN RollsMaryArch.dbo.eEventGift yev
                ON ev.RowID = yev.RowID
        WHERE ev.wEndDate < @pCutOffDate
              AND yev.RowID IS NULL;



        SET @sTableName = 'eEventGift';

        DELETE FROM eeg
        FROM RollsMary.dbo.eEventGift AS eeg
            INNER JOIN RollsMary.dbo.eEventDtl eed
                ON eeg.wEventDtlRid = eed.RowID
            INNER JOIN RollsMary.dbo.eEvent ev
                ON eed.wEventRid = ev.RowID
        WHERE ev.wEndDate < @pCutOffDate;

        SET @sTableName = 'eEventDtl';

        DELETE FROM eed
        FROM RollsMary.dbo.eEventDtl AS eed
            INNER JOIN RollsMary.dbo.eEvent ev
                ON eed.wEventRid = ev.RowID
        WHERE ev.wEndDate < @pCutOffDate;

        SET @sTableName = 'eEvent';

        DELETE FROM RollsMary.dbo.eEvent
        WHERE wEndDate < @pCutOffDate;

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
