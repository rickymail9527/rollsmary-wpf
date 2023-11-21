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
CREATE PROCEDURE [spa].[Finance_SetAgentUpdatePreview]
	/* 戶口>戶口列表 

	*/
 
    @pRtnCode		INT OUTPUT,
    @pErrMessage	NVARCHAR(2000) OUTPUT,
    @pMAgent		XML

--@mAgentTT [dbo].mAgent_TT readonly
AS 
SET NOCOUNT ON 
--SET XACT_ABORT ON  
	

	DECLARE
	    @sThisTableName			VARCHAR(50) = 'eUsrSMSTel' -- For RowID

	--SELECT 0
	--return 0;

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
		
		DECLARE @sAuthCheckCount INT,
				@sAgentCheckCount INT,
				@sXmlCheckCount INT,
				@sMDBossCheckCount INT

		-- Auth
		SELECT @sAuthCheckCount = COUNT(ma.wAgentCodeIn)
			FROM RollsMary.dbo.mAgent ma
			INNER JOIN #DataSet_Agent ds 
				ON ma.wUpLvlAgentCodeIn = ds.wUpLvlAgentCodeIn --OP#17353 && OP#17113_Fixbug 20180321 CASE WHEN ds.wType = 'AGENT' THEN ds.wAgentCodeIn ELSE ds.wUpLvlAgentCodeIn END
					AND ma.wAgentCodeIn != ds.wAgentCodeIn
			where (ds.wNickName = ma.wCName)
				AND ma.wNickName != ''
				AND ma.wType='AUTH'		--OP#17353 && OP#17113_Fixbug 20180321 						
			
		-- Agent
		SELECT @sAgentCheckCount = COUNT(ma.wAgentCodeIn) 
			FROM RollsMary.dbo.mAgent ma
			INNER JOIN #DataSet_Agent ds 
				--ON ma.wAgentCodeIn = CASE WHEN ds.wType = 'AGENT' THEN ds.wAgentCodeIn ELSE ds.wUpLvlAgentCodeIn END
				ON ma.wAgentCodeIn = CASE WHEN ds.wType = 'AGENT' THEN ds.wUpLvlAgentCodeIn  ELSE ds.wAgentCodeIn END  -- --OP#17353 && OP#17113_Fixbug 20180321 					
					AND ma.wAgentCodeIn != ds.wAgentCodeIn
			where (ds.wNickName = ma.wCName)
				AND ma.wNickName != ''

		-- MDBoss
			SELECT @sMDBossCheckCount = COUNT(ma.wAgentCodeIn) 
			FROM RollsMary.dbo.mAgent ma
			INNER JOIN RollsMary.dbo.mAgentExt mae ON mae.wAgentCodeIn = ma.wUpLvlAgentCodeIn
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
			SET @pErrMessage = N'暱稱不能與[授權人]或[幕後老闆]或[幕佬 - MD提供] 名稱相同'
		END

		--OP#17353 && OP#17113_Fixbug 20180321
		IF (ISNULL(@sAgentCheckCount, 0)) > 0
		BEGIN
			SET @pRtnCode = 1;
			SET @pErrMessage = N'暱稱不能與[上線]名稱相同'
		END

		--OP#17353 && OP#17113_Fixbug 20180321
		IF (ISNULL(@sXmlCheckCount, 0)) > 0
		BEGIN
			SET @pRtnCode = 1;
			SET @pErrMessage = N'暱稱不能與[戶主]名稱相同'
		END

		--Check if has MDBoss
			IF (ISNULL(@sMDBossCheckCount, 0)) > 0
		BEGIN
			SET @pRtnCode = 1;
			SET @pErrMessage = N'[幕佬 - MD提供]不能多於一個'
		END

		--special agent not allow update status
		IF ((SELECT TOP 1 IIF(mt.wStatus=tmp.wStatus,'Y','N') 
		FROM RollsMary.dbo.mAgent mt 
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
			SET @pErrMessage = N'戶口已鎖定'
		END


		-- SELECT 0

	IF OBJECT_ID('tempdb..#DataSet_Agent') IS NOT NULL
    DROP TABLE #DataSet_Agent;


GO
