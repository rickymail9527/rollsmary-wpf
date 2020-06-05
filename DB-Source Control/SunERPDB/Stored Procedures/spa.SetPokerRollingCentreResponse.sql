SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerRollingCentreResponse]
    @pBatchGuid  VARCHAR(30) = '',
    @pUUID       VARCHAR(30) = '',
    @pRecType    VARCHAR(20) = '', -- FUND_IN, FUND_OUT
    @pAmount     NUMERIC(18, 4) = 0,
    @pIsCheckOut VARCHAR(1) = 'N',
    @pUpdBy      BIGINT = 1000000000,
    @pMainCompNo INT,
    @pTestMode   INT = 0,          -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    ----------result set-----------
    --DECLARE @sResultSet TABLE (
    --  RowID  BIGINT
    --)     
    --SELECT * FROM @sResultSet; RETURN
    ---------end result set--------

    DECLARE @sBeginTranCount     INT         = 0,
            @sRowID              BIGINT      = 0,
            @sNow                DATETIME2   = dbo.fnUTC8Now(),
            @sRollingCentreRefNo VARCHAR(30) = '';

    DECLARE @sXML XML;

    DECLARE @sTmpPokerTranCentre TABLE
    (
        RowID             BIGINT         NOT NULL,
        PokerAgentRollRID BIGINT         NOT NULL,
        AgentCodeIn       VARCHAR(14)    NOT NULL,
        CompNo            INT            NOT NULL,
        CageCodeIn        VARCHAR(14)    NOT NULL,
        CageDate          DATE           NOT NULL,
        CageShift         CHAR(1)        NOT NULL,
        CrtBy             BIGINT         NOT NULL,
        CrtTimestamp      DATETIME2      NOT NULL,
        PokerCentreRID    BIGINT         NOT NULL,
        UUID              VARCHAR(30)    NOT NULL,
        TranRefRID        BIGINT         NOT NULL,
        TranRefNo         VARCHAR(50)    NOT NULL,
        RecStatus         CHAR(1)        NOT NULL,
        RecType           VARCHAR(20)    NOT NULL,
        TranType          VARCHAR(5)     NOT NULL,
        CurrCode          VARCHAR(3)     NOT NULL,
        SettlementRID     BIGINT         NOT NULL,
        Amount            NUMERIC(18, 4) NOT NULL,
        ReqChipBAmt       NUMERIC(18, 4) NOT NULL,
        ReqIOUAmt         NUMERIC(18, 4) NOT NULL,
        ReqCashAmt        NUMERIC(18, 4) NOT NULL,
        ReqNoCommAmt      NUMERIC(18, 4) NOT NULL,
        ChipAmt           NUMERIC(18, 4) NOT NULL,
        SourceType        VARCHAR(15)    NOT NULL,
        HasIVR            CHAR(1)        NOT NULL,
        UpdBy             BIGINT         NOT NULL,
        UpdDT             DATETIME2      NOT NULL,
        RecordState       VARCHAR(1)     NOT NULL
    );

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    SELECT par.RowID,
           par.AgentCodeIn,
           par.AuthAgentCodeIn,
           par.CompNo,
           par.CageCodeIn,
           par.CurrCode,
           par.ChipCode,
           par.FxRate,
           par.CapitalAmt,
           par.ChipAmt,
           par.TableChipAmt,
           par.WinLossAmt,
           par.StartDT,
           par.EndDT,
           par.SysRemark,
           par.SMSRemark,
           par.RecStatus,
           par.RecStage,
           par.UpdBy,
           par.UpdDT,
           par.CompCommRate,
           par.AgentCommRate,
           par.IsOwner,
           par.CrtBy,
           par.CrtTimestamp,
           par.RollingCentreBatchGuid,
           par.RollingCentreRefNo
    INTO #sTmpPokerAgentRoll
    FROM dbo.PokerAgentRoll AS par
    WHERE par.RollingCentreBatchGuid = @pBatchGuid
          AND par.RecStatus = 'A';

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        IF NOT EXISTS (SELECT 1 FROM #sTmpPokerAgentRoll AS stpar)
        BEGIN
            SET @pErrCode = 999;
            SET @pErrMsg = 'PokerAgentRoll is not exists';
            RAISERROR(@pErrMsg, 16, 1);
        END;

        -- Write PokerCentre
        BEGIN
            EXEC spa.GetRowID @pMainCompNo, 'PokerTranCentre', @sRowID OUTPUT;

            INSERT INTO @sTmpPokerTranCentre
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
            SELECT @sRowID,
                   par.RowID       AS PokerAgentRollRID,
                   par.AgentCodeIn AS AgentCodeIn,
                   par.CompNo,
                   par.CageCodeIn,
                   ISNULL(cs.wDate, @sNow),
                   ISNULL(cs.wShift, 1),
                   @pUpdBy,
                   @sNow,
                   0,
                   '',
                   0,
                   '',
                   'T',
                   @pRecType,
                   '',
                   par.CurrCode,
                   0,
                   ISNULL(@pAmount, 0),
                   0,
                   0,
                   0,
				   0,
                   ISNULL(@pAmount, 0),
                   '',
                   'N',
                   @pUpdBy,
                   @sNow,
                   'I'
            FROM #sTmpPokerAgentRoll           AS par
            LEFT JOIN RollsMary.dbo.eCompShift AS cs (NOLOCK)
                ON cs.wCompNo = par.CompNo
                   AND cs.wCageCodeIn = par.CageCodeIn
                   AND cs.wComplete = 0;

            IF (@pRecType = 'FUND_IN')
            BEGIN
                -- Cash/Chip B
                INSERT INTO @sTmpPokerTranCentre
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
                SELECT 0,
                       par.RowID       AS PokerAgentRollRID,
                       par.AgentCodeIn AS AgentCodeIn,
                       par.CompNo,
                       par.CageCodeIn,
                       ISNULL(cs.wDate, @sNow),
                       ISNULL(cs.wShift, 1),
                       @pUpdBy,
                       @sNow,
                       @sRowID,
                       @pUUID,
                       0,
                       '',
                       'T',
                       'ECHIP_B',
                       'CR',
                       par.CurrCode,
                       0,
                       ISNULL(@pAmount, 0) * parr.Ratio,
                       0,
                       0,
                       0,
                       0,
                       0,
                       '',
                       'N',
                       @pUpdBy,
                       @sNow,
                       'I'
                FROM #sTmpPokerAgentRoll                   AS par
                INNER JOIN RollsMary.dbo.eRollingCentreDtl AS ercd
                    ON ercd.wBatchGuid = @pBatchGuid
                       AND ercd.wGuid = @pUUID
                       AND ercd.wType = 'BUY_POKER'
                       AND ercd.wStatus = 'S'
                INNER JOIN dbo.PokerAgentRollRatio         AS parr
                    ON parr.PokerAgentRollRID = par.RowID
                       AND parr.RollTypeCode = 'C'
                       AND parr.Ratio > 0
                LEFT JOIN RollsMary.dbo.eCompShift         AS cs (NOLOCK)
                    ON cs.wCompNo = par.CompNo
                       AND cs.wCageCodeIn = par.CageCodeIn
                       AND cs.wComplete = 0;

                -- IOU
                INSERT INTO @sTmpPokerTranCentre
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
                SELECT 0,
                       par.RowID       AS PokerAgentRollRID,
                       par.AgentCodeIn AS AgentCodeIn,
                       par.CompNo,
                       par.CageCodeIn,
                       ISNULL(cs.wDate, @sNow),
                       ISNULL(cs.wShift, 1),
                       @pUpdBy,
                       @sNow,
                       @sRowID,
                       @pUUID,
                       0,
                       '',
                       'T',
                       'EIOU',
                       'PO',
                       par.CurrCode,
                       0,
                       ISNULL(@pAmount, 0) * parr.Ratio,
                       0,
                       0,
                       0,
                       0,
                       0,
                       '',
                       'N',
                       @pUpdBy,
                       @sNow,
                       'I'
                FROM #sTmpPokerAgentRoll                   AS par
                INNER JOIN RollsMary.dbo.eRollingCentreDtl AS ercd
                    ON ercd.wBatchGuid = @pBatchGuid
                       AND ercd.wGuid = @pUUID
                       AND ercd.wType = 'BUY_POKER'
                       AND ercd.wStatus = 'S'
                INNER JOIN dbo.PokerAgentRollRatio         AS parr
                    ON parr.PokerAgentRollRID = par.RowID
                       AND parr.RollTypeCode = 'I'
                       AND parr.Ratio > 0
                LEFT JOIN RollsMary.dbo.eCompShift         AS cs (NOLOCK)
                    ON cs.wCompNo = par.CompNo
                       AND cs.wCageCodeIn = par.CageCodeIn
                       AND cs.wComplete = 0;
            END;

            SET @sXML =
            (
                SELECT *
                FROM @sTmpPokerTranCentre AS stptc
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF (@sXML IS NULL)
            BEGIN
                SET @pErrCode = 888;
                RAISERROR(N'找不到相關記錄', 16, 1);
            END;

            EXEC spa.SetPokerTranCentre @pXML = @sXML,
                                        @pMainCompNo = @pMainCompNo,
                                        @pTestMode = 0,
                                        @pNonceToken = '',
                                        @pErrCode = @pErrCode OUTPUT,
                                        @pErrMsg = @pErrMsg OUTPUT;

            IF @pErrCode <> 0
            BEGIN
                PRINT @pErrMsg;
                RAISERROR(@pErrMsg, 16, 1);
            END;

            SET @sRowID = 0;
            SET @sXML = NULL;
        END;

        BEGIN -- 玩家加彩/退碼 SetPokerTranAgent
            SET @sXML =
            (
                SELECT par.RowID,
                       par.AgentCodeIn,
                       par.AuthAgentCodeIn,
                       par.CompNo,
                       par.CageCodeIn,
                       par.CurrCode,
                       par.ChipCode,
                       par.FxRate,
                       --IIF(@pRecType = 'FUND_IN', par.CapitalAmt + @pAmount, IIF(@pIsCheckOut = 'Y', par.CapitalAmt, par.CapitalAmt - @pAmount)) AS CapitalAmt,
                       par.CapitalAmt,
                       par.ChipAmt,
                       par.TableChipAmt,
                       par.WinLossAmt,
                       IIF(@pRecType = 'FUND_IN' AND par.StartDT IS NULL, @sNow, par.StartDT) AS StartDT,
                       IIF(@pIsCheckOut = 'Y', @sNow, par.EndDT)                              AS EndDT,
                       par.SysRemark,
                       par.SMSRemark,
                       IIF(@pIsCheckOut = 'Y', 'T', par.RecStatus)                            AS RecStatus,
                       IIF(@pIsCheckOut = 'Y', 'TERM', 'ACTIVE')                              AS RecStage,
                       @pUpdBy                                                                AS UpdBy,
                       par.UpdDT,
                       par.CompCommRate,
                       par.AgentCommRate,
                       par.IsOwner,
                       par.CrtBy,
                       par.CrtTimestamp,
                       par.RollingCentreBatchGuid,
                       par.RollingCentreRefNo,
                       'U'                                                                    AS RecordState
                FROM #sTmpPokerAgentRoll AS par
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            IF (@sXML IS NULL)
            BEGIN
                SET @pErrCode = 888;
                RAISERROR(N'找不到相關記錄 PokerAgentRoll', 16, 1);
            END;

            EXEC spa.SetPokerAgentRoll @pXML = @sXML,
                                       @pMainCompNo = @pMainCompNo,
                                       @pTestMode = 0,
                                       @pNonceToken = '',
                                       @pErrCode = @pErrCode OUTPUT,
                                       @pErrMsg = @pErrMsg OUTPUT;

            IF @pErrCode <> 0
            BEGIN
                PRINT @pErrMsg;
                RAISERROR(@pErrMsg, 16, 1);
            END;
        END;
        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerTranCentre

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
        SET @pErrMsg = 'SetPokerRollingCentreResponse: ' + CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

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
    --ELSE
    --THROW;
    END CATCH;



END;




























GO
