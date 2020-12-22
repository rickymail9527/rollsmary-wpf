SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftDisplayDtl]
(
	/******    Filters : accountType and categoryCode   *******/
	@pAccountType	NVARCHAR(30), 
	@pCategoryCode	NVARCHAR(30)
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT TOP 1
			gdi.AccountType,
			lui.wTitle,
			gdi.CategoryCode,
			mlu.Title,
			gdi.RecStatus,
			TranslationLst = ISNULL((SELECT
								gdi2.SeqNo,
								gdit2.RowID,
								gdit2.GiftDisplayItemRID,
								gdit2.LanguageCode,
								gdit2.Content
							FROM dbo.GiftDisplayItemTranslation gdit2 
							LEFT JOIN dbo.GiftDisplayItem gdi2 ON gdit2.GiftDisplayItemRID = gdi2.RowID
							WHERE gdi2.AccountType = typeKey.AccountType AND gdi2.CategoryCode = typeKey.CategoryCode AND gdit2.RecStatus = 'A'
							ORDER BY gdi2.SeqNo
						  FOR JSON PATH), '[]')
		FROM dbo.GiftDisplayItem AS gdi
		INNER JOIN
	(
	SELECT 
			gdi.AccountType,
			gdi.CategoryCode
	FROM dbo.GiftDisplayItem gdi
		GROUP BY
			gdi.AccountType,
			gdi.CategoryCode
	) typeKey ON typeKey.AccountType = gdi.AccountType AND typeKey.CategoryCode = gdi.CategoryCode
	INNER JOIN dbo.GiftDisplayItemTranslation AS gdit ON gdit.GiftDisplayItemRID = gdi.RowID
	INNER JOIN RollsMary.dbo.mLookUp AS lui ON lui.wType = 'AGENT_ACCT_TYPE' AND lui.wCode = gdi.AccountType
	INNER JOIN dbo.LookUpItem AS mlu ON mlu.RecType LIKE '%DISPLAY%' AND mlu.RecCode = gdi.CategoryCode
	WHERE (@pAccountType = '' OR gdi.AccountType = @pAccountType) AND (@pCategoryCode = '' OR gdi.CategoryCode = @pCategoryCode) AND gdi.RecStatus = 'A'
END
GO
