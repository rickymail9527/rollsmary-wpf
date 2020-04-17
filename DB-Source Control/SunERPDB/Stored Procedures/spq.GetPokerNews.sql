SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNews]
    (
		@pPokerNewsRID	BIGINT,
		@pPokerTranRID BIGINT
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
               pn.CrtTimestamp,
			   pnc.Title,
			   pnc.Subtitle,
			   ISNULL(pt.GameType,'') AS GameType
		 FROM dbo.PokerNews pn
		 LEFT JOIN dbo.PokerNewsContent pnc ON pn.RowID = pnc.PokerNewsRID AND pnc.IsDefault = 'Y'
		 LEFT JOIN dbo.PokerTran pt ON pt.RowID = pn.PokerTranRID
		 WHERE (pn.RowID=@pPokerNewsRID OR ISNULL(@pPokerNewsRID,0)=0)
		 AND (pn.PokerTranRID=@pPokerTranRID OR ISNULL(@pPokerTranRID,0)=0)


	 
		
    END;



GO
