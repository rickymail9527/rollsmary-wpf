SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetGiftDisplayList]
(
	/******    Filters : accountType and categoryCode   *******/
	@pAccountType	NVARCHAR(30) = '', 
	@pCategoryCode	NVARCHAR(30) = '',
	@pRecStatus	NVARCHAR(30) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	SELECT 
			gdi.RowID,
			gdi.AccountType,
			lui.wTitle,
			gdi.CategoryCode,
			mlu.Title,
			gdi.SeqNo,
		--	gdi.RecStatus,
		--	REPLACE(REPLACE(gdi.RecStatus,'A',N'有效'),'T',N'中止') AS RecStatusName,
			gdi.CrtTimestamp,
			gdi.UpdDT,
			gdi.UpdBy,
			mUsr.wCName AS UpdByName,
			gdi.CrtBy,
			mUsr.wCName AS CrtByName,
			gdit.Content,
			ContentList = ISNULL((SELECT 
									gdit2.Content
							  FROM dbo.GiftDisplayItemTranslation gdit2 
							  LEFT JOIN dbo.GiftDisplayItem gdi2 ON gdit2.GiftDisplayItemRID = gdi2.RowID
							  WHERE gdi2.AccountType = typeKey.AccountType AND gdi2.CategoryCode = typeKey.CategoryCode AND  gdit2.LanguageCode = 'zh-TW' AND gdit2.RecStatus = 'A'
							  FOR JSON PATH), '[]')
		FROM dbo.GiftDisplayItem AS gdi
		INNER JOIN
	(
	SELECT 
			gdi.AccountType,
			gdi.CategoryCode,
			1 AS SeqNo
	FROM dbo.GiftDisplayItem gdi
		GROUP BY
			gdi.AccountType,
			gdi.CategoryCode
	) typeKey ON typeKey.AccountType = gdi.AccountType AND typeKey.CategoryCode = gdi.CategoryCode AND typeKey.SeqNo = gdi.SeqNo
	INNER JOIN dbo.GiftDisplayItemTranslation AS gdit ON gdit.GiftDisplayItemRID = gdi.RowID AND gdit.LanguageCode = 'zh-TW' AND gdit.RecStatus = 'A'
	INNER JOIN RollsMary.dbo.mLookUp AS lui ON lui.wType = 'AGENT_ACCT_TYPE' AND lui.wCode = gdi.AccountType
	INNER JOIN dbo.LookUpItem AS mlu ON mlu.RecType LIKE '%DISPLAY%' AND mlu.RecCode = gdi.CategoryCode
	INNER JOIN  RollsMary.dbo.mUsr AS mUsr ON mUsr.RowID = CASE gdi.UpdBy WHEN 0 THEN 1 ELSE gdi.UpdBy END
	WHERE (@pAccountType = '' OR gdi.AccountType = @pAccountType) AND (@pCategoryCode = '' OR gdi.CategoryCode = @pCategoryCode) AND (@pRecStatus = '' OR gdi.RecStatus = @pRecStatus)
END
GO
