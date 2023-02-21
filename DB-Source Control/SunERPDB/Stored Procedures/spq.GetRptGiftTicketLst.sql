SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptGiftTicketLst]

AS
BEGIN
	SET NOCOUNT ON;

	SELECT gt.RowID, tt.Name
	FROM [dbo].[GiftTicket] gt
	INNER JOIN [dbo].[GiftTicketTranslation] tt
		ON gt.RowID = tt.GiftTicketRID
	WHERE
		tt.LanguageCode = 'zh-TW'
		AND gt.RecStatus = 'A'
		AND tt.RecStatus = 'A'
END
GO
