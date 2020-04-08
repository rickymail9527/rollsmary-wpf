SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO












CREATE VIEW [arch].[vwSettleTranInstantDtlSum]
AS
SELECT
	  stids.RowID,
      stids.wSettleTranNo,
      stids.wAgentCodeIn,
      stids.wTranType,
      stids.wSettleCompNo,
      stids.wRollType,
      stids.wTableType,
      stids.wPlayType,
      stids.wChipCode,
      stids.wCurrCode,
      stids.wCardCode,
      stids.wShowType,
      stids.wRolling,
      stids.wComm,
      stids.wCommCutOff,
      stids.wCommDiff,
      stids.wExpDeduct,
      stids.wBFExpDeduct,
      stids.wReferRID,
      stids.wType,
      stids.wIsMthInterestRoll,
      stids.wIsLocalCapital,
      stids.wFxRate,
      stids.wRefNoBPlay,
      stids.wGuid,
      stids.wItemCode,
      stids.wRpt_Macau_Share_HKD,
      stids.wRpt_Macau_Share_CNY,
      stids.wRpt_Macau_NonShare_HKD,
      stids.wRpt_Macau_NonShare_CNY,
      stids.wRpt_Philip_HKD,
      stids.wRpt_Philip_CNY,
      stids.wRpt_Philip_PHP,
	  stids.wRpt_Philip_TWD,
      stids.wRpt_Aust_AUD,
      stids.wRpt_Aust_HKD,
      stids.wRpt_Aust_CNY,
      stids.wRpt_Korea_KRW,
      stids.wRpt_Korea_CNY,
      stids.wPt_LocationGrp,
      stids.wPt_CurrCode,
      stids.wPt_ShareAmount,
      stids.wPt_NonShareAmount,
      stids.wPt_SettleLocationGrp,
      stids.wPt_FxRateDaily,
      stids.wPt_DeductRatio,
      stids.wPt_SettleCurrCode,
      stids.wPt_ShareSettleAmount,
      stids.wPt_NonShareSettleAmount,
	  stids.wPt_IsWynnShare,
      stids.wCC_ToAgentCodeIn,
      stids.wCC_ToSettleCompNo,
      stids.wCC_ToCurrCode,
      stids.wCC_ToAmount,
      stids.wCommOrg,
      stids.wCommRate,
      stids.wDrinkRate,
      stids.wRpt_Viet_HKD,
      stids.wRpt_Viet_CNY,
      stids.wTelbSessionID,
      stids.wFxRateChip,
      stids.wSettleCageCodeIn,
      stids.wCC_ToSettleCageCodeIn,
	  stids.wDrink,
	  stids.wDrinkCutOff,
	  stids.wDrinkDiff,
	  stids.wRpt_Camb_HKD,
	  stids.wRpt_Camb_CNY,
	  stids.wRpt_Camb_USD,
	  stids.wRpt_Macau_WynnShare_HKD, 
	  stids.wRpt_Macau_WynnShare_CNY
FROM [RollsMary].[dbo].[eSettleTranInstantDtlSum] AS stids
WHERE 1 = 0;














GO
