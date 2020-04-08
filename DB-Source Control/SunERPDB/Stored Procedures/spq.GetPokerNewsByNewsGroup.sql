SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNewsByNewsGroup]
    (	@pPokerSessionRID BIGINT,
		@pPokerNewsGroup VARCHAR(20),
		@pLang varchar(10)
    )
AS 
    BEGIN	  

	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

	SELECT pn.RowID AS PokerNewsRID ,
		   pn.NewsDT,
		   pnc.Title,
		   pnc.Subtitle,
		   pnc.Details,	
		   pnc.IsDefault,
		   pn.EffectDT,
		   pn.ExpireDT,
		   pn.PrivacyView,
		   pn.PrivacyViewData,
		   pn.IsPinTop,
		   ISNULL(doc.FileData,cast (''  AS VARBINARY)) AS  FileData
	FROM dbo.PokerNewsGroup png 
	INNER JOIN dbo.PokerNews pn ON pn.RowID=png.PokerNewsRID AND pn.RecStatus='A'
	INNER JOIN dbo.PokerNewsContent pnc ON pnc.PokerNewsRID=pn.RowID   AND pnc.RecStatus='A' AND pnc.Lang=@pLang
	LEFT JOIN SUNERP_Doc.dbo.Document doc ON  RefRID=pnc.RowID  AND DocType='BANNER' AND Category='POKER_NEWS' AND RefTable='PokerNewsContent' 
	WHERE png.[Group]=@pPokerNewsGroup AND @sNow<pn.ExpireDT
		  
    END;


GO
