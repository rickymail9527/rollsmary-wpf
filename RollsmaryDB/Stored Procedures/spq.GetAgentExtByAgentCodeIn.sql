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
		mae.wMarketLevelType,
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
		mae.wIsSpecApprovedCredit,
		ma.wAgentType,
		ma2.wAgentCodeIn AS wMDBossAgentCodeIn,
		ma2.wCName AS wMDBossCName,
		ma2.wNickName AS wMDBossNickName,
		isnull(ma2.wSex, 'M') As wMDBossSex,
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
		ma.wNationality
	FROM dbo.mAgentExt mae
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = mae.wAgentCodeIn
	LEFT JOIN dbo.mAgent ma2 ON ma2.wUpLvlAgentCodeIn = ma.wAgentCodeIn AND ma2.wAuthIdentity = 'MDBOSS' AND ma2.wType = 'AUTH' AND ma2.wStatus = 'A'
	LEFT JOIN dbo.mCountry mc ON mc.wCountryCode = mae.wPlaceOfIssue
	LEFT JOIN dbo.mCountryDtl mcd ON mcd.wCountryDtlCode = mae.wPlaceOfIssue
	LEFT JOIN dbo.mCountryDtl province ON province.wCountryDtlCode = mae.wProvinceCode
	LEFT JOIN dbo.mCountryDtl city ON city.wCountryDtlCode = mae.wCityCode
	LEFT JOIN dbo.mCountryDtl county ON county.wCountryDtlCode = mae.wCountyCode
	LEFT JOIN dbo.mCountryDtl street ON street.wCountryDtlCode = mae.wStreetCode
	WHERE mae.wAgentCodeIn = @pAgentCodeIn


	
END


GO
