SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetPokerAgentByRowID]
    (
		@pRowID BIGINT
    )
AS 
    BEGIN	  
	
		SELECT pa.RowID,
			   pa.Password
			   
			   FROM dbo.PokerAgent pa
			   WHERE pa.RowID=@pRowID
	 
		
    END;



GO
