SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerProvisionalAgent]
    (
		@pRowID BIGINT,
		@pPokerBetLimitRID BIGINT
    )
AS 
    BEGIN	  	
		SELECT ppa.RowID,
			   ppa.AgentCodeIn,
			   ppa.PokerBetLimitRID,
			   ppa.ProvisionalDate,
			   ppa.PokerGameType,
			   ppa.RecStatus,
			   ppa.UpdBy,
			   ppa.UpdDT,
			   ppa.CrtBy,
			   ppa.CrtTimestamp 
		 FROM dbo.PokerProvisionalAgent ppa
		 WHERE (ppa.RowID=@pRowID OR ISNULL(@pRowID,0)=0)
		 AND (ppa.PokerBetLimitRID=@pPokerBetLimitRID OR ISNULL(@pPokerBetLimitRID,0)=0)	 
		
    END;



GO
