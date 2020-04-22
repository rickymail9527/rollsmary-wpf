SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgent_ForCaliApi]
(
	@pSunAgentCodeIn	AS varchar(14),
	@pAgentCode			AS nvarchar(20),
	@pImportRid			AS bigint,
	@pType				AS varchar(50),
	@pAgentCodeMap		AS varchar(max)
)
AS
BEGIN
	IF ISNULL(@pSunAgentCodeIn, '') <> ''
		SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo
			,wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark
			,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType
			,wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2
			,wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy
			,wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName
			,wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther
			,wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, wIsInterestedInGoft
			,wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, wFailCnt
			,wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit
			,wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment, wAgentCreateAmt
			,wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer
			,wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember, wOthersIDType
			FROM dbo.mAgent WHERE wAgentCodeIn = @pSunAgentCodeIn;
	ELSE
	BEGIN		
		IF EXISTS(SELECT RowID FROM dbo.mAgent WHERE wAgentCode = @pAgentCode AND wImportRid = @pImportRid)
			SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType
				,wIDNo,wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2
				,wIntroducerRemark,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn
				,wAccountType,wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative
				,wSort1, wSort2,wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity
				,wAuthBy,wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther
				,wLastName,wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang
				,wSpokenOther,wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, wIsInterestedInGoft
				,wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, wFailCnt
				,wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit
				,wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment
				,wAgentCreateAmt,wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate
				,wExpAutoTransfer,wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember, wOthersIDType
			FROM dbo.mAgent WHERE wAgentCode = @pAgentCode AND wImportRid = @pImportRid;
		ELSE
			SELECT TOP 1 RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType
				,wIDNo,wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2
				,wIntroducerRemark,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn
				,wAccountType,wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative
				,wSort1, wSort2,wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity
				,wAuthBy,wInternalRemark, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther
				,wLastName,wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang
				,wSpokenOther,wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, wIsInterestedInGoft
				,wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, wFailCnt
				,wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd, wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit
				,wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty, wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment
				,wAgentCreateAmt,wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate
				,wExpAutoTransfer,wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember, wOthersIDType
			FROM dbo.mAgent WHERE wAgentCode = @pAgentCode AND wType = @pType AND wImportRid IS NULL AND  @pAgentCodeMap NOT LIKE '%' + wAgentCodeIn +'%';
	END
END
GO
