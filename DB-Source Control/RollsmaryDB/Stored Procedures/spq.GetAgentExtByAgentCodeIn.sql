SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetAgentExtByAgentCodeIn] '1000010180'

CREATE PROCEDURE [spq].[GetAgentExtByAgentCodeIn] (@pAgentCodeIn VARCHAR(14))
AS
BEGIN
	SET NOCOUNT ON;

	SELECT mae.wAgentCodeIn,
		mae.wOutsideCreditRemark,
		mae.wIntroducerCredit,
		mae.wUpdBy,
		mae.wUpdDt,
		mae.wStopM,
		mae.wStopMRecoverCount,
		mae.wStopSettleTran,
		mae.wCreditBlackList,
		mae.wLastSettleDt,
		mae.wLastOverdueSettleDt,
		mae.wExpCreditAmt,
		mae.wStopExp,
		mae.wExpAutoPay,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END  AS wMarketLevelType,
		mae.wAccAppFormData, 
		mae.wAccAppFormSignRID,		
		mae.wSmallAmount,
		mae.wRollSMSUnderAgent,
		mae.wDownloadSunCityApp,
		mae.wSubscribeSunCity,
		mae.wIntroSunChat,
		mae.wDoNotDistrubList,
		mae.wCardValidFrom,
		mae.wFirstChoiceMessage,
		mae.wMembershipClubRemark,
		mae.wInternalUse,
		mae.wPlaceOfIssue,
		mae.wBindingSunAppTel,
		mae.wIsSupremacy,
        mae.wStoreOutPeriodLimit,
        mae.wStoreOutPeriodLimitAmt,
        mae.wStoreOutOneTimeLimit,
        mae.wStoreOutOneTimeLimitAmt,
		mae.wIsManualAgentType,
		mae.wIsPatron,
		mae.wIsMDCount,
		mae.wMDAdjust,
		mae.wIsNewsSubscripted,
		mae.wIsIntroSunChat,
		mae.wIsOnDontDisturbList,
		mae.wAgentTypeRemark,
		mae.wExtGrpProfitRate,
		mae.wIsExtGrp,
		mae.wLabelCashSecretPlay,
		mae.wLabelCreditSecretPlay,
		mae.wLabelIsFreeMargin,
		mae.wIsFamous,
		mae.wSunAppTransferLimit,
		mae.wIsSunAppTransfer,
		mae.wIsSpecApprovedCredit,
		ma.wAgentType,
		ma2.wAgentCodeIn AS wMDBossAgentCodeIn,
		ma2.wCName AS wMDBossCName,
		ma2.wNickName AS wMDBossNickName,		
		isnull(ma2.wSex, 'M') As wMDBossSex,
		ma2.wBirthDate AS wMDBossBirthDate,
		-- MD BOSS ADDRESS
		CASE 
			WHEN mc2.wCName IS NOT NULL THEN (mc.wCName)
			WHEN mcd2.wCName IS NOT NULL THEN (mcd.wCName)
			ELSE ''
		END AS wMDBossPlaceOfIssueDesc,
		(CASE WHEN ma2.wNationality = 'CHN' THEN mae2.wProvinceCode ELSE '' END) AS wMDBossProvinceCode,
		(CASE WHEN ma2.wNationality = 'CHN' THEN ISNULL(province2.wCName,'') + ISNULL(province2.wCSuffix,'') ELSE '' END) AS wMDBossProvinceDesc,
		(CASE WHEN ma2.wNationality = 'CHN' THEN mae2.wCityCode ELSE '' END) AS wMDBossCityCode,
		(CASE WHEN ma2.wNationality = 'CHN' THEN ISNULL(city2.wCName,'') + ISNULL(city2.wCSuffix,'') ELSE '' END) AS wMDBossCityDesc,
		(CASE WHEN ma2.wNationality = 'CHN' THEN mae2.wCountyCode ELSE '' END) AS wMDBossCountyCode,
		(CASE WHEN ma2.wNationality = 'CHN' THEN ISNULL(county2.wCName,'') + ISNULL(county2.wCSuffix,'') ELSE '' END) AS wMDBossCountyDesc,
		(CASE WHEN ma2.wNationality = 'CHN' THEN mae2.wStreetCode ELSE '' END) AS wMDBossStreetCode,
		(CASE WHEN ma2.wNationality = 'CHN' THEN ISNULL(street2.wCName,'') + ISNULL(street2.wCSuffix,'') ELSE '' END) AS wMDBossStreetDesc,
		CASE 
			WHEN mc.wCName IS NOT NULL THEN (mc.wCName)
			WHEN mcd.wCName IS NOT NULL THEN (mcd.wCName)
			ELSE ''
		END AS wPlaceOfIssueDesc,
		(CASE WHEN ma.wNationality = 'CHN' THEN mae.wProvinceCode ELSE '' END) AS wProvinceCode,
		(CASE WHEN ma.wNationality = 'CHN' THEN ISNULL(province.wCName,'') + ISNULL(province.wCSuffix,'') ELSE '' END) AS wProvinceDesc,
		(CASE WHEN ma.wNationality = 'CHN' THEN mae.wCityCode ELSE '' END) AS wCityCode,
		(CASE WHEN ma.wNationality = 'CHN' THEN ISNULL(city.wCName,'') + ISNULL(city.wCSuffix,'') ELSE '' END) AS wCityDesc,
		(CASE WHEN ma.wNationality = 'CHN' THEN mae.wCountyCode ELSE '' END) AS wCountyCode,
		(CASE WHEN ma.wNationality = 'CHN' THEN ISNULL(county.wCName,'') + ISNULL(county.wCSuffix,'') ELSE '' END) AS wCountyDesc,
		(CASE WHEN ma.wNationality = 'CHN' THEN mae.wStreetCode ELSE '' END) AS wStreetCode,
		(CASE WHEN ma.wNationality = 'CHN' THEN ISNULL(street.wCName,'') + ISNULL(street.wCSuffix,'') ELSE '' END) AS wStreetDesc,
		mae.wIsCompRelate,
		mae.wAgentCodeIn_CompRelate,
		ma.wNationality,
		ma2.wNationality AS wMDBossNationality,
		mae.wFollowByUsrID,
		ISNULL(mae.wAuRemark,'N') AS wAuRemark,
		mae.wAuRemarkValue,
		mae.wIsSpecialCreateAcct,
		mae.wSpecialCreateDept,
		mae.wSpecialCreateContent,
		mae.wIsSpecialCreateQualified,
		ISNULL(pa.IsActivatePoker,'N') AS wIsActivatePoker,
		ISNULL( pa.IsInsurePoker,'N') AS wIsInsurePoker,
		ISNULL(pa.IsPokerMNotic,'N') AS wIsPokerMNotic,
		ISNULL(pa.ExcludePokerComm,'N') AS wExcludePokerComm,
		mae.wOtherLineGrpStoreNegative,
		mae.wOtherLineGrpStoreNegativeAmt,
		mae.wFreeHandlingFee,
		mae.wIsAgentNameChanged,
		mae.wProfessionCode, 
		mae.wProfessionRemark, 
		mae.wProfessionPosition, 
		mae.wSourceOfFundCode, 
		mae.wSourceOfFundRemark,
		mae.wReferrerProfileRID,
		mae.wExcludeSMSNotice
	FROM dbo.mAgentExt mae
	LEFT JOIN mAgentIdentity mi ON mae.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma2 ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma2.wAuthIdentity = 'MDBOSS' AND ma2.wType = 'AUTH' AND ma2.wStatus = 'A'
	LEFT JOIN mAgentExt mae2 ON ma2.wAgentCodeIn = mae2.wAgentCodeIn
	LEFT JOIN dbo.mCountry mc2 ON mc2.wCountryCode = mae2.wPlaceOfIssue
	LEFT JOIN dbo.mCountryDtl mcd2 ON mcd2.wCountryDtlCode = mae2.wPlaceOfIssue
	LEFT JOIN dbo.mCountryDtl province2 ON province2.wCountryDtlCode = mae2.wProvinceCode
	LEFT JOIN dbo.mCountryDtl city2 ON city2.wCountryDtlCode = mae2.wCityCode
	LEFT JOIN dbo.mCountryDtl county2 ON county2.wCountryDtlCode = mae2.wCountyCode
	LEFT JOIN dbo.mCountryDtl street2 ON street2.wCountryDtlCode = mae2.wStreetCode
	LEFT JOIN dbo.mCountry mc ON mc.wCountryCode = mae.wPlaceOfIssue
	LEFT JOIN dbo.mCountryDtl mcd ON mcd.wCountryDtlCode = mae.wPlaceOfIssue
	LEFT JOIN dbo.mCountryDtl province ON province.wCountryDtlCode = mae.wProvinceCode
	LEFT JOIN dbo.mCountryDtl city ON city.wCountryDtlCode = mae.wCityCode
	LEFT JOIN dbo.mCountryDtl county ON county.wCountryDtlCode = mae.wCountyCode
	LEFT JOIN dbo.mCountryDtl street ON street.wCountryDtlCode = mae.wStreetCode
	LEFT JOIN SUNERP.dbo.PokerAgent pa ON pa.AgentCodeIn=mae.wAgentCodeIn
	WHERE mae.wAgentCodeIn = @pAgentCodeIn

END





GO
yCode
	LEFT JOIN dbo.mCountryDtl street ON street.wCountryDtlCode = mae.wStreetCode
	LEFT JOIN SUNERP.dbo.PokerAgent pa ON pa.AgentCodeIn=mae.wAgentCodeIn
	WHERE mae.wAgentCodeIn = @pAgentCodeIn

END





GO
