SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignGameSiteList]

AS
BEGIN
	SET NOCOUNT ON;
	SELECT RowID, wCode AS wGameSiteCode, wTitle AS wGameSiteCName, wDescr AS wGameSiteEName, wParentCode AS wLocation
	FROM mLookUp 
	WHERE 
		wCode in (SELECT wGameSiteCode FROM mForeignGameSite)
		AND wtype like '%F_GAMESITE%'
	ORDER BY wGameSiteCName ASC
END
GO
