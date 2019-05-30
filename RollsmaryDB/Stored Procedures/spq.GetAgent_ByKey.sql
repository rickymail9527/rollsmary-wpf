SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgent_ByKey]
(
	--@pRowID		  AS BIGINT,
	@pAgentCodeIn AS VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON	
    /****** Script for SelectTopNRows command from SSMS  ******/
	SELECT m.RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, m.wCName, m.wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality
			,wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark
			,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType
			,wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2
			,wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, wInternalRemark
			,wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin
			,wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, wContactMethod
			,wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided
			,wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd
			,wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit, wOtherCage, wOtherCageType, wPost, wAuShopping, wTelSMS_Foreign, wCounty
			,wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR
			,wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember, wOthersIDType
			,wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLvl2CreditContractNo, ISNULL(mc.wCName,'') AS wNationalityDesc, ISNULL(mcd.wCName,'')  + isnull(mcd.wCSuffix,'') AS wProvinceDesc
			--,m.wGroupID
	  FROM [dbo].[mAgent] m
	  LEFT JOIN mCountry mc ON mc.wCountryCode =  m.wNationality
	  LEFT JOIN mCountryDtl mcd ON m.wProvince = mcd.wCountryDtlCode
	  WHERE (wAgentCodeIn = ISNULL(@pAgentCodeIn,wAgentCodeIn) OR @pAgentCodeIn = '');
END
GO
