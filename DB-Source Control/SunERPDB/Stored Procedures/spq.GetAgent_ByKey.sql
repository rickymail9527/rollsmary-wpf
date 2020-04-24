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

    ;
    WITH cteAuthAccess AS
    (
        SELECT maaa.wAgentCodeIn,
               ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_COMM') THEN maaa.wValue END), 'N') AS AuComm,
               ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_IOU') THEN maaa.wValue END), 'N') AS AuIOU,
               ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_ROOM') THEN maaa.wValue END), 'N') AS AuRoom,
               ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_STORE') THEN maaa.wValue END), 'N') AS AuStore,
               ISNULL(MAX(CASE WHEN (mlu.wCode = 'AU_SHOPPING') THEN maaa.wValue END), 'N') AS AuShopping
        FROM RollsMary.dbo.mLookUp AS mlu
        LEFT JOIN RollsMary.dbo.mAgentAuthAccess AS maaa
            ON maaa.wAuTypeCode = mlu.wCode
        WHERE mlu.wType = 'AG_AUTH_ACCESS'
              AND mlu.wCode IN ( 'AU_COMM', 'AU_IOU', 'AU_ROOM', 'AU_STORE', 'AU_SHOPPING' )
              AND
              (
                  maaa.wAgentCodeIn = ISNULL(@pAgentCodeIn, maaa.wAgentCodeIn)
                  OR @pAgentCodeIn = ''
              )
        GROUP BY maaa.wAgentCodeIn
    )
    SELECT m.RowID AS RowID,
           m.wCompNo AS CompNo,
           m.wCageCodeIn AS CageCodeIn,
           m.wAgentCode AS AgentCode,
           m.wSubCode AS SubCode,
           m.wAgentCodeIn AS AgentCodeIn,
           m.wCName AS CName,
           m.wEName AS EName,
           m.wNickName AS NickName,
           m.wSex AS Sex,
           m.wBirthDate AS BirthDate,
           m.wAddress AS Address,
           m.wTel AS Tel,
           m.wTelSMS AS TelSMS,
           m.wTelSMS_Roll AS TelSMS_Roll,
           m.wIDType AS IDType,
           m.wIDNo AS IDNo,
           m.wNationality AS Nationality,
           m.wProvince AS Province,
           m.wLang1 AS Lang1,
           m.wLang2 AS Lang2,
           m.wEmail AS Email,
           m.wRemark AS Remark,
           m.wGroupRemark AS GroupRemark,
           m.wWebPassword AS WebPassword,
           m.wAgentLevel AS AgentLevel,
           m.wUpLvlAgentCodeIn AS UpLvlAgentCodeIn,
           m.wIntroducerCodeIn AS IntroducerCodeIn,
           m.wIntroducerCodeIn2 AS IntroducerCodeIn2,
           m.wIntroducerRemark AS IntroducerRemark,
           m.wAllLevelAgentCodeIn AS AllLevelAgentCodeIn,
           m.wMemberCardNo AS MemberCardNo,
           ISNULL(caa.AuComm, 'N') AS AuComm,
           ISNULL(caa.AuStore, 'N') AS AuStore,
           ISNULL(caa.AuIOU, 'N') AS AuIOU,
           ISNULL(caa.AuRoom, 'N') AS AuRoom,
           m.wAuTicket AS AuTicket,
           m.wAuExp AS AuExp,
           m.wAuStoreBook AS AuStoreBook,
           m.wAuOther AS AuOther,
           m.wAuOtherRemark AS AuOtherRemark,
           m.wRelateAgentCodeIn AS RelateAgentCodeIn,
           m.wAccountType AS AccountType,
           m.wAccountType1 AS AccountType1,
           m.wCreateDate AS CreateDate,
           m.wTerminateDate AS TerminateDate,
           m.wLineGrp AS LineGrp,
           m.wStatus AS Status,
           m.wCurAgentCodeIn AS CurAgentCodeIn,
           m.wCurAgentCode AS CurAgentCode,
           m.wType AS Type,
           m.wUpdBy AS UpdBy,
           m.wUpdDt AS UpdDt,
           m.wTelSMS_IOU AS TelSMS_IOU,
           m.wStoreLock AS StoreLock,
           m.wStoreNegative AS StoreNegative,
           m.wSort1 AS Sort1,
           m.wSort2 AS Sort2,
           m.wSort3 AS Sort3,
           m.wShareJoinDate AS ShareJoinDate,
           m.wIsShareGrp AS IsShareGrp,
           m.wShareLevel AS ShareLevel,
           m.wStoreAmt AS StoreAmt,
           m.wStoreNoInt AS StoreNoInt,
           m.wTelSMS_Exp AS TelSMS_Exp,
           m.wSmsSingleRoom AS SmsSingleRoom,
           m.wTelOther AS TelOther,
           m.wIntroducerStaff AS IntroducerStaff,
           m.wAuthIdentity AS AuthIdentity,
           m.wCity AS City,
           m.wAuthBy AS AuthBy,
           m.wInternalRemark AS InternalRemark,
           m.wGroupNo AS GroupNo,
           m.wAgentNo AS AgentNo,
           m.wAgentCode_Src AS AgentCode_Src,
           m.wAgentCode_Old AS AgentCode_Old,
           m.wShareGrp AS ShareGrp,
           m.wAgentCode_Display AS AgentCode_Display,
           m.wInternalUse AS InternalUse,
           m.wAcctType AS AcctType,
           m.wAppliedBy AS AppliedBy,
           m.wTitle AS Title,
           m.wTitleOther AS TitleOther,
           m.wLastName AS LastName,
           m.wFirstName AS FirstName,
           m.wPinyin AS Pinyin,
           m.wPhoneOthers AS PhoneOthers,
           m.wPhoneSameAsSms AS PhoneSameAsSms,
           m.wSmsTested AS SmsTested,
           m.wWeibo AS Weibo,
           m.wQQ AS QQ,
           m.wFacebook AS Facebook,
           m.wOtherSocialMedia AS OtherSocialMedia,
           m.wPostalCode AS PostalCode,
           m.wStaffReferral AS StaffReferral,
           m.wSpokenLang AS SpokenLang,
           m.wSpokenOther AS SpokenOther,
           m.wWrittenLang AS WrittenLang,
           m.wContactMethod AS ContactMethod,
           m.wHasNameCard AS HasNameCard,
           m.wDtCrt AS DtCrt,
           m.wDtApproved AS DtApproved,
           m.wCountry AS Country,
           m.wTempAppId AS TempAppId,
           m.wPassptExpiry AS PassptExpiry,
           m.wApprovedby AS Approvedby,
           m.wCrtby AS Crtby,
           m.wCanBeElite AS CanBeElite,
           m.wIsInterestedInGoft AS IsInterestedInGoft,
           m.wIsBindingMobileSunApps AS IsBindingMobileSunApps,
           m.wIsNameCardProvided AS IsNameCardProvided,
           m.wOverseasVIPExp AS OverseasVIPExp,
           m.wOverseasVIPExpDtl AS OverseasVIPExpDtl,
           m.wAgentType AS AgentType,
           m.wLevelType AS LevelType,
           m.wHoldStoreCashChip AS HoldStoreCashChip,
           m.wOperateAppsPwd AS OperateAppsPwd,
           m.wFailCnt AS FailCnt,
           m.wOperateAppsDeviceID AS OperateAppsDeviceID,
           m.wTelSMS_OpIntroducer AS TelSMS_OpIntroducer,
           m.wStoreNegativeAmt AS StoreNegativeAmt,
           m.wIVRPwd AS IVRPwd,
           m.wOccupation AS Occupation,
           m.wAssetsReport AS AssetsReport,
           m.wOverseasTimes AS OverseasTimes,
           m.wOverseasArea AS OverseasArea,
           m.wOverseasFrequency AS OverseasFrequency,
           m.wOtherCageCredit AS OtherCageCredit,
           m.wOtherCage AS OtherCage,
           m.wOtherCageType AS OtherCageType,
           m.wPost AS Post,
           ISNULL(caa.AuShopping, 'N') AS AuShopping,
           m.wTelSMS_Foreign AS TelSMS_Foreign,
           m.wCounty AS County,
           m.wIOUContractNo AS IOUContractNo,
           m.wCashIOUContractNo AS CashIOUContractNo,
           m.wRelation AS Relation,
           m.wRelativeName AS RelativeName,
           m.wRelativeDepartment AS RelativeDepartment,
           m.wAgentCreateAmt AS AgentCreateAmt,
           m.wOperateBidPwd AS OperateBidPwd,
           m.wPercentAgent AS PercentAgent,
           m.wPercentPlayer AS PercentPlayer,
           m.wIsDirectCreditAcc AS IsDirectCreditAcc,
           m.wNoIVR AS NoIVR,
           m.wImportRid AS ImportRid,
           m.wFormNumber AS FormNumber,
           m.wViewGrp AS ViewGrp,
           m.wWeChat AS WeChat,
           m.wIDExpireDate AS IDExpireDate,
           m.wExpTerminate AS ExpTerminate,
           m.wExpAutoTransfer AS ExpAutoTransfer,
           m.wSMS_Remark AS SMS_Remark,
           m.wWhatsapp AS Whatsapp,
           m.wLine AS Line,
           m.wExpireDatetime AS ExpireDatetime,
           m.wEliteMember AS EliteMember,
           m.wOthersIDType AS OthersIDType,
           m.wTelebetCurrCode AS TelebetCurrCode,
           m.wIsSysTelbPw AS IsSysTelbPw,
           m.wTelbCashType AS TelbCashType,
           m.wLvl2CreditContractNo AS Lvl2CreditContractNo,
           ISNULL(mc.wCName, '') AS NationalityDesc,
           ISNULL(mcd.wCName, '') + ISNULL(mcd.wCSuffix, '') AS ProvinceDesc,
           m.wGroupID AS GroupID
    FROM RollsMary.dbo.mAgent AS m
    LEFT JOIN cteAuthAccess AS caa
        ON caa.wAgentCodeIn = m.wAgentCodeIn
    LEFT JOIN RollsMary.dbo.mCountry AS mc
        ON mc.wCountryCode = m.wNationality
    LEFT JOIN RollsMary.dbo.mCountryDtl AS mcd
        ON m.wProvince = mcd.wCountryDtlCode
    WHERE (
              m.wAgentCodeIn = ISNULL(@pAgentCodeIn, m.wAgentCodeIn)
              OR @pAgentCodeIn = ''
          );
END;
GO
