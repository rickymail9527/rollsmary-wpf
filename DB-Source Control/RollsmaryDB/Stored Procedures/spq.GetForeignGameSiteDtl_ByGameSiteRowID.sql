SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignGameSiteDtl_ByGameSiteRowID]
	@pGameSiteRowId bigint
AS
BEGIN
	select fgd.RowID,fgd.wForeignGameSiteRID,
		fg.wGameSiteCode,l2.wTitle as wGameSiteCName,fgd.wType,
		fg.wCurrCode,m.wCName as wCurrencyName,
		fgd.wValueFrom,fgd.wValueTo,
		--<For Type CheckIn, Rolling Type>
		fgd.wCommRate_Cash,fgd.wDrinkRate_Cash,fgd.wCommRate_IOU,fgd.wDrinkRate_IOU,fgd.wExtraCommRate,fgd.wExtraCond_RollTimesCheckIn,
		--For Type CheckIn_WL>
		fgd.wTotalLossFrom,fgd.wTotalLossTo,fgd.wDiscountRebateRate,fgd.wExtraDiscountRebateRate,fgd.wExtraCond_CreditDay,fgd.wExtraCond_TotalLossFrom,fgd.wExtraCond_TotalLossTo,
		fgd.wCreateDateTime,
		fgd.wStatus,fgd.wTerminatedDateTime, 
		fgd.wRemark,
		p.wCName ,fgd.wUpdBy,fgd.wUpdDt,
		(CASE WHEN wValueFrom=0 And wValueTo=0 THEN '' ELSE
			(dbo.FormatNumber(wValueFrom/10000, default, default) + ' - ' + dbo.FormatNumber(wValueTo/10000, default, default)) END) as wValueRange,
		(CASE WHEN wTotalLossFrom=0 And wTotalLossTo=0 THEN '' ELSE
			(dbo.FormatNumber(wTotalLossFrom/10000, default, default) + ' - ' + dbo.FormatNumber(wTotalLossTo/10000, default, default)) END) as wTotalLossRange,
		(CASE WHEN wExtraCond_TotalLossFrom=0 And wExtraCond_TotalLossTo=0 THEN '' ELSE
			(dbo.FormatNumber(wExtraCond_TotalLossFrom/10000, default, default) + ' - ' + dbo.FormatNumber(wExtraCond_TotalLossTo/10000, default, default)) END) as wExtraCond_TotalLossRange,
		fgd.wCapitalFxRate,fgd.wCapitalFxRateDiv
	From mForeignGameSiteDtl fgd 
		LEFT JOIN mForeignGameSite fg on fg.RowID = fgd.wForeignGameSiteRID
		LEFT JOIN mUsr p on p.RowId = fgd.wUpdBy
		LEFT Join mCurrency m on fg.wCurrCode = m.wCurrCode
		LEFT JOIN mLookup l2 on fg.wGameSiteCode = l2.wCode	
	where 
		l2.wType = 'F_GAMESITE' and l2.wActive = 'Y'
		AND (@pGameSiteRowId IS NULL OR fgd.wForeignGameSiteRID = @pGameSiteRowId)
END
GO
