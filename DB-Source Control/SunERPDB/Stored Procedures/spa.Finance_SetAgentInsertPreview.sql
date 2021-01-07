SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
--REGION Data Manipulation
/* relate method if add field
	spa.mAgentInsert, spa.mAgentUpdate
	dbo.vwAgent, dbo.spqGetAgentByAgentCode, dbo.spqNewAgentCodeList	
	util.spzCreateAgentSeq
*/
/*
	Remark #1 - 2017-07-20 - 現時開新Agent時唔會Gen佣金設定, 等到Agent做轉碼時才Gen (新SP: [spa].[SetSettleItemSetGenerate])
	
*/
CREATE PROCEDURE [spa].[Finance_SetAgentInsertPreview]
	/* 戶口>戶口列表 
	   2019-07-12 同步推廣信息設定到app個人化設定
	   2019-07-15 fix bug, 同步推廣信息設定到app個人化設定
	   2019-09-12 16:00:14 OP#33553 FEATURE 鉅星V線戶口特別處理
	   
	EXEC [spa].[Finance_SetAgentInsertPreview] 0, '',  N'<DataSet>
	<Record RowID="0" wCompNo="97" wCageCodeIn="9700000001" wAgentCode="062組 881" wAgentCodeIn="" wCName="HongAlex_20181224" wNickName="呂大二" wSex="M" wIDType="" wIDNo="" wLang1="CN" wLang2="EN" wAgentLevel="4" wUpLvlAgentCodeIn="10000000015883" wRelateAgentCodeIn="" wAccountType="1" wCreateDate="2020-11-06 00:00:00.000000" wLineGrp="A" wStatus="A" wType="AUTH" wUpdBy="10000000" wStoreLock="N" wStoreNegative="N" wIsShareGrp="N" wShareLevel="1" wStoreNoInt="N" wAuthIdentity="APPSAUTH" wGroupNo="062" wAgentNo="881" wAgentCode_Src="062881" wAgentCode_Old="AB881" wShareGrp="AB" wAgentCode_Display="(AB) 062組 881" wSpokenLang="" wSpokenOther="" wWrittenLang="" wContactMethod="" wCanBeElite=" " wIsInterestedInGoft=" " wIsBindingMobileSunApps=" " wIsNameCardProvided=" " wOverseasVIPExp=" " wOverseasVIPExpDtl="" wAgentType="AUTH" wLevelType="" wHoldStoreCashChip="0" wStoreNegativeAmt="0" wIOUContractNo="" wCashIOUContractNo="" wIsDirectCreditAcc="N" wNoIVR="N" wEliteMember="" wTelebetCurrCode="CNY" wTelbCashType="CREDIT" />
	</DataSet>'

	*/
    @pRtnCode		INT OUTPUT,
	@pErrMessage	NVARCHAR(2000) OUTPUT,
	@pMAgent		XML
AS 
SET NOCOUNT ON 

	
BEGIN TRY
    DECLARE @vProc VARCHAR(50) = 'spa.SetAgentInsert'
	DECLARE @sSync_IMMEDIATE VARCHAR(1) = 'N' --APP 新增授權人需要即時SEND OUT
    DECLARE @vKey BIGINT, @vCheck INT
    DECLARE @vAllowCreate INT, @vAllowRead INT, @vAllowUpdate INT, @vAllowDelete INT, @wRecordState VARCHAR(10)
    DECLARE @vToken VARCHAR(50), @vServerId VARCHAR(50), @vSessionUserId INT, @vSessionTime DATETIME, @vSessionCulture VARCHAR(10)
    DECLARE @key INT, @vCount INT
    DECLARE @keyList TABLE (
					  wKeyCol BIGINT)
    DECLARE @RowID BIGINT, @wCompNo INT, @wCageCodeIn varchar(14), @wAgentCode NVARCHAR(20), @wSubCode NVARCHAR(2), @wAgentCodeIn varchar(14),
    @wCName NVARCHAR(50), @wEName NVARCHAR(40), @wNickName NVARCHAR(40), @wSex VARCHAR(1), @wBirthDate DATETIME, @wAddress NVARCHAR(200),
    @wTel NVARCHAR(150), @wTelSMS NVARCHAR(200), @wTelSMS_Roll NVARCHAR(200), @wIDType VARCHAR(50), @wOthersIDType NVARCHAR(50), @wIDNo VARCHAR(50), @wIDExpireDate DATE, @wNationality VARCHAR(50),
    @wProvince VARCHAR(30), @wLang1 VARCHAR(50), @wLang2 VARCHAR(50), @wEmail NVARCHAR(50), @wRemark NVARCHAR(500), @wGroupRemark NVARCHAR(2000),
    @wWebPassword VARCHAR(64), @wAgentLevel int, @wUpLvlAgentCodeIn varchar(14), @wIntroducerCodeIn VARCHAR(14), @wIntroducerCodeIn2 VARCHAR(14),
    @wIntroducerRemark NVARCHAR(200), @wAllLevelAgentCodeIn NVARCHAR(200), @wMemberCardNo NVARCHAR(20), @wAuComm VARCHAR(1), @wAuStore VARCHAR(1),
    @wAuIOU VARCHAR(1), @wAuRoom VARCHAR(1), @wAuTicket VARCHAR(1), @wAuExp VARCHAR(1), @wAuStoreBook VARCHAR(1), @wAuShopping VARCHAR(1), @wAuOther VARCHAR(1),
    @wAuOtherRemark NVARCHAR(100), @wRelateAgentCodeIn varchar(14), @wAccountType NVARCHAR(15), @wAccountType1 NVARCHAR(15), @wCreateDate DATETIME, @wTerminateDate DATETIME,
    @wLineGrp nvarchar(10), @wStatus VARCHAR(1), @wCurAgentCodeIn varchar(14), @wCurAgentCode NVARCHAR(20), @wType VARCHAR(50), @wUpdBy BIGINT, @wUpdDt DATETIME,
    @wTelSMS_IOU NVARCHAR(200), @wStoreLock VARCHAR(1), @wStoreNegative VARCHAR(1), @wStoreNegativeAmt NUMERIC(18, 4), @wSort1 NVARCHAR(20), @wSort2 NVARCHAR(20), @wSort3 NVARCHAR(20),
    @wShareJoinDate DATETIME, @wIsShareGrp VARCHAR(1), @wShareLevel INT, @wStoreAmt NUMERIC(18, 6), @wStoreNoInt VARCHAR(1),
    @wTelSMS_Exp NVARCHAR(200), @wSmsSingleRoom VARCHAR(1), @wTelOther NVARCHAR(200), @wIntroducerStaff NVARCHAR(50),
    @wCity NVARCHAR(20), @wAuthBy BIGINT, @wAuthIdentity VARCHAR(10)

    DECLARE @wGroupNo NVARCHAR(15), @wAgentNo NVARCHAR(20), @wAgentCode_Src NVARCHAR(20), @wAgentCode_Old NVARCHAR(20),
    @wShareGrp NVARCHAR(10), @wAgentCode_Display NVARCHAR(30), @wIsDirectCreditAcc VARCHAR(1), @wNoIVR VARCHAR(1), @wLineGrp_CompCName NVARCHAR(40), @wGroupID NVARCHAR(20)

    DECLARE @vCurrYearMth varchar(6), @vAgentLevelRowID BIGINT, @vAgentLevelRowTot INT, @vAgentLevelRowReserved INT
    DECLARE @vSettleSetLevelRowID BIGINT, @vSettleSetLevelRowTot INT, @vSettleSetLevelRowReserved INT
    DECLARE --@vPeriodCodeIn varchar(14), 
			@vShareLevel INT, @wIOUContractNo varchar(50),  @wLvl2CreditContractNo varchar(50)

    DECLARE @vSortCount INT, @vSortLen INT, @vSortSwitch INT, @vSortCurType INT, @vSortGetType INT
    DECLARE @vSort1 NVARCHAR(20), @vSort2 NVARCHAR(20), @vSort3 NVARCHAR(20), @vPartChar NVARCHAR(1)
    DECLARE @vDocHandle INT,@vDocHandle_UsrSMSTel INT, @vDocHandle_UsrSMSGroupSet INT	
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)

    DECLARE @wAcctType VARCHAR(30), @wAppliedBy NVARCHAR(30), @wTitle NVARCHAR(30), @wTitleOther NVARCHAR(30), @wLastName NVARCHAR(30) ,
    @wFirstName NVARCHAR(30), @wPinyin NVARCHAR(30) , @wPhoneOthers NVARCHAR(30), @wPhoneSameAsSms NVARCHAR(30),
    @wSmsTested VARCHAR(10), @wWeibo NVARCHAR(30), @wWeChat NVARCHAR(30), @wQQ VARCHAR(30), @wFacebook NVARCHAR(30), 
	@wSMS_Remark NVARCHAR(50), @wWhatsapp VARCHAR(50), @wLine VARCHAR(50), @wOtherSocialMedia NVARCHAR(30),

    @wPostalCode VARCHAR(30), @wCounty NVARCHAR(50), @wStaffReferral NVARCHAR(30), @wSpokenLang VARCHAR(50), @wSpokenOther NVARCHAR(50) , @wWrittenLang VARCHAR(50) ,
    @wContactMethod VARCHAR(50), @wHasNameCard BIT , @wCrtby bigint,
    @wApprovedby BIGINT, @wCountry  NVARCHAR(50),
    @wPassptExpiry DATETIME, @wDtCrt DATETIME, @wDtApproved DATETIME

    DECLARE @wCanBeElite VARCHAR(1), @wIsInterestedInGoft VARCHAR(1), @wIsBindingMobileSunApps VARCHAR(1), @wIsNameCardProvided VARCHAR(1), @wOverseasVIPExp VARCHAR(1),
    @wOverseasVIPExpDtl NVARCHAR(50), @wRelation NVARCHAR(50), @wRelativeName NVARCHAR(30), @wRelativeDepartment NVARCHAR(50)

    DECLARE @wAgentType VARCHAR(15), @wLevelType VARCHAR(50), @wHoldStoreCashChip NUMERIC(18, 6)
    DECLARE @wIVRPwd		VARCHAR(64)
    DECLARE @wOccupation NVARCHAR(50), @wPost NVARCHAR(50), @wAssetsReport NVARCHAR(100), @wOverseasTimes NVARCHAR(50), @wOverseasArea NVARCHAR(200),
    @wOverseasFrequency NVARCHAR(30), @wOtherCageCredit NVARCHAR(50), @wOtherCage NVARCHAR(200), @wOtherCageType VARCHAR(50), @wAgentCreateAmt NVARCHAR(20),
	@wPercentAgent NVARCHAR(20), @wPercentPlayer NVARCHAR(20)

	DECLARE @wExpTerminate CHAR(1), @wExpAutoTransfer CHAR(1), @wEliteMember VARCHAR(15)
	DECLARE @wViewGrp NVARCHAR(10)
	
	declare @wImportRid bigint, @wFormNumber varchar(20), @wTelebetCurrCode varchar(3), @wIsSysTelbPw char(1), @wTelbCashType varchar(10), @wBindingSunAppTel NVARCHAR(300), @wSunAppTransferLimit NUMERIC(18, 4), @wIsSunAppTransfer VARCHAR(1)
		
    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pMAgent


	/* dbml */
	--SELECT TOP 1 * FROM RollsMary.dbo.mAgent ma
	--return



    SELECT
       @RowID = RowID,
       @wCompNo = wCompNo,
       @wCageCodeIn = wCageCodeIn,
       @wAgentCode = wAgentCode,
       @wSubCode = wSubCode,
       @wAgentCodeIn = wAgentCodeIn,
       @wCName = wCName,
       @wEName = wEName,
       @wNickName = wNickName,
       @wSex = wSex,
       @wBirthDate = wBirthDate,
       @wAddress = wAddress,
       @wTel = SUBSTRING(wtel, 0, CASE when CHARINDEX('*',wtel) = 0 THEN LEN(wtel)+1 ELSE CHARINDEX('*',wtel) end),
       @wTelSMS = wTelSMS,
       @wTelSMS_Roll = wTelSMS_Roll,
       @wIDType = wIDType,
	   @wOthersIDType = wOthersIDType,
       @wIDNo = wIDNo,
	   @wIDExpireDate = wIDExpireDate,
       @wNationality = wNationality,
       @wProvince = wProvince,
       @wLang1 = wLang1,
       @wLang2 = wLang2,
       @wEmail = wEmail,
       @wRemark = wRemark,
       @wGroupRemark = wGroupRemark,
       @wWebPassword = wWebPassword,
       @wAgentLevel = wAgentLevel,
       @wUpLvlAgentCodeIn = wUpLvlAgentCodeIn,
       @wIntroducerCodeIn = wIntroducerCodeIn,
       @wIntroducerCodeIn2 = wIntroducerCodeIn2,
       @wIntroducerRemark = wIntroducerRemark,
       @wAllLevelAgentCodeIn = wAllLevelAgentCodeIn,
       @wMemberCardNo = wMemberCardNo,
       @wAuComm = wAuComm,
       @wAuStore = wAuStore,
       @wAuIOU = wAuIOU,
       @wAuRoom = wAuRoom,
       @wAuTicket = wAuTicket,
       @wAuExp = wAuExp,
       @wAuStoreBook = wAuStoreBook,
       @wAuShopping = wAuShopping,
       @wAuOther = wAuOther,
       @wAuOtherRemark = wAuOtherRemark,
       @wRelateAgentCodeIn = wRelateAgentCodeIn,
       @wAccountType = wAccountType,
       @wAccountType1 = wAccountType1,
       @wCreateDate = wCreateDate,
       @wTerminateDate = wTerminateDate,
       @wLineGrp = wLineGrp,
       @wStatus = wStatus,
       @wCurAgentCodeIn = wCurAgentCodeIn,
       @wCurAgentCode = wCurAgentCode,
       @wType = wType,
       @wUpdBy = wUpdBy,
       @wUpdDt = wUpdDt,
       @wTelSMS_IOU = wTelSMS_IOU,
       @wStoreLock = wStoreLock,
       @wStoreNegative = wStoreNegative,
       @wSort1 = wSort1,
       @wSort2 = wSort2,
       @wSort3 = wSort3,
       @wShareJoinDate = wShareJoinDate,
       @wIsShareGrp = wIsShareGrp,
       @wShareLevel = wShareLevel,
	   @wIOUContractNo = wIOUContractNo,
	   @wLvl2CreditContractNo =wLvl2CreditContractNo,
       @wStoreAmt = wStoreAmt,
       @wStoreNoInt = wStoreNoInt,
       @wTelSMS_Exp = wTelSMS_Exp,
       @wSmsSingleRoom = wSmsSingleRoom,
       @wTelOther = wTelOther,
       @wIntroducerStaff = wIntroducerStaff,
       @wCity = wCity,
       @wAuthBy = wAuthBy,
       @wAuthIdentity = wAuthIdentity,
       @wGroupNo = wGroupNo,
       @wAgentNo = wAgentNo,
       @wAgentCode_Src = wAgentCode_Src,
       @wAgentCode_Old = wAgentCode_Old,
       @wShareGrp = wShareGrp,
       @wAgentCode_Display = wAgentCode_Display,
       @wRecordState = wRecordState,
       @wAcctType = wAcctType,
       @wAppliedBy = wAppliedBy,
       @wTitle = wTitle,
       @wTitleOther = wTitleOther,
       @wLastName = wLastName,
       @wFirstName = wFirstName,
       @wPinyin = wPinyin,
       @wPhoneOthers = wPhoneOthers,
       @wPhoneSameAsSms = wPhoneSameAsSms ,
       @wSmsTested = wSmsTested ,
       @wWeibo = wWeibo,
	   @wWeChat = wWeChat,
       @wQQ = wQQ,
       @wFacebook = wFacebook,
	   @wSMS_Remark = wSMS_Remark, 
	   @wWhatsapp = wWhatsapp, 
	   @wLine = wLine,
       @wOtherSocialMedia = wOtherSocialMedia,
       @wPostalCode = wPostalCode,
	   @wCounty = wCounty,
       @wStaffReferral = wStaffReferral,
       @wSpokenLang = wSpokenLang,
       @wSpokenOther = wSpokenOther,
       @wWrittenLang = (CASE WHEN wType = 'AGENT' THEN 
							(CASE WHEN isnull(wWrittenLang,'') NOT IN (SELECT wCode FROM RollsMary.dbo.mLookUp WHERE wType = 'ACCT_WRITTEN') THEN 'HKG' ELSE wWrittenLang END)  
						ELSE wWrittenLang END) ,
							-- @wWrittenLang = wWrittenLang ,
       @wContactMethod = wContactMethod ,
       @wHasNameCard = wHasNameCard,
       @wCrtby = wCrtby,
       @wApprovedby = wApprovedby,
       @wCountry = wCountry,
       @wPassptExpiry = wPassptExpiry,
       @wDtCrt = wDtCrt,
       @wDtApproved = wDtApproved,
       @wCanBeElite = wCanBeElite,
       @wIsInterestedInGoft = wIsInterestedInGoft,
       @wIsBindingMobileSunApps = wIsBindingMobileSunApps,
       @wIsNameCardProvided = wIsNameCardProvided,
       @wOverseasVIPExp = wOverseasVIPExp,
       @wOverseasVIPExpDtl = wOverseasVIPExpDtl,
	   @wRelation= wRelation,
	   @wRelativeName= wRelativeName,
	   @wRelativeDepartment= wRelativeDepartment,
       @wAgentType = (CASE WHEN @wLineGrp NOT IN ('A', 'E', 'J', 'O', 'X', 'Z') THEN 
						CASE WHEN ISNULL(wAgentType, '') = '' THEN 'AGENT' ELSE wAgentType END 
					ELSE 
						(CASE WHEN wType = 'AGENT' THEN (CASE WHEN isnull(wAgentType, 'GAMBLERS') = 'AGENT' THEN wAgentType ELSE 'GAMBLERS' END) ELSE wAgentType END) 
					END),
		-- OP#28895, 當有一個新客人的時候, 他們會第一時間被選定為 "尊華會" 但是那個期間, 他們的身份會暫時是"代理"身份.
		-- 2019-05-27 跟返舊wo ~
	   --@wAgentType = 'AGENT',
       @wLevelType = wLevelType,
       @wHoldStoreCashChip = wHoldStoreCashChip,
       @wStoreNegativeAmt = wStoreNegativeAmt,
       @wIVRPwd = wIVRPwd,
       @wOccupation = wOccupation,
       @wPost = wPost,
       @wAssetsReport = wAssetsReport,
       @wOverseasTimes = wOverseasTimes,
       @wOverseasArea = wOverseasArea,
       @wOverseasFrequency = wOverseasFrequency,
       @wOtherCageCredit = wOtherCageCredit,
       @wOtherCage = wOtherCage,
       @wOtherCageType = wOtherCageType,
	   @wAgentCreateAmt = wAgentCreateAmt,
	   @wPercentAgent = wPercentAgent,
	   @wPercentPlayer = wPercentPlayer,
       @wIsDirectCreditAcc = wIsDirectCreditAcc,
       @wNoIVR = wNoIVR,
       @wImportRid = wImportRid,
	   @wFormNumber = wFormNumber,
	   @wExpTerminate = wExpTerminate,
	   @wExpAutoTransfer = wExpAutoTransfer,
	   @wEliteMember = wEliteMember,
	   @wViewGrp = wViewGrp,
	   @wTelebetCurrCode = wTelebetCurrCode,
	   @wIsSysTelbPw = wIsSysTelbPw,
	   @wTelbCashType = wTelbCashType,
	   @wBindingSunAppTel = '',
	   @sSync_IMMEDIATE = wSync_IMMEDIATE,
	   @wSunAppTransferLimit = ISNULL(wSunAppTransferLimit, 0),
	   @wIsSunAppTransfer = ISNULL(wIsSunAppTransfer,'Y')

	  FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
       WITH (
		  RowID bigint '@RowID', wCompNo int '@wCompNo', wCageCodeIn varchar(14) '@wCageCodeIn', wAgentCode nvarchar(20) '@wAgentCode', wSubCode nvarchar(2) '@wSubCode', 
		  wAgentCodeIn varchar(14) '@wAgentCodeIn', wCName nvarchar(50) '@wCName', wEName nvarchar(40) '@wEName', wNickName nvarchar(40) '@wNickName', 
		  wSex varchar(1) '@wSex', wBirthDate datetime '@wBirthDate', wAddress nvarchar(200) '@wAddress', wTel nvarchar(150) '@wTel', wTelSMS nvarchar(200) '@wTelSMS',
		  wTelSMS_Roll nvarchar(200) '@wTelSMS_Roll', wIDType varchar(50) '@wIDType', wOthersIDType nvarchar(50) '@wOthersIDType', wIDNo varchar(50) '@wIDNo', wIDExpireDate date '@wIDExpireDate', wNationality varchar(50) '@wNationality',
		  wProvince nvarchar(30) '@wProvince', wLang1 varchar(50) '@wLang1', wLang2 varchar(50) '@wLang2', wEmail nvarchar(50) '@wEmail', wRemark nvarchar(500) '@wRemark',
		  wGroupRemark nvarchar(2000) '@wGroupRemark',	wWebPassword varchar(64) '@wWebPassword', wAgentLevel int '@wAgentLevel', 
		  wUpLvlAgentCodeIn varchar(14) '@wUpLvlAgentCodeIn', wIntroducerCodeIn VARCHAR(14) '@wIntroducerCodeIn', wIntroducerCodeIn2 VARCHAR(14) '@wIntroducerCodeIn2',
		  wIntroducerRemark nvarchar(200) '@wIntroducerRemark', wAllLevelAgentCodeIn nvarchar(200) '@wAllLevelAgentCodeIn', wMemberCardNo nvarchar(20) '@wMemberCardNo',
		  wAuComm varchar(1) '@wAuComm', wAuStore varchar(1) '@wAuStore', wAuIOU varchar(1) '@wAuIOU', wAuRoom varchar(1) '@wAuRoom', wAuTicket varchar(1) '@wAuTicket',
		  wAuExp varchar(1) '@wAuExp', wAuStoreBook varchar(1) '@wAuStoreBook', wAuShopping varchar(1) '@wAuShopping', wAuOther varchar(1) '@wAuOther', wAuOtherRemark nvarchar(100) '@wAuOtherRemark', 
		  wRelateAgentCodeIn varchar(14) '@wRelateAgentCodeIn', wAccountType nvarchar(15) '@wAccountType', wAccountType1 nvarchar(15) '@wAccountType1', wCreateDate datetime '@wCreateDate',
		  wTerminateDate datetime '@wTerminateDate', wLineGrp nvarchar(10) '@wLineGrp', wStatus varchar(1) '@wStatus', wCurAgentCodeIn varchar(14) '@wCurAgentCodeIn', 
		  wCurAgentCode nvarchar(20) '@wCurAgentCode', wType varchar(50) '@wType', wUpdBy bigint '@wUpdBy', wUpdDt datetime '@wUpdDt', wTelSMS_IOU nvarchar(200) '@wTelSMS_IOU', 
		  wStoreLock varchar(1) '@wStoreLock', wStoreNegative varchar(1) '@wStoreNegative', wSort1 nvarchar(20) '@wSort1', wSort2 nvarchar(20) '@wSort2', wSort3 nvarchar(20) '@wSort3',
		  wShareJoinDate datetime '@wShareJoinDate', wIsShareGrp varchar(1) '@wIsShareGrp', wShareLevel int '@wShareLevel', wIOUContractNo varchar(50) '@wIOUContractNo', wLvl2CreditContractNo varchar(50) '@wLvl2CreditContractNo', wStoreAmt numeric(18, 6) '@wStoreAmt', 
		  wStoreNoInt varchar(1) '@wStoreNoInt', wTelSMS_Exp nvarchar(200) '@wTelSMS_Exp', wSmsSingleRoom varchar(1) '@wSmsSingleRoom', wTelOther nvarchar(200) '@wTelOther', 
		  wIntroducerStaff nvarchar(50) '@wIntroducerStaff', wCity nvarchar(20), wAuthBy bigint, wAuthIdentity varchar(10), wGroupNo nvarchar(15), wAgentNo nvarchar(20), 
		  wAgentCode_Src nvarchar(20), wAgentCode_Old nvarchar(20), wShareGrp nvarchar(10), wAgentCode_Display nvarchar(30), 
		  wRecordState int '@wRecordState',
		  wAcctType varchar(30) '@wAcctType',wAppliedBy nvarchar(30) '@wAppliedBy',wTitle nvarchar(30) '@wTitle',wTitleOther nvarchar(30) '@wTitleOther',wLastName nvarchar(30) '@wLastName',
		  wFirstName nvarchar(30) '@wFirstName',wPinyin nvarchar(30) '@wPinyin' , wPhoneOthers nvarchar(30) '@wPhoneOthers',
		  wPhoneSameAsSms nvarchar(30) '@wPhoneSameAsSms',wSmsTested varchar(10) '@wSmsTested',wWeibo nvarchar(30) '@wWeibo', wWeChat NVARCHAR(30) '@wWeChat', wQQ varchar(30) '@wQQ',
		  wFacebook nvarchar(30) '@wFacebook', wSMS_Remark NVARCHAR(50) '@wSMS_Remark', wWhatsapp NVARCHAR(50) '@wWhatsapp', wLine VARCHAR(50) '@wLine',
		  wOtherSocialMedia nvarchar(30) '@wOtherSocialMedia',
		  wPostalCode varchar(30) '@wPostalCode', wCounty nvarchar(30) '@wCounty', wStaffReferral nvarchar(30) '@wStaffReferral', wSpokenLang varchar(50) '@wSpokenLang' ,
		  wSpokenOther nvarchar(50) '@wSpokenOther' ,wWrittenLang varchar(50) '@wWrittenLang',	wContactMethod varchar(50) '@wContactMethod',
		  wHasNameCard bit '@wHasNameCard', wCrtby BIGINT '@wCrtby',
		  wApprovedby BIGINT '@wApprovedby',wCountry nvarchar(50) '@wCountry',
		  wDtCrt datetime '@wDtCrt', wPassptExpiry datetime '@wPassptExpiry',wDtApproved datetime '@wDtApproved',
		  wCanBeElite VARCHAR(1) '@wCanBeElite',wIsInterestedInGoft VARCHAR(1) '@wIsInterestedInGoft',wIsBindingMobileSunApps VARCHAR(1) '@wIsBindingMobileSunApps',
		  wIsNameCardProvided VARCHAR(1) '@wIsNameCardProvided',wOverseasVIPExp VARCHAR(1) '@wOverseasVIPExp',wOverseasVIPExpDtl NVARCHAR(50) '@wOverseasVIPExpDtl'
		  ,wRelation NVARCHAR(50) '@wRelation' ,wRelativeName NVARCHAR(30) '@wRelativeName' ,wRelativeDepartment NVARCHAR(50) '@wRelativeDepartment'
		  ,wAgentType VARCHAR(15) '@wAgentType',wLevelType VARCHAR(50) '@wLevelType',wHoldStoreCashChip numeric(18, 6) '@wHoldStoreCashChip',wStoreNegativeAmt numeric(18, 4) '@wStoreNegativeAmt'
		  ,wIVRPwd VARCHAR(64) '@wIVRPwd', wOccupation nvarchar(50) '@wOccupation', wPost nvarchar(50) '@wPost', wAssetsReport nvarchar(100) '@wAssetsReport', wOverseasTimes nvarchar(50) '@wOverseasTimes'
		  ,wOverseasArea	nvarchar(200) '@wOverseasArea', wOverseasFrequency	nvarchar(30) '@wOverseasFrequency', wOtherCageCredit nvarchar(50) '@wOtherCageCredit'
		  ,wOtherCage nvarchar(200) '@wOtherCage', wOtherCageType varchar(50) '@wOtherCageType', wAgentCreateAmt NVARCHAR(20) '@wAgentCreateAmt'
		  ,wPercentAgent NVARCHAR(20) '@wPercentAgent', wPercentPlayer NVARCHAR(20) '@wPercentPlayer', wIsDirectCreditAcc VARCHAR(1) '@wIsDirectCreditAcc'
          ,wNoIVR VARCHAR(1), wImportRid bigint '@wImportRid', wFormNumber varchar(20) '@wFormNumber', wExpTerminate CHAR(1) '@wExpTerminate', wExpAutoTransfer CHAR(1) '@wExpAutoTransfer', wEliteMember VARCHAR(15) '@wEliteMember'
		  ,wViewGrp nvarchar(10) '@wViewGrp', wTelebetCurrCode varchar(3) '@wTelebetCurrCode', wIsSysTelbPw varchar(1) '@wIsSysTelbPw', wTelbCashType varchar(10) '@wTelbCashType'
		  ,wSync_IMMEDIATE VARCHAR(1) '@wSync_IMMEDIATE', wSunAppTransferLimit NUMERIC(18,4), wIsSunAppTransfer VARCHAR(1) )
		
		-- temp
		IF (@RowID = 0 AND @wAccountType = '1') 
		BEGIN
			SET @wAccountType = 'N01'
		END

     IF @wImportRid IS NULL BEGIN
	SET @wCreateDate = @wUpdDt;
     END	
	
	    SET @wHasNameCard = CASE WHEN @wHasNameCard = 'True' THEN 1 ELSE 0 END
    SET @wUpdDt = GETDATE()

    -- Get Upper Information (Checking LineGrp, Share Group)
    DECLARE @sAgentCode_GroupFormat NVARCHAR(50), @sAgentCode_SrcFormat NVARCHAR(50), @sAgentCode_DisplayFormat NVARCHAR(50), @sCheckLineGrp NVARCHAR(10)
    SET @sCheckLineGrp = '';
    IF (SELECT
			COUNT(*)
	   FROM RollsMary.dbo.mCompanyLineGrp
	   WHERE wExpireYearMth = ''
		AND wLineGrp = @wLineGrp) > 0
	   BEGIN
		  SET @sCheckLineGrp = @wLineGrp;
	   END
    ---	
    SET @wShareGrp = '';
    IF (@wIsShareGrp != 'Y')
	   BEGIN

		  SELECT
			    @wShareGrp = m2.wShareGrp
		  FROM
			    RollsMary.dbo.mAgent m
			    INNER JOIN RollsMary.dbo.mAgentLevel v
			    ON v.wAgentCodeIn = m.wAgentCodeIn
			    INNER JOIN RollsMary.dbo.mAgent m2
			    ON m2.wAgentCodeIn = v.wLvlAgentCodeIn
		  WHERE m.wAgentCodeIn = @wUpLvlAgentCodeIn
		    AND m.wShareLevel = v.wShareLevel
		    AND v.wExpireYearMth = ''
		    AND v.wIsShareGrp = 'Y'
	   END
    ELSE
	   BEGIN
		  SET @wShareGrp = (CASE WHEN ISNULL(@wAgentCode_Old, '') = '' THEN @wAgentCode ELSE ISNULL(@wAgentCode_Old, '') END);
	   END
    SET @wShareGrp = ISNULL(@wShareGrp, '');

	----------------------------------------------------------------------------------------------
	--- Check the upper agent is belong Comp Relate or not 
	IF (SELECT COUNT(*) FROM RollsMary.dbo.mAgentLevel WHERE wExpireYearMth='' AND wAgentCodeIn = @wUpLvlAgentCodeIn
				AND wLvlAgentCodeIn In (SELECT wAgentCodeIn FROM RollsMary.dbo.mAgentCompRelate WHERE wIsWithOutDnLine='Y')) > 0 BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = N'不能在 公司相關戶口 (Comp Relate) 下, 新增戶口'
	END

	--- Check Special Role Control (CS Role only can Add/Edit JJ3 And EO3)	
	Declare @sRoleCd varchar(15)
	Select @sRoleCd=wRoleCd From RollsMary.dbo.mUsr Where RowID=@wUpdBy
	IF (isnull(@sRoleCd,'')!='') BEGIN
		IF (Select count(*) From dbo.fnSplit((Select wValue from RollsMary.dbo.mSysTable s Where s.wItemCode='ROLE_AGENTLINE_ALLOW'+'_'+@sRoleCd), ',') Where item!='') >0 BEGIN
			IF (Select count(*) From RollsMary.dbo.mAgentLevel v 
					Where v.wExpireYearMth=''
						And v.wLvlAgentCodeIn In ((Select item From RollsMary.dbo.fnSplit((Select wValue from RollsMary.dbo.mSysTable s Where s.wItemCode='ROLE_AGENTLINE_ALLOW'+'_'+@sRoleCd), ',') Where item!=''))
						And (@wAgentCodeIn = v.wAgentCodeIn Or @wUpLvlAgentCodeIn = v.wAgentCodeIn)) = 0 BEGIN

				SET @pRtnCode = 1
				SET @pErrMessage = 'This Role Not Allow to Add/Update this Agent Line'
			END
		END
	END

	--- Check AAAAG AgentNo OP#13804
	DECLARE @sIsHoldNo VARCHAR(1);
	SELECT @sIsHoldNo = mst.wValue FROM RollsMary.dbo.mSysTable mst WHERE mst.wItemCode = 'IS_AAAAG_HOLD'
	IF (@wShareGrp = 'AAAAG') BEGIN
		IF (@sIsHoldNo = 'Y' AND @wAgentNo IN (
				'2', '3', '4', '5', '7', '8', '9',
				'11', '44', '88',
				'111', '333', '555', '666', '777', '888',
				'1111', '2222', '3333', '4444', '9999',
				'11111', '22222', '33333', '44444', '55555', '66666', '77777', '88888', '99999',
				'111111', '222222', '333333', '444444', '555555', '666666', '777777', '888888', '999999')) BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage = N'戶口號碼不能選擇'
		END
	END 

    ----------------------------------------------------------------------------------------------
    -- **** For wAgentCode_Old *****
    -- wGroupNo != '' (SunCity lineGrp) And wIsShareGrp='N' And wAgentCode_Old = '', then generate the AgentCode_Old
    IF (ISNULL(@wGroupNo, '') != ''
    AND ISNULL(@wAgentCode_Old, '') = ''
    AND @wIsShareGrp != 'Y')
	   BEGIN
		  IF @wShareGrp IS NOT NULL
			 BEGIN
				SET @wAgentCode_Old = @wShareGrp + @wAgentNo;
			 END
	   END
    SET @wAgentCode_Old = (CASE WHEN @wAgentCode_Old IS NULL THEN '' ELSE @wAgentCode_Old END);
    ----------------------------------------------------------------------------------------------
    -- **** For wAgentCode *****	
    IF (@wType IN ('AGENT', 'STORE', 'STOREC'))
	   BEGIN
		  SELECT
			    @sAgentCode_GroupFormat = wValue
		  FROM RollsMary.dbo.mSysTable
		  WHERE wType = 'COMP_CTRL'
		    AND wItemCode IN ('AGENTCODE_FORMAT_GROUP' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		  IF (@sAgentCode_GroupFormat IS NULL
				OR @wType != 'AGENT' OR isnull(@wGroupNo, '')='')
			 BEGIN
				SET @sAgentCode_GroupFormat = '<wGroupNo><wAgentNo>'
			 END
		  SET @wAgentCode = REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @wGroupNo), '<wAgentNo>', @wAgentNo);
	   END
    ----------------------------------------------------------------------------------------------
    -- **** For wAgentCode_Src *****	
    IF (@wType IN ('AGENT', 'STORE', 'STOREC'))
	   BEGIN
		  SELECT
			    @sAgentCode_SrcFormat = wValue
		  FROM RollsMary.dbo.mSysTable
		  WHERE wType = 'COMP_CTRL'
		    AND wItemCode IN ('AGENTCODE_FORMAT_SRC' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		  IF (@sAgentCode_SrcFormat IS NULL
				OR @wType != 'AGENT')
			 BEGIN
				SET @sAgentCode_SrcFormat = '<wGroupNo><wAgentNo>'
			 END
		  SET @wAgentCode_Src = REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @wGroupNo), '<wAgentNo>', @wAgentNo);
	   END
    ----------------------------------------------------------------------------------------------
    -- **** For wAgentCode_Display [(<wShareGrp>) <wAgentCode>] *****	
    IF (@wType IN ('AGENT', 'STORE', 'STOREC'))
	   BEGIN
		  SELECT
			    @sAgentCode_DisplayFormat = wValue
		  FROM RollsMary.dbo.mSysTable
		  WHERE wType = 'COMP_CTRL'
		    AND wItemCode IN ('AGENTCODE_FORMAT_DISPLAY' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		  IF (@sAgentCode_DisplayFormat IS NULL
				OR @wType != 'AGENT')
			 BEGIN
				SET @sAgentCode_DisplayFormat = '<wAgentCode>'
			 END
		  SET @wAgentCode_Display = REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wShareGrp>', @wShareGrp), '<wAgentCode>', @wAgentCode);
	   END

    ----------------------------------------------------------------------------------------------
    --- Check wGroupNo+wAgentNo And wAgentCode_Old exist or not
    IF @wType IN ('AGENT', 'STORE', 'STOREC')
	   BEGIN
		  -- Check wGroupNo+wAgentNo
		  IF EXISTS(SELECT
					    RowID
				  FROM RollsMary.dbo.mAgent
				  WHERE (wAgentCode = @wAgentCode
					 OR wAgentCode_Old = @wAgentCode)
				    AND wStatus IN ('A', 'I')
				    AND wType IN ('AGENT', 'STORE', 'STOREC'))
			 BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = 'Agent Code Already Exists'
			 END
		  -- Check wAgentCode_Old
		  IF ISNULL(@wAgentCode_Old, '') != ''
			 BEGIN
				IF EXISTS(SELECT
							  RowID
						FROM RollsMary.dbo.mAgent
						WHERE (wAgentCode = @wAgentCode_Old
						    OR wAgentCode_Old = @wAgentCode_Old)
						  AND wStatus IN ('A', 'I')
						  AND wType IN ('AGENT', 'STORE', 'STOREC'))
				    BEGIN
					   SET @pRtnCode = 1
					   SET @pErrMessage = 'AgentCode_Old Already Exists'
				    END
			 END
	   END
	-----------------------------------------------------------
    SET @vCurrYearMth = ISNULL((
						 SELECT
							   Top 1
							   p.wYear + p.wMonth
						 FROM
							   (SELECT TOP 1
									 wCompNo,
									 wCageCodeIn,
									 wDate,
									 wShift
							    FROM RollsMary.dbo.eCompShift
							    WHERE wCompNo = @wCompNo
								 AND wCageCodeIn = @wCageCodeIn
							    ORDER BY
									   wDate DESC, wShift DESC) e
							   LEFT JOIN RollsMary.dbo.mSettlePeriod p
							   ON p.wCompNo = e.wCompNo
							   AND p.wCageCodeIn = e.wCageCodeIn
							  AND e.wDate BETWEEN p.wStartDate AND p.wEndDate
							  order by wUpdDt), '')

    IF @vCurrYearMth = ''
	   BEGIN
		  SET @pRtnCode = 2
		  SET @pErrMessage = 'Current Period Not Found'
	   END
 
    -- initial the columns value for mAgent record
    SET @wCurAgentCodeIn = '';
    SET @wCurAgentCode = '';
    SET @wSubCode = '';
    SET @wEName = ISNULL( @wEName , '');
    SET @wNickName = ISNULL( @wNickName , '');
    SET @wAddress = ISNULL( @wAddress , '');
    SET @wTel = ISNULL( @wTel , '');
    SET @wTelSMS = ISNULL( @wTelSMS , '');
    SET @wTelSMS_Roll = ISNULL( @wTelSMS_Roll , '');
    SET @wIDNo = ISNULL( @wIDNo , '');
    SET @wNationality = ISNULL( @wNationality , '');
    SET @wProvince = ISNULL( @wProvince , '');
    SET @wRemark = ISNULL( @wRemark , '');
    SET @wGroupRemark = ISNULL( @wGroupRemark , '');
    SET @wWebPassword = ISNULL( @wWebPassword , '');
    SET @wIntroducerCodeIn = ISNULL( @wIntroducerCodeIn , '');
    SET @wIntroducerCodeIn2 = ISNULL( @wIntroducerCodeIn2 , '');
    SET @wMemberCardNo = ISNULL( @wMemberCardNo , '');
    SET @wAuOtherRemark = ISNULL( @wAuOtherRemark , '');
    SET @wAccountType = ISNULL( @wAccountType , '');
    SET @wAccountType1 = ISNULL( @wAccountType1 , '');
    SET @wIsShareGrp = ISNULL( @wIsShareGrp , '');

    -- get the top level group using Upper Level to search 'Level 1' (lineGroup eg. A, B, X....)
    SELECT
		 @wLineGrp = m.wLineGrp
    FROM
		 RollsMary.dbo.mAgentLevel v
		 INNER JOIN RollsMary.dbo.mAgent m
		 ON m.wAgentCodeIn = v.wLvlAgentCodeIn
    WHERE v.wAgentCodeIn = @wUpLvlAgentCodeIn
	 AND v.wAgentLevel = 1
	 AND v.wExpireYearMth = ''

    SELECT
		 @wViewGrp = m.wViewGrp
    FROM
		 RollsMary.dbo.mAgent m
    WHERE m.wAgentCodeIn = @wUpLvlAgentCodeIn



    -- get All Level AgentCodeIn, Share Level From Upper Level
    SELECT
		 @wAllLevelAgentCodeIn = ISNULL(wAllLevelAgentCodeIn, ''),
		 @vShareLevel = wShareLevel
    FROM RollsMary.dbo.mAgent
    WHERE wAgentCodeIn = @wUpLvlAgentCodeIn
    IF @wAllLevelAgentCodeIn = ''
    OR @wAllLevelAgentCodeIn IS NULL
	   BEGIN
		  SET @wAllLevelAgentCodeIn = '|'
	   END
    SET @wAllLevelAgentCodeIn += @wAgentCodeIn + '|';
    --
    IF @wIsShareGrp = 'Y'
    AND @vShareLevel IS NULL
	   BEGIN
		  SET @vShareLevel = 1;
	   END
    ELSE
	   BEGIN IF @wIsShareGrp = 'Y'
		   AND @vShareLevel IS NOT NULL
			   BEGIN
				  SET @vShareLevel = @vShareLevel + 1;
			   END
	   END
    SET @wShareLevel = @vShareLevel;

    -- get Agent Sort1, Sort2, Sort3
    SET @vSortCount = 0;
    SET @vSortLen = LEN(@wAgentNo);
    SET @vSortSwitch = 0;
    SET @vSortCurType = 0;
    SET @vSortGetType = 0;
    SET @vSort1 = N'';
    SET @vSort2 = N'';
    SET @vSort3 = N'';
    SET @vPartChar = N'';
    --
    IF (@wGroupNo != '')
	   BEGIN
		  -- SET @sSort1 = isnull(@sShareGrp,'') + @sGroupNo;  -- if want to use wAgentCode_Display for sorting
		  SET @vSort1 = @wGroupNo;
		  SET @vSortSwitch = 1;
	   END
    -- Set Switch
    WHILE @vSortCount <= @vSortLen
	   BEGIN
		  SET @vSortCount = @vSortCount + 1;
		  SET @vPartChar = SUBSTRING(@wAgentNo, @vSortCount, 1)
		  -- Compare the Type Change
		  SET @vSortCurType = (CASE WHEN @vPartChar BETWEEN 'a' AND 'z' THEN 1
						   WHEN @vPartChar BETWEEN '0' AND '9' THEN 2 ELSE 3 END)
		  IF @vSortGetType <> @vSortCurType
			 BEGIN
				SET @vSortGetType = @vSortCurType;
				SET @vSortSwitch = @vSortSwitch + 1;
			 END
		  -- Base on Switch No to assign value to field
		  IF (@vSortSwitch = 1)
			 BEGIN
				SET @vSort1 = @vSort1 + @vPartChar;
			 END
		  ELSE
			 BEGIN IF (@vSortSwitch = 2)
					 BEGIN
						SET @vSort2 = @vSort2 + @vPartChar;
					 END
				  ELSE
					 BEGIN IF (@vSortSwitch >= 3)
							 BEGIN
								SET @vSort3 = @vSort3 + @vPartChar;
							 END
					 END
			 END
	   END
    SET @wSort1 = RollsMary.dbo.fnFillZero_Opt(@vSort1, 10, 'Y');
    SET @wSort2 = RollsMary.dbo.fnFillZero_Opt(@vSort2, 10, 'Y');
    SET @wSort3 = RollsMary.dbo.fnFillZero_Opt(@vSort3, 10, 'Y');
	
	-- get wLineGrp_CompCName (外團廳名, OP#15729)
	SET @wLineGrp_CompCName = '';
	IF (@wLineGrp != '') BEGIN
		IF (@wType = 'AGENT') BEGIN
			SET @wLineGrp_CompCName = ISNULL((SELECT wCompCName_Agent FROM RollsMary.dbo.mCompanyLineGrp WHERE wExpireYearMth='' AND wLineGrp = @wLineGrp AND wCompNo = @wCompNo), '')
		END
		ELSE IF (@wType = 'AUTH') BEGIN
			SET @wLineGrp_CompCName = ISNULL((SELECT wLineGrp_CompCName FROM RollsMary.dbo.mAgent a WHERE a.wType='AGENT' AND a.wAgentCodeIn = @wUpLvlAgentCodeIn), '')
		END
	END

	-- get GroupID (OP#15921)
	SET @wGroupID = ISNULL((SELECT wGroupID FROM RollsMary.dbo.mAgent ma WHERE ma.wAgentCodeIn = @wUpLvlAgentCodeIn),'')
    -----------------------------------------------------------

	IF @wType = 'AGENT' AND @wLineGrp = 'V'
	BEGIN
		IF @wGroupNo NOT LIKE 'V[0-9][0-9][0-9]'
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)'
			END

		IF @wAgentLevel = 2
		BEGIN
			IF @wAgentNo LIKE '%[0-9]%'
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)'
			END            
		END
		ELSE 
		BEGIN
			IF @wAgentNo NOT LIKE '[A-Z]%[0-9]%'
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)'
			END  
		END

		IF ISNULL(@wAgentCode_Old, '') = ''
		BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage = N'資料未能符合要求 - 原戶口號碼不正確'
        END 

		DECLARE @sOnAgentCreateCheckVLineAccount VARCHAR(1) = 'N',--Check ON/OFF
				@sCntVLineAccount  INT = 0;
	
		SELECT @sOnAgentCreateCheckVLineAccount = st.wValue
			FROM RollsMary.dbo.mSysTable st 
			WHERE st.wItemCode = 'ON_AGENT_CREATE_CHECK_V_LINE_ACCOUNT';

		IF ISNULL(@sOnAgentCreateCheckVLineAccount,'') = 'Y'
		BEGIN
		   SELECT @sCntVLineAccount = COUNT(1)
				FROM RollsMary.dbo.mAgent a
				WHERE
					a.wLineGrp NOT IN (select distinct wLineGrp from RollsMary.dbo.mCompanyLineGrp where wExpireYearMth = '' and wLineGrp <> '') 
				AND	a.wStatus IN ('A', 'I') AND  a.wType IN ('AGENT','AUTH') AND
			     (( ISNULL(a.wCName,'') <> '' AND ISNULL(a.wIDType,'') <> '' AND ISNULL(a.wIDNo,'') <> '' AND a.wCName = @wCName AND a.wIDType = @wIDType AND a.wIDNo = @wIDNo) OR   --@wCName 名稱+ @wIDType 證件類型+ @wIDNo證件編號
					( ISNULL(a.wCName,'') <> '' AND  a.wBirthDate IS NOT NULL AND a.wCName = @wCName AND a.wBirthDate = @wBirthDate));
		    IF @sCntVLineAccount > 0
             BEGIN
				SET @pRtnCode = 329999 
				SET @pErrMessage = N'不能重複於太陽城開戶'
			END

	    END


	END
		
	DECLARE @sAuthCheckCount INT,
			@sAgentCheckCount INT,
			@sXmlCheckCount INT

	-- Auth
	SELECT @sAuthCheckCount = COUNT(ma.wAgentCodeIn)
	FROM RollsMary.dbo.mAgent ma
	where 
		ma.wUpLvlAgentCodeIn = @wUpLvlAgentCodeIn --OP#17353 && OP#17113_Fixbug 20180321  CASE WHEN @wType = 'AGENT' THEN @wAgentCodeIn ELSE @wUpLvlAgentCodeIn END
		AND ma.wAgentCodeIn != @wAgentCodeIn
		AND (@wNickName = ma.wCName)
		AND ma.wNickName != ''
		AND ma.wType = 'AUTH'	--OP#17353 && OP#17113_Fixbug 20180321 

			
	-- Agent
	SELECT @sAgentCheckCount = COUNT(ma.wAgentCodeIn) 
	FROM RollsMary.dbo.mAgent ma
	where 
		--ma.wAgentCodeIn = CASE WHEN @wType = 'AGENT' THEN @wAgentCodeIn ELSE @wUpLvlAgentCodeIn END OP#17353 && OP#17113_Fixbug 20180321 
		ma.wAgentCodeIn =  CASE WHEN @wType = 'AGENT' THEN @wUpLvlAgentCodeIn ELSE @wAgentCodeIn END		
		AND ma.wAgentCodeIn != @wAgentCodeIn
		AND (@wNickName = ma.wCName)
		AND ma.wNickName != ''

	-- 對自己
	SELECT @sXmlCheckCount = CASE WHEN @wNickName = @wCName THEN 1 ELSE 0 END

	--OP#17353 && OP#17113_Fixbug 20180321 
	--IF (ISNULL(@sAuthCheckCount, 0) + ISNULL(@sAgentCheckCount, 0) + ISNULL(@sXmlCheckCount, 0)) > 0
	--BEGIN
	--	RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1); 
	--END

	 --OP#17353 && OP#17113_Fixbug 20180321 
	IF (ISNULL(@sAuthCheckCount, 0)) > 0
	BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = N'暱稱不能與[授權人]或[幕後老闆]或[幕佬 - MD提供] 名稱相同'
	END

	 --OP#17353 && OP#17113_Fixbug 20180321 
	IF (ISNULL(@sAgentCheckCount, 0)) > 0
	BEGIN
		SET @pRtnCode = 1
		--RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1); OP#17353 && OP#17113_Fixbug 20180321 
		SET @pErrMessage = N'暱稱不能與[上線]名稱相同'
	END

	 --OP#17353 && OP#17113_Fixbug 20180321 
	IF (ISNULL(@sXmlCheckCount, 0)) > 0
	BEGIN
		SET @pRtnCode = 1
		--RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1); OP#17353 && OP#17113_Fixbug 20180321 
		SET @pErrMessage = N'暱稱不能與[戶主]名稱相同'
	END


	SELECT TOP 1 * FROM RollsMary.dbo.mAgent ma WHERE  ma.wAgentCode = @wAgentCode OR (ISNULL(@wAgentCode , '') = '')


	--rollback

END TRY

BEGIN CATCH

END CATCH
--ENDREGION


GO
