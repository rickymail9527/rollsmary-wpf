SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerSession]
    (
		@pRowID BIGINT,
		@pAppName VARCHAR(24)
    )
AS 
    BEGIN	  
	
	SELECT ps.RowID,
           ps.AgentCodeIn,
           ps.AppName,
           ps.ExtToken,
           ps.IpAddr,
           ps.RecStatus,
           ps.UpdBy,
           ps.UpdDT,
           ps.VoidBy,
           ps.VoidDT
	  FROM dbo.PokerSession ps
	  WHERE (ps.RowID=@pRowID OR ISNULL(@pRowID,0)=0)
	  AND (ps.AppName=@pAppName OR ISNULL(@pAppName,'')='')

		
    END;



GO
