SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Finance_GetGiftDisplayItemList]
	@pAgentCodeIn VARCHAR(16),
	@pLangCd VARCHAR(5)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT
		di.CategoryCode, dt.Content
	FROM dbo.GiftDisplayItemTranslation dt
		LEFT JOIN dbo.GiftDisplayItem di
			ON di.RowID = dt.GiftDisplayItemRID
	WHERE
		di.AccountType = (SELECT wAccountType FROM [RollsMary].[dbo].[mAgent] WHERE wAgentCodeIn = @pAgentCodeIn)
			AND dt.LanguageCode = @pLangCd
			AND dt.RecStatus = 'A'
			AND di.RecStatus = 'A'
END
GO
