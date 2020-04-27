SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerProvisionalAgentByRowID]
    (
		@pRowID BIGINT
    )
AS 
    BEGIN	  	
		SELECT ppa.RowID,
			   ppa.AgentCodeIn,
			   ppa.PokerBetLimitRID,
			   ppa.ProvisionalDate,
			   ppa.GameType,
			   ppa.RecStatus,
			   ppa.UpdBy,
			   ppa.UpdDT,
			   ppa.CrtBy,
			   ppa.CrtTimestamp 
		 FROM dbo.PokerProvisionalAgent ppa
		 WHERE ppa.RowID=@pRowID 
		
		
    END;


GO
