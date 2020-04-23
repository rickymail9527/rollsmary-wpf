SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgentSummary_MDBoss] (
	@pAgentCodeIn VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON
	
	;WITH cteAuthAccess AS (
		SELECT maaa.wAgentCodeIn,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS wAuComm,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS wAuIOU,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS wAuRoom,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS wAuStore,
			ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS wAuShopping
		FROM dbo.mLookUp mlu
		LEFT JOIN dbo.mAgentAuthAccess maaa
			ON maaa.wAuTypeCode = mlu.wCode
		WHERE mlu.wType = 'AG_AUTH_ACCESS'
			AND mlu.wCode IN ('AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING')
		GROUP BY maaa.wAgentCodeIn
	)


	SELECT 
		a.RowID,
		a.wCompNo,
		a.wCageCodeIn,
		a.wAgentCode,
		a.wSubCode,
		a.wAgentCodeIn,
		a.wCName,
		a.wEName,
		a.wNickName,
		a.wSex,
		a.wBirthDate,
		a.wAddress,
		a.wTel,
		a.wTelSMS,
		a.wTelSMS_Roll,
		a.wIDType,
		a.wIDNo,
		a.wNationality,
	   country.wCName + (CASE WHEN (a.wNationality = 'CHN') THEN ISNULL(cd_Pro.wCName, '') + ISNULL(cd_Pro.wCSuffix, '') + ISNULL(cd_City.wCName, '') + ISNULL(cd_City.wCSuffix, '') + 
			    				     ISNULL(cd_Coun.wCName, '') + ISNULL(cd_Coun.wCSuffix, '') + ISNULL(cd_Street.wCName, '') + ISNULL(cd_Street.wCSuffix, '') ELSE '' END) AS wProvince,
		a.wLang1,
		a.wLang2,
		a.wEmail,
		a.wRemark,
		a.wGroupRemark,
		a.wWebPassword,
		a.wAgentLevel,
		a.wUpLvlAgentCodeIn,
		a.wIntroducerCodeIn,
		a.wIntroducerCodeIn2,
		a.wIntroducerRemark,
		a.wAllLevelAgentCodeIn,
		a.wMemberCardNo,
		ISNULL(caa.wAuComm, 'N') AS wAuComm,
		ISNULL(caa.wAuStore, 'N') AS wAuStore,
		ISNULL(caa.wAuIOU, 'N') AS wAuIOU,
		ISNULL(caa.wAuRoom, 'N') AS wAuRoom,
		a.wAuTicket,
		a.wAuExp,
		a.wAuStoreBook,
		a.wAuOther,
		a.wAuOtherRemark,
		a.wRelateAgentCodeIn,
		a.wAccountType,
		a.wAccountType1,
		a.wCreateDate,
		a.wTerminateDate,
		a.wLineGrp,
		a.wStatus,
		a.wCurAgentCodeIn,
		a.wCurAgentCode,
		a.wType,
		a.wUpdBy,
		a.wUpdDt,
		a.wTelSMS_IOU,
		a.wStoreLock,
		a.wStoreNegative,
		a.wSort1,
		a.wSort2,
		a.wSort3,
		a.wShareJoinDate,
		a.wIsShareGrp,
		a.wShareLevel,
		a.wStoreAmt,
		a.wStoreNoInt,
		a.wTelSMS_Exp,
		a.wSmsSingleRoom,
		a.wTelOther,
		a.wIntroducerStaff,
		a.wAuthIdentity,
		a.wCity,
		a.wAuthBy,
		a.wInternalRemark,
		a.wGroupNo,
		a.wAgentNo,
		a.wAgentCode_Src,
		a.wAgentCode_Old,
		a.wShareGrp,
		a.wAgentCode_Display,
		a.wInternalUse,
		a.wAcctType,
		a.wAppliedBy,
		a.wTitle,
		a.wTitleOther,
		a.wLastName,
		a.wFirstName,
		a.wPinyin,
		a.wPhoneOthers,
		a.wPhoneSameAsSms,
		a.wSmsTested,
		a.wWeibo,
		a.wQQ,
		a.wFacebook,
		a.wOtherSocialMedia,
		a.wPostalCode,
		a.wStaffReferral,
		a.wSpokenLang,
		a.wSpokenOther,
		a.wWrittenLang,
		a.wContactMethod,
		a.wHasNameCard,
		a.wDtCrt,
		a.wDtApproved,
		a.wCountry,
		a.wTempAppId,
		a.wPassptExpiry,
		a.wApprovedby,
		a.wCrtby,
		a.wCanBeElite,
		a.wIsInterestedInGoft,
		a.wIsBindingMobileSunApps,
		a.wIsNameCardProvided,
		a.wOverseasVIPExp,
		a.wOverseasVIPExpDtl,
		a.wAgentType,
		a.wLevelType,
		a.wHoldStoreCashChip,
		a.wOperateAppsPwd,
		a.wFailCnt,
		a.wOperateAppsDeviceID,
		a.wTelSMS_OpIntroducer,
		a.wStoreNegativeAmt,
		a.wIVRPwd,
		a.wOccupation,
		a.wAssetsReport,
		a.wOverseasTimes,
		a.wOverseasArea,
		a.wOverseasFrequency,
		a.wOtherCageCredit,
		a.wOtherCage,
		a.wOtherCageType,
		a.wPost,
		ISNULL(caa.wAuShopping, 'N') AS wAuShopping,
		a.wTelSMS_Foreign,
		a.wCounty,
		a.wIOUContractNo,
		a.wCashIOUContractNo,
		a.wRelation,
		a.wRelativeName,
		a.wRelativeDepartment,
		a.wAgentCreateAmt,
		a.wOperateBidPwd,
		a.wPercentAgent,
		a.wPercentPlayer,
		a.wIsDirectCreditAcc,
		a.wNoIVR,
		a.wImportRid,
		a.wFormNumber,
		a.wViewGrp,
		a.wWeChat,
		a.wIDExpireDate,
		a.wExpTerminate,
		a.wExpAutoTransfer,
		a.wSMS_Remark,
		a.wWhatsapp,
		a.wLine,
		a.wExpireDatetime,
		a.wEliteMember,
		al.wCName AS wLangName
	FROM [dbo].[mAgent] a
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = a.wUpLvlAgentCodeIn
	left JOIN dbo.mAgentExt MDboss
		ON MDboss.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN [dbo].[mAgentLang] al
		ON a.wLang1 = al.wLangCode
	LEFT JOIN [dbo].[mCountry] country 
		ON a.wNationality = country.wCountryCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Pro 
		ON MDboss.wProvinceCode = cd_Pro.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_City 
		ON MDboss.wCityCode = cd_City.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Coun
		 ON MDboss.wCountyCode = cd_Coun.wCountryDtlCode
	LEFT JOIN [dbo].[mCountryDtl] cd_Street 
		ON MDboss.wStreetCode = cd_Street.wCountryDtlCode
	WHERE a.wType = 'AUTH'
		AND a.wStatus = 'A'
		AND a.wUpLvlAgentCodeIn = @pAgentCodeIn
		AND a.wAuthIdentity = 'MDBOSS'
		AND mae.wIsPatron = 'Y'
END
GO
