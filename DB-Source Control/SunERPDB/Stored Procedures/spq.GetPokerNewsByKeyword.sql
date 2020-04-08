SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetPokerNewsByKeyword]
   	(	@pFromDate DATETIME2(7),
		@pToDate DATETIME2(7),
		@pLang varchar(10),
		@pActiveOnly CHAR(1),
		@pKeyword NVARCHAR(50),
		@pPageNo INT,
		@pPageSize INT ,
		@pDataCount INT output
    )
AS 
    BEGIN	  
	
	DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();


	SET @pDataCount =(SELECT COUNT(1)
	FROM  dbo.PokerNews pn 
	INNER JOIN dbo.PokerNewsContent pnc ON pnc.PokerNewsRID=pn.RowID 
	LEFT JOIN SUNERP_Doc.dbo.Document doc ON  RefRID=pnc.RowID  AND DocType='BANNER' AND Category='POKERNEWS' AND RefTable='PokerNewsContent' AND doc.SizeType='O' AND doc.RecStatus='A'
	WHERE  (pn.NewsDT>@pFromDate OR ISNULL(@pFromDate,'')='') AND 
		   (pn.NewsDT<@pToDate  OR ISNULL(@pToDate,'')='') AND		 
		   pnc.IsDefault='Y' AND
		   (pnc.Title LIKE '%'+@pKeyword+'%')and
		   (pn.RecStatus='A' OR @pActiveOnly='N'))


	;WITH ctePokerNewAppears AS (
		SELECT  pn.RowID AS PokerNewsRID, stuff( (select ',' + pngp.[RecGroup] FROM dbo.PokerNewsGroup pngp where pn.RowID = pngp.PokerNewsRID for xml path('') ), 1, 1, '' ) as PokerNewAppearsOn
		FROM dbo.PokerNews pn
		INNER JOIN dbo.PokerNewsGroup png ON png.PokerNewsRID=pn.RowID AND png.RecStatus = 'A'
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
	INNER JOIN dbo.PokerNewsContent pnc ON pnc.PokerNewsRID=pn.RowID  -- AND pnc.Lang=@pLang
	LEFT JOIN ctePokerNewAppears ctepna ON pn.RowID =ctepna.PokerNewsRID
	LEFT JOIN SUNERP_Doc.dbo.Document doc ON  RefRID=pnc.RowID  AND DocType='BANNER' AND Category='POKERNEWS' AND RefTable='PokerNewsContent' AND doc.SizeType='O' AND doc.RecStatus='A'
	WHERE  (pn.NewsDT>@pFromDate OR ISNULL(@pFromDate,'')='') AND 
		   (pn.NewsDT<@pToDate  OR ISNULL(@pToDate,'')='') AND 
		   pnc.IsDefault='Y' AND
		   (pnc.Title LIKE '%'+@pKeyword+'%')and
		   (pn.RecStatus='A' OR @pActiveOnly='N')
		ORDER BY  pn.EffectDT
		OFFSET @pPageNo*@pPageSize ROWS
		FETCH NEXT @pPageSize ROWS ONLY
		  
    END;


GO
