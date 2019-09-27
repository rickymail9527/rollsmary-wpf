SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchGroupMarkerSettle]
    /*
		eGroupMarkerSettleDtl
		eGroupMarkerSettle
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

    PRINT 'eGroupMarkerSettleDtl, eGroupMarkerSettle';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eGroupMarkerSettleDtl';

        INSERT INTO RollsMary.dbo.eGroupMarkerSettleDtl
        (
            RowID,
            wRefRID,
            wCompNo,
            wCageCodeIn,
            wCurrCode,
            wRolling,
            wWinLoss,
            wTips,
            wSettleAmount,
            wCompSettleAmt,
            wGrpSettleAmt,
            wExtGrpProfitRate
        )
        SELECT egmsd.RowID,
               egmsd.wRefRID,
               egmsd.wCompNo,
               egmsd.wCageCodeIn,
               egmsd.wCurrCode,
               egmsd.wRolling,
               egmsd.wWinLoss,
               egmsd.wTips,
               egmsd.wSettleAmount,
               egmsd.wCompSettleAmt,
               egmsd.wGrpSettleAmt,
               egmsd.wExtGrpProfitRate
        FROM RollsMary.dbo.eGroupMarkerSettleDtl AS egmsd
            INNER JOIN RollsMary.dbo.eGroupMarkerSettle egms
                ON egmsd.wRefRID = egms.RowID
            LEFT JOIN RollsMaryArch.dbo.eGroupMarkerSettleDtl yegmsd
                ON egmsd.RowID = yegmsd.RowID
        WHERE egms.wCurDateTime < @pCutOffDate
              AND wStatus IN ( 'C', 'T' )
              AND yegmsd.RowID IS NULL;


        SET @sTableName = 'eGroupMarkerSettle';

        INSERT INTO RollsMaryArch.dbo.eGroupMarkerSettle
        (
            RowID,
            wCurDateTime,
            wYearMth,
            wLocationGrp,
            wAgentCodeIn,
            wCurrCode,
            wRolling,
            wWinLoss,
            wTips,
            wSettleAmount,
            wCompSettleAmt,
            wGrpSettleAmt,
            wStatus,
            wGuid,
            wRollBackGuid,
            wUpdBy,
            wUpdDt,
            wAuthBy
        )
        SELECT egms.RowID,
               egms.wCurDateTime,
               egms.wYearMth,
               egms.wLocationGrp,
               egms.wAgentCodeIn,
               egms.wCurrCode,
               egms.wRolling,
               egms.wWinLoss,
               egms.wTips,
               egms.wSettleAmount,
               egms.wCompSettleAmt,
               egms.wGrpSettleAmt,
               egms.wStatus,
               egms.wGuid,
               egms.wRollBackGuid,
               egms.wUpdBy,
               egms.wUpdDt,
               egms.wAuthBy
        FROM RollsMary.dbo.eGroupMarkerSettle AS egms
            LEFT JOIN RollsMaryArch.dbo.eGroupMarkerSettle yegms
                ON egms.RowID = yegms.RowID
        WHERE egms.wCurDateTime < @pCutOffDate
              AND egms.wStatus IN ( 'C', 'T' )
              AND yegms.RowID IS NULL;


        SET @sTableName = 'eGroupMarkerSettleDtl';

        DELETE FROM egmsd
        FROM RollsMary.dbo.eGroupMarkerSettleDtl AS egmsd
            INNER JOIN RollsMary.dbo.eGroupMarkerSettle egms
                ON egmsd.wRefRID = egms.RowID
        WHERE egms.wCurDateTime < @pCutOffDate
              AND wStatus IN ( 'C', 'T' );

        SET @sTableName = 'eGroupMarkerSettle';

        DELETE FROM RollsMary.dbo.eGroupMarkerSettle
        WHERE wCurDateTime < @pCutOffDate
              AND wStatus IN ( 'C', 'T' );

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
