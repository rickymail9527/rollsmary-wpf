SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNewsContent]
    (
		@pPokerNewsContentRID	BIGINT,
		@pPokerNewsRID BIGINT,
		@pLang VARCHAR(10)
    )
AS 
    BEGIN	  
	

		SELECT pn.RowID,
               pn.PokerNewsRID,
               pn.Lang,
               pn.Title,
               pn.Subtitle,
               pn.Details,
               pn.IsDefault,
               pn.RecStatus,
               pn.UpdBy,
               pn.UpdDT,
               pn.CrtBy,
               pn.CrtTimestamp
		 FROM dbo.PokerNewsContent pn
		 WHERE (pn.RowID=@pPokerNewsContentRID OR ISNULL(@pPokerNewsContentRID,0)=0)
		 AND (pn.PokerNewsRID=@pPokerNewsRID OR ISNULL(@pPokerNewsRID,0)=0)
		 AND (pn.Lang=@pLang OR ISNULL(@pLang,'')='')
		 
	 
		
    END;




GO
