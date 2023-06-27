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
    2019-09-12 16:00:14 OP#33553 FEATURE 鉅星V線戶口特別處理 
	
*/
CREATE   PROCEDURE [spa].[mAgentInsert]
	/* 戶口>戶口列表 */
	@pSessionInfo	nvarchar(255) = '',
    @pRtnCode		int output,
	@pErrMessage	nvarchar(2000) output,
	@pRowCompNo		int,
	@pMAgent		xml,
	@pIsSyncOthLineGrp	bit = 0  --- 0 
    --@mAgentTT [dbo].mAgent_TT readonly
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
	
BEGIN TRY
    DECLARE @vProc VARCHAR(50) = 'spa.mAgentInsert'
    DECLARE @vKey BIGINT, @vCheck INT
    DECLARE @vAllowCreate INT, @vAllowRead INT, @vAllowUpdate INT, @vAllowDelete INT, @wRecordState VARCHAR(10)
    DECLARE @vToken VARCHAR(50), @vServerId VARCHAR(50), @vSessionUserId INT, @vSessionTime DATETIME, @vSessionCulture VARCHAR(10)
    DECLARE @key INT, @vCount INT
    DECLARE @keyList TABLE (
					  wKeyCol BIGINT)
    DECLARE @RowID BIGINT, @wCompNo INT, @wCageCodeIn varchar(14), @wAgentCode NVARCHAR(20), @wSubCode NVARCHAR(2), @wAgentCodeIn varchar(14),
    @wCName NVARCHAR(50), @wEName NVARCHAR(40), @wNickName NVARCHAR(40), @wSex VARCHAR(1), @wBirthDate DATETIME, @wAddress NVARCHAR(200),
    @wTel NVARCHAR(150), @wTelSMS NVARCHAR(200), @wTelSMS_Roll NVARCHAR(200), @wIDType VARCHAR(50), @wOthersIDType NVARCHAR(50), @wIDNo VARCHAR(50), @wIDExpireDate DATE, @wNationality VARCHAR(50), @wReferrerProfileRID BIGINT,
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
    @wShareGrp NVARCHAR(10), @wAgentCode_Display NVARCHAR(30), @wIsDirectCreditAcc VARCHAR(1), @wNoIVR VARCHAR(1), @wLineGrp_CompCName NVARCHAR(40)

    DECLARE @vCurrYearMth varchar(6), @vAgentLevelRowID BIGINT, @vAgentLevelRowTot INT, @vAgentLevelRowReserved INT
    DECLARE @vSettleSetLevelRowID BIGINT, @vSettleSetLevelRowTot INT, @vSettleSetLevelRowReserved INT, @vShareLevel INT
    --DECLARE @vPeriodCodeIn varchar(14)

    DECLARE @vSortCount INT, @vSortLen INT, @vSortSwitch INT, @vSortCurType INT, @vSortGetType INT
    DECLARE @vSort1 NVARCHAR(20), @vSort2 NVARCHAR(20), @vSort3 NVARCHAR(20), @vPartChar NVARCHAR(1)
    DECLARE @vDocHandle INT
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
	
	declare @wImportRid bigint, @wFormNumber varchar(20), @wTelebetCurrCode varchar(3), @wIsSysTelbPw char(1), @wTelbCashType varchar(10), @wBindingSunAppTel NVARCHAR(300)
	
    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pMAgent
	
	/*
		ipad use wTel field share with wBindingSunAppTel, wTel = '85291111111*85382222222' (wTel*wBindingSunAppTel)
	*/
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
       @wTel = SUBSTRING(wtel, 0, CASE when CHARINDEX('*',wtel) = 0 THEN LEN(wtel)+1 ELSE CHARINDEX('*',wtel) end), -- 1.48  eg. wTel = '85291111111*85382222222' , then @wTel ='85291111111' (ipad use wTel field share with wBindingSunAppTel)
	   --@wTel = wtel, -- 1.47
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
							(CASE WHEN isnull(wWrittenLang,'') NOT IN (SELECT wCode FROM dbo.mLookUp WHERE wType = 'ACCT_WRITTEN') THEN 'HKG' ELSE wWrittenLang END)  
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
	   @wBindingSunAppTel = CASE WHEN CHARINDEX('*',wTel) > 0 THEN SUBSTRING(wTel, CHARINDEX('*',wTel)+1, 300) ELSE '' END, -- for 1.48 eg. wTel = '85291111111*85382222222' , then @wTel ='85382222222' (ipad use wTel field share with wBindingSunAppTel)
	   @wReferrerProfileRID = wReferrerProfileRID

	   --@wBindingSunAppTel = wTel -- 1.47

	  FROM OPENXML (@vDocHandle, 'DataSet/Record', 1)
       WITH (
		  RowID bigint '@RowID', wCompNo int '@wCompNo', wCageCodeIn varchar(14) '@wCageCodeIn', wAgentCode nvarchar(20) '@wAgentCode', wSubCode nvarchar(2) '@wSubCode', 
		  wAgentCodeIn varchar(14) '@wAgentCodeIn', wCName nvarchar(50) '@wCName', wEName nvarchar(40) '@wEName', wNickName nvarchar(40) '@wNickName', 
		  wSex varchar(1) '@wSex', wBirthDate datetime '@wBirthDate', wAddress nvarchar(200) '@wAddress', wTel nvarchar(150) '@wTel', wTelSMS nvarchar(200) '@wTelSMS',
		  wTelSMS_Roll nvarchar(200) '@wTelSMS_Roll', wIDType varchar(50) '@wIDType', wOthersIDType nvarchar(50) '@wOthersIDType', wIDNo varchar(50) '@wIDNo', wIDExpireDate date '@wIDExpireDate', wNationality varchar(50) '@wNationality', wReferrerProfileRID BIGINT '@wReferrerProfileRID',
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
		  wShareJoinDate datetime '@wShareJoinDate', wIsShareGrp varchar(1) '@wIsShareGrp', wShareLevel int '@wShareLevel', wStoreAmt numeric(18, 6) '@wStoreAmt', 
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
		  ,wViewGrp nvarchar(10) '@wViewGrp', wTelebetCurrCode varchar(3) '@wTelebetCurrCode', wIsSysTelbPw varchar(1) '@wIsSysTelbPw', wTelbCashType varchar(10) '@wTelbCashType', wIsCompRelate VARCHAR(1) '@wIsCompRelate' )
		
	/*
   		declare vRecCursor CURSOR LOCAL FAST_FORWARD for 
			SELECT RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate, 
				wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark, wWebPassword, 
				wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2, wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo, wAuComm, wAuStore, 
				wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuShopping, wAuOther, wAuOtherRemark, wRelateAgentCodeIn, wAccountType, wAccountType1, wTerminateDate, wLineGrp, wStatus, 
				wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt, wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, wShareJoinDate, 
				wIsShareGrp, wShareLevel, wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wRecordState
			from @mAgentTT Order by wRecordNum;

    
		open vRecCursor
		fetch next from vRecCursor into @RowID,@wCompNo,@wCageCodeIn,@wAgentCode,@wSubCode,@wAgentCodeIn,@wCName,@wEName,@wNickName,@wSex,@wBirthDate,
			@wAddress,@wTel,@wTelSMS,@wTelSMS_Roll,@wIDType,@wIDNo,@wNationality,@wProvince,@wLang1,@wLang2,@wEmail,@wRemark,@wGroupRemark,@wWebPassword,
			@wAgentLevel,@wUpLvlAgentCodeIn,@wIntroducerCodeIn,@wIntroducerCodeIn2,@wIntroducerRemark,@wAllLevelAgentCodeIn,@wMemberCardNo,@wAuComm,@wAuStore,
			@wAuIOU,@wAuRoom,@wAuTicket,@wAuExp,@wAuStoreBook,@wAuShopping,@wAuOther,@wAuOtherRemark,@wRelateAgentCodeIn,@wAccountType,@wAccountType1,@wTerminateDate,@wLineGrp,@wStatus,
			@wCurAgentCodeIn,@wCurAgentCode,@wType,@wUpdBy,@wUpdDt,@wTelSMS_IOU,@wStoreLock,@wStoreNegative,@wSort1,@wSort2,@wSort3,@wShareJoinDate,
			@wIsShareGrp,@wShareLevel,@wStoreAmt,@wStoreNoInt,@wTelSMS_Exp,@wSmsSingleRoom,@wTelOther,@wIntroducerStaff,@wRecordState
		close vRecCursor
		deallocate vRecCursor
	*/
     IF @wImportRid IS NULL BEGIN
		SET @wCreateDate = @wUpdDt;
     END	
	
	-- temp
	IF (@RowID = 0 AND @wAccountType = '1') 
	BEGIN
		SET @wAccountType = 'N01'
	END
	SET @wHasNameCard = CASE WHEN @wHasNameCard = 'True' THEN 1 ELSE 0 END
    SET @wUpdDt = GETDATE()

    -- Get Upper Information (Checking LineGrp, Share Group)
    DECLARE @sAgentCode_GroupFormat NVARCHAR(50), @sAgentCode_SrcFormat NVARCHAR(50), @sAgentCode_DisplayFormat NVARCHAR(50), @sCheckLineGrp NVARCHAR(10)
    SET @sCheckLineGrp = '';
    IF (SELECT
			COUNT(*)
	   FROM mCompanyLineGrp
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
			    mAgent m
			    INNER JOIN mAgentLevel v
			    ON v.wAgentCodeIn = m.wAgentCodeIn
			    INNER JOIN mAgent m2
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
	IF (SELECT COUNT(*) FROM mAgentLevel WHERE wExpireYearMth='' AND wAgentCodeIn = @wUpLvlAgentCodeIn
				AND wLvlAgentCodeIn In (SELECT wAgentCodeIn FROM mAgentCompRelate WHERE wIsWithOutDnLine='Y')) > 0 BEGIN
		SET @pRtnCode = 1
		SET @pErrMessage = N'不能在 公司相關戶口 (Comp Relate) 下, 新增戶口'
		
		RAISERROR (@pErrMessage, 11, 1)
	END

	----------------------------------------------------------------------------------------------
	--- Check Special Role Control (CS Role only can Add/Edit JJ3 And EO3)	
	Declare @sRoleCd varchar(15)
	Select @sRoleCd=wRoleCd From mUsr Where RowID=@wUpdBy
	IF (isnull(@sRoleCd,'')!='') BEGIN
		IF (Select count(*) From dbo.fnSplit((Select wValue from mSysTable s Where s.wItemCode='ROLE_AGENTLINE_ALLOW'+'_'+@sRoleCd), ',') Where item!='') >0 BEGIN
			IF (Select count(*) From mAgentLevel v 
					Where v.wExpireYearMth=''
						And v.wLvlAgentCodeIn In ((Select item From dbo.fnSplit((Select wValue from mSysTable s Where s.wItemCode='ROLE_AGENTLINE_ALLOW'+'_'+@sRoleCd), ',') Where item!=''))
						And (@wAgentCodeIn = v.wAgentCodeIn Or @wUpLvlAgentCodeIn = v.wAgentCodeIn)) = 0 BEGIN

				SET @pRtnCode = 1
				SET @pErrMessage ='This Role Not Allow to Add/Update this Agent Line'
				
				RAISERROR (@pErrMessage, 11, 1)
			END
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
		  FROM mSysTable
		  WHERE wType = 'COMP_CTRL'
		    AND wItemCode IN ('AGENTCODE_FORMAT_GROUP' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		  IF (@sAgentCode_GroupFormat IS NULL
				OR @wType != 'AGENT' OR isnull(@wGroupNo, '')='')
			 BEGIN
				SET @sAgentCode_GroupFormat = '<wGroupNo><wAgentNo>'
			 END
		  SET @wAgentCode = REPLACE(REPLACE(REPLACE(@sAgentCode_GroupFormat, '<wGroupNo>', @wGroupNo), '<wAgentNo>', @wAgentNo), '<wShareGrp>', @wShareGrp);
	   END
    ----------------------------------------------------------------------------------------------
    -- **** For wAgentCode_Src *****	
    IF (@wType IN ('AGENT', 'STORE', 'STOREC'))
	   BEGIN
		  SELECT
			    @sAgentCode_SrcFormat = wValue
		  FROM mSysTable
		  WHERE wType = 'COMP_CTRL'
		    AND wItemCode IN ('AGENTCODE_FORMAT_SRC' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		  IF (@sAgentCode_SrcFormat IS NULL
				OR @wType != 'AGENT')
			 BEGIN
				SET @sAgentCode_SrcFormat = '<wGroupNo><wAgentNo>'
			 END
		  SET @wAgentCode_Src = REPLACE(REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @wGroupNo), '<wAgentNo>', @wAgentNo), '<wShareGrp>', @wShareGrp);
	   END
    ----------------------------------------------------------------------------------------------
    -- **** For wAgentCode_Display [(<wShareGrp>) <wAgentCode>] *****	
    IF (@wType IN ('AGENT', 'STORE', 'STOREC'))
	   BEGIN
		  SELECT
			    @sAgentCode_DisplayFormat = wValue
		  FROM mSysTable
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
				  FROM mAgent
				  WHERE (wAgentCode = @wAgentCode
					 OR wAgentCode_Old = @wAgentCode)
				    AND wStatus IN ('A', 'I')
				    AND wType IN ('AGENT', 'STORE', 'STOREC'))
			 BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = 'Agent Code Already Exists'
				
				RAISERROR (@pErrMessage, 11, 1)
			 END
		  -- Check wAgentCode_Old
		  IF ISNULL(@wAgentCode_Old, '') != ''
			 BEGIN
				IF EXISTS(SELECT
							  RowID
						FROM mAgent
						WHERE (wAgentCode = @wAgentCode_Old
						    OR wAgentCode_Old = @wAgentCode_Old)
						  AND wStatus IN ('A', 'I')
						  AND wType IN ('AGENT', 'STORE', 'STOREC'))
				    BEGIN
					   SET @pRtnCode = 1
					   SET @pErrMessage = 'AgentCode_Old Already Exists'
					   
					   RAISERROR (@pErrMessage, 11, 1)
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
							    FROM eCompShift
							    WHERE wCompNo = @wCompNo
								 AND wCageCodeIn = @wCageCodeIn
							    ORDER BY
									   wDate DESC, wShift DESC) e
							   LEFT JOIN mSettlePeriod p
							   ON p.wCompNo = e.wCompNo
							   AND p.wCageCodeIn = e.wCageCodeIn
							   AND e.wDate BETWEEN p.wStartDate AND p.wEndDate
							  order by wUpdDt), '')

    IF @vCurrYearMth = ''
	   BEGIN
		  SET @pRtnCode = 2
		  SET @pErrMessage = 'Current Period Not Found'
		  
		  RAISERROR (@pErrMessage, 11, 1)
	   END

    -- get RowId for mAgent
    IF @RowID = 0
	   BEGIN
		  EXEC dbo.spaGetRowID @pRowCompNo, 'mAgent', 1, @RowID OUTPUT
		  SET @wAgentCodeIn = @RowID
	   END

    -- get RowId for mAgentLevel
    SET @vAgentLevelRowReserved = 1 + (SELECT
									 COUNT(*)
							    FROM mAgentLevel
							    WHERE wAgentCodeIn = @wUpLvlAgentCodeIn
								 AND wExpireYearMth = '')
    EXEC dbo.spaGetRowID @pRowCompNo, 'mAgentLevel', @vAgentLevelRowReserved, @vAgentLevelRowID OUTPUT
    SET @vAgentLevelRowID -= @vAgentLevelRowReserved - 1

    -- get RowId for eSettleItemSetlevel
    SET @vSettleSetLevelRowReserved = @vAgentLevelRowReserved
    EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetlevel', @vSettleSetLevelRowReserved, @vSettleSetLevelRowID OUTPUT
    SET @vSettleSetLevelRowID -= @vSettleSetLevelRowReserved - 1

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
		 mAgentLevel v
		 INNER JOIN mAgent m
		 ON m.wAgentCodeIn = v.wLvlAgentCodeIn
    WHERE v.wAgentCodeIn = @wUpLvlAgentCodeIn
	 AND v.wAgentLevel = 1
	 AND v.wExpireYearMth = ''

    SELECT
		 @wViewGrp = m.wViewGrp
    FROM
		 mAgent m
    WHERE m.wAgentCodeIn = @wUpLvlAgentCodeIn

  --  SELECT
		-- @wViewGrp = m.wViewGrp
  --  FROM
		-- mAgentLevel v
		-- INNER JOIN mAgent m
		-- ON m.wAgentCodeIn = v.wLvlAgentCodeIn
  --  WHERE v.wAgentCodeIn = @wUpLvlAgentCodeIn
	 --AND v.wAgentLevel = @wAgentLevel - 1
	 --AND v.wExpireYearMth = ''


    -- get All Level AgentCodeIn, Share Level From Upper Level
    SELECT
		 @wAllLevelAgentCodeIn = ISNULL(wAllLevelAgentCodeIn, ''),
		 @vShareLevel = wShareLevel
    FROM mAgent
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
    SET @wSort1 = dbo.fnFillZero_Opt(@vSort1, 10, 'Y');
    SET @wSort2 = dbo.fnFillZero_Opt(@vSort2, 10, 'Y');
    SET @wSort3 = dbo.fnFillZero_Opt(@vSort3, 10, 'Y');
	
	-- get wLineGrp_CompCName (外團廳名, OP#15729)
	SET @wLineGrp_CompCName = '';
	IF (@wLineGrp != '') BEGIN
		IF (@wType = 'AGENT') BEGIN
			SET @wLineGrp_CompCName = ISNULL((SELECT wCompCName_Agent FROM dbo.mCompanyLineGrp WHERE wExpireYearMth='' AND wLineGrp = @wLineGrp AND wCompNo = @wCompNo), '')
		END
		ELSE IF (@wType = 'AUTH') BEGIN
			SET @wLineGrp_CompCName = ISNULL((SELECT wLineGrp_CompCName FROM dbo.mAgent a WHERE a.wType='AGENT' AND a.wAgentCodeIn = @wUpLvlAgentCodeIn), '')
		END
	END
		
	-----------------------------------------------------------

	IF @wType = 'AGENT' AND @wLineGrp = 'V'
	BEGIN
		IF @wGroupNo NOT LIKE 'V[0-9][0-9][0-9]'
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)'				
				RAISERROR (@pErrMessage, 11, 1)
			END

		IF @wAgentLevel = 2
		BEGIN
			IF @wAgentNo LIKE '%[0-9]%'
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)'				
				RAISERROR (@pErrMessage, 11, 1)
			END            
		END
		ELSE 
		BEGIN
			IF @wAgentNo not LIKE '[A-Z]%[0-9]%'
			BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'資料未能符合要求 - 戶口號碼 (V線組)'				
				RAISERROR (@pErrMessage, 11, 1)
			END  
		END

		IF ISNULL(@wAgentCode_Old, '') = ''
		BEGIN
			SET @pRtnCode = 1
			SET @pErrMessage = N'資料未能符合要求 - 原戶口號碼不正確'			
			RAISERROR (@pErrMessage, 11, 1)
        END 

				/*
		2019-09-12 16:00:14 OP#33553 FEATURE 鉅星V線戶口特別處理 
		1. RoliPad and Rollsmary 開鉅星V線戶口時需要加入檢查, 符合下列其中一個條件需要return error "不能重複於太陽城開戶"
		(A)戶主名稱存在於Rollsmary 外團線以外戶口 戶主 名稱+證件類型+證件編號
		OR
		(B)戶主名稱存在於Rollsmary 外團線以外戶口 戶主 名稱+出生日期
		2. 如出現上面情況需要有log 該戶口資料明細 (sql query)
		上面checking 需要加ON/OFF

		*/

		DECLARE @sOnAgentCreateCheckVLineAccount VARCHAR(1) = 'N',--Check ON/OFF
				@sCntVLineAccount  INT = 0
	
		SELECT @sOnAgentCreateCheckVLineAccount = st.wValue
			FROM RollsMary.dbo.mSysTable st 
			WHERE st.wItemCode = 'ON_AGENT_CREATE_CHECK_V_LINE_ACCOUNT';

		IF ISNULL(@sOnAgentCreateCheckVLineAccount,'') = 'Y'
		BEGIN
			 SELECT @sCntVLineAccount = COUNT(1)
				FROM dbo.mAgent a
				WHERE
					a.wLineGrp NOT IN (select distinct wLineGrp from dbo.mCompanyLineGrp where wExpireYearMth = '' and wLineGrp <> '') 
				AND	a.wStatus IN ('A', 'I') AND  a.wType IN ('AGENT','AUTH') AND
			     (( ISNULL(a.wCName,'') <> '' AND ISNULL(a.wIDType,'') <> '' AND ISNULL(a.wIDNo,'') <> '' AND a.wCName = @wCName AND a.wIDType = @wIDType AND a.wIDNo = @wIDNo) OR   --@wCName 名稱+ @wIDType 證件類型+ @wIDNo證件編號
					( ISNULL(a.wCName,'') <> '' AND  a.wBirthDate IS NOT NULL AND a.wCName = @wCName AND a.wBirthDate = @wBirthDate));
		    IF @sCntVLineAccount > 0
             BEGIN			 

				SET @pRtnCode = 329999
				SET @pErrMessage = N'不能重複於太陽城開戶'
				RAISERROR (@pErrMessage, 11, 1)
			END

	    END
	END

	
	DECLARE @sAuthCheckCount INT,
			@sAgentCheckCount INT,
			@sXmlCheckCount INT

	-- Auth
	SELECT @sAuthCheckCount = COUNT(ma.wAgentCodeIn)
	FROM dbo.mAgent ma
	where 
		ma.wUpLvlAgentCodeIn = CASE WHEN @wType = 'AGENT' THEN @wAgentCodeIn ELSE @wUpLvlAgentCodeIn END
		AND ma.wAgentCodeIn != @wAgentCodeIn
		AND (@wNickName = ma.wCName)
		AND ma.wNickName != ''
			
	-- Agent
	SELECT @sAgentCheckCount = COUNT(ma.wAgentCodeIn) 
	FROM dbo.mAgent ma
	where 
		ma.wAgentCodeIn = CASE WHEN @wType = 'AGENT' THEN @wAgentCodeIn ELSE @wUpLvlAgentCodeIn END
		AND ma.wAgentCodeIn != @wAgentCodeIn
		AND (@wNickName = ma.wCName)
		AND ma.wNickName != ''

	-- 對自己
	SELECT @sXmlCheckCount = CASE WHEN @wNickName = @wCName THEN 1 ELSE 0 END


	IF (ISNULL(@sAuthCheckCount, 0) + ISNULL(@sAgentCheckCount, 0) + ISNULL(@sXmlCheckCount, 0)) > 0
	BEGIN
		SET @pRtnCode = 1;
		SET @pErrMessage = N'暱稱不能與[戶主]或[授權人]或[幕後老闆]或[幕佬 - MD提供] 其中一個名稱相同'
		RAISERROR (@pErrMessage, 11, 1);
	END
      

	--
	   BEGIN TRANSACTION

    INSERT INTO [dbo].[mAgent]
		(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate,
	     wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wOthersIDType, wIDNo, wIDExpireDate, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
	     wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,  wIntroducerRemark,wAllLevelAgentCodeIn,
		 wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuShopping, wAuOther, wAuOtherRemark, wRelateAgentCodeIn,
		 wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt,
		 wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, wShareJoinDate, wIsShareGrp, wShareLevel,
		 wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wCity, wAuthBy, wAuthIdentity,
		 wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display,
		 wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName,
		 wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms ,
		 wSmsTested, wWeibo, wWeChat, wQQ, wFacebook, wSMS_Remark, wWhatsapp, wLine, wOtherSocialMedia,
		 wPostalCode, wCounty, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang,
		 wContactMethod, wHasNameCard, wCrtby, wApprovedby,
		 wCountry, wPassptExpiry, wDtCrt, wDtApproved,
		 wCanBeElite, wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl,
		 wRelation, wRelativeName, wRelativeDepartment,
		 wAgentType, wLevelType, wHoldStoreCashChip, wStoreNegativeAmt, wIVRPwd, wOccupation, wPost, wAssetsReport, wOverseasTimes,
		 wOverseasArea, wOverseasFrequency, wOtherCageCredit, wOtherCage, wOtherCageType, wAgentCreateAmt, wPercentAgent,
		 wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wExpTerminate, wExpAutoTransfer, wEliteMember, wViewGrp, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLineGrp_CompCName)
    VALUES
		(@RowID, @wCompNo, @wCageCodeIn, @wAgentCode, @wSubCode, @wAgentCodeIn, @wCName, @wEName, @wNickName, @wSex, @wBirthDate,
		@wAddress, @wTel, @wTelSMS, @wTelSMS_Roll, @wIDType, @wOthersIDType, @wIDNo, @wIDExpireDate, @wNationality, @wProvince, @wLang1, @wLang2, @wEmail, @wRemark, @wGroupRemark,
		@wWebPassword, @wAgentLevel, @wUpLvlAgentCodeIn, @wIntroducerCodeIn, @wIntroducerCodeIn2, @wIntroducerRemark, @wAllLevelAgentCodeIn,
		@wMemberCardNo, @wAuComm, @wAuStore, @wAuIOU, @wAuRoom, @wAuTicket, @wAuExp, @wAuStoreBook, @wAuShopping, @wAuOther, @wAuOtherRemark, @wRelateAgentCodeIn,
		@wAccountType, @wAccountType1, ISNULL(@wCreateDate,@wUpdDt), @wTerminateDate, @wLineGrp, @wStatus, @wCurAgentCodeIn, @wCurAgentCode, @wType, @wUpdBy, @wUpdDt,
		@wTelSMS_IOU, @wStoreLock, @wStoreNegative, @wSort1, @wSort2, @wSort3, @wShareJoinDate, @wIsShareGrp, @wShareLevel,
		@wStoreAmt, @wStoreNoInt, @wTelSMS_Exp, @wSmsSingleRoom, @wTelOther, @wIntroducerStaff, @wCity, @wAuthBy, @wAuthIdentity,
		@wGroupNo, @wAgentNo, @wAgentCode_Src, @wAgentCode_Old, @wShareGrp, @wAgentCode_Display,
		@wAcctType, @wAppliedBy, @wTitle, @wTitleOther, @wLastName,
		@wFirstName, @wPinyin, @wPhoneOthers, @wPhoneSameAsSms,
		@wSmsTested , @wWeibo, @wWeChat, @wQQ, @wFacebook, @wSMS_Remark, @wWhatsapp, @wLine, @wOtherSocialMedia,
		@wPostalCode, @wCounty, @wStaffReferral, @wSpokenLang, @wSpokenOther, @wWrittenLang,
		@wContactMethod , @wHasNameCard, @wCrtby,
		@wApprovedby, @wCountry, @wPassptExpiry, @wDtCrt, @wDtApproved,
		@wCanBeElite, @wIsInterestedInGoft, @wIsBindingMobileSunApps, @wIsNameCardProvided, @wOverseasVIPExp, @wOverseasVIPExpDtl,
		@wRelation,	@wRelativeName,	@wRelativeDepartment,
		@wAgentType, @wLevelType, @wHoldStoreCashChip, @wStoreNegativeAmt, @wIVRPwd, @wOccupation, @wPost, @wAssetsReport, @wOverseasTimes,
		@wOverseasArea, @wOverseasFrequency, @wOtherCageCredit, @wOtherCage, @wOtherCageType, @wAgentCreateAmt, @wPercentAgent, 
		@wPercentPlayer, @wIsDirectCreditAcc, @wNoIVR,  @wImportRid, @wFormNumber, @wExpTerminate, @wExpAutoTransfer, @wEliteMember, @wViewGrp, @wTelebetCurrCode, @wIsSysTelbPw, @wTelbCashType, @wLineGrp_CompCName)

	
	DECLARE @dExtDataXml XML, @sSnapshotXML	XML;

	SET @dExtDataXml = ( 
		SELECT @wAgentCodeIn AS wAgentCodeIn,
			   @wBindingSunAppTel AS wBindingSunAppTel,
			   1000000.0000 AS wSunAppTransferLimit,
			   'Y' AS wIsSunAppTransfer,
			   @wUpdBy AS wUpdBy, 
			   @wUpdDt AS wUpdDt
			   FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC [spa].[SetAgentExt] @dExtDataXml, 'I', @pRowCompNo, 'N', '',NULL, @pRtnCode, @pErrMessage

	IF (@pRtnCode != 0)
	BEGIN	 
		RAISERROR (@pErrMessage, 11, 1)
	END

	-- 新開戶加入新會籍Snapshot, 當佢轉 尊盈 / 尊悅 再update同月份既Snapshot
	SELECT @sSnapshotXML = (
			SELECT 
				@wAgentCodeIn AS AgentCodeIn,
                @vCurrYearMth AS YearMth,
                'N01' AS AccountType,
                @wUpdDt AS UpdDT,
                'I' AS RecordState
			FOR XML RAW('Record'),
				ROOT('DataSet')
			);

	EXEC SUNERP.spa.SetAgentAccTypeSnapshot @pXML = @sSnapshotXML,                 -- xml
										 @pMainCompNo = @wCompNo,             -- int
										 @pTestMode = 0,               -- int
										 @pNonceToken = NULL,            -- varchar(64)
										 @pErrCode = @pRtnCode OUTPUT, -- int
										 @pErrMsg = @pErrMessage OUTPUT    -- nvarchar(200)

	IF (@pRtnCode != 0)
	BEGIN	 
		RAISERROR (@pErrMessage, 11, 1)
	END

	--OP#20114
	DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()
	IF (@wType = 'AUTH')
	BEGIN 
		IF (@wAuComm = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_COMM' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuIOU = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_IOU' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuRoom = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_ROOM' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuStore = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_STORE' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuShopping = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_SHOPPING' , 'Y' , @wUpdBy , @sNow)
		END
		
		IF (@wAuExp = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_PLACE_EXPENSE_CATE_F' , 'Y' , @wUpdBy , @sNow),
			        ( @wAgentCodeIn , 'AU_SIGNTHE_BILL' , 'Y' , @wUpdBy , @sNow),
			        ( @wAgentCodeIn , 'AU_CHARGED_CAR' , 'Y' , @wUpdBy , @sNow),
			        ( @wAgentCodeIn , 'AU_FREE_CAR' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuTicket = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @wAgentCodeIn , 'AU_TICKET' , 'Y' , @wUpdBy , @sNow),
			        ( @wAgentCodeIn , 'AU_BOAT' , 'Y' , @wUpdBy , @sNow),
			        ( @wAgentCodeIn , 'AU_FLIGHT' , 'Y' , @wUpdBy , @sNow),
			        ( @wAgentCodeIn , 'AU_SHOW_TICKET' , 'Y' , @wUpdBy , @sNow)
		END
	END 

	-- New Logic: 如果申請人身份係戶主的時候, 會自動新增戶主授權人
	if (@wAppliedBy = 'HOLDER') 
	begin
		DECLARE @Auth_RowID BIGINT, @Auth_AgentCodeIn varchar(14)

		BEGIN
		  EXEC dbo.spaGetRowID @pRowCompNo, 'mAgent', 1, @Auth_RowID OUTPUT
		  SET @Auth_AgentCodeIn = @Auth_RowID
	   END

	   INSERT INTO [dbo].[mAgent]
			(RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn, wCName, wEName, wNickName, wSex, wBirthDate,
			wAddress, wTel, wTelSMS, wTelSMS_Roll, wIDType, wOthersIDType, wIDNo, wIDExpireDate, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
			wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,  wIntroducerRemark,wAllLevelAgentCodeIn,
			wMemberCardNo, wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuShopping, wAuOther, wAuOtherRemark, wRelateAgentCodeIn,
			wAccountType, wAccountType1, wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode, wType, wUpdBy, wUpdDt,
			wTelSMS_IOU, wStoreLock, wStoreNegative, wSort1, wSort2, wSort3, wShareJoinDate, wIsShareGrp, wShareLevel,
			wStoreAmt, wStoreNoInt, wTelSMS_Exp, wSmsSingleRoom, wTelOther, wIntroducerStaff, wCity, wAuthBy, wAuthIdentity,
			wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wShareGrp, wAgentCode_Display,
			wAcctType, wAppliedBy, wTitle, wTitleOther, wLastName,
			wFirstName, wPinyin, wPhoneOthers, wPhoneSameAsSms ,
			wSmsTested, wWeibo, wWeChat, wQQ, wFacebook, wSMS_Remark, wWhatsapp, wLine, wOtherSocialMedia,
			wPostalCode, wCounty, wStaffReferral, wSpokenLang, wSpokenOther, wWrittenLang,
			wContactMethod, wHasNameCard, wCrtby, wApprovedby,
			wCountry, wPassptExpiry, wDtCrt, wDtApproved,
			wCanBeElite, wIsInterestedInGoft, wIsBindingMobileSunApps, wIsNameCardProvided, wOverseasVIPExp, wOverseasVIPExpDtl,
			wRelation, wRelativeName, wRelativeDepartment,
			wAgentType, wLevelType, wHoldStoreCashChip, wStoreNegativeAmt, wIVRPwd, wOccupation, wPost, wAssetsReport, wOverseasTimes,
			wOverseasArea, wOverseasFrequency, wOtherCageCredit, wOtherCage, wOtherCageType, wAgentCreateAmt, wPercentAgent,
			wPercentPlayer, wIsDirectCreditAcc, wNoIVR, wImportRid, wFormNumber, wExpTerminate, wExpAutoTransfer, wEliteMember, wViewGrp, wTelebetCurrCode, wIsSysTelbPw, wTelbCashType, wLineGrp_CompCName)
	   select
			RowID = @Auth_RowID, 
			wCompNo = @wCompNo, 
			wCageCodeIn = @wCageCodeIn, 
			wAgentCode = @wAgentCode, 
			wSubCode = @wSubCode, 
			wAgentCodeIn = @Auth_AgentCodeIn, 
			wCName = @wCName, 
			wEName = @wEName, 
			wNickName = '', 
			wSex = @wSex, 
			wBirthDate = @wBirthDate,
			wAddress = '', 
			wTel = @wTel, 
			wTelSMS = '', 
			wTelSMS_Roll = '', 
			wIDType = @wIDType, 
			wOthersIDType = @wOthersIDType, 
			wIDNo = @wIDNo, 
			wIDExpireDate = @wIDExpireDate, 
			wNationality = @wNationality, 
			wProvince = @wProvince, 
			wLang1 = @wLang1, 
			wLang2 = @wLang2, 
			wEmail = @wEmail, 
			wRemark = @wRemark, 
			wGroupRemark = @wGroupRemark,
			wWebPassword = @wWebPassword, 
			wAgentLevel = @wAgentLevel, 
			wUpLvlAgentCodeIn = @wAgentCodeIn, 
			wIntroducerCodeIn = @wIntroducerCodeIn, 
			wIntroducerCodeIn2 = @wIntroducerCodeIn2,  
			wIntroducerRemark = @wIntroducerRemark,
			wAllLevelAgentCodeIn = @wAllLevelAgentCodeIn,
			wMemberCardNo = @wMemberCardNo, 
			wAuComm = @wAuComm, 
			wAuStore = @wAuStore, 
			wAuIOU = @wAuIOU, 
			wAuRoom = @wAuRoom, 
			wAuTicket = @wAuTicket, 
			wAuExp = @wAuExp, 
			wAuStoreBook = @wAuStoreBook, 
			wAuShopping = @wAuShopping, 
			wAuOther = @wAuOther, 
			wAuOtherRemark = @wAuOtherRemark, 
			wRelateAgentCodeIn = @wRelateAgentCodeIn,
			wAccountType = @wAccountType, 
			wAccountType1 = @wAccountType1, 
			wCreateDate = ISNULL(@wCreateDate,@wUpdDt), 
			wTerminateDate = @wTerminateDate, 
			wLineGrp = @wLineGrp, 
			wStatus = @wStatus, 
			wCurAgentCodeIn = @wCurAgentCodeIn, 
			wCurAgentCode = @wCurAgentCode, 
			wType = 'AUTH', 
			wUpdBy = @wUpdBy, 
			wUpdDt = @wUpdDt,
			wTelSMS_IOU = '', 
			wStoreLock = @wStoreLock, 
			wStoreNegative = @wStoreNegative, 
			wSort1 = @wSort1, 
			wSort2 = @wSort2, 
			wSort3 = @wSort3, 
			wShareJoinDate = @wShareJoinDate, 
			wIsShareGrp = @wIsShareGrp, 
			wShareLevel = @wShareLevel,
			wStoreAmt = @wStoreAmt, 
			wStoreNoInt = @wStoreNoInt, 
			wTelSMS_Exp = '', 
			wSmsSingleRoom = @wSmsSingleRoom, 
			wTelOther = @wTelOther, 
			wIntroducerStaff = @wIntroducerStaff, 
			wCity = @wCity, 
			wAuthBy = null, 
			wAuthIdentity = 'OWNER',
			wGroupNo = @wGroupNo, 
			wAgentNo = @wAgentNo, 
			wAgentCode_Src = @wAgentCode_Src, 
			wAgentCode_Old = @wAgentCode_Old, 
			wShareGrp = @wShareGrp, 
			wAgentCode_Display = @wAgentCode_Display,
			wAcctType = null, 
			wAppliedBy = null, 
			wTitle = @wTitle, 
			wTitleOther = @wTitleOther, 
			wLastName = @wLastName,
			wFirstName = @wFirstName, 
			wPinyin = @wPinyin, 
			wPhoneOthers = @wPhoneOthers, 
			wPhoneSameAsSms = @wPhoneSameAsSms,
			wSmsTested = null, 
			wWeibo = @wWeibo, 
			wWeChat = @wWeChat, 
			wQQ = @wQQ, 
			wFacebook = @wFacebook, 
			wSMS_Remark = @wSMS_Remark, 
			wWhatsapp = @wWhatsapp, 
			wLine = @wLine, 
			wOtherSocialMedia = @wOtherSocialMedia,
			wPostalCode = null, 
			wCounty = null, 
			wStaffReferral = @wStaffReferral, 
			wSpokenLang = @wSpokenLang, 
			wSpokenOther = @wSpokenOther, 
			wWrittenLang = null,
			wContactMethod = null, 
			wHasNameCard = @wHasNameCard, 
			wCrtby = @wCrtby, 
			wApprovedby = @wApprovedby,
			wCountry = null, 
			wPassptExpiry = @wPassptExpiry, 
			wDtCrt = @wDtCrt, 
			wDtApproved = @wDtApproved,
			wCanBeElite = @wCanBeElite, 
			wIsInterestedInGoft = @wIsInterestedInGoft, 
			wIsBindingMobileSunApps = null, 
			wIsNameCardProvided = null, 
			wOverseasVIPExp = @wOverseasVIPExp, 
			wOverseasVIPExpDtl = @wOverseasVIPExpDtl,
			wRelation = @wRelation, 
			wRelativeName = @wRelativeName, 
			wRelativeDepartment = @wRelativeDepartment,
			wAgentType = @wAgentType, 
			wLevelType = @wLevelType, 
			wHoldStoreCashChip = @wHoldStoreCashChip, 
			wStoreNegativeAmt = @wStoreNegativeAmt, 
			wIVRPwd = @wIVRPwd, 
			wOccupation = null, 
			wPost = null, 
			wAssetsReport = null, 
			wOverseasTimes = @wOverseasTimes,
			wOverseasArea = @wOverseasArea, 
			wOverseasFrequency = @wOverseasFrequency, 
			wOtherCageCredit = @wOtherCageCredit, 
			wOtherCage = @wOtherCage, 
			wOtherCageType = @wOtherCageType, 
			wAgentCreateAmt = null, 
			wPercentAgent = @wPercentAgent,
			wPercentPlayer = @wPercentPlayer, 
			wIsDirectCreditAcc = null, 
			wNoIVR = @wNoIVR, 
			wImportRid = @wImportRid, 
			wFormNumber = @wFormNumber, 
			wExpTerminate = @wExpTerminate, 
			wExpAutoTransfer = @wExpAutoTransfer, 
			wEliteMember = @wEliteMember, 
			wViewGrp = @wViewGrp, 
			wTelebetCurrCode = null, 
			wIsSysTelbPw = @wIsSysTelbPw, 
			wTelbCashType = @wTelbCashType,
			wLineGrp_CompCName = @wLineGrp_CompCName

		-----------------------------------------------------------------------------------------------

		DECLARE @dAuthExtDataXml XML;

		SET @dAuthExtDataXml = ( 
			SELECT @Auth_AgentCodeIn AS wAgentCodeIn,
				   @wBindingSunAppTel AS wBindingSunAppTel,
				   1000000.0000 AS wSunAppTransferLimit,
				   'Y' AS wIsSunAppTransfer,
				   @wUpdBy AS wUpdBy, 
				   @wUpdDt AS wUpdDt
				   FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC [spa].[SetAgentExt] @dAuthExtDataXml, 'I', @pRowCompNo, 'N', '',NULL, @pRtnCode, @pErrMessage
		--OP#20114
		IF (@wAuComm = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_COMM' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuIOU = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_IOU' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuRoom = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_ROOM' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuStore = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_STORE' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuShopping = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_SHOPPING' , 'Y' , @wUpdBy , @sNow)
		END
		
		IF (@wAuExp = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_PLACE_EXPENSE_CATE_F' , 'Y' , @wUpdBy , @sNow),
					( @Auth_AgentCodeIn , 'AU_SIGNTHE_BILL' , 'Y' , @wUpdBy , @sNow),
					( @Auth_AgentCodeIn , 'AU_CHARGED_CAR' , 'Y' , @wUpdBy , @sNow),
					( @Auth_AgentCodeIn , 'AU_FREE_CAR' , 'Y' , @wUpdBy , @sNow)
		END
		IF (@wAuTicket = 'Y')
		BEGIN
			INSERT INTO dbo.mAgentAuthAccess ( wAgentCodeIn, wAuTypeCode, wValue, wUpdBy, wUpdDt)
			VALUES  ( @Auth_AgentCodeIn , 'AU_TICKET' , 'Y' , @wUpdBy , @sNow),
					( @Auth_AgentCodeIn , 'AU_BOAT' , 'Y' , @wUpdBy , @sNow),
					( @Auth_AgentCodeIn , 'AU_FLIGHT' , 'Y' , @wUpdBy , @sNow),
					( @Auth_AgentCodeIn , 'AU_SHOW_TICKET' , 'Y' , @wUpdBy , @sNow)
		END

		IF (@pRtnCode != 0)
		BEGIN
			RAISERROR (@pErrMessage, 11, 1)
		end

		/* Move to sp [spa].[SynRecToOtherParties] 
		------------------------------------------------------------------------------------------------
		declare @zSyncUOUrl nvarchar(3000)		
		declare @zSyncRefRowID bigint
		declare @zErrCode int
		declare @zErrMsg  nvarchar(200)
		declare	@zApiName				AS varchar(50) = 'UOAppAgent',				
				@zDataXml				AS xml,								
				@zDataStr				AS nvarchar(max) = ''

		--set @zSyncUOUrl = N'http://10.200.63.11/account.php?r=CustomerData/CustomerInformation'
		SET @zSyncUOUrl = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_UOAPP_URL'), '') + 'CustomerData/CustomerInformation';		
		set @zErrCode =0
		set @zErrMsg =''
		SET @zSyncRefRowID = @Auth_RowID

		-- Sync To UOApp
		SET @zDataXml = (Select 
							m.wAgentCodeIn as acsid,
							m.wType as AgentType,
							m.wAgentCode as AgentCode,
							'' AS CardNo,
							m.wCName as AgentCName,
							m.wEName AS AgentEName,
							convert(varchar(1), m.wSex) AS Sex,
							m.wNationality AS Nationality,
							'' AS AccountTypeName,
							CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS BirthDate,
							'' AS Tel,
							m.wIDNo AS IdCardNo,
							m.wIDType AS IdCardType,
							'I' AS ActionType,
							CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END AS Status
							FROM 
							dbo.mAgent m
							where 
							m.RowID=@zSyncRefRowID  FOR XML PATH ('agent')
						)
		SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)
		EXEC [spa].[WriteApiLog] 
						@pCompNo = @wCompNo,
						@pApiName = @zApiName,
						@pQueryStr = @zSyncUOUrl,
						@pPostData = @zDataStr,
						@pTranType = 'O',
						@pSrc = 'Rollex',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @zSyncRefRowID,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @zErrCode OUTPUT,
						@pErrMsg = @zErrMsg OUTPUT

		-- Boss Tel
		;WITH cteLineGrpOutside AS (
		SELECT 
    		wLineGrp
		FROM
    		mCompanyLineGrp clg
		WHERE
    		clg.wExpireYearMth = '' and wLineGrp != ''
		GROUP BY
    		wLIneGrp
		), cteBossAndOwnerTel AS (
			SELECT
    			a.wAgentCodeIn,
    			wBossTel = isnull((
    				SELECT STUFF((
					SELECT ',' + ISNULL(mae.wBindingSunAppTel, '')
    				FROM dbo.mAgent WITH(NOLOCK)
					INNER JOIN dbo.mAgentExt mae
						ON mae.wAgentCodeIn = mAgent.wAgentCodeIn
        			WHERE wType = 'AUTH' AND wAuthIdentity IN ('BOSS','OWNER') AND wStatus='A' AND wAgentCode=a.wAgentCode
					FOR XML PATH(''), TYPE).value('.', 'NVARCHAR(MAX)'), 1, 1, '')
				),'')
			FROM 
				dbo.mAgent a WITH (NOLOCK)
			LEFT JOIN
    			cteLineGrpOutside lgo ON a.wLineGrp = lgo.wLineGrp
			WHERE 
				(a.wType = 'AGENT') AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp != 'Y')
			AND
    			lgo.wLineGrp IS NULL
		) ,cteView 
		AS(
			SELECT  
					a.RowID, a.wAgentCodeIn, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wEName, a.wSex, a.wNationality, 
					a.wBirthDate, a.wIDType, a.wIDNo, a.wStatus, a.wType, a.wUpdDt, a.wTel, ISNULL(ac.wCardNo, '') AS wCardNo, ISNULL(ct.wCapitalAmt, 0) AS wCapitalAmt,
					a.wAccountType,
					ISNULL(mLookUp.wTitle, N'') as wAccountTypeName,
					a.wLineGrp, wViewGrp = ISNULL(a.wViewGrp, ''),
					isnull(aBoss.wBossTel,'') as wBossTel
			FROM    dbo.mAgent AS a LEFT OUTER JOIN
					dbo.eCreditTran AS ct ON ct.wStatus = 'O' AND ct.wCapitalAmt > 0 AND 
					ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
					dbo.mAgentCard AS ac ON a.wAgentCodeIn = ac.wAgentCodeIn AND ac.wStatus = 'A' AND ac.wType = 3
			LEFT JOIN
				cteBossAndOwnerTel aBoss ON a.wAgentCodeIn = aBoss.wAgentCodeIn
			LEFT JOIN
				mLookUp on mLookUp.wCode = a.wAccountType
			WHERE          (a.wType IN ('AGENT', 'AUTH')) AND (a.wAgentLevel >= 2) AND (a.wIsShareGrp <> 'Y') AND mLookUp.wType = 'AGENT_ACCT_TYPE'
		)
   		SELECT TOP 1 RowID, wAgentCodeIn, wAgentCode, wAgentCode_Old, wCName, wEName, wSex, wNationality, wBirthDate, wIDType, wIDNo, wStatus, wType, wUpdDt, wTel, wCardNo, wCapitalAmt
			,wAccountType, wAccountTypeName, wLineGrp, wViewGrp, wBossTel
		INTO #uoApp_Agent
		FROM cteView 
		WHERE 
			(wAgentCode = @wAgentCode AND wStatus = 'A' AND wType = 'AGENT') 
		ORDER BY wAgentCode;

		IF (SELECT COUNT(*) FROM #uoApp_Agent) > 0 BEGIN
			SET @zDataStr = ''

			-- Sync To UOApp
			SET @zDataXml = (Select 
								m.wAgentCodeIn as acsid,
								m.wType as AgentType,
								m.wAgentCode as AgentCode,
								m.wCardNo AS CardNo,
								m.wCName as AgentCName,
								m.wEName AS AgentEName,
								convert(varchar(1), m.wSex) AS Sex,
								m.wNationality AS Nationality,
								m.wAccountTypeName AS AccountTypeName,
								CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS BirthDate,
								CASE WHEN m.wLineGrp IN ('V', 'U', 'Q') OR m.wViewGrp IN ('JO') THEN '' ELSE m.wBossTel END AS Tel,
								m.wIDNo AS IdCardNo,
								m.wIDType AS IdCardType,
								'U' AS ActionType,
								CASE WHEN m.wStatus = 'A' THEN 'A' ELSE 'D' END AS Status,
								CASE WHEN m.wCapitalAmt > 0 THEN 'Y' ELSE 'N' END AS IsShareHolder
								FROM 
								#uoApp_Agent m
								FOR XML PATH ('agent')
							)
			SET @zDataStr= dbo.fn_XmlToJson(@zDataXml)
			EXEC [spa].[WriteApiLog] 
							@pCompNo = @wCompNo,
							@pApiName = @zApiName,
							@pQueryStr = @zSyncUOUrl,
							@pPostData = @zDataStr,
							@pTranType = 'O',
							@pSrc = 'Rollex',
							@pResponse = '',
							@pFailCnt = 0,
							@pReferRID = @zSyncRefRowID,
							@pStatus = 'O',
							@pActionDt = NULL,
							@pType = '',
							@pRtnCode = @zErrCode OUTPUT,
							@pErrMsg = @zErrMsg OUTPUT
        END

		-- Insert mAgent to Smartsoft Push API
		SET @zDataXml = NULL
		SET @zDataStr = NULL
		SELECT @zDataXml=
			(SELECT @pRowCompNo		AS pCompMainNo,
					'mAgent'		AS pTableName,
					@zSyncRefRowID	AS pRowId,
					'I'				AS pActionType,
					@wLineGrp		AS pAgentLineGrp,
					'DEFAULT'		AS pSyncType,
					0				AS pIsPostNow
			FOR XML RAW('Record'), ROOT('DataSet'))

		EXEC [spa].[SetQueProcs] 'SYOTHGRP', @zDataXml,@zErrCode OUTPUT, @zErrMsg OUTPUT
		*/
		------------------------------------------------------------------------------------------------
		
		-- For Holder Auth (OP#5357)
		--Insert eUsrSMSTel 
		CREATE TABLE #sTmpTel_Auth  (
			RowID INT IDENTITY(1,1),
			RefRowNum INT DEFAULT 0,
			item NVARCHAR(100),
			wDailCode INT DEFAULT 0,
			wTel VARCHAR(200),
			wCountryCode CHAR(3)
		)

		CREATE TABLE #TmpmAgent_Auth(
			RowNum INT IDENTITY(1,1),
			wType VARCHAR(30),
			wAgentCodeIn VARCHAR(14),
			wTel VARCHAR(500)
			,wReferrerProfileRID BIGINT
		)
		CREATE NONCLUSTERED INDEX PI_Temp ON #TmpmAgent_Auth (wType, wAgentCodeIn, wTel)

		IF ((@wTel IS NOT NULL OR @wTel <> '') AND @wTel LIKE '%[^a-zA-z]%')
		BEGIN
			INSERT INTO #TmpmAgent_Auth (wType, wAgentCodeIn, wTel, wReferrerProfileRID)
			VALUES('WTEL', @Auth_AgentCodeIn, @wTel, @wReferrerProfileRID)
		END

		INSERT INTO #sTmpTel_Auth (RefRowNum, item)
		SELECT a.RowNum, REPLACE(REPLACE(a.wTel,'-',''), ' ', '') FROM #TmpmAgent_Auth a WHERE a.wTel NOT LIKE '%,%'

		-- loop and records containing comma
		DECLARE @RowNum_Auth INT, @wTel_SMS_Auth VARCHAR(500)
		DECLARE curAgent CURSOR FOR 
			SELECT a.RowNum, a.wTel FROM #TmpmAgent_Auth a WHERE a.wTel LIKE '%,%' ORDER BY a.RowNum
		OPEN curAgent
		FETCH NEXT FROM curAgent 
		INTO @RowNum_Auth, @wTel_SMS_Auth

		WHILE @@FETCH_STATUS = 0
		BEGIN
			INSERT INTO #sTmpTel_Auth (RefRowNum, item)
			SELECT @RowNum_Auth, b.item FROM dbo.fnSplit(@wTel_SMS_Auth, ',') AS b WHERE b.item != '' GROUP BY b.item
    
			FETCH NEXT FROM curAgent 
			INTO @RowNum_Auth, @wTel_SMS_Auth
		END
		CLOSE curAgent
		DEALLOCATE curAgent

		UPDATE
			tel
		SET
			wDailCode = c.wDialCode
			,wTel = REPLACE(tel.item,CONCAT('+' , c.wDialCode),'')
			,tel.wCountryCode = c.wCountryCode
		FROM 
			#sTmpTel_Auth tel
		LEFT JOIN
			dbo.mCountry c ON RIGHT(LEFT(item, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
		WHERE
			c.wCountryCode IS NOT NULL AND ITEM NOT LIKE '%[^0-9/+]%'

		DECLARE @sMapping_Auth TABLE ( wType varchar(20), wSMSGrp varchar(30))

		INSERT INTO @sMapping_Auth		
		SELECT 'WTEL' AS wType , 'TEL_GRP_TEL' AS wSMSGrp
		UNION
		SELECT 'WTELOTHER' AS wType , 'TEL_GRP_OTHERS' AS wSMSGrp

		DECLARE @sCnt_Auth int
		DECLARE @sFlag_Auth  int
		SET @sFlag_Auth = 1

		SELECT 
			@sCnt_Auth = COUNT(1)
		FROM 
			#TmpmAgent_Auth a 
		INNER JOIN
			#sTmpTel_Auth tel ON a.RowNum = tel.RefRowNum 
		INNER JOIN
			@sMapping_Auth Map ON a.wType = Map.wType
		WHERE  wDailCode != 0
		AND LEN(tel.wTel) < 14

		DECLARE @SMSTelRowID_Auth BIGINT = '10000000010000'

		EXEC spa.GetRowId @wCompNo, 'eUsrSMSTel', @SMSTelRowID_Auth OUTPUT

		-- INSERT Records from this Result set
		INSERT INTO dbo.eUsrSMSTel
		(
			RowID
			,wAgentCodeIn
			,wCustomerRid
			,wType
			,wUserLineGrp
			,wDialCode
			,wTel
			,wSMSGrp
			,wManageLvlAgentCodeIn
			,wCountryCode
			--,wReferrerProfileRID
		)
		SELECT 
			@SMSTelRowID_Auth + ROW_NUMBER() OVER (ORDER BY RowID) - 1,wAgentCodeIn,NULL AS wCustomerRid, 'AUTH' AS wType, NULL AS wUserLineGrp,wDailCode,tel.wTel,Map.wSMSGrp,NULL,tel.wCountryCode--, a.wReferrerProfileRID
		FROM 
			#TmpmAgent_Auth a 
		INNER JOIN
			#sTmpTel_Auth tel ON a.RowNum = tel.RefRowNum 
		INNER JOIN
			@sMapping_Auth Map ON a.wType = Map.wType
		WHERE  wDailCode != 0
		AND LEN(tel.wTel) < 14
		ORDER BY
			a.RowNum

		while (@sFlag_Auth <= (@sCnt_Auth-1))
		BEGIN
			EXEC spa.GetRowId @wCompNo, 'eUsrSMSTel', @SMSTelRowID_Auth OUTPUT
			SET @sFlag_Auth = @sFlag_Auth + 1
		END


		DROP TABLE #TmpmAgent_Auth
		--DROP TABLE #sResult
		DROP TABLE #sTmpTel_Auth

	end


	--Insert eUsrSMSTel 
	CREATE TABLE #sTmpTel  (
		RowID INT IDENTITY(1,1),
		RefRowNum INT DEFAULT 0,
		item NVARCHAR(100),
		wDailCode INT DEFAULT 0,
		wTel VARCHAR(200),
		wCountryCode CHAR(3)
	)

	--CREATE TABLE #sResult(
	--	RowID	BIGINT
	--	,wAgentCodeIn varchar(14)
	--	,wCustomerRid BIGINT
	--	,wType varchar(10)
	--	,wUserLineGrp NVARCHAR(20)
	--	,wDialCode varchar(5)
	--	,wTel varchar(20)
	--	,wSMSGrp varchar(50)
	--)

	CREATE TABLE #TmpmAgent(
		RowNum INT IDENTITY(1,1),
		wType VARCHAR(30),
		wAgentCodeIn VARCHAR(14),
		wTel VARCHAR(500)
	)  

	CREATE NONCLUSTERED INDEX PI_Temp ON #TmpmAgent
	  (wType, wAgentCodeIn, wTel)

	--DECLARE @sRuningNum INT = 1, @sRecordCnt INT = 0,@sTelLst VARCHAR(200) = '', @sTelRuningNum INT = 1, @sTelRecordCnt INT = 0,@sDialCode VARCHAR(5), @sTel VARCHAR(20), @sRowID BIGINT

	--wTel (TEL_GRP_TEL)
	IF ((@wTel IS NOT NULL OR @wTel <> '') AND @wTel LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WTEL', @wAgentCodeIn, @wTel)
	END

	--wTelSMS
	IF ((@wTelSMS IS NOT NULL OR @wTelSMS <> '') AND @wTelSMS LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WTELSMS', @wAgentCodeIn, @wTelSMS)
	END
	--wTelSMS_Roll
	IF ((@wTelSMS_Roll IS NOT NULL OR @wTelSMS_Roll <> '') AND @wTelSMS_Roll LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WTELSMSROLL', @wAgentCodeIn, @wTelSMS_Roll)
	END
	--wTelSMS_IOU
	IF ((@wTelSMS_IOU IS NOT NULL OR @wTelSMS_IOU <> '') AND @wTelSMS_IOU LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WTELSMSIOU', @wAgentCodeIn, @wTelSMS_IOU)
	END
	--wTelSMS_Exp
	IF ((@wTelSMS_Exp IS NOT NULL OR @wTelSMS_Exp <> '') AND @wTelSMS_Exp LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WTELSMSEXP', @wAgentCodeIn, @wTelSMS_Exp)
	END

	--wTelOther (TEL_GRP_OTHERS)
	IF ((@wTelOther IS NOT NULL OR @wTelOther <> '') AND @wTelOther LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WTELOTHER', @wAgentCodeIn, @wTelOther)
	END

	IF ((@wBindingSunAppTel IS NOT NULL OR @wBindingSunAppTel <> '') AND @wBindingSunAppTel LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpmAgent (wType, wAgentCodeIn, wTel)
		VALUES('WBINDINGSUNAPP', @wAgentCodeIn, @wBindingSunAppTel)
	END

	INSERT INTO #sTmpTel (RefRowNum, item)
	SELECT a.RowNum, REPLACE(REPLACE(a.wTel,'-',''), ' ', '') FROM #TmpmAgent a WHERE a.wTel NOT LIKE '%,%'

	-- loop and records containing comma
	DECLARE @RowNum INT, @wTel_SMS VARCHAR(500)
	DECLARE curAgent CURSOR FOR 
		SELECT a.RowNum, a.wTel FROM #TmpmAgent a WHERE a.wTel LIKE '%,%' ORDER BY a.RowNum
	OPEN curAgent
	FETCH NEXT FROM curAgent 
	INTO @RowNum, @wTel_SMS

	WHILE @@FETCH_STATUS = 0
	BEGIN
		INSERT INTO #sTmpTel (RefRowNum, item)
		SELECT @RowNum, b.item FROM dbo.fnSplit(@wTel_SMS, ',') AS b WHERE b.item != '' GROUP BY b.item
    
		FETCH NEXT FROM curAgent 
		INTO @RowNum, @wTel_SMS
	END
	CLOSE curAgent
	DEALLOCATE curAgent

	UPDATE
		tel
	SET
		wDailCode = c.wDialCode
		,wTel = REPLACE(tel.item,CONCAT('+' , c.wDialCode),'')
		,wCountryCode = c.wCountryCode
	FROM 
		#sTmpTel tel
	LEFT JOIN
		dbo.mCountry c ON RIGHT(LEFT(item, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
	WHERE
		c.wCountryCode IS NOT NULL AND ITEM NOT LIKE '%[^0-9/+]%'

	-- if wDialCode Still 0, means invalid format
	--SELECT wMessage = N'FAIL TO CONVERT', * FROM #sTmpTel WHERE wDailCode = 0

	DECLARE @sMapping TABLE ( wType varchar(20), wSMSGrp varchar(30))

	INSERT INTO @sMapping
	SELECT 'WTELSMS' AS wType ,'SMS_GRP_ACCOUNT' AS wSMSGrp
	UNION
	SELECT 'WTELSMS' AS wType , 'SMS_GRP_COMMISSION' AS wSMSGrp
	UNION
	SELECT 'WTELSMS' AS wType , 'SMS_GRP_OTHER' AS wSMSGrp
	UNION
	SELECT 'WTELSMS' AS wType , 'SMS_GRP_PROMO' AS wSMSGrp
	UNION
	SELECT 'WTELSMS' AS wType , 'SMS_GRP_STORE' AS wSMSGrp
	UNION
	SELECT 'WTELSMS' AS wType , 'SMS_GRP_TELEBET' AS wSMSGrp
	UNION
	SELECT 'WTELSMSROLL' AS wType , 'SMS_GRP_ROLLING' AS wSMSGrp
	UNION
	SELECT 'WTELSMSIOU' AS wType , 'SMS_GRP_IOU' AS wSMSGrp
	UNION
	SELECT 'WTELSMSEXP' AS wType , 'SMS_GRP_EXPENSE' AS wSMSGrp
	UNION
	SELECT 'WTELSMSEXP' AS wType , 'SMS_GRP_BOOKING' AS wSMSGrp
	-- For IVR (OP#5357)
	UNION
	SELECT 'WTEL' AS wType , 'TEL_GRP_TEL' AS wSMSGrp
	UNION
	SELECT 'WTELOTHER' AS wType , 'TEL_GRP_OTHERS' AS wSMSGrp

	DECLARE @sOutputType TABLE (wOutputType VARCHAR(10))
	
	INSERT INTO @sOutputType
	(
	    wOutputType
	)
	SELECT 'SMS_UO'
	UNION 
	SELECT 'APP_UO'
	UNION
	SELECT 'SMS_SC'

	DECLARE @sCnt int
	DECLARE @sFlag  int
	SET @sFlag = 1

	SELECT 
		@sCnt = COUNT(1)
	FROM 
		#TmpmAgent a 
	INNER JOIN
		#sTmpTel tel ON a.RowNum = tel.RefRowNum 
	INNER JOIN
		@sMapping Map ON a.wType = Map.wType
	WHERE  wDailCode != 0
	AND LEN(tel.wTel) < 14

	DECLARE @SMSTelRowID BIGINT = '10000000010000'

	/*
	EXEC spa.GetRowId @wCompNo, 'eUsrSMSTel', @SMSTelRowID OUTPUT

	-- INSERT Records from this Result set
	INSERT INTO dbo.eUsrSMSTel
	(
		RowID
		,wAgentCodeIn
		,wCustomerRid
		,wType
		,wUserLineGrp
		,wDialCode
		,wTel
		,wSMSGrp
		,wManageLvlAgentCodeIn
		,wCountryCode
		,wSunBinding
	)
	SELECT 
		@SMSTelRowID + ROW_NUMBER() OVER (ORDER BY RowID) - 1,a.wAgentCodeIn,NULL AS wCustomerRid, @wType AS wType, NULL AS wUserLineGrp,wDailCode,tel.wTel,Map.wSMSGrp,NULL,tel.wCountryCode,
		CASE WHEN ISNULL(sb.wTel,'') <> '' AND Map.wSMSGrp = 'TEL_GRP_TEL' THEN 'Y' ELSE 'N' END
	FROM 
		#TmpmAgent a 
	INNER JOIN
		#sTmpTel tel ON a.RowNum = tel.RefRowNum 
	INNER JOIN
		@sMapping Map ON a.wType = Map.wType
	LEFT JOIN #TmpmAgent sb ON sb.wTel = a.wTel AND sb.wType = 'WBINDINGSUNAPP'
	WHERE  wDailCode != 0
	AND LEN(tel.wTel) < 14
	ORDER BY
		a.RowNum

	while (@sFlag <= (@sCnt-1))
	BEGIN
		EXEC spa.GetRowId @wCompNo, 'eUsrSMSTel', @SMSTelRowID OUTPUT
		SET @sFlag = @sFlag + 1
	END
	*/
	SELECT RowID
		,wAgentCodeIn
		,wCustomerRid
		,wType
		,wUserLineGrp
		,wDialCode
		,wTel
		,wSMSGrp
		,wManageLvlAgentCodeIn
		,wCountryCode
		,wSunBinding
		,wUpdBy
		,wUpdDt
		,wStatus
	INTO #tmpUsrSMSTel
	FROM dbo.eUsrSMSTel AS eust
	WHERE 1 <> 1

	INSERT INTO #tmpUsrSMSTel
	(
		RowID
		,wAgentCodeIn
		,wCustomerRid
		,wType
		,wUserLineGrp
		,wDialCode
		,wTel
		,wSMSGrp
		,wManageLvlAgentCodeIn
		,wCountryCode
		,wSunBinding
		,wUpdBy
		,wUpdDt
		,wStatus
	)
	SELECT 
		0,a.wAgentCodeIn,NULL AS wCustomerRid, @wType AS wType, NULL AS wUserLineGrp,wDailCode,tel.wTel,Map.wSMSGrp,NULL,tel.wCountryCode,
		CASE WHEN ISNULL(sb.wTel,'') <> '' AND Map.wSMSGrp = 'TEL_GRP_TEL' THEN 'N' ELSE 'Y' END, @wUpdBy, @wUpdDt, 'A'
	FROM 
		#TmpmAgent a 
	INNER JOIN
		#sTmpTel tel ON a.RowNum = tel.RefRowNum 
	INNER JOIN
		@sMapping Map ON a.wType = Map.wType
	LEFT JOIN #TmpmAgent sb ON sb.wTel = a.wTel AND sb.wType = 'WBINDINGSUNAPP'
	WHERE  wDailCode != 0
	AND LEN(tel.wTel) < 14
	ORDER BY
		a.RowNum

	DECLARE @sUsrSMSTelXml XML

	SET @sUsrSMSTelXml = (
		SELECT 0 AS RowID, 'I' AS RecordState
			,wAgentCodeIn
			,wCustomerRid
			,wType
			,wUserLineGrp
			,wDialCode
			,wTel
			,wSMSGrp
			,wManageLvlAgentCodeIn
			,wCountryCode
			,wSunBinding
			,wUpdBy
			,wUpdDt
			,wStatus
		FROM #tmpUsrSMSTel
		FOR XML RAW('Record'), ROOT('DataSet'))

	DECLARE @pErrCode INT,
	        @pErrMsg NVARCHAR(200);
	EXEC spa.SetUsrSMSTel @pXML = @sUsrSMSTelXml,                 -- xml
	                      @pMainCompNo = @pRowCompNo,             -- int
	                      @pNonceToken = '',            -- varchar(64)
	                      @pErrCode = @pErrCode OUTPUT, -- int
	                      @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
	                      @pRtnTable = 'N'               -- char(1)

	SELECT
	    RowID,
	    wSMSGrp,
	    wAgentCodeIn,
	    wCustomerRid,
	    wOutputType,
	    wStatus,
	    wUpdBy,
	    wUpdDt
	INTO #tmpUsrSMSGrpSet
	FROM dbo.eUsrSMSGroupSet
	WHERE 1 <> 1

	INSERT INTO #tmpUsrSMSGrpSet
	(
	    RowID,
	    wSMSGrp,
	    wAgentCodeIn,
	    wCustomerRid,
	    wOutputType,
	    wStatus,
	    wUpdBy,
	    wUpdDt
	)
	SELECT 0, sm.wSMSGrp, @wAgentCodeIn, NULL , sot.wOutputType, (CASE WHEN sot.wOutputType = 'SMS_SC' THEN 'T' ELSE 'A' END), @wUpdBy, @wUpdDt
	FROM @sMapping AS sm
	LEFT JOIN @sOutputType AS sot ON 1 = 1
	WHERE sm.wSMSGrp LIKE '%SMS_GRP_%'

	DECLARE @sUsrSMSGrpSetXml XML

	SET @sUsrSMSGrpSetXml = (
		SELECT 0 AS RowID, 'I' AS RecordState,
			wSMSGrp,
			wAgentCodeIn,
			wCustomerRid,
			wOutputType,
			wStatus,
			wUpdBy,
			wUpdDt
		FROM #tmpUsrSMSGrpSet
		FOR XML RAW('Record'), ROOT('DataSet'))

	EXEC spa.SetUsrSMSGroupSet @pXML = @sUsrSMSGrpSetXml,                 -- xml
	                           @pMainCompNo = @pRowCompNo,             -- int
	                           @pNonceToken = '',            -- varchar(64)
	                           @pErrCode = @pErrCode OUTPUT, -- int
	                           @pErrMsg = @pErrMsg OUTPUT,   -- nvarchar(200)
	                           @pRtnTable = 'N'               -- char(1)


	/* Move to sp [spa].[SynRecToOtherParties] 
	--Sync to SUNAPP Setting-------------------------------------------------------
	declare @zSyncSUNUrl nvarchar(3000),
			@zApiName_SUN			AS varchar(50) = 'SUNAppAgent',
			@zDataXml_SUN			AS XML,
			@zDataStr_SUN			AS nvarchar(max) = '',
			@zErrCode_SUN			AS INT,
			@zErrMsg_SUN			AS NVARCHAR(200)

	SET @zSyncSUNUrl = ISNULL((SELECT wValue FROM dbo.mSysTable WHERE wItemCode = 'SUNAPP_URL'), '');
	-------------------------------------------------------------------------------

	--Sync to SUNAPP--------------------------------------------------------------------------------------------------------------
	CREATE TABLE #TmpSunAppTel(
		RowNum INT IDENTITY(1,1),
		wAgentCodeIn VARCHAR(14),
		wTel VARCHAR(500)
	)  
	CREATE NONCLUSTERED INDEX PI_Temp ON #TmpSunAppTel (wAgentCodeIn, wTel)

	CREATE TABLE #sTmpBindingTel  (
		RowID INT IDENTITY(1,1),
		RefRowNum INT DEFAULT 0,
		item NVARCHAR(100),
		wDailCode INT DEFAULT 0,
		wTel VARCHAR(200),
	)

	IF ((@wBindingSunAppTel IS NOT NULL OR @wBindingSunAppTel <> '') AND @wBindingSunAppTel LIKE '%[^a-zA-z]%')
	BEGIN
		INSERT INTO #TmpSunAppTel (wAgentCodeIn, wTel)
		VALUES(@wAgentCodeIn, @wBindingSunAppTel)
	END

	INSERT INTO #sTmpBindingTel (RefRowNum, item)
	SELECT a.RowNum, REPLACE(REPLACE(a.wTel,'-',''), ' ', '') FROM #TmpmAgent a WHERE a.wTel NOT LIKE '%,%'

	-- loop and records containing comma
	DECLARE @RowNum_SunApp INT, @wTel_SMS_SunApp VARCHAR(500)
	DECLARE curAgent CURSOR FOR 
		SELECT a.RowNum, a.wTel FROM #TmpSunAppTel a WHERE a.wTel LIKE '%,%' ORDER BY a.RowNum
	OPEN curAgent
	FETCH NEXT FROM curAgent 
	INTO @RowNum_SunApp, @wTel_SMS_SunApp

	WHILE @@FETCH_STATUS = 0
	BEGIN
		INSERT INTO #sTmpBindingTel (RefRowNum, item)
		SELECT @RowNum_SunApp, b.item FROM dbo.fnSplit(@wTel_SMS_SunApp, ',') AS b WHERE b.item != '' GROUP BY b.item
    
		FETCH NEXT FROM curAgent 
		INTO @RowNum_SunApp, @wTel_SMS_SunApp
	END
	CLOSE curAgent
	DEALLOCATE curAgent

	UPDATE
		tel
	SET
		wDailCode = c.wDialCode
		,wTel = REPLACE(tel.item,CONCAT('+' , c.wDialCode),'')
	FROM 
		#sTmpBindingTel tel
	LEFT JOIN
		dbo.mCountry c ON RIGHT(LEFT(item, LEN(c.wdialCode)+1), LEN(c.wdialCode)) = CAST(c.wDialCode AS VARCHAR(10))
	WHERE
		c.wCountryCode IS NOT NULL AND ITEM NOT LIKE '%[^0-9/+]%'

	;WITH cteTel AS (
		SELECT wDailCode AS wDialCode,tel.wTel AS wTel
		FROM 
			#TmpSunAppTel a 
		INNER JOIN
			#sTmpBindingTel tel ON a.RowNum = tel.RefRowNum 
		WHERE  wDailCode != 0
			AND LEN(tel.wTel) < 14
			AND a.wAgentCodeIn = @RowID
	)
	SELECT * INTO #tmpTelLst FROM cteTel

	SET @zDataXml_SUN = (SELECT 
							'create' AS [action],
							m.wAgentCodeIn as acsid,
							m.wType as agent_type,
							m.wAgentCodeIn as agent_code_in,
							m.wAgentCode_Old as old_agent_code,
							m.wAgentCode as agent_code,
							m.wCName as agent_cn_name,
							m.wEName AS agent_en_name,
							convert(varchar(1), m.wSex) AS sex,
							ISNULL(mlu.wTitle,'') AS account_type_name,
							m.wNationality AS nationality,
							CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS birth_date,
							m.wIDNo AS id_card_no,
							m.wIDType AS id_card_type,
							'I' AS action_type,
							(SELECT  CAST(t.wDialCode AS VARCHAR(10)) + ',' 
								FROM 
									(SELECT e.wDialCode FROM #tmpTelLst e) AS t FOR XML PATH('') 
							) AS  tel_code,
							(SELECT  CAST(t.wTel AS VARCHAR(15)) + ',' 
								FROM 
									(SELECT e.wTel FROM #tmpTelLst e) AS t FOR XML PATH('')
							) AS  tel,
							[dbo].[fnCountryCodeToLangCode](m.wWrittenLang) AS SMS_Language,
							m.wStatus AS status
							FROM 
							dbo.mAgent m
							INNER JOIN dbo.mLookUp mlu
							ON mlu.wType = 'AGENT_ACCT_TYPE'
							AND mlu.wCode = m.wAccountType
							where 
							m.RowID=@RowID  FOR XML PATH ('agent')
						)
		SET @zDataStr_SUN = dbo.fn_XmlToJson(@zDataXml_SUN)

		EXEC [spa].[WriteApiLog] 
						@pCompNo = @wCompNo,
						@pApiName = @zApiName_SUN,
						@pQueryStr = @zSyncSUNUrl,
						@pPostData = @zDataStr_SUN,
						@pTranType = 'O',
						@pSrc = 'Rollex',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @RowID,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @zErrCode_SUN OUTPUT,
						@pErrMsg = @zErrMsg_SUN OUTPUT

		--Sync Holder------------------------------------------------------------
		SET @zDataXml_SUN = ''
		SET @zDataStr_SUN = ''

		SET @zDataXml_SUN = (SELECT 
							'create' AS [action],
							m.wAgentCodeIn as acsid,
							m.wType as agent_type,
							m.wAgentCodeIn as agent_code_in,
							m.wAgentCode_Old as old_agent_code,
							m.wAgentCode as agent_code,
							m.wCName as agent_cn_name,
							m.wEName AS agent_en_name,
							convert(varchar(1), m.wSex) AS sex,
							ISNULL(mlu.wTitle,'') AS account_type_name,
							m.wNationality AS nationality,
							CASE WHEN m.wBirthDate IS NULL THEN '' else convert(varchar(19), m.wBirthDate,120) END AS birth_date,
							m.wIDNo AS id_card_no,
							m.wIDType AS id_card_type,
							'I' AS action_type,
							--(SELECT  CAST(t.wDialCode AS VARCHAR(10)) + ',' 
							--	FROM 
							--		(SELECT e.wDialCode FROM #tmpTelLst e) AS t FOR XML PATH('') 
							--) AS  wDialCode,
							--(SELECT  CAST(t.wTel AS VARCHAR(15)) + ',' 
							--	FROM 
							--		(SELECT e.wTel FROM #tmpTelLst e) AS t FOR XML PATH('')
							--) AS  wTel,
							'' AS tel_code,
							'' AS tel,
							[dbo].[fnCountryCodeToLangCode](m.wWrittenLang) AS SMS_Language
							FROM 
							dbo.mAgent m
							INNER JOIN dbo.mLookUp mlu
							ON mlu.wType = 'AGENT_ACCT_TYPE'
							AND mlu.wCode = m.wAccountType
							where 
							m.RowID=@Auth_RowID  FOR XML PATH ('agent')
						)
		SET @zDataStr_SUN = dbo.fn_XmlToJson(@zDataXml_SUN)

		EXEC [spa].[WriteApiLog] 
						@pCompNo = @wCompNo,
						@pApiName = @zApiName_SUN,
						@pQueryStr = @zSyncSUNUrl,
						@pPostData = @zDataStr_SUN,
						@pTranType = 'O',
						@pSrc = 'Rollex',
						@pResponse = '',
						@pFailCnt = 0,
						@pReferRID = @Auth_RowID,
						@pStatus = 'O',
						@pActionDt = NULL,
						@pType = '',
						@pRtnCode = @zErrCode_SUN OUTPUT,
						@pErrMsg = @zErrMsg_SUN OUTPUT
	*/
	--END Sync to SUNAPP--------------------------------------------------------------------------------------------------------------



	DROP TABLE #TmpmAgent
	--DROP TABLE #sResult
	DROP TABLE #sTmpTel

	IF OBJECT_ID('tempdb..#tmpTelLst') IS NOT NULL
		DROP TABLE #tmpTelLst
	IF OBJECT_ID('tempdb..#TmpSunAppTel') IS NOT NULL
		DROP TABLE #TmpSunAppTel
	IF OBJECT_ID('tempdb..#sTmpBindingTel') IS NOT NULL
		DROP TABLE #sTmpBindingTel
	

    IF @wType = 'agent'
	   BEGIN
		  -- check if reserved rows is enough for adding mAgentLevel records 
		  SET @vAgentLevelRowTot = 1 + (SELECT
									    COUNT(*)
								  FROM mAgentLevel
								  WHERE wAgentCodeIn = @wUpLvlAgentCodeIn
								    AND wExpireYearMth = '')
		  IF @vAgentLevelRowTot > @vAgentLevelRowReserved
			 BEGIN
				EXEC dbo.spaGetRowID @pRowCompNo, 'mAgentLevel', @vAgentLevelRowTot, @vAgentLevelRowID OUTPUT
				SET @vAgentLevelRowID -= @vAgentLevelRowTot - 1
			 END
		  -- add records to mAgentLevel for Upper Level
		  INSERT INTO mAgentLevel (
				    RowID,
				    wAgentCodeIn,
				    wAgentLevel,
				    wLvlAgentCodeIn,
				    wEffectYearMth,
				    wExpireYearMth,
				    wType,
				    wIsShareGrp,
				    wShareLevel,
                    wGroupHasCapital
                    )
		  SELECT
			    ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @vAgentLevelRowID - 1,
			    @wAgentCodeIn,
			    wAgentLevel,
			    wLvlAgentCodeIn,
			    @vCurrYearMth,
			    N'',
			    N'AGENT',
			    wIsShareGrp,
			    wShareLevel,
                wGroupHasCapital
		  FROM mAgentLevel
		  WHERE wAgentCodeIn = @wUpLvlAgentCodeIn AND wExpireYearMth = ''

          DECLARE @sGroupHasCapital BIT = 0

          SELECT @sGroupHasCapital = wGroupHasCapital FROM mAgentLevel WHERE wAgentCodeIn = @wUpLvlAgentCodeIn AND wAgentCodeIn = wLvlAgentCodeIn AND wExpireYearMth = ''
		  -- add record to mAgentLevel for Current Level
		  INSERT INTO mAgentLevel (
				    RowID,
				    wAgentCodeIn,
				    wAgentLevel,
				    wLvlAgentCodeIn,
				    wEffectYearMth,
				    wExpireYearMth,
				    wType,
				    wIsShareGrp,
				    wShareLevel, 
                    wGroupHasCapital
                    )
		  VALUES (@vAgentLevelRowID + @vAgentLevelRowReserved - 1, @wAgentCodeIn, CAST(@wAgentLevel AS INT), @wAgentCodeIn, @vCurrYearMth, N'',
			    N'AGENT', @wIsShareGrp, @wShareLevel, @sGroupHasCapital)


		  -- 2017-07-20 #1 Nick: Skip insert record to Settlement Item Set, change to insert after Rolling 
		  -- add record to Settlement Item Set 
		  -- (no need to create commission setting if agent level is 1 or is share group)
		  --SET @vPeriodCodeIn = CAST(@wCompNo AS VARCHAR(2)) + '_' + @vCurrYearMth + '_00'
		  --IF (@wAgentLevel != 1 AND @wIsShareGrp != 'Y')
		  --BEGIN
			 -- EXEC spa.SettleItemSetCreate @pRtnCode OUTPUT, @pErrMessage, @pRowCompNo, @vCurrYearMth, @wAgentCodeIn, @wUpdBy, @wUpdDt				
		  --END
		  --select @wAgentCode, @wAgentLevel, @wIsShareGrp, @pRowCompNo, @vPeriodCodeIn, @wAgentCodeIn, @wUpdBy, @wUpdDt	

		  -- add record to Settlement Item Level
		  -- check if reserved rows is enough for adding eSettleItemSetLevel records		
		  IF @vAgentLevelRowTot > @vAgentLevelRowReserved
			 BEGIN
				EXEC dbo.spaGetRowID @pRowCompNo, 'eSettleItemSetLevel', @vAgentLevelRowTot, @vSettleSetLevelRowID OUTPUT
				SET @vSettleSetLevelRowID -= @vAgentLevelRowTot - 1
			 END
		  INSERT INTO eSettleItemSetLevel
		  (
				    RowID,
				    wAgentCodeIn,
				    wLvlAgentCodeIn,
				    wAgentLevel,
				    wEffectYearMth,
				    wExpireYearMth,
				    wType,
				    wIsShareGrp,
				    wShareLevel)
		  SELECT
			    ROW_NUMBER() OVER (ORDER BY wAgentLevel) + @vSettleSetLevelRowID - 1,
			    wAgentCodeIn,
			    wLvlAgentCodeIn,
			    wAgentLevel,
			    @vCurrYearMth,
			    N'',
			    wType,
			    wIsShareGrp,
			    wShareLevel
		  FROM mAgentLevel
		  WHERE
		  wAgentCodeIn = @wAgentCodeIn
	   AND wLvlAgentCodeIn <> ''
		  ORDER BY
				 wAgentLevel


		-- UPDATE AgentLevel Staging table
        DECLARE @sAgentLevelRtnMsg VARCHAR(200)
		EXEC spaUpdLevListSummary @wAgentCodeIn, @sAgentLevelRtnMsg
		

	   END

    COMMIT

	/************************************************/
	-- send Email when create agent
  --  DECLARE @sRecipients VARCHAR(MAX)
  --  DECLARE @sSubject NVARCHAR(100)
  --  DECLARE @sMessage NVARCHAR(200)
  --  BEGIN TRY
	 --  SELECT
		--	@sRecipients = wValue
	 --  FROM mSysTable
	 --  WHERE wItemCode = 'NOTIFY_AG_CHG'
		--AND wType = 'EMAIL'
	 --  IF @sRecipients != ''
	 -- AND ISNULL(@wAuthIdentity, '') != 'ASSISTANT'
	 -- AND ISNULL(@wAuthIdentity, '') != 'BOSS'
	 -- AND ISNULL(@wAuthIdentity, '') != 'MDBOSS'
		--  BEGIN
		--	 SET @sSubject = N'新開戶口 ' + @wAgentCode
		--	 SET @sMessage = N'新開戶口 : (' + @wAgentCode + N') ' + @wCName
		--	 EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
		--	 @subject = @sSubject,
		--	 @body = @sMessage,
		--	 @body_format = 'TEXT';
		--  END
  --  END TRY
  --  BEGIN CATCH
  --  END CATCH
    /************************************************/

	-- Process Sync Api
	--IF (@wAppliedBy = 'HOLDER') BEGIN
	--	EXEC [spa].[SynRecToOtherParties]
	--		@pCompMainNo = @pRowCompNo,
	--		@pActionName = N'AGENT',
	--		@pSyncRefRowID = @Auth_RowID,
	--		@pSyncData = NULL,
	--		@pActionType = N'I',
	--		@pErrCode = @vSync_ErrCode OUTPUT,
	--		@pErrMsg = @vSync_ErrMsg OUTPUT
	--END	
	--EXEC [spa].[SynRecToOtherParties]
	--	@pCompMainNo = @pRowCompNo,
	--	@pActionName = N'AGENT',
	--	@pSyncRefRowID = @RowID,
	--	@pSyncData = NULL,
	--	@pActionType = N'I',
	--	@pErrCode = @vSync_ErrCode OUTPUT,
	--	@pErrMsg = @vSync_ErrMsg OUTPUT

	/* Move to sp [spa].[SynRecToOtherParties] 
	/************************************************/
	-- BTM Agent AccountType
    IF @wType = 'AGENT' BEGIN
		DECLARE 
			@sPostData NVARCHAR(500),
			@sURLBTM NVARCHAR(200)

		SELECT @sURLBTM = wValue FROM mSysTable WHERE wItemCode = 'URL_BTM_AGENT_ACCOUNT_TYPE';
		-- BTM Card
        SET @sPostData = CONCAT('system_id=ACSRollex&license_key=42e1b32782cf58bc453499d5177c6c7d&agent_code_id=', @wAgentCodeIn, '&agent_code=', @wAgentCode, '&new_level=', @wAccountType, '&old_level=', @wAccountType);
		-- UAT &license_key=testing123456
		-- LIVE &license_key=42e1b32782cf58bc453499d5177c6c7d
        EXEC [spa].[WriteApiLog]
			@pCompNo = @wCompNo,
			@pApiName = N'BTMAgentAccType',
			--UAT
			--@pQueryStr = 'http://202.175.173.218:12288/rest/agent_level_change.php',
			--LIVE
			@pQueryStr = @sURLBTM,
			@pPostData = @sPostData,
			@pTranType = 'O',
			@pSrc = 'SQL',
			@pResponse = N'',
			@pFailCnt = 0,
			@pReferRID = @wAgentCodeIn,
			@pStatus = 'O',
			@pActionDt = NULL,
			@pType = ''
	/************************************************/
	END

	/*************************************************/
	/******* Sync to CRM API                         */
	/************************************************/
	IF @wType IN('AGENT') BEGIN
		declare @dAgentCodeIn varchar(14)
		declare @dSyncCRMUrl nvarchar(3000)
		declare @dSyncUrl nvarchar(3000)		
		declare @dXmlRowId bigint
		declare @pErrCode int
		declare @pErrMsg  nvarchar(200)
		declare @pActionType varchar(1)
		declare @dCurDt					AS datetime = GETDATE(),
				@dCurYearMth			AS varchar(6),
				@dSettleExcludeLineGrp	AS nvarchar(40),									
				@dPushVerNo				AS nvarchar(100),
				@dCRMLicKey				AS varchar(40) = '',
				@dApiName				AS varchar(50) = 'CRM_API_',
				@dDataXml				AS xml,								
				@dDataStr				AS nvarchar(max) = ''
		set @dXmlRowId=@RowID
		set @dSyncCRMUrl =null
		set @pErrCode =0
		set @pErrMsg =''
		set @pActionType='A'
		set @dSyncCRMUrl =null
		set @dCRMLicKey  =null
		SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
		SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
		IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
		BEGIN				
			SET @dAgentCodeIn=@wAgentCodeIn;
			--SELECT TOP 1 @dAgentCodeIn=wAgentCodeIn FROM dbo.mAgent WHERE RowID = @dXmlRowId
			
			SET @dSyncUrl = @dSyncCRMUrl + '/api/updateAgent'+'?key='+@dCRMLicKey	
			SET @dApiName = @dApiName + 'Agent'
			--SET @dDataStr = 'AgentId='+@dAgentCodeIn
			SET @dDataStr = '{"AgentId":"'+@dAgentCodeIn+'"}'				
			EXEC [spa].[WriteApiLog] 
				@pCompNo = @pRowCompNo,
				@pApiName = @dApiName,
				@pQueryStr = @dSyncUrl,
				@pPostData = @dDataStr,
				@pTranType = 'O',
				@pSrc = 'MARY',
				@pResponse = '',
				@pFailCnt = 0,
				@pReferRID = @dXmlRowId,
				@pStatus = 'O',
				@pActionDt = NULL,
				@pType = 'SYNC',
				@pRtnCode = @pErrCode OUTPUT,
				@pErrMsg = @pErrMsg OUTPUT
		END
	END

	/**********************************************************/
	-- @2014-6-25 Insert mAgent to Smartsoft Push API
	IF @wType IN('AGENT','AUTH','STORE') AND @pIsSyncOthLineGrp = 1
	BEGIN
	   EXEC spa.SynRecToOthLineGrp
		--(
			@pCompMainNo	 = @pRowCompNo,
			@pTableName		 = 'mAgent',
			@pRowId			 = @RowID,
			@pActionType	 = 'I', -- I/U/D
			@pAgentLineGrp	 = @wLineGrp,
			@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
			@pIsPostNow		 = 0,
			@pErrCode		 = @pRtnCode OUTPUT,
			@pErrMsg		 = @pErrMessage OUTPUT
		--)
	END
	IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
	*/

	/**********************************************************/
	--Tran Log
	DECLARE @sAgentLogNewXml XML;
	SELECT @sAgentLogNewXml = 
	   (SELECT a.* 
			FROM [dbo].[mAgent] AS a 
			WHERE RowID = @RowID
			FOR XML RAW('Record'), ROOT('DataSet'));

	 EXEC [spa].[ProcessTranLog] 'mAgent', @RowID, 'I', @sAgentLogNewXml, NULL, @pRtnCode OUTPUT, @pErrMessage OUTPUT;

	 -- VIP(OP#20718 生日系統需要拎mary 最新數據，Mary update 資料時要call 下 CRM SP)
    EXEC [CRM].[spa].[SetVIPPersonForAgent] @wAgentCodeIn 

    SET @pRtnCode = 0
    SET @pErrMessage = 'OK'

    /* RESULT */
	select a.RowID, a.wCompNo, a.wCageCodeIn, a.wAgentCode, a.wGroupNo, a.wAgentNo, a.wAgentCode_Src, a.wAgentCode_Old, 
		a.wShareGrp, a.wAgentCode_Display, a.wSubCode, a.wAgentCodeIn, a.wCName, a.wEName, a.wNickName, a.wSex, 
		a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wIDType, a.wOthersIDType, a.wIDNo, a.wIDExpireDate, a.wNationality, a.wProvince, a.wLang1, 
		a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, 
		a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, a.wAuIOU, 
		a.wAuRoom, a.wAuTicket, a.wAuExp, a.wAuStoreBook, a.wAuShopping, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, 
		a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wLineGrp, a.wStatus, a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, 
		a.wUpdBy, a.wUpdDt, a.wTelSMS_IOU, a.wStoreLock, a.wStoreNegative, a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, 
		a.wIsShareGrp, a.wShareLevel, a.wStoreAmt, a.wStoreNoInt, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff,
		a.wAcctType,a.wAppliedBy,a.wTitle,a.wTitleOther,a.wLastName,
		a.wFirstName,a.wPinyin,a.wPhoneOthers,a.wPhoneSameAsSms ,
		a.wSmsTested ,a.wWeibo,a.wWeChat,a.wQQ,a.wFacebook,a.wSMS_Remark,a.wWhatsapp,a.wLine,a.wOtherSocialMedia,
		a.wPostalCode,a.wStaffReferral,a.wSpokenLang,a.wSpokenOther,a.wWrittenLang,
		a.wContactMethod ,a.wHasNameCard,a.wCrtby,
		a.wApprovedby,a.wCountry, a.wDtCrt,a.wPassptExpiry,a.wDtApproved,
		a.wCanBeElite,a.wIsInterestedInGoft,a.wIsBindingMobileSunApps,a.wIsNameCardProvided,a.wOverseasVIPExp,a.wOverseasVIPExpDtl,
		a.wRelation, a.wRelativeName, a.wRelativeDepartment,
		a.wAgentType,a.wLevelType,a.wHoldStoreCashChip,a.wStoreNegativeAmt,
		a.wExpTerminate, a.wExpAutoTransfer, a.wEliteMember, a.wViewGrp
        FROM [dbo].[mAgent] as a 
		where RowID = @RowID

	/* use in Rollsmary
	IF @wType IN('AGENT','AUTH','STORE') 
	BEGIN
	   EXEC spa.SynRecToOthLineGrp
		@pCompMainNo	 = @pRowCompNo,
		@pTableName		 = 'mAgent',
	    @pRowId			 = @RowID,
		@pActionType	 = 'I', -- I/U/D
		@pAgentLineGrp	 = @wLineGrp,
		@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
		@pIsPostNow		 = 0,
		@pErrCode		 = @pRtnCode OUTPUT,
		@pErrMsg		 = @pErrMessage OUTPUT
	END
	IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);
	*/


    set @pRtnCode = 0
    set @pErrMessage = 'OK'
    EXEC sp_xml_removedocument @vDocHandle

    RETURN 0
        
end try

begin catch
    If @@trancount <> 0 rollback TRAN
    
	--OP#335533
	BEGIN
		IF @pRtnCode = 329999
		BEGIN 
			DECLARE @sVLingLogData NVARCHAR(max);
			SET @sVLingLogData = CAST(@pMAgent AS nvarchar(max));
			DECLARE @sLogErrCode INT,@sLogErrMessageMsg NVARCHAR(100)
			-- spa.mAgentInsert @pSrcPlatform =  'ROLIPAD', spa.SetAgentInsert  @pSrcPlatform =  'ROLLSMARY'				
			EXEC [spa].[SetVLineFailCreateLog] @pSrcPlatform = 'ROLIPAD',  
                                @pData = @sVLingLogData,                 -- nvarchar(max)
                                @pUpdBy = @wUpdBy,                  -- bigint
                                @pAuthBy = @wAuthBy,                 -- bigint
                                @pErrCode = @sLogErrCode OUTPUT, -- int
                                @pErrMsg = @sLogErrMessageMsg OUTPUT    -- nvarchar(4000)
		END 

	END

	BEGIN /* Prepare Login Info */
    declare @vLogInfo nvarchar(max)
    set @vLogInfo = 
        '<SessionInfo: ' + fns.ToString(@pSessionInfo) + '>'
        + '<RowID:' + fns.ToString(@RowID) + '>'
		+ '<wCompNo:' + fns.ToString(@wCompNo) + '>'
		+ '<wCageCodeIn:' + fns.ToString(@wCageCodeIn) + '>'
		+ '<wGroupNo:' + fns.ToString(@wGroupNo) + '>'
		+ '<wAgentNo:' + fns.ToString(@wAgentNo) + '>'
		+ '<wAgentCode:' + fns.ToString(@wAgentCode) + '>'
		+ '<wAgentCode_Src:' + fns.ToString(@wAgentCode_Src) + '>'
		+ '<wAgentCode_Old:' + fns.ToString(@wAgentCode_Old) + '>'
		+ '<wAgentCode_Display:' + fns.ToString(@wAgentCode_Display) + '>'
		+ '<wShareGrp:' + fns.ToString(@wShareGrp) + '>'
		+ '<wSubCode:' + fns.ToString(@wSubCode) + '>'
		+ '<wAgentCodeIn:' + fns.ToString(@wAgentCodeIn) + '>'
		+ '<wCName:' + fns.ToString(@wCName) + '>'
		+ '<wEName:' + fns.ToString(@wEName) + '>'
		+ '<wNickName:' + fns.ToString(@wNickName) + '>'
		+ '<wSex:' + fns.ToString(@wSex) + '>'
		+ '<wBirthDate:' + fns.ToString(@wBirthDate) + '>'
		+ '<wAddress:' + fns.ToString(@wAddress) + '>'
		+ '<wTel:' + fns.ToString(@wTel) + '>'
		+ '<wTelSMS:' + fns.ToString(@wTelSMS) + '>'
		+ '<wTelSMS_Roll:' + fns.ToString(@wTelSMS_Roll) + '>'
		+ '<wIDType:' + fns.ToString(@wIDType) + '>'
		+ '<wOthersIDType:' + fns.ToString(@wOthersIDType) + '>'
		+ '<wIDNo:' + fns.ToString(@wIDNo) + '>'
		+ '<wIDExpireDate:' + fns.ToString(@wIDExpireDate) + '>'
		+ '<wNationality:' + fns.ToString(@wNationality) + '>'
		+ '<wProvince:' + fns.ToString(@wProvince) + '>'
		+ '<wLang1:' + fns.ToString(@wLang1) + '>'
		+ '<wLang2:' + fns.ToString(@wLang2) + '>'
		+ '<wEmail:' + fns.ToString(@wEmail) + '>'
		+ '<wRemark:' + fns.ToString(@wRemark) + '>'
		+ '<wGroupRemark:' + fns.ToString(@wGroupRemark) + '>'
		+ '<wWebPassword:' + fns.ToString(@wWebPassword) + '>'
		+ '<wAgentLevel:' + fns.ToString(@wAgentLevel) + '>'
		+ '<wUpLvlAgentCodeIn:' + fns.ToString(@wUpLvlAgentCodeIn) + '>'
		+ '<wIntroducerCodeIn:' + fns.ToString(@wIntroducerCodeIn) + '>'
		+ '<wIntroducerCodeIn2:' + fns.ToString(@wIntroducerCodeIn2) + '>'
		+ '<wIntroducerRemark:' + fns.ToString(@wIntroducerRemark) + '>'
		+ '<wAllLevelAgentCodeIn:' + fns.ToString(@wAllLevelAgentCodeIn) + '>'
		+ '<wMemberCardNo:' + fns.ToString(@wMemberCardNo) + '>'
		+ '<wAuComm:' + fns.ToString(@wAuComm) + '>'
		+ '<wAuStore:' + fns.ToString(@wAuStore) + '>'
		+ '<wAuIOU:' + fns.ToString(@wAuIOU) + '>'
		+ '<wAuRoom:' + fns.ToString(@wAuRoom) + '>'
		+ '<wAuTicket:' + fns.ToString(@wAuTicket) + '>'
		+ '<wAuExp:' + fns.ToString(@wAuExp) + '>'
		+ '<wAuStoreBook:' + fns.ToString(@wAuStoreBook) + '>'
		+ '<wAuShopping:' + fns.ToString(@wAuShopping) + '>'
		+ '<wAuOther:' + fns.ToString(@wAuOther) + '>'
		+ '<wAuOtherRemark:' + fns.ToString(@wAuOtherRemark) + '>'
		+ '<wRelateAgentCodeIn:' + fns.ToString(@wRelateAgentCodeIn) + '>'
		+ '<wAccountType:' + fns.ToString(@wAccountType) + '>'
		+ '<wAccountType1:' + fns.ToString(@wAccountType1) + '>'
		+ '<wCreateDate:' + fns.ToString(@wCreateDate) + '>'
		+ '<wTerminateDate:' + fns.ToString(@wTerminateDate) + '>'
		+ '<wLineGrp:' + fns.ToString(@wLineGrp) + '>'
		+ '<wStatus:' + fns.ToString(@wStatus) + '>'
		+ '<wCurAgentCodeIn:' + fns.ToString(@wCurAgentCodeIn) + '>'
		+ '<wCurAgentCode:' + fns.ToString(@wCurAgentCode) + '>'
		+ '<wType:' + fns.ToString(@wType) + '>'
		+ '<wUpdBy:' + fns.ToString(@wUpdBy) + '>'
		+ '<wUpdDt:' + fns.ToString(@wUpdDt) + '>'
		+ '<wTelSMS_IOU:' + fns.ToString(@wTelSMS_IOU) + '>'
		+ '<wStoreLock:' + fns.ToString(@wStoreLock) + '>'
		+ '<wStoreNegative:' + fns.ToString(@wStoreNegative) + '>'
		+ '<wSort1:' + fns.ToString(@wSort1) + '>'
		+ '<wSort2:' + fns.ToString(@wSort2) + '>'
		+ '<wSort3:' + fns.ToString(@wSort3) + '>'
		+ '<wShareJoinDate:' + fns.ToString(@wShareJoinDate) + '>'
		+ '<wIsShareGrp:' + fns.ToString(@wIsShareGrp) + '>'
		+ '<wShareLevel:' + fns.ToString(@wShareLevel) + '>'
		+ '<wStoreAmt:' + fns.ToString(@wStoreAmt) + '>'
		+ '<wStoreNoInt:' + fns.ToString(@wStoreNoInt) + '>'
		+ '<wTelSMS_Exp:' + fns.ToString(@wTelSMS_Exp) + '>'
		+ '<wSmsSingleRoom:' + fns.ToString(@wSmsSingleRoom) + '>'
		+ '<wTelOther:' + fns.ToString(@wTelOther) + '>'
		+ '<wIntroducerStaff:' + fns.ToString(@wIntroducerStaff) + '>'
		+ '<wCity:' + fns.ToString(@wCity) + '>'
		+ '<wAuthBy:' + fns.ToString(@wAuthBy) + '>'
		+ '<wAcctType:' + fns.ToString(@wAcctType) + '>'
		+ '<wAppliedBy:' + fns.ToString(@wAppliedBy) + '>'
		+ '<wTitle:' + fns.ToString(@wTitle) + '>'
		+ '<wTitleOther:' + fns.ToString(@wTitleOther) + '>'
		+ '<wPinyin:' + fns.ToString(@wPinyin) + '>'
		+ '<wPhoneOthers:' + fns.ToString(@wPhoneOthers) + '>'
		+ '<wPhoneSameAsSms:' + fns.ToString(@wPhoneSameAsSms) + '>'
		+ '<wSmsTested:' + fns.ToString(@wSmsTested) + '>'
		+ '<wWeibo:' + fns.ToString(@wWeibo) + '>'
		+ '<wWeChat:' + fns.ToString(@wWeChat) + '>'
		+ '<wQQ:' + fns.ToString(@wQQ) + '>'
		+ '<wFacebook:' + fns.ToString(@wFacebook) + '>'
		+ '<wSMS_Remark:' + fns.ToString(@wSMS_Remark) + '>'
		+ '<wWhatsapp:' + fns.ToString(@wWhatsapp) + '>'
		+ '<wLine:' + fns.ToString(@wLine) + '>'
		+ '<wOtherSocialMedia:' + fns.ToString(@wOtherSocialMedia) + '>'
		+ '<wPostalCode:' + fns.ToString(@wPostalCode) + '>'
		+ '<wCounty:' + fns.ToString(@wCounty) + '>'
		+ '<wStaffReferral:' + fns.ToString(@wStaffReferral) + '>'
		+ '<wSpokenLang:' + fns.ToString(@wSpokenLang) + '>'
		+ '<wSpokenOther:' + fns.ToString(@wSpokenOther) + '>'
		+ '<wWrittenLang:' + fns.ToString(@wWrittenLang) + '>'
		+ '<wContactMethod:' + fns.ToString(@wContactMethod) + '>'
		+ '<wHasNameCard:' + fns.ToString(@wHasNameCard) + '>'
		+ '<wCrtby:' + fns.ToString(@wCrtby) + '>'
		+ '<wApprovedby:' + fns.ToString(@wApprovedby) + '>'
		+ '<wCountry:' + fns.ToString(@wCountry) + '>'
		+ '<wPassptExpiry:' + fns.ToString(@wPassptExpiry) + '>'
		+ '<wDtCrt:' + fns.ToString(@wDtCrt) + '>'
		+ '<wDtApproved:' + fns.ToString(@wDtApproved) + '>'
		+ '<wCanBeElite:' + fns.ToString(@wCanBeElite) + '>'
		+ '<wIsInterestedInGoft:' + fns.ToString(@wIsInterestedInGoft) + '>'
		+ '<wIsBindingMobileSunApps:' + fns.ToString(@wIsBindingMobileSunApps) + '>'
		+ '<wIsNameCardProvided:' + fns.ToString(@wIsNameCardProvided) + '>'
		+ '<wOverseasVIPExp:' + fns.ToString(@wOverseasVIPExp) + '>'
		+ '<wOverseasVIPExpDtl:' + fns.ToString(@wOverseasVIPExpDtl) + '>'
		+ '<wRelation:' + fns.ToString(@wRelation) + '>'
		+ '<wRelativeName:' + fns.ToString(@wRelativeName) + '>'
		+ '<wRelativeDepartment:' + fns.ToString(@wRelativeDepartment) + '>'
		+ '<wAgentType:' + fns.ToString(@wAgentType) + '>'
		+ '<wLevelType:' + fns.ToString(@wLevelType) + '>'
		+ '<wHoldStoreCashChip:' + fns.ToString(@wHoldStoreCashChip) + '>'
		+ '<wStoreNegativeAmt:' + fns.ToString(@wStoreNegativeAmt) + '>'
		+ '<wOccupation:' + fns.ToString(@wOccupation) + '>'
		+ '<wPost:' + fns.ToString(@wPost) + '>'
		+ '<wAssetsReport:' + fns.ToString(@wAssetsReport) + '>'
		+ '<wOverseasTimes:' + fns.ToString(@wOverseasTimes) + '>'
		+ '<wOverseasArea:' + fns.ToString(@wOverseasArea) + '>'
		+ '<wOverseasFrequency:' + fns.ToString(@wOverseasFrequency) + '>'
		+ '<wOtherCageCredit:' + fns.ToString(@wOtherCageCredit) + '>'
		+ '<wOtherCage:' + fns.ToString(@wOtherCage) + '>'
		+ '<wOtherCageType:' + fns.ToString(@wOtherCageType) + '>'
		+ '<wAgentCreateAmt:' + fns.ToString(@wAgentCreateAmt) + '>'
		+ '<wPercentAgent:' + fns.ToString(@wPercentAgent) + '>'
		+ '<wPercentPlayer:' + fns.ToString(@wPercentPlayer) + '>'
        + '<wIsDirectCreditAcc:' + fns.ToString(@wIsDirectCreditAcc) + '>'
        + '<wNoIVR:' + fns.ToString(@wNoIVR) + '>'
        + '<wImportRid:' + fns.ToString(@wImportRid) + '>'
		+ '<wFormNumber:' + fns.ToString(@wFormNumber) + '>'
		+ '<wExpTerminate:' + fns.ToString(@wExpTerminate) + '>'
		+ '<wExpAutoTransfer:' + fns.ToString(@wExpAutoTransfer) + '>'
		+ '<wEliteMember:' + fns.ToString(@wEliteMember) + '>'
		+ '<wViewGrp:' + fns.ToString(@wViewGrp) + '>'
		+ '<wTelebetCurrCode:' + fns.ToString(@wTelebetCurrCode) + '>'
		+ '<wIsSysTelbPw:' + fns.ToString(@wIsSysTelbPw) + '>'
		+ '<wTelbCashType:' + fns.ToString(@wTelbCashType) + '>'
		
	END

    set @pRtnCode = -1
	exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage OUTPUT
	exec spa.WriteErrorLog 10, 10, 'Rolipad', @vLogInfo,0,''
	EXEC sp_xml_removedocument @vDocHandle

    RETURN -1

END CATCH
--ENDREGION


GO
