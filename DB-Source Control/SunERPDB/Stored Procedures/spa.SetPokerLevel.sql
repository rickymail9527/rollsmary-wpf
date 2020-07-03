SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPokerLevel]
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

	 --for dbml		
    /*
	DECLARE @dbml AS TABLE(
		RowID bigint
	)
	SELECT * FROM  @dbml
	RETURN 
	--	*/

    DECLARE @sThisTableName VARCHAR(50) = 'PokerLevel', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sBatchGuid VARCHAR(30);

				


    DECLARE @vDataSet_SetPokerLevel  TABLE
    (
        RowNum      BIGINT,
        [RowID] [bigint],
		[AgentCodeIn] [varchar] (14),
		[RecExp] [bigint],
		[RecLevel] [int] ,
		[Ranking] [int] ,
		[LastRank] [int] ,
		[TotalGame] [int],
		[TotalCompetition] [int] ,
		[TotalWin] [int],
		[TotalLoss] [int] ,
		[VPIP] [numeric] (18, 4),
		[PFR] [numeric] (18, 4) ,
		[AG] [numeric] (18, 4),
		[AvgBetUnit] [numeric] (18, 4),
		[AvgEngagedTime] [numeric] (18, 4),
		[MedalsNum] [int],
		[UpdBy] [bigint] ,
		[UpdDT] datetime2(7),
		[CrtBy] [BIGINT],
		[CrtTimestamp] datetime2(7),
		RecordState VARCHAR(1)
    );
	

    SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0,
           @pErrMsg  = '';

    INSERT INTO @vDataSet_SetPokerLevel
    (
        RowNum,
        RowID,
        AgentCodeIn,
        RecExp,
        RecLevel,
        Ranking,
        LastRank,
        TotalGame,
        TotalCompetition,
        TotalWin,
        TotalLoss,
        VPIP,
        PFR,
        AG,
        AvgBetUnit,
        AvgEngagedTime,
        MedalsNum,
        UpdBy,
        UpdDT,
        CrtBy,
        CrtTimestamp,
        RecordState
    )  
    SELECT ROW_NUMBER() OVER( ORDER BY 	   T.tmp.value('@RowID', 'BIGINT')) AS RowNum,   
		   T.tmp.value('@RowID', 'BIGINT')                    AS RowID,    
		   T.tmp.value('@AgentCodeIn', 'VARCHAR(14)')         AS AgentCodeIn,      
           T.tmp.value('@RecExp', 'BIGINT')					  AS RecExp,
		   T.tmp.value('@RecLevel', 'int')						  AS RecLevel,
		   T.tmp.value('@Ranking', 'int')						  AS Ranking,
		   T.tmp.value('@LastRank', 'int')					  AS LastRank,
		   T.tmp.value('@TotalGame', 'int')                   AS TotalGame,
		   T.tmp.value('@TotalCompetition', 'int')            AS TotalCompetition,
		   T.tmp.value('@TotalWin', 'int')					  AS TotalWin,
		   T.tmp.value('@TotalLoss', 'int')					  AS TotalLoss,      
           T.tmp.value('@VPIP', 'numeric(18,4)')				  AS VPIP,
		   T.tmp.value('@PFR', 'numeric(18,4)')				      AS PFR,      
		   T.tmp.value('@AG', 'numeric(18,4)')				  AS AG,
           T.tmp.value('@AvgBetUnit', 'numeric(18,4)')			  AS AvgBetUnit,
		   T.tmp.value('@AvgEngagedTime', 'numeric(18,4)')		  AS AvgEngagedTime,
		   T.tmp.value('@MedalsNum', 'int')			  AS MedalsNum,
		   T.tmp.value('@UpdBy', 'BIGINT')					  AS UpdBy,
		   T.tmp.value('@UpdDT', 'datetime2(7)')			  AS UpdDT,
		   T.tmp.value('@CrtBy', 'BIGINT')				      AS CrtBy,
		   T.tmp.value('@CrtTimestamp', 'datetime2(7)')		  AS CrtTimestamp,
		   T.tmp.value('@RecordState', 'VARCHAR(1)')		  AS RecordState
    FROM @pXML.nodes('/DataSet/Record') AS T(tmp)
    WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;
	
    BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

        SET @sLoopStart = 1;
        WHILE (@sLoopStart <= (SELECT COUNT(*) FROM @vDataSet_SetPokerLevel))
        BEGIN

            IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart
            ) = 'I'
            BEGIN
	

				SELECT @sRowID = RowID
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart

				IF(ISNULL(@sRowID,0) = 0) BEGIN
					EXEC spa.GetRowID @pMainCompNo, @sThisTableName, @sRowID OUTPUT;                           
				END				

                INSERT INTO dbo.PokerLevel
                (
                    RowID,
                    AgentCodeIn,
                    RecExp,
                    RecLevel,
                    Ranking,
                    LastRank,
                    TotalGame,
                    TotalCompetition,
                    TotalWin,
                    TotalLoss,
                    VPIP,
                    PFR,
                    AG,
                    AvgBetUnit,
                    AvgEngagedTime,
                    MedalsNum,
                    UpdBy,
                    UpdDT,
                    CrtBy,
                    CrtTimestamp
                )          
              SELECT @sRowID,
                     AgentCodeIn,
                     RecExp,
                     RecLevel,
                     Ranking,
                     LastRank,
                     TotalGame,
                     TotalCompetition,
                     TotalWin,
                     TotalLoss,
                     VPIP,
                     PFR,
                     AG,
                     AvgBetUnit,
                     AvgEngagedTime,
                     MedalsNum,
                     UpdBy,
                     UpdDT,
                     CrtBy,
                     CrtTimestamp                  
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart;

                UPDATE @vDataSet_SetPokerLevel
                SET RowID = @sRowID
                WHERE RowNum = @sLoopStart;
            END;
            ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart
            ) = 'U'
            BEGIN
			

                UPDATE pl	
                SET pl.AgentCodeIn=ISNULL(tmp.AgentCodeIn, pl.AgentCodeIn),
					pl.RecExp=ISNULL(tmp.RecExp, pl.RecExp),
					pl.RecLevel=ISNULL(tmp.RecLevel, pl.RecLevel),
					pl.Ranking=ISNULL(tmp.Ranking, pl.Ranking),
					pl.LastRank=ISNULL(tmp.LastRank, pl.LastRank),
					pl.TotalGame=ISNULL(tmp.TotalGame, pl.TotalGame),
					pl.TotalCompetition=ISNULL(tmp.TotalCompetition, pl.TotalCompetition),
					pl.TotalWin=ISNULL(tmp.TotalWin, pl.TotalWin),
					pl.TotalLoss=ISNULL(tmp.TotalLoss, pl.TotalLoss),
					pl.VPIP=ISNULL(tmp.VPIP, pl.VPIP),
					pl.PFR=ISNULL(tmp.PFR, pl.PFR),
					pl.AG=ISNULL(tmp.AG, pl.AG),
					pl.AvgBetUnit=ISNULL(tmp.AvgBetUnit, pl.AvgBetUnit),
					pl.AvgEngagedTime=ISNULL(tmp.AvgEngagedTime, pl.AvgEngagedTime),
					pl.MedalsNum=ISNULL(tmp.MedalsNum, pl.MedalsNum),
					pl.UpdBy=ISNULL(tmp.UpdBy, pl.UpdBy),
					pl.UpdDT=ISNULL(tmp.UpdDT, SYSDATETIME()),
					pl.CrtBy=tmp.CrtBy,
					pl.CrtTimestamp=ISNULL(tmp.CrtTimestamp, pl.CrtTimestamp)
                FROM dbo.PokerLevel                AS pl
                INNER JOIN @vDataSet_SetPokerLevel AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pl.RowID = tmp.RowID;

            END;
          /*
	 ELSE IF
            (
                SELECT RecordState
                FROM @vDataSet_SetPokerLevel
                WHERE RowNum = @sLoopStart
            ) = 'D'
            BEGIN

                UPDATE pl
                SET pl.RecStatus = 'T',
                    pl.UpdBy = tmp.UpdBy,
                    pl.UpdDT = tmp.UpdDT
                FROM dbo.PokerNews                AS pl
                INNER JOIN @vDataSet_SetPokerLevel AS tmp
                    ON tmp.RowNum = @sLoopStart
                       AND pn.RowID = tmp.RowID;
            END;
				  */ 

            SET @sLoopStart = @sLoopStart + 1;

        END;

        -- Return RowID affected
    /*   SELECT
           	RowID = RowID
		--	AgentCodeIn = AgentCodeIn,
		--	RecordState =RecordState
             FROM
             	@vDataSet_SetPokerAgentRoll*/
				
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
