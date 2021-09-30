SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwAgentExt]
AS
SELECT
wAgentCodeIn, wInternalUse, wPlaceOfIssue, wProvinceCode, wCityCode, wCountyCode, wSpecialCreateDept,
wIsSpecialCreateQualified, wIsManualAgentType, wIsPatron, wIsFamous, wMarketLevelType, wIsMDCount,
wIsCompRelate, wAgentCodeIn_CompRelate, wStatusRecoverCount, wCreditBlackList,  wStopM,
wLastSettleDt, wLastOverdueSettleDt, wStopSettleTran, wStopMRecoverCount, wSmallAmount, wIsSpecialCreateAcct,
wIsSpecApprovedCredit, wOutsideCreditRemark, wIntroducerCredit, wStopExp, wExpAutoPay, wExpCreditAmt,
wIsSupremacy, wIsExtGrp, wExtGrpProfitRate, wStoreOutPeriodLimit, wStoreOutPeriodLimitAmt, wStoreOutOneTimeLimit,
wStoreOutOneTimeLimitAmt, wOtherLineGrpStoreNegative, wOtherLineGrpStoreNegativeAmt, wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList,
wLabelCashSecretPlay, wLabelCreditSecretPlay, wLabelIsFreeMargin, wDownloadSunCityApp, wSubscribeSunCity, wIntroSunChat,
wDoNotDistrubList, wFirstChoiceMessage, wIsActivatePoker, wIsInsurePoker, wIsPokerMNotic, wExcludePokerComm,
wUpdBy, wUpdDt
FROM
mAgentExt with (nolock)
GO
