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
CREATE PROCEDURE [spa].[mAgentUpdate]	
	/* 戶口>戶口列表 */
    @pSessionInfo	VARCHAR(255) = '',
    @pRtnCode		INT OUTPUT,
    @pErrMessage	NVARCHAR(2000) OUTPUT,
    @pRowCompNo		INT,
    @pAction		NVARCHAR(1),
    @pMAgent		XML,
	@pIsSyncOthLineGrp	bit = 0  --- 0 不 call..
--@mAgentTT [dbo].mAgent_TT readonly
AS 
SET NOCOUNT ON 
SET XACT_ABORT ON  
	
BEGIN TRY
    DECLARE @vProc NVARCHAR(50) = 'spa.mAgentUpdate'
    DECLARE @vKey BIGINT, @vCheck INT
    DECLARE @vAllowCreate INT, @vAllowRead INT, @vAllowUpdate INT, @vAllowDelete INT, @wRecordState VARCHAR(10)
    DECLARE @vToken VARCHAR(50), @vServerId VARCHAR(50), @vSessionUserId INT, @vSessionTime DATETIME, @vSessionCulture VARCHAR(10)
    DECLARE @key INT, @vCount INT
    DECLARE @keyList TABLE (
					  wKeyCol BIGINT)
    DECLARE @RowID BIGINT, @wCompNo INT, @wCageCodeIn VARCHAR(14), @wAgentCode NVARCHAR(20), @wSubCode NVARCHAR(5), @wAgentCodeIn VARCHAR(14), 
	@wCName NVARCHAR(30), @wEName NVARCHAR(40), @wNickName NVARCHAR(40), @wSex CHAR(1), @wBirthDate DATE, @wAddress NVARCHAR(200), 
	@wTel NVARCHAR(150), @wTelSMS VARCHAR(200), @wTelSMS_Roll VARCHAR(200), @wIDType VARCHAR(50), @wIDNo VARCHAR(50), @wNationality VARCHAR(50), 
	@wProvince VARCHAR(50), @wLang1 VARCHAR(50), @wLang2 VARCHAR(50), @wEmail NVARCHAR(50), @wRemark NVARCHAR(500), @wGroupRemark NVARCHAR(2000), 
	@wWebPassword VARCHAR(64), @wAgentLevel int, @wUpLvlAgentCodeIn VARCHAR(14), @wIntroducerCodeIn VARCHAR(14), @wIntroducerCodeIn2 VARCHAR(14), @wIntroducerRemark NVARCHAR(200), 
	@wAllLevelAgentCodeIn VARCHAR(200), @wMemberCardNo VARCHAR(50), @wAuComm CHAR(1), @wAuStore CHAR(1), @wAuIOU CHAR(1), @wAuRoom CHAR(1), @wAuTicket CHAR(1), 
	@wAuExp CHAR(1), @wAuStoreBook CHAR(1), @wAuOther CHAR(1), @wAuOtherRemark NVARCHAR(100), @wRelateAgentCodeIn VARCHAR(14), @wAccountType VARCHAR(10), 
	@wAccountType1 VARCHAR(10), @wCreateDate DATETIME2, @wTerminateDate DATETIME2, @wLineGrp NVARCHAR(10), @wStatus CHAR(1), @wCurAgentCodeIn VARCHAR(14), 
	@wCurAgentCode NVARCHAR(20), @wType VARCHAR(50), @wUpdBy BIGINT, @wUpdDt DATETIME2, @wTelSMS_IOU VARCHAR(200), @wStoreLock CHAR(1), @wStoreNegative CHAR(1), 
	@wSort1 NVARCHAR(20), @wSort2 NVARCHAR(20), @wSort3 NVARCHAR(20), @wShareJoinDate DATETIME2, @wIsShareGrp CHAR(1), @wShareLevel INT, @wStoreAmt NUMERIC(18, 4), 
	@wStoreNoInt CHAR(10), @wTelSMS_Exp VARCHAR(200), @wSmsSingleRoom CHAR(1), @wTelOther NVARCHAR(200), @wIntroducerStaff NVARCHAR(50), @wAuthIdentity VARCHAR(10), 
	@wCity NVARCHAR(20), @wAuthBy BIGINT, @wInternalRemark NVARCHAR(200), @wGroupNo NVARCHAR(15), @wAgentNo NVARCHAR(20), @wAgentCode_Src NVARCHAR(20), 
	@wAgentCode_Old NVARCHAR(20), @wShareGrp NVARCHAR(10), @wAgentCode_Display NVARCHAR(30), @wInternalUse CHAR(1), @wAcctType VARCHAR(30), @wAppliedBy NVARCHAR(30), 
	@wTitle NVARCHAR(30), @wTitleOther NVARCHAR(30), @wLastName NVARCHAR(30), @wFirstName NVARCHAR(30), @wPinyin NVARCHAR(30), @wPhoneOthers NVARCHAR(30), 
	@wPhoneSameAsSms NVARCHAR(30), @wSmsTested VARCHAR(10), @wWeibo NVARCHAR(30), @wQQ VARCHAR(30), @wFacebook NVARCHAR(30), @wOtherSocialMedia NVARCHAR(30), 
	@wPostalCode VARCHAR(50), @wStaffReferral NVARCHAR(30), @wSpokenLang VARCHAR(50), @wSpokenOther NVARCHAR(50), @wWrittenLang VARCHAR(50), @wContactMethod VARCHAR(50), 
	@wHasNameCard BIT, @wDtCrt DATETIME2, @wDtApproved DATETIME2, @wCountry NVARCHAR(50), @wTempAppId INT, @wPassptExpiry DATE, @wApprovedby BIGINT, @wCrtby BIGINT, 
	@wCanBeElite CHAR(1), @wIsInterestedInGoft CHAR(1), @wIsBindingMobileSunApps CHAR(1), @wIsNameCardProvided CHAR(1), @wOverseasVIPExp CHAR(1), @wOverseasVIPExpDtl NVARCHAR(50), 
	@wAgentType VARCHAR(15), @wLevelType VARCHAR(50), @wHoldStoreCashChip NUMERIC(18, 4), @wOperateAppsPwd VARCHAR(64), @wFailCnt SMALLINT, @wOperateAppsDeviceID VARCHAR(64), 
	@wTelSMS_OpIntroducer VARCHAR(200), @wStoreNegativeAmt DECIMAL, @wIVRPwd VARCHAR(64), @wOccupation NVARCHAR(50), @wAssetsReport NVARCHAR(100), @wOverseasTimes VARCHAR(50), 
	@wOverseasArea NVARCHAR(200), @wOverseasFrequency NVARCHAR(30), @wOtherCageCredit NVARCHAR(50), @wOtherCage NVARCHAR(200), @wOtherCageType VARCHAR(50), @wPost NVARCHAR(50), 
	@wAuShopping CHAR(1), @wTelSMS_Foreign VARCHAR(200), @wCounty NVARCHAR(50), @wIOUContractNo NVARCHAR(50), @wCashIOUContractNo NVARCHAR(50), @wRelation NVARCHAR(50), 
	@wRelativeName NVARCHAR(30), @wRelativeDepartment NVARCHAR(50), @wAgentCreateAmt NVARCHAR(20), @wOperateBidPwd VARCHAR(64), @wPercentAgent NVARCHAR(20), 
	@wPercentPlayer NVARCHAR(20), @wIsDirectCreditAcc CHAR(1), @wNoIVR CHAR(10), @wImportRid BIGINT, @wFormNumber VARCHAR(20), @wViewGrp VARCHAR(50), @wWeChat NVARCHAR(30), 
	@wIDExpireDate DATE, @wExpTerminate CHAR(1), @wExpAutoTransfer CHAR(1), @wSMS_Remark NVARCHAR(50), @wWhatsapp VARCHAR(50), @wLine VARCHAR(50), @wExpireDatetime DATETIME2, 
	@wEliteMember VARCHAR(15), @wOthersIDType NVARCHAR(50), @wLvl2CreditContractNo NVARCHAR(50), @wReferrerProfileRID BIGINT
	DECLARE @wTelebetCurrCode varchar(3)

    DECLARE @vCurrYearMth NVARCHAR(6), @vAgentLevelRowID BIGINT, @vAgentLevelRowTot INT, @vAgentLevelRowReserved INT
    DECLARE @vSettleSetLevelRowID BIGINT, @vSettleSetLevelRowTot INT, @vSettleSetLevelRowReserved INT
    DECLARE @vPeriodCodeIn NVARCHAR(20), @vShareGrp NVARCHAR(1), @vShareLevel INT

    DECLARE @vSortCount INT, @vSortLen INT, @vSortSwitch INT, @vSortCurType INT, @vSortGetType INT
    DECLARE @vSort1 NVARCHAR(20), @vSort2 NVARCHAR(20), @vSort3 NVARCHAR(20), @vPartChar NVARCHAR(1)
    DECLARE @vOrgAgentCode NVARCHAR(20), @vOrgAgentCName NVARCHAR(30), @vOrgAgentEName NVARCHAR(40), @wIsSysTelbPw char(1), @wTelbCashType varchar(10)
    DECLARE @vDocHandle INT
	DECLARE @sAgentXmlNew XML,
			@sAgentXMLOrg  XML;
	DECLARE @vSync_ErrCode INT, @vSync_ErrMsg NVARCHAR(200)

    EXEC sp_xml_preparedocument @vDocHandle OUTPUT, @pMAgent

    SELECT
		 *		
	INTO
    	#DataSet_Agent
    FROM OPENXML(@vDocHandle, 'DataSet/Record', 1)
    WITH(RowID BIGINT, wCompNo INT, wCageCodeIn VARCHAR(14), wAgentCode NVARCHAR(20), wSubCode NVARCHAR(5), wAgentCodeIn VARCHAR(14), wCName NVARCHAR(30), wEName NVARCHAR(40), wNickName NVARCHAR(40), 
		wSex CHAR(1), wBirthDate DATE, wAddress NVARCHAR(200), wTel NVARCHAR(150), wTelSMS VARCHAR(200), 
		wTelSMS_Roll VARCHAR(200), wIDType VARCHAR(50), wIDNo VARCHAR(50), wNationality VARCHAR(50), wProvince VARCHAR(50), wLang1 VARCHAR(50), wLang2 VARCHAR(50), wEmail NVARCHAR(50), 
		wRemark NVARCHAR(500), wGroupRemark NVARCHAR(2000), wWebPassword VARCHAR(64), wAgentLevel int, wUpLvlAgentCodeIn VARCHAR(14), wIntroducerCodeIn VARCHAR(14), 
		wIntroducerCodeIn2 VARCHAR(14), wIntroducerRemark NVARCHAR(200), wAllLevelAgentCodeIn VARCHAR(200), wMemberCardNo VARCHAR(50), wAuComm CHAR(1), 
		wAuStore CHAR(1), wAuIOU CHAR(1), wAuRoom CHAR(1), wAuTicket CHAR(1), wAuExp CHAR(1), wAuStoreBook CHAR(1), wAuOther CHAR(1), wAuOtherRemark NVARCHAR(100), 
		wRelateAgentCodeIn VARCHAR(14), wAccountType VARCHAR(10), wAccountType1 VARCHAR(10), wCreateDate DATETIME2, wTerminateDate DATETIME2, wLineGrp NVARCHAR(10), 
		wStatus CHAR(1), wCurAgentCodeIn VARCHAR(14), wCurAgentCode NVARCHAR(20), wType VARCHAR(50), wUpdBy BIGINT, wUpdDt DATETIME2, wTelSMS_IOU VARCHAR(200), 
		wStoreLock CHAR(1), wStoreNegative CHAR(1), wSort1 NVARCHAR(20), wSort2 NVARCHAR(20), wSort3 NVARCHAR(20), wShareJoinDate DATETIME2, wIsShareGrp CHAR(1), 
		wShareLevel INT, wStoreAmt NUMERIC(18, 4), wStoreNoInt CHAR(10), wTelSMS_Exp VARCHAR(200), wSmsSingleRoom CHAR(1), wTelOther NVARCHAR(200), wIntroducerStaff NVARCHAR(50), 
		wAuthIdentity VARCHAR(10), wCity NVARCHAR(20), wAuthBy BIGINT, wInternalRemark NVARCHAR(200), wGroupNo NVARCHAR(15), wAgentNo NVARCHAR(20), wAgentCode_Src NVARCHAR(20), 
		wAgentCode_Old NVARCHAR(20), wShareGrp NVARCHAR(10), wAgentCode_Display NVARCHAR(30), wInternalUse CHAR(1), wAcctType VARCHAR(30), wAppliedBy NVARCHAR(30), 
		wTitle NVARCHAR(30), wTitleOther NVARCHAR(30), wLastName NVARCHAR(30), wFirstName NVARCHAR(30), wPinyin NVARCHAR(30), wPhoneOthers NVARCHAR(30), 
		wPhoneSameAsSms NVARCHAR(30), wSmsTested VARCHAR(10), wWeibo NVARCHAR(30), wQQ VARCHAR(30), wFacebook NVARCHAR(30), wOtherSocialMedia NVARCHAR(30), 
		wPostalCode VARCHAR(50), wStaffReferral NVARCHAR(30), wSpokenLang VARCHAR(50), wSpokenOther NVARCHAR(50), wWrittenLang VARCHAR(50), wContactMethod VARCHAR(50), 
		wHasNameCard BIT, wDtCrt DATETIME2, wDtApproved DATETIME2, wCountry NVARCHAR(50), wTempAppId INT, wPassptExpiry DATE, wApprovedby BIGINT, wCrtby BIGINT, wCanBeElite CHAR(1), 
		wIsInterestedInGoft CHAR(1), wIsBindingMobileSunApps CHAR(1), wIsNameCardProvided CHAR(1), wOverseasVIPExp CHAR(1), wOverseasVIPExpDtl NVARCHAR(50), wAgentType VARCHAR(15), 
		wLevelType VARCHAR(50), wHoldStoreCashChip NUMERIC(18, 4), wOperateAppsPwd VARCHAR(64), wFailCnt SMALLINT, wOperateAppsDeviceID VARCHAR(64), wTelSMS_OpIntroducer VARCHAR(200), 
		wStoreNegativeAmt DECIMAL, wIVRPwd VARCHAR(64), wOccupation NVARCHAR(50), wAssetsReport NVARCHAR(100), wOverseasTimes VARCHAR(50), wOverseasArea NVARCHAR(200), wOverseasFrequency NVARCHAR(30), 
		wOtherCageCredit NVARCHAR(50), wOtherCage NVARCHAR(200), wOtherCageType VARCHAR(50), wPost NVARCHAR(50), wAuShopping CHAR(1), wTelSMS_Foreign VARCHAR(200), wCounty NVARCHAR(50), 
		wIOUContractNo NVARCHAR(50), wCashIOUContractNo NVARCHAR(50), wRelation NVARCHAR(50), wRelativeName NVARCHAR(30), wRelativeDepartment NVARCHAR(50), wAgentCreateAmt NVARCHAR(20), 
		wOperateBidPwd VARCHAR(64), wPercentAgent NVARCHAR(20), wPercentPlayer NVARCHAR(20), wIsDirectCreditAcc CHAR(1), wNoIVR CHAR(10), wImportRid BIGINT, wFormNumber VARCHAR(20), 
		wViewGrp VARCHAR(50), wWeChat NVARCHAR(30), wIDExpireDate DATE, wExpTerminate CHAR(1), wExpAutoTransfer CHAR(1), wSMS_Remark NVARCHAR(50), wWhatsapp VARCHAR(50), wLine VARCHAR(50), 
		wExpireDatetime DATETIME2, wEliteMember VARCHAR(15), wOthersIDType NVARCHAR(50), wTelebetCurrCode varchar(3), wIsSysTelbPw char(1), wTelbCashType varchar(10),
		wLvl2CreditContractNo NVARCHAR(50), wReferrerProfileRID BIGINT
		)

	SELECT
    	@RowID = RowID, @wCompNo = wCompNo, @wCageCodeIn = wCageCodeIn, @wAgentCode = wAgentCode, @wSubCode = wSubCode, @wAgentCodeIn = wAgentCodeIn, 
		@wCName = wCName, @wEName = wEName, @wNickName = wNickName, @wSex = wSex, @wBirthDate = wBirthDate, @wAddress = wAddress, @wTel = wTel, 
		@wTelSMS = wTelSMS, @wTelSMS_Roll = wTelSMS_Roll, @wIDType = wIDType, @wIDNo = wIDNo, @wNationality = wNationality, @wProvince = wProvince, 
		@wLang1 = wLang1, @wLang2 = wLang2, @wEmail = wEmail, @wRemark = wRemark, @wGroupRemark = wGroupRemark, @wWebPassword = wWebPassword, 
		@wAgentLevel = wAgentLevel, @wUpLvlAgentCodeIn = wUpLvlAgentCodeIn, @wIntroducerCodeIn = wIntroducerCodeIn, @wIntroducerCodeIn2 = wIntroducerCodeIn2, 
		@wIntroducerRemark = wIntroducerRemark, @wAllLevelAgentCodeIn = wAllLevelAgentCodeIn, @wMemberCardNo = wMemberCardNo, @wAuComm = wAuComm, 
		@wAuStore = wAuStore, @wAuIOU = wAuIOU, @wAuRoom = wAuRoom, @wAuTicket = wAuTicket, @wAuExp = wAuExp, @wAuStoreBook = wAuStoreBook, @wAuOther = wAuOther, 
		@wAuOtherRemark = wAuOtherRemark, @wRelateAgentCodeIn = wRelateAgentCodeIn, @wAccountType = wAccountType, @wAccountType1 = wAccountType1, 
		@wCreateDate = wCreateDate, @wTerminateDate = wTerminateDate, @wLineGrp = wLineGrp, @wStatus = wStatus, @wCurAgentCodeIn = wCurAgentCodeIn, 
		@wCurAgentCode = wCurAgentCode, @wType = wType, @wUpdBy = wUpdBy, @wUpdDt = wUpdDt, @wTelSMS_IOU = wTelSMS_IOU, @wStoreLock = wStoreLock, 
		@wStoreNegative = wStoreNegative, @wSort1 = wSort1, @wSort2 = wSort2, @wSort3 = wSort3, @wShareJoinDate = wShareJoinDate, @wIsShareGrp = wIsShareGrp, 
		@wShareLevel = wShareLevel, @wStoreAmt = wStoreAmt, @wStoreNoInt = wStoreNoInt, @wTelSMS_Exp = wTelSMS_Exp, @wSmsSingleRoom = wSmsSingleRoom, 
		@wTelOther = wTelOther, @wIntroducerStaff = wIntroducerStaff, @wAuthIdentity = wAuthIdentity, @wCity = wCity, @wAuthBy = wAuthBy, 
		@wInternalRemark = wInternalRemark, @wGroupNo = wGroupNo, @wAgentNo = wAgentNo, @wAgentCode_Src = wAgentCode_Src, 
		@wAgentCode_Old = wAgentCode_Old, @wShareGrp = wShareGrp, @wAgentCode_Display = wAgentCode_Display, @wInternalUse = wInternalUse, 
		@wAcctType = wAcctType, @wAppliedBy = wAppliedBy, @wTitle = wTitle, @wTitleOther = wTitleOther, @wLastName = wLastName, 
		@wFirstName = wFirstName, @wPinyin = wPinyin, @wPhoneOthers = wPhoneOthers, @wPhoneSameAsSms = wPhoneSameAsSms, 
		@wSmsTested = wSmsTested, @wWeibo = wWeibo, @wQQ = wQQ, @wFacebook = wFacebook, @wOtherSocialMedia = wOtherSocialMedia, 
		@wPostalCode = wPostalCode, @wStaffReferral = wStaffReferral, @wSpokenLang = wSpokenLang, @wSpokenOther = wSpokenOther, 
		@wWrittenLang = wWrittenLang, @wContactMethod = wContactMethod, @wHasNameCard = wHasNameCard, @wDtCrt = wDtCrt, 
		@wDtApproved = wDtApproved, @wCountry = wCountry, @wTempAppId = wTempAppId, @wPassptExpiry = wPassptExpiry, 
		@wApprovedby = wApprovedby, @wCrtby = wCrtby, @wCanBeElite = wCanBeElite, @wIsInterestedInGoft = wIsInterestedInGoft, 
		@wIsBindingMobileSunApps = wIsBindingMobileSunApps, @wIsNameCardProvided = wIsNameCardProvided, 
		@wOverseasVIPExp = wOverseasVIPExp, @wOverseasVIPExpDtl = wOverseasVIPExpDtl, @wAgentType = wAgentType, 
		@wLevelType = wLevelType, @wHoldStoreCashChip = wHoldStoreCashChip, @wOperateAppsPwd = wOperateAppsPwd, 
		@wFailCnt = wFailCnt, @wOperateAppsDeviceID = wOperateAppsDeviceID, @wTelSMS_OpIntroducer = wTelSMS_OpIntroducer, 
		@wStoreNegativeAmt = wStoreNegativeAmt, @wIVRPwd = wIVRPwd, @wOccupation = wOccupation, @wAssetsReport = wAssetsReport, 
		@wOverseasTimes = wOverseasTimes, @wOverseasArea = wOverseasArea, @wOverseasFrequency = wOverseasFrequency, @wOtherCageCredit = wOtherCageCredit, 
		@wOtherCage = wOtherCage, @wOtherCageType = wOtherCageType, @wPost = wPost, @wAuShopping = wAuShopping, @wTelSMS_Foreign = wTelSMS_Foreign, 
		@wCounty = wCounty, @wIOUContractNo = wIOUContractNo, @wCashIOUContractNo = wCashIOUContractNo, @wRelation = wRelation, @wRelativeName = wRelativeName, 
		@wRelativeDepartment = wRelativeDepartment, @wAgentCreateAmt = wAgentCreateAmt, @wOperateBidPwd = wOperateBidPwd, @wPercentAgent = wPercentAgent, 
		@wPercentPlayer = wPercentPlayer, @wIsDirectCreditAcc = wIsDirectCreditAcc, @wNoIVR = wNoIVR, @wImportRid = wImportRid, @wFormNumber = wFormNumber, 
		@wViewGrp = wViewGrp, @wWeChat = wWeChat, @wIDExpireDate = wIDExpireDate, @wExpTerminate = wExpTerminate, @wExpAutoTransfer = wExpAutoTransfer, 
		@wSMS_Remark = wSMS_Remark, @wWhatsapp = wWhatsapp, @wLine = wLine, @wExpireDatetime = wExpireDatetime, @wEliteMember = wEliteMember, 
		@wOthersIDType = wOthersIDType, @wTelebetCurrCode = wTelebetCurrCode, @wIsSysTelbPw = wIsSysTelbPw, @wTelbCashType = wTelbCashType,
		@wLvl2CreditContractNo =wLvl2CreditContractNo, @wReferrerProfileRID = wReferrerProfileRID
		
    FROM
    	#DataSet_Agent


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
		  SET @wAgentCode_Src = REPLACE(REPLACE(REPLACE(@sAgentCode_SrcFormat, '<wGroupNo>', @wGroupNo), '<wAgentNo>', @wAgentNo),'<wShareGrp>', ISNULL(@wShareGrp, ''));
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
	
	--
    begin transaction
		-- Update
	   IF @pAction = 'U'
	   BEGIN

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
			RAISERROR (N'暱稱不能與[戶主]或[授權人]或[幕後老闆]或[幕佬 - MD提供] 其中一個名稱相同', 16, 1);
		END

	   -- Get Original Data For TranLog	 
		SET @sAgentXMLOrg =
				(SELECT TOP 1 * 
					FROM [dbo].[mAgent]
					WHERE RowID = @RowID
						FOR XML RAW('Record'), ROOT('DataSet'));

		  -- Get Original Data
		  SELECT
			    @vOrgAgentCode = wAgentCode,
			    @vOrgAgentCName = wCName,
			    @vOrgAgentEName = wEName
		  FROM mAgent
		  WHERE RowID = @RowID

			DECLARE @sChangeTelSMS int
			SELECT @sChangeTelSMS = COUNT(*)
			FROM dbo.mAgent ma
			WHERE ma.wAgentCodeIn = @wAgentCodeIn
				AND (
					ma.wTelSMS <> @wTelSMS
					OR ma.wTelSMS_Roll <> @wTelSMS_Roll
					OR ma.wTelSMS_IOU <> @wTelSMS_IOU
					OR ma.wTelSMS_Exp <> @wTelSMS_Exp
					)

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
				wCounty = tmp.wCounty, 
				wIOUContractNo = tmp.wIOUContractNo, wCashIOUContractNo = tmp.wCashIOUContractNo, wRelation = tmp.wRelation, wRelativeName = tmp.wRelativeName, wRelativeDepartment = tmp.wRelativeDepartment, 
				wAgentCreateAmt = tmp.wAgentCreateAmt, wOperateBidPwd = tmp.wOperateBidPwd, wPercentAgent = tmp.wPercentAgent, wPercentPlayer = tmp.wPercentPlayer, wIsDirectCreditAcc = tmp.wIsDirectCreditAcc,
				 wNoIVR = tmp.wNoIVR, wImportRid = tmp.wImportRid, wFormNumber = tmp.wFormNumber, wViewGrp = tmp.wViewGrp, wWeChat = tmp.wWeChat, wIDExpireDate = tmp.wIDExpireDate, 
				 wExpTerminate = tmp.wExpTerminate, wExpAutoTransfer = tmp.wExpAutoTransfer, wSMS_Remark = tmp.wSMS_Remark, wWhatsapp = tmp.wWhatsapp, wLine = tmp.wLine, wExpireDatetime = tmp.wExpireDatetime, 
				 wEliteMember = tmp.wEliteMember, wOthersIDType = tmp.wOthersIDType, wTelebetCurrCode = tmp.wTelebetCurrCode, wIsSysTelbPw = tmp.wIsSysTelbPw, wTelbCashType = tmp.wTelbCashType,
				 @wAgentCodeIn = tmp.wAgentCodeIn, @wTelSMS = tmp.wTelSMS, @wTelSMS_Roll= tmp.wTelSMS_Roll, @wTelSMS_IOU= tmp.wTelSMS_IOU, @wTelSMS_Exp= tmp.wTelSMS_Exp,
				 wLvl2CreditContractNo = ISNULL(tmp.wLvl2CreditContractNo, a.wLvl2CreditContractNo)
            FROM
            	mAgent a
            INNER JOIN
            	#DataSet_agent tmp ON a.wAgentCodeIn = tmp.wAgentCodeIn

			
			IF (@sChangeTelSMS > 0)
			BEGIN
				DELETE dbo.eUsrSMSTel
				WHERE dbo.eUsrSMSTel.wAgentCodeIn = @wAgentCodeIn

				--Insert eUsrSMSTel 
				CREATE TABLE #sTmpTel  (
					RowID INT IDENTITY(1,1),
					RefRowNum INT DEFAULT 0,
					item NVARCHAR(100),
					wDailCode INT DEFAULT 0,
					wTel VARCHAR(200),
					wCountryCode CHAR(3)
					, wReferrerProfileRID BIGINT

				)

				CREATE TABLE #sResult(
					RowID	BIGINT
					,wAgentCodeIn varchar(14)
					,wCustomerRid BIGINT
					,wType varchar(10)
					,wUserLineGrp NVARCHAR(20)
					,wDialCode varchar(5)
					,wTel varchar(20)
					,wSMSGrp varchar(50)
				)

				CREATE TABLE #TmpmAgent(
					RowNum INT IDENTITY(1,1),
					wType VARCHAR(30),
					wAgentCodeIn VARCHAR(14),
					wTel VARCHAR(500)
				)  

				CREATE NONCLUSTERED INDEX PI_Temp ON #TmpmAgent
				  (wType, wAgentCodeIn, wTel)

				DECLARE @sRuningNum INT = 1, @sRecordCnt INT = 0,@sTelLst VARCHAR(200) = '', @sTelRuningNum INT = 1, @sTelRecordCnt INT = 0,@sDialCode VARCHAR(5), @sTel VARCHAR(20), @sRowID BIGINT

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
					,tel.wCountryCode = c.wCountryCode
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

				EXEC spa.GetRowId @wCompNo, 'eUsrSMSTel', @SMSTelRowID OUTPUT

				-- INSERT Records from this Result set
				INSERT INTO eUsrSMSTel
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
				--	,wReferrerProfileRID
				)
				SELECT 
					@SMSTelRowID + ROW_NUMBER() OVER (ORDER BY RowID),wAgentCodeIn,NULL AS wCustomerRid, 'AGENT' AS wType, NULL AS wUserLineGrp,wDailCode,tel.wTel,Map.wSMSGrp, NULL, tel.wCountryCode--, @wReferrerProfileRID
				FROM 
					#TmpmAgent a 
				INNER JOIN
					#sTmpTel tel ON a.RowNum = tel.RefRowNum 
				INNER JOIN
					@sMapping Map ON a.wType = Map.wType
				WHERE  wDailCode != 0
				AND LEN(tel.wTel) < 14
				ORDER BY
					a.RowNum

				while (@sFlag <= (@sCnt-1))
				BEGIN
					EXEC spa.GetRowId @wCompNo, 'eUsrSMSTel', @SMSTelRowID OUTPUT
					SET @sFlag = @sFlag + 1
				END


				DROP TABLE #TmpmAgent
				DROP TABLE #sResult
				DROP TABLE #sTmpTel

			END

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

	--Tran Log
	SELECT @sAgentXmlNew =
		(SELECT a.* FROM #DataSet_Agent AS a FOR XML RAW('Record'), ROOT('DataSet'));

	EXEC [spa].[ProcessTranLog] 'mAgent', @RowID, @pAction, @sAgentXmlNew, @sAgentXMLOrg, @pRtnCode OUTPUT, @pErrMessage OUTPUT;
      
   -- VIP(OP#20718 生日系統需要拎mary 最新數據，Mary update 資料時要call 下 CRM SP)
	EXEC [CRM].[spa].[SetVIPPersonForAgent] @wAgentCodeIn        
    COMMIT
    
	/************************************************/
	-- send Email when create agent
	--DECLARE @sRecipients VARCHAR(MAX)
	--DECLARE @sSubject NVARCHAR(100)
	--DECLARE @sMessage NVARCHAR(200)
	--BEGIN TRY
	--	SELECT
	--		@sRecipients = wValue
	--	FROM mSysTable
	--	WHERE wItemCode = 'NOTIFY_AG_CHG'
	--	AND wType = 'EMAIL'
	--	IF @sRecipients != ''
	--		AND ISNULL(@wAuthIdentity, '') != 'ASSISTANT'
	--		AND ISNULL(@wAuthIdentity, '') != 'BOSS'
	--		AND ISNULL(@wAuthIdentity, '') != 'MDBOSS'
	--		AND (@vOrgAgentCode <> @wAgentCode
	--			OR @vOrgAgentCName <> @wCName
	--			OR @vOrgAgentEName <> @wEName)
	--	BEGIN
	--		SET @sSubject = N'戶口更改 ' + @vOrgAgentCode
	--		SET @sMessage = (CASE WHEN @vOrgAgentCode <> @wAgentCode THEN N'戶口編號 : ' + @vOrgAgentCode + N' -> ' + @wAgentCode + CHAR(13) + CHAR(10) ELSE '' END) + (CASE WHEN @vOrgAgentCName <> @wCName THEN N'中文名稱 : ' + @vOrgAgentCName + N' -> ' + @wCName + CHAR(13) + CHAR(10) ELSE '' END) + (CASE WHEN @vOrgAgentEName <> @wEName THEN N'英文名稱 : ' + @vOrgAgentEName + N' -> ' + @wEName ELSE '' END)
	--		EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients = @sRecipients,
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
	--	@pCompMainNo = @pRowCompNo,
	--	@pActionName = N'AGENT',
	--	@pSyncRefRowID = @RowID,
	--	@pSyncData = NULL,
	--	@pActionType = N'U',
	--	@pErrCode = @vSync_ErrCode OUTPUT,
	--	@pErrMsg = @vSync_ErrMsg OUTPUT	

	/* Move to sp [spa].[SynRecToOtherParties] 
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
	EXEC sp_xml_removedocument @vDocHandle
    
    RETURN 0
        
end try

begin CATCH
	PRINT '10'
    If @@trancount <> 0 rollback tran

	BEGIN /* Prepare Login Info */
    declare @vLogInfo nvarchar(max)
    set @vLogInfo = CAST(@pMAgent AS NVARCHAR(MAX))
		
	END
    set @pRtnCode = -1
	exec spa.WriteErrorLog @pRowCompNo, @wCompNo, @vProc, @vLogInfo, @pRtnCode output, @pErrMessage output
	EXEC sp_xml_removedocument @vDocHandle

    RETURN -1

END CATCH
--ENDREGION


GO
