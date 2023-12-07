SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProcessPokerTranAgent]
(
    @pPokerTranRID BIGINT = 0,
    @pPokaiAppRID VARCHAR(36) = '',
    @pTableRID BIGINT = 0,
	@pNewTableRID BIGINT = 0,
    @pRecStage VARCHAR(10),
    @pPokerTranAgentXML XML,
    @pChipAmtLstXML XML,
    @pLeaveAmtLstXML XML,
	@pContactLstXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
)
AS
BEGIN
    -- for dbml
    -- SELECT 0 AS RowID
    -- RETURN;

    IF ISNULL(@pPokerTranRID, 0) = 0
    BEGIN;

        WITH ctePokerTran
        AS (SELECT ROW_NUMBER() OVER (PARTITION BY TableRID ORDER BY StartDT DESC) AS RowNum,
                   RowID
            FROM dbo.PokerTran
            WHERE RecStage = 'OPEN'
                  AND TableRID = (CASE WHEN ISNULL(@pNewTableRID,0)=0 THEN @pTableRID ELSE @pNewTableRID END)
                  AND RecStatus = 'A')
        SELECT @pPokerTranRID = pt.RowID
        FROM dbo.PokerTran AS pt
            INNER JOIN ctePokerTran
                ON ctePokerTran.RowID = pt.RowID
                   AND ctePokerTran.RowNum = 1
        WHERE (
                  TableRID = (CASE WHEN ISNULL(@pNewTableRID,0)=0 THEN @pTableRID ELSE @pNewTableRID END)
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
                  AND TableRID = (CASE WHEN ISNULL(@pNewTableRID,0)=0 THEN @pTableRID ELSE @pNewTableRID END)
                  AND RecStatus = 'A')
        SELECT @pPokaiAppRID = pt.PokaiAppRID
        FROM dbo.PokerTran AS pt
            INNER JOIN ctePokerTran
                ON ctePokerTran.RowID = pt.RowID
                   AND ctePokerTran.RowNum = 1
        WHERE (
                  TableRID = (CASE WHEN ISNULL(@pNewTableRID,0)=0 THEN @pTableRID ELSE @pNewTableRID END)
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
			@sAuthAgentCodeIn VARCHAR(14),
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
            @sPokerTranAgentRecstage_org VARCHAR(10),
			@sPokerTran XML
			;
     DECLARE @sPokerTranReturnRowID TABLE
    (
        RowID BIGINT
		
    );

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
		CrtBy			  BIGINT,
		CrtTimestamp	  DATETIME2(7),
		PlayType		  VARCHAR(10),
		CustType		  VARCHAR(10),
		CustRid			  BIGINT,
		CustCName		  NVARCHAR(50),
		CustNickName	  NVARCHAR(50),
		SMSStage		  VARCHAR(10),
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
		CardCode NVARCHAR(5),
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
		ReqNoCommAmt NUMERIC(18, 4),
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
		PlayType		  VARCHAR(10),
		CustType		  VARCHAR(10),
		CustRid			  BIGINT,
		CustCName		  NVARCHAR(50),
		CustNickName	  NVARCHAR(50),
		CustIDType		  VARCHAR(10),
		CustIDNo		  VARCHAR(30),
		CustRemark		  NVARCHAR(500)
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
	CREATE TABLE #tempContactList
    (
        CustRID BIGINT,
        CrtDate DATETIME2(7),
		ExtType VARCHAR(30),
		ExtValue NVARCHAR(200),
        VoidBy BIGINT,
        VoidDT DATETIME2(7)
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
            UpdDT,
			PlayType,
			CustType,
			CustRid,
			CustCName,
			CustNickName,
			CustIDType,
			CustIDNo,
			CustRemark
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
               T.tmp.value('@UpdDT', 'datetime2(7)') AS UpdDT,
			   T.tmp.value('@PlayType', 'VARCHAR(10)') AS PlayType,
			   T.tmp.value('@CustType', 'VARCHAR(10)') AS CustType,
			   T.tmp.value('@CustRid', 'BIGINT') AS CustRid,
			   T.tmp.value('@CustCName', 'NVARCHAR(50)') AS CustCName,
			   T.tmp.value('@CustNickName', 'NVARCHAR(50)') AS CustNickName,
			   T.tmp.value('@CustIDType', 'VARCHAR(10)') AS CustIDType,
			   UPPER(T.tmp.value('@CustIDNo', 'VARCHAR(30)')) AS CustIDNo, -- UPDATED on 26/03/2021 全部要入大楷
			   T.tmp.value('@CustRemark', 'NVARCHAR(500)') AS CustRemark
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
	
	    IF @pContactLstXML IS NOT NULL
    BEGIN
        INSERT INTO #tempContactList
        (
            CustRID,
            ExtType,
			ExtValue,
            VoidBy,
            VoidDT        )
        SELECT T.tmp.value('@CustRID', 'BIGINT') AS CustRID,
			   T.tmp.value('@ExtType', 'VARCHAR(30)') AS ExtType,
			   T.tmp.value('@ExtValue', 'NVARCHAR(200)') AS ExtValue,
               T.tmp.value('@VoidBy', 'bigint') AS VoidBy,
               T.tmp.value('@VoidDT', 'datetime2(7)') AS VoidDT
        FROM @pContactLstXML.nodes('/DataSet/Record') AS T(tmp);
    END;

	--checking PokerAgentRollRID = null / AgentCodeIn null
    SELECT @sPokerTranAgentRollRID = tpar.PokerTranAgentRollRID,
           @sUpdBy = tpar.UpdBy,
           @sUpdDT = tpar.UpdDT,
           @sPokerAgentRollRID = tpar.PokerAgentRollRID,
		   @sAgentCodeIn = tpar.AgentCodeIn,
		   @sAuthAgentCodeIn = tpar.AuthAgentCodeIn
    FROM #tempPokerAgentRoll AS tpar
        --LEFT JOIN dbo.PokerAgentRoll AS par
        --    ON par.AgentCodeIn = tpar.AgentCodeIn
        --       AND par.RecStatus = 'A';
    --	 SELECT @sNewPokerTranAgentRoll,@sPokerTranAgentRollRID,@sPokerAgentRollRID
	IF ISNULL(@sAgentCodeIn,'') = '' BEGIN
		SELECT @sAgentCodeIn = ma.wUpLvlAgentCodeIn
		FROM Rollsmary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @sAuthAgentCodeIn AND ma.wType = 'AUTH' AND ISNULL(@sAuthAgentCodeIn,'') <> ''

		UPDATE tpar SET
			tpar.AgentCodeIn = @sAgentCodeIn
		FROM #tempPokerAgentRoll tpar
		WHERE tpar.AuthAgentCodeIn = @sAuthAgentCodeIn
	END

	--IF (ISNULL(@sPokerAgentRollRID,0) = 0) BEGIN
	--	SELECT @sPokerAgentRollRID = par.RowID
	--	FROM dbo.PokerAgentRoll par 
	--	WHERE par.AgentCodeIn = @sAgentCodeIn AND par.RecStatus = 'A'

	--	UPDATE tpar SET
	--		tpar.PokerAgentRollRID = @sPokerAgentRollRID
	--	FROM #tempPokerAgentRoll tpar
	--	WHERE tpar.AgentCodeIn = @sAgentCodeIn 
	--END

	DECLARE @sCapitalChipAmt NUMERIC(18,6)
	DECLARE @sCapitalTableChipAmt NUMERIC(18,6)

	DECLARE @sPrevCapitalChipAmt NUMERIC(18,6)
	DECLARE @sPrevCapitalTableChipAmt NUMERIC(18,6)

	DECLARE @sSMSRefRowID BIGINT, @sProcessCase CHAR(1) -- I , U, C

	DECLARE @sIsExistCustomer CHAR(1) = 'N'
	DECLARE @sCustomerRID BIGINT
	DECLARE @sXML_Customer XML, @sXML_CustomerID XML, @sXML_CustomerRelate XML, @sXML_CustomerExt XML


    SET @sCapitalChipAmt = 
		ISNULL((
			--SELECT SUM(tcal.Amt * (CASE WHEN tcal.RecordState = 'D' AND ISNULL(tcal.PokerAgentRollCapitalRID,0) <> 0 THEN -1 ELSE 1 END)) AS ChipAmt
			SELECT SUM(Amt)AS TableChipAmt  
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
			LEFT JOIN #tempLeaveAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			AND parc.RecStatus = 'A' AND parc.RecType = 'LEAVE'
		),0)

			--SELECT @sCapitalChipAmt,@sCapitalTableChipAmt

			--SELECT @sPokerTranAgentRollRID

			--SELECT SUM(Amt)
			--FROM #tempChipAmtList tcal WHERE tcal.RecordState <> 'D'

			--SELECT SUM(parc.Amt)
			--FROM dbo.PokerAgentRollCapital AS parc 
			--LEFT JOIN #tempChipAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			--WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			--AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			--AND parc.RecStatus = 'A' AND parc.RecType = 'CAPITAL'

			--SELECT SUM(Amt)
			--FROM #tempLeaveAmtList tlal 
			--WHERE tlal.RecordState <>'D'

			--SELECT SUM(parc.Amt)
			--FROM dbo.PokerAgentRollCapital AS parc 
			--LEFT JOIN #tempChipAmtList AS tcal ON tcal.PokerAgentRollCapitalRID = parc.RowID
			--WHERE tcal.PokerAgentRollCapitalRID IS NULL 
			--AND parc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
			--AND parc.RecStatus = 'A' AND parc.RecType = 'LEAVE'

			--RETURN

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
                  pt.TableRID = (CASE WHEN ISNULL(@pNewTableRID,0)=0 THEN @pTableRID ELSE @pNewTableRID END)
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
        WHERE TableRID = (CASE WHEN ISNULL(@pNewTableRID,0)=0 THEN @pTableRID ELSE @pNewTableRID END)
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

	----一卡多客, 所以唔洗check
    --IF (@sNewPokerTranAgentRoll > 0 AND ISNULL(@sPokerTranAgentRollRID, 0) = 0)
    --BEGIN
    --    SET @pErrCode = 1001;
    --    SET @pErrMsg = N'已有紀錄.';
    --    RETURN;
    --END;



    SET @sBeginTranCount = @@trancount;

    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

		--新增實名客人
		IF (SELECT COUNT(1)
			FROM #tempPokerAgentRoll AS tpar
			WHERE tpar.PlayType = 'AGENT' AND tpar.CustType = 'CUST' AND ISNULL(tpar.CustRid, 0) = 0) > 0 BEGIN

			PRINT N'新增實名客人'
			
			SELECT @sIsExistCustomer = 'Y', @sCustomerRID = c.RowID
			FROM #tempPokerAgentRoll AS tpar
			INNER JOIN dbo.Customer AS c 
				ON c.CustName = tpar.CustCName
			INNER JOIN dbo.CustomerID AS ci 
				ON ci.CustomerRID = c.RowID 
				AND ci.IDType = tpar.CustIDType 
				AND ci.IDNo = tpar.CustIDNo
			WHERE ci.RecStatus = 'A'
				AND c.RecStatus = 'A'

			DECLARE @CustomerRowId TABLE ( RowID BIGINT)

			IF @sIsExistCustomer = 'N' BEGIN
				SELECT @sXML_Customer = (
					SELECT
						0 AS RowID,
						'' AS CustomerID,
						tpar.CustCName AS CustName,
						tpar.CustNickName AS NickName,
						'' AS BirthDate,
						@sNow AS CrtTimestamp,
						'' AS Nationality,
						'' AS PlaceOfBirth,
						'-' AS Sex,
						'' AS Lang,
						'' AS SMSLang,
						'N' AS IsOwner,
						0 AS Introducer,
						tpar.CustRemark,
						'' AS ProvinceCode,
						'' AS CityCode,
						'' AS CountyCode,
						'' AS Remark,
						'A' AS RecStatus,
						tpar.UpdBy AS UpdBy,
						@sNow AS UpdDt, 
						'I' AS RecordState
					FROM #tempPokerAgentRoll AS tpar 
					FOR XML RAW('Record'), ROOT('DataSet')
				)

				INSERT INTO @CustomerRowId
                (
                    RowID
                )
                EXEC spa.SetCustomer
                    @pXML = @sXML_Customer,               -- xml
                    @pActionType = 'I', --char
                    @pMainCompNo = @pMainCompNo,          -- int
                    @pTestMode = @pTestMode,              --int
                    @pNonceToken = '',                    -- varchar(64)
                    @pErrCode = @pErrCode OUTPUT,         -- int
                    @pErrMsg = @pErrMsg OUTPUT;           -- nvarchar(200)

				PRINT @pErrMsg

				SELECT @sCustomerRID = RowID FROM @CustomerRowId AS cri

				SET @sXML_CustomerID = '';
				SELECT
				    @sXML_CustomerID = (
				        SELECT
				            0 AS RowID,
				            @sCustomerRID AS CustomerRID,
				            @sNow AS CrtTimestamp,
				            tpar.CustIDType AS IDType,
				            tpar.CustIDNo AS IDNo,
				            '' AS IDNationality,
				            tpar.CustCName AS IDName,
				            'A' AS RecStatus,
				            tpar.UpdBy,
				            @sNow AS UpdDT,
							'I' AS RecordState
				        FROM #tempPokerAgentRoll AS tpar
				        FOR XML RAW('Record'), ROOT('DataSet')
				    );

				EXEC spa.SetCustomerID
				    @pXML = @sXML_CustomerID,               -- xml
				   --  @pActionType = 'I', -- char(1)
				    @pMainCompNo = @pMainCompNo,            -- int
				    @pTestMode = @pTestMode,                -- int
				    @pIsReturnRID = 'N',                    -- char(1)
				    @pNonceToken = '',                      -- varchar(64)
				    @pErrCode = @pErrCode OUTPUT,           -- int
				    @pErrMsg = @pErrMsg OUTPUT;             -- nvarchar(200)

								
				SET @sXML_CustomerExt = '';
				SELECT
				    @sXML_CustomerExt = (
				        SELECT
				            0 AS RowID,
				            @sCustomerRID AS CustomerRID,
				            @sNow AS CrtTimestamp,
				            tcl.ExtType AS ExtType,
				            tcl.ExtValue AS ExtValue,
				            tcl.VoidBy AS UpdBy,
				            @sNow AS UpdDT,
							'I' AS RecordState
				        FROM #tempContactList AS tcl
				        FOR XML RAW('Record'), ROOT('DataSet')
				    );

				EXEC spa.SetCustomerExt
				    @pXML = @sXML_CustomerExt,               -- xml
					@pPitTranRID = 0, -- added by Ryan on 21/01/2021, 呢個SP 同場面冇關, 入0 就OK
				    @pMainCompNo = @pMainCompNo,            -- int
				    @pTestMode = @pTestMode,                -- int
				    @pNonceToken = '',                      -- varchar(64)
				    @pErrCode = @pErrCode OUTPUT,           -- int
				    @pErrMsg = @pErrMsg OUTPUT;             -- nvarchar(200)

			END

			UPDATE tpar SET tpar.CustRid = @sCustomerRID
			FROM #tempPokerAgentRoll tpar WHERE ISNULL(CustRid,0) = 0

			SET @sXML_CustomerRelate = '';
			SELECT
			    @sXML_CustomerRelate = (
			        SELECT
			            @sCustomerRID AS  CustomerRID,
			            tpar.AgentCodeIn,
			            'A' AS RecStatus,
						'OTHER' AS RecType,
			            tpar.UpdBy,
			            @sNow AS UpdDT,
			            'I' AS RecordState
			        FROM #tempPokerAgentRoll tpar
			        FOR XML RAW('Record'), ROOT('DataSet')
			    );

			EXEC spa.SetCustomerRelate
			    @pXML = @sXML_CustomerRelate, -- xml
			    @pMainCompNo = @pMainCompNo,  -- int
			    @pTestMode = @pTestMode,      --int
			    @pNonceToken = '',            -- varchar(64)
			    @pErrCode = @pErrCode OUTPUT, -- int
			    @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)

		END


		--編輯實名客人Ext
		IF (SELECT COUNT(1)
			FROM #tempPokerAgentRoll AS tpar
			WHERE tpar.PlayType = 'AGENT' AND tpar.CustType = 'CUST' AND ISNULL(tpar.CustRid, 0) <> 0) > 0 BEGIN

			SET @sXML_CustomerExt = '';
				SELECT
				    @sXML_CustomerExt = (
				        SELECT
				            0 AS RowID,
				            tcl.CustRID AS CustomerRID,
				            ISNULL(tcl.CrtDate,@sNow) AS CrtTimestamp,
				            tcl.ExtType AS ExtType,
				            tcl.ExtValue AS ExtValue,
				            tcl.VoidBy AS UpdBy,
				            @sNow AS UpdDT,
							CASE WHEN ISNULL(ce.RowID,0)=0 THEN 'I' ELSE 'U' END AS RecordState
				        FROM #tempContactList AS tcl
						LEFT JOIN dbo.CustomerExt ce ON ce.CustomerRID = tcl.CustRID AND ce.ExtType = tcl.ExtType
				        FOR XML RAW('Record'), ROOT('DataSet')
				    );

				EXEC spa.SetCustomerExt
				    @pXML = @sXML_CustomerExt,               -- xml
				    @pMainCompNo = @pMainCompNo,            -- int
				    @pTestMode = @pTestMode,                -- int
				    @pNonceToken = '',                      -- varchar(64)
				    @pErrCode = @pErrCode OUTPUT,           -- int
				    @pErrMsg = @pErrMsg OUTPUT;             -- nvarchar(200)
		End

        --新增 
        IF (
               --@sNewPokerTranAgentRoll = 0 AND 
               ISNULL(@sPokerTranAgentRollRID, 0) = 0
               --AND ISNULL(@sPokerAgentRollRID, 0) = 0
           )
        BEGIN
			PRINT N'新增 '
			SET @sProcessCase = 'I'
            --Insert PokerAgentRoll
			IF(ISNULL(@sPokerAgentRollRID, 0) = 0)
            BEGIN

                EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sRowID OUTPUT;

                SET @sPokerAgentRollRID = @sRowID;

                ;WITH cteDayRate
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
                           WHEN ISNULL(pa.ExcludePokerComm, 'N') = 'Y' THEN
                               0
                           ELSE
                               CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))
                       END,
                       CASE
                           WHEN ISNULL(pa.ExcludePokerComm, 'N') = 'Y' THEN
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
                    LEFT JOIN dbo.PokerAgent AS pa
                        ON pa.AgentCodeIn = tpta.AgentCodeIn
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
						   '' AS CardCode,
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
					CrtBy,
					CrtTimestamp,
					PlayType,
					CustType,
					CustRid,
					CustCName,
					CustNickName,
					SMSStage,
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
					   @sUpdBy,	
					   @sUpdDT,
					   tpar.PlayType,
					   tpar.CustType,
					   tpar.CustRid,
					   tpar.CustCName,
					   tpar.CustNickName,
					   '' AS SMSStage,
                       'I'                               -- RecordState - varchar(1)
                FROM #tempPokerAgentRoll AS tpar;

				SET @sSMSRefRowID = @sPokerTranAgentRollRID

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
						   dspta.CrtBy,
						   dspta.CrtTimestamp,
						   dspta.PlayType,
						   dspta.CustType,
						   dspta.CustRid,
						   dspta.CustCName,
						   dspta.CustNickName,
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
						   dspta.PokerTranAgentRollRID,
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
			              AND (pr.RecStatus = 'A'  OR (pr.RecStatus='T' AND pr.RecStage='ACTIVE')))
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
			    ;WITH cteReservePlayer
			    AS (SELECT ROW_NUMBER() OVER (ORDER BY pr.ReservedDT DESC) AS RowNum,
			               pr.RowID AS PokerReserveRID,
			               pt.RowID AS PokerTranRID,
			               pr.ReservedCount
			        FROM dbo.PokerTran AS pt
			            INNER JOIN dbo.PokerReserve AS pr
			                ON pr.PokerTranRID = pt.RowID
			                   AND (pr.RecStatus = 'A'
			                   AND pr.RecStage = 'PENDING') 
					 WHERE pt.RowID = @pPokerTranRID
					 ),ctePokerTranAgentPlayer  AS (
							 SELECT ptar.PokerTranRID,
								   COUNT(1) AS usercount
							FROM dbo.PokerTranAgentRoll AS ptar
								INNER JOIN dbo.PokerTran AS pt	ON pt.RowID = ptar.PokerTranRID
							WHERE ptar.PokerTranRID = @pPokerTranRID
								  AND ptar.RecStatus = 'A'
							GROUP BY ptar.PokerTranRID
					),ctePokerReserveActivePlayer AS (
						 SELECT pr.PokerTranRID,
								   COUNT(1) AS usercount
							FROM dbo.PokerReserve AS pr
								INNER JOIN dbo.PokerTran AS pt	ON pt.RowID = pr.PokerTranRID
							WHERE pr.PokerTranRID = @pPokerTranRID
								  AND pr.RecStatus = 'T' AND pr.RecStage='ACTIVE'
							GROUP BY pr.PokerTranRID					
					),ctePokerActivePlayerCount AS(
					SELECT ISNULL(cteptap.PokerTranRID,cteprap.PokerTranRID) AS PokerTranRID,(ISNULL(cteptap.usercount,0) +ISNULL(cteprap.usercount,0)) AS usercount
					FROM ctePokerTranAgentPlayer cteptap
					FULL JOIN ctePokerReserveActivePlayer cteprap ON cteprap.PokerTranRID = cteptap.PokerTranRID 					
					),
			         cteUpdateReserveLst  AS (
					 SELECT cterp.RowNum,
			               (
			                   SELECT SUM(cterp2.ReservedCount)
			                   FROM cteReservePlayer AS cterp2
			                   WHERE cterp2.RowNum <= cterp.RowNum
			               ) + ISNULL(ctepapc.usercount, 0) AS ReservedCount,
			               cterp.PokerReserveRID,
			               pt.MaxPlayer
			        FROM cteReservePlayer AS cterp
			            INNER JOIN dbo.PokerTran AS pt
			                ON pt.RowID = cterp.PokerTranRID
			            LEFT JOIN ctePokerActivePlayerCount AS ctepapc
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
        --修改 離場------------------------------------------------------------------------------------------------------------------------------------------------------------------------
        IF (
               ISNULL(@sPokerTranAgentRollRID, 0) <> 0
               AND ISNULL(@sPokerAgentRollRID, 0) <> 0
           )
        BEGIN
			PRINT N'修改/離場'
			SET @sProcessCase = 'U'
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

				--SELECT * FROM @vDataSet_SetPokerAgentRollCapital


                SET @sPokerAgentRollCapital =
                (
                    SELECT dspta.RowID,
                           dspta.PokerAgentRollRID,
                           dspta.PokerTranAgentRollRID,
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
				CardCode,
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
                    par.StartDT,                                      -- StartDT - datetime2(7)
                    par.EndDT,                                               -- EndDT - datetime2(7)
                   ISNULL(tpar.SysRemark, ''),                        -- SysRemark - nvarchar(200)
                   ISNULL(tpar.SMSRemark, ''),                        -- SMSRemark - nvarchar(200)
                   par.RecStatus,                                               -- RecStatus - char(1)
                   par.RecStage,                                     -- RecStage - varchar(10)
                   CASE
                       WHEN ISNULL(pa.ExcludePokerComm, 'N') = 'Y' THEN
                           0
                       ELSE
                           CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))
                   END,
                   CASE
                       WHEN ISNULL(pa.ExcludePokerComm, 'N') = 'Y' THEN
                           0
                       ELSE
                           CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))
                   END,
                   tpar.IsOwner,                                      -- IsOwner - char(1)
                   par.CrtBy,                                         -- CrtBy - bigint
                   par.CrtTimestamp,                                  -- CrtTimestamp - datetime2(7)
                   @sUpdBy,                                           -- UpdBy - bigint
                   @sUpdDT,                                           -- UpdDT - datetime2(7)
				   par.CardCode,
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
                LEFT JOIN dbo.PokerAgent AS pa
                    ON pa.AgentCodeIn = tpar.AgentCodeIn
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
					   dspta.CardCode,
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
				PlayType,
				CustType,
				CustRid,
				CustCName,
				CustNickName,
				SMSStage,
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
				   tpar.PlayType,
				   tpar.CustType,
				   tpar.CustRid,
				   tpar.CustCName,
				   tpar.CustNickName,
				   ptar.SMSStage,
                   'U'
            FROM #tempPokerAgentRoll AS tpar
                INNER JOIN dbo.PokerTranAgentRoll AS ptar
                    ON ptar.RowID = tpar.PokerTranAgentRollRID; --	WHERE tpar.EndDT IS NOT NULL

			SELECT @sPrevCapitalChipAmt = ptar.ChipAmt, @sPrevCapitalTableChipAmt = ptar.TableChipAmt
			FROM #tempPokerAgentRoll AS tpar
            INNER JOIN dbo.PokerTranAgentRoll AS ptar ON ptar.RowID = tpar.PokerTranAgentRollRID

			SELECT @sSMSRefRowID = tpar.PokerTranAgentRollRID
			FROM #tempPokerAgentRoll AS tpar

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
					   tptc.PlayType,
					   tptc.CustType,
					   tptc.CustRid,
					   tptc.CustCName,
					   tptc.CustNickName,
					   tptc.SMSStage,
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




										   

            -----Update PokerReserve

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
			SELECT pr.RowID,
                   pr.GameType,
                   pr.PokerAgentRollRID,
                   pr.AgentCodeIn,
                   pr.CompNo,
				   pr.CageCodeIn,
                   pr.PokerTranRID,
                   pr.PokerDate,
                   pr.ReservedDT,
                   pr.ReservedCount,              
                   'TERM',
                   pr.CrtTimestamp,
                   pr.UpdBy,
				   pr.CrtBy,
                   pr.UpdDT,
				   'U' AS RecordState				   
			FROM dbo.PokerReserve pr
			INNER JOIN #tempPokerAgentRoll tpar ON tpar.AgentCodeIn=pr.AgentCodeIn
			INNER JOIN dbo.PokerTran pt ON pt.RowID=pr.PokerTranRID
			WHERE (pt.PokaiAppRID=@pPokaiAppRID OR ISNULL(@pPokaiAppRID,'')='') AND 
				  (pt.RowID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0) 
				  AND pr.RecStage='ACTIVE' AND pr.RecStatus='T' 
				  AND tpar.PokerTranAgentRollStatus='T'


				SET @sPokerReserve =
				(SELECT   dsspr.PokerReserveRID AS  PokerReserveRID,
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
				)

				
				EXEC spa.SetPokerReserve @pXML = @sPokerReserve,                 -- xml
				                         @pMainCompNo = @pMainCompNo,             -- int
				                         @pTestMode = 0,               -- int
				                         @pNonceToken = '',            -- varchar(64)
				                         @pErrCode = @pErrCode OUTPUT, -- int
				                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
				


        END;
        ELSE
   --     --轉枱------------------------------------------------------------------------------------------------------------------------------------------------------------------
   --     IF (
   --            ISNULL(@sPokerTranAgentRollRID, 0) = 0
   --            AND ISNULL(@sPokerAgentRollRID, 0) <> 0
   --        )
   --     BEGIN

			--SET @sProcessCase = 'I'
   --         --Update PokerTranAgentRoll TERM OLD PokerTranAgentRoll
   ----         INSERT INTO @vDataSet_SetPokerTranAgentRoll
   ----         (
   ----             RowID,
   ----             PokerAgentRollRID,
   ----             PokerTranRID,
   ----             AgentCodeIn,
   ----             SeatID,
   ----             SeatType,
   ----             RecStatus,
   ----             StartDT,
   ----             EndDT,
   ----             ChipAmt,
   ----             TableChipAmt,
   ----             WinLossAmt,
   ----             UpdBy,
   ----             UpdDT,
   ----             RecordState
   ----         )
   ----         SELECT ptar.RowID,
   ----                ptar.PokerAgentRollRID,
   ----                ptar.PokerTranRID,
   ----                tpar.AgentCodeIn,
   ----                tpar.SeatID,
   ----                tpar.SeatType,
   ----                'T' AS RecStatus,
   ----                ptar.StartDT,
   ----                @sNow AS EndDT,
   ----                ptar.ChipAmt,
   ----                ptar.TableChipAmt,
   ----                ptar.WinLossAmt,
   ----                tpar.UpdBy,
   ----                tpar.UpdDT,
   ----                'U'
   ----         FROM #tempPokerAgentRoll AS tpar
   ----             INNER JOIN dbo.PokerTranAgentRoll AS ptar
   ----                 ON ptar.PokerAgentRollRID = tpar.PokerAgentRollRID
   ----                    AND ptar.RecStatus = 'A';

			----IF (SELECT COUNT(1) FROM #tempPokerAgentRoll AS tpar
   ----             INNER JOIN dbo.PokerTranAgentRoll AS ptar
   ----                 ON ptar.PokerAgentRollRID = tpar.PokerAgentRollRID
   ----                    AND ptar.RecStatus = 'A') > 0 BEGIN
			----		   SET @sProcessCase = 'C'
			----END
			----ELSE BEGIN
			----	SET @sProcessCase = 'I'
			----END

			----SELECT @sPrevCapitalChipAmt = ptar.ChipAmt, @sPrevCapitalTableChipAmt = ptar.TableChipAmt
			----FROM #tempPokerAgentRoll AS tpar
   ----         INNER JOIN dbo.PokerTranAgentRoll AS ptar ON ptar.RowID = tpar.PokerTranAgentRollRID AND ptar.RecStatus = 'A';

   ----         SET @sPokerTranAgentRoll =
   ----         (
   ----             SELECT tptc.RowID,
   ----                    tptc.PokerTranRID,
   ----                    tptc.PokerAgentRollRID,
   ----                    tptc.AgentCodeIn,
   ----                    tptc.SeatID,
   ----                    tptc.SeatType,
   ----                    tptc.RecStatus,
   ----                    tptc.StartDT,
   ----                    tptc.EndDT,
   ----                    tptc.ChipAmt,
   ----                    tptc.TableChipAmt,
   ----                    tptc.WinLossAmt,
   ----                    tptc.UpdBy,
   ----                    tptc.UpdDT,
   ----                    tptc.RecordState
   ----             FROM @vDataSet_SetPokerTranAgentRoll AS tptc
   ----             FOR XML RAW('Record'), ROOT('DataSet')
   ----         );



   ----         EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll,
   ----                                        @pMainCompNo = @pMainCompNo,
   ----                                        @pTestMode = 0,
   ----                                        @pNonceToken = '',
   ----                                        @pErrCode = @pErrCode OUTPUT,
   ----                                        @pErrMsg = @pErrMsg OUTPUT;
   ----         EXEC spa.GetRowID @pMainCompNo, 'PokerTranAgentRoll', @sRowID OUTPUT;
   ----         DELETE FROM @vDataSet_SetPokerTranAgentRoll;
   --         --Insert PokerTranAgentRoll


   --         INSERT INTO @vDataSet_SetPokerTranAgentRoll
   --         (
   --             RowID,
   --             PokerTranRID,
   --             PokerAgentRollRID,
   --             AgentCodeIn,
   --             SeatID,
   --             SeatType,
   --             RecStatus,
   --             StartDT,
   --             EndDT,
   --             ptar.ChipAmt,
   --             ptar.TableChipAmt,
   --             ptar.WinLossAmt,
   --             UpdBy,
   --             UpdDT,
			--	CrtBy,
			--	CrtTimestamp,
			--	PlayType,
			--	CustType,
			--	CustRid,
			--	CustCName,
			--	CustNickName,
			--	SMSStage,
   --             RecordState
   --         )
   --         SELECT @sRowID,          -- RowID - bigint								
   --                @pPokerTranRID,
   --                @sPokerAgentRollRID,
   --                @sAgentCodeIn,    -- AgentCodeIn - varchar(14)				
   --                tpar.SeatID,
   --                tpar.SeatType,
   --                CASE
   --                    WHEN tpar.RecStage = 'TERM' THEN
   --                        'T'
   --                    ELSE
   --                        'A'
   --                END,
   --                @sNow AS StartDT, -- StartDT - datetime2(7)
   --                tpar.EndDT,       -- EndDT - datetime2(7)		
   --                @sCapitalChipAmt,
   --                @sCapitalTableChipAmt,
   --                CASE
   --                    WHEN tpar.RecStage = 'TERM' THEN
   --                        @sCapitalTableChipAmt - @sCapitalChipAmt
   --                    ELSE
   --                       0
   --                END AS WinLossAmt,
   --                @sUpdBy,          -- UpdBy - bigint
   --                @sUpdDT,          -- UpdDT - datetime2(7)

   --                'I'               -- RecordState - varchar(1)
   --         FROM #tempPokerAgentRoll AS tpar;

			--SET @sSMSRefRowID = @sRowID

   --         SET @sPokerTranAgentRoll =
   --         (
   --             SELECT dspta.RowID,
   --                    dspta.PokerTranRID,
   --                    dspta.PokerAgentRollRID,
   --                    dspta.AgentCodeIn,
   --                    dspta.SeatID,
   --                    dspta.SeatType,
   --                    dspta.RecStatus,
   --                    dspta.StartDT,
   --                    dspta.EndDT,
   --                    dspta.UpdBy,
   --                    dspta.UpdDT,
   --                    dspta.RecordState
   --             FROM @vDataSet_SetPokerTranAgentRoll AS dspta
   --             FOR XML RAW('Record'), ROOT('DataSet')
   --         );


   --         EXEC spa.SetPokerTranAgentRoll @pXML = @sPokerTranAgentRoll, -- xml
   --                                        @pMainCompNo = @pMainCompNo,  -- int
   --                                        @pTestMode = 0,               -- int
   --                                        @pNonceToken = '',            -- varchar(64)
   --                                        @pErrCode = @pErrCode OUTPUT, -- int
   --                                        @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)	



   --         -- Update PokerAgentRoll
   --         ;
   --         WITH cteDayRate
   --         AS (SELECT wCurr AS wCurrCode,
   --                    wToCurr AS wToCurrCode,
   --                    wFxRate
   --             FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now()) ),
   --              PokerTranCurr
   --         AS (SELECT ctedr.wCurrCode AS ChipCode,
   --                    ctedr.wToCurrCode AS CurrCode,
   --                    ctedr.wFxRate AS FxRate
   --             FROM dbo.PokerTran AS pt
   --                 INNER JOIN cteDayRate AS ctedr
   --                     ON pt.CurrCode = ctedr.wCurrCode
   --             WHERE RowID = @pPokerTranRID),
   --              cteChipAmt
   --         AS (SELECT par.RowID AS PokerAgentRollRID,
   --                    ISNULL(SUM(ptc.Amt), 0) AS Amt
   --             FROM #tempPokerAgentRoll AS tpar
   --                 INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
   --                     ON par.RowID = tpar.PokerAgentRollRID
   --                 LEFT JOIN dbo.PokerAgentRollCapital AS ptc (NOLOCK)
   --                     ON ptc.PokerAgentRollRID = par.RowID
   --             WHERE ptc.RecStatus = 'A'
   --                   AND ptc.RecType = 'CAPITAL'
   --                   AND ptc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
   --             GROUP BY par.RowID),
   --              cteLeaveAmt
   --         AS (SELECT par.RowID AS PokerAgentRollRID,
   --                    ISNULL(SUM(ptc.Amt), 0) AS Amt
   --             FROM #tempPokerAgentRoll AS tpta
   --                 INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
   --                     ON par.RowID = tpta.PokerAgentRollRID
   --                 LEFT JOIN dbo.PokerAgentRollCapital AS ptc (NOLOCK)
   --                     ON ptc.PokerAgentRollRID = par.RowID
   --             WHERE ptc.RecStatus = 'A'
   --                   AND ptc.RecType = 'LEAVE'
   --                   AND ptc.PokerTranAgentRollRID = @sPokerTranAgentRollRID
   --             GROUP BY par.RowID)
   --         INSERT INTO @vDataSet_SetPokerAgentRoll
   --         (
   --             RowNum,
   --             RowID,
   --             AgentCodeIn,
   --             AuthAgentCodeIn,
   --             CompNo,
   --             CageCodeIn,
   --             CurrCode,
   --             ChipCode,
   --             FxRate,
   --             CapitalAmt,
   --             ChipAmt,
   --             TableChipAmt,
   --             WinLossAmt,
   --             StartDT,
   --             EndDT,
   --             SysRemark,
   --             SMSRemark,
   --             RecStatus,
   --             RecStage,
   --             CompCommRate,
   --             AgentCommRate,
   --             IsOwner,
   --             CrtBy,
   --             CrtTimestamp,
   --             UpdBy,
   --             UpdDT,
   --             RecordState
   --         )
   --         SELECT ROW_NUMBER() OVER (ORDER BY tpar.PokerAgentRollRID) AS RowNum,
   --                tpar.PokerAgentRollRID AS RowID,                   -- RowID - bigint					
   --                par.AgentCodeIn,                                   -- AgentCodeIn - varchar(14)
   --                ISNULL(tpar.AuthAgentCodeIn, par.AuthAgentCodeIn), -- AuthAgentCodeIn - varchar(14)
   --                tpar.CompNo,
   --                tpar.CageCodeIn,
   --                ptc.CurrCode AS CurrCode,
   --                ptc.ChipCode AS ChipCode,
   --                ptc.FxRate AS FxRate,
   --                tpar.CapitalAmt,                                   -- CapitalAmt - numeric(18, 4)
   --                --ISNULL(cteChipAmt.Amt, 0) AS ChipAmt,              -- ChipAmt - numeric(18, 4)
			--	   0 AS ChipAmt,
   --                --ISNULL(cteLeaveAmt.Amt, 0) AS TableChipAmt,        -- TableChipAmt - numeric(18, 4)
			--	   0 AS TableChipAmt,
   --                CASE
   --                    WHEN tpar.RecStage = 'TERM' THEN
   --                        ISNULL(cteLeaveAmt.Amt, 0) - ISNULL(cteChipAmt.Amt, 0)
   --                    ELSE
   --                        par.WinLossAmt
   --                END AS WinLossAmt,                                 -- WinLossAmt - numeric(18, 4)
   --                par.StartDT,                                      -- StartDT - datetime2(7)
   --                par.EndDT,                                        -- EndDT - datetime2(7)
   --                ISNULL(tpar.SysRemark, ''),                        -- SysRemark - nvarchar(200)
   --                ISNULL(tpar.SMSRemark, ''),                        -- SMSRemark - nvarchar(200)
   --                CASE
   --                    WHEN tpar.RecStage = 'TERM' THEN
   --                        'T'
   --                    ELSE
   --                        'A'
   --                END,                                               -- RecStatus - char(1)
   --                tpar.RecStage,                                     -- RecStage - varchar(10)
   --                CASE
   --                    WHEN ISNULL(pa.ExcludePokerComm, 'N') = 'Y' THEN
   --                        0
   --                    ELSE
   --                        CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4))
   --                END,
   --                CASE
   --                    WHEN ISNULL(pa.ExcludePokerComm, 'N') = 'Y' THEN
   --                        0
   --                    ELSE
   --                        CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))
   --                END,
   --                tpar.IsOwner,                                      -- IsOwner - char(1)
   --                par.CrtBy,                                         -- CrtBy - bigint
   --                par.CrtTimestamp,                                  -- CrtTimestamp - datetime2(7)
   --                @sUpdBy,                                           -- UpdBy - bigint
   --                @sUpdDT,                                           -- UpdDT - datetime2(7)
   --                'U' AS RecordState                                 -- RecordState - varchar(1)
   --         FROM #tempPokerAgentRoll AS tpar
   --             INNER JOIN SUNERP.dbo.PokerAgentRoll AS par
   --                 ON par.RowID = tpar.PokerAgentRollRID
   --             LEFT JOIN cteChipAmt
   --                 ON cteChipAmt.PokerAgentRollRID = par.RowID
   --             LEFT JOIN cteLeaveAmt
   --                 ON cteLeaveAmt.PokerAgentRollRID = par.RowID
   --             LEFT JOIN PokerTranCurr AS ptc
   --                 ON 1 = 1
   --             LEFT JOIN dbo.PokerAgent AS pa
   --                 ON pa.AgentCodeIn = tpar.AgentCodeIn
   --             LEFT JOIN dbo.SysTable AS compCR
   --                 ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
   --             LEFT JOIN dbo.SysTable AS agentCR
   --                 ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE';
   --         SET @sPokerAgentRoll =
   --         (
   --             SELECT dspta.RowID,
   --                    dspta.AgentCodeIn,
   --                    dspta.AuthAgentCodeIn,
   --                    dspta.CompNo,
   --                    dspta.CageCodeIn,
   --                    dspta.CurrCode,
   --                    dspta.ChipCode,
   --                    dspta.FxRate,
   --                    dspta.CapitalAmt,
   --                    dspta.ChipAmt,
   --                    dspta.TableChipAmt,
   --                    dspta.WinLossAmt,
   --                    dspta.StartDT,
   --                    dspta.EndDT,
   --                    dspta.SysRemark,
   --                    dspta.SMSRemark,
   --                    dspta.RecStatus,
   --                    dspta.RecStage,
   --                    dspta.CompCommRate,
   --                    dspta.AgentCommRate,
   --                    dspta.IsOwner,
   --                    dspta.CrtBy,
   --                    dspta.CrtTimestamp,
   --                    dspta.UpdBy,
   --                    dspta.UpdDT,
   --                    dspta.RecordState
   --             FROM @vDataSet_SetPokerAgentRoll AS dspta
   --             FOR XML RAW('Record'), ROOT('DataSet')
   --         );

   --         EXEC spa.setPokerAgentRoll @pXML = @sPokerAgentRoll,     -- xml
   --                                    @pMainCompNo = @pMainCompNo,  -- int
   --                                    @pTestMode = 0,               -- int
   --                                    @pNonceToken = '',            -- varchar(64)
   --                                    @pErrCode = @pErrCode OUTPUT, -- int
   --                                    @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)
   --     END;
		
		--SMS
		DECLARE @sXML_SMSQue XML, @sJsonSMSQueRequest NVARCHAR(4000)
		DECLARE @sVarCompNo INT, @sCageCodeIn VARCHAR(14), @sVarUpdBy BIGINT, @sRecStatus VARCHAR(1), @sSMSRecStatus VARCHAR(1)
		DECLARE @sChipAmtCount INT

		SELECT @sChipAmtCount = COUNT(1) FROM #tempChipAmtList AS tcal

		SELECT @sVarCompNo = pt.CompNo, @sCageCodeIn = pt.CageCodeIn, @sVarUpdBy = dstar.UpdBy, @sRecStatus = dstar.RecStatus
		FROM @vDataSet_SetPokerTranAgentRoll dstar
		INNER JOIN dbo.PokerTran AS pt ON pt.RowID = dstar.PokerTranRID



		--新增 
        IF (
               @sProcessCase = 'I'
           ) BEGIN
				SET @sSMSRecStatus = CASE WHEN @sRecStatus = 'A' THEN 
				(CASE WHEN ISNULL(@sCapitalChipAmt,0) > 0 THEN 'O' ELSE '' END)
				ELSE 'E' END              
		   END
		-- UPDATE 
		IF (
               @sProcessCase = 'U'
           )BEGIN
				SET @sSMSRecStatus = CASE WHEN @sRecStatus = 'A' THEN (
					CASE WHEN ISNULL(@sChipAmtCount,0) > 1 AND ISNULL(@sCapitalChipAmt,0) > ISNULL(@sPrevCapitalChipAmt,0) AND ISNULL(@sPrevCapitalChipAmt,0) <> 0 THEN 'C' 
					WHEN ISNULL(@sPrevCapitalChipAmt,0) = 0 AND ISNULL(@sCapitalChipAmt,0) > 0 THEN 'O'
					ELSE IIF(ISNULL(@sChipAmtCount,0) < 2 AND ISNULL(@sCapitalChipAmt,0) > ISNULL(@sPrevCapitalChipAmt,0), 'UO','U') END
				)
				ELSE 'E' END
				
		   END
		--轉枱
        IF (
               @sProcessCase = 'C'
           )BEGIN
			SET @sSMSRecStatus = CASE WHEN @sRecStatus = 'A' THEN (
					CASE WHEN ISNULL(@sChipAmtCount,0) > 1 AND ISNULL(@sCapitalChipAmt,0) > ISNULL(@sPrevCapitalChipAmt,0) AND ISNULL(@sPrevCapitalChipAmt,0) <> 0 THEN 'C' 
					WHEN ISNULL(@sPrevCapitalChipAmt,0) = 0 AND ISNULL(@sCapitalChipAmt,0) > 0 THEN 'O'
					ELSE IIF(ISNULL(@sChipAmtCount,0) < 2 AND ISNULL(@sCapitalChipAmt,0) > ISNULL(@sPrevCapitalChipAmt,0), 'UO','U') END
				)
				ELSE 'E' END  
		END


		SET @sJsonSMSQueRequest
			        = N'{"pSMSType":"POKERTRAN","pAgentCodeIn":"' + @sAgentCodeIn + N'","pRowID":' + CAST(@sSMSRefRowID AS VARCHAR(20)) + N',"pUUID":"'
			          + N'","pCageCName":null,"pCageEName":null,"pCompNo":' + CAST(@sVarCompNo AS VARCHAR(20)) + N',"pSMSRecStatus":"' + @sSMSRecStatus
			          + N'","pCageCodeIn":"' + @sCageCodeIn + N'","pUpdBy":' + CAST(@sVarUpdBy AS VARCHAR(20)) + N'}';

		SET @sXML_SMSQue = (
		                       SELECT --TOP 1
		                           0 AS RowID,
		                           @sVarCompNo AS CompNo,
		                           'POKERTRAN' AS SMSType,
		                           vdsspt.RowID AS ReferRID,
		                           '' AS UUID,
		                           @sJsonSMSQueRequest AS JsonRequest,
		                           '' AS JsonContent,
		                           'O' AS RecStatus,
		                           GETDATE() AS CrtDT,
		                           vdsspt.UpdBy AS CrtBy,
		                           GETDATE() AS UpdDT,
		                           vdsspt.UpdBy AS UpdBy,
		                           '' AS Response,
		                           5 AS Priority,
		                           GETDATE() AS ActionDT
		                       FROM @vDataSet_SetPokerTranAgentRoll vdsspt
		                       FOR XML RAW('Record'), ROOT('DataSet')
		                   );

		IF @sSMSRecStatus IN ('O','E','C') BEGIN
			EXEC spa.SetSMSQueProcs
			    @pXML = @sXML_SMSQue,
			    @pActionType = 'I',
			    @pMainCompNo = 99,
			    @pTestMode = 0,
			    @pIsReturnRID = 'N',
			    @pNonceToken = '',
			    @pErrCode = @pErrCode OUTPUT,
			    @pErrMsg = @pErrMsg OUTPUT;
			IF @pErrCode > 0
			BEGIN
			    RAISERROR(@pErrMsg, 16, 1);
			END;
		END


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
