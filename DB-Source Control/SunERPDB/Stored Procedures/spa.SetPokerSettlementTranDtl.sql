SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerSettlementTranDtl]
    @pXML        XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE @sThisTableName VARCHAR(50) = 'PokerSettlementTranDtl', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @vDataSet_SetPokerSettlementTranDtl TABLE
    (
        RowNum                 BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID                  BIGINT,
        PokerSettlementTranRID BIGINT,
        PokerTranRID           BIGINT,
        PokerTranRefNo         VARCHAR(20),
        AgentCodeIn            VARCHAR(14),
        SettleType             VARCHAR(10),
        PokerTranAgentRID      BIGINT,
        PokerInsTranRID        BIGINT,
        Amount                 NUMERIC(18, 4),
        CrtBy                  BIGINT,
        CrtTimestamp           DATETIME2(7),
        UpdBy                  BIGINT,
        UpdDT                  DATETIME2(7),
        RecordState            VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerSettlementTranDtl
    (
        RowID,
        PokerSettlementTranRID,
        PokerTranRID,
        PokerTranRefNo,
        AgentCodeIn,
        SettleType,
        PokerTranAgentRID,
        PokerInsTranRID,
        Amount,
        CrtBy,
        CrtTimestamp,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT T.tmp.value('@RowID', 'BIGINT')                  AS RowID,
           T.tmp.value('@PokerSettlementTranRID', 'BIGINT') AS PokerSettlementTranRID,
           T.tmp.value('@PokerTranRID', 'BIGINT')           AS PokerTranRID,
           T.tmp.value('@PokerTranRefNo', 'VARCHAR(20)')    AS PokerTranRefNo,
           T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')       AS AgentCodeIn,
           T.tmp.value('@SettleType', 'VARCHAR(10)')        AS SettleType,
           T.tmp.value('@PokerTranAgentRID', 'BIGINT')      AS PokerTranAgentRID,
           T.tmp.value('@PokerInsTranRID', 'BIGINT')        AS PokerInsTranRID,
           T.tmp.value('@Amount', 'NUMERIC(18, 4)')         AS Amount,
           T.tmp.value('@CrtBy', 'BIGINT')                  AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'DATETIME2(7)')     AS CrtTimestamp,
           T.tmp.value('@UpdBy', 'BIGINT')                  AS UpdBy,
           T.tmp.value('@UpdDT', 'DATETIME2(7)')            AS UpdDT,
           T.tmp.value('@RecordState', 'VARCHAR(1)')        AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <=
              (
                  SELECT COUNT(*) FROM @vDataSet_SetPokerSettlementTranDtl
              )
              )
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerSettlementTranDtl
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;

                INSERT INTO dbo.PokerSettlementTranDtl
                (
                    RowID,
             --       PokerSettlementTranRID,
                    PokerTranRID,
                    PokerTranRefNo,
                    AgentCodeIn,
                    SettleType,
                    PokerTranAgentRID,
                    PokerInsTranRID,
                    Amount,
                    CrtBy,
                    CrtTimestamp,
                    UpdBy,
                    UpdDT
                )
                SELECT @sRowID,
                    --   PokerSettlementTranRID,
                       PokerTranRID,
                       PokerTranRefNo,
                       AgentCodeIn,
                       SettleType,
                       PokerTranAgentRID,
                       PokerInsTranRID,
                       Amount,
                       CrtBy,
                       @sNow AS CrtTimestamp,
                       UpdBy,
                       @sNow AS UpdDT
                FROM @vDataSet_SetPokerSettlementTranDtl
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerSettlementTranDtl
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerSettlementTranDtl
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET-- pn.PokerSettlementTranRID = tmp.PokerSettlementTranRID,
                    pn.PokerTranRID = tmp.PokerTranRID,
                    pn.PokerTranRefNo = tmp.PokerTranRefNo,
                    pn.AgentCodeIn = tmp.AgentCodeIn,
                    pn.SettleType = tmp.SettleType,
                    pn.PokerTranAgentRID = tmp.PokerTranAgentRID,
                    pn.PokerInsTranRID = tmp.PokerInsTranRID,
                    pn.Amount = tmp.Amount,
					pn.UpdBy = tmp.UpdBy,
					pn.UpdDT = @sNow
                FROM dbo.PokerSettlementTranDtl                AS pn
                INNER JOIN @vDataSet_SetPokerSettlementTranDtl AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND tmp.RowID = pn.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerSettlementTranDtl
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN
                SET @pErrCode = 1;
                RAISERROR('Deleted operation is not allowed', 16, 1);
            END;

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerSettlementTranDtl

        IF @sBeginTranCount = 0
           AND @@trancount > 0
        BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END;

    END TRY
    BEGIN CATCH
        DECLARE @sErrorNum INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate INT,
                @sProcedureName VARCHAR(100),
                @sRtnCodeLog INT,
                @sErrMessageLog NVARCHAR(4000);

        SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);

        IF ISNULL(@pErrCode, 0) = 0
        BEGIN
            SET @pErrCode = 999;
        END;
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

        IF @sBeginTranCount = 0
        BEGIN
            IF @xstate <> 0
                ROLLBACK;

            -- Write Log
            EXEC spa.WriteErrorLog @pMainCompNo,
                                   @pMainCompNo,
                                   'DB',
                                   'ERROR',
                                   @sProcedureName,
                                   @pErrMsg,
                                   @sRtnCodeLog OUTPUT,
                                   @sErrMessageLog OUTPUT;
        END;
        ELSE
            THROW;
    END CATCH;



END;



GO
