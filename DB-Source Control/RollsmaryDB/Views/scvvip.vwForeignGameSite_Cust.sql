SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwForeignGameSite_Cust]
AS 
(SELECT
a.RowID, a.wGameSiteCode, b.wTitle AS wGameSiteName, a.wCurrCode, a.wMinBet, a.wMaxBet, 
a.wRemark, a.wStatus, a.wCapitalFxRate, a.wCapitalFxRateDiv, a.wCustFxRate, a.wCustFxRateDiv,
a.wUpdBy, a.wUpdDt
FROM
mForeignGameSite a with (nolock)
inner join mLookUp b with (nolock)
on a.wGameSiteCode = b.wCode and b.wType = 'F_GAMESITE')
GO
