SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNewsMsgByRowID]
    (
		@pPokerNewsRID	BIGINT
    )
AS 
    BEGIN	  
	
	;WITH ctePokerNewAppears AS (
		SELECT  pn.RowID AS PokerNewsRID, stuff( (select ',' + pngp.[RecGroup] FROM dbo.PokerNewsGroup pngp where pn.RowID= pngp.PokerNewsRID  AND pngp.RecStatus='A' for xml path('') ), 1, 1, '' ) as PokerNewAppearsOn
		FROM dbo.PokerNews pn
		INNER JOIN dbo.PokerNewsGroup png ON png.PokerNewsRID=pn.RowID AND png.RecStatus='A'
		GROUP BY pn.RowID
	)
		SELECT pn.RowID AS PokerNewsRID ,
		   pn.NewsDT,
		   pn.RecStatus,
		   pnc.Title,
		   pnc.Subtitle,
		   pnc.Details,	
		   pnc.IsDefault,
		   pn.EffectDT,
		   pn.ExpireDT,
		   pn.PrivacyView,
		   pn.PrivacyViewData,
		   pn.IsPinTop,
		   ISNULL(doc.FileData,cast (''  AS VARBINARY)) AS  FileData,
		   pn.UpdDT,
		   ISNULL( ctepna.PokerNewAppearsOn,'') PokerNewAppearsOn
	FROM  dbo.PokerNews pn 
	INNER JOIN dbo.PokerNewsContent pnc ON pnc.PokerNewsRID=pn.RowID 
	LEFT JOIN ctePokerNewAppears ctepna ON pn.RowID =ctepna.PokerNewsRID
	LEFT JOIN SUNERP_Doc.dbo.Document doc ON  RefRID=pnc.RowID  AND DocType='BANNER' AND Category='POKERNEWS' AND RefTable='PokerNewsContent' AND doc.RecStatus='A'
	WHERE  pn.RowID=@pPokerNewsRID AND 
		   pnc.IsDefault='Y'
		  

	 
		
    END;

GO
