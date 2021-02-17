SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


Create PROCEDURE [spq].[GetPokerNewsContentByRowID]
    (
		@pPokerNewsContentRID	BIGINT
    )
AS 
    BEGIN	  

	SELECT pnc.RowID,
           pnc.PokerNewsRID,
           pnc.Lang,
           pnc.Title,
           pnc.Subtitle,
           pnc.Details,
           pnc.IsDefault,
           pnc.RecStatus,
           pnc.UpdBy,
           pnc.UpdDT,
           pnc.CrtBy,
           pnc.CrtTimestamp FROM dbo.PokerNewsContent pnc
		   WHERE pnc.RowID=@pPokerNewsContentRID
	 
		
    END;


GO
