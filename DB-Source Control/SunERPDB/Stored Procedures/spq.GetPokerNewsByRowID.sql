SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNewsByRowID]
    (
		@pPokerNewsRID	BIGINT
    )
AS 
    BEGIN	  
	

		SELECT pn.RowID,
               pn.PokerTranRID,
               pn.EffectDT,
               pn.ExpireDT,
               pn.PrivacyView,
               pn.PrivacyViewData,
               pn.NewsDT,
               pn.IsPinTop,
               pn.RecStatus,
               pn.UpdBy,
               pn.UpdDT,
               pn.CrtBy,
               pn.CrtTimestamp 
		 FROM dbo.PokerNews pn
		 WHERE pn.RowID=@pPokerNewsRID


	 
		
    END;

GO
