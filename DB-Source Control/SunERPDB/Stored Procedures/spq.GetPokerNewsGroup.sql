SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


Create PROCEDURE [spq].[GetPokerNewsGroup]
    (
		@pPokerNewsRID	BIGINT,
		@pGroup VARCHAR(20)
	
    )
AS 
    BEGIN	  
	

		SELECT png.PokerNewsRID,
               png.[Group]
		 FROM dbo.PokerNewsGroup png
		 WHERE (png.PokerNewsRID=@pPokerNewsRID OR ISNULL(@pPokerNewsRID,0)=0)
		 AND (png.[Group]=@pGroup OR ISNULL(@pGroup,'')='')	 
		
    END;




GO
