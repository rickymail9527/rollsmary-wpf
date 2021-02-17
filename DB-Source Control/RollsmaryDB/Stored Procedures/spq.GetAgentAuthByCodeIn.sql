SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetAgentAuthByCodeIn] (
	@pAgentCodeIn VARCHAR(14)
	,@pType VARCHAR(10) = ''
	)
AS
BEGIN
	SET NOCOUNT ON
	SET @pType = ISNULL(@pType, '');
	IF(@pType NOT IN ('CHIP', 'IOU')) SET @pType = '';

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
    SELECT RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, ma.wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality
			,wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark
			,wAllLevelAgentCodeIn, wMemberCardNo, ISNULL(caa.wAuComm, 'N') AS wAuComm,
			ISNULL(caa.wAuStore, 'N') AS wAuStore,
			ISNULL(caa.wAuIOU, 'N') AS wAuIOU,
			ISNULL(caa.wAuRoom, 'N') AS wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType
			,wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2
			,wSort3, wShareJoinDate, wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wAuthIdentity, wCity, wAuthBy, wInternalRemark
			,wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display, wInternalUse, wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName, wFirstName, wPinyin
			,wPhoneOthers, wPhoneSameAsSms, wSmsTested, wWeibo, wQQ, wFacebook, wOtherSocialMedia, wPostalCode, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang, wContactMethod
			,wHasNameCard, wDtCrt, wDtApproved, wCountry, wTempAppId, wPassptExpiry, wApprovedby, wCrtby, wCanBeElite, wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided
			,wOverseasVIPExp, wOverseasVIPExpDtl, wAgentType, wLevelType, wHoldStoreCashChip, wOperateAppsPwd, wFailCnt, wOperateAppsDeviceID, wTelSMS_OpIntroducer, wStoreNegativeAmt, wIVRPwd
			,wOccupation, wAssetsReport, wOverseasTimes, wOverseasArea, wOverseasFrequency, wOtherCageCredit, wOtherCage, wOtherCageType, wPost, ISNULL(caa.wAuShopping, 'N') AS wAuShopping, wTelSMS_Foreign, wCounty
			,wIOUContractNo, wCashIOUContractNo, wRelation, wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd, wPercentAgent, wPercentPlayer, wIsDirectCreditAcc, wNoIVR
			,wImportRid, wFormNumber, wViewGrp, wWeChat, wIDExpireDate, wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp, wLine, wExpireDatetime, wEliteMember
	FROM [dbo].[mAgent] ma
	LEFT JOIN cteAuthAccess caa
		ON caa.wAgentCodeIn = ma.wAgentCodeIn
	Where wType = 'AUTH' 
	AND wStatus = 'A' 
	AND wUpLvlAgentCodeIn = @pAgentCodeIn 
	AND ((@pType = 'CHIP' AND (ISNULL(caa.wAuStore, 'N') = 'Y' OR wAuStoreBook = 'Y')) OR (@pType = 'IOU' AND ISNULL(caa.wAuIOU, 'N') = 'Y') OR @pType = '');

END


GO
