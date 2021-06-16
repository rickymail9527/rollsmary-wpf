SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNewsGroup]
    (
		@pRowID BIGINT,
		@pPokerNewsRID	BIGINT,
		@pGroup VARCHAR(20)
	
    )
AS 
    BEGIN	  
	

		SELECT 
		       png.RowID,
		       png.PokerNewsRID,
               png.[RecGroup]
		 FROM dbo.PokerNewsGroup png
		 WHERE  (png.RowID = @pRowID OR ISNULL(@pRowID,0)=0)
		 AND (png.PokerNewsRID=@pPokerNewsRID OR ISNULL(@pPokerNewsRID,0)=0)
		 AND (png.[RecGroup]=@pGroup OR ISNULL(@pGroup,'')='')	 
		
    END;




GO
