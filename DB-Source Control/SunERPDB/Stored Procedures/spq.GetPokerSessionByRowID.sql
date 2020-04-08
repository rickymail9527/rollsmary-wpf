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
           ps.VoidDT
	  FROM dbo.PokerSession ps
	  WHERE ps.RowID=@pRowID 

		
    END;



GO
