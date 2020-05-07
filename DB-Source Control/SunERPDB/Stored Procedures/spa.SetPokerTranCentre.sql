SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerTranCentre]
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
    DECLARE @sThisTableName  VARCHAR(50) = 'PokerTranCentre', -- For RowID
            @sBeginTranCount INT         = 0,
            @sRowID          BIGINT      = 0,
            @sLoopStart      INT         = 1,
            @sNow            DATETIME2   = dbo.fnUTC8Now();

    DECLARE @vDataSet_SetPokerCentre TABLE
    (
        RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
        RowID             BIGINT,
        PokerAgentRollRID BIGINT,
        AgentCodeIn       VARCHAR(14),
        CompNo            INT,
        CageCodeIn        VARCHAR(14),
        CageDate          DATE,
        CageShift         CHAR(1),
        CrtBy             BIGINT,
        CrtTimestamp      DATETIME2(7),
        PokerCentreRID    BIGINT,
        UUID              VARCHAR(30),
        TranRefRID        BIGINT,
        TranRefNo         VARCHAR(50),
        RecStatus         VARCHAR(10),
        RecType           VARCHAR(20),
        TranType          VARCHAR(5),
        CurrCode          VARCHAR(3),
        SettlementRID     BIGINT,
        Amount            NUMERIC(18, 4),
        ReqChipBAmt       NUMERIC(18, 4),
        ReqIOUAmt         NUMERIC(18, 4),
        ReqCashAmt        NUMERIC(18, 4),
        ReqNoCommAmt      NUMERIC(18, 4),
        ChipAmt           NUMERIC(18, 4),
        SourceType        VARCHAR(15),
        HasIVR            CHAR(1),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerCentre
    (
        RowID,
        PokerAgentRollRID,
        AgentCodeIn,
        CompNo,
        CageCodeIn,
        CageDate,
        CageShift,
        CrtBy,
        CrtTimestamp,
        PokerCentreRID,
        UUID,
        TranRefRID,
        TranRefNo,
        RecStatus,
        RecType,
        TranType,
        CurrCode,
        SettlementRID,
        Amount,
        ReqChipBAmt,
        ReqIOUAmt,
        ReqCashAmt,
        ReqNoCommAmt,
        ChipAmt,
        SourceType,
        HasIVR,
        UpdBy,
        UpdDT,
        RecordState
    )
    SELECT T.tmp.value('@RowID', 'bigint')                AS RowID,
           T.tmp.value('@PokerAgentRollRID', 'bigint')    AS PokerAgentRollRID,
           T.tmp.value('@AgentCodeIn', 'varchar(14)')     AS AgentCodeIn,
           T.tmp.value('@CompNo', 'int')                  AS CompNo,
           T.tmp.value('@CageCodeIn', 'varchar(14)')      AS CageCodeIn,
           T.tmp.value('@CageDate', 'date')               AS CageDate,
           T.tmp.value('@CageShift', 'char(1)')           AS CageShift,
           T.tmp.value('@CrtBy', 'bigint')                AS CrtBy,
           T.tmp.value('@CrtTimestamp', 'datetime2(7)')   AS CrtTimestamp,
           T.tmp.value('@PokerCentreRID', 'bigint')       AS PokerCentreRID,
           T.tmp.value('@UUID', 'varchar(30)')            AS UUID,
           T.tmp.value('@TranRefRID', 'bigint')           AS TranRefRID,
           T.tmp.value('@TranRefNo', 'varchar(50)')       AS TranRefNo,
           T.tmp.value('@RecStatus', 'varchar(10)')       AS RecStatus,
           T.tmp.value('@RecType', 'varchar(20)')         AS RecType,
           T.tmp.value('@TranType', 'varchar(5)')         AS TranType,
           T.tmp.value('@CurrCode', 'varchar(3)')         AS CurrCode,
           T.tmp.value('@SettlementRID', 'bigint')        AS SettlementRID,
           T.tmp.value('@Amount', 'numeric(18, 4)')       AS Amount,
           T.tmp.value('@ReqChipBAmt', 'numeric(18, 4)')  AS ReqChipBAmt,
           T.tmp.value('@ReqIOUAmt', 'numeric(18, 4)')    AS ReqIOUAmt,
           T.tmp.value('@ReqCashAmt', 'numeric(18, 4)')   AS ReqCashAmt,
           T.tmp.value('@ReqNoCommAmt', 'numeric(18, 4)') AS ReqNoCommAmt,
           T.tmp.value('@ChipAmt', 'numeric(18, 4)')      AS ChipAmt,
           T.tmp.value('@SourceType', 'varchar(15)')      AS SourceType,
           T.tmp.value('@HasIVR', 'char(1)')              AS HasIVR,
           T.tmp.value('@UpdBy', 'bigint')                AS UpdBy,
           T.tmp.value('@UpdDT', 'datetime2(7)')          AS UpdDT,
           T.tmp.value('@RecordState', 'VARCHAR(1)')      AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        --SELECT * FROM @vDataSet_SetPokerCentre

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerCentre))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerCentre
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
                IF
                (
                    SELECT ISNULL(RowID, 0)
                    FROM @vDataSet_SetPokerCentre
                    WHERE RowNum = @sLoopStart
                ) = 0
                BEGIN
                    EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;
                END;
                ELSE
                BEGIN
                    SELECT @sRowID = RowID
                    FROM @vDataSet_SetPokerCentre
                    WHERE RowNum = @sLoopStart;
                END;

				IF EXISTS
				(
					SELECT 1
					FROM @vDataSet_SetPokerCentre AS d
					INNER JOIN dbo.PokerCentre    AS pc
						ON pc.PokerAgentRollRID = d.PokerAgentRollRID
						   AND pc.RecType = d.RecType
					WHERE d.RowNum = @sLoopStart
						  AND d.RecType = 'FUND_IN'
						  AND pc.RecStatus = 'A'
						  AND d.ChipAmt > 0
				)
				BEGIN
					SET @pErrCode = 999;
					SET @pErrMsg = N'已有出碼要求記錄';
					RAISERROR(@pErrMsg, 16, 1);
				END;

                INSERT INTO dbo.PokerCentre
                (
                    RowID,
                    PokerAgentRollRID,
                    AgentCodeIn,
                    CompNo,
                    CageCodeIn,
                    CageDate,
                    CageShift,
                    CrtBy,
                    CrtTimestamp,
                    PokerCentreRID,
                    UUID,
                    TranRefRID,
                    TranRefNo,
                    RecStatus,
                    RecType,
                    TranType,
                    CurrCode,
                    SettlementRID,
                    Amount,
                    ReqChipBAmt,
                    ReqIOUAmt,
                    ReqCashAmt,
                    ReqNoCommAmt,
                    ChipAmt,
                    SourceType,
                    HasIVR,
                    UpdBy,
                    UpdDT
                )
                SELECT @sRowID,
                       ptc.PokerAgentRollRID,
                       ptc.AgentCodeIn,
                       ISNULL(ptc.CompNo, 0),
                       ISNULL(ptc.CageCodeIn, ''),
                       ISNULL(cs.wDate, @sNow),
                       ISNULL(cs.wShift, '1'),
                       ptc.CrtBy,
                       @sNow  AS CrtTimestamp,
                       ptc.PokerCentreRID,
                       ptc.UUID,
                       ptc.TranRefRID,
                       ptc.TranRefNo,
                       ptc.RecStatus,
                       ptc.RecType,
                       ptc.TranType,
                       ISNULL(ptc.CurrCode, ''),
                       ptc.SettlementRID,
                       ptc.Amount,
                       ptc.ReqChipBAmt,
                       ptc.ReqIOUAmt,
                       ptc.ReqCashAmt,
					   ISNULL(ptc.ReqNoCommAmt, 0),
                       ptc.ChipAmt,
                       ptc.SourceType,
                       ptc.HasIVR,
                       ptc.UpdBy,
                       @sNow  AS UpdDT
                FROM @vDataSet_SetPokerCentre      AS ptc
                LEFT JOIN RollsMary.dbo.eCompShift AS cs (NOLOCK)
                    ON ptc.CompNo = cs.wCompNo
                       AND cs.wCageCodeIn = ptc.CageCodeIn
                       AND cs.wComplete = 0
                WHERE ptc.RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerCentre
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerCentre
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN

                UPDATE pn
                SET pn.PokerAgentRollRID = tmp.PokerAgentRollRID,
                    pn.AgentCodeIn = tmp.AgentCodeIn,
                    pn.CompNo = tmp.CompNo,
                    pn.CageCodeIn = tmp.CageCodeIn,
                    pn.CageDate = tmp.CageDate,
                    pn.CageShift = tmp.CageShift,
                    pn.PokerCentreRID = tmp.PokerCentreRID,
                    pn.UUID = tmp.UUID,
                    pn.TranRefRID = tmp.TranRefRID,
                    pn.TranRefNo = tmp.TranRefNo,
                    pn.RecStatus = tmp.RecStatus,
                    pn.RecType = tmp.RecType,
                    pn.TranType = tmp.TranType,
                    pn.CurrCode = tmp.CurrCode,
                    pn.SettlementRID = tmp.SettlementRID,
                    pn.Amount = tmp.Amount,
                    pn.ReqChipBAmt = tmp.ReqChipBAmt,
                    pn.ReqIOUAmt = tmp.ReqIOUAmt,
                    pn.ReqCashAmt = tmp.ReqCashAmt,
					pn.ReqNoCommAmt = ISNULL(tmp.ReqNoCommAmt, 0),
                    pn.ChipAmt = tmp.ChipAmt,
                    pn.SourceType = tmp.SourceType,
                    pn.HasIVR = tmp.HasIVR,
                    pn.UpdBy = tmp.UpdBy,
                    pn.UpdDT = @sNow
                FROM dbo.PokerCentre                AS pn
                INNER JOIN @vDataSet_SetPokerCentre AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;

            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerCentre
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
        --      	@vDataSet_SetPokerCentre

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
        DECLARE @sErrorNum          INT,
                @sCatchErrorMessage NVARCHAR(4000),
                @xstate             INT,
                @sProcedureName     VARCHAR(100),
                @sRtnCodeLog        INT,
                @sErrMessageLog     NVARCHAR(4000);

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
