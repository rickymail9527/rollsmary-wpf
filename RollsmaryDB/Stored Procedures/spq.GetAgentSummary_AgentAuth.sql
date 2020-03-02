SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--exec [spq].[GetAgentSummary_AgentAuth] '1000010180','' 
--exec [spq].[GetAgentSummary_AgentAuth] '2500029584','' 
CREATE PROCEDURE [spq].[GetAgentSummary_AgentAuth] ( 
	@pAgentCodeIn VARCHAR(14), 
	@pType VARCHAR(10) = '' 
	) 
AS 
BEGIN 
	SET NOCOUNT ON 
	SET @pType = ISNULL(@pType, '');

	IF (@pType NOT IN ('CHIP', 'IOU'))
		SET @pType = '';

	;WITH cteAP AS (
		SELECT DISTINCT ma.wAgentCodeIn FROM dbo.mAgent ma
		INNER JOIN [dbo].[mAgentPreference] ap
		ON ma.RowID = ap.wRefRid AND ap.wStatus = 'A'
		WHERE ma.wUpLvlAgentCodeIn = @pAgentCodeIn AND ap.wRefTable = 'mAgent'
	), cteMa AS (
	SELECT a.RowID,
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
		a.wProvince,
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
		a.wAuComm,
		a.wAuStore,
		a.wAuIOU,
		a.wAuRoom,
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
		a.wAuShopping,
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
		al.wCName AS wLangName,
		Case When ap.wAgentCodeIn is not null then 'Y' Else 'N' END As wHasPreference
	FROM [dbo].[mAgent] a
	LEFT JOIN [dbo].[mAgentLang] al
	ON a.wLang1 = al.wLangCode
	LEFT JOIN cteAP ap
	ON a.wAgentCodeIn = ap.wAgentCodeIn
	WHERE wType = 'AUTH'
		AND a.wStatus = 'A'
		AND wUpLvlAgentCodeIn = @pAgentCodeIn
		AND (
			(
				@pType = 'CHIP'
				AND (
					wAuStore = 'Y'
					OR wAuStoreBook = 'Y'
					)
				)
			OR (
				@pType = 'IOU'
				AND wAuIOU = 'Y'
				)
			OR @pType = ''
			)
	), cteAuth AS (
		SELECT mac2.wAgentCodeIn,wRoomAuTypeCode = 
		   (
			SELECT mac.wAuTypeCode +','  
			FROM  [dbo].[mAgentAuthAccess] mac
			LEFT JOIN dbo.mLookUp AS mlu ON mac.wAuTypeCode = mlu.wCode AND mlu.wType = 'AG_AUTH_ACCESS' --排序顯示用   
			WHERE mac.wAgentCodeIn = mac2.wAgentCodeIn AND mac.wValue = 'Y' 
			      AND mac.wAuTypeCode IN ('AU_COMM','AU_STORE','AU_IOU')
			ORDER BY mlu.wSeqNo
			FOR XML PATH('')
		   ),wExpAuTypeCode =  
		     (
			   SELECT mac.wAuTypeCode +','  
			   FROM  [dbo].[mAgentAuthAccess] mac
			   LEFT JOIN dbo.mLookUp AS mlu ON mac.wAuTypeCode = mlu.wCode AND mlu.wType = 'AG_AUTH_ACCESS' --排序顯示用
			   WHERE mac.wAgentCodeIn = mac2.wAgentCodeIn AND mac.wValue = 'Y' 
					  AND mac.wAuTypeCode NOT IN ('AU_COMM','AU_STORE','AU_IOU')
			   ORDER BY mlu.wSeqNo
			   FOR XML PATH('')
			 )
		FROM  [dbo].[mAgentAuthAccess] mac2   
		LEFT JOIN  [dbo].[mAgent] ma2  ON ma2.wAgentCodeIn = mac2.wAgentCodeIn
		WHERE ma2.wType = 'AUTH' AND ma2.wStatus = 'A' AND mac2.wValue = 'Y' 
		 AND ma2.wUpLvlAgentCodeIn = @pAgentCodeIn 
		 AND ((@pType = 'CHIP' AND (ma2.wAuStore = 'Y' OR ma2.wAuStoreBook = 'Y')) 
			   OR (@pType = 'IOU' AND ma2.wAuIOU = 'Y') OR @pType = '')
		GROUP BY mac2.wAgentCodeIn
	)
	SELECT cteMa.*,mae.wAuRemark,mae.wAuRemarkValue
	,IIF(cteAuth.wRoomAuTypeCode IS NULL,'',SUBSTRING(cteAuth.wRoomAuTypeCode,1,LEN(cteAuth.wRoomAuTypeCode)-1)) AS wRoomAuTypeCode
	,IIF(cteAuth.wExpAuTypeCode IS NULL,'',SUBSTRING(cteAuth.wExpAuTypeCode,1,LEN(cteAuth.wExpAuTypeCode)-1)) AS wExpAuTypeCode
	FROM cteMa	
	LEFT JOIN  cteAuth on cteMa.wAgentCodeIn = cteAuth.wAgentCodeIn
	LEFT JOIN  [dbo].[mAgentExt] mae on cteMa.wAgentCodeIn = mae.wAgentCodeIn;
END 
GO
