SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO






CREATE PROCEDURE [arch].[ExecuteArchLimoOrder]
    /*
		eLimoOrder
		eLimoOrderDtl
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

    PRINT 'eLimoOrder, eLimoOrderDtl';

    SET @pErrCode = 0;
    SET @pErrMsg = '';

    -- Insert statements for procedure here
    BEGIN TRY
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sTableName = 'eLimoOrderDtl';



        INSERT INTO RollsMaryArch.dbo.eLimoOrderDtl
        (
            RowID,
            wLimoOrderRid,
            wOrderID,
            wCheckpointTitle,
            wArrivedSeqNo,
            wCreateDateTime,
            wUpdDt,
            wUpdBy
        )
        SELECT elod.RowID,
               elod.wLimoOrderRid,
               elod.wOrderID,
               elod.wCheckpointTitle,
               elod.wArrivedSeqNo,
               elod.wCreateDateTime,
               elod.wUpdDt,
               elod.wUpdBy
        FROM RollsMary.dbo.eLimoOrderDtl AS elod
            INNER JOIN RollsMary.dbo.eLimoOrder elo
                ON elod.wLimoOrderRid = elo.RowID
            LEFT JOIN RollsMaryArch.dbo.eLimoOrderDtl yelod
                ON elod.RowID = yelod.RowID
        WHERE elo.wEndDate < @pCutOffDate
              AND yelod.RowID IS NULL
              AND elo.wStatus IN ( 'COMPLETED', 'FAILED' );


        SET @sTableName = 'eLimoOrder';

        INSERT INTO RollsMaryArch.dbo.eLimoOrder
        (
            RowID,
            wOrderID,
            wAgentCodeIn,
            wServiceTime,
            wStartDate,
            wEndDate,
            wPlateNo,
            wDomainCd,
            wPassengerLst,
            wNumPassengers,
            wStatus,
            wCreateDateTime,
            wUpdDt,
            wUpdBy
        )
        SELECT elo.RowID,
               elo.wOrderID,
               elo.wAgentCodeIn,
               elo.wServiceTime,
               elo.wStartDate,
               elo.wEndDate,
               elo.wPlateNo,
               elo.wDomainCd,
               elo.wPassengerLst,
               elo.wNumPassengers,
               elo.wStatus,
               elo.wCreateDateTime,
               elo.wUpdDt,
               elo.wUpdBy
        FROM RollsMary.dbo.eLimoOrder elo
            LEFT JOIN RollsMaryArch.dbo.eLimoOrder yelo
                ON elo.RowID = yelo.RowID
        WHERE elo.wEndDate < @pCutOffDate
              AND elo.wStatus IN ( 'COMPLETED', 'FAILED' )
              AND yelo.RowID IS NULL;

        SET @sTableName = 'eLimoOrderDtl';

        DELETE FROM elod
        FROM RollsMary.dbo.eLimoOrderDtl AS elod
            INNER JOIN RollsMary.dbo.eLimoOrder elo
                ON elod.wLimoOrderRid = elo.RowID
        WHERE elo.wEndDate < @pCutOffDate
              AND elo.wStatus IN ( 'COMPLETED', 'FAILED' );

        SET @sTableName = 'eLimoOrder';

        DELETE FROM RollsMary.dbo.eLimoOrder
        WHERE wEndDate < @pCutOffDate
              AND wStatus IN ( 'COMPLETED', 'FAILED' );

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
