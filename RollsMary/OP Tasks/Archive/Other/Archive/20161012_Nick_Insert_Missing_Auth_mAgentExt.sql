DECLARE @sContext_info VARBINARY(128);
SET @sContext_info = CAST('skipTableLog' AS VARBINARY(128));
SET CONTEXT_INFO @sContext_info;

--INSERT INTO [dbo].[mAgentExt]
--	(wAgentCodeIn, wOutsideCreditRemark, wIntroducerCredit, wUpdBy, wUpdDt, wStopM, wStopMRecoverCount, 
--	wStopSettleTran, wCreditBlackList, wExpCreditAmt, wStopExp, wExpAutoPay, wMarketLevelType, wSmallAmount, wRollSMSUnderAgent,
--	wDownloadSunCityApp, wSubscribeSunCity, wIntroSunChat, wDoNotDistrubList, wFirstChoiceMessage, wMembershipClubRemark, wInternalUse, 
--	wPlaceOfIssue, wBindingSunAppTel, wIsSupremacy)
SELECT 
	ma.wAgentCodeIn, NULL AS wOutsideCreditRemark, NULL AS wIntroducerCredit, 0 AS wUpdBy, dbo.fnUTC8Now() AS wUpdDt, 'N' AS wStopM, 0 AS wStopMRecoverCount, 
	'N' AS wStopSettleTran, 'N' AS wCreditBlackList, 0 AS wExpCreditAmt, 'N' AS wStopExp, 'N' AS wExpAutoPay, 'EMPTY' AS wMarketLevelType, 'N' AS wSmallAmount, 'N' AS wRollSMSUnderAgent, 
	'N' AS wDownloadSunCityApp, 'N' AS wSubscribeSunCity, 'N' AS wIntroSunChat, 'N' AS wDoNotDistrubList, '' AS wFirstChoiceMessage, '' AS wMembershipClubRemark, 'N' AS wInternalUse,
	'' AS wPlaceOfIssue, ma.wTel AS wBindingSunAppTel, 'N' AS wIsSupremacy 
FROM dbo.mAgent ma
left JOIN dbo.mAgentExt mae
	ON ma.wAgentCodeIn = mae.wAgentCodeIn
WHERE 
	ma.wType = 'AUTH'
	AND mae.wAgentCodeIn IS null