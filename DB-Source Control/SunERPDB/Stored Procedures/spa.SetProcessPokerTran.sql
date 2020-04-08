SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetProcessPokerTran]
    @pPokerXML   XML,
    @pPlayerXML  XML,
    @pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT,
	@pPokerTranRID BIGINT OUTPUT
	AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
    -- interfering with SELECT statements.
    SET NOCOUNT ON;
    DECLARE @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sPokerTableName VARCHAR(50) = 'PokerTran';

    DECLARE @sInsertPokerXML XML,
            @sInsertPlayerXML XML,
			@sPokerReserveXML xml;

	-- for dbml
	/*
	DECLARE @result TABLE(
			RowID BIGINT
		)
	SELECT * FROM @result 
    RETURN;
	*/
	

    DECLARE @vDataSet_SetProcessPokerTran_Poker TABLE
    (
        PokaiAppRID    VARCHAR(36),
        GameType       VARCHAR(15),
        CompetitionRID VARCHAR(36),
        CageCodeIn     VARCHAR(14),
		TableType      VARCHAR(15),
        TableRID       BIGINT,
        CurrCode       VARCHAR(3),
        PokerDate      DATE,
        StartDT        DATETIME2(7),
        EndDT          DATETIME2(7),
        BigBlind       NUMERIC(18, 4),
        SmallBlind     NUMERIC(18, 4),
        MinCapital     NUMERIC(18, 4),
        EntryFee       NUMERIC(18, 4),
        RecStatus      CHAR(1),
        RecStage       VARCHAR(10),
        MinPlayer      INT,
        MaxPlayer      INT,
        PrivacyJoin    VARCHAR(10),
        PrivacyView    VARCHAR(10),
        CrtTimestamp   DATETIME2(7),	
        UpdDT          DATETIME2(7)
    );


	    DECLARE @vDataSet_SetPokerReserve  TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,     
        GameType          VARCHAR(15),
		PokerAgentRollRID BIGINT,
		AgentCodeIn		  VARCHAR(14),
		CompNo		      INT,
		CageCodeIn        VARCHAR(14),
		PokerTranRID	  BIGINT,
		PokaiAppRID	      VARCHAR(36),
        PokerDate         DATE,
        ReservedDT        DATETIME2(7),
        ReservedCount     INT,
        RecStage          VARCHAR(10),
        CrtTimestamp      DATETIME2(7),
		CrtBy             BIGINT,
		UpdBy             BIGINT,
		UptDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );
	

	

    DECLARE @vDataSet_SetProcessPokerTran_Player TABLE
    (
        --RowNum            BIGINT IDENTITY(1, 1) PRIMARY KEY,
        PokaiAppPlayerRID VARCHAR(36),
        AgentCodeIn       VARCHAR(14),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
        RecStatus         CHAR(1),
        RecStage          VARCHAR(10),
        IsOwner           CHAR(1),
        CrtTimestamp      DATETIME2(7),
        UpdDT             DATETIME2(7)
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

    INSERT INTO @vDataSet_SetProcessPokerTran_Poker
    (
        PokaiAppRID,
        GameType,
        CompetitionRID,
        CageCodeIn,
		TableType,
        TableRID,
        CurrCode,
        PokerDate,
        StartDT,
        EndDT,
        BigBlind,
        SmallBlind,
        MinCapital,
        EntryFee,
        RecStatus,
        RecStage,
        MinPlayer,
        MaxPlayer,
        PrivacyJoin,
        PrivacyView,
        CrtTimestamp,
        UpdDT
    )
    SELECT T.tmp.value('@PokaiAppRID', 'varchar(36)')    AS PokaiAppRID,
           T.tmp.value('@GameType', 'varchar(15)')       AS GameType,
           T.tmp.value('@CompetitionRID', 'varchar(36)') AS CompetitionRID,
           T.tmp.value('@CageCodeIn', 'varchar(14)')     AS CageCodeIn,
		   T.tmp.value('@TableType', 'varchar(15)')      AS TableType,
           T.tmp.value('@TableRID', 'bigint')            AS TableRID,
           T.tmp.value('@CurrCode', 'varchar(3)')        AS CurrCode,
           T.tmp.value('@PokerDate', 'date')             AS PokerDate,
           T.tmp.value('@StartDT', 'datetime2(7)')       AS StartDT,
           T.tmp.value('@EndDT', 'datetime2(7)')         AS EndDT,
           T.tmp.value('@BigBlind', 'numeric(18,4)')     AS BigBlind,
           T.tmp.value('@SmallBlind', 'numeric(18,4)')   AS SmallBlind,
           T.tmp.value('@MinCapital', 'numeric(18,4)')   AS MinCapital,
           T.tmp.value('@EntryFee', 'numeric(18,4)')     AS EntryFee,
           T.tmp.value('@RecStatus', 'char(1)')          AS RecStatus,
           T.tmp.value('@RecStage', 'varchar(10)')       AS RecStage,
           T.tmp.value('@MinPlayer', 'int')              AS MinPlayer,
           T.tmp.value('@MaxPlayer', 'int')              AS MaxPlayer,
           T.tmp.value('@PrivacyJoin', 'varchar(10)')    AS PrivacyJoin,
           T.tmp.value('@PrivacyView', 'varchar(10)')    AS PrivacyView,
           T.tmp.value('@CrtTimestamp', 'datetime2(7)')  AS CrtTimestamp,
           T.tmp.value('@UpdDT', 'datetime2(7)')         AS UpdDT
    FROM @pPokerXML.nodes('/DataSet/Record') AS T(tmp);

	DECLARE @vDataSet_SetPokerAgentRoll  TABLE
    (
        RowNum            BIGINT ,
        RowID             BIGINT,     
        AgentCodeIn       VARCHAR(14),
		AuthAgentCodeIn   VARCHAR(14),
		CompNo			  INT,
		CageCodeIn		  VARCHAR(14),
		CurrCode		  VARCHAR(3),
		ChipCode		  VARCHAR(10),
		FxRate			  NUMERIC(12,6),
        CapitalAmt        NUMERIC(18, 4),
        ChipAmt           NUMERIC(18, 4),
        TableChipAmt      NUMERIC(18, 4),
        WinLossAmt        NUMERIC(18, 4),
        StartDT           DATETIME2(7),
        EndDT             DATETIME2(7),
		SysRemark         NVARCHAR(200),
		SMSRemark         NVARCHAR(200),
        RecStatus         CHAR(1),
        RecStage          VARCHAR(10),
        CompCommRate      NUMERIC(18, 4),
        AgentCommRate     NUMERIC(18, 4),
        IsOwner           CHAR(1),
        CrtBy             BIGINT,
        CrtTimestamp      DATETIME2(7),
        UpdBy             BIGINT,
        UpdDT             DATETIME2(7),
        RecordState       VARCHAR(1)
    );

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
        UpdDT
    )
    SELECT T.tmp.value('@PokaiAppPlayerRID', 'varchar(36)') AS PokaiAppPlayerRID,
           T.tmp.value('@AgentCodeIn', 'varchar(14)')       AS AgentCodeIn,
           T.tmp.value('@StartDT', 'datetime2(7)')          AS StartDT,
           T.tmp.value('@EndDT', 'datetime2(7)')            AS EndDT,
           T.tmp.value('@RecStatus', 'char(1)')             AS RecStatus,
           T.tmp.value('@RecStage', 'varchar(10)')          AS RecStage,
           T.tmp.value('@IsOwner', 'char(1)')               AS IsOwner,
           T.tmp.value('@CrtTimestamp', 'datetime2(7)')     AS CrtTimestamp,
           T.tmp.value('@UpdDT', 'datetime2(7)')            AS UpdDT
    FROM @pPlayerXML.nodes('/DataSet/Record') AS T(tmp);


	--IF (SELECT  CASE WHEN pt.PokaiAppRID=dsspptp.PokaiAppRID THEN 0
	-- ELSE 1 END  FROM dbo.PokerTran pt 
	--	INNER JOIN @vDataSet_SetProcessPokerTran_Poker dsspptp ON dsspptp.TableRID = pt.TableRID --AND pt.PokerDate=dsspptp.PokerDate
	--	WHERE pt.RecStage='OPEN' AND pt.RecStatus='A'		
	--) >0 BEGIN		
	
	--		SET @pErrCode=1003;
	--		SET @pErrMsg=N'賭枱已有賭局進行中.';
	--		RETURN;
		
	--END

	IF EXISTS
	(
		SELECT 1
		FROM dbo.PokerTran                             AS pt
		INNER JOIN @vDataSet_SetProcessPokerTran_Poker AS dsspptp
			ON dsspptp.TableRID = pt.TableRID 
			AND pt.PokaiAppRID!= dsspptp.PokaiAppRID
			    --AND pt.PokerDate=dsspptp.PokerDate
		WHERE pt.RecStage = 'OPEN'
			  AND pt.RecStatus = 'A'
			  AND pt.PokaiAppRID <> dsspptp.PokaiAppRID
	) 
	BEGIN

		SET @pErrCode = 1003;
		SET @pErrMsg = N'賭枱已有賭局進行中.';
		RETURN;

	END;

	IF (SELECT COUNT(1) FROM @vDataSet_SetProcessPokerTran_Poker pt 
			INNER JOIN RollsMary.dbo.mCage mc ON mc.wCageCodeIn=pt.CageCodeIn
			 INNER JOIN RollsMary.dbo.mTable mt ON mt.wTableCodeIn=pt.TableRID  AND mt.wCageCodeIn=pt.CageCodeIn AND mt.wCompNo=mc.wCompNo)=0 BEGIN
    	SET @pErrCode=1004;
		SET @pErrMsg=N'地點沒有該枱號.';
		RETURN;
	END


    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        -- Handle PokerTran
        IF NOT EXISTS
        (
            SELECT 1
            FROM @vDataSet_SetProcessPokerTran_Poker AS vdsspptp
            INNER JOIN dbo.PokerTran                 AS pt
                ON vdsspptp.PokaiAppRID = pt.PokaiAppRID
        )
        BEGIN
            PRINT 'Insert Poker';

            DECLARE @sRefNo VARCHAR(15);
            EXEC RollsMary.dbo.spaGetAutoGenRefNo @pCompNo = 0,
                                                  @pLocationGrp = '',
                                                  @pType = 'POKER',
                                                  @rtn = @sRefNo OUTPUT;

			EXEC spa.GetRowID @pMainCompNo, @sPokerTableName, @sRowID OUTPUT;

            SET @sInsertPokerXML =
            (
                SELECT @sRowID                         AS RowID,
                       @sRefNo                   AS RefNo,
                       (CASE WHEN ISNULL(pt.PokaiAppRID, '') = '' THEN  CAST(@sRowID AS VARCHAR(36))  ELSE    pt.PokaiAppRID  END) AS PokaiAppRID,
                       pt.GameType,
                       pt.CompetitionRID,
                       ISNULL(mc.wCompNo, 0)     AS CompNo,
                       pt.CageCodeIn,
					   ISNULL(pt.TableType,'texas') AS TableType,
                       pt.TableRID,
                       pt.CurrCode,
                       pt.PokerDate,
                       pt.StartDT,
                       pt.EndDT,
                       pt.BigBlind,
                       pt.SmallBlind,
                       pt.MinCapital,
                       pt.EntryFee,
					   (CASE WHEN pt.RecStage IN ('TERM','FINISHED') THEN 'T' ELSE 'A' End) AS RecStatus, 
					   --ISNULL(pt.RecStatus, 'A') AS RecStatus,
                       pt.RecStage,
                       pt.MinPlayer,
                       pt.MaxPlayer,
                       pt.PrivacyJoin,
                       pt.PrivacyView,
                       ''                        AS Remark,
                       1000000000                AS CrtBy,
                       pt.CrtTimestamp,
                       1000000000                AS UpdBy,
                       pt.UpdDT,
                       'I'                       AS RecordState
                FROM @vDataSet_SetProcessPokerTran_Poker AS pt
                LEFT JOIN RollsMary.dbo.mCage            AS mc
                    ON mc.wCageCodeIn = pt.CageCodeIn
                FOR XML RAW('Record'), ROOT('DataSet')
            );

        END;
        ELSE
        BEGIN
            PRINT 'Update Poker';

            SET @sInsertPokerXML =
            (
                SELECT pt.RowID,
                       pt.RefNo,
                       vdsspptp.PokaiAppRID,
                       vdsspptp.GameType,
                       vdsspptp.CompetitionRID,
                       ISNULL(mc.wCompNo, 0)           AS CompNo,
                       vdsspptp.CageCodeIn,
					   vdsspptp.TableType,
                       vdsspptp.TableRID,
                       vdsspptp.CurrCode,
                       vdsspptp.PokerDate,
                       vdsspptp.StartDT,
                       vdsspptp.EndDT,
                       vdsspptp.BigBlind,
                       vdsspptp.SmallBlind,
                       vdsspptp.MinCapital,
                       vdsspptp.EntryFee,
					   (CASE WHEN vdsspptp.RecStage IN ('TERM','FINISHED') THEN 'T' ELSE 'A' End) AS RecStatus, 
                       --ISNULL(vdsspptp.RecStatus, 'A') AS RecStatus,
                       vdsspptp.RecStage,
                       vdsspptp.MinPlayer,
                       vdsspptp.MaxPlayer,
                       vdsspptp.PrivacyJoin,
                       vdsspptp.PrivacyView,
                       vdsspptp.UpdDT,
                       1000000000                      AS UpdBy,
                       pt.Remark,
                       'U'                             AS RecordState
                FROM @vDataSet_SetProcessPokerTran_Poker AS vdsspptp
                INNER JOIN dbo.PokerTran                 AS pt
                    ON vdsspptp.PokaiAppRID = pt.PokaiAppRID
                LEFT JOIN RollsMary.dbo.mCage            AS mc
                    ON mc.wCageCodeIn = pt.CageCodeIn
                FOR XML RAW('Record'), ROOT('DataSet')
            );
        END; 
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
		SET @sPokerTranRID= (SELECT RowID FROM @sReturnRowID);
		SET @pPokerTranRID=@sPokerTranRID;
		
	WITH cteResult AS(		
		SELECT 0 AS RowID,
              pt.GameType,
               0 AS PokerAgentRollRID,
               vdsspptp.AgentCodeIn,
               pt.CompNo,
               pt.CageCodeIn AS CageCodeIn,
               pt.RowID AS PokerTranRID,
			   pt.PokaiAppRID,
               pt.PokerDate AS PokerDate ,
               vdsspptp.CrtTimestamp AS ReservedDT,
			   1 AS ReservedCount,
			   vdsspptp.RecStage AS RecStage,
			   @sNow AS CrtTimestamp,
			   1000000000 AS CrtBy,
			   1000000000 AS UpdBy,
			   @sNow AS UptDT, 
			   'I'		 as	    RecordState
		FROM   @vDataSet_SetProcessPokerTran_Player AS vdsspptp  
        INNER JOIN dbo.PokerTran  AS pt  ON pt.RowID = @sPokerTranRID
		LEFT JOIN dbo.PokerReserve pr ON pr.AgentCodeIn=vdsspptp.AgentCodeIn AND pr.RecStatus = 'A' AND PR.PokerTranRID=pt.RowID		
		WHERE pr.RowID IS NULL AND vdsspptp.RecStage<>'REJECT'
		UNION ALL
        SELECT pr.RowID AS RowID,
               pt.GameType,
               0 AS PokerAgentRollRID,
               vdsspptp.AgentCodeIn,
               pt.CompNo,
               pt.CageCodeIn AS CageCodeIn,
               pt.RowID AS PokerTranRID,
			   pt.PokaiAppRID,
               pt.PokerDate AS PokerDate ,
               pr.ReservedDT AS ReservedDT,
			   pr.ReservedCount AS ReservedCount,
			   CASE WHEN vdsspptp.RecStage='REJECT' THEN 'CANCEL' ELSE vdsspptp.RecStage END AS RecStage,
			   pr.CrtTimestamp AS CrtTimestamp,
			   pr.CrtBy AS CrtBy,
			   1000000000 AS UpdBy,
			   @sNow AS UptDT, 
			   'U'		 as	    RecordState
		FROM   @vDataSet_SetProcessPokerTran_Player AS vdsspptp    
        INNER JOIN dbo.PokerTran    AS pt  ON pt.RowID =@sPokerTranRID
		INNER JOIN dbo.PokerReserve pr ON pr.AgentCodeIn=vdsspptp.AgentCodeIn AND pr.RecStatus = 'A' AND PR.PokerTranRID=pt.RowID		
		)
		INSERT INTO @vDataSet_SetPokerReserve
		(	RowID,     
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
			RecStage ,
			CrtTimestamp,
			CrtBy,
			UpdBy, 
			UptDT,
			RecordState 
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
               cteR.RecordState 
			   FROM 
			   cteResult cteR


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
                       RecordState
                FROM @vDataSet_SetPokerReserve
                FOR XML RAW('Record'), ROOT('DataSet')
            );


			EXEC spa.SetPokerReserve @pXML = @sPokerReserveXML,                 -- xml
			                         @pMainCompNo = @pMainCompNo,             -- int
			                         @pTestMode = 0,               -- int
			                         @pNonceToken = '',            -- varchar(64)
			                         @pErrCode = @pErrCode OUTPUT, -- int
			                         @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
			




			/**
				直接insert PokerAgentRoll and PokerTranAgentROll
			
		
        -- Handle PokerAgentRoll
      ;	WITH cteDayRate AS (
						SELECT wCurr AS wCurrCode
							,wToCurr AS wToCurrCode
							,wFxRate
						FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', dbo.fnUTC8Now())
			), cteData AS (        
			SELECT par.RowID     AS RowID,   
		           vdsspptp.AgentCodeIn,
				   par.AuthAgentCodeIn AS AuthAgentCodeIn,
				   @pMainCompNo AS CompNo,
				   vdssppt.CageCodeIn AS CageCodeIn,
				   'HKD' AS CurrCode,
				   CASE WHEN ISNULL(pt.CurrCode,'')='' THEN 'HKD' ELSE pt.CurrCode end AS ChipCode,
				   ISNULL(ctedr.wFxRate,0) AS FxRate,
                   par.CapitalAmt     AS CapitalAmt,
                   par.ChipAmt        AS ChipAmt,
                   par.TableChipAmt   AS TableChipAmt,
                   par.WinLossAmt     AS WinLossAmt,
                   vdsspptp.StartDT,
                   vdsspptp.EndDT,
				   par.SysRemark AS SysRemark,
				   par.SMSRemark AS SMSRemark,
                   ISNULL(vdsspptp.RecStatus, 'A')   AS RecStatus,
				   --  vdsspptp.RecStage,
                   CASE WHEN vdsspptp.RecStage='TERM' THEN  vdsspptp.RecStage ELSE 'ACTIVE' END AS RecStage,
                   CASE WHEN ISNULL(mae.wExcludePokerComm,'N') = 'Y' THEN 0 ELSE    CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4)) END	    AS CompCommRate ,
				   CASE WHEN ISNULL(mae.wExcludePokerComm,'N') = 'Y' THEN 0 ELSE CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))   END     AS AgentCommRate, 		                
                   vdsspptp.IsOwner,
                   par.CrtBy                                         AS CrtBy,
              --     par.CrtTimestamp         AS CrtTimestamp,
                   1000000000                                           AS UpdBy,
                   --pta.UpdDT,
                   'U'                                                  AS RecordState
            FROM @vDataSet_SetProcessPokerTran_Player AS vdsspptp
            INNER JOIN @sReturnRowID                  AS rrid
                ON 1 = 1
            INNER JOIN dbo.PokerTran                  AS pt
                ON pt.RowID = rrid.RowID
			INNER JOIN @vDataSet_SetProcessPokerTran_Poker AS vdssppt ON 1=1
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = vdsspptp.AgentCodeIn
            LEFT JOIN dbo.SysTable                    AS compCR
                ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
            LEFT JOIN dbo.SysTable                    AS agentCR
                ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE'
			INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.AgentCodeIn=vdsspptp.AgentCodeIn AND ptar.PokerTranRID=pt.RowID
			INNER JOIN  dbo.PokerAgentRoll par ON ptar.PokerAgentRollRID =par.RowID
			LEFT JOIN cteDayRate ctedr ON CASE WHEN ISNULL(pt.CurrCode,'')='' THEN 'HKD' ELSE pt.CurrCode end=ctedr.wCurrCode
			UNION ALL		
	        -- Insert New Record
            SELECT 0                                                    AS RowID,   
		           vdsspptp.AgentCodeIn,
				   vdsspptp.AgentCodeIn AS AuthAgentCodeIn,
				   mc.wCompNo AS CompNo,
				   vdssppt.CageCodeIn AS CageCodeIn,
				    'HKD' AS CurrCode,
				   CASE WHEN ISNULL(pt.CurrCode,'')='' THEN 'HKD' ELSE pt.CurrCode end AS ChipCode,
					ISNULL(ctedr.wFxRate,0) AS FxRate,
                   0                                                    AS CapitalAmt,
                   0                                                    AS ChipAmt,
                   0                                                    AS TableChipAmt,
                   0                                                    AS WinLossAmt,
                   vdsspptp.StartDT,
                   vdsspptp.EndDT,
				   '' AS SysRemark,
				   '' AS SMSRemark,
                   ISNULL(vdsspptp.RecStatus, 'A')                      AS RecStatus,
                 --  vdsspptp.RecStage,
				   CASE WHEN vdsspptp.RecStage='TERM' THEN  vdsspptp.RecStage ELSE 'ACTIVE' END AS RecStage,
                   CASE WHEN ISNULL(mae.wExcludePokerComm,'N') = 'Y' THEN 0 ELSE    CAST(ISNULL(compCR.ItemValue, 0) AS NUMERIC(18, 4)) END	    AS CompCommRate ,
				   CASE WHEN ISNULL(mae.wExcludePokerComm,'N') = 'Y' THEN 0 ELSE CAST(ISNULL(agentCR.ItemValue, 0) AS NUMERIC(18, 4))   END     AS AgentCommRate, 		
                   vdsspptp.IsOwner,
                   1000000000                                           AS CrtBy,
                   --pta.CrtTimestamp,
                   1000000000                                           AS UpdBy,
                   --pta.UpdDT,
                   'I'                                                  AS RecordState
            FROM @vDataSet_SetProcessPokerTran_Player AS vdsspptp
            INNER JOIN @sReturnRowID                  AS rrid
                ON 1 = 1
			INNER JOIN @vDataSet_SetProcessPokerTran_Poker AS vdssppt ON 1=1
            INNER JOIN dbo.PokerTran                  AS pt
                ON pt.RowID = rrid.RowID
            LEFT JOIN dbo.SysTable                    AS compCR
                ON compCR.ItemCode = 'POKER_COMP_COMMRATE'
            LEFT JOIN dbo.SysTable                    AS agentCR
                ON agentCR.ItemCode = 'POKER_AGENT_COMMRATE'
			LEFT JOIN RollsMary.dbo.mAgentExt AS mae ON mae.wAgentCodeIn = vdsspptp.AgentCodeIn
			LEFT JOIN dbo.PokerTranAgentRoll ptar ON ptar.AgentCodeIn=vdsspptp.AgentCodeIn AND ptar.PokerTranRID=pt.RowID 
			LEFT JOIN cteDayRate ctedr ON CASE WHEN ISNULL(pt.CurrCode,'')='' THEN 'HKD' ELSE pt.CurrCode end=ctedr.wCurrCode
			LEFT JOIN RollsMary.dbo.mCage mc ON vdssppt.CageCodeIn=mc.wCageCodeIn
			WHERE ptar.RowID IS NULL
        )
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
	--	    CrtTimestamp,
		    UpdBy,
	--	    UpdDT,
		    RecordState
		)
		 SELECT  ROW_NUMBER() OVER(ORDER BY RowID) AS RowNum,
				cteData.RowID,
                cteData.AgentCodeIn,
                cteData.AuthAgentCodeIn,
				cteData.CompNo,
				cteData.CageCodeIn,
                cteData.CurrCode,
                cteData.ChipCode,
                cteData.FxRate,
                cteData.CapitalAmt,
                cteData.ChipAmt,
                cteData.TableChipAmt,
                cteData.WinLossAmt,
                cteData.StartDT,
                cteData.EndDT,
                cteData.SysRemark,
                cteData.SMSRemark,
                cteData.RecStatus,
                cteData.RecStage,
                cteData.CompCommRate,
                cteData.AgentCommRate,
                cteData.IsOwner,
                cteData.CrtBy,
				cteData.UpdBy,
                cteData.RecordState	
			 FROM cteData 

			 DECLARE @sLoopCount INT=1
			 WHILE (@sLoopCount<= (SELECT MAX(RowNum) FROM  @vDataSet_SetPokerAgentRoll)) BEGIN
				 IF ISNULL((SELECT RowID FROM @vDataSet_SetPokerAgentRoll  WHERE @sLoopCount=RowNum),0)=0 BEGIN
				 		EXEC spa.GetRowID @pMainCompNo, 'PokerAgentRoll', @sRowID OUTPUT;             


					UPDATE @vDataSet_SetPokerAgentRoll SET RowID=@sRowID WHERE RowNum=@sLoopCount AND RecordState='I'
			 END          		
			
		     SET @sLoopCount=@sLoopCount+1;
			 end



        SELECT @sInsertPlayerXML =
            (
                SELECT * FROM @vDataSet_SetPokerAgentRoll AS d FOR XML RAW('Record'), ROOT('DataSet')
            );
	--	INSERT INTO @sReturnPokerAgentRollRID
        EXEC spa.SetPokerAgentRoll @pXML = @sInsertPlayerXML,                 -- xml
                                   @pMainCompNo = @pMainCompNo,             -- int
                                   @pTestMode = 0,               -- int
                                   @pNonceToken = '',            -- varchar(64)
                                   @pErrCode = @pErrCode OUTPUT, -- int
                                   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)



		-- Handle PokerTranAgentRoll
       ;WITH cteData AS
        (   -- Insert New Record
            SELECT ptar.RowID             AS RowID,   
				  rpar.RowID  AS  PokerAgentRollRID,
				   pt.RowID AS PokerTranRID,				 
		           vdsspptp.AgentCodeIn,
				   ptar.SeatID AS SeatID,
				   ptar.SeatType AS SeatType,
				   ISNULL(vdsspptp.RecStatus, 'A')                      AS RecStatus,
                   ptar.StartDT,
                   vdsspptp.EndDT,	
                   --pta.CrtTimestamp,
                   1000000000                                           AS UpdBy,
                   --pta.UpdDT,
                   'U'                                                  AS RecordState
            FROM @vDataSet_SetProcessPokerTran_Player AS vdsspptp
            INNER JOIN @sReturnRowID                  AS rrid
                ON 1 = 1
			INNER JOIN @vDataSet_SetPokerAgentRoll rpar ON rpar.AgentCodeIn = vdsspptp.AgentCodeIn AND rpar.RecordState='U'
            INNER JOIN dbo.PokerTran                  AS pt
                ON pt.RowID = rrid.RowID     
		    INNER JOIN dbo.PokerTranAgentRoll ptar ON ptar.AgentCodeIn=vdsspptp.AgentCodeIn AND ptar.PokerTranRID=pt.RowID

			UNION ALL           
	        -- Insert New Record
            SELECT 0             AS RowID,   
				  rpar.RowID  AS  PokerAgentRollRID,
				   pt.RowID AS PokerTranRID,				 
		           vdsspptp.AgentCodeIn,
				   '' AS SeatID,
				   '' AS SeatType,
				   ISNULL(vdsspptp.RecStatus, 'A')                      AS RecStatus,
                  @sNow AS StartDT,
                   vdsspptp.EndDT,				               
                   --pta.CrtTimestamp,
                   1000000000                                           AS UpdBy,
                   --pta.UpdDT,
                   'I'                                                  AS RecordState
            FROM @vDataSet_SetProcessPokerTran_Player AS vdsspptp
            INNER JOIN @sReturnRowID                  AS rrid
                ON 1 = 1
			INNER JOIN @vDataSet_SetPokerAgentRoll rpar ON rpar.AgentCodeIn = vdsspptp.AgentCodeIn AND rpar.RecordState='I'
            INNER JOIN dbo.PokerTran                  AS pt
                ON pt.RowID = rrid.RowID          				 
        )
		
		 SELECT @sInsertPlayerXML =
            (
                SELECT d.RowID,
                       d.PokerTranRID,
                       d.PokerAgentRollRID,
                       d.AgentCodeIn,
                       d.SeatID,
                       d.SeatType,
                       d.RecStatus,
                       d.StartDT,
                       d.EndDT,                      
                       d.UpdBy,
                       d.RecordState FROM cteData AS d FOR XML RAW('Record'), ROOT('DataSet')
         );
		
				

        EXEC spa.SetPokerTranAgentRoll  @pXML = @sInsertPlayerXML,                 -- xml
                                   @pMainCompNo = @pMainCompNo,             -- int
                                   @pTestMode = 0,               -- int
                                   @pNonceToken = '',            -- varchar(64)
                                   @pErrCode = @pErrCode OUTPUT, -- int
                                   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
								
	*/


        IF (@pErrCode <> 0)
        BEGIN
            RAISERROR('SetPokerTranAgentRoll Error', 16, 1);
        END;
		 
        -- Return RowID affected
        --SELECT
        --      	RowID = RowID
        --      FROM
        --      	@vDataSet_SetPokerTran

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
