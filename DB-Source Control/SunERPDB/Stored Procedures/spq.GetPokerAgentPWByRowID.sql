SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerAgentPWByRowID]
    (
		@pRowID BIGINT
    )
AS 
    BEGIN	  
	
		SELECT pa.RowID,
			   pa.Password
			   FROM dbo.PokerAgent pa
			   WHERE (pa.RowID=@pRowID OR (@pRowID = 0 AND pa.AgentCodeIn = '' AND pa.Password <> ''))
	 
		
    END;



GO
