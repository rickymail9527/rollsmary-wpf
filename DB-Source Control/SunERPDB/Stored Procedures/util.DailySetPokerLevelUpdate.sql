SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[DailySetPokerLevelUpdate]
/*
     PokerLevel: Daily Update
*/
(
	@pMainCompNo INT,
    @pTestMode   INT = 0, -- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken VARCHAR(64),
    @pErrCode    INT           = 0 OUTPUT,
    @pErrMsg     NVARCHAR(200) OUTPUT
)
AS

BEGIN
	SET NOCOUNT ON;

	
    DECLARE @sThisTableName VARCHAR(50) = 'PokerLevel', -- For RowID
            @sBeginTranCount INT = 0,
            @sRowID BIGINT = 0,
            @sLoopStart INT = 1,
            @sNow DATETIME2 = dbo.fnUTC8Now(),
			@sAgentCodeIn VARCHAR(14) = '',
			@sTotalWin INT =0,
			@sRecExp BIGINT = 0,
			@sScorePerHour DECIMAL = 1,
			@sScorePerWin DECIMAL = 5,
			@sScorePerTenW DECIMAL =1,
			@sScoreMax DECIMAL =9999,
			@sBatchGuid VARCHAR(30);

    DECLARE @sPokerLevelXML xml;
    
    CREATE TABLE #tempPlayerSummary
    (
        RowID       BIGINT,
		AgentCodeIn varchar (14),
		RecExp bigint,
		RecLevel int ,
		Ranking int ,
		LastRank int ,
		TotalGame int,
		TotalCompetition int ,
		TotalWin  int,
		TotalLoss INT ,
		VPIP numeric (18, 4),
		PFR numeric (18, 4) ,
		AG numeric (18, 4),
		AvgBetUnit numeric (18, 4),
		AvgEngagedTime numeric (18, 4),
		MedalsNum int,
		UpdBy bigint ,
		UpdDT datetime2(7),
		CrtBy BIGINT,
		CrtTimestamp datetime2(7),
		RecordState VARCHAR(1)
    );

	CREATE TABLE #TempRanking  
    (
		AgentCodeIn varchar (14),
		Ranking int NOT NULL identity(1,1),
		LastRank int 
    );

	BEGIN TRY
        -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0
        BEGIN
            BEGIN TRAN;
        END;

;WITH cteAgentList AS (
	SELECT pta.AgentCodeIn FROM dbo.PokerAgentRoll AS pta
	WHERE pta.RecStatus = 'T' AND pta.RecStage = 'TERM' AND pta.EndDT IS NOT null
	GROUP BY pta.AgentCodeIn
), ctePokerTranAgent AS (
	SELECT ptar.PokerTranRID, pta.AgentCodeIn, SUM(ptar.WinLossAmt) AS WinLossAmt, DATEDIFF(mi,ptar.StartDT, ptar.EndDT) AS StayTimeMins, SUM(ptar.ChipAmt) AS CapitalAmt, MAX(ptar.EndDT) AS EndDT,
		/*SUM(CASE WHEN @pFromDate <= pta.EndDT THEN DATEDIFF(mi,pta.StartDT, pta.EndDT) ELSE 0 END) AS TotalStayTimeMins*/SUM(DATEDIFF(mi,ptar.StartDT, ptar.EndDT)) AS TotalStayTimeMins, /*SUM(CASE WHEN @pFromDate <= pta.EndDT THEN pta.CapitalAmt ELSE 0 END) AS TotalCapitalAmt*/
		SUM(ptar.ChipAmt) AS TotalCapitalAmt
	FROM cteAgentList AS cal
	INNER JOIN dbo.PokerAgentRoll AS pta ON pta.RecStatus = 'T' AND pta.RecStage = 'TERM' AND pta.AgentCodeIn = cal.AgentCodeIn AND pta.EndDT IS NOT null
	INNER JOIN dbo.PokerTranAgentRoll AS ptar ON pta.RowID = ptar.PokerAgentRollRID AND ptar.EndDT IS NOT null
	GROUP BY ptar.RowID, ptar.PokerTranRID, pta.AgentCodeIn, ptar.StartDT, ptar.EndDT
),ctePokerPlayerSummary AS (
SELECT pta.AgentCodeIn, COUNT(1) AS GameCount, AVG(pta.CapitalAmt / CAST(10000 AS NUMERIC(18,4)) /*/ (pt.BigBlind * 100)*/) AS AvgCapitalCount, 
	CAST(CAST(AVG(StayTimeMins) AS NUMERIC(12,6))/CAST(60 AS NUMERIC(12,6))AS NUMERIC(12,2)) AS AvgStayTime,
	SUM(CASE WHEN pta.WinLossAmt > 0 THEN 1 ELSE 0 END) AS WinCount, SUM(CASE WHEN pta.WinLossAmt < 0 THEN 1 ELSE 0 END) AS LossCount, MAX(pta.EndDT) AS UpdBT,
	CAST(CAST(SUM(TotalStayTimeMins) AS NUMERIC(12,6))/CAST(60 AS NUMERIC(12,6))AS NUMERIC(12,2)) AS TotalStayTime,  SUM(pta.TotalCapitalAmt / CAST(10000 AS NUMERIC(18,4)) /*/ (pt.BigBlind * 100)*/) AS TotalCapitalCount
FROM ctePokerTranAgent pta
INNER JOIN dbo.PokerTran AS pt ON pt.RowID = pta.PokerTranRID
GROUP BY pta.AgentCodeIn
)

	INSERT INTO #tempPlayerSummary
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
		CrtTimestamp,
		RecordState 
		)
		SELECT ISNULL(pl.RowID,0),
               ctpps.AgentCodeIn,
               (ctpps.TotalCapitalCount / 10) * @sScorePerTenW+ ctpps.TotalStayTime * @sScorePerHour+(ctpps.WinCount - ISNULL(pl.TotalWin,0))*@sScorePerWin,
               ISNULL(pl.RecLevel,0),
               ISNULL(pl.Ranking,0),
               ISNULL(pl.LastRank,0),
               ctpps.GameCount,
			   ctpps.GameCount,
               ctpps.WinCount,
			   ctpps.LossCount,
               ISNULL(pl.VPIP,0),
               ISNULL(pl.PFR,0),
               ISNULL(pl.AG,0),
               ctpps.AvgCapitalCount,
               ctpps.AvgStayTime,
			   ISNULL(pl.MedalsNum,0),
               0,
               @sNow,
               ISNULL(pl.CrtBy,0),
			   ISNULL(pl.CrtTimestamp,@sNow),
			   IIF(ISNULL(pl.RowID,0)=0,'I','U')
			   FROM 
			   ctePokerPlayerSummary ctpps
			   LEFT JOIN dbo.PokerLevel pl ON pl.AgentCodeIn = ctpps.AgentCodeIn

   UPDATE dsps
   SET dsps.RecExp = IIF(ISNULL(pl.RowID,0)=0,dsps.RecExp,IIF(pl.RecExp>dsps.RecExp,pl.RecExp,dsps.RecExp)),dsps.RecLevel = pel.RecLevel
   FROM #tempPlayerSummary AS dsps
   LEFT JOIN dbo.PokerLevel AS pl 
   ON pl.AgentCodeIn = dsps.AgentCodeIn
   LEFT JOIN dbo.PokerExpLevel AS pel 
   ON (IIF(ISNULL(pl.RowID,0)=0,dsps.RecExp,IIF(pl.RecExp>dsps.RecExp,pl.RecExp,dsps.RecExp))>=pel.FromExp AND IIF(ISNULL(pl.RowID,0)=0,dsps.RecExp,IIF(pl.RecExp>dsps.RecExp,pl.RecExp,dsps.RecExp))<=pel.ToExp)


   SET @sPokerLevelXML =
            (
        SELECT  RowID,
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
                FROM #tempPlayerSummary
                FOR XML RAW('Record'), ROOT('DataSet')
            );


	EXEC spa.SetPokerLevel   @pXML = @sPokerLevelXML,                 -- xml
			                 @pMainCompNo = @pMainCompNo,             -- int
			                 @pTestMode = 0,               -- int
			                 @pNonceToken = '',            -- varchar(64)
			                 @pErrCode = @pErrCode OUTPUT, -- int
			                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)


    INSERT INTO #tempRanking
    (
        AgentCodeIn,
        LastRank
    )
    SELECT 
	    pl.AgentCodeIn,
		pl.Ranking 
	    FROM
		dbo.PokerLevel pl
		ORDER BY pl.RecExp  DESC, pl.TotalWin DESC, pl.TotalCompetition DESC, pl.TotalGame DESC, pl.RecLevel, pl.CrtTimestamp


   UPDATE pl
   SET  pl.LastRank =ISNULL(dstr.LastRank,dstr.Ranking),
        pl.Ranking = ISNULL(dstr.Ranking,0),
		pl.UpdBy = 0,
		pl.UpdDT = @sNow
   FROM dbo.PokerLevel AS pl
   LEFT JOIN #tempRanking dstr ON dstr.AgentCodeIn = pl.AgentCodeIn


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

	 IF OBJECT_ID('tempdb..#tempPlayerSummary') IS NOT NULL
        DROP TABLE #tempPlayerSummary;
    IF OBJECT_ID('tempdb..#tempRanking') IS NOT NULL
        DROP TABLE #tempRanking;
END
GO
