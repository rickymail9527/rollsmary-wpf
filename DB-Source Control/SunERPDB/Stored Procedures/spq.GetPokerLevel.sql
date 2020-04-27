SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerLevel]
    (
		@pRowID BIGINT
    )
AS 
    BEGIN	  
	
	SELECT pl.RowID,
           pl.AgentCodeIn,
		   ma.wAgentCode_Display AS AgentCode_Display,
		   ma.wCName AS Agent_CName,
           pl.RecExp,
           pl.RecLevel,
           pl.Ranking,
           pl.LastRank,
           pl.TotalGame,
           pl.TotalCompetition,
           pl.TotalWin,
           pl.TotalLoss,
           pl.VPIP,
           pl.PFR,
           pl.AG,
           pl.AvgBetUnit,
           pl.AvgEngagedTime,
           pl.MedalsNum,
           pl.UpdBy,
           pl.UpdDT,
           pl.CrtBy,
           pl.CrtTimestamp,		
		   ISNULL(pa.PokerShowWinPercent,'N') AS PokerShowWinPercent,
		   ISNULL(pa.IsActivatePoker,'N') AS IsActivatePoker
		   FROM dbo.PokerLevel pl
		   INNER JOIN RollsMary.dbo.mAgent ma ON pl.AgentCodeIn = ma.wAgentCodeIn
		   LEFT JOIN dbo.PokerAgent pa ON pa.AgentCodeIn=pl.AgentCodeIn 
		   WHERE (pl.RowID=@pRowID OR ISNULL(@pRowID,0)=0)

	 
		
    END;










GO
