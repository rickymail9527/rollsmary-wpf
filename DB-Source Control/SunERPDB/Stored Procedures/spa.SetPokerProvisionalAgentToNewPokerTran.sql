SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerProvisionalAgentToNewPokerTran]
    @pPokerXML XML,
    @pPlayerXML XML,
    @pMainCompNo INT,
    @pTestMode INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode INT = 0 OUTPUT,
    @pErrMsg NVARCHAR(200) OUTPUT
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE @sBeginTranCount INT       = 0,
            @sRowID          BIGINT    = 0,
            @sNow            DATETIME2 = dbo.fnUTC8Now();

    DECLARE @sInsertPokerXML  XML,
            @sInsertPlayerXML XML,
            @sPokerReserveXML XML;

    -- for dbml
    /*DECLARE @result TABLE(
			RowID BIGINT
		)
	SELECT * FROM @result 
    RETURN;
	--*/

    CREATE TABLE #tmp_SetProcessPokerTran_Poker
    (
        PokerDate DATE,
        PokerTime DATETIME2(7),
        GameType VARCHAR(15),
        TableRID BIGINT,
        TableType VARCHAR(15),
        CageCodeIn VARCHAR(14),
        CurrCode VARCHAR(3),
        BigBlind NUMERIC(18, 4),
        SmallBlind NUMERIC(18, 4),
        MinCapital NUMERIC(18, 4),
        CompNo INT
    );


    DECLARE @vDataSet_SetPokerReserve TABLE
    (
        RowNum BIGINT,
        RowID BIGINT,
        GameType VARCHAR(15),
        PokerAgentRollRID BIGINT,
        AgentCodeIn VARCHAR(14),
        CompNo INT,
        CageCodeIn VARCHAR(14),
        PokerTranRID BIGINT,
        PokaiAppRID VARCHAR(36),
        PokerDate DATE,
        ReservedDT DATETIME2(7),
        ReservedCount INT,
        RecStage VARCHAR(10),
        CrtTimestamp DATETIME2(7),
        CrtBy BIGINT,
        UpdBy BIGINT,
        UptDT DATETIME2(7),
        RecordState VARCHAR(1),
		CustNickName NVARCHAR(50),
		CustPhoto VARCHAR(50)
    );


    DECLARE @vDataSet_SetProcessPokerTran_Player TABLE
    (
        --RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
        PokaiAppPlayerRID VARCHAR(36),
        AgentCodeIn VARCHAR(14),
        StartDT DATETIME2(7),
        EndDT DATETIME2(7),
        RecStatus CHAR(1),
        RecStage VARCHAR(10),
        IsOwner CHAR(1),
        CrtTimestamp DATETIME2(7),
        UpdDT DATETIME2(7),
		CustNickName NVARCHAR(50),
		CustPhoto VARCHAR(50)
    );

    DECLARE @sReturnRowID TABLE
    (
        RowID BIGINT
    );

    DECLARE @sReturnPokerAgentRollRID TABLE
    (
        RowID BIGINT,
        AgentCodeIn VARCHAR(14),
        RecordState VARCHAR(1)
    );
    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    ;WITH groupPlayer
    AS
    (
        SELECT DISTINCT
               ppa.PokerBetLimitRID,
               pbls.CompNo,
               pbls.CageCodeIn,
               pbls.CurrCode,
               pbls.BigBlind,
               pbls.SmallBlind,
               pbls.MinCapital
        FROM @pPlayerXML.nodes('/DataSet/Record') AS T(player)
        INNER JOIN dbo.PokerProvisionalAgent      ppa ON ppa.RowID = T.player.value('@PokerProvisionalAgentRID', 'BIGINT')
        INNER JOIN dbo.PokerBetLimitSet           pbls ON pbls.RowID = ppa.PokerBetLimitRID
    )
    INSERT INTO #tmp_SetProcessPokerTran_Poker
    (
        PokerDate,
        PokerTime,
        GameType,
        TableRID,
        TableType,
        CageCodeIn,
        CurrCode,
        BigBlind,
        SmallBlind,
        MinCapital,
        CompNo
    )
    SELECT T.poker.value('@PokerDate', 'date')         AS PokerDate,
           T.poker.value('@PokerTime', 'datetime2(7)') AS PokerTime,
           T.poker.value('@GameType', 'varchar(15)')   AS GameType,
           T.poker.value('@PokerTableRID', 'bigint')   AS PokerTableRID,
           T.poker.value('@TableType', 'varchar(15)')  AS TableType,
           gp.CageCodeIn                               AS CageCodeIn,
           gp.CurrCode                                 AS CurrCode,
           gp.SmallBlind                               AS SmallBlind,
           gp.MinCapital                               AS MinCapital,
           gp.MinCapital                               AS MinCapital,
           gp.CompNo
    FROM @pPokerXML.nodes('/DataSet/Record') AS T(poker)
    CROSS JOIN groupPlayer                   gp;

	
	 INSERT INTO @vDataSet_SetProcessPokerTran_Player
    (
        PokaiAppPlayerRID,
        AgentCodeIn,
        StartDT,
        EndDT,
        RecStatus,
        RecStage,
        IsOwner,
        CrtTimestamp,
        UpdDT,
		CustNickName,
		CustPhoto
    )   
    SELECT pa.RowID                                                                                       AS PokaiAppPlayerRID,
           (CASE WHEN ISNULL(pa.AgentCodeIn,'') = '' THEN CAST(pa.RowID AS VARCHAR(14))  ELSE pa.AgentCodeIn END) AS AgentCodeIn,
           ''                                                                                             AS StartDT,
           ''                                                                                             AS EndDT,
           'A'                                                                                            AS RecStatus,
           'INVITE'                                                                                       AS RecStage,
           ''                                                                                             AS IsOwner,
           SYSDATETIME()                                                                                  AS CrtTimestamp,
           SYSDATETIME()                                                                                  AS UpdDT,
		   pa.PokerNickName AS CustNickName,
		   pa.ProfilePic AS CustPhoto
    FROM @pPlayerXML.nodes('/DataSet/Record') AS P(player)
    INNER JOIN dbo.PokerProvisionalAgent      ppa ON ppa.RowID = P.player.value('@PokerProvisionalAgentRID', 'BIGINT')
    INNER JOIN dbo.PokerAgent				  pa ON 
	ppa.AgentCodeIn=(CASE WHEN ISNULL(pa.AgentCodeIn,'') = '' THEN  CAST(pa.RowID AS VARCHAR(14))ELSE pa.AgentCodeIn  END)

    IF EXISTS
    (
        SELECT 1
        FROM dbo.PokerTran                        AS pt
        INNER JOIN #tmp_SetProcessPokerTran_Poker req ON req.TableRID = pt.TableRID
        --AND pt.PokerDate=dsspptp.PokerDate
        WHERE pt.RecStage = 'OPEN'
              AND pt.RecStatus = 'A'
    )
    BEGIN

        SET @pErrCode = 1003;
        SET @pErrMsg = N'賭枱已有賭局進行中.';
        RETURN;

    END;
    /*
	IF NOT EXISTS
    (
        SELECT 1
        FROM dbo.PokerProvisionalAgent ppa
		INNER JOIN #tmp_Request tmp ON tmp.PokerProvisionalAgentRID = ppa.RowID
    )
    BEGIN
        SET @pErrCode = 2003;
        SET @pErrMsg = 'Record not found.';
        RETURN;
    END;
	*/

    IF
    (
        SELECT COUNT(1)
        FROM #tmp_SetProcessPokerTran_Poker poker
        INNER JOIN RollsMary.dbo.mTable     mt ON mt.wTableCodeIn = poker.TableRID
                                                  AND mt.wCageCodeIn = poker.CageCodeIn
                                                  AND mt.wCompNo = poker.CompNo
    ) = 0
    BEGIN
        SET @pErrCode = 1004;
        SET @pErrMsg = N'地點沒有該枱號.';
        RETURN;
    END;


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        PRINT 'Insert Poker';

        DECLARE @sRefNo VARCHAR(15);
        EXEC RollsMary.dbo.spaGetAutoGenRefNo @pCompNo = 0,
                                              @pLocationGrp = '',
                                              @pType = 'POKER',
                                              @rtn = @sRefNo OUTPUT;

        SET @sInsertPokerXML =
        (
            SELECT 0                                AS RowID,
                   @sRefNo                          AS RefNo,
                  ''    AS PokaiAppRID,
                   poker.GameType,
                   ''                               AS CompetitionRID,
                   ISNULL(poker.CompNo, 0)          AS CompNo,
                   poker.CageCodeIn,
                   ISNULL(poker.TableType, 'texas') AS TableType,
                   poker.TableRID,
                   poker.CurrCode,
                   poker.PokerDate,
                   poker.PokerTime                  AS StartDT,
                   NULL                             AS EndDT,
                   poker.BigBlind,
                   poker.SmallBlind,
                   poker.MinCapital,
                   0                                AS EntryFee,
                   'A'                              AS RecStatus,
                   'PENDING'                        AS RecStage,
                   6                                AS MinPlayer,
                   9                                AS MaxPlayer,
                   'MEMBER'                         AS PrivacyJoin,
                   'PUBLIC'                         AS PrivacyView,
                   ''                               AS Remark,
                   1000000000                       AS CrtBy,
                   SYSDATETIME()                    AS CrtTimestamp,
                   1000000000                       AS UpdBy,
                   SYSDATETIME()                    AS UpdDT,
                   'I'                              AS RecordState
            FROM #tmp_SetProcessPokerTran_Poker AS poker
            FOR XML RAW('Record'), ROOT('DataSet')
        );

        INSERT INTO @sReturnRowID
        EXEC spa.SetPokerTran @pXML = @sInsertPokerXML,
                              @pMainCompNo = @pMainCompNo,
                              @pTestMode = 0,
                              @pNonceToken = '',
                              @pErrCode = @pErrCode OUTPUT,
                              @pErrMsg = @pErrMsg OUTPUT;


        IF (@pErrCode <> 0)
        BEGIN
            RAISERROR('SetPokerTran Error', 16, 1);
        END;

        DECLARE @sPokerTranRID BIGINT;
        SET @sPokerTranRID =
        (
            SELECT RowID
            FROM @sReturnRowID
        );



        ;WITH cteResult
        AS
        (
            SELECT 0                     AS RowID,
                   pt.GameType,
                   0                     AS PokerAgentRollRID,
                   vdsspptp.AgentCodeIn,
                   pt.CompNo,
                   pt.CageCodeIn         AS CageCodeIn,
                   pt.RowID              AS PokerTranRID,
                   pt.PokaiAppRID,
                   pt.PokerDate          AS PokerDate,
                   vdsspptp.CrtTimestamp AS ReservedDT,
                   1                     AS ReservedCount,
                   vdsspptp.RecStage     AS RecStage,
                   @sNow                 AS CrtTimestamp,
                   1000000000            AS CrtBy,
                   1000000000            AS UpdBy,
                   @sNow                 AS UptDT,
                   'I'                   AS RecordState,
				   vdsspptp.CustNickName,
				   vdsspptp.CustPhoto
            FROM @vDataSet_SetProcessPokerTran_Player AS vdsspptp
			INNER JOIN dbo.PokerAgent pa ON pa.RowID = vdsspptp.PokaiAppPlayerRID
            INNER JOIN dbo.PokerTran     AS pt ON pt.RowID = @sPokerTranRID
            LEFT JOIN dbo.PokerReserve   pr ON pr.AgentCodeIn = vdsspptp.AgentCodeIn   AND pr.RecStatus = 'A'   AND pr.PokerTranRID = pt.RowID
            WHERE pr.RowID IS NULL
                  AND vdsspptp.RecStage <> 'REJECT'
            UNION ALL
            SELECT pr.RowID                                                                        AS RowID,
                   pt.GameType,
                   0                                                                               AS PokerAgentRollRID,
                   vdsspptp.AgentCodeIn,
                   pt.CompNo,
                   pt.CageCodeIn                                                                   AS CageCodeIn,
                   pt.RowID                                                                        AS PokerTranRID,
                   pt.PokaiAppRID,
                   pt.PokerDate                                                                    AS PokerDate,
                   pr.ReservedDT                                                                   AS ReservedDT,
                   pr.ReservedCount                                                                AS ReservedCount,
                   CASE WHEN vdsspptp.RecStage = 'REJECT' THEN 'CANCEL' ELSE vdsspptp.RecStage END AS RecStage,
                   pr.CrtTimestamp                                                                 AS CrtTimestamp,
                   pr.CrtBy                                                                        AS CrtBy,
                   1000000000                                                                      AS UpdBy,
                   @sNow                                                                           AS UptDT,
                   'U'                                                                             AS RecordState,
				   vdsspptp.CustNickName,
				   vdsspptp.CustPhoto
            FROM @vDataSet_SetProcessPokerTran_Player AS vdsspptp
			INNER JOIN dbo.PokerAgent pa ON pa.RowID = vdsspptp.PokaiAppPlayerRID
            INNER JOIN dbo.PokerTran                  AS pt ON pt.RowID = @sPokerTranRID
            INNER JOIN dbo.PokerReserve               pr ON pr.AgentCodeIn = vdsspptp.AgentCodeIn
                                                            AND pr.RecStatus = 'A'
                                                            AND pr.PokerTranRID = pt.RowID
        )
        INSERT INTO @vDataSet_SetPokerReserve
        (
            RowID,
            GameType,
            PokerAgentRollRID,
            AgentCodeIn,
            CompNo,
            CageCodeIn,
            PokerTranRID,
            PokaiAppRID,
            PokerDate,
            ReservedDT,
            ReservedCount,
            RecStage,
            CrtTimestamp,
            CrtBy,
            UpdBy,
            UptDT,
            RecordState,
			CustNickName,
			CustPhoto
        )
        SELECT cteR.RowID,
               cteR.GameType,
               cteR.PokerAgentRollRID,
               cteR.AgentCodeIn,
               cteR.CompNo,
               cteR.CageCodeIn,
               cteR.PokerTranRID,
               cteR.PokaiAppRID,
               cteR.PokerDate,
               cteR.ReservedDT,
               cteR.ReservedCount,
               cteR.RecStage,
               cteR.CrtTimestamp,
               cteR.CrtBy,
               cteR.UpdBy,
               cteR.UptDT,
               cteR.RecordState,
			   cteR.CustNickName,
			   cteR.CustPhoto
        FROM cteResult cteR;


        SET @sPokerReserveXML =
        (
            SELECT RowID AS PokerReserveRID,
                   GameType,
                   PokerAgentRollRID,
                   AgentCodeIn,
                   CompNo,
                   CageCodeIn,
                   PokerTranRID,
                   PokaiAppRID,
                   PokerDate,
                   ReservedDT,
                   ReservedCount,
                   RecStage,
                   CrtTimestamp,
                   CrtBy,
                   UpdBy,
                   UptDT,
                   RecordState,
				   CustNickName,
				   CustPhoto
            FROM @vDataSet_SetPokerReserve
            FOR XML RAW('Record'), ROOT('DataSet')
        );

			

        EXEC spa.SetPokerReserve @pXML = @sPokerReserveXML,    -- xml
                                 @pMainCompNo = @pMainCompNo,  -- int
                                 @pTestMode = 0,               -- int
                                 @pNonceToken = '',            -- varchar(64)
                                 @pErrCode = @pErrCode OUTPUT, -- int
                                 @pErrMsg = @pErrMsg OUTPUT;   -- nvarchar(200)


        IF (@pErrCode <> 0)
        BEGIN
            RAISERROR('SetPokerTranAgentRoll Error', 16, 1);
        END;

        -- update PokerProvisionalAgent
        UPDATE ppa
        SET ppa.RecStatus = 'T',
			ppa.UpdDT = SYSDATETIME()
        FROM dbo.PokerProvisionalAgent                  ppa
        INNER JOIN @pPlayerXML.nodes('/DataSet/Record') AS P(player) ON ppa.RowID = P.player.value(
                                                                                                      '@PokerProvisionalAgentRID',
                                                                                                      'BIGINT'
                                                                                                  );

        -- Return RowID affected
        SELECT RowID AS PokerTranRID
        FROM dbo.PokerTran
        WHERE RowID = @sPokerTranRID;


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
