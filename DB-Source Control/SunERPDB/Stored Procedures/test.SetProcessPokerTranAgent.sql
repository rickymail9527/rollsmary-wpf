SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [test].[SetProcessPokerTranAgent]
(
    @pPokerTranRID BIGINT = 0,
    @pPokaiAppRID VARCHAR(36) = '',
    @pTableRID BIGINT = 0,
    @pRecStage VARCHAR(10),
    @pPokerTranAgentXML XML,
    @pChipAmtLstXML XML,
    @pLeaveAmtLstXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    -- for dbml
    --SELECT 0 AS RowID
    --RETURN;

    IF ISNULL(@pPokerTranRID, 0) = 0
    BEGIN;

        WITH ctePokerTran
        AS (SELECT ROW_NUMBER() OVER (PARTITION BY TableRID ORDER BY StartDT DESC) AS RowNum,
                   RowID
            FROM dbo.PokerTran
            WHERE RecStage = 'OPEN'
                  AND TableRID = @pTableRID
                  AND RecStatus = 'A')
        SELECT @pPokerTranRID = pt.RowID
        FROM dbo.PokerTran AS pt
            INNER JOIN ctePokerTran
                ON ctePokerTran.RowID = pt.RowID
                   AND ctePokerTran.RowNum = 1
        WHERE (
                  TableRID = @pTableRID
                  AND pt.RecStage = 'OPEN'
                  AND pt.RecStatus = 'A'
                  OR @pTableRID = 0
              )
              AND
              (
                  PokaiAppRID = @pPokaiAppRID
                  OR ISNULL(@pPokaiAppRID, '') = ''
              );
    END;

    IF ISNULL(@pPokaiAppRID, '') = ''
    BEGIN;

        WITH ctePokerTran
        AS (SELECT ROW_NUMBER() OVER (PARTITION BY TableRID ORDER BY StartDT DESC) AS RowNum,
                   RowID
            FROM dbo.PokerTran
            WHERE RecStage = 'OPEN'
                  AND TableRID = @pTableRID
                  AND RecStatus = 'A')
        SELECT @pPokaiAppRID = pt.PokaiAppRID
        FROM dbo.PokerTran AS pt
            INNER JOIN ctePokerTran
                ON ctePokerTran.RowID = pt.RowID
                   AND ctePokerTran.RowNum = 1
        WHERE (
                  TableRID = @pTableRID
                  AND pt.RecStage = 'OPEN'
                  AND pt.RecStatus = 'A'
                  OR @pTableRID = 0
              )
              AND
              (
                  pt.RowID = @pPokerTranRID
                  OR ISNULL(@pPokerTranRID, 0) = 0
              );
    END;
    IF ISNULL(@pTableRID, 0) = 0
    BEGIN
        --	SET @pTableRID=
        SELECT @pTableRID = pt.TableRID
        FROM dbo.PokerTran AS pt
        WHERE (
                  pt.RowID = @pPokerTranRID
                  OR @pPokerTranRID = 0
              )
              AND
              (
                  pt.PokaiAppRID = ISNULL(@pPokaiAppRID, '')
                  OR ISNULL(@pPokaiAppRID, '') = ''
              );
    END;


    --	 SELECT @pPokaiAppRID,@pPokerTranRID,@pTableRID



    DECLARE @sThisTableName VARCHAR(50), -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sAgentCodeIn VARCHAR(14),
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
            @sNewPokerTranAgentRoll BIT,
            @sPokerTranRefNo VARCHAR(20),
            @sCompCommRate NUMERIC(18, 4),
            @sAgentCommRate NUMERIC(18, 4),
            @sPokerTranAgentRollRID BIGINT,
            @sPokerAgentRollRID BIGINT,
            @sChipAmtLstMaxSeqNo INT,
            @sLeaveAmtLstMaxSeqNo INT,
            @sUpdBy BIGINT,
            @sUpdDT DATETIME2(7),
            @sPokerTranAgent AS XML,
            @sPokerAgentRoll AS XML,
            @sPokerTranCapital AS XML,
            @sPokerCentreXML XML,
            @sPokerTranAgentRoll XML,
            @sPokerAgentRollCapital XML,
            @sPokerReserve XML,
            @sCurrRow INT = 0,
            @sPokerTranCapitalRID BIGINT,
            @sPokerTranAgentRecstage_org VARCHAR(10);


    DECLARE @vDataSet_SetPokerTranAgentRoll TABLE
    (
        RowNum BIGINT,
        RowID BIGINT,
        PokerTranRID BIGINT,
        PokerAgentRollRID BIGINT,
        AgentCodeIn VARCHAR(14),
        SeatID INT,
        SeatType VARCHAR(5),
        RecStatus CHAR(1),
        StartDT DATETIME2(7),
        EndDT DATETIME2(7),
        ChipAmt NUMERIC(18, 4),
        TableChipAmt NUMERIC(18, 4),
        WinLossAmt NUMERIC(18, 4),
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
        RecordState VARCHAR(1)
    );

    DECLARE @vDataSet_SetPokerAgentRoll TABLE
    (
        RowNum BIGINT,
        RowID BIGINT,
        AgentCodeIn VARCHAR(14),
        AuthAgentCodeIn VARCHAR(14),
        CompNo INT,
        CageCodeIn VARCHAR(14),
        CurrCode VARCHAR(3),
        ChipCode VARCHAR(10),
        FxRate NUMERIC(12, 6),
        CapitalAmt NUMERIC(18, 4),
        ChipAmt NUMERIC(18, 4),
        TableChipAmt NUMERIC(18, 4),
        WinLossAmt NUMERIC(18, 4),
        StartDT DATETIME2(7),
        EndDT DATETIME2(7),
        SysRemark NVARCHAR(200),
        SMSRemark NVARCHAR(200),
        RecStatus CHAR(1),
        RecStage VARCHAR(10),
        CompCommRate NUMERIC(18, 4),
        AgentCommRate NUMERIC(18, 4),
        IsOwner CHAR(1),
        CrtBy BIGINT,
        CrtTimestamp DATETIME2(7),
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
        RecordState VARCHAR(1)
    );

    DECLARE @vDataSet_SetPokerAgentRollCapital TABLE
    (
        RowNum INT,
        RowID BIGINT,
        PokerAgentRollRID BIGINT,
        PokerTranAgentRollRID BIGINT,
        SeqNo INT,
        CrtTimestamp DATETIME2(7),
        RecType VARCHAR(10),
        LeaveAction VARCHAR(10),
        Amt NUMERIC(18, 4),
        AmtType VARCHAR(10),
        IsAddCapital CHAR(1),
        RecStatus CHAR(1),
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
        VoidBy BIGINT,
        VoidDT DATETIME2(7),
        RecordState VARCHAR(1)
    );

    CREATE TABLE #tmpPokerCentre
    (
        RowID BIGINT,
        PokerAgentRollRID BIGINT,
        AgentCodeIn VARCHAR(14),
        CompNo INT,
        CageCodeIn VARCHAR(14),
        CageDate DATE,
        CageShift CHAR(1),
        CrtBy BIGINT,
        CrtTimestamp DATETIME2(7),
        PokerCentreRID BIGINT,
        UUID VARCHAR(30),
        TranRefRID BIGINT,
        TranRefNo VARCHAR(50),
        RecStatus VARCHAR(10),
        RecType VARCHAR(20),
        TranType VARCHAR(5),
        CurrCode VARCHAR(3),
        SettlementRID BIGINT,
        Amount NUMERIC(18, 4),
        ReqChipBAmt NUMERIC(18, 4),
        ReqIOUAmt NUMERIC(18, 4),
        ReqCashAmt NUMERIC(18, 4),
        ChipAmt NUMERIC(18, 4),
        SourceType VARCHAR(15),
        HasIVR CHAR(1),
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
        RecordState VARCHAR(1)
    );
    DECLARE @vDataSet_SetPokerReserve TABLE
    (
        PokerReserveRID BIGINT,
        GameType VARCHAR(15),
        PokerAgentRollRID BIGINT,
        AgentCodeIn VARCHAR(14),
        CompNo INT,
        CageCodeIn VARCHAR(14),
        PokerTranRID BIGINT,
        PokerDate DATE,
        ReservedDT DATETIME2(7),
        ReservedCount INT,
        RecStage VARCHAR(10),
        CrtTimestamp DATETIME2(7),
        CrtBy BIGINT,
        UpdBy BIGINT,
        UptDT DATETIME2(7),
        RecordState VARCHAR(1)
    );

    CREATE TABLE #tempPokerAgentRoll
    (
        PokerTranAgentRollRID BIGINT,
        PokerAgentRollRID BIGINT,
        AgentCodeIn VARCHAR(14),
        AuthAgentCodeIn VARCHAR(14),
        CompNo INT,
        CageCodeIn VARCHAR(14),
        SeatID INT,
        SeatType VARCHAR(5),
        SysRemark NVARCHAR(200),
        SMSRemark NVARCHAR(200),
        RecStage VARCHAR(10),
        PokerTranAgentRollStatus VARCHAR(1),
        CapitalAmt NUMERIC(18, 4),
        ChipAmt NUMERIC(18, 4),
        TableChipAmt NUMERIC(18, 4),
        WinLossAmt NUMERIC(18, 4),
        StartDT DATETIME2(7),
        EndDT DATETIME2(7),
        IsOwner CHAR(1),
        UpdBy BIGINT,
        UpdDT DATETIME2(7),
    );
    CREATE TABLE #tempChipAmtList
    (
        PokerAgentRollCapitalRID BIGINT,
        SeqNo INT,
        CrtDate DATE,
        LeaveAction VARCHAR(10),
        Amt NUMERIC(18, 4),
        AmtType VARCHAR(10),
        VoidBy BIGINT,
        VoidDT DATETIME2(7),
        RecordState VARCHAR(1)
    );
    CREATE TABLE #tempLeaveAmtList
    (
        PokerAgentRollCapitalRID BIGINT,
        SeqNo INT,
        CrtDate DATE,
        LeaveAction VARCHAR(10),
        Amt NUMERIC(18, 4),
        AmtType VARCHAR(10),
        VoidBy BIGINT,
        VoidDT DATETIME2(7),
        RecordState VARCHAR(1)
    );
    IF @pPokerTranAgentXML IS NOT NULL
    BEGIN

        INSERT INTO #tempPokerAgentRoll
        (
            PokerTranAgentRollRID,
            PokerAgentRollRID,
            AgentCodeIn,
            AuthAgentCodeIn,
            CompNo,
            CageCodeIn,
            SeatID,
            SeatType,
            SysRemark,
            SMSRemark,
            RecStage,
            PokerTranAgentRollStatus,
            StartDT,
            EndDT,
            UpdBy,
            UpdDT
        )
        SELECT T.tmp.value('@PokerTranAgentRollRID', 'BIGINT') AS PokerTranAgentRollRID,
               T.tmp.value('@PokerAgentRollRID', 'BIGINT') AS PokerAgentRollRID,
               T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') AS AgentCodeIn,
               T.tmp.value('@AuthAgentCodeIn', 'VARCHAR(14)') AS AuthAgentCodeIn,
               T.tmp.value('@CompNo', 'int') AS CompNo,
               T.tmp.value('@CageCodeIn', 'VARCHAR(14)') AS CageCodeIn,
               T.tmp.value('@SeatID', 'INT') AS SeatID,
               T.tmp.value('@SeatType', 'nvarchar(200)') AS SeatType,
               T.tmp.value('@SysRemark', 'nvarchar(200)') AS SysRemark,
               T.tmp.value('@SMSRemark', 'nvarchar(200)') AS SMSRemark,
               T.tmp.value('@RecStage', 'VARCHAR(10)') AS RecStage,
               T.tmp.value('@PokerTranAgentRollStatus', 'VARCHAR(1)') AS PokerTranAgentRollStatus,
               T.tmp.value('@StartDT', 'datetime2(7)') AS StartDT,
               T.tmp.value('@EndDT', 'datetime2(7)') AS EndDT,
               T.tmp.value('@UpdBy', 'BIGINT') AS UpdBy,
               T.tmp.value('@UpdDT', 'datetime2(7)') AS UpdDT
        FROM @pPokerTranAgentXML.nodes('/DataSet/Record') AS T(tmp);
    END;

    IF @pChipAmtLstXML IS NOT NULL
    BEGIN
        INSERT INTO #tempChipAmtList
        (
            PokerAgentRollCapitalRID,
            SeqNo,
            CrtDate,
            LeaveAction,
            Amt,
            AmtType,
            VoidBy,
            VoidDT,
            RecordState
        )
        SELECT T.tmp.value('@PokerAgentRollCapitalRID', 'BIGINT') AS PokerAgentRollCapitalRID,
               T.tmp.value('@SeqNo', 'int') AS SeqNo,
               T.tmp.value('@CrtDate', 'Date') AS CrtDate,
               T.tmp.value('@LeaveAction', 'varchar(10)') AS LeaveAction,
               T.tmp.value('@Amount', 'numeric(18,4)') AS Amt,
               T.tmp.value('@Type', 'VARCHAR(10)') AS AmtType,
               T.tmp.value('@VoidBy', 'bigint') AS VoidBy,
               T.tmp.value('@VoidDT', 'datetime2(7)') AS VoidDT,
               T.tmp.value('@RecordState', 'VARCHAR(1)') AS RecordState
        FROM @pChipAmtLstXML.nodes('/DataSet/Record') AS T(tmp);
    END;

    IF @pLeaveAmtLstXML IS NOT NULL
    BEGIN
        INSERT INTO #tempLeaveAmtList
        (
            PokerAgentRollCapitalRID,
            SeqNo,
            CrtDate,
            LeaveAction,
            Amt,
            AmtType,
            VoidBy,
            VoidDT,
            RecordState
        )
        SELECT T.tmp.value('@PokerAgentRollCapitalRID', 'BIGINT') AS PokerAgentRollCapitalRID,
               T.tmp.value('@SeqNo', 'int') AS SeqNo,
               T.tmp.value('@CrtDate', 'Date') AS CrtDate,
               T.tmp.value('@LeaveAction', 'varchar(10)') AS LeaveAction,
               T.tmp.value('@Amount', 'numeric(18,4)') AS Amt,
               T.tmp.value('@Type', 'VARCHAR(10)') AS AmtType,
               T.tmp.value('@VoidBy', 'bigint') AS VoidBy,
               T.tmp.value('@VoidDT', 'datetime2(7)') AS VoidDT,
               T.tmp.value('@RecordState', 'VARCHAR(1)') AS RecordState
        FROM @pLeaveAmtLstXML.nodes('/DataSet/Record') AS T(tmp);
    END;


    SELECT @sPokerTranAgentRollRID = tpar.PokerTranAgentRollRID,
           @sUpdBy = tpar.UpdBy,
           @sUpdDT = tpar.UpdDT,
           @sPokerAgentRollRID = ISNULL(par.RowID, tpar.PokerAgentRollRID)
    FROM #tempPokerAgentRoll AS tpar
        LEFT JOIN dbo.PokerAgentRoll AS par
            ON par.AgentCodeIn = tpar.AgentCodeIn
               AND par.RecStatus = 'A';
    --	 SELECT @sNewPokerTranAgentRoll,@sPokerTranAgentRollRID,@sPokerAgentRollRID

	DECLARE @sCapitalChipAmt NUMERIC(18,6)
	DECLARE @sCapitalTableChipAmt NUMERIC(18,6)

    SET @sCapitalChipAmt = 
		ISNULL((
			SELECT SUM(Amt)AS ChipAmt 
			FROM #tempChipAmtList tcal WHERE tcal.RecordState <> 'D'
		),0) + 
		ISNULL((
			SELECT SUM(parc.Amt) AS ChipAmt 
			FROM dbo.PokerAgentRollCapital AS parc 
			LEFT JOIN #tempChipAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			AND parc.RecStatus = 'A' AND parc.RecType = 'CAPITAL'
		),0)

    SET @sCapitalTableChipAmt = 
		ISNULL((
			SELECT SUM(Amt)AS TableChipAmt 
			FROM #tempLeaveAmtList tlal 
			WHERE tlal.RecordState <>'D'
		),0) + 
		ISNULL((
			SELECT SUM(parc.Amt) AS ChipAmt 
			FROM dbo.PokerAgentRollCapital AS parc 
			LEFT JOIN #tempChipAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			AND parc.RecStatus = 'A' AND parc.RecType = 'LEAVE'
		),0)

			SELECT @sCapitalChipAmt,@sCapitalTableChipAmt

			SELECT @sPokerTranAgentRollRID

			SELECT *
			FROM #tempChipAmtList tcal WHERE tcal.RecordState <> 'D'

			SELECT parc.*
			FROM dbo.PokerAgentRollCapital AS parc 
			LEFT JOIN #tempChipAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			AND parc.RecStatus = 'A' AND parc.RecType = 'CAPITAL'

			SELECT *
			FROM #tempLeaveAmtList tlal 
			WHERE tlal.RecordState <>'D'

			SELECT parc.*
			FROM dbo.PokerAgentRollCapital AS parc 
			LEFT JOIN #tempLeaveAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			AND parc.RecStatus = 'A' AND parc.RecType = 'LEAVE'

			RETURN

    UPDATE tpar
    SET tpar.CapitalAmt = par.CapitalAmt,
        tpar.IsOwner = par.IsOwner
    FROM #tempPokerAgentRoll AS tpar
        INNER JOIN dbo.PokerAgentRoll AS par
            ON par.RowID = tpar.PokerAgentRollRID;

    SELECT @sAgentCodeIn = tpar.AgentCodeIn
    FROM #tempPokerAgentRoll AS tpar;
    SELECT @sNewPokerTranAgentRoll = COUNT(1)
    FROM dbo.PokerTran AS pt
        INNER JOIN dbo.PokerTranAgentRoll AS ptar
            ON pt.RowID = ptar.PokerTranRID
    WHERE pt.RecStatus = 'A'
          AND ptar.RecStatus <> 'T'
          AND ptar.AgentCodeIn = @sAgentCodeIn
          AND
          (
              pt.PokaiAppRID = @pPokaiAppRID
              OR @pPokaiAppRID = ''
          )
          AND
          (
              pt.RowID = @pPokerTranRID
              OR @pPokerTranRID = 0
          )
          AND
          (
              (
                  pt.TableRID = @pTableRID
                  AND pt.RecStatus = 'A'
                  AND pt.RecStage = 'OPEN'
              )
              OR @pTableRID = 0
          );
    --	 SELECT @sPokerTranAgentRollRID = FROM dbo.PokerTranAgentRoll WHERE pok


    --	 SELECT @sNewPokerTranAgentRoll sNewPokerTranAgentRoll ,@sPokerTranAgentRollRID sPokerTranAgentRollRID,@sPokerAgentRollRID sPokerAgentRollRID,@pPokerTranRID PokerTranRID,@pTableRID TableRID,@pPokaiAppRID PokaiAppRID


    IF
    (
        SELECT COUNT(1)
        FROM dbo.PokerTran
        WHERE TableRID = @pTableRID
              AND RecStage = 'OPEN'
              AND RecStatus = 'A'
    ) = 0
    AND ISNULL(
        (
            SELECT PokerTranAgentRollRID FROM #tempPokerAgentRoll
        ),
        0
              ) = 0
    BEGIN
        SET @pErrCode = 1002;
        SET @pErrMsg = N'賭枱沒有賭局進行中.';
        RETURN;
    END;
    SET @sPokerTranRefNo =
    (
        SELECT pt.RefNo FROM dbo.PokerTran AS pt WHERE pt.RowID = @pPokerTranRID
    );

    IF (@sNewPokerTranAgentRoll > 0 AND ISNULL(@sPokerTranAgentRollRID, 0) = 0)
    BEGIN
        SET @pErrCode = 1001;
        SET @pErrMsg = N'已有紀錄.';
        RETURN;
    END;



    SET @sBeginTranCount = @@trancount;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;


        --新增 
        IF (
               @sNewPokerTranAgentRoll = 0
               AND ISNULL(@sPokerTranAgentRollRID, 0) = 0
               AND ISNULL(@sPokerAgentRollRID, 0) = 0
           )
        BEGIN

            --Insert PokerAgentRoll
            BEGIN
                EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sRowID OUTPUT;

                SET @sPokerAgentRollRID = @sRowID;


                WITH cteDayRate
                AS (SELECT wCurr AS wCurrCode,
                           wToCurr AS wToCurrCode,
                           wFxRate
                    FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) ),
                     ctePokerTranCurr
                AS (SELECT ctedr.wCurrCode AS ChipCode,
                           ctedr.wToCurrCode AS CurrCode,
                           ctedr.wFxRate AS FxRate
                    FROM dbo.PokerTran AS pt
                        INNER JOIN cteDayRate AS ctedr
                            ON pt.CurrCode = ctedr.wCurrCode
                    WHERE RowID = @pPokerTranRID)
                INSERT INTO @vDataSet_SetPokerAgentRoll
                (
                    RowID,
                    AgentCodeIn,
                    AuthAgentCodeIn,
                    CompNo,
                    CageCodeIn,
                    CurrCode,
                    ChipCode,
                    FxRate,
                    CapitalAmt,
                    ChipAmt,
                    TableChipAmt,
                    WinLossAmt,
                    StartDT,
                    EndDT,
                    SysRemark,
                    SMSRemark,
                    RecStatus,
                    RecStage,
                    CompCommRate,
                    AgentCommRate,
                    IsOwner,
                    CrtBy,
                    CrtTimestamp,
                    UpdBy,
                    UpdDT,
                    RecordState
                )
                SELECT @sRowID AS RowID,                            -- RowID - bigint			
                       @sAgentCodeIn,                               -- AgentCodeIn - varchar(14)
                       ISNULL(tpta.AuthAgentCodeIn, @sAgentCodeIn), -- AuthAgentCodeIn - varchar(14)
                       tpta.CompNo,
                       tpta.CageCodeIn,
                       ptc.CurrCode AS CurrCode,
                       ptc.ChipCode AS ChipCode,
                       ptc.FxRate AS FxRate,
                       tpta.CapitalAmt,                             -- CapitalAmt - numeric(18, 4)
                       0,                                -- ChipAmt - numeric(18, 4)
                       0,                           -- TableChipAmt - numeric(18, 4)
                       0 AS WinLossAmt,                             -- WinLossAmt - numeric(18, 4)
                       tpta.StartDT,                                -- StartDT - datetime2(7)
                       tpta.EndDT,                                  -- EndDT - datetime2(7)
                       ISNULL(tpta.SysRemark, '') AS SysRemark,     -- SysRemark - nvarchar(200)
                       ISNULL(tpta.SMSRemark, '') AS SMSRemark,     -- SMSRemark - nvarchar(200)
                       CASE
                           WHEN tpta.RecStage = 'TERM' THEN
                               'T'
                           ELSE
                               'A'
                       END AS RecStatus,                            -- RecStatus - char(1)
                       tpta.RecStage,                               -- RecStage - varchar(10)
                       CASE
                           WHEN ISNULL(mae.wExcludePokerComm, 'N') = 'Y' THEN
                               0
                           ELSE
                               CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))
                       END,
                       CASE
                           WHEN ISNULL(mae.wExcludePokerComm, 'N') = 'Y' THEN
                               0
                           ELSE
                               CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))
                       END,
                       tpta.IsOwner,                                -- IsOwner - char(1)
                       @sUpdBy AS CrtBy,                            -- CrtBy - bigint
                       @sUpdDT AS CrtTimestamp,                     -- CrtTimestamp - datetime2(7)
                       @sUpdBy AS UpdBy,                            -- UpdBy - bigint
                       @sUpdDT AS UpdDT,                            -- UpdDT - datetime2(7)
                       'I' AS RecordState                           -- RecordState - varchar(1)
                FROM #tempPokerAgentRoll AS tpta
                    LEFT JOIN ctePokerTranCurr AS ptc
                        ON 1 = 1
                    LEFT JOIN RollsMary.dbo.mAgentExt AS mae
                        ON mae.wAgentCodeIn = tpta.AgentCodeIn
                    LEFT JOIN dbo.SysTable AS compCR
                        ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
                    LEFT JOIN dbo.SysTable AS agentCR
                        ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE';


                SET @sPokerAgentRoll =
                (
                    SELECT dspta.RowID,
                           dspta.AgentCodeIn,
                           dspta.AuthAgentCodeIn,
                           dspta.CompNo,
                           dspta.CageCodeIn,
                           dspta.CurrCode,
                           dspta.ChipCode,
                           dspta.FxRate,
                           dspta.CapitalAmt,
                           dspta.ChipAmt,
                           dspta.TableChipAmt,
                           dspta.WinLossAmt,
                           dspta.StartDT,
                           dspta.EndDT,
                           ISNULL(dspta.SysRemark, '') AS SysRemark,
                           ISNULL(dspta.SMSRemark, '') AS SMSRemark,
                           dspta.RecStatus,
                           dspta.RecStage,
                           dspta.CompCommRate,
                           dspta.AgentCommRate,
                           ISNULL(dspta.IsOwner, 'N') AS IsOwner,
                           dspta.CrtBy,
                           dspta.CrtTimestamp,
                           dspta.UpdBy,
                           dspta.UpdDT,
                           dspta.RecordState
                    FROM @vDataSet_SetPokerAgentRoll AS dspta
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC spa.SetPokerAgentRoll @pXML = @sPokerAgentRoll,     -- xml
                                           @pMainCompNo = @pMainCompNo,  -- int
                                           @pTestMode = 0,               -- int
                                           @pNonceToken = '',            -- varchar(64)
                                           @pErrCode = @pErrCode OUTPUT, -- int
                                           @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)



            END;
            --Insert PokerTranAgentRoll
            BEGIN
                EXEC spa.GetRowID @pMainCompNo,
                                  'PokerTranAgentRoll',
                                  @sPokerTranAgentRollRID OUTPUT;



                INSERT INTO @vDataSet_SetPokerTranAgentRoll
                (
                    RowID,
                    PokerTranRID,
                    PokerAgentRollRID,
                    AgentCodeIn,
                    SeatID,
                    SeatType,
                    RecStatus,
                    StartDT,
                    EndDT,
					ChipAmt,
					TableChipAmt,
					WinLossAmt,
                    UpdBy,
                    UpdDT,
                    RecordState
                )
                SELECT @sPokerTranAgentRollRID AS RowID, -- RowID - bigint								
                       @pPokerTranRID,
                       @sPokerAgentRollRID,
                       @sAgentCodeIn,                    -- AgentCodeIn - varchar(14)				
                       tpar.SeatID,
                       tpar.SeatType,
                       CASE
                           WHEN tpar.RecStage = 'TERM' THEN
                               'T'
                           ELSE
                               'A'
                       END,
                       tpar.StartDT,                     -- StartDT - datetime2(7)
                       tpar.EndDT,                       -- EndDT - datetime2(7)
					   @sCapitalChipAmt,
					   @sCapitalTableChipAmt,
					   CASE
					       WHEN tpar.RecStage = 'TERM' THEN
					           @sCapitalTableChipAmt - @sCapitalChipAmt
					       ELSE
					          0
					   END AS WinLossAmt,							      		
                       @sUpdBy,                          -- UpdBy - bigint
                       @sUpdDT,                          -- UpdDT - datetime2(7)
                       'I'                               -- RecordState - varchar(1)
                FROM #tempPokerAgentRoll AS tpar;


                SET @sPokerTranAgentRoll =
                (
                    SELECT dspta.RowID,
                           dspta.PokerTranRID,
                           dspta.PokerAgentRollRID,
                           dspta.AgentCodeIn,
                           dspta.SeatID,
                           dspta.SeatType,
                           dspta.RecStatus,
                           dspta.StartDT,
                           dspta.EndDT,
						   dspta.ChipAmt,
						   dspta.TableChipAmt,
						   dspta.WinLossAmt,
                           dspta.UpdBy,
                           dspta.UpdDT,
                           dspta.RecordState
                    FROM @vDataSet_SetPokerTranAgentRoll AS dspta
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll, -- xml
                                               @pMainCompNo = @pMainCompNo,  -- int
                                               @pTestMode = 0,               -- int
                                               @pNonceToken = '',            -- varchar(64)
                                               @pErrCode = @pErrCode OUTPUT, -- int
                                               @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)	

            END;
            --- Insert PokerAgentRollCapital
            IF
            (
                SELECT COUNT(1) FROM #tempChipAmtList
            ) > 0
            OR
            (
                SELECT COUNT(1) FROM #tempLeaveAmtList
            ) > 0
            BEGIN

                ;WITH cteChipAmtList
                 AS (SELECT tcal.PokerAgentRollCapitalRID AS RowID,   -- RowID - bigint
                                                                      --	 @pPokerTranRID AS PokerTranRID,             -- PokerTranRID - bigint
                            @sPokerAgentRollRID AS PokerAgentRollRID, -- PokerTranAgentRID - bigint
                            tcal.SeqNo,                               -- SeqNo - int
                            @sNow AS CrtTimestamp,                    -- CrtTimestamp - datetime2(7)
                            'CAPITAL' AS RecType,                     -- RecType - varchar(10)
                            '' AS LeaveAction,                        -- LeaveAction - varchar(10)
                            tcal.Amt AS Amt,                          -- Amt - numeric(18, 4)
                            tcal.AmtType AS AmtType,                  -- AmtType - varchar(10)
                            'Y' AS IsAddCapital,                      -- IsAddCapital - char(1)
                            'A' AS RecStatus,                         -- RecStatus - char(1)
                            @sUpdBy AS UpdBy,                         -- UpdBy - bigint
                            @sUpdDT AS UpdDT,                         -- UpdDT - datetime2(7)
                            tcal.VoidBy AS VoidBy,                    -- VoidBy - bigint
                            tcal.VoidDT AS VoidDT,                    -- VoidDT - datetime2(7)
                            tcal.RecordState
                     FROM #tempChipAmtList AS tcal),
                      cteLeaveAmtList
                 AS (SELECT tlal.PokerAgentRollCapitalRID AS RowID,   -- RowID - bigint
                                                                      --	 @pPokerTranRID AS PokerTranRID,             -- PokerTranRID - bigint
                            @sPokerAgentRollRID AS PokerAgentRollRID, -- PokerTranAgentRID - bigint
                            tlal.SeqNo,                               -- SeqNo - int
                            @sNow AS CrtTimestamp,                    -- CrtTimestamp - datetime2(7)
                            'LEAVE' AS RecType,                       -- RecType - varchar(10)
                            tlal.LeaveAction AS LeaveAction,          -- LeaveAction - varchar(10)
                            tlal.Amt AS Amt,                          -- Amt - numeric(18, 4)
                            tlal.AmtType AS AmtType,                  -- AmtType - varchar(10)
                            'N' AS IsAddCapital,                      -- IsAddCapital - char(1)
                            'A' AS RecStatus,                         -- RecStatus - char(1)
                            @sUpdBy AS UpdBy,                         -- UpdBy - bigint
                            @sUpdDT AS UpdDT,                         -- UpdDT - datetime2(7)
                            tlal.VoidBy AS VoidBy,                    -- VoidBy - bigint
                            tlal.VoidDT AS VoidDT,                    -- VoidDT - datetime2(7)
                            tlal.RecordState
                     FROM #tempLeaveAmtList AS tlal),
                      cteResult
                 AS (SELECT *
                     FROM cteChipAmtList AS ctCal
                     UNION ALL
                     SELECT *
                     FROM cteLeaveAmtList AS ctlal)
                INSERT INTO @vDataSet_SetPokerAgentRollCapital
                (
                    RowNum,
                    RowID,
                    PokerAgentRollRID,
                    PokerTranAgentRollRID,
                    SeqNo,
                    CrtTimestamp,
                    RecType,
                    LeaveAction,
                    Amt,
                    AmtType,
                    IsAddCapital,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    VoidBy,
                    VoidDT,
                    RecordState
                )
                SELECT ROW_NUMBER() OVER (ORDER BY cteResult.SeqNo) AS RowNum,
                       cteResult.RowID,
                       cteResult.PokerAgentRollRID,
                       CASE
                           WHEN RecordState = 'I' THEN
                               @sPokerTranAgentRollRID
                           ELSE
                               parc.PokerTranAgentRollRID
                       END AS PokerTranAgentRollRID,
                       cteResult.SeqNo,
                       cteResult.CrtTimestamp,
                       cteResult.RecType,
                       cteResult.LeaveAction,
                       cteResult.Amt,
                       cteResult.AmtType,
                       cteResult.IsAddCapital,
                       cteResult.RecStatus,
                       cteResult.UpdBy,
                       cteResult.UpdDT,
                       cteResult.VoidBy,
                       cteResult.VoidDT,
                       cteResult.RecordState
                FROM cteResult
                    LEFT JOIN dbo.PokerAgentRollCapital AS parc
                        ON parc.RowID = cteResult.RowID;



                SET @sPokerAgentRollCapital =
                (
                    SELECT dspta.RowID,
                           dspta.PokerAgentRollRID,
                           dspta.SeqNo,
                           dspta.CrtTimestamp,
                           dspta.RecType,
                           dspta.LeaveAction,
                           dspta.Amt,
                           dspta.AmtType,
                           dspta.IsAddCapital,
                           dspta.RecStatus,
                           dspta.UpdBy,
                           dspta.UpdDT,
                           dspta.VoidBy,
                           dspta.VoidDT,
                           dspta.RecordState
                    FROM @vDataSet_SetPokerAgentRollCapital AS dspta
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                EXEC spa.SetPokerAgentRollCapital @pXML = @sPokerAgentRollCapital, -- xml
                                                  @pMainCompNo = @pMainCompNo,     -- int
                                                  @pTestMode = 0,                  -- int
                                                  @pNonceToken = '',               -- varchar(64)
                                                  @pErrCode = @pErrCode OUTPUT,    -- int
                                                  @pErrMsg = @pErrMsg OUTPUT;      -- nvarchar(200)

            END;


            -----Update PokerReserve
            BEGIN;


                ---加入枱 SET PokerReserve CONFIRM
                WITH ctePokerReserve
                AS (SELECT pr.RowID,
                           pr.GameType,
                           pr.PokerAgentRollRID,
                           pr.AgentCodeIn,
                           pr.CompNo,
                           pr.PokerTranRID,
                           pr.CageCodeIn,
                           pr.PokerDate,
                           pr.ReservedDT,
                           pr.ReservedCount,
                           'CONFIRM' AS RecStage,
                           pr.CrtTimestamp,
                           pr.CrtBy,
                           @sUpdBy AS UpdBy,
                           @sNow AS UptDT,
                           'U' AS RecordState
                    FROM dbo.PokerReserve AS pr
                    WHERE pr.AgentCodeIn = @sAgentCodeIn
                          AND pr.PokerTranRID = @pPokerTranRID
                          AND pr.RecStatus = 'A')
                INSERT INTO @vDataSet_SetPokerReserve
                (
                    PokerReserveRID,
                    GameType,
                    PokerAgentRollRID,
                    AgentCodeIn,
                    CompNo,
                    CageCodeIn,
                    PokerTranRID,
                    PokerDate,
                    ReservedDT,
                    ReservedCount,
                    RecStage,
                    CrtTimestamp,
                    CrtBy,
                    UpdBy,
                    UptDT,
                    RecordState
                )
                SELECT ctepr.RowID AS PokerReserveRID,
                       ctepr.GameType,
                       ctepr.PokerAgentRollRID,
                       ctepr.AgentCodeIn,
                       ctepr.CompNo,
                       ctepr.CageCodeIn,
                       ctepr.PokerTranRID,
                       ctepr.PokerDate,
                       ctepr.ReservedDT,
                       ctepr.ReservedCount,
                       ctepr.RecStage,
                       ctepr.CrtTimestamp,
                       ctepr.CrtBy,
                       ctepr.UpdBy,
                       ctepr.UptDT,
                       ctepr.RecordState
                FROM ctePokerReserve AS ctepr;


                SET @sPokerReserve =
                (
                    SELECT dsspr.PokerReserveRID,
                           dsspr.GameType,
                           dsspr.PokerAgentRollRID,
                           dsspr.AgentCodeIn,
                           dsspr.CompNo,
                           dsspr.CageCodeIn,
                           dsspr.PokerTranRID,
                           dsspr.PokerDate,
                           dsspr.ReservedDT,
                           dsspr.ReservedCount,
                           dsspr.RecStage,
                           dsspr.CrtTimestamp,
                           dsspr.CrtBy,
                           dsspr.UpdBy,
                           dsspr.UptDT,
                           dsspr.RecordState
                    FROM @vDataSet_SetPokerReserve AS dsspr
                    FOR XML RAW('Record'), ROOT('DataSet')
                );


                EXEC spa.SetPokerReserve @pXML = @sPokerReserve,       -- xml
                                         @pMainCompNo = @pMainCompNo,  -- int
                                         @pTestMode = 0,               -- int
                                         @pNonceToken = '',            -- varchar(64)
                                         @pErrCode = @pErrCode OUTPUT, -- int
                                         @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)


                DELETE FROM @vDataSet_SetPokerReserve




                -----如(PokerReserve) pending(8) + 1在場 > (PokerTran)max人數,Pending 排尾果個(max datetime), 由pending 轉做waiting
                ;
                WITH cteReservePlayer
                AS (SELECT ROW_NUMBER() OVER (ORDER BY pr.ReservedDT DESC) AS RowNum,
                           pr.RowID AS PokerReserveRID,
                           pt.RowID AS PokerTranRID,
                           pr.ReservedCount
                    FROM dbo.PokerTran AS pt
                        INNER JOIN dbo.PokerReserve AS pr
                            ON pr.PokerTranRID = pt.RowID
                               AND pr.RecStatus = 'A'
                               AND pr.RecStage = 'PENDING'
                    WHERE pt.RowID = @pPokerTranRID),
                     ctePokerTranAgentPlayer
                AS (SELECT ptar.PokerTranRID,
                           COUNT(1) AS usercount
                    FROM dbo.PokerTranAgentRoll AS ptar
                        INNER JOIN dbo.PokerTran AS pt
                            ON pt.RowID = ptar.PokerTranRID
                    WHERE ptar.PokerTranRID = @pPokerTranRID
                          AND ptar.RecStatus = 'A'
                    GROUP BY ptar.PokerTranRID),
                     cteUpdateReserveLst
                AS (SELECT cterp.RowNum,
                           (
                               SELECT SUM(cterp2.ReservedCount)
                               FROM cteReservePlayer AS cterp2
                               WHERE cterp2.RowNum <= cterp.RowNum
                           ) + ISNULL(cteptap.usercount, 0) AS ReservedCount,
                           cterp.PokerReserveRID,
                           pt.MaxPlayer
                    FROM cteReservePlayer AS cterp
                        INNER JOIN dbo.PokerTran AS pt
                            ON pt.RowID = cterp.PokerTranRID
                        LEFT JOIN ctePokerTranAgentPlayer AS cteptap
                            ON 1 = 1),
                     ctePokerReserve
                AS (SELECT pr.RowID,
                           pr.GameType,
                           pr.PokerAgentRollRID,
                           pr.AgentCodeIn,
                           pr.CompNo,
                           pr.PokerTranRID,
                           pr.CageCodeIn,
                           pr.PokerDate,
                           pr.ReservedDT,
                           pr.ReservedCount,
                           'WAITING' AS RecStage,
                           pr.CrtTimestamp,
                           pr.CrtBy AS CrtBy,
                           @sUpdBy AS UpdBy,
                           @sNow AS UptDT,
                           'U' AS RecordState
                    FROM dbo.PokerReserve AS pr
                        INNER JOIN cteUpdateReserveLst AS cterp
                            ON cterp.PokerReserveRID = pr.RowID
                               AND cterp.ReservedCount > cterp.MaxPlayer)
                INSERT INTO @vDataSet_SetPokerReserve
                (
                    PokerReserveRID,
                    GameType,
                    PokerAgentRollRID,
                    AgentCodeIn,
                    CompNo,
                    CageCodeIn,
                    PokerTranRID,
                    PokerDate,
                    ReservedDT,
                    ReservedCount,
                    RecStage,
                    CrtTimestamp,
                    CrtBy,
                    UpdBy,
                    UptDT,
                    RecordState
                )
                SELECT ctepr.RowID AS PokerReserveRID,
                       ctepr.GameType,
                       ctepr.PokerAgentRollRID,
                       ctepr.AgentCodeIn,
                       ctepr.CompNo,
                       ctepr.CageCodeIn,
                       ctepr.PokerTranRID,
                       ctepr.PokerDate,
                       ctepr.ReservedDT,
                       ctepr.ReservedCount,
                       ctepr.RecStage,
                       ctepr.CrtTimestamp,
                       ctepr.CrtBy,
                       ctepr.UpdBy,
                       ctepr.UptDT,
                       ctepr.RecordState
                FROM ctePokerReserve AS ctepr;


                SET @sPokerReserve =
                (
                    SELECT dsspr.PokerReserveRID,
                           dsspr.GameType,
                           dsspr.PokerAgentRollRID,
                           dsspr.AgentCodeIn,
                           dsspr.CompNo,
                           dsspr.CageCodeIn,
                           dsspr.PokerTranRID,
                           dsspr.PokerDate,
                           dsspr.ReservedDT,
                           dsspr.ReservedCount,
                           dsspr.RecStage,
                           dsspr.CrtTimestamp,
                           dsspr.CrtBy,
                           dsspr.UpdBy,
                           dsspr.UptDT,
                           dsspr.RecordState
                    FROM @vDataSet_SetPokerReserve AS dsspr
                    FOR XML RAW('Record'), ROOT('DataSet')
                );


                EXEC spa.SetPokerReserve @pXML = @sPokerReserve,       -- xml
                                         @pMainCompNo = @pMainCompNo,  -- int
                                         @pTestMode = 0,               -- int
                                         @pNonceToken = '',            -- varchar(64)
                                         @pErrCode = @pErrCode OUTPUT, -- int
                                         @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)



            END;


        END;
        ELSE
        --修改 離場
        IF (
               ISNULL(@sPokerTranAgentRollRID, 0) <> 0
               AND ISNULL(@sPokerAgentRollRID, 0) <> 0
           )
        BEGIN


            --Update PokerAgentRollCapital 


            IF
            (
                SELECT COUNT(1) FROM #tempChipAmtList
            ) > 0
            OR
            (
                SELECT COUNT(1) FROM #tempLeaveAmtList
            ) > 0
            BEGIN

                ;WITH cteChipAmtList
                 AS (SELECT tcal.PokerAgentRollCapitalRID AS RowID,   -- RowID - bigint
                            @pPokerTranRID AS PokerTranRID,           -- PokerTranRID - bigint
                            @sPokerAgentRollRID AS PokerAgentRollRID, -- PokerTranAgentRID - bigint
                            tcal.SeqNo,                               -- SeqNo - int
                            @sNow AS CrtTimestamp,                    -- CrtTimestamp - datetime2(7)
                            'CAPITAL' AS RecType,                     -- RecType - varchar(10)
                            '' AS LeaveAction,                        -- LeaveAction - varchar(10)
                            tcal.Amt AS Amt,                          -- Amt - numeric(18, 4)
                            tcal.AmtType AS AmtType,                  -- AmtType - varchar(10)
                            'Y' AS IsAddCapital,                      -- IsAddCapital - char(1)
                            'A' AS RecStatus,                         -- RecStatus - char(1)
                            @sUpdBy AS UpdBy,                         -- UpdBy - bigint
                            @sUpdDT AS UpdDT,                         -- UpdDT - datetime2(7)
                            tcal.VoidBy AS VoidBy,                    -- VoidBy - bigint
                            tcal.VoidDT AS VoidDT,                    -- VoidDT - datetime2(7)
                            tcal.RecordState
                     FROM #tempChipAmtList AS tcal),
                      cteLeaveAmtList
                 AS (SELECT tlal.PokerAgentRollCapitalRID AS RowID,   -- RowID - bigint
                            @pPokerTranRID AS PokerTranRID,           -- PokerTranRID - bigint
                            @sPokerAgentRollRID AS PokerAgentRollRID, -- PokerTranAgentRID - bigint
                            tlal.SeqNo,                               -- SeqNo - int
                            @sNow AS CrtTimestamp,                    -- CrtTimestamp - datetime2(7)
                            'LEAVE' AS RecType,                       -- RecType - varchar(10)
                            tlal.LeaveAction AS LeaveAction,          -- LeaveAction - varchar(10)
                            tlal.Amt AS Amt,                          -- Amt - numeric(18, 4)
                            tlal.AmtType AS AmtType,                  -- AmtType - varchar(10)
                            'N' AS IsAddCapital,                      -- IsAddCapital - char(1)
                            'A' AS RecStatus,                         -- RecStatus - char(1)
                            @sUpdBy AS UpdBy,                         -- UpdBy - bigint
                            @sUpdDT AS UpdDT,                         -- UpdDT - datetime2(7)
                            tlal.VoidBy AS VoidBy,                    -- VoidBy - bigint
                            tlal.VoidDT AS VoidDT,                    -- VoidDT - datetime2(7)
                            tlal.RecordState
                     FROM #tempLeaveAmtList AS tlal),
                      cteResult
                 AS (SELECT *
                     FROM cteChipAmtList AS ctCal
                     UNION ALL
                     SELECT *
                     FROM cteLeaveAmtList AS ctlal)
                INSERT INTO @vDataSet_SetPokerAgentRollCapital
                (
                    RowNum,
                    RowID,
                    PokerAgentRollRID,
                    PokerTranAgentRollRID,
                    SeqNo,
                    CrtTimestamp,
                    RecType,
                    LeaveAction,
                    Amt,
                    AmtType,
                    IsAddCapital,
                    RecStatus,
                    UpdBy,
                    UpdDT,
                    VoidBy,
                    VoidDT,
                    RecordState
                )
                SELECT ROW_NUMBER() OVER (ORDER BY cteResult.SeqNo) AS RowNum,
                       cteResult.RowID,
                       cteResult.PokerAgentRollRID,
                       CASE
                           WHEN cteResult.RecordState = 'I' THEN
                               @sPokerTranAgentRollRID
                           ELSE
                               parc.PokerTranAgentRollRID
                       END AS PokerTranAgentRollRID,
                       cteResult.SeqNo,
                       cteResult.CrtTimestamp,
                       cteResult.RecType,
                       cteResult.LeaveAction,
                       cteResult.Amt,
                       cteResult.AmtType,
                       cteResult.IsAddCapital,
                       cteResult.RecStatus,
                       cteResult.UpdBy,
                       cteResult.UpdDT,
                       cteResult.VoidBy,
                       cteResult.VoidDT,
                       cteResult.RecordState
                FROM cteResult
                    LEFT JOIN dbo.PokerAgentRollCapital AS parc
                        ON parc.RowID = cteResult.RowID;


                SET @sPokerAgentRollCapital =
                (
                    SELECT dspta.RowID,
                           dspta.PokerAgentRollRID,
                           PokerTranAgentRollRID,
                           dspta.SeqNo,
                           dspta.CrtTimestamp,
                           dspta.RecType,
                           dspta.LeaveAction,
                           dspta.Amt,
                           dspta.AmtType,
                           dspta.IsAddCapital,
                           dspta.RecStatus,
                           dspta.UpdBy,
                           dspta.UpdDT,
                           dspta.VoidBy,
                           dspta.VoidDT,
                           dspta.RecordState
                    FROM @vDataSet_SetPokerAgentRollCapital AS dspta
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                --	SELECT @sPokerAgentRollCapital
                EXEC spa.SetPokerAgentRollCapital @pXML = @sPokerAgentRollCapital, -- xml
                                                  @pMainCompNo = @pMainCompNo,     -- int
                                                  @pTestMode = 0,                  -- int
                                                  @pNonceToken = '',               -- varchar(64)
                                                  @pErrCode = @pErrCode OUTPUT,    -- int
                                                  @pErrMsg = @pErrMsg OUTPUT;      -- nvarchar(200)
            END;

            SET @sPokerTranAgentRecstage_org =
            (
                SELECT pta.RecStage
                FROM dbo.PokerAgentRoll AS pta
                    INNER JOIN #tempPokerAgentRoll AS tpar
                        ON tpar.PokerAgentRollRID = pta.RowID
            )


            -- Update PokerAgentRoll
            ;
            WITH cteDayRate
            AS (SELECT wCurr AS wCurrCode,
                       wToCurr AS wToCurrCode,
                       wFxRate
                FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) ),
                 PokerTranCurr
            AS (SELECT ctedr.wCurrCode AS ChipCode,
                       ctedr.wToCurrCode AS CurrCode,
                       ctedr.wFxRate AS FxRate
                FROM dbo.PokerTran AS pt
                    INNER JOIN cteDayRate AS ctedr
                        ON pt.CurrCode = ctedr.wCurrCode
                WHERE RowID = @pPokerTranRID),
                 cteChipAmt
            AS (SELECT par.RowID AS PokerAgentRollRID,
                       ISNULL(SUM(ptc.Amt), 0) AS Amt
                FROM #tempPokerAgentRoll AS tpar
                    INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
                        ON par.RowID = tpar.PokerAgentRollRID
                    LEFT JOIN dbo.PokerAgentRollCapital AS ptc (NOLOCK)
                        ON ptc.PokerAgentRollRID = par.RowID
                WHERE ptc.RecStatus = 'A'
                      AND ptc.RecType = 'CAPITAL'
                      AND ptc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
                GROUP BY par.RowID),
                 cteLeaveAmt
            AS (SELECT par.RowID AS PokerAgentRollRID,
                       ISNULL(SUM(ptc.Amt), 0) AS Amt
                FROM #tempPokerAgentRoll AS tpta
                    INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
                        ON par.RowID = tpta.PokerAgentRollRID
                    LEFT JOIN dbo.PokerAgentRollCapital AS ptc (NOLOCK)
                        ON ptc.PokerAgentRollRID = par.RowID
                WHERE ptc.RecStatus = 'A'
                      AND ptc.RecType = 'LEAVE'
                      AND ptc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
                GROUP BY par.RowID)
            INSERT INTO @vDataSet_SetPokerAgentRoll
            (
                RowID,
                AgentCodeIn,
                AuthAgentCodeIn,
                CompNo,
                CageCodeIn,
                CurrCode,
                ChipCode,
                FxRate,
                CapitalAmt,
                ChipAmt,
                TableChipAmt,
                WinLossAmt,
                StartDT,
                EndDT,
                SysRemark,
                SMSRemark,
                RecStatus,
                RecStage,
                CompCommRate,
                AgentCommRate,
                IsOwner,
                CrtBy,
                CrtTimestamp,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT tpar.PokerAgentRollRID AS RowID,                   -- RowID - bigint					
                   par.AgentCodeIn,                                   -- AgentCodeIn - varchar(14)
                   ISNULL(tpar.AuthAgentCodeIn, par.AuthAgentCodeIn), -- AuthAgentCodeIn - varchar(14)
                   tpar.CompNo,
                   tpar.CageCodeIn,
                   ptc.CurrCode AS CurrCode,
                   ptc.ChipCode AS ChipCode,
                   ptc.FxRate AS FxRate,
                   tpar.CapitalAmt,                                   -- CapitalAmt - numeric(18, 4)
                   --ISNULL(cteChipAmt.Amt, 0) AS ChipAmt, 
				   0  AS ChipAmt,             -- ChipAmt - numeric(18, 4)
                   --ISNULL(cteLeaveAmt.Amt, 0) AS TableChipAmt,
				   0 AS TableChipAmt,        -- TableChipAmt - numeric(18, 4)
                                                                      --離枱Cal Winloss
                   CASE
                       WHEN tpar.PokerTranAgentRollStatus = 'T' THEN
                           ISNULL(cteLeaveAmt.Amt, 0) - ISNULL(cteChipAmt.Amt, 0)
                       ELSE
                           par.WinLossAmt
                   END AS WinLossAmt,                                 -- WinLossAmt - numeric(18, 4)
                   tpar.StartDT,                                      -- StartDT - datetime2(7)
                   CASE
                       WHEN tpar.RecStage = 'TERM' THEN
                           tpar.EndDT
                       ELSE
                           NULL
                   END,                                               -- EndDT - datetime2(7)
                   ISNULL(tpar.SysRemark, ''),                        -- SysRemark - nvarchar(200)
                   ISNULL(tpar.SMSRemark, ''),                        -- SMSRemark - nvarchar(200)
                   CASE
                       WHEN tpar.RecStage = 'TERM' THEN
                           'T'
                       ELSE
                           'A'
                   END,                                               -- RecStatus - char(1)
                   tpar.RecStage,                                     -- RecStage - varchar(10)
                   CASE
                       WHEN ISNULL(mae.wExcludePokerComm, 'N') = 'Y' THEN
                           0
                       ELSE
                           CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))
                   END,
                   CASE
                       WHEN ISNULL(mae.wExcludePokerComm, 'N') = 'Y' THEN
                           0
                       ELSE
                           CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))
                   END,
                   tpar.IsOwner,                                      -- IsOwner - char(1)
                   par.CrtBy,                                         -- CrtBy - bigint
                   par.CrtTimestamp,                                  -- CrtTimestamp - datetime2(7)
                   @sUpdBy,                                           -- UpdBy - bigint
                   @sUpdDT,                                           -- UpdDT - datetime2(7)
                   'U'                                                -- RecordState - varchar(1)
            FROM #tempPokerAgentRoll AS tpar
                INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
                    ON par.RowID = tpar.PokerAgentRollRID
                LEFT JOIN cteChipAmt
                    ON cteChipAmt.PokerAgentRollRID = par.RowID
                LEFT JOIN cteLeaveAmt
                    ON cteLeaveAmt.PokerAgentRollRID = par.RowID
                LEFT JOIN PokerTranCurr AS ptc
                    ON 1 = 1
                LEFT JOIN RollsMary.dbo.mAgentExt AS mae
                    ON mae.wAgentCodeIn = tpar.AgentCodeIn
                LEFT JOIN dbo.SysTable AS compCR
                    ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
                LEFT JOIN dbo.SysTable AS agentCR
                    ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE';
            SET @sPokerAgentRoll =
            (
                SELECT dspta.RowID,
                       dspta.AgentCodeIn,
                       dspta.AuthAgentCodeIn,
                       dspta.CurrCode,
                       dspta.ChipCode,
                       dspta.FxRate,
                       dspta.CapitalAmt,
                       dspta.ChipAmt,
                       dspta.TableChipAmt,
                       dspta.WinLossAmt,
                       dspta.StartDT,
                       dspta.EndDT,
                       dspta.SysRemark,
                       dspta.SMSRemark,
                       dspta.RecStatus,
                       dspta.RecStage,
                       dspta.CompCommRate,
                       dspta.AgentCommRate,
                       dspta.IsOwner,
                       dspta.CrtBy,
                       dspta.CrtTimestamp,
                       dspta.UpdBy,
                       dspta.UpdDT,
                       dspta.RecordState
                FROM @vDataSet_SetPokerAgentRoll AS dspta
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC spa.SetPokerAgentRoll @pXML = @sPokerAgentRoll,     -- xml
                                       @pMainCompNo = @pMainCompNo,  -- int
                                       @pTestMode = 0,               -- int
                                       @pNonceToken = '',            -- varchar(64)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)


            ----玩家離場 setPokerTranCentre
            IF
            (
                SELECT tpar.RecStage FROM #tempPokerAgentRoll AS tpar
            ) = 'TERM'
            AND @sPokerTranAgentRecstage_org = 'ACTIVE'
            BEGIN

                INSERT INTO #tmpPokerCentre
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
                    ChipAmt,
                    SourceType,
                    HasIVR,
                    UpdBy,
                    UpdDT,
                    RecordState
                )
                SELECT 0 AS RowID,
                       par.RowID AS PokerAgentRollRID,
                       par.AgentCodeIn AS AgentCodeIn,
                       pt.CompNo AS CompNo,
                       pt.CageCodeIn AS CageCodeIn,
                       '' AS CageDate,
                       '' AS CageShift,
                       @sUpdBy AS CrtBy,
                       @sNow AS CrtTimestamp,
                       0 AS PokerTranCentreRID,
                       '' AS UUID,
                       0 AS TranRefRID,
                       '' AS TranRefNo,
                       'A' AS RecStatus,
                       'FUND_OUT' AS RecType,
                       '' AS TranType,
                       pt.CurrCode AS CurrCode,
                       0 AS SettlementRID,
                       ISNULL(tpar.TableChipAmt, 0) AS Amount,
                       0 AS ReqChipBAmt,
                       0 AS ReqIOUAmt,
                       0 AS ReqCashAmt,
                       ISNULL(tpar.TableChipAmt, 0) AS ChipAmt,
                       '' AS SourceType,
                       'N' AS HasIVR,
                       @sUpdBy AS UpdBy,
                       @sNow AS UpdDT,
                       'I' AS RecordState
                FROM #tempPokerAgentRoll AS tpar
                    INNER JOIN dbo.PokerAgentRoll AS par
                        ON par.RowID = tpar.PokerAgentRollRID
                    INNER JOIN dbo.PokerTranAgentRoll AS ptar
                        ON ptar.PokerAgentRollRID = par.RowID
                           AND ptar.RecStatus = 'A'
                    INNER JOIN dbo.PokerTran AS pt
                        ON pt.RowID = ptar.PokerTranRID
                           AND
                           (
                               pt.PokaiAppRID = @pPokaiAppRID
                               OR @pPokaiAppRID = ''
                           )
                           AND
                           (
                               pt.RowID = @pPokerTranRID
                               OR @pPokerTranRID = 0
                           )
                           AND
                           (
                               pt.TableRID = @pTableRID
                               AND pt.RecStage = 'OPEN'
                               AND pt.RecStatus = 'A'
                               OR pt.TableRID = 0
                           )
                --LEFT JOIN dbo.PitShift ps ON ps.CageCodeIn=pt.CageCodeIn AND ps.EndDT='2099-12-31 00:00:00.0000000'
                WHERE par.RecStage = 'TERM'
                      AND par.CapitalAmt > 0;

                SET @sPokerCentreXML =
                (
                    SELECT tptc.RowID,
                           tptc.PokerAgentRollRID,
                           tptc.AgentCodeIn,
                           tptc.CompNo,
                           tptc.CageCodeIn,
                           tptc.CageDate,
                           tptc.CageShift,
                           tptc.CrtBy,
                           tptc.CrtTimestamp,
                           tptc.PokerCentreRID,
                           tptc.UUID,
                           tptc.TranRefRID,
                           tptc.TranRefNo,
                           tptc.RecStatus,
                           tptc.RecType,
                           tptc.TranType,
                           tptc.CurrCode,
                           tptc.SettlementRID,
                           tptc.Amount,
                           tptc.ReqChipBAmt,
                           tptc.ReqIOUAmt,
                           tptc.ReqCashAmt,
                           tptc.ChipAmt,
                           tptc.SourceType,
                           tptc.HasIVR,
                           tptc.UpdBy,
                           tptc.UpdDT,
                           tptc.RecordState
                    FROM #tmpPokerCentre AS tptc
                    FOR XML RAW('Record'), ROOT('DataSet')
                );
                EXEC spa.SetPokerTranCentre @pXML = @sPokerCentreXML,
                                            @pMainCompNo = @pMainCompNo,
                                            @pTestMode = 0,
                                            @pNonceToken = '',
                                            @pErrCode = @pErrCode OUTPUT,
                                            @pErrMsg = @pErrMsg OUTPUT;





            END;

            --Update PokerTranAgentRoll

            INSERT INTO @vDataSet_SetPokerTranAgentRoll
            (
                RowID,
                PokerTranRID,
                PokerAgentRollRID,
                AgentCodeIn,
                SeatID,
                SeatType,
                RecStatus,
                StartDT,
                EndDT,
				ChipAmt,
				TableChipAmt,
				WinLossAmt,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT tpar.PokerTranAgentRollRID,
                   @pPokerTranRID,
                   tpar.PokerAgentRollRID,
                   tpar.AgentCodeIn,
                   tpar.SeatID,
                   tpar.SeatType,
                   CASE
                       WHEN tpar.PokerTranAgentRollStatus = 'T' THEN
                           'T'
                       ELSE
                           ptar.RecStatus
                   END AS RecStatus,
                   ptar.StartDT,
                   CASE
                       WHEN tpar.PokerTranAgentRollStatus = 'T' THEN
                           @sNow
                       ELSE
                           NULL
                   END AS EndDT,
				   @sCapitalChipAmt,
				   @sCapitalTableChipAmt,
				   CASE
				       WHEN tpar.PokerTranAgentRollStatus = 'T' THEN
				           @sCapitalTableChipAmt - @sCapitalChipAmt
				       ELSE
				          0
				   END AS WinLossAmt,
                   tpar.UpdBy,
                   tpar.UpdDT,
                   'U'
            FROM #tempPokerAgentRoll AS tpar
                INNER JOIN dbo.PokerTranAgentRoll AS ptar
                    ON ptar.RowID = tpar.PokerTranAgentRollRID; --	WHERE tpar.EndDT IS NOT NULL


            SET @sPokerTranAgentRoll =
            (
                SELECT tptc.RowID,
                       tptc.PokerTranRID,
                       tptc.PokerAgentRollRID,
                       tptc.AgentCodeIn,
                       tptc.SeatID,
                       tptc.SeatType,
                       tptc.RecStatus,
                       tptc.StartDT,
                       tptc.EndDT,
                       tptc.ChipAmt,
                       tptc.TableChipAmt,
                       tptc.WinLossAmt,
                       tptc.UpdBy,
                       tptc.UpdDT,
                       tptc.RecordState
                FROM @vDataSet_SetPokerTranAgentRoll AS tptc
                FOR XML RAW('Record'), ROOT('DataSet')
            );
            EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll,
                                           @pMainCompNo = @pMainCompNo,
                                           @pTestMode = 0,
                                           @pNonceToken = '',
                                           @pErrCode = @pErrCode OUTPUT,
                                           @pErrMsg = @pErrMsg OUTPUT;


        END;
        ELSE
        --轉枱
        IF (
               ISNULL(@sPokerTranAgentRollRID, 0) = 0
               AND ISNULL(@sPokerAgentRollRID, 0) <> 0
           )
        BEGIN

            --Update PokerTranAgentRoll TERM OLD PokerTranAgentRoll
            INSERT INTO @vDataSet_SetPokerTranAgentRoll
            (
                RowID,
                PokerAgentRollRID,
                PokerTranRID,
                AgentCodeIn,
                SeatID,
                SeatType,
                RecStatus,
                StartDT,
                EndDT,
                ChipAmt,
                TableChipAmt,
                WinLossAmt,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT ptar.RowID,
                   ptar.PokerAgentRollRID,
                   ptar.PokerTranRID,
                   tpar.AgentCodeIn,
                   tpar.SeatID,
                   tpar.SeatType,
                   'T' AS RecStatus,
                   ptar.StartDT,
                   @sNow AS EndDT,
                   ptar.ChipAmt,
                   ptar.TableChipAmt,
                   ptar.WinLossAmt,
                   tpar.UpdBy,
                   tpar.UpdDT,
                   'U'
            FROM #tempPokerAgentRoll AS tpar
                INNER JOIN dbo.PokerTranAgentRoll AS ptar
                    ON ptar.PokerAgentRollRID = tpar.PokerAgentRollRID
                       AND ptar.RecStatus = 'A';

            SET @sPokerTranAgentRoll =
            (
                SELECT tptc.RowID,
                       tptc.PokerTranRID,
                       tptc.PokerAgentRollRID,
                       tptc.AgentCodeIn,
                       tptc.SeatID,
                       tptc.SeatType,
                       tptc.RecStatus,
                       tptc.StartDT,
                       tptc.EndDT,
                       tptc.ChipAmt,
                       tptc.TableChipAmt,
                       tptc.WinLossAmt,
                       tptc.UpdBy,
                       tptc.UpdDT,
                       tptc.RecordState
                FROM @vDataSet_SetPokerTranAgentRoll AS tptc
                FOR XML RAW('Record'), ROOT('DataSet')
            );



            EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll,
                                           @pMainCompNo = @pMainCompNo,
                                           @pTestMode = 0,
                                           @pNonceToken = '',
                                           @pErrCode = @pErrCode OUTPUT,
                                           @pErrMsg = @pErrMsg OUTPUT;
            EXEC spa.GetRowID @pMainCompNo, 'PokerTranAgentRoll', @sRowID OUTPUT;
            DELETE FROM @vDataSet_SetPokerTranAgentRoll;
            --Insert PokerTranAgentRoll


            INSERT INTO @vDataSet_SetPokerTranAgentRoll
            (
                RowID,
                PokerTranRID,
                PokerAgentRollRID,
                AgentCodeIn,
                SeatID,
                SeatType,
                RecStatus,
                StartDT,
                EndDT,
                ptar.ChipAmt,
                ptar.TableChipAmt,
                ptar.WinLossAmt,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT @sRowID,          -- RowID - bigint								
                   @pPokerTranRID,
                   @sPokerAgentRollRID,
                   @sAgentCodeIn,    -- AgentCodeIn - varchar(14)				
                   tpar.SeatID,
                   tpar.SeatType,
                   CASE
                       WHEN tpar.RecStage = 'TERM' THEN
                           'T'
                       ELSE
                           'A'
                   END,
                   @sNow AS StartDT, -- StartDT - datetime2(7)
                   tpar.EndDT,       -- EndDT - datetime2(7)		
                   @sCapitalChipAmt,
                   @sCapitalTableChipAmt,
                   CASE
                       WHEN tpar.RecStage = 'TERM' THEN
                           @sCapitalTableChipAmt - @sCapitalChipAmt
                       ELSE
                          0
                   END AS WinLossAmt,
                   @sUpdBy,          -- UpdBy - bigint
                   @sUpdDT,          -- UpdDT - datetime2(7)
                   'I'               -- RecordState - varchar(1)
            FROM #tempPokerAgentRoll AS tpar;

            SET @sPokerTranAgentRoll =
            (
                SELECT dspta.RowID,
                       dspta.PokerTranRID,
                       dspta.PokerAgentRollRID,
                       dspta.AgentCodeIn,
                       dspta.SeatID,
                       dspta.SeatType,
                       dspta.RecStatus,
                       dspta.StartDT,
                       dspta.EndDT,
                       dspta.UpdBy,
                       dspta.UpdDT,
                       dspta.RecordState
                FROM @vDataSet_SetPokerTranAgentRoll AS dspta
                FOR XML RAW('Record'), ROOT('DataSet')
            );


            EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll, -- xml
                                           @pMainCompNo = @pMainCompNo,  -- int
                                           @pTestMode = 0,               -- int
                                           @pNonceToken = '',            -- varchar(64)
                                           @pErrCode = @pErrCode OUTPUT, -- int
                                           @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	



            -- Update PokerAgentRoll
            ;
            WITH cteDayRate
            AS (SELECT wCurr AS wCurrCode,
                       wToCurr AS wToCurrCode,
                       wFxRate
                FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) ),
                 PokerTranCurr
            AS (SELECT ctedr.wCurrCode AS ChipCode,
                       ctedr.wToCurrCode AS CurrCode,
                       ctedr.wFxRate AS FxRate
                FROM dbo.PokerTran AS pt
                    INNER JOIN cteDayRate AS ctedr
                        ON pt.CurrCode = ctedr.wCurrCode
                WHERE RowID = @pPokerTranRID),
                 cteChipAmt
            AS (SELECT par.RowID AS PokerAgentRollRID,
                       ISNULL(SUM(ptc.Amt), 0) AS Amt
                FROM #tempPokerAgentRoll AS tpar
                    INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
                        ON par.RowID = tpar.PokerAgentRollRID
                    LEFT JOIN dbo.PokerAgentRollCapital AS ptc (NOLOCK)
                        ON ptc.PokerAgentRollRID = par.RowID
                WHERE ptc.RecStatus = 'A'
                      AND ptc.RecType = 'CAPITAL'
                      AND ptc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
                GROUP BY par.RowID),
                 cteLeaveAmt
            AS (SELECT par.RowID AS PokerAgentRollRID,
                       ISNULL(SUM(ptc.Amt), 0) AS Amt
                FROM #tempPokerAgentRoll AS tpta
                    INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
                        ON par.RowID = tpta.PokerAgentRollRID
                    LEFT JOIN dbo.PokerAgentRollCapital AS ptc (NOLOCK)
                        ON ptc.PokerAgentRollRID = par.RowID
                WHERE ptc.RecStatus = 'A'
                      AND ptc.RecType = 'LEAVE'
                      AND ptc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
                GROUP BY par.RowID)
            INSERT INTO @vDataSet_SetPokerAgentRoll
            (
                RowNum,
                RowID,
                AgentCodeIn,
                AuthAgentCodeIn,
                CompNo,
                CageCodeIn,
                CurrCode,
                ChipCode,
                FxRate,
                CapitalAmt,
                ChipAmt,
                TableChipAmt,
                WinLossAmt,
                StartDT,
                EndDT,
                SysRemark,
                SMSRemark,
                RecStatus,
                RecStage,
                CompCommRate,
                AgentCommRate,
                IsOwner,
                CrtBy,
                CrtTimestamp,
                UpdBy,
                UpdDT,
                RecordState
            )
            SELECT ROW_NUMBER() OVER (ORDER BY tpar.PokerAgentRollRID) AS RowNum,
                   tpar.PokerAgentRollRID AS RowID,                   -- RowID - bigint					
                   par.AgentCodeIn,                                   -- AgentCodeIn - varchar(14)
                   ISNULL(tpar.AuthAgentCodeIn, par.AuthAgentCodeIn), -- AuthAgentCodeIn - varchar(14)
                   tpar.CompNo,
                   tpar.CageCodeIn,
                   ptc.CurrCode AS CurrCode,
                   ptc.ChipCode AS ChipCode,
                   ptc.FxRate AS FxRate,
                   tpar.CapitalAmt,                                   -- CapitalAmt - numeric(18, 4)
                   --ISNULL(cteChipAmt.Amt, 0) AS ChipAmt,              -- ChipAmt - numeric(18, 4)
				   0 AS ChipAmt,
                   --ISNULL(cteLeaveAmt.Amt, 0) AS TableChipAmt,        -- TableChipAmt - numeric(18, 4)
				   0 AS TableChipAmt,
                   CASE
                       WHEN tpar.RecStage = 'TERM' THEN
                           ISNULL(cteLeaveAmt.Amt, 0) - ISNULL(cteChipAmt.Amt, 0)
                       ELSE
                           par.WinLossAmt
                   END AS WinLossAmt,                                 -- WinLossAmt - numeric(18, 4)
                   tpar.StartDT,                                      -- StartDT - datetime2(7)
                   tpar.EndDT,                                        -- EndDT - datetime2(7)
                   ISNULL(tpar.SysRemark, ''),                        -- SysRemark - nvarchar(200)
                   ISNULL(tpar.SMSRemark, ''),                        -- SMSRemark - nvarchar(200)
                   CASE
                       WHEN tpar.RecStage = 'TERM' THEN
                           'T'
                       ELSE
                           'A'
                   END,                                               -- RecStatus - char(1)
                   tpar.RecStage,                                     -- RecStage - varchar(10)
                   CASE
                       WHEN ISNULL(mae.wExcludePokerComm, 'N') = 'Y' THEN
                           0
                       ELSE
                           CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))
                   END,
                   CASE
                       WHEN ISNULL(mae.wExcludePokerComm, 'N') = 'Y' THEN
                           0
                       ELSE
                           CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))
                   END,
                   tpar.IsOwner,                                      -- IsOwner - char(1)
                   par.CrtBy,                                         -- CrtBy - bigint
                   par.CrtTimestamp,                                  -- CrtTimestamp - datetime2(7)
                   @sUpdBy,                                           -- UpdBy - bigint
                   @sUpdDT,                                           -- UpdDT - datetime2(7)
                   'U' AS RecordState                                 -- RecordState - varchar(1)
            FROM #tempPokerAgentRoll AS tpar
                INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
                    ON par.RowID = tpar.PokerAgentRollRID
                LEFT JOIN cteChipAmt
                    ON cteChipAmt.PokerAgentRollRID = par.RowID
                LEFT JOIN cteLeaveAmt
                    ON cteLeaveAmt.PokerAgentRollRID = par.RowID
                LEFT JOIN PokerTranCurr AS ptc
                    ON 1 = 1
                LEFT JOIN RollsMary.dbo.mAgentExt AS mae
                    ON mae.wAgentCodeIn = tpar.AgentCodeIn
                LEFT JOIN dbo.SysTable AS compCR
                    ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
                LEFT JOIN dbo.SysTable AS agentCR
                    ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE';
            SET @sPokerAgentRoll =
            (
                SELECT dspta.RowID,
                       dspta.AgentCodeIn,
                       dspta.AuthAgentCodeIn,
                       dspta.CompNo,
                       dspta.CageCodeIn,
                       dspta.CurrCode,
                       dspta.ChipCode,
                       dspta.FxRate,
                       dspta.CapitalAmt,
                       dspta.ChipAmt,
                       dspta.TableChipAmt,
                       dspta.WinLossAmt,
                       dspta.StartDT,
                       dspta.EndDT,
                       dspta.SysRemark,
                       dspta.SMSRemark,
                       dspta.RecStatus,
                       dspta.RecStage,
                       dspta.CompCommRate,
                       dspta.AgentCommRate,
                       dspta.IsOwner,
                       dspta.CrtBy,
                       dspta.CrtTimestamp,
                       dspta.UpdBy,
                       dspta.UpdDT,
                       dspta.RecordState
                FROM @vDataSet_SetPokerAgentRoll AS dspta
                FOR XML RAW('Record'), ROOT('DataSet')
            );

            EXEC spa.setPokerAgentRoll @pXML = @sPokerAgentRoll,     -- xml
                                       @pMainCompNo = @pMainCompNo,  -- int
                                       @pTestMode = 0,               -- int
                                       @pNonceToken = '',            -- varchar(64)
                                       @pErrCode = @pErrCode OUTPUT, -- int
                                       @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)



            -----Update PokerReserve
            BEGIN;




                ---加入枱 SET PokerReserve CONFIRM
                WITH ctePokerReserve
                AS (SELECT pr.RowID,
                           pr.GameType,
                           pr.PokerAgentRollRID,
                           pr.AgentCodeIn,
                           pr.CompNo,
                           pr.PokerTranRID,
                           pr.CageCodeIn,
                           pr.PokerDate,
                           pr.ReservedDT,
                           pr.ReservedCount,
                           'CONFIRM' AS RecStage,
                           pr.CrtTimestamp,
                           pr.CrtBy,
                           @sUpdBy AS UpdBy,
                           @sNow AS UptDT,
                           'U' AS RecordState
                    FROM dbo.PokerReserve AS pr
                    WHERE pr.AgentCodeIn = @sAgentCodeIn
                          AND pr.PokerTranRID = @pPokerTranRID
                          AND pr.RecStatus = 'A')
                INSERT INTO @vDataSet_SetPokerReserve
                (
                    PokerReserveRID,
                    GameType,
                    PokerAgentRollRID,
                    AgentCodeIn,
                    CompNo,
                    CageCodeIn,
                    PokerTranRID,
                    PokerDate,
                    ReservedDT,
                    ReservedCount,
                    RecStage,
                    CrtTimestamp,
                    CrtBy,
                    UpdBy,
                    UptDT,
                    RecordState
                )
                SELECT ctepr.RowID AS PokerReserveRID,
                       ctepr.GameType,
                       ctepr.PokerAgentRollRID,
                       ctepr.AgentCodeIn,
                       ctepr.CompNo,
                       ctepr.CageCodeIn,
                       ctepr.PokerTranRID,
                       ctepr.PokerDate,
                       ctepr.ReservedDT,
                       ctepr.ReservedCount,
                       ctepr.RecStage,
                       ctepr.CrtTimestamp,
                       ctepr.CrtBy,
                       ctepr.UpdBy,
                       ctepr.UptDT,
                       ctepr.RecordState
                FROM ctePokerReserve AS ctepr;



                SET @sPokerReserve =
                (
                    SELECT dsspr.PokerReserveRID,
                           dsspr.GameType,
                           dsspr.PokerAgentRollRID,
                           dsspr.AgentCodeIn,
                           dsspr.CompNo,
                           dsspr.CageCodeIn,
                           dsspr.PokerTranRID,
                           dsspr.PokerDate,
                           dsspr.ReservedDT,
                           dsspr.ReservedCount,
                           dsspr.RecStage,
                           dsspr.CrtTimestamp,
                           dsspr.CrtBy,
                           dsspr.UpdBy,
                           dsspr.UptDT,
                           dsspr.RecordState
                    FROM @vDataSet_SetPokerReserve AS dsspr
                    FOR XML RAW('Record'), ROOT('DataSet')
                );


                EXEC spa.SetPokerReserve @pXML = @sPokerReserve,       -- xml
                                         @pMainCompNo = @pMainCompNo,  -- int
                                         @pTestMode = 0,               -- int
                                         @pNonceToken = '',            -- varchar(64)
                                         @pErrCode = @pErrCode OUTPUT, -- int
                                         @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

                DELETE FROM @vDataSet_SetPokerReserve





                -----如(PokerReserve) pending(8) + 1在場 > (PokerTran)max人數,Pending 排尾果個(max datetime), 由pending 轉做waiting
                ;
                WITH cteReservePlayer
                AS (SELECT ROW_NUMBER() OVER (ORDER BY pr.ReservedDT DESC) AS RowNum,
                           pr.RowID AS PokerReserveRID,
                           pt.RowID AS PokerTranRID,
                           pr.ReservedCount
                    FROM dbo.PokerTran AS pt
                        INNER JOIN dbo.PokerReserve AS pr
                            ON pr.PokerTranRID = pt.RowID
                               AND pr.RecStatus = 'A'
                               AND pr.RecStage = 'PENDING'
                    WHERE pt.RowID = @pPokerTranRID),
                     ctePokerTranAgentPlayer
                AS (SELECT ptar.PokerTranRID,
                           COUNT(1) AS usercount
                    FROM dbo.PokerTranAgentRoll AS ptar
                        INNER JOIN dbo.PokerTran AS pt
                            ON pt.RowID = ptar.PokerTranRID
                    WHERE ptar.PokerTranRID = @pPokerTranRID
                          AND ptar.RecStatus = 'A'
                    GROUP BY ptar.PokerTranRID),
                     cteUpdateReserveLst
                AS (SELECT cterp.RowNum,
                           (
                               SELECT SUM(cterp2.ReservedCount)
                               FROM cteReservePlayer AS cterp2
                               WHERE cterp2.RowNum <= cterp.RowNum
                           ) + ISNULL(cteptap.usercount, 0) AS ReservedCount,
                           cterp.PokerReserveRID,
                           pt.MaxPlayer
                    FROM cteReservePlayer AS cterp
                        INNER JOIN dbo.PokerTran AS pt
                            ON pt.RowID = cterp.PokerTranRID
                        LEFT JOIN ctePokerTranAgentPlayer AS cteptap
                            ON 1 = 1),
                     ctePokerReserve
                AS (SELECT pr.RowID,
                           pr.GameType,
                           pr.PokerAgentRollRID,
                           pr.AgentCodeIn,
                           pr.CompNo,
                           pr.PokerTranRID,
                           pr.CageCodeIn,
                           pr.PokerDate,
                           pr.ReservedDT,
                           pr.ReservedCount,
                           'WAITING' AS RecStage,
                           pr.CrtTimestamp,
                           pr.CrtBy,
                           @sUpdBy AS UpdBy,
                           @sNow AS UptDT,
                           'U' AS RecordState
                    FROM dbo.PokerReserve AS pr
                        INNER JOIN cteUpdateReserveLst AS cterp
                            ON cterp.PokerReserveRID = pr.RowID
                               AND cterp.ReservedCount > cterp.MaxPlayer)
                INSERT INTO @vDataSet_SetPokerReserve
                (
                    PokerReserveRID,
                    GameType,
                    PokerAgentRollRID,
                    AgentCodeIn,
                    CompNo,
                    CageCodeIn,
                    PokerTranRID,
                    PokerDate,
                    ReservedDT,
                    ReservedCount,
                    RecStage,
                    CrtTimestamp,
                    CrtBy,
                    UpdBy,
                    UptDT,
                    RecordState
                )
                SELECT ctepr.RowID AS PokerReserveRID,
                       ctepr.GameType,
                       ctepr.PokerAgentRollRID,
                       ctepr.AgentCodeIn,
                       ctepr.CompNo,
                       ctepr.CageCodeIn,
                       ctepr.PokerTranRID,
                       ctepr.PokerDate,
                       ctepr.ReservedDT,
                       ctepr.ReservedCount,
                       ctepr.RecStage,
                       ctepr.CrtTimestamp,
                       ctepr.CrtBy,
                       ctepr.UpdBy,
                       ctepr.UptDT,
                       ctepr.RecordState
                FROM ctePokerReserve AS ctepr;

                SET @sPokerReserve =
                (
                    SELECT dsspr.PokerReserveRID,
                           dsspr.GameType,
                           dsspr.PokerAgentRollRID,
                           dsspr.AgentCodeIn,
                           dsspr.CompNo,
                           dsspr.CageCodeIn,
                           dsspr.PokerTranRID,
                           dsspr.PokerDate,
                           dsspr.ReservedDT,
                           dsspr.ReservedCount,
                           dsspr.RecStage,
                           dsspr.CrtTimestamp,
                           dsspr.CrtBy,
                           dsspr.UpdBy,
                           dsspr.UptDT,
                           dsspr.RecordState
                    FROM @vDataSet_SetPokerReserve AS dsspr
                    FOR XML RAW('Record'), ROOT('DataSet')
                );

                EXEC spa.SetPokerReserve @pXML = @sPokerReserve,       -- xml
                                         @pMainCompNo = @pMainCompNo,  -- int
                                         @pTestMode = 0,               -- int
                                         @pNonceToken = '',            -- varchar(64)
                                         @pErrCode = @pErrCode OUTPUT, -- int
                                         @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)
            END;
        END;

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


    IF OBJECT_ID('tempdb..#tempPokerAgentRoll') IS NOT NULL
        DROP TABLE #tempPokerAgentRoll;
    IF OBJECT_ID('tempdb..#tempChipAmtList') IS NOT NULL
        DROP TABLE #tempChipAmtList;
    IF OBJECT_ID('tempdb..#tempLeaveAmtList') IS NOT NULL
        DROP TABLE #tempLeaveAmtList;
    IF OBJECT_ID('tempdb..#tmpPokerCentre') IS NOT NULL
        DROP TABLE #tmpPokerCentre;


END;











GO
