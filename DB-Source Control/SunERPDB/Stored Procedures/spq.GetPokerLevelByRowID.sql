SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerLevelByRowID]
    (
		@pRowID BIGINT
    )
AS 
    BEGIN	  
	
	SELECT pl.RowID,
           pl.AgentCodeIn,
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
           pl.CrtTimestamp FROM dbo.PokerLevel pl
		   WHERE pl.RowID=@pRowID

	 
		
    END;







GO
