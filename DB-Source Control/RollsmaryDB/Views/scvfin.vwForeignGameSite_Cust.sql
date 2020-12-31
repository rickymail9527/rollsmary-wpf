SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
create view [scvfin].[vwForeignGameSite_Cust] as
select a.RowID,  a.wGameSiteCode, b.wTitle as wGameSiteName, a.wCurrCode, a.wMinBet, a.wMaxBet, 
a.wRemark, a.wStatus, a.wCapitalFxRate, a.wCapitalFxRateDiv, a.wCustFxRate, a.wCustFxRateDiv,
a.wUpdBy, a.wUpdDt
from mForeignGameSite a inner join mLookUp b on a.wGameSiteCode = b.wCode and b.wType = 'F_GAMESITE';
GO
