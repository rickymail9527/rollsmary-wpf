SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSettleTranPointSum_TryRun]
AS
SELECT
	  stpstr.RowID,
      stpstr.wType,
      stpstr.wRecordRid,
      stpstr.wCompNo,
      stpstr.wAgentCodeIn,
      stpstr.wCurrCode,
      stpstr.wSettleLineGrp,
      stpstr.wSettleYearMth,
      stpstr.wYearMth,
      stpstr.wExpirePeriod,
      stpstr.wFxRateLocalToHKD_Point_OrgTran,
      stpstr.wFxRateLocalToHKD_Point,
      stpstr.wDrinkMix_Org,
      stpstr.wDrinkShare_Org,
      stpstr.wDrinkNonShare_Org,
      stpstr.wDrinkMix,
      stpstr.wDrinkShare,
      stpstr.wDrinkNonShare,
      stpstr.wDrinkMixSettle,
      stpstr.wDrinkShareSettle,
      stpstr.wDrinkNonShareSettle,
      stpstr.wDrinkShareToCash_Point,
      stpstr.wDrinkShareToCash,
      stpstr.wDrinkShareToCashSettle,
      stpstr.wDrinkNonShareToCash_Point,
      stpstr.wDrinkNonShareToCash,
      stpstr.wDrinkToCashRate,
      stpstr.wDrinkGrp,
      stpstr.wSettleRID,
      stpstr.wIsDrinkToCash,
      stpstr.wAllowToDeductCardExp,
      stpstr.wDrinkCurr,
      stpstr.wLocationGrp,
      stpstr.wCageCodeIn
FROM [RollsMary].[dbo].[eSettleTranPointSum_TryRun] AS stpstr
WHERE 1 = 0;









GO
