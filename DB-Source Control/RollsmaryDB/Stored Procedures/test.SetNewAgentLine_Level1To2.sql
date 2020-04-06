SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*

EXEC [qa].[SetNewAgentLine_Level1To2] '#', '#A'

*/

CREATE  PROCEDURE [test].[SetNewAgentLine_Level1To2] (
	@pLineGrp NVARCHAR(10)='#'	,
	@pLvl2AgentCode NVARCHAR(10)='#U'	
)
AS 
SET NOCOUNT ON;
SET XACT_ABORT ON  
	
BEGIN TRY
	DECLARE @sBeginTranCount		INT = @@trancount;
	DECLARE @sRowID BIGINT;
	DECLARE @sLvl2_RowID BIGINT;
	DECLARE @sAgentCodeIn VARCHAR(14);
	DECLARE @sLvl2_AgentCodeIn VARCHAR(14);
	DECLARE @sLineGrp NVARCHAR(10);
	DECLARE @sAgentCode NVARCHAR(10);
	DECLARE @sMainCompNo INT = 10;
	DECLARE @sCageCodeIn VARCHAR(14) = '1000000001';
	DECLARE @sRtnCode INT;
	DECLARE @sRtnMessage NVARCHAR(2000);
	DECLARE @sProcedureName NVARCHAR(2000) = OBJECT_NAME(@@PROCID);

	IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
	END

	IF EXISTS (SELECT * FROM dbo.mAgent m WHERE m.wLineGrp =@pLineGrp)
	BEGIN
	    SET @sRtnCode = 1
		SET @sRtnMessage = N'Line already existed'
		RAISERROR (@sRtnMessage, 11, 1)
	END

	SET  @sLineGrp = @pLineGrp;
	SET  @sAgentCode = @pLineGrp;

	

	EXEC spa.GetRowID  @sMainCompNo,   'mAgent',   @sRowID OUTPUT;
	SET @sAgentCodeIn = CAST(@sRowID AS VARCHAR(14));

	INSERT INTO [dbo].[mAgent]
		(
        RowID,  wCompNo,  wCageCodeIn,   wAgentCode,   wSubCode,  wAgentCodeIn,  wCName,    wEName,
        wNickName,   wSex,  wBirthDate,   wAddress,   wTel,
        wTelSMS,  wTelSMS_Roll,  wIDType,  wIDNo,   wNationality,   wProvince,
        wLang1, wLang2, wEmail,wRemark,  wGroupRemark, wWebPassword, wAgentLevel,
        wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,  wIntroducerRemark,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm,  wAuStore,  wAuIOU,
        wAuRoom,  wAuTicket, wAuExp, wAuStoreBook,  wAuOther,  wAuOtherRemark,  wRelateAgentCodeIn,  wAccountType,  wAccountType1,
        wCreateDate,  wTerminateDate, wLineGrp, wStatus,  wCurAgentCodeIn,  wCurAgentCode,  wType,   wUpdBy,
        wUpdDt,  wTelSMS_IOU,  wStoreLock,  wStoreNegative,  wSort1, wSort2, wSort3,  wShareJoinDate,  wIsShareGrp,
        wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom,
        wTelOther, wIntroducerStaff, wAuthIdentity,  wCity, wAuthBy,
        wInternalRemark, wGroupNo,  wAgentNo, wAgentCode_Src, wAgentCode_Old,wShareGrp,
        wAgentCode_Display,wInternalUse,  wAcctType, wAppliedBy,  wTitle, wTitleOther,  wLastName,
        wFirstName,  wPinyin,  wPhoneOthers,  wPhoneSameAsSms,  wSmsTested,  wWeibo,  wQQ,
        wFacebook, wOtherSocialMedia,  wPostalCode,  wStaffReferral,  wSpokenLang,   wSpokenOther,
        wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved,
        wCountry, wTempAppId,  wPassptExpiry,  wApprovedby,  wCrtby,  wCanBeElite, wIsInterestedInGoft,wIsBindingMobileSunApps, wIsNameCardProvided,   wOverseasVIPExp,
        wOverseasVIPExpDtl,  wAgentType,  wLevelType,   wHoldStoreCashChip,  wOperateAppsPwd,  wFailCnt,  wOperateAppsDeviceID,  wTelSMS_OpIntroducer,  wStoreNegativeAmt,
        wIVRPwd,  wOccupation, wAssetsReport,  wOverseasTimes,
        wOverseasArea, wOverseasFrequency, wOtherCageCredit,  wOtherCage,  wOtherCageType, wPost, wAuShopping,
        wTelSMS_Foreign,  wCounty, wIOUContractNo,   wCashIOUContractNo,   wRelation,
        wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd,  wPercentAgent,
        wPercentPlayer,  wIsDirectCreditAcc, wNoIVR, wImportRid,  wFormNumber, wViewGrp, wWeChat,  wIDExpireDate,
        wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp,
        wLine, wExpireDatetime,  wEliteMember,  wLvl2CreditContractNo,  wLineGrp_CompCName, wGroupID )
            
	SELECT TOP 1
                   RowID                  = @sRowID,
                   wCompNo                = @sMainCompNo,
                   wCageCodeIn            = @sCageCodeIn,
                   wAgentCode             = @sAgentCode,
                   wSubCode,
                   wAgentCodeIn           = @sAgentCodeIn,
                   wCName                 = @sAgentCode,
                   wEName                 = 'Unit Test Line '+@sLineGrp,
                   wNickName              = 'Unit Test Line '+@sLineGrp,
                   wSex,
                   wBirthDate,
                   wAddress,
                   wTel                   = '+85355555555',
                   wTelSMS                = '+85366666666',
                   wTelSMS_Roll           = '+85377777777',
                   wIDType,
                   wIDNo,
                   wNationality,
                   wProvince,
                   wLang1,
                   wLang2,
                   wEmail,
                   wRemark,
                   wGroupRemark,
                   wWebPassword='',
                   wAgentLevel,
                   wUpLvlAgentCodeIn,
                   wIntroducerCodeIn,
                   wIntroducerCodeIn2,
                   wIntroducerRemark,
                   wAllLevelAgentCodeIn   = '|' + @sAgentCodeIn + '|',
                   wMemberCardNo,
                   wAuComm,
                   wAuStore,
                   wAuIOU,
                   wAuRoom,
                   wAuTicket,
                   wAuExp,
                   wAuStoreBook,
                   wAuOther,
                   wAuOtherRemark,
                   wRelateAgentCodeIn,
                   wAccountType,
                   wAccountType1,
                   wCreateDate,
                   wTerminateDate,
                   wLineGrp               = @sLineGrp,
                   wStatus,
                   wCurAgentCodeIn,
                   wCurAgentCode,
                   wType,
                   wUpdBy,
                   wUpdDt,
                   wTelSMS_IOU            = '+85388888888',
                   wStoreLock,
                   wStoreNegative,
                   wSort1                 = @sLineGrp,
                   wSort2,
                   wSort3,
                   wShareJoinDate,
                   wIsShareGrp,
                   wShareLevel,
                   wStoreAmt,
                   wStoreNoInt,
                   wTelSMS_Exp            = '+85375986481',
                   wSmsSingleRoom,
                   wTelOther,
                   wIntroducerStaff,
                   wAuthIdentity,
                   wCity,
                   wAuthBy,
                   wInternalRemark,
                   wGroupNo,
                   wAgentNo               = @sLineGrp,
                   wAgentCode_Src         = @sLineGrp,
                   wAgentCode_Old         = @sLineGrp,
                   wShareGrp,
                   wAgentCode_Display     = @sLineGrp,
                   wInternalUse,
                   wAcctType,
                   wAppliedBy,
                   wTitle,
                   wTitleOther,
                   wLastName,
                   wFirstName,
                   wPinyin,
                   wPhoneOthers,
                   wPhoneSameAsSms,
                   wSmsTested,
                   wWeibo,
                   wQQ,
                   wFacebook,
                   wOtherSocialMedia,
                   wPostalCode,
                   wStaffReferral,
                   wSpokenLang,
                   wSpokenOther,
                   wWrittenLang,
                   wContactMethod,
                   wHasNameCard,
                   wDtCrt,
                   wDtApproved,
                   wCountry,
                   wTempAppId,
                   wPassptExpiry,
                   wApprovedby,
                   wCrtby,
                   wCanBeElite,
                   wIsInterestedInGoft,
                   wIsBindingMobileSunApps,
                   wIsNameCardProvided,
                   wOverseasVIPExp,
                   wOverseasVIPExpDtl,
                   wAgentType,
                   wLevelType,
                   wHoldStoreCashChip,
                   wOperateAppsPwd,
                   wFailCnt,
                   wOperateAppsDeviceID,
                   wTelSMS_OpIntroducer   = '+85315786546',
                   wStoreNegativeAmt,
                   wIVRPwd,
                   wOccupation,
                   wAssetsReport,
                   wOverseasTimes,
                   wOverseasArea,
                   wOverseasFrequency,
                   wOtherCageCredit,
                   wOtherCage,
                   wOtherCageType,
                   wPost,
                   wAuShopping,
                   wTelSMS_Foreign,
                   wCounty,
                   wIOUContractNo,
                   wCashIOUContractNo,
                   wRelation,
                   wRelativeName,
                   wRelativeDepartment,
                   wAgentCreateAmt,
                   wOperateBidPwd,
                   wPercentAgent,
                   wPercentPlayer,
                   wIsDirectCreditAcc,
                   wNoIVR,
                   wImportRid,
                   wFormNumber,
                   wViewGrp,
                   wWeChat,
                   wIDExpireDate,
                   wExpTerminate,
                   wExpAutoTransfer,
                   wSMS_Remark,
                   wWhatsapp,
                   wLine,
                   wExpireDatetime,
                   wEliteMember,
                   wLvl2CreditContractNo,
                   wLineGrp_CompCName,
                   wGroupID
            FROM
                   dbo.mAgent
            WHERE
                   wAgentLevel = 1
                   AND wLineGrp = 'V'
                   AND wAgentCode = 'V';

INSERT INTO [dbo].[mAgentExt]
    (
        wAgentCodeIn, wStopM, wStopMRecoverCount,  wStopSettleTran,  wCreditBlackList,
        wExpCreditAmt,   wStopExp, wExpAutoPay,   wMarketLevelType,  wAccAppFormData, wSmallAmount,
        wRollSMSUnderAgent, wDownloadSunCityApp,  wSubscribeSunCity,  wIntroSunChat,  wDoNotDistrubList,
        wFirstChoiceMessage,  wMembershipClubRemark,  wInternalUse,
        wPlaceOfIssue,  wBindingSunAppTel,  wUpdBy,  wUpdDt, wIsSupremacy, wStoreOutPeriodLimit,
        wStoreOutPeriodLimitAmt,  wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt,  wIsManualAgentType, wIsPatron,
        wIsMDCount,   wMDAdjust,  wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList,  wAgentTypeRemark,
        wExtGrpProfitRate,  wIsExtGrp, wLabelCashSecretPlay,
        wLabelCreditSecretPlay,  wLabelIsFreeMargin, wIsFamous, wSunAppTransferLimit,  wIsSpecApprovedCredit,  wProvinceCode,  wCityCode, wCountyCode,  wStreetCode,
        wIsCompRelate, wAgentCodeIn_CompRelate, wFollowByUsrID,  wIsSpecialCreateAcct,  wSpecialCreateDept,wSpecialCreateContent,  wIsSpecialCreateQualified,    wOtherLineGrpStoreNegative,
        wOtherLineGrpStoreNegativeAmt,   wPokerNickName,  wIsActivatePoker, wIsInsurePoker, wIsPokerMNotic)
   
   SELECT
                wAgentCodeIn                  = CAST(@sRowID AS VARCHAR(14)),
                wStopM                        = 'N',
                wStopMRecoverCount            = 0,
                wStopSettleTran               = 'N',
                wCreditBlackList              = 'N',
                wExpCreditAmt                 = 0.0000,
                wStopExp                      = 'N',
                wExpAutoPay                   = 'N',
                wMarketLevelType              = 'EMPTY',
                wAccAppFormData               = '',
                wSmallAmount                  = 'N',
                wRollSMSUnderAgent            = 'N',
                wDownloadSunCityApp           = 'N',
                wSubscribeSunCity             = 'N',
                wIntroSunChat                 = 'N',
                wDoNotDistrubList             = 'N',
                wFirstChoiceMessage           = 0,
                wMembershipClubRemark         = '',
                wInternalUse                  = 'N',
                wPlaceOfIssue                 = '',
                wBindingSunAppTel             = '',
                wUpdBy                        = 0,
                wUpdDt                        = '2015-07-01T00:27:20.7051833',
                wIsSupremacy                  = 'N',
                wStoreOutPeriodLimit          = 'N',
                wStoreOutPeriodLimitAmt       = 0.0000,
                wStoreOutOneTimeLimit         = 'N',
                wStoreOutOneTimeLimitAmt      = 0.0000,
                wIsManualAgentType            = '',
                wIsPatron                     = 'N',
                wIsMDCount                    = 'Y',
                wMDAdjust                     = 0,
                wIsNewsSubscripted            = 'N',
                wIsIntroSunChat               = 'N',
                wIsOnDontDisturbList          = 'N',
                wAgentTypeRemark              = '',
                wExtGrpProfitRate             = 0,
                wIsExtGrp                     = 'N',
                wLabelCashSecretPlay          = 'N',
                wLabelCreditSecretPlay        = 'N',
                wLabelIsFreeMargin            = 'N',
                wIsFamous                     = 'N',
                wSunAppTransferLimit          = 0,
                wIsSpecApprovedCredit         = 'N',
                wProvinceCode                 = '',
                wCityCode                     = '',
                wCountyCode                   = '',
                wStreetCode                   = '',
                wIsCompRelate                 = 'N',
                wAgentCodeIn_CompRelate       = '',
                wFollowByUsrID                = '',
                wIsSpecialCreateAcct          = 'N',
                wSpecialCreateDept            = '',
                wSpecialCreateContent         = '',
                wIsSpecialCreateQualified     = 'I',
                wOtherLineGrpStoreNegative    = 'N',
                wOtherLineGrpStoreNegativeAmt = 0,
                wPokerNickName                = '',
                wIsActivatePoker              = 'N',
                wIsInsurePoker                = 'N',
                wIsPokerMNotic                = 'N';


				
-- Agent Level
declare @sAgentLvl1_RowID bigint
EXEC spa.GetRowID  @sMainCompNo,  'mAgentLevel',  @sAgentLvl1_RowID OUTPUT;

insert into dbo.mAgentLevel
    (
        RowID,  wAgentCodeIn,  wAgentLevel,  wLvlAgentCodeIn,  wType, wEffectYearMth,  wExpireYearMth,  wIsShareGrp,  wShareLevel,  wGroupHasCapital )
  
  SELECT
                RowID             = @sAgentLvl1_RowID,
                wAgentCodeIn,
                wAgentLevel,
                wUpLvlAgentCodeIn =@sAgentCodeIn,
                wType,
                wEffectYearMth    = '201510',
                wExpireYearMth    = '',
                wIsShareGrp       = '',
                wShareLevel       = null,
                wGroupHasCapital  = 0
            from
                dbo.mAgent
            where
                wAgentCodeIn = @sAgentCodeIn
                and wAgentLevel = 1;


-- Checking
SELECT * FROM dbo.mAgent WHERE  wAgentCodeIn = @sAgentCodeIn;
SELECT * FROM dbo.mAgentExt WHERE wAgentCodeIn = @sAgentCodeIn;
SELECT * FROM dbo.mAgentLevel WHERE  wAgentCodeIn = @sAgentCodeIn;


-- Level 2
EXEC spa.GetRowID  @sMainCompNo,  'mAgent',   @sLvl2_RowID OUTPUT;
SET @sLvl2_AgentCodeIn = CAST (@sLvl2_RowID AS VARCHAR(14));


INSERT INTO [dbo].[mAgent]
    (
        RowID,  wCompNo,  wCageCodeIn,   wAgentCode,   wSubCode,  wAgentCodeIn,  wCName,    wEName,
        wNickName,   wSex,  wBirthDate,   wAddress,   wTel,
        wTelSMS,  wTelSMS_Roll,  wIDType,  wIDNo,   wNationality,   wProvince,
        wLang1, wLang2, wEmail,wRemark,  wGroupRemark, wWebPassword, wAgentLevel,
        wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,  wIntroducerRemark,wAllLevelAgentCodeIn, wMemberCardNo, wAuComm,  wAuStore,  wAuIOU,
        wAuRoom,  wAuTicket, wAuExp, wAuStoreBook,  wAuOther,  wAuOtherRemark,  wRelateAgentCodeIn,  wAccountType,  wAccountType1,
        wCreateDate,  wTerminateDate, wLineGrp, wStatus,  wCurAgentCodeIn,  wCurAgentCode,  wType,   wUpdBy,
        wUpdDt,  wTelSMS_IOU,  wStoreLock,  wStoreNegative,  wSort1, wSort2, wSort3,  wShareJoinDate,  wIsShareGrp,
        wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom,
        wTelOther, wIntroducerStaff, wAuthIdentity,  wCity, wAuthBy,
        wInternalRemark, wGroupNo,  wAgentNo, wAgentCode_Src, wAgentCode_Old,wShareGrp,
        wAgentCode_Display,wInternalUse,  wAcctType, wAppliedBy,  wTitle, wTitleOther,  wLastName,
        wFirstName,  wPinyin,  wPhoneOthers,  wPhoneSameAsSms,  wSmsTested,  wWeibo,  wQQ,
        wFacebook, wOtherSocialMedia,  wPostalCode,  wStaffReferral,  wSpokenLang,   wSpokenOther,
        wWrittenLang, wContactMethod, wHasNameCard, wDtCrt, wDtApproved,
        wCountry, wTempAppId,  wPassptExpiry,  wApprovedby,  wCrtby,  wCanBeElite, wIsInterestedInGoft,wIsBindingMobileSunApps, wIsNameCardProvided,   wOverseasVIPExp,
        wOverseasVIPExpDtl,  wAgentType,  wLevelType,   wHoldStoreCashChip,  wOperateAppsPwd,  wFailCnt,  wOperateAppsDeviceID,  wTelSMS_OpIntroducer,  wStoreNegativeAmt,
        wIVRPwd,  wOccupation, wAssetsReport,  wOverseasTimes,
        wOverseasArea, wOverseasFrequency, wOtherCageCredit,  wOtherCage,  wOtherCageType, wPost, wAuShopping,
        wTelSMS_Foreign,  wCounty, wIOUContractNo,   wCashIOUContractNo,   wRelation,
        wRelativeName, wRelativeDepartment, wAgentCreateAmt, wOperateBidPwd,  wPercentAgent,
        wPercentPlayer,  wIsDirectCreditAcc, wNoIVR, wImportRid,  wFormNumber, wViewGrp, wWeChat,  wIDExpireDate,
        wExpTerminate, wExpAutoTransfer, wSMS_Remark, wWhatsapp,
        wLine, wExpireDatetime,  wEliteMember,  wLvl2CreditContractNo,  wLineGrp_CompCName, wGroupID ) 

  SELECT TOP 1
                   RowID                  = @sLvl2_RowID,
                   wCompNo                = @sMainCompNo,
                   wCageCodeIn            = @sCageCodeIn,
                   wAgentCode             = @pLineGrp +N'01組', 
                   wSubCode,
                   wAgentCodeIn           = @sLvl2_AgentCodeIn,
                   wCName                 = @pLvl2AgentCode,
                   wEName                 = 'Unit Test Line ' +@pLvl2AgentCode,
                   wNickName              = 'Unit Test Line ' +@pLvl2AgentCode,
                   wSex,
                   wBirthDate,
                   wAddress,
                   wTel                   = '+85355555552',
                   wTelSMS                = '+85366666662',
                   wTelSMS_Roll           = '+85377777772',
                   wIDType,
                   wIDNo,
                   wNationality,
                   wProvince,
                   wLang1,
                   wLang2,
                   wEmail,
                   wRemark,
                   wGroupRemark,
                   wWebPassword='',
                   wAgentLevel =wAgentLevel +1,
                   wUpLvlAgentCodeIn =@sAgentCodeIn,
                   wIntroducerCodeIn,
                   wIntroducerCodeIn2,
                   wIntroducerRemark,
                   wAllLevelAgentCodeIn   = '|' + @sAgentCodeIn + '|' +@sLvl2_AgentCodeIn +'|',
                   wMemberCardNo,
                   wAuComm,
                   wAuStore,
                   wAuIOU,
                   wAuRoom,
                   wAuTicket,
                   wAuExp,
                   wAuStoreBook,
                   wAuOther,
                   wAuOtherRemark,
                   wRelateAgentCodeIn,
                   wAccountType,
                   wAccountType1,
                   wCreateDate,
                   wTerminateDate,
                   wLineGrp               = @sLineGrp,
                   wStatus,
                   wCurAgentCodeIn,
                   wCurAgentCode,
                   wType,
                   wUpdBy,
                   wUpdDt,
                   wTelSMS_IOU            = '+85388888882',
                   wStoreLock,
                   wStoreNegative,
                   wSort1                 = @sLineGrp,
                   wSort2,
                   wSort3,
                   wShareJoinDate,
                   wIsShareGrp ='Y',
                   wShareLevel =1,
                   wStoreAmt,
                   wStoreNoInt,
                   wTelSMS_Exp            = '+85375986482',
                   wSmsSingleRoom,
                   wTelOther,
                   wIntroducerStaff,
                   wAuthIdentity,
                   wCity,
                   wAuthBy,
                   wInternalRemark,
                   wGroupNo	  			  = @pLineGrp +'01',
                   wAgentNo               =	'',	--@pLvl2AgentCode,
                   wAgentCode_Src         = '01',	-- @pLvl2AgentCode,
                   wAgentCode_Old         = @pLvl2AgentCode,
                   wShareGrp		  	  = @pLvl2AgentCode, 
                   wAgentCode_Display     = '('+@pLvl2AgentCode+') '+ @pLineGrp + N'01組' ,
                   wInternalUse,
                   wAcctType,
                   wAppliedBy,
                   wTitle,
                   wTitleOther,
                   wLastName,
                   wFirstName,
                   wPinyin,
                   wPhoneOthers,
                   wPhoneSameAsSms,
                   wSmsTested,
                   wWeibo,
                   wQQ,
                   wFacebook,
                   wOtherSocialMedia,
                   wPostalCode,
                   wStaffReferral,
                   wSpokenLang,
                   wSpokenOther,
                   wWrittenLang,
                   wContactMethod,
                   wHasNameCard,
                   wDtCrt,
                   wDtApproved,
                   wCountry,
                   wTempAppId,
                   wPassptExpiry,
                   wApprovedby,
                   wCrtby,
                   wCanBeElite,
                   wIsInterestedInGoft,
                   wIsBindingMobileSunApps,
                   wIsNameCardProvided,
                   wOverseasVIPExp,
                   wOverseasVIPExpDtl,
                   wAgentType,
                   wLevelType,
                   wHoldStoreCashChip,
                   wOperateAppsPwd,
                   wFailCnt,
                   wOperateAppsDeviceID,
                   wTelSMS_OpIntroducer   = '+85315786544',
                   wStoreNegativeAmt,
                   wIVRPwd,
                   wOccupation,
                   wAssetsReport,
                   wOverseasTimes,
                   wOverseasArea,
                   wOverseasFrequency,
                   wOtherCageCredit,
                   wOtherCage,
                   wOtherCageType,
                   wPost,
                   wAuShopping,
                   wTelSMS_Foreign,
                   wCounty,
                   wIOUContractNo,
                   wCashIOUContractNo,
                   wRelation,
                   wRelativeName,
                   wRelativeDepartment,
                   wAgentCreateAmt,
                   wOperateBidPwd,
                   wPercentAgent,
                   wPercentPlayer,
                   wIsDirectCreditAcc,
                   wNoIVR,
                   wImportRid,
                   wFormNumber,
                   wViewGrp,
                   wWeChat,
                   wIDExpireDate,
                   wExpTerminate,
                   wExpAutoTransfer,
                   wSMS_Remark,
                   wWhatsapp,
                   wLine,
                   wExpireDatetime,
                   wEliteMember,
                   wLvl2CreditContractNo,
                   wLineGrp_CompCName,
                   wGroupID
            FROM
                   dbo.mAgent
            WHERE                   
                   wAgentCodeIn= @sAgentCodeIn ;
				 


INSERT INTO [dbo].[mAgentExt]
    (
        wAgentCodeIn, wStopM, wStopMRecoverCount,  wStopSettleTran,  wCreditBlackList,
        wExpCreditAmt,   wStopExp, wExpAutoPay,   wMarketLevelType,  wAccAppFormData, wSmallAmount,
        wRollSMSUnderAgent, wDownloadSunCityApp,  wSubscribeSunCity,  wIntroSunChat,  wDoNotDistrubList,
        wFirstChoiceMessage,  wMembershipClubRemark,  wInternalUse,
        wPlaceOfIssue,  wBindingSunAppTel,  wUpdBy,  wUpdDt, wIsSupremacy, wStoreOutPeriodLimit,
        wStoreOutPeriodLimitAmt,  wStoreOutOneTimeLimit, wStoreOutOneTimeLimitAmt,  wIsManualAgentType, wIsPatron,
        wIsMDCount,   wMDAdjust,  wIsNewsSubscripted, wIsIntroSunChat, wIsOnDontDisturbList,  wAgentTypeRemark,
        wExtGrpProfitRate,  wIsExtGrp, wLabelCashSecretPlay,
        wLabelCreditSecretPlay,  wLabelIsFreeMargin, wIsFamous, wSunAppTransferLimit,  wIsSpecApprovedCredit,  wProvinceCode,  wCityCode, wCountyCode,  wStreetCode,
        wIsCompRelate, wAgentCodeIn_CompRelate, wFollowByUsrID,  wIsSpecialCreateAcct,  wSpecialCreateDept,wSpecialCreateContent,  wIsSpecialCreateQualified,    wOtherLineGrpStoreNegative,
        wOtherLineGrpStoreNegativeAmt,   wPokerNickName,  wIsActivatePoker, wIsInsurePoker, wIsPokerMNotic)
   
   SELECT
                wAgentCodeIn                  = @sLvl2_AgentCodeIn,
                wStopM                        = 'N',
                wStopMRecoverCount            = 0,
                wStopSettleTran               = 'N',
                wCreditBlackList              = 'N',
                wExpCreditAmt                 = 0.0000,
                wStopExp                      = 'N',
                wExpAutoPay                   = 'N',
                wMarketLevelType              = 'EMPTY',
                wAccAppFormData               = '',
                wSmallAmount                  = 'N',
                wRollSMSUnderAgent            = 'N',
                wDownloadSunCityApp           = 'N',
                wSubscribeSunCity             = 'N',
                wIntroSunChat                 = 'N',
                wDoNotDistrubList             = 'N',
                wFirstChoiceMessage           = 0,
                wMembershipClubRemark         = '',
                wInternalUse                  = 'N',
                wPlaceOfIssue                 = '',
                wBindingSunAppTel             = '',
                wUpdBy                        = 0,
                wUpdDt                        = '2015-07-01T00:27:20.7051833',
                wIsSupremacy                  = 'N',
                wStoreOutPeriodLimit          = 'N',
                wStoreOutPeriodLimitAmt       = 0.0000,
                wStoreOutOneTimeLimit         = 'N',
                wStoreOutOneTimeLimitAmt      = 0.0000,
                wIsManualAgentType            = '',
                wIsPatron                     = 'N',
                wIsMDCount                    = 'Y',
                wMDAdjust                     = 0,
                wIsNewsSubscripted            = 'N',
                wIsIntroSunChat               = 'N',
                wIsOnDontDisturbList          = 'N',
                wAgentTypeRemark              = '',
                wExtGrpProfitRate             = 0,
                wIsExtGrp                     = 'N',
                wLabelCashSecretPlay          = 'N',
                wLabelCreditSecretPlay        = 'N',
                wLabelIsFreeMargin            = 'N',
                wIsFamous                     = 'N',
                wSunAppTransferLimit          = 0,
                wIsSpecApprovedCredit         = 'N',
                wProvinceCode                 = '',
                wCityCode                     = '',
                wCountyCode                   = '',
                wStreetCode                   = '',
                wIsCompRelate                 = 'N',
                wAgentCodeIn_CompRelate       = '',
                wFollowByUsrID                = '',
                wIsSpecialCreateAcct          = 'N',
                wSpecialCreateDept            = '',
                wSpecialCreateContent         = '',
                wIsSpecialCreateQualified     = 'I',
                wOtherLineGrpStoreNegative    = 'N',
                wOtherLineGrpStoreNegativeAmt = 0,
                wPokerNickName                = '',
                wIsActivatePoker              = 'N',
                wIsInsurePoker                = 'N',
                wIsPokerMNotic                = 'N';



-- Agent Level 2
declare @sAgentLvl2_RowID bigint
EXEC spa.GetRowID @sMainCompNo, 'mAgentLevel', @sAgentLvl2_RowID OUTPUT;

insert into dbo.mAgentLevel
    ( RowID, wAgentCodeIn,wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth,wIsShareGrp, wShareLevel, wGroupHasCapital)
   select
                RowID             = @sAgentLvl2_RowID,
                wAgentCodeIn,
                wAgentLevel =1,
                wUpLvlAgentCodeIn =@sAgentCodeIn,
                wType,
                wEffectYearMth    = '201510',
                wExpireYearMth    = '',
                wIsShareGrp       = '',
                wShareLevel       = null,
                wGroupHasCapital  = 0
            from
                dbo.mAgent
            where
                wAgentCodeIn =@sLvl2_AgentCodeIn
                and wAgentLevel = 2;


-- Agent Level
EXEC spa.GetRowID   @sMainCompNo, 'mAgentLevel',  @sAgentLvl2_RowID OUTPUT;

INSERT INTO dbo.mAgentLevel
    ( RowID, wAgentCodeIn,wAgentLevel, wLvlAgentCodeIn, wType, wEffectYearMth, wExpireYearMth,wIsShareGrp, wShareLevel, wGroupHasCapital)
            
 SELECT
                RowID             = @sAgentLvl2_RowID,
                wAgentCodeIn,
                wAgentLevel,
                wUpLvlAgentCodeIn =wAgentCodeIn,
                wType,
                wEffectYearMth    = '201510',
                wExpireYearMth    = '',
                wIsShareGrp       ,
                wShareLevel       ,
                wGroupHasCapital  = 0
            from
                dbo.mAgent
            where
                wAgentCodeIn =@sLvl2_AgentCodeIn
                and wAgentLevel = 2;

IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END

-- Checking
/*
		SELECT  * FROM  dbo.mAgent WHERE wAgentCodeIn = @sLvl2_AgentCodeIn;
		SELECT  * FROM  dbo.mAgentExt WHERE wAgentCodeIn = @sLvl2_AgentCodeIn;
		SELECT  * FROM  dbo.mAgentLevel WHERE wAgentCodeIn = @sLvl2_AgentCodeIn;
  */
	SELECT @sRtnCode=0, @sRtnMessage='Successful';

	SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 
  
    RETURN 0
        
END TRY

BEGIN CATCH	
	DECLARE
    @xstate             INT;
 
	SELECT	@xstate = XACT_STATE();
		
	
	--SELECT @xstate   ;
	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp		
	    ROLLBACK;
	END
	SELECT @sProcedureName AS wProcedureName , @sRtnCode AS wReturn , @sRtnMessage AS wMessage 

   RETURN -1
  
END CATCH
GO
