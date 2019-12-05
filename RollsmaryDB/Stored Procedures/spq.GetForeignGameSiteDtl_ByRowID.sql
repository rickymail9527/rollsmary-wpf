SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetForeignGameSiteDtl_ByRowID]
	@pRowId bigint
AS
BEGIN
	select fgd.RowID,fgd.wForeignGameSiteRID,
		fg.wGameSiteCode,l2.wTitle as wGameSiteCName,fgd.wType,
		fg.wCurrCode,
		fgd.wValueFrom,fgd.wValueTo,
		--<For Type CheckIn, Rolling Type>
		fgd.wCommRate_Cash,fgd.wDrinkRate_Cash,fgd.wCommRate_IOU,fgd.wDrinkRate_IOU,fgd.wExtraCommRate,fgd.wExtraCond_RollTimesCheckIn,
		--For Type CheckIn_WL>
		fgd.wTotalLossFrom,fgd.wTotalLossTo,fgd.wDiscountRebateRate,fgd.wExtraDiscountRebateRate,fgd.wExtraCond_CreditDay,fgd.wExtraCond_TotalLossFrom,fgd.wExtraCond_TotalLossTo,
		fgd.wCreateDateTime,
		fgd.wStatus,fgd.wTerminatedDateTime, 
		fgd.wRemark,
		fgd.wUpdBy,fgd.wUpdDt,
		fgd.wCapitalFxRate,fgd.wCapitalFxRateDiv
	From mForeignGameSiteDtl fgd 
		LEFT JOIN mForeignGameSite fg on fg.RowID = fgd.wForeignGameSiteRID
		LEFT JOIN mLookup l2 on fg.wGameSiteCode = l2.wCode	
	where 
		l2.wType = 'F_GAMESITE' and l2.wActive = 'Y' AND fgd.RowID = @pRowId
END
GO
