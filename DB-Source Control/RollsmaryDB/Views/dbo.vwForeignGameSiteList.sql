SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwForeignGameSiteList]
AS
select RowID, wCode as wGameSiteCode, wTitle as wGameSiteCName, wDescr as wGameSiteEName, wParentCode as wLocation
	from mLookUp 
	where 
		wCode in (SELECT wGameSiteCode FROM mForeignGameSite)
		AND wtype like '%F_GAMESITE%'







GO
