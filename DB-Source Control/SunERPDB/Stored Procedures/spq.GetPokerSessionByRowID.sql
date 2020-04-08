SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerSessionByRowID]
    (
		@pRowID BIGINT		
    )
AS 
    BEGIN	  
	
	SELECT ps.RowID AS PokerSessionRID,
           ps.AgentCodein,
		   ps.UserType,
           ps.AppName,
           ps.ExtToken,
           ps.IpAddr,
           ps.RecStatus,
           ps.UpdBy,
           ps.UpdDT,
           ps.VoidBy,
           ps.VoidDT,
		   ps.UsrRID,
		   ISNULL(mu.NickName,'') AS UserName,
		   pa.RowID AS PokerAgentRID
	  FROM dbo.PokerSession ps
	  LEFT JOIN dbo.PokerUser mu ON mu.UsrRID=ps.UsrRID
	  LEFT JOIN dbo.PokerAgent pa ON (CAST(pa.RowID AS VARCHAR(14))=ps.AgentCodeIn AND pa.AgentCodeIn = '') OR (pa.AgentCodeIn <> '' AND pa.AgentCodeIn = ps.AgentCodeIn)
	  WHERE ps.RowID=@pRowID 

		
    END;



GO
