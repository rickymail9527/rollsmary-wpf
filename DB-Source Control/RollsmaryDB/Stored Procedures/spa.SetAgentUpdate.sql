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
CREATE PROCEDURE [spa].[SetAgentUpdate]
	/* 戶口>戶口列表 
	2019-07-12 同步推廣信息設定到app個人化設定
	2019-07-15 fix bug, 同步推廣信息設定到app個人化設定
	2019-10-26 升降級用DailyAgentAccountTypeUpDownV4
	2019-11-14_12:19:24 僅來自手動更新籍/重新計算會籍(wAccountType)的Update, 才需要更新wAccountType, pIsNeedUpdateAccountType='Y',  pUpdDataSource額外的信息
	2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
	2019-12-04_18:20:44 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format, 轉換身份UpdDataAction:CHANGE_RULEGROUP
	*/
    @pSessionInfo	VARCHAR(255) = '',
    @pRtnCode		INT OUTPUT,
    @pErrMessage	NVARCHAR(2000) OUTPUT,
    @pRowCompNo		INT,
    @pAction		NVARCHAR(1),
    @pMAgent		XML,
	@pIsSyncOthLineGrp	BIT = 0,  --- 0 不 call..
	@pUsrSMSTel		XML,
	@pUsrSMSGroupSet	XML,
	@pLogDetail		XML
--@mAgentTT [dbo].mAgent_TT readonly
AS 
SET NOCOUNT ON 
--SET XACT_ABORT ON
	--	 return 0;

BEGIN TRY

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eUsrSMSTel', -- For RowID
	    @sBeginTranCount		INT = 0
	

	SET @sBeginTranCount = @@trancount;

	-- return 0;

    DECLARE @vProc NVARCHAR(50) = 'spa.SetAgentUpdate'
    DECLARE @vKey BIGINT, @vCheck INT
    DECLARE @vAllowCreate INT, @vAllowRead INT, @vAllowUpdate INT, @vAllowDelete INT, @wRecordState VARCHAR(10)
    DECLARE @vToken VARCHAR(50), @vServerId VARCHAR(50), @vSessionUserId INT, @vSessionTime DATETIME, @vSessionCulture VARCHAR(10)
    DECLARE @key INT, @vCount INT
    DECLARE @keyList TABLE (
					  wKeyCol BIGINT)
    DECLARE @RowID BIGINT, @wCompNo INT, @wCageCodeIn VARCHAR(14), @wAgentCode NVARCHAR(20), @wSubCode NVARCHAR(5), @wAgentCodeIn VARCHAR(14), 
	@wCName NVARCHAR(50), @wEName NVARCHAR(40), @wNickName NVARCHAR(40), @wSex CHAR(1), @wBirthDate DATE, @wAddress NVARCHAR(200), 
	@wTel NVARCHAR(150), @wTelSMS VARCHAR(200), @wTelSMS_Roll VARCHAR(200), @wIDType VARCHAR(50), @wIDNo VARCHAR(50), @wNationality VARCHAR(50), 
	@wProvince VARCHAR(50), @wLang1 VARCHAR(50), @wLang2 VARCHAR(50), @wEmail NVARCHAR(50), @wRemark NVARCHAR(500), @wGroupRemark NVARCHAR(2000), 
	@wWebPassword VARCHAR(64), @wAgentLevel int, @wUpLvlAgentCodeIn VARCHAR(14), @wIntroducerCodeIn VARCHAR(14), @wIntroducerCodeIn2 VARCHAR(14), @wIntroducerRemark NVARCHAR(200), 
	@wAllLevelAgentCodeIn VARCHAR(200), @wMemberCardNo VARCHAR(50), @wAuComm CHAR(1), @wAuStore CHAR(1), @wAuIOU CHAR(1), @wAuRoom CHAR(1), @wAuTicket CHAR(1), @wAuExp CHAR(1), 
	@wAuStoreBook CHAR(1), @wAuOther CHAR(1), @wAuOtherRemark NVARCHAR(100), @wRelateAgentCodeIn VARCHAR(14), @wAccountType VARCHAR(10), @wAccountType1 VARCHAR(10), 
	@wCreateDate DATETIME2, @wTerminateDate DATETIME2, @wLineGrp NVARCHAR(10), @wStatus CHAR(1), @wCurAgentCodeIn VARCHAR(14), @wCurAgentCode NVARCHAR(20), 
	@wType VARCHAR(50), @wUpdBy BIGINT, @wUpdDt DATETIME2, @wTelSMS_IOU VARCHAR(200), @wStoreLock CHAR(1), @wStoreNegative CHAR(1), @wSort1 NVARCHAR(20), @wSort2 NVARCHAR(20), 
	@wSort3 NVARCHAR(20), @wShareJoinDate DATETIME2, @wIsShareGrp CHAR(1), @wShareLevel INT, @wStoreAmt NUMERIC(18, 4), @wStoreNoInt CHAR(10), @wTelSMS_Exp VARCHAR(200), 
	@wSmsSingleRoom CHAR(1), @wTelOther NVARCHAR(200), @wIntroducerStaff NVARCHAR(50), @wAuthIdentity VARCHAR(10), @wCity NVARCHAR(20), @wAuthBy BIGINT, @wInternalRemark NVARCHAR(200), 
	@wGroupNo NVARCHAR(15), @wAgentNo NVARCHAR(20), @wAgentCode_Src NVARCHAR(20), @wAgentCode_Old NVARCHAR(20), @wShareGrp NVARCHAR(10), @wAgentCode_Display NVARCHAR(30), 
	@wInternalUse CHAR(1), @wAcctType VARCHAR(30), @wAppliedBy NVARCHAR(30), @wTitle NVARCHAR(30), @wTitleOther NVARCHAR(30), @wLastName NVARCHAR(30), @wFirstName NVARCHAR(30), 
	@wPinyin NVARCHAR(30), @wPhoneOthers NVARCHAR(30), @wPhoneSameAsSms NVARCHAR(30), @wSmsTested VARCHAR(10), @wWeibo NVARCHAR(30), @wQQ VARCHAR(30), @wFacebook NVARCHAR(30), 
	@wOtherSocialMedia NVARCHAR(30), @wPostalCode VARCHAR(50), @wStaffReferral NVARCHAR(30), @wSpokenLang VARCHAR(50), @wSpokenOther NVARCHAR(50), @wWrittenLang VARCHAR(50), 
	@wContactMethod VARCHAR(50), @wHasNameCard BIT, @wDtCrt DATETIME2, @wDtApproved DATETIME2, @wCountry NVARCHAR(50), @wTempAppId INT, @wPassptExpiry DATE, @wApprovedby BIGINT, 
	@wCrtby BIGINT, @wCanBeElite CHAR(1), @wIsInterestedInGoft CHAR(1), @wIsBindingMobileSunApps CHAR(1), @wIsNameCardProvided CHAR(1), @wOverseasVIPExp CHAR(1), 
	@wOverseasVIPExpDtl NVARCHAR(50), @wAgentType VARCHAR(15), @wLevelType VARCHAR(50), @wHoldStoreCashChip NUMERIC(18, 4), @wOperateAppsPwd VARCHAR(64), @wFailCnt SMALLINT, 
	@wOperateAppsDeviceID VARCHAR(64), @wTelSMS_OpIntroducer VARCHAR(200), @wStoreNegativeAmt DECIMAL, @wIVRPwd VARCHAR(64), @wOccupation NVARCHAR(50), @wAssetsReport NVARCHAR(100), 
	@wOverseasTimes VARCHAR(50), @wOverseasArea NVARCHAR(200), @wOverseasFrequency NVARCHAR(30), @wOtherCageCredit NVARCHAR(50), @wOtherCage NVARCHAR(200), @wOtherCageType VARCHAR(50), 
	@wPost NVARCHAR(50), @wAuShopping CHAR(1), @wTelSMS_Foreign VARCHAR(200), @wCounty NVARCHAR(50), @wIOUContractNo NVARCHAR(50), @wCashIOUContractNo NVARCHAR(50), 
	@wRelation NVARCHAR(50), @wRelativeName NVARCHAR(30), @wRelativeDepartment NVARCHAR(50), @wAgentCreateAmt NVARCHAR(20), @wOperateBidPwd VARCHAR(64), 
	@wPercentAgent NVARCHAR(20), @wPercentPlayer NVARCHAR(20), @wIsDirectCreditAcc CHAR(1), @wNoIVR CHAR(10), @wImportRid BIGINT, @wFormNumber VARCHAR(20), 
	@wViewGrp VARCHAR(50), @wWeChat NVARCHAR(30), @wIDExpireDate DATE, @wExpTerminate CHAR(1), @wExpAutoTransfer CHAR(1), @wSMS_Remark NVARCHAR(50),
	@wWhatsapp VARCHAR(50), @wLine VARCHAR(50), @wExpireDatetime DATETIME2, @wEliteMember VARCHAR(15), @wOthersIDType NVARCHAR(50), @wLvl2CreditContractNo NVARCHAR(50)
	DECLARE @wTelebetCurrCode varchar(3)

    DECLARE @vCurrYearMth NVARCHAR(6), @vAgentLevelRowID BIGINT, @vAgentLevelRowTot INT, @vAgentLevelRowReserved INT
    DECLARE @vSettleSetLevelRowID BIGINT, @vSettleSetLevelRowTot INT, @vSettleSetLevelRowReserved INT
    DECLARE @vPeriodCodeIn NVARCHAR(20), @vShareGrp NVARCHAR(1), @vShareLevel INT
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)

	DECLARE @pIsNeedUpdateAccountType VARCHAR(1),-- 2019-11-14_12:19:24 僅來自手動更新籍/重新計算會籍(wAccountType)的Update, 才需要更新wAccountType, pIsNeedUpdateAccountType='Y'
			@pUpdDataSource VARCHAR(50) -- pUpdDataSource額外的信息,來自哪裏的更新

    DECLARE
		  @sIsContractNoChanged	 CHAR(1) = 'N';
		  --@sAgentCodeIn		 VARCHAR(14),
		  --@sIOUContractNo		 NVARCHAR(50);

    DECLARE @vSortCount INT, @vSortLen INT, @vSortSwitch INT, @vSortCurType INT, @vSortGetType INT
    DECLARE @vSort1 NVARCHAR(20), @vSort2 NVARCHAR(20), @vSort3 NVARCHAR(20), @vPartChar NVARCHAR(1)
    DECLARE @vOrgAgentCode NVARCHAR(20), @vOrgAgentCName NVARCHAR(30), @vOrgAgentEName NVARCHAR(40), @vOrgStoreNegativeAmt decimal(18,4)
	DECLARE @wIsSysTelbPw char(1), @wTelbCashType varchar(10)
    DECLARE @vDocHandle INT
	DECLARE @oldStatus CHAR(1)
	DECLARE @sAgentXmlNew XML,
			@sAgentXMLOrg  XML;
	DECLARE @sAgentTypeOrg	VARCHAR(15), @sIsAccountTypeUpDown VARCHAR(1) = 'N';
			
    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pMAgent

    SELECT
		 *		
	INTO
    	#DataSet_Agent
    FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)
    WITH(RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), wSubCode NVARCHAR(5), wAgentCodeIn VARCHAR(14), wCName NVARCHAR(50), wEName NVARCHAR(40), wNickName NVARCHAR(40), 
			wSex CHAR(1), wBirthDate DATE, wAddress NVARCHAR(200), wTel NVARCHAR(150), wTelSMS VARCHAR(200), wTelSMS_Roll VARCHAR(200), wIDType VARCHAR(50), wIDNo VARCHAR(50), wNationality VARCHAR(50), 
			wProvince VARCHAR(50), wLang1 VARCHAR(50), wLang2 VARCHAR(50), wEmail NVARCHAR(50), wRemark NVARCHAR(500), wGroupRemark NVARCHAR(2000), wWebPassword VARCHAR(64), wAgentLevel int, 
			wUpLvlAgentCodeIn VARCHAR(14), wIntroducerCodeIn VARCHAR(14), wIntroducerCodeIn2 VARCHAR(14), wIntroducerRemark NVARCHAR(200), wAllLevelAgentCodeIn VARCHAR(200), wMemberCardNo VARCHAR(50), 
			wAuComm CHAR(1), wAuStore CHAR(1), wAuIOU CHAR(1), wAuRoom CHAR(1), wAuTicket CHAR(1), wAuExp CHAR(1), wAuStoreBook CHAR(1), wAuOther CHAR(1), wAuOtherRemark NVARCHAR(100), 
			wRelateAgentCodeIn VARCHAR(14), wAccountType VARCHAR(10), wAccountType1 VARCHAR(10), wCreateDate DATETIME2, wTerminateDate DATETIME2, wLineGrp NVARCHAR(10), wStatus CHAR(1), 
			wCurAgentCodeIn VARCHAR(14), wCurAgentCode NVARCHAR(20), wType VARCHAR(50), wUpdBy BIGINT, wUpdDt DATETIME2, wTelSMS_IOU VARCHAR(200), wStoreLock CHAR(1), wStoreNegative CHAR(1), 
			wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), wSort3 NVARCHAR(20), wShareJoinDate DATETIME2, wIsShareGrp CHAR(1), wShareLevel INT, wStoreAmt NUMERIC(18, 4), wStoreNoInt CHAR(10), 
			wTelSMS_Exp VARCHAR(200), wSmsSingleRoom CHAR(1), wTelOther NVARCHAR(200), wIntroducerStaff NVARCHAR(50), wAuthIdentity VARCHAR(10), wCity NVARCHAR(20), wAuthBy BIGINT, 
			wInternalRemark NVARCHAR(200), wGroupNo NVARCHAR(15), wAgentNo NVARCHAR(20), wAgentCode_Src NVARCHAR(20), wAgentCode_Old NVARCHAR(20), wShareGrp NVARCHAR(10), wAgentCode_Display NVARCHAR(30), 
			wInternalUse CHAR(1), wAcctType VARCHAR(30), wAppliedBy NVARCHAR(30), wTitle NVARCHAR(30), wTitleOther NVARCHAR(30), wLastName NVARCHAR(30), wFirstName NVARCHAR(30), wPinyin NVARCHAR(30), 
			wPhoneOthers NVARCHAR(30), wPhoneSameAsSms NVARCHAR(30), wSmsTested VARCHAR(10), wWeibo NVARCHAR(30), wQQ VARCHAR(30), wFacebook NVARCHAR(30), wOtherSocialMedia NVARCHAR(30), 
			wPostalCode VARCHAR(50), wStaffReferral NVARCHAR(30), wSpokenLang VARCHAR(50), wSpokenOther NVARCHAR(50), wWrittenLang VARCHAR(50), wContactMethod VARCHAR(50), wHasNameCard BIT, 
			wDtCrt DATETIME2, wDtApproved DATETIME2, wCountry NVARCHAR(50), wTempAppId INT, wPassptExpiry DATE, wApprovedby BIGINT, wCrtby BIGINT, wCanBeElite CHAR(1), wIsInterestedInGoft CHAR(1), 
			wIsBindingMobileSunApps CHAR(1), wIsNameCardProvided CHAR(1), wOverseasVIPExp CHAR(1), wOverseasVIPExpDtl NVARCHAR(50), wAgentType VARCHAR(15), wLevelType VARCHAR(50), 
			wHoldStoreCashChip NUMERIC(18, 4), wOperateAppsPwd VARCHAR(64), wFailCnt SMALLINT, wOperateAppsDeviceID VARCHAR(64), wTelSMS_OpIntroducer VARCHAR(200), wStoreNegativeAmt DECIMAL, 
			wIVRPwd VARCHAR(64), wOccupation NVARCHAR(50), wAssetsReport NVARCHAR(100), wOverseasTimes VARCHAR(50), wOverseasArea NVARCHAR(200), wOverseasFrequency NVARCHAR(30), 
			wOtherCageCredit NVARCHAR(50), wOtherCage NVARCHAR(200), wOtherCageType VARCHAR(50), wPost NVARCHAR(50), wAuShopping CHAR(1), wTelSMS_Foreign VARCHAR(200), wCounty NVARCHAR(50), 
			wIOUContractNo NVARCHAR(50), wCashIOUContractNo NVARCHAR(50), wRelation NVARCHAR(50), wRelativeName NVARCHAR(30), wRelativeDepartment NVARCHAR(50), wAgentCreateAmt NVARCHAR(20), 
			wOperateBidPwd VARCHAR(64), wPercentAgent NVARCHAR(20), wPercentPlayer NVARCHAR(20), wIsDirectCreditAcc CHAR(1), wNoIVR CHAR(10), wImportRid BIGINT, wFormNumber VARCHAR(20), 
			wViewGrp VARCHAR(50), wWeChat NVARCHAR(30), wIDExpireDate DATE, wExpTerminate CHAR(1), wExpAutoTransfer CHAR(1), wSMS_Remark NVARCHAR(50), wWhatsapp VARCHAR(50), wLine VARCHAR(50), 
			wExpireDatetime DATETIME2, wEliteMember VARCHAR(15), wOthersIDType NVARCHAR(50), wTelebetCurrCode varchar(3), wIsSysTelbPw char(1), wTelbCashType varchar(10), wLvl2CreditContractNo nvarchar(50),
			pIsNeedUpdateAccountType VARCHAR(1),-- 2019-11-14_12:19:24 僅來自手動更新籍/重新計算會籍(wAccountType)的Update, 才需要更新wAccountType, pIsNeedUpdateAccountType='Y'
			pUpdDataSource VARCHAR(50) -- pUpdDataSource額外的信息,來自哪裏的更新
		)

	SELECT
    	@RowID = RowID, @wCompNo = wCompNo, @wCageCodeIn = wCageCodeIn, @wAgentCode = wAgentCode, @wSubCode = wSubCode, @wAgentCodeIn = wAgentCodeIn, @wCName = wCName, @wEName = wEName, @wNickName = wNickName, 
		@wSex = wSex, @wBirthDate = wBirthDate, @wAddress = wAddress, @wTel = wTel, @wTelSMS = wTelSMS, @wTelSMS_Roll = wTelSMS_Roll, @wIDType = wIDType, @wIDNo = wIDNo, @wNationality = wNationality, 
		@wProvince = wProvince, @wLang1 = wLang1, @wLang2 = wLang2, @wEmail = wEmail, @wRemark = wRemark, @wGroupRemark = wGroupRemark, @wWebPassword = wWebPassword, @wAgentLevel = wAgentLevel, 
		@wUpLvlAgentCodeIn = wUpLvlAgentCodeIn, @wIntroducerCodeIn = wIntroducerCodeIn, @wIntroducerCodeIn2 = wIntroducerCodeIn2, @wIntroducerRemark = wIntroducerRemark, 
		@wAllLevelAgentCodeIn = wAllLevelAgentCodeIn, @wMemberCardNo = wMemberCardNo, @wAuComm = wAuComm, @wAuStore = wAuStore, @wAuIOU = wAuIOU, @wAuRoom = wAuRoom, @wAuTicket = wAuTicket, 
		@wAuExp = wAuExp, @wAuStoreBook = wAuStoreBook, @wAuOther = wAuOther, @wAuOtherRemark = wAuOtherRemark, @wRelateAgentCodeIn = wRelateAgentCodeIn, @wAccountType = wAccountType, 
		@wAccountType1 = wAccountType1, @wCreateDate = wCreateDate, @wTerminateDate = wTerminateDate, @wLineGrp = wLineGrp, @wStatus = wStatus, @wCurAgentCodeIn = wCurAgentCodeIn, 
		@wCurAgentCode = wCurAgentCode, @wType = wType, @wUpdBy = wUpdBy, @wUpdDt = wUpdDt, @wTelSMS_IOU = wTelSMS_IOU, @wStoreLock = wStoreLock, @wStoreNegative = wStoreNegative, 
		@wSort1 = wSort1, @wSort2 = wSort2, @wSort3 = wSort3, @wShareJoinDate = wShareJoinDate, @wIsShareGrp = wIsShareGrp, @wShareLevel = wShareLevel, @wStoreAmt = wStoreAmt, 
		@wStoreNoInt = wStoreNoInt, @wTelSMS_Exp = wTelSMS_Exp, @wSmsSingleRoom = wSmsSingleRoom, @wTelOther = wTelOther, @wIntroducerStaff = wIntroducerStaff, @wAuthIdentity = wAuthIdentity, 
		@wCity = wCity, @wAuthBy = wAuthBy, @wInternalRemark = wInternalRemark, @wGroupNo = wGroupNo, @wAgentNo = wAgentNo, @wAgentCode_Src = wAgentCode_Src, @wAgentCode_Old = wAgentCode_Old, 
		@wShareGrp = wShareGrp, @wAgentCode_Display = wAgentCode_Display, @wInternalUse = wInternalUse, @wAcctType = wAcctType, @wAppliedBy = wAppliedBy, @wTitle = wTitle, @wTitleOther = wTitleOther, 
		@wLastName = wLastName, @wFirstName = wFirstName, @wPinyin = wPinyin, @wPhoneOthers = wPhoneOthers, @wPhoneSameAsSms = wPhoneSameAsSms, @wSmsTested = wSmsTested, @wWeibo = wWeibo, @wQQ = wQQ, 
		@wFacebook = wFacebook, @wOtherSocialMedia = wOtherSocialMedia, @wPostalCode = wPostalCode, @wStaffReferral = wStaffReferral, @wSpokenLang = wSpokenLang, @wSpokenOther = wSpokenOther, 
		@wWrittenLang = wWrittenLang, @wContactMethod = wContactMethod, @wHasNameCard = wHasNameCard, @wDtCrt = wDtCrt, @wDtApproved = wDtApproved, @wCountry = wCountry, @wTempAppId = wTempAppId, 
		@wPassptExpiry = wPassptExpiry, @wApprovedby = wApprovedby, @wCrtby = wCrtby, @wCanBeElite = wCanBeElite, @wIsInterestedInGoft = wIsInterestedInGoft, @wIsBindingMobileSunApps = wIsBindingMobileSunApps, 
		@wIsNameCardProvided = wIsNameCardProvided, @wOverseasVIPExp = wOverseasVIPExp, @wOverseasVIPExpDtl = wOverseasVIPExpDtl, @wAgentType = wAgentType, @wLevelType = wLevelType, 
		@wHoldStoreCashChip = wHoldStoreCashChip, @wOperateAppsPwd = wOperateAppsPwd, @wFailCnt = wFailCnt, @wOperateAppsDeviceID = wOperateAppsDeviceID, @wTelSMS_OpIntroducer = wTelSMS_OpIntroducer, 
		@wStoreNegativeAmt = wStoreNegativeAmt, @wIVRPwd = wIVRPwd, @wOccupation = wOccupation, @wAssetsReport = wAssetsReport, @wOverseasTimes = wOverseasTimes, @wOverseasArea = wOverseasArea, 
		@wOverseasFrequency = wOverseasFrequency, @wOtherCageCredit = wOtherCageCredit, @wOtherCage = wOtherCage, @wOtherCageType = wOtherCageType, @wPost = wPost, @wAuShopping = wAuShopping, 
		@wTelSMS_Foreign = wTelSMS_Foreign, @wCounty = wCounty, @wIOUContractNo = wIOUContractNo, @wCashIOUContractNo = wCashIOUContractNo, @wRelation = wRelation, @wRelativeName = wRelativeName, 
		@wRelativeDepartment = wRelativeDepartment, @wAgentCreateAmt = wAgentCreateAmt, @wOperateBidPwd = wOperateBidPwd, @wPercentAgent = wPercentAgent, @wPercentPlayer = wPercentPlayer, 
		@wIsDirectCreditAcc = wIsDirectCreditAcc, @wNoIVR = wNoIVR, @wImportRid = wImportRid, @wFormNumber = wFormNumber, @wViewGrp = wViewGrp, @wWeChat = wWeChat, @wIDExpireDate = wIDExpireDate, 
		@wExpTerminate = wExpTerminate, @wExpAutoTransfer = wExpAutoTransfer, @wSMS_Remark = wSMS_Remark, @wWhatsapp = wWhatsapp, @wLine = wLine, @wExpireDatetime = wExpireDatetime, 
		@wEliteMember = wEliteMember, @wOthersIDType = wOthersIDType, @wTelebetCurrCode = wTelebetCurrCode, @wIsSysTelbPw = wIsSysTelbPw, @wTelbCashType = wTelbCashType,  
		@wLvl2CreditContractNo= wLvl2CreditContractNo,
		@pIsNeedUpdateAccountType = pIsNeedUpdateAccountType,
		@pUpdDataSource = pUpdDataSource
    FROM
    	#DataSet_Agent

	EXEC sp_xml_removedocument @vDocHandle
		

    SET @wUpdDt = dbo.fnUTC8Now();
    -- initial the columns value for mAgent record
    SET @wSubCode = '';
    --set @wLineGrp = left(@wAgentCode,1);

	-- -reGetting the viewGrp (maybe change if shift line?)
    SELECT
		 @wViewGrp = m.wViewGrp
    FROM
		 mAgent m
    WHERE m.wAgentCodeIn = @wUpLvlAgentCodeIn

	-- Get 原本既AgentType
	SELECT @sAgentTypeOrg = ma.wAgentType FROM dbo.mAgent ma
	WHERE ma.RowID = @RowID

	IF (@sAgentTypeOrg <> @wAgentType) BEGIN
		SET @sIsAccountTypeUpDown = 'Y'
	END

    -- Get Checking LineGrp
    DECLARE @sAgentCode_SrcFormat NVARCHAR(50), @sAgentCode_DisplayFormat NVARCHAR(50), @sCheckLineGrp NVARCHAR(10), @sPrvAgentNo NVARCHAR(20)
    SET @sCheckLineGrp = '';
    IF (SELECT
			COUNT(*)
	   FROM mCompanyLineGrp
	   WHERE wExpireYearMth = ''
		AND wLineGrp = @wLineGrp) > 0
	   BEGIN
		  SET @sCheckLineGrp = @wLineGrp;
	   END
    --------------------------------------------------------------------------------------------------------
    -- if Agent No changed,
    -- **** For wAgentCode_Src *****	
    SELECT
		 @sPrvAgentNo = wGroupNo + wAgentNo
    FROM mAgent
    WHERE wAgentCodeIn = @wAgentCodeIn;
    IF (@wType IN ('AGENT', 'STORE', 'STOREC')
    AND @sPrvAgentNo <> @wGroupNo + @wAgentNo)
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
		  SET @wAgentCode_Src = REPLACE(REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @wGroupNo), '<wAgentNo>', @wAgentNo), '<wShareGrp>', ISNULL(@wShareGrp, ''));
	   END

    -- **** For wAgentCode_Display [(<wShareGrp>) <wAgentCode>] *****	
    IF (@wType IN ('AGENT', 'STORE', 'STOREC'))
	   BEGIN
		  SELECT
			    @sAgentCode_DisplayFormat = wValue
		  FROM mSysTable
		  WHERE wType = 'COMP_CTRL'
		    AND wItemCode IN ('AGENTCODE_FORMAT_DISPLAY' + (CASE WHEN @sCheckLineGrp <> '' THEN '_' + @sCheckLineGrp ELSE '' END));
		  IF (@sAgentCode_DisplayFormat IS NULL
		   OR @wType != 'AGENT'
		   OR @wAgentLevel = 1)
			 BEGIN
				SET @sAgentCode_DisplayFormat = '<wAgentCode>'
			 END
		  SET @wAgentCode_Display = REPLACE(REPLACE(@sAgentCode_DisplayFormat, '<wShareGrp>', ISNULL(@wShareGrp, '')), '<wAgentCode>', @wAgentCode);
	   END

    --------------------------------------------------------------------------------------------------------
    -- get Agent Sort1, Sort2, Sort3
    SET @vSortCount = 0;
    SET @vSortLen = LEN(@wAgentNo);
    SET @vSortSwitch = 0;
    SET @vSortCurType = 0;
    SET @vSortGetType = 0;
    SET @vSort1 = '';
    SET @vSort2 = '';
    SET @vSort3 = '';
    SET @vPartChar = '';
    --
    IF (@wGroupNo != '')
	   BEGIN
		  -- SET @sSort1 = isnull(@sShareGrp,'') + @sGroupNo;  -- use after all report using wAgentCode_Display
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
	
	IF @sBeginTranCount = 0 BEGIN
	    BEGIN TRAN
	END

		IF @pAction in ('I', 'U') BEGIN
			DECLARE @sAuthCheckCount INT,
					@sAgentCheckCount INT,
					@sXmlCheckCount INT,
					@sMDBossCheckCount INT

			-- Auth
			SELECT @sAuthCheckCount = COUNT(ma.wAgentCodeIn)
				FROM dbo.mAgent ma
				INNER JOIN #DataSet_Agent ds 
					ON ma.wUpLvlAgentCodeIn = ds.wUpLvlAgentCodeIn --OP#17353 && OP#17113_Fixbug 20180321 CASE WHEN ds.wType = 'AGENT' THEN ds.wAgentCodeIn ELSE ds.wUpLvlAgentCodeIn END
						AND ma.wAgentCodeIn != ds.wAgentCodeIn
				where (ds.wNickName = ma.wCName)
					AND ma.wNickName != ''
					AND ma.wType='AUTH'		--OP#17353 && OP#17113_Fixbug 20180321 						
			
			-- Agent
			SELECT @sAgentCheckCount = COUNT(ma.wAgentCodeIn) 
				FROM dbo.mAgent ma
				INNER JOIN #DataSet_Agent ds 
					--ON ma.wAgentCodeIn = CASE WHEN ds.wType = 'AGENT' THEN ds.wAgentCodeIn ELSE ds.wUpLvlAgentCodeIn END
					ON ma.wAgentCodeIn = CASE WHEN ds.wType = 'AGENT' THEN ds.wUpLvlAgentCodeIn  ELSE ds.wAgentCodeIn END  -- --OP#17353 && OP#17113_Fixbug 20180321 					
						AND ma.wAgentCodeIn != ds.wAgentCodeIn
				where (ds.wNickName = ma.wCName)
					AND ma.wNickName != ''

			-- MDBoss
				SELECT @sMDBossCheckCount = COUNT(ma.wAgentCodeIn) 
				FROM dbo.mAgent ma
				INNER JOIN dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wUpLvlAgentCodeIn
				INNER JOIN #DataSet_Agent ds ON ma.wUpLvlAgentCodeIn = ds.wUpLvlAgentCodeIn AND ma.wAgentCodeIn != ds.wAgentCodeIn
				where ma.wStatus = 'A'
		        AND ma.wAuthIdentity = 'MDBOSS'
			    AND ds.wAuthIdentity = 'MDBOSS'
		        AND mae.wIsPatron = 'Y'

			-- 對自己
			SELECT @sXmlCheckCount = COUNT(ds.RowID) FROM #DataSet_agent ds WHERE ds.wNickName = ds.wCName

			-- OP#17353 && OP#17113_Fixbug 20180321
			--IF (ISNULL(@sAuthCheckCount, 0) + ISNULL(@sAgentCheckCount, 0) + ISNULL(@sXmlCheckCount, 0)) > 0
			--BEGIN
			--	SET @pRtnCode = 1;
			--	RAISERROR (N'暱稱不能與[戶主]或[授權人] 其中一個名稱相同', 16, 1);
			--END

			--OP#17353 && OP#17113_Fixbug 20180321
			IF (ISNULL(@sAuthCheckCount, 0)) > 0
			BEGIN
				SET @pRtnCode = 1;
				RAISERROR (N'暱稱不能與[授權人]或[幕後老闆]或[幕佬 - MD提供] 名稱相同', 16, 1);		
			END

			--OP#17353 && OP#17113_Fixbug 20180321
			IF (ISNULL(@sAgentCheckCount, 0)) > 0
			BEGIN
				SET @pRtnCode = 1;
				RAISERROR (N'暱稱不能與[上線]名稱相同', 16, 1);		
			END

			--OP#17353 && OP#17113_Fixbug 20180321
			IF (ISNULL(@sXmlCheckCount, 0)) > 0
			BEGIN
				SET @pRtnCode = 1;
				RAISERROR (N'暱稱不能與[戶主]名稱相同', 16, 1);		
			END

			--Check if has MDBoss
				IF (ISNULL(@sMDBossCheckCount, 0)) > 0
			BEGIN
				SET @pRtnCode = 1;
				RAISERROR (N'[幕佬 - MD提供]不能多於一個', 16, 1);		
			END

			--special agent not allow update status
			IF ((SELECT TOP 1 IIF(mt.wStatus=tmp.wStatus,'Y','N') 
			FROM dbo.mAgent mt 
			INNER join #DataSet_agent tmp 
			ON mt.RowID = tmp.RowID 
			WHERE mt.wAgentCode_Old IN (
				'XX5922'
				,'ZZ28180'
				,'ZZ16184'
				,'XX21737'
				,'XX27175'
				,'JJ40670'
				)			
			)='N')
			BEGIN
				SET @pRtnCode = 1;
				RAISERROR (N'戶口已鎖定', 16, 1);	
			END
			
			----------------------------------------------------------------------------------------------
			-- 2020-12-09 JJ4951 cant set to Active
			IF (@wAgentCodeIn = '3400031211' AND @wStatus = 'A') BEGIN
				SET @pRtnCode = 1
				SET @pErrMessage = N'不能設定為活躍'
				RAISERROR (@pErrMessage, 11, 1)
			END
			
			--Check CF_INACTIVE Label
			IF (SELECT COUNT(1) FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @wAgentCodeIn AND mai.wType = 'CF_INACTIVE' AND mai.wValue = 'Y') > 0
			BEGIN
				SET @pRtnCode = 1;
				RAISERROR (N'合資不活躍不能修改', 16, 1);		
			END

			IF (@wType = 'AUTH')
			BEGIN
				IF (SELECT COUNT(1) FROM dbo.mAgentIdentity mai WHERE mai.wAgentCodeIn = @wUpLvlAgentCodeIn AND mai.wType = 'CF_INACTIVE' AND mai.wValue = 'Y') > 0
				 OR (SELECT COUNT(1) FROM dbo.mAgent ma WHERE ma.wAgentCodeIn = @wUpLvlAgentCodeIn AND ma.wStatus <> 'A') > 0
				BEGIN
					SET @pRtnCode = 1;
					RAISERROR (N'戶口合資不活躍不能修改', 16, 1);		
				END
			END

	    END
	
		-- Get Original Data For TranLog	 
		SET @sAgentXMLOrg =
				(SELECT TOP 1 * 
					FROM [dbo].[mAgent]
					WHERE RowID = @RowID
						FOR XML RAW('Record'), ROOT('DataSet'));
		-- Update
	   IF @pAction = 'U'
	   BEGIN
		  -- Get Original Data
		  SELECT
			    @vOrgAgentCode = wAgentCode,
			    @vOrgAgentCName = wCName,
			    @vOrgAgentEName = wEName,
				@vOrgStoreNegativeAmt = isnull(wStoreNegativeAmt, 0)
		  FROM mAgent
		  WHERE RowID = @RowID;

		  -- Check if IOUContractNo is modified
		  SELECT
			 @sIsContractNoChanged = 'Y'
			 --@sIOUContractNo = sds.wIOUContractNo,
			 --@sAgentCodeIn = ma.wAgentCodeIn
		  FROM dbo.mAgent AS ma
		  INNER JOIN #DataSet_agent AS sds ON sds.wAgentCodeIn = ma.wAgentCodeIn
								    AND sds.wIOUContractNo <> ma.wIOUContractNo;

		----2019-11-14_12:19:24  從需要更新的會籍wAccountType的地方改, 才會Update wAccountType
		UPDATE tmp
			SET wAccountType = IIF(ISNULL(tmp.pIsNeedUpdateAccountType,'') = 'Y',tmp.wAccountType, ma.wAccountType)
		FROM
            #DataSet_agent tmp 	
            INNER JOIN
				mAgent ma
            ON ma.wAgentCodeIn = tmp.wAgentCodeIn;
					
		  SET @oldStatus = (SELECT a.wStatus FROM mAgent a           
						   INNER JOIN
            			   #DataSet_agent tmp ON a.wAgentCodeIn = tmp.wAgentCodeIn);

			IF ((SELECT TOP 1 IIF(mt.wStatus=tmp.wStatus,'Y','N') FROM dbo.mAgent mt inner join #DataSet_agent tmp ON mt.RowID = tmp.RowID )='N')
			BEGIN
			  DECLARE @sAgentStatusTableName	VARCHAR(50) = 'mAgentStatusLog',
					  @pMainCompNo BIGINT,
					  @sAgentStatusRowID		BIGINT	  = 0;					 
 
  
			  EXEC spa.GetRowID @pRowCompNo, @sAgentStatusTableName, @sAgentStatusRowID OUTPUT;	  
			  	INSERT INTO dbo.mAgentStatusLog
					(
						RowID,
						wAgentCodeIn,
						wCompNo,
						wCageCodeIn,
						wStatus,
						wStatus_org,
						wAuthBy,
						wUpdBy,
						wUpdDt
					)
					SELECT @sAgentStatusRowID,
					tmp.wAgentCodeIn,
					tmp.wCompNo,
					tmp.wCageCodeIn,
					tmp.wStatus,
					mt.wStatus,
					tmp.wAuthBy,
					tmp.wUpdBy,
					tmp.wUpdDt
					 FROM #DataSet_agent tmp 
					INNER JOIN [dbo].[mAgent] mt ON tmp.wAgentCodeIn=mt.wAgentCodeIn
			END	   
						   
						   	
											  
		  -- Update Data
			UPDATE
            	a
            SET
            	--RowID = tmp.RowID, 
                wCompNo = tmp.wCompNo, wCageCodeIn = tmp.wCageCodeIn, wAgentCode = tmp.wAgentCode, wSubCode = tmp.wSubCode, wAgentCodeIn = tmp.wAgentCodeIn, wCName = tmp.wCName, wEName = tmp.wEName, 
				wNickName = tmp.wNickName, wSex = tmp.wSex, wBirthDate = tmp.wBirthDate, wAddress = tmp.wAddress, wTel = tmp.wTel, wTelSMS = tmp.wTelSMS, wTelSMS_Roll = tmp.wTelSMS_Roll, wIDType = tmp.wIDType, 
				wIDNo = tmp.wIDNo, wNationality = tmp.wNationality, wProvince = tmp.wProvince, wLang1 = tmp.wLang1, wLang2 = tmp.wLang2, wEmail = tmp.wEmail, wRemark = tmp.wRemark, wGroupRemark = tmp.wGroupRemark, 
				wWebPassword = tmp.wWebPassword, wAgentLevel = tmp.wAgentLevel, wUpLvlAgentCodeIn = tmp.wUpLvlAgentCodeIn, wIntroducerCodeIn = tmp.wIntroducerCodeIn, wIntroducerCodeIn2 = tmp.wIntroducerCodeIn2, 
				wIntroducerRemark = tmp.wIntroducerRemark, wAllLevelAgentCodeIn = tmp.wAllLevelAgentCodeIn, wMemberCardNo = tmp.wMemberCardNo, wAuComm = tmp.wAuComm, wAuStore = tmp.wAuStore, wAuIOU = tmp.wAuIOU, 
				wAuRoom = tmp.wAuRoom, wAuTicket = tmp.wAuTicket, wAuExp = tmp.wAuExp, wAuStoreBook = tmp.wAuStoreBook, wAuOther = tmp.wAuOther, wAuOtherRemark = tmp.wAuOtherRemark, 
				wRelateAgentCodeIn = tmp.wRelateAgentCodeIn, wAccountType = tmp.wAccountType, wAccountType1 = tmp.wAccountType1, wCreateDate = tmp.wCreateDate, wTerminateDate = tmp.wTerminateDate, 
				wLineGrp = tmp.wLineGrp, wStatus = tmp.wStatus, wCurAgentCodeIn = tmp.wCurAgentCodeIn, wCurAgentCode = tmp.wCurAgentCode, wType = tmp.wType, wUpdBy = tmp.wUpdBy, wUpdDt = tmp.wUpdDt, 
				wTelSMS_IOU = tmp.wTelSMS_IOU, wStoreLock = tmp.wStoreLock, wStoreNegative = tmp.wStoreNegative, wSort1 = tmp.wSort1, wSort2 = tmp.wSort2, wSort3 = tmp.wSort3, wShareJoinDate = tmp.wShareJoinDate, 
				wIsShareGrp = tmp.wIsShareGrp, wShareLevel = tmp.wShareLevel, wStoreAmt = tmp.wStoreAmt, wStoreNoInt = tmp.wStoreNoInt, wTelSMS_Exp = tmp.wTelSMS_Exp, wSmsSingleRoom = tmp.wSmsSingleRoom, 
				wTelOther = tmp.wTelOther, wIntroducerStaff = tmp.wIntroducerStaff, wAuthIdentity = tmp.wAuthIdentity, wCity = tmp.wCity, wAuthBy = tmp.wAuthBy, wInternalRemark = tmp.wInternalRemark, 
				wGroupNo = tmp.wGroupNo, wAgentNo = tmp.wAgentNo, wAgentCode_Src = tmp.wAgentCode_Src, wAgentCode_Old = tmp.wAgentCode_Old, wShareGrp = tmp.wShareGrp, wAgentCode_Display = tmp.wAgentCode_Display, 
				wInternalUse = tmp.wInternalUse, wAcctType = tmp.wAcctType, wAppliedBy = tmp.wAppliedBy, wTitle = tmp.wTitle, wTitleOther = tmp.wTitleOther, wLastName = tmp.wLastName, wFirstName = tmp.wFirstName, 
				wPinyin = tmp.wPinyin, wPhoneOthers = tmp.wPhoneOthers, wPhoneSameAsSms = tmp.wPhoneSameAsSms, wSmsTested = tmp.wSmsTested, wWeibo = tmp.wWeibo, wQQ = tmp.wQQ, wFacebook = tmp.wFacebook, 
				wOtherSocialMedia = tmp.wOtherSocialMedia, wPostalCode = tmp.wPostalCode, wStaffReferral = tmp.wStaffReferral, wSpokenLang = tmp.wSpokenLang, wSpokenOther = tmp.wSpokenOther, 
				wWrittenLang = tmp.wWrittenLang, wContactMethod = tmp.wContactMethod, wHasNameCard = tmp.wHasNameCard, wDtCrt = tmp.wDtCrt, wDtApproved = tmp.wDtApproved, wCountry = tmp.wCountry, 
				wTempAppId = tmp.wTempAppId, wPassptExpiry = tmp.wPassptExpiry, wApprovedby = tmp.wApprovedby, wCrtby = tmp.wCrtby, wCanBeElite = tmp.wCanBeElite, wIsInterestedInGoft = tmp.wIsInterestedInGoft, 
				wIsBindingMobileSunApps = tmp.wIsBindingMobileSunApps, wIsNameCardProvided = tmp.wIsNameCardProvided, wOverseasVIPExp = tmp.wOverseasVIPExp, wOverseasVIPExpDtl = tmp.wOverseasVIPExpDtl, 
				wAgentType = tmp.wAgentType, wLevelType = tmp.wLevelType, wHoldStoreCashChip = tmp.wHoldStoreCashChip, wOperateAppsPwd = tmp.wOperateAppsPwd, wFailCnt = tmp.wFailCnt, 
				wOperateAppsDeviceID = tmp.wOperateAppsDeviceID, wTelSMS_OpIntroducer = tmp.wTelSMS_OpIntroducer, wStoreNegativeAmt = tmp.wStoreNegativeAmt, 
                --wIVRPwd = tmp.wIVRPwd, 
                wIVRPwd = CASE WHEN ISNULL(tmp.wIVRPwd, '') = '' THEN a.wIVRPwd ELSE tmp.wIVRPwd END,
                wOccupation = tmp.wOccupation, wAssetsReport = tmp.wAssetsReport, wOverseasTimes = tmp.wOverseasTimes, wOverseasArea = tmp.wOverseasArea, wOverseasFrequency = tmp.wOverseasFrequency, 
				wOtherCageCredit = tmp.wOtherCageCredit, wOtherCage = tmp.wOtherCage, wOtherCageType = tmp.wOtherCageType, wPost = tmp.wPost, wAuShopping = tmp.wAuShopping, wTelSMS_Foreign = tmp.wTelSMS_Foreign, 
				wCounty = tmp.wCounty, wIOUContractNo = tmp.wIOUContractNo, wCashIOUContractNo = tmp.wCashIOUContractNo, wRelation = tmp.wRelation, wRelativeName = tmp.wRelativeName, 
				wRelativeDepartment = tmp.wRelativeDepartment, wAgentCreateAmt = tmp.wAgentCreateAmt, wOperateBidPwd = tmp.wOperateBidPwd, wPercentAgent = tmp.wPercentAgent, wPercentPlayer = tmp.wPercentPlayer, 
				wIsDirectCreditAcc = [dbo].[fnCheckIsDirectCreditAcc](tmp.wAgentCodeIn, tmp.wShareGrp, tmp.wShareLevel, tmp.wType, tmp.wAgentLevel, tmp.wIOUContractNo),
				--(CASE WHEN ((tmp.wShareGrp IN ('AA', 'XX', 'ZZ', 'EO', 'JJ', 'XBD') AND tmp.wType = 'AGENT' AND tmp.wAgentLevel = 3) OR tmp.wIOUContractNo <> '') THEN 'Y' ELSE 'N' END), 
				wNoIVR = tmp.wNoIVR, wImportRid = tmp.wImportRid, wFormNumber = tmp.wFormNumber, wViewGrp = tmp.wViewGrp, wWeChat = tmp.wWeChat, wIDExpireDate = tmp.wIDExpireDate, wExpTerminate = tmp.wExpTerminate, 
				wExpAutoTransfer = tmp.wExpAutoTransfer, wSMS_Remark = tmp.wSMS_Remark, wWhatsapp = tmp.wWhatsapp, wLine = tmp.wLine, wExpireDatetime = tmp.wExpireDatetime, wEliteMember = tmp.wEliteMember, 
				wOthersIDType = tmp.wOthersIDType, wTelebetCurrCode = tmp.wTelebetCurrCode, wIsSysTelbPw = tmp.wIsSysTelbPw, wTelbCashType = tmp.wTelbCashType, wLvl2CreditContractNo= tmp.wLvl2CreditContractNo				
            FROM
            	mAgent a
            INNER JOIN
            	#DataSet_agent tmp ON a.wAgentCodeIn = tmp.wAgentCodeIn;


		  IF(@oldStatus = 'I' AND (select tmp.wStatus from #DataSet_Agent tmp) = 'A')
		  BEGIN
			  UPDATE mae
			  SET mae.wStatusRecoverCount = ISNULL(mae.wStatusRecoverCount, 0) + 1
			  FROM mAgentExt mae
			  INNER JOIN
			  #DataSet_agent tmp ON mae.wAgentCodeIn = tmp.wAgentCodeIn
			  WHERE mae.wAgentCodeIn = tmp.wAgentCodeIn
		  END;

		  -- Update Rove Data
		  --off by jacky confirm by luis 2018-03-20
		  --UPDATE eri
		  --SET
			 --eri.wCName = ISNULL(@wCName, ''),
			 --eri.wEName = ISNULL(@wEName, ''),
			 --eri.wELastName = ISNULL(@wLastName, ''),
			 --eri.wEFirstName = ISNULL(@wFirstName, ''),
			 --eri.wGender = ISNULL(@wSex, ' '),
			 --eri.wIDType = ISNULL(@wIDType, ''),
			 --eri.wIDExpiryDate = @wPassptExpiry,
			 --eri.wIDNo = ISNULL(@wIDNo, ''),
			 --eri.wNationality = ISNULL(@wNationality, ''),
			 --eri.wOccupation = ISNULL(@wOccupation, ''),
			 --eri.wCountry = ISNULL(@wCountry, ''),
			 --eri.wBirthDate = @wBirthDate,
			 --eri.wBirthPlace = CASE
				--			    WHEN (@wProvince = '10000000010031') THEN 'TWN'
				--			    WHEN (@wProvince = '10000000010032') THEN 'HKG'
				--			    WHEN (@wProvince = '10000000010033') THEN 'MAC'
				--			    WHEN ISNULL(@wProvince, '') <> '' THEN 'CHN'
				--			    ELSE ''
				--		    END,
			 --eri.wUpdDt = @wUpdDt,
			 --eri.wUpdBy = @wUpdBy
		  --FROM dbo.eRoveIdentity AS eri
		  --WHERE eri.wAgentCodeIn = @wAgentCodeIn
			 --  AND eri.wStatus = 'A' AND 
			 --  (
			 --  eri.wCName != ISNULL(@wCName, '')
				--or eri.wEName != ISNULL(@wEName, '')
				--or eri.wELastName != ISNULL(@wLastName, '')
				--or eri.wEFirstName != ISNULL(@wFirstName, '')
				--or eri.wGender != ISNULL(@wSex, ' ')
				--or eri.wIDType != ISNULL(@wIDType, '')
				--or eri.wIDExpiryDate != @wPassptExpiry
				--or eri.wIDNo != ISNULL(@wIDNo, '')
				--or eri.wNationality != ISNULL(@wNationality, '')
				--or eri.wOccupation != ISNULL(@wOccupation, '')
				--or eri.wCountry != ISNULL(@wCountry, '')
				--or eri.wBirthDate != @wBirthDate
				--or eri.wBirthPlace != CASE
				--			    WHEN (@wProvince = '10000000010031') THEN 'TWN'
				--			    WHEN (@wProvince = '10000000010032') THEN 'HKG'
				--			    WHEN (@wProvince = '10000000010033') THEN 'MAC'
				--			    WHEN ISNULL(@wProvince, '') <> '' THEN 'CHN'
				--			    ELSE ''
				--		    END
			 --  )

		  -- Update the IOUContractNo to all ACTIVE CreditTran
		  IF @sIsContractNoChanged = 'Y'
		  BEGIN
			 DECLARE
				@sDirectCreditExpiryDay INT,
				@pRtnRowID	    BIGINT,
				@sCreditTranXML XML;

			 SELECT @sDirectCreditExpiryDay = mst.wValue FROM dbo.mSysTable mst WHERE mst.wItemCode = 'DIRECTCREDITEXPIRYDAY';

			 SELECT * INTO #sCreditTran FROM dbo.eCreditTran AS ect WHERE ect.wAgentCodeIn = @wAgentCodeIn AND ect.wStatus = 'O';

			 UPDATE sct
			 SET
				sct.wIOUContractNo = @wIOUContractNo,
				sct.wUpdDt = @wUpdDt,
				sct.wUpdBy = @wUpdBy,
				sct.wCreditExpiryDate = CASE WHEN ISNULL(@wIOUContractNo, '') <> '' THEN DATEADD(DAY, @sDirectCreditExpiryDay, sct.wCurDateTime) ELSE NULL END
			 FROM #sCreditTran AS sct;

			 SET @sCreditTranXML = (SELECT * FROM #sCreditTran AS sct FOR XML RAW('Record'), ROOT('DataSet'));

			 DECLARE @cErrCode INT = 0,
				    @cErrMsg NVARCHAR(200) = '';

			 EXEC spa.SetCreditTran
				@pXML = @sCreditTranXML,
				@pActionType = 'I',
				@pMainCompNo = @pRowCompNo,
				@pNonceToken = N'',
				@pRtnTable = 'N',
				@pRtnRowID = @pRtnRowID OUTPUT,
				@pErrCode = @cErrCode OUTPUT,
				@pErrMsg = @cErrMsg OUTPUT;

			 IF @cErrCode <> 0
				RAISERROR(@cErrMsg, 16, 1);
		  END;

		  IF @wType = 'agent'
			 BEGIN
				-- if agent account terminate, also terminate the agentCard
				IF @wStatus = 'T'
				    BEGIN
					   UPDATE mAgentCard
					   SET
						  wStatus = 'T'
					   WHERE
						    wAgentCodeIn = @wAgentCodeIn
				    END

				-- update auth (wAgentCode, wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old)
				UPDATE mAgent
				SET
				    wAgentCode = @wAgentCode,
				    wGroupNo = @wGroupNo,
				    wAgentNo = @wAgentNo,
				    wAgentCode_Src = @wAgentCode_Src,
				    wAgentCode_Old = @wAgentCode_Old,
				    wAgentCode_Display = @wAgentCode_Display,
				    wShareGrp = @wShareGrp
				WHERE
					 wType = 'AUTH'
				  AND wUpLvlAgentCodeIn = @wAgentCodeIn
			 END
	/************************************************/
	END

    -- Delete    
	IF @pAction = 'D' BEGIN
				  SELECT
					    @wAgentCodeIn = wAgentCodeIn,
					    @wCompNo = wCompNo,
					    @wCageCodeIn = wCageCodeIn,
					    @wSubCode = wSubCode,
					    @wCName = wCName,
					    @wEName = wEName,
					    @wType = wType,
					    @wStatus = wStatus,
					    @wIsShareGrp = wIsShareGrp,
					    @wShareLevel = wShareLevel
				  FROM mAgent
				  WHERE RowID = @RowID
				  DELETE FROM mAgentLevel
				  WHERE
					   wAgentCodeIn = @wAgentCodeIn
				  DELETE FROM mAgent
				  WHERE
					   wAgentCodeIn = @wAgentCodeIn

	END
  
	-- Update eUsrSMSTel     
	EXEC spa.SetUsrSMSTel @pUsrSMSTel,@pRowCompNo,NULL,@pRtnCode OUTPUT,@pErrMessage OUTPUT, 'N'

    -- Update eUsrSMSGroupSet             
	EXEC spa.SetUsrSMSGroupSet @pUsrSMSGroupSet,@pRowCompNo,NULL,@pRtnCode OUTPUT,@pErrMessage OUTPUT, 'N'

	--2019-07-12 同步推廣信息設定到app個人化設定
	IF (SUNERP.[dbo].[fnGetAgentIsShare](@wAgentCodeIn,'Y') = 'Y') OR  (SUNERP.[dbo].[fnGetAgentIsShare](@wAgentCodeIn,'N') = 'Y' )  BEGIN
		;WITH cteDownSet AS (
			SELECT ISNULL(ap.RowID,0) AS RowID,ma.wAgentCodeIn AS AgentCodeIn, 
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceivePromoSMS,'N'),ISNULL(ap.IsReceivePromoSMS,'N')) AS IsReceivePromoSMS, 
			ISNULL(ap.IsDefaultSetting,'Y') AS IsDefaultSetting,
			ISNULL(ap.IsBeforeMarkerNotify,'N') AS IsBeforeMarkerNotify, ISNULL(ap.IsHoldCredit,'N') AS IsHoldCredit, 
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.MarkerReturnDay,0),ISNULL(ap.MarkerReturnDay,0))  AS MarkerReturnDay, 
			IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsMappingAssistantContact,'N'),ISNULL(ap.IsMappingAssistantContact,'N')) AS IsMappingAssistantContact, 
			ISNULL(ap.IsChipIOrCashNotify,'N') AS IsChipIOrCashNotify,
            IIF(ISNULL(ap.IsDefaultSetting,'Y') = 'Y',ISNULL(aplvl.IsReceiveCashCheckInSMS,'N'),ISNULL(ap.IsReceiveCashCheckInSMS,'N')) AS IsReceiveCashCheckInSMS
			FROM RollsMary.dbo.mAgent ma WITH(NOLOCK)
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet ap WITH(NOLOCK)
						ON ap.AgentCodeIn = ma.wAgentCodeIn
						AND ap.RecStatus = 'A'  
						AND ap.ProfileTranType = 'I'
			LEFT JOIN SUNERP.dbo.AgentProfileConditionSet aplvl WITH(NOLOCK)
						ON aplvl.AgentCodeIn = ma.wUpLvlAgentCodeIn
						AND aplvl.RecStatus = 'A'
						AND aplvl.ProfileTranType = 'D'
			WHERE ma.wAgentCodeIn = @wAgentCodeIn
		),cteSMSGroupSet AS (
			SELECT wAgentCodeIn = @wAgentCodeIn , wStatus = MAX(CASE WHEN ISNULL(us1.wStatus,'T') = 'T' AND ISNULL(us2.wStatus,'T') = 'T' THEN 'T' ELSE 'A' END) 
			FROM (SELECT wAgentCodeIn = @wAgentCodeIn) ma
			LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us1 ON ma.wAgentCodeIn =  us1.wAgentCodeIn AND us1.wSMSGrp = 'SMS_GRP_PROMO' AND us1.wOutputType = 'APP_UO'
			LEFT JOIN [RollsMary].dbo.eUsrSMSGroupSet us2 ON ma.wAgentCodeIn = us2.wAgentCodeIn AND us2.wSMSGrp = 'SMS_GRP_PROMO' AND us2.wOutputType = 'SMS_UO' 
		)
		SELECT  ds.RowID, ds.AgentCodeIn, ProfileTranType = 'I', IsDefaultSetting = 'N', 
			    ds.IsBeforeMarkerNotify, ds.IsHoldCredit,  
				ds.MarkerReturnDay, 
				ds.IsMappingAssistantContact, 
				ds.IsChipIOrCashNotify, 
				ds.IsReceiveCashCheckInSMS, 
				IsReceivePromoSMS = (CASE WHEN us.wStatus = 'A' THEN 'Y' ELSE 'N' END), 
				RecStatus = 'A', UpdBy = @wUpdBy,RecordState = CASE WHEN ds.RowID = 0 THEN 'I' ELSE 'U' END
        INTO #SetAgentUpdate_AgentProfileConditionSetTemp
		FROM cteDownSet ds
		INNER JOIN cteSMSGroupSet us ON ds.AgentCodeIn = us.wAgentCodeIn
		WHERE ds.IsReceivePromoSMS <> (CASE WHEN us.wStatus = 'A' THEN 'Y' ELSE 'N' END)

		IF EXISTS(SELECT 1 FROM #SetAgentUpdate_AgentProfileConditionSetTemp) BEGIN
			DECLARE @sProcessJson NVARCHAR(MAX),
			        @sBaseJson NVARCHAR(MAX) = N'{
										"TestMode": "0",
										"NonceToken": "",
										"LastUpdDT": ""
										}';
			SELECT @sProcessJson = (SELECT *,CreditAction = 'SYNC' FROM #SetAgentUpdate_AgentProfileConditionSetTemp FOR JSON PATH);

			EXEC SUNERP.[spa].[SetProcessAgentProfileConditionSet] @sBaseJson,@sProcessJson, 0 ,'N',@pRtnCode OUTPUT,@pErrMessage OUTPUT;

			IF @pRtnCode <> 0 BEGIN
				RAISERROR(@pErrMessage,16,1);
			END
		END
	END	
	  
    --Tran Log
	SELECT @sAgentXmlNew =
				(SELECT TOP 1 *,
						@pLogDetail AS LogDetail
					FROM [dbo].[mAgent]
					WHERE RowID = @RowID
						FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC [spa].[ProcessTranLog] 'mAgent', @RowID, @pAction, @sAgentXmlNew, @sAgentXMLOrg, @pRtnCode OUTPUT, @pErrMessage OUTPUT;
	
	-- VIP(OP#20718 生日系統需要拎mary 最新數據，Mary update 資料時要call 下 CRM SP)
	EXEC [CRM].[spa].[SetVIPPersonForAgent] @wAgentCodeIn

	-- Call升降級
	--2019-11-28,OP#32175, OP#34846 用於計算尊華會升降級, FEATURE [新會籍] 尊悅條件更新，原本調用spa.DailyAgentAccountTypeUpDownV4計算升降級,現改爲spa.ImmediatelyAgentAccountTypeUpDownV4
	IF (@sIsAccountTypeUpDown = 'Y')
	BEGIN
		DECLARE 
			@sSpParam			NVARCHAR(MAX),
			@sRowID				BIGINT,
			@sSpJson            NVARCHAR(MAX);

        --2019-12-02 OP#32175, OP#34846 更新調用 ImmediatelyAgentAccountTypeUpDownV4 Format
		SELECT @sSpJson = (
			SELECT pDate = NULL, TestModel = 0, UpdDataSource = 'spa.SetAgentUpdate',
				   UpdDataAction = 'CHANGE_RULEGROUP', UpdDataTableName = 'mAgent', UpdDataTableRid = @RowID,
				   Remark = N'轉換身份會籍更新',SysRemark = CONCAT(N'#RF105 轉換身份 Ref#', @RowID) ,UpdBy = @wUpdBy,
				   ReturnResultSet = 'Y'
				   FOR JSON PATH, WITHOUT_ARRAY_WRAPPER
			);
       SET @sSpParam = CONCAT('@pAgentList=''', @wAgentCodeIn,'''', ', @pJson=N''',@sSpJson,  '''');
		--SET @sSpParam = '@pAgentList=''' + @wAgentCodeIn + '''' + 
		--				', @pJson=' +'''{"Data":NULL,'+
		--				'"TestModel":0,
		--				"UpdDataSource":"spa.SetAgentUpdate",
		--				"UpdDataAction": "MANUAL_CHG_ACCT_TYPE",
		--				"UpdDataTableName":"mAgent",
		--				"UpdDataTableRid":'+ CONVERT(VARCHAR(20), @RowID)+N',
		--				"Remark":"會籍更新",
		--				"SysRemark":"會籍更新Ref#'+CONVERT(VARCHAR(20), @RowID)+'",
		--				"UpdBy":'+CONVERT(VARCHAR(20), @wUpdBy)+',
		--				"ReturnResultSet":"Y"}''' 
						 
		EXEC spa.GetRowId 10, 'eQueProcs', @sRowID OUTPUT
		INSERT INTO dbo.eQueProcs
		(
			RowID,
			wCompNo,
			wProcsType,
			wSpName,
			wSpParam,
			wStatus,
			wCrtDt,
			wCrtBy,
			wUpdDt,
			wUpdBy,
			wResponse,
			wPriority
		)
		VALUES
		( 
			@sRowID,	--RowId bigint
			10,	-- wCompNo - int
			'AccountTypeUpDown',	-- wProcsType - varchar(50)
			'spa.ImmediatelyAgentAccountTypeUpDownV4',	-- wSpName - varchar(50)
			@sSpParam,	--wSpParam - nvarchar(max)
			'O',	-- wStatus - varchar(1)
			SYSDATETIME(), -- wCrtDt - datetime2(7)
			1000000000, -- wCrtBy - bigint
			SYSDATETIME(), -- wUpdDt - datetime2(7)
			1000000000, -- wUpdBy - bigint
			N'', -- wResponse - nvarchar(max)
			5 -- wPriority - int
		)
	END

	IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
	    COMMIT
	END

	/************************************************/
	-- send Email when agent info change
	--DECLARE @sRecipients VARCHAR(MAX)
	--DECLARE @sSubject NVARCHAR(100)
	--DECLARE @sMessage NVARCHAR(200)
	--BEGIN TRY			 
	--	-----------------------------------------------------------------------------
	--	-- agent code, name changed
	--	SELECT
	--		@sRecipients = wValue
	--	FROM mSysTable
	--	WHERE wItemCode = 'NOTIFY_AG_CHG' AND wType = 'EMAIL'
			 
	--	IF @sRecipients != ''
	--		AND ISNULL(@wAuthIdentity, '') != 'ASSISTANT'
	--		AND ISNULL(@wAuthIdentity, '') != 'BOSS'
	--		AND ISNULL(@wAuthIdentity, '') != 'MDBOSS'
	--		AND (@vOrgAgentCode <> @wAgentCode
	--				OR @vOrgAgentCName <> @wCName
	--				OR @vOrgAgentEName <> @wEName)
	--	BEGIN
	--	SET @sSubject = N'戶口更改 ' + @vOrgAgentCode
	--	SET @sMessage = (CASE WHEN @vOrgAgentCode <> @wAgentCode THEN N'戶口編號 : ' + @vOrgAgentCode + N' -> ' + @wAgentCode + CHAR(13) + CHAR(10) ELSE '' END) + 
	--					(CASE WHEN @vOrgAgentCName <> @wCName THEN N'中文名稱 : ' + @vOrgAgentCName + N' -> ' + @wCName + CHAR(13) + CHAR(10) ELSE '' END) + 
	--					(CASE WHEN @vOrgAgentEName <> @wEName THEN N'英文名稱 : ' + @vOrgAgentEName + N' -> ' + @wEName ELSE '' END) 			
	--	--
	--	EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
	--		@subject = @sSubject,
	--		@body = @sMessage,
	--		@body_format = 'TEXT';
	--	END

	--	-----------------------------------------------------------------------------
	--	-- agent code, name changed
	--	SELECT
	--		@sRecipients = wValue
	--	FROM mSysTable
	--	WHERE wItemCode = 'NOTIFY_AG_CR_CHG' AND wType = 'EMAIL'
			 
	--	IF @sRecipients != ''
	--		AND ISNULL(@wAuthIdentity, '') != 'ASSISTANT'
	--		AND ISNULL(@wAuthIdentity, '') != 'BOSS'
	--		AND ISNULL(@wAuthIdentity, '') != 'MDBOSS'
	--		AND (@vOrgStoreNegativeAmt <> ISNULL(@wStoreNegativeAmt,0))
	--	BEGIN
	--	SET @sSubject = N'戶口可負數更改'
	--	SET @sMessage = N'戶口編號 : ' + @wAgentCode + CHAR(13) + CHAR(10) +
	--					N'戶口名稱 : ' + @wCName + CHAR(13) + CHAR(10) +
	--					N'可負數額 : ' + dbo.FormatNumber(@vOrgStoreNegativeAmt, default, default) + 
	--									N' -> ' + dbo.FormatNumber(ISNULL(@wStoreNegativeAmt,0), default, default) + CHAR(13) + CHAR(10) +
	--					N'經手人 : ' + isnull((select top 1 isnull(wCName,'') + ' (' + wUsrID + ')' from mUsr Where RowID= @wUpdBy),'') + CHAR(13) + CHAR(10) +
	--					N'授權人 : ' + isnull((select top 1 isnull(wCName,'') + ' (' + wUsrID + ')' from mUsr Where RowID= @wAuthBy),'')			
	--	--
	--	EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
	--		@subject = @sSubject,
	--		@body = @sMessage,
	--		@body_format = 'TEXT';
	--	END
	--END TRY
	--BEGIN CATCH
	--END CATCH
	
	/*************************************************/
	-- Process Sync Api
	--EXEC [spa].[SynRecToOtherParties]
	--		@pCompMainNo = @pRowCompNo,
	--		@pActionName = N'AGENT',
	--		@pSyncRefRowID = @RowID,
	--		@pSyncData = NULL,
	--		@pActionType = N'U',
	--		@pErrCode = @vSync_ErrCode OUTPUT,
	--		@pErrMsg = @vSync_ErrMsg OUTPUT	

	/* Move to sp [spa].[SynRecToOtherParties] 
	/*************************************************/
	/******* Sync to CRM API                         */
	/************************************************/
	IF @wType IN ('AGENT','AUTH') AND ISNULL(@wAuthIdentity,'') <> 'MDBOSS' BEGIN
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
		set @dXmlRowId=null
		set @dSyncCRMUrl =null
		set @pErrCode =0
		set @pErrMsg =''
		set @pActionType=@pAction
		set @dSyncCRMUrl =null
		set @dCRMLicKey  =null
		SELECT TOP 1 @dSyncCRMUrl = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_URL';
		SELECT TOP 1 @dCRMLicKey = wValue FROM dbo.mSysTable WHERE wItemCode = 'SYNC_CRM_KEY';
		IF @dSyncCRMUrl IS NOT NULL	and @dCRMLicKey is not null
		BEGIN					
			if @wType='AUTH'
			begin
				Select Top 1 
					@dAgentCodeIn = wAgentCodeIn,
					@dXmlRowId = RowID 
				from 
					dbo.mAgent 
				where wAgentCode =@wAgentCode 
					and wType='AGENT' 
					and wStatus ='A'
			end				
			else				
				Select Top 1 @dAgentCodeIn=wAgentCodeIn, @dXmlRowId=RowID FROM #DataSet_Agent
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

		/* use in Rollsmary 
		IF (@pAction='U' AND @wType IN('AGENT','AUTH','STORE')) OR (@pAction='D' AND @wType IN('AGENT','AUTH')) AND @pIsSyncOthLineGrp = 1
		BEGIN
			EXEC spa.SynRecToOthLineGrp
			--(
				@pCompMainNo	 = @pRowCompNo,
				@pTableName		 = 'mAgent',
				@pRowId			 = @RowID,
				@pActionType	 = @pAction, -- I/U/D
				@pAgentLineGrp	 = @wLineGrp,
				@pSyncType		 = 'AGENTONLY',  --'DEFAULT', 'PHOTOONLY', 'AGENTONLY'
				@pIsPostNow		 = 0,
				@pErrCode		 = @pRtnCode OUTPUT,
				@pErrMsg		 = @pErrMessage OUTPUT
			--)
		END
		IF @pRtnCode <> 0 RAISERROR (@pErrMessage, 16, 1);	
		*/
	*/

    set @pRtnCode = 0
    set @pErrMessage = 'OK'	
    
    RETURN 0
        
END TRY

BEGIN CATCH

	DECLARE 
	    @sErrorNum INT, 
	    @sCatchErrorMessage NVARCHAR(4000), 
	    @xstate INT,
	    @sProcedureName VARCHAR(100),
	    @sRtnCodeLog INT,
	    @sErrMessageLog NVARCHAR(4000)
	        
			 
	SET @sErrorNum = ERROR_NUMBER()
	SET @sCatchErrorMessage = ERROR_MESSAGE()
	SET @xstate = XACT_STATE()
	SET @sProcedureName = OBJECT_NAME(@@PROCID)
			
	IF ISNULL(@pRtnCode, 0) = 0 BEGIN
	    SET @pRtnCode = 999;
	END
	SET @pErrMessage = CONCAT(@pErrMessage, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);

	PRINT @sErrorNum
	PRINT @sCatchErrorMessage

	IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
		-- transaction created within this sp
	    ROLLBACK;
	END

	DECLARE @vLogInfo NVARCHAR(MAX)
	SET @vLogInfo = CAST(@pMAgent AS NVARCHAR(MAX))
	        
	-- Write Log
	EXEC spa.WriteErrorLog @pRowCompNo, @pRowCompNo, @vLogInfo, @pErrMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	
    RETURN -1

END CATCH
--ENDREGION


    IF OBJECT_ID('tempdb..#sCreditTran') IS NOT NULL
    DROP TABLE #sCreditTran;
	IF OBJECT_ID('tempdb..#DataSet_Agent') IS NOT NULL
    DROP TABLE #DataSet_Agent;
	IF OBJECT_ID('tempdb..#SetAgentUpdate_AgentProfileConditionSetTemp') IS NOT NULL
		DROP TABLE #SetAgentUpdate_AgentProfileConditionSetTemp



GO
