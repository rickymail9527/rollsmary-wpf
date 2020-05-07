SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetAgent_WebApi] (
	@pAgentCodeIn VARCHAR(14),
	@pFilterStr NVARCHAR(100),
	@pStatus CHAR(1),
	@pPageNumber INT = 1,
	@pPageSize INT = 20

	/*
		exec [spq].[GetAgent_WebApi] '', N'張深', 'A', 1, 10
	*/
	)
AS
BEGIN
	SET NOCOUNT ON
	SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;

	DECLARE @sCnt INT = 0;

	SELECT @sCnt = COUNT(1)
	FROM dbo.mAgent ma
	LEFT JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	WHERE (
			ma.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			ma.wAgentCode_Old = @pFilterStr
			)
		AND ma.wStatus = @pStatus
		AND ma.wType = 'AGENT'


	SELECT ma.RowID,
		@sCnt AS wTotRec,
		ma.wCompNo,
		ma.wCageCodeIn,
		ma.wAgentCode,
		ma.wSubCode,
		ma.wAgentCodeIn,
		ma.wCName,
		ma.wEName,
		ma.wNickName,
		ma.wSex,
		ma.wBirthDate,
		ma.wAddress,
		ma.wTel,
		ma.wTelSMS,
		ma.wTelSMS_Roll,
		ma.wIDType,
		ma.wIDNo,
		ma.wNationality,
		ma.wProvince,
		ma.wLang1,
		ma.wLang2,
		ma.wEmail,
		ma.wRemark,
		ma.wGroupRemark,
		ma.wWebPassword,
		ma.wAgentLevel,
		ma.wUpLvlAgentCodeIn,
		ma.wIntroducerCodeIn,
		ma.wIntroducerCodeIn2,
		ma.wIntroducerRemark,
		ma.wAllLevelAgentCodeIn,
		ma.wMemberCardNo,
		ma.wAuComm,
		ma.wAuStore,
		ma.wAuIOU,
		ma.wAuRoom,
		ma.wAuTicket,
		ma.wAuExp,
		ma.wAuStoreBook,
		ma.wAuOther,
		ma.wAuOtherRemark,
		ma.wRelateAgentCodeIn,
		ma.wAccountType,
		ma.wAccountType1,
		ma.wCreateDate,
		ma.wTerminateDate,
		ma.wLineGrp,
		ma.wStatus,
		ma.wCurAgentCodeIn,
		ma.wCurAgentCode,
		ma.wType,
		ma.wUpdBy,
		ma.wUpdDt,
		ma.wTelSMS_IOU,
		ma.wStoreLock,
		ma.wStoreNegative,
		ma.wSort1,
		ma.wSort2,
		ma.wSort3,
		ma.wShareJoinDate,
		ma.wIsShareGrp,
		ma.wShareLevel,
		ma.wStoreAmt,
		ma.wStoreNoInt,
		ma.wTelSMS_Exp,
		ma.wSmsSingleRoom,
		ma.wTelOther,
		ma.wIntroducerStaff,
		ma.wAuthIdentity,
		ma.wCity,
		ma.wAuthBy,
		ma.wInternalRemark,
		ma.wGroupNo,
		ma.wAgentNo,
		ma.wAgentCode_Src,
		ma.wAgentCode_Old,
		ma.wShareGrp,
		ma.wAgentCode_Display,
		ma.wInternalUse,
		ma.wAcctType,
		ma.wAppliedBy,
		ma.wTitle,
		ma.wTitleOther,
		ma.wLastName,
		ma.wFirstName,
		ma.wPinyin,
		ma.wPhoneOthers,
		ma.wPhoneSameAsSms,
		ma.wSmsTested,
		ma.wWeibo,
		ma.wQQ,
		ma.wFacebook,
		ma.wOtherSocialMedia,
		ma.wPostalCode,
		ma.wStaffReferral,
		ma.wSpokenLang,
		ma.wSpokenOther,
		ma.wWrittenLang,
		ma.wContactMethod,
		ma.wHasNameCard,
		ma.wDtCrt,
		ma.wDtApproved,
		ma.wCountry,
		ma.wTempAppId,
		ma.wPassptExpiry,
		ma.wApprovedby,
		ma.wCrtby,
		ma.wCanBeElite,
		ma.wIsInterestedInGoft,
		ma.wIsBindingMobileSunApps,
		ma.wIsNameCardProvided,
		ma.wOverseasVIPExp,
		ma.wOverseasVIPExpDtl,
		ma.wAgentType,
		ma.wLevelType,
		ma.wHoldStoreCashChip,
		ma.wOperateAppsPwd,
		ma.wFailCnt,
		ma.wOperateAppsDeviceID,
		ma.wTelSMS_OpIntroducer,
		ma.wStoreNegativeAmt,
		ma.wIVRPwd,
		ma.wOccupation,
		ma.wAssetsReport,
		ma.wOverseasTimes,
		ma.wOverseasArea,
		ma.wOverseasFrequency,
		ma.wOtherCageCredit,
		ma.wOtherCage,
		ma.wOtherCageType,
		ma.wPost,
		ma.wAuShopping,
		ma.wTelSMS_Foreign,
		ma.wCounty,
		ma.wIOUContractNo,
		ma.wCashIOUContractNo,
		ma.wRelation,
		ma.wRelativeName,
		ma.wRelativeDepartment,
		ma.wAgentCreateAmt,
		ma.wOperateBidPwd,
		ma.wPercentAgent,
		ma.wPercentPlayer,
		ma.wIsDirectCreditAcc,
		ma.wNoIVR,
		ma.wImportRid,
		ma.wFormNumber,
		ma.wViewGrp,
		ma.wWeChat,
		ma.wIDExpireDate,
		ma.wExpTerminate,
		ma.wExpAutoTransfer,
		ma.wSMS_Remark,
		ma.wWhatsapp,
		ma.wLine,
		ma.wExpireDatetime,
		ma.wEliteMember,
		ma.wOthersIDType,
		ma.wTelebetCurrCode,
		ma.wIsSysTelbPw,
		ma.wTelbCashType,
		mae.wOutsideCreditRemark,
		mae.wIntroducerCredit,
		mae.wUpdBy,
		mae.wUpdDt,
		mae.wStopM,
		mae.wStopSettleTran,
		mae.wCreditBlackList,
		mae.wLastSettleDt,
		mae.wLastOverdueSettleDt,
		mae.wExpCreditAmt,
		mae.wStopExp,
		mae.wExpAutoPay,
		CASE WHEN ISNULL(mi.wValue,'N') = 'Y' then 'STAR' else 'EMPTY' end as wMarketLevelType,
		mae.wAccAppFormData,
		mae.wAccAppFormSignRID,
		mae.wSmallAmount,
		mae.wRollSMSUnderAgent,
		mae.wInternalUse
	FROM dbo.mAgent ma
	LEFT JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = ma.wAgentCodeIn
	LEFT JOIN mAgentIdentity mi ON ma.wAgentCodeIn = mi.wAgentCodeIn AND mi.wType = 'STAR'
	WHERE (
			ma.wAgentCodeIn = @pAgentCodeIn
			OR @pAgentCodeIn = ''
			)
		AND (
			ma.wAgentCode_Old = @pFilterStr
			)
		AND ma.wStatus = @pStatus
		AND ma.wType = 'AGENT'
	ORDER BY ma.RowID OFFSET (@pPageNumber - 1 ) * @pPageSize ROWS
	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);
END
GO
