SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SetAgentInsertAction]
	@pRowID			BIGINT,
    @pActionType	CHAR(1), -- I/U/D
	@pUpdBy			BIGINT,
	@pUpdDT			DATETIME2(7),
    @pMainCompNo	INT,
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	--SET NOCOUNT ON added to prevent extra result sets from
	--interfering with SELECT statements.
	SET NOCOUNT ON;

	--用@pRowID拎返AgentAccFormTran既data
	--call spa.setagentinsert
	--update 返AgentAccFormTran 既recstatus P --> A, 每xml既AgentCodeIn
	--如果AgentType = auth 要拎返AGENT既agentCodeIn 做返 upLvlAgentCodeIn

	DECLARE
    	@sBeginTranCount		INT = 0,
        @sRecCount				INT = 0,
        @sRuningIndex			INT = 1,
		@sNow					DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML_AgentInsert		XML,
		@sFormNumber			VARCHAR(20) = '',
		@sUpLvlAgentCodeIn		VARCHAR(14), -- used on 22/07/2019
		@sAgentXML				XML,
		@sAuthAccessXML			XML,
		@sSunAppsPermissionXML	XML, -- added on 26/11/2019
		@sXML_AgentAccFormTran	XML,
		@sSMSTelXML				XML, 
		@sSMSGroupSetXML		XML,
		@sWelcomeSMSXML			XML,
	    @sAgentType				VARCHAR(10),
		@sSeqNo					INT,
		@sNewAgentCodeIn		VARCHAR(14),
		@sNewAgentCodeOld		NVARCHAR(20),
		@sTermsVer				INT, -- added on 19/07/2019

		-- Variables for logging
		@sAppliedBy				NVARCHAR(30), -- added on 22/07/2019
		@sCName					NVARCHAR(50); -- added on 22/07/2019

	CREATE TABLE #sAgentFormTran
	(
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wSubCode NVARCHAR(5),
		wAgentCodeIn VARCHAR(14),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(40),
		wSex CHAR(1),
		wBirthDate DATE,
		wAddress NVARCHAR(200),
		wTel NVARCHAR(150),
		wTelSMS VARCHAR(200),
		wIDType VARCHAR(50),
		wOthersIDType NVARCHAR(50),
		wIDNo VARCHAR(50),
		wIDExpireDate DATE,
		wNationality VARCHAR(3),
		wProvince VARCHAR(50),
		wLang1 VARCHAR(50),
		wLang2 VARCHAR(50),
		wEmail NVARCHAR(50),
		wWebPassword VARCHAR(64),
		wAgentLevel INT,
		wUpLvlAgentCodeIn VARCHAR(14),
		wIntroducerCodeIn VARCHAR(14),
		wMemberCardNo VARCHAR(50),  
		wCreateDate DATETIME2(7),
		wLineGrp NVARCHAR(10),
		wType VARCHAR(50),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wIntroducerStaff NVARCHAR(50), 
		wCity NVARCHAR(20),
		wAuthBy BIGINT,  -- added on 12/03/2019
		wGroupNo NVARCHAR(15),
		wAgentNo NVARCHAR(20),
		wAgentCode_Old NVARCHAR(20),
		wShareGrp NVARCHAR(10),
		wAgentCode_Display NVARCHAR(30),
		wAcctType VARCHAR(30),
		wTitle NVARCHAR(30),   
		wPinyin NVARCHAR(30),
		wApprovedby BIGINT, -- added on 12/03/2019
		wWeChat NVARCHAR(30),   
		wCrtby BIGINT,
		wCountry NVARCHAR(50),
		wPassptExpiry DATE,	
		wIVRPwd VARCHAR(64),   
		wNoIVR VARCHAR(1),
		wAuthIdentity VARCHAR(10),
		wAppliedBy NVARCHAR(30),
		wFormNumber VARCHAR(20),
		wStatus CHAR(1),
		wWrittenLang VARCHAR(50), -- added on 17/07/2019
		wContactMethod VARCHAR(50),
		wIsShareGrp VARCHAR(1),
		wCounty nvarchar(50),
		wProvinceCode varchar(14),
		wCityCode varchar(14),
		wCountyCode varchar(14),
		wStreetCode varchar(14),
		wPlaceOfIssue varchar(14),
		wFollowByUsrID VARCHAR(15), -- added on 12/03/2019
		wStaffReferral NVARCHAR(30), -- added on 16/03/2020
		wProfessionCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
		wProfessionRemark NVARCHAR(1000), -- added on 05/10/2020 (OP 40782)
		wProfessionPosition NVARCHAR(100), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark NVARCHAR(1000) -- added on 05/10/2020 (OP 40782)
	);
	
	-- for storing return result set after calling RollsMary.spa.SetAgentInsert
	CREATE TABLE #sAgentDtls
    (
        RowID                   BIGINT,
        wCompNo                 INT,
        wCageCodeIn             VARCHAR(14),
        wAgentCode              NVARCHAR(20),
        wGroupNo                NVARCHAR(15),
        wAgentNo                NVARCHAR(20),
        wAgentCode_Src          NVARCHAR(20),
        wAgentCode_Old          NVARCHAR(20),
        wShareGrp               NVARCHAR(10),
        wAgentCode_Display      NVARCHAR(30),
        wSubCode                NVARCHAR(5),
        wAgentCodeIn            VARCHAR(14),
        wCName                  NVARCHAR(50),
        wEName                  NVARCHAR(40),
        wNickName               NVARCHAR(40),
        wSex                    CHAR(1),
        wBirthDate              DATE,
        wAddress                NVARCHAR(200),
        wTel                    NVARCHAR(150),
        wTelSMS                 VARCHAR(200),
        wTelSMS_Roll            VARCHAR(200),
        wIDType                 VARCHAR(50),
        wOthersIDType           NVARCHAR(50),
        wIDNo                   VARCHAR(50),
        wIDExpireDate           DATE,
        wNationality            VARCHAR(3),
        wProvince               VARCHAR(50),
        wLang1                  VARCHAR(50),
        wLang2                  VARCHAR(50),
        wEmail                  NVARCHAR(50),
        wRemark                 NVARCHAR(500),
        wGroupRemark            NVARCHAR(2000),
        wWebPassword            VARCHAR(64),
        wAgentLevel             INT,
        wUpLvlAgentCodeIn       VARCHAR(14),
        wIntroducerCodeIn       VARCHAR(14),
        wIntroducerCodeIn2      VARCHAR(14),
        wIntroducerRemark       NVARCHAR(200),
        wAllLevelAgentCodeIn    VARCHAR(200),
        wMemberCardNo           VARCHAR(50),
        wAuComm                 CHAR(1),
        wAuStore                CHAR(1),
        wAuIOU                  CHAR(1),
        wAuRoom                 CHAR(1),
        wAuTicket               CHAR(1),
        wAuExp                  CHAR(1),
        wAuStoreBook            CHAR(1),
        wAuShopping             CHAR(1),
        wAuOther                CHAR(1),
        wAuOtherRemark          NVARCHAR(100),
        wRelateAgentCodeIn      VARCHAR(14),
        wAccountType            VARCHAR(10),
        wAccountType1           VARCHAR(10),
        wCreateDate             DATETIME2(7),
        wTerminateDate          DATETIME2(7),
        wLineGrp                NVARCHAR(10),
        wStatus                 CHAR(1),
        wCurAgentCodeIn         VARCHAR(14),
        wCurAgentCode           NVARCHAR(20),
        wType                   VARCHAR(50),
        wUpdBy                  BIGINT,
        wUpdDt                  DATETIME2(7),
        wTelSMS_IOU             VARCHAR(200),
        wStoreLock              CHAR(1),
        wStoreNegative          CHAR(1),
        wSort1                  NVARCHAR(20),
        wSort2                  NVARCHAR(20),
        wSort3                  NVARCHAR(20),
        wShareJoinDate          DATETIME2(7),
        wIsShareGrp             CHAR(1),
        wShareLevel             INT,
        wStoreAmt               NUMERIC(18, 4),
        wStoreNoInt             VARCHAR(1),
        wTelSMS_Exp             VARCHAR(200),
        wSmsSingleRoom          CHAR(1),
        wTelOther               NVARCHAR(200),
        wIntroducerStaff        NVARCHAR(50),
        wAcctType               VARCHAR(30),
        wAppliedBy              NVARCHAR(30),
        wTitle                  NVARCHAR(30),
        wTitleOther             NVARCHAR(30),
        wLastName               NVARCHAR(30),
        wFirstName              NVARCHAR(30),
        wPinyin                 NVARCHAR(30),
        wPhoneOthers            NVARCHAR(30),
        wPhoneSameAsSms         NVARCHAR(30),
        wSmsTested              VARCHAR(10),
        wWeibo                  NVARCHAR(30),
        wWeChat                 NVARCHAR(30),
        wQQ                     VARCHAR(30),
        wFacebook               NVARCHAR(30),
        wSMS_Remark             NVARCHAR(50),
        wWhatsapp               VARCHAR(50),
        wLine                   VARCHAR(50),
        wOtherSocialMedia       NVARCHAR(30),
        wPostalCode             VARCHAR(50),
        wStaffReferral          NVARCHAR(30),
        wSpokenLang             VARCHAR(50),
        wSpokenOther            NVARCHAR(50),
        wWrittenLang            VARCHAR(50),
        wContactMethod          VARCHAR(50),
        wHasNameCard            BIT,
        wCrtby                  BIGINT,
        wApprovedby             BIGINT,
        wCountry                NVARCHAR(50),
        wDtCrt                  DATETIME2(7),
        wPassptExpiry           DATE,
        wDtApproved             DATETIME2(7),
        wCanBeElite             CHAR(1),
        wIsInterestedInGoft     CHAR(1),
        wIsBindingMobileSunApps CHAR(1),
        wIsNameCardProvided     CHAR(1),
        wOverseasVIPExp         CHAR(1),
        wOverseasVIPExpDtl      NVARCHAR(50),
        wRelation               NVARCHAR(50),
        wRelativeName           NVARCHAR(30),
        wRelativeDepartment     NVARCHAR(50),
        wAgentType              VARCHAR(15),
        wLevelType              VARCHAR(50),
        wHoldStoreCashChip      NUMERIC(18, 4),
        wStoreNegativeAmt       DECIMAL,
        wExpTerminate           CHAR(1),
        wExpAutoTransfer        CHAR(1),
        wEliteMember            VARCHAR(15),
        wViewGrp                NVARCHAR(10)
    );

	-- RollsMary.spa.SetAgentInsert
	CREATE TABLE #sAgentInsert
	(
		RowID BIGINT,
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wSubCode NVARCHAR(5),
		wAgentCodeIn VARCHAR(14),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(40),
		wSex CHAR(1),
		wBirthDate DATE,
		wAddress NVARCHAR(200),
		wTel NVARCHAR(150),
		wTelSMS VARCHAR(200),
		wIDType VARCHAR(50),
		wOthersIDType NVARCHAR(50),
		wIDNo VARCHAR(50),
		wIDExpireDate DATE,
		wNationality VARCHAR(3),
		wProvince VARCHAR(50),
		wLang1 VARCHAR(50),
		wLang2 VARCHAR(50),
		wEmail NVARCHAR(50),
		wWebPassword VARCHAR(64),
		wAgentLevel INT,
		wUpLvlAgentCodeIn VARCHAR(14),
		wIntroducerCodeIn VARCHAR(14),
		wMemberCardNo VARCHAR(50),  
		wCreateDate DATETIME2(7),
		wLineGrp NVARCHAR(10),
		wType VARCHAR(50),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wStoreLock CHAR(1),
		wStoreNegative CHAR(1),
		wStoreNoInt VARCHAR(1),
		wIntroducerStaff NVARCHAR(50), 
		wCity NVARCHAR(20),
		wAuthBy bigint, -- may need  -- added on 18/12/2019
		wGroupNo NVARCHAR(15),
		wAgentNo NVARCHAR(20),
		wAgentCode_Old NVARCHAR(20),
		wShareGrp NVARCHAR(10),
		wAgentCode_Display NVARCHAR(30),
		wAcctType VARCHAR(30),
		wTitle NVARCHAR(30), 
		wTitleOther nvarchar(30), --   added on 18/12/2019
		wPinyin NVARCHAR(30),

		wPhoneOthers nvarchar(30), -- added on 18/12/2019
		wPhoneSameAsSms nvarchar(30), -- added on 18/12/2019
		wSmsTested varchar(10), -- added on 18/12/2019
		wWeibo nvarchar(30), -- added on 18/12/2019
		wQQ varchar(30), --  added on 18/12/2019
		wFacebook nvarchar(30), -- added on 18/12/2019
		wOtherSocialMedia nvarchar(30), -- added on 18/12/2019
		wPostalCode varchar(30), -- added on 18/12/2019
	
		wDtCrt DATETIME,  -- added on 18/12/2019
		wDtApproved DATETIME,  -- added on 18/12/2019
		wApprovedby BIGINT, -- added on 18/12/2019

		wWeChat NVARCHAR(30),
		wCrtby BIGINT,
		wCountry NVARCHAR(50),
		wPassptExpiry DATE,	

		wCanBeElite VARCHAR(1), -- added on 18/12/2019
		wIsInterestedInGoft VARCHAR(1), -- added on 18/12/2019
		wIsBindingMobileSunApps VARCHAR(1), -- added on 18/12/2019
		wOverseasVIPExp VARCHAR(1), -- added on 18/12/2019
		wOverseasVIPExpDtl NVARCHAR(50), -- added on 18/12/2019

	
		wIVRPwd VARCHAR(64),   
		wNoIVR VARCHAR(1),

		wOccupation nvarchar(50), -- added on 18/12/2019	
		wAssetsReport nvarchar(100), -- added on 18/12/2019
		wOverseasTimes nvarchar(50), -- added on 18/12/2019
		wOverseasArea	nvarchar(200),  -- added on 18/12/2019
		wOverseasFrequency NVARCHAR(30), -- added on 18/12/2019
		wOtherCageCredit nvarchar(50), -- added on 18/12/2019 
		wOtherCage nvarchar(200), -- added on 18/12/2019
		wOtherCageType varchar(50), -- added on 18/12/2019
		wPost nvarchar(50), -- added on 18/12/2019

		wAuthIdentity VARCHAR(10),
		wAppliedBy NVARCHAR(30),
		wFormNumber VARCHAR(20),
		wStatus CHAR(1),
		wWrittenLang VARCHAR(50), -- added on 17/07/2019
		wContactMethod VARCHAR(50),
		wIsShareGrp VARCHAR(1),
		wIsSysTelbPw CHAR(1),
		wCounty nvarchar(50),

		wRelation NVARCHAR(50), -- added on 17/07/2019
		wRelativeName NVARCHAR(30), -- added on 17/07/2019
		wRelativeDepartment NVARCHAR(50), -- added on 17/07/2019
		wAgentCreateAmt NVARCHAR(20), -- added on 17/07/2019
		wPercentAgent NVARCHAR(20), -- added on 17/07/2019
		wPercentPlayer NVARCHAR(20), -- added on 17/07/2019

		wSMS_Remark NVARCHAR(50), -- added on 17/07/2019
		wWhatsapp NVARCHAR(50),  -- added on 17/07/2019
		wLine VARCHAR(50), -- added on 17/07/2019

		wAccountType NVARCHAR(15), -- added on 30/12/2019
		wAccountType1 VARCHAR(10), -- added on 16/03/2020

		wProvinceCode varchar(14),
		wCityCode varchar(14),
		wCountyCode varchar(14),
		wStreetCode varchar(14),
		wPlaceOfIssue varchar(14),
		wStaffReferral NVARCHAR(30), -- added on 16/03/2020
		wTelSMS_IOU	   VARCHAR(200), -- added on 17/03/2020
		wTelSMS_Roll   VARCHAR(200), -- added on 17/03/2020
		wTelSMS_Exp	   VARCHAR(200), -- added on 17/03/2020
		wTelOther	   VARCHAR(200) -- added on 17/03/2020
	)


	CREATE TABLE #sAgentAccFormTran (
		RowID  BIGINT,
		CompNo  INT,
		SeqNo  INT,
		CrtTimestamp DATETIME2(7),
		CrtBy BIGINT,
		FormNumber  varchar(20),
		AgentType  varchar(10),
		AgentCodeOld nvarchar(20),
		AgentXML  XML,
		UsrSMSTelXML  XML,
		UsrSMSGroupSetXML  XML,
		AuthAccessXML  XML,
		SunAppsPermissionXML XML,
		TermsVer INT, -- added on 19/07/2019
		UsrSMSLog NVARCHAR(2000) -- added on 15/07/2021 OP#44509
	)

	-- added on 17/03/2020
	CREATE TABLE #sAgentTelSMS (
		wSMSGrp				VARCHAR(50),
		Tel				    VARCHAR(200)
	)

	CREATE TABLE #sAgentTelSMSCol (
		wTel			VARCHAR(200),
		wTelSMS			VARCHAR(200),
		wTelSMS_IOU		VARCHAR(200),
		wTelSMS_Roll	VARCHAR(200),
		wTelSMS_Exp		VARCHAR(200),
		wTelOther		VARCHAR(200)
	)

	INSERT INTO #sAgentAccFormTran
	(
		RowID,
		CompNo,
		SeqNo,
		CrtTimestamp,
		CrtBy,
		FormNumber,
		AgentType,
		AgentCodeOld,
		AgentXML,
		UsrSMSTelXML,
		UsrSMSGroupSetXML,
		AuthAccessXML,
		SunAppsPermissionXML,  -- added on 26/11/2019
		TermsVer, -- added on 19/07/2019
		UsrSMSLog -- added on 15/07/2021 OP#44509
	)
	SELECT 
		RowID,
        CompNo,
        SeqNo,
		CrtTimestamp,
		CrtBy,
        FormNumber,
        AgentType,  
		AgentCodeOld,               
        AgentXML,
        UsrSMSTelXML,
        UsrSMSGroupSetXML,
        AuthAccessXML,
		SunAppsPermissionXML, -- added on 26/11/2019
		TermsVer, -- added on 19/07/2019
		UsrSMSLog -- added on 15/07/2021 OP#44509
	FROM dbo.AgentAccFormTran 
	WHERE RowID = @pRowID

	

	SET @sAgentXML = ''
	SET @sSMSTelXML = ''
	SET @sSMSGroupSetXML = ''
	SET @sAuthAccessXML = ''
	SET @sSunAppsPermissionXML = ''

	SELECT @sAgentXML = AgentXML,
		   @sSMSTelXML = UsrSMSTelXML,
		   @sSMSGroupSetXML = UsrSMSGroupSetXML,
		   @sAuthAccessXML = AuthAccessXML,
		   @sSunAppsPermissionXML = SunAppsPermissionXML, -- added on 26/11/2019
		   @sTermsVer = TermsVer -- added on 19/07/2019
	FROM #sAgentAccFormTran;


	INSERT INTO #sAgentFormTran
	(
		RowID,
		wCompNo,
		wCageCodeIn,
		wAgentCode,
		wSubCode,
		wAgentCodeIn,
		wCName,
		wNickName,
		wSex,
		wBirthDate,
		wAddress,
		wIDType,
		wOthersIDType,
		wIDNo,
		wIDExpireDate,
		wNationality,
		wProvince,
		wLang1,
		wLang2,
		wEmail,
		wWebPassword,
		wAgentLevel,
		wUpLvlAgentCodeIn,
		wIntroducerCodeIn,
		wMemberCardNo,
		wCreateDate,
		wLineGrp,
		wType,
		wUpdBy,
		wUpdDt,
		wIntroducerStaff,
		wCity,
		wAuthBy, -- added on 12/03/2019
		wGroupNo,
		wAgentNo,
		wAgentCode_Old,
		wShareGrp,
		wAgentCode_Display,
		wAcctType,
		wTitle,
		wPinyin,
		wApprovedby,  -- added on 12/03/2019
		wWeChat,
		wCrtby,
		wCountry,
		wPassptExpiry,
		wIVRPwd,
		wNoIVR,
		wAuthIdentity,
		wAppliedBy,
		wFormNumber,
		wStatus,
		wWrittenLang,  -- added on 17/07/2019
		wContactMethod,
		wIsShareGrp,
		wCounty,
	    wProvinceCode,
	    wCityCode,
	    wCountyCode,
	    wStreetCode,
	    wPlaceOfIssue,
		wFollowByUsrID, -- added on 12/03/2019
		wStaffReferral, -- added on 16/03/2020
		wProfessionCode, -- added on 05/10/2020 (OP 40782)
		wProfessionRemark, -- added on 05/10/2020 (OP 40782)
		wProfessionPosition, -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
	)		
	SELECT 
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		wCompNo = T.tmp.value('@wCompNo', 'INT'),
		wCageCodeIn = T.tmp.value('@wCageCodeIn', 'VARCHAR(14)'),
		wAgentCode = T.tmp.value('@wAgentCode', 'NVARCHAR(20)'),
		wSubCode = T.tmp.value('@wSubCode', 'NVARCHAR(5)'),
		wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
		wCName = T.tmp.value('@wCName', 'NVARCHAR(50)'),
		wNickName = T.tmp.value('@wNickName', 'NVARCHAR(40)'),    
		wSex = T.tmp.value('@wSex', 'CHAR(1)'),    
		wBirthDate = T.tmp.value('@wBirthDate', 'DATE'),
		wAddress = T.tmp.value('@wAddress', 'NVARCHAR(200)'),
		wIDType = T.tmp.value('@wIDType', 'VARCHAR(50)'),
		wOthersIDType = T.tmp.value('@wOthersIDType', 'NVARCHAR(50)'),
		wIDNo = T.tmp.value('@wIDNo', 'VARCHAR(50)'),
		wIDExpireDate = T.tmp.value('@wIDExpireDate', 'DATE'),
		wNationality = T.tmp.value('@wNationality', 'VARCHAR(3)'),
		wProvince = T.tmp.value('@wProvince', 'VARCHAR(50)'),
		wLang1 = T.tmp.value('@wLang1', 'VARCHAR(50)'),
		wLang2 = T.tmp.value('@wLang2', 'VARCHAR(50)'),
		wEmail = T.tmp.value('@wEmail', 'NVARCHAR(50)'),     
		wWebPassword = T.tmp.value('@wWebPassword', 'VARCHAR(64)'),
		wAgentLevel = T.tmp.value('@wAgentLevel', 'INT'),
		wUpLvlAgentCodeIn = T.tmp.value('@wUpLvlAgentCodeIn', 'VARCHAR(14)'),
		wIntroducerCodeIn = T.tmp.value('@wIntroducerCodeIn', 'VARCHAR(14)'),
		wMemberCardNo = T.tmp.value('@wMemberCardNo', 'VARCHAR(50)'),   
		wCreateDate = T.tmp.value('@wCreateDate', 'DATETIME2(7)'),
		wLineGrp = T.tmp.value('@wLineGrp', 'NVARCHAR(10)'),
		wType = T.tmp.value('@wType', 'VARCHAR(50)'),
		wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
		wUpdDt = T.tmp.value('@wUpdDt', 'DATETIME2(7)'),
		wIntroducerStaff = T.tmp.value('@wIntroducerStaff', 'NVARCHAR(50)'),
		wCity = T.tmp.value('@wCity', 'NVARCHAR(20)'),
		wAuthBy = T.tmp.value('@wAuthBy', 'BIGINT'), --
		wGroupNo = T.tmp.value('@wGroupNo', 'NVARCHAR(15)'),
		wAgentNo = T.tmp.value('@wAgentNo', 'NVARCHAR(20)'),       
		wAgentCode_Old = T.tmp.value('@wAgentCode_Old', 'NVARCHAR(20)'),
		wShareGrp = T.tmp.value('@wShareGrp', 'NVARCHAR(10)'),
		wAgentCode_Display = T.tmp.value('@wAgentCode_Display', 'NVARCHAR(30)'),
		wAcctType = T.tmp.value('@wAcctType', 'VARCHAR(30)'),    
		wTitle = T.tmp.value('@wTitle', 'NVARCHAR(30)'),    
		wPinyin = T.tmp.value('@wPinyin', 'NVARCHAR(30)'),
		wApprovedby = T.tmp.value('@wApprovedby', 'BIGINT'), --
		wWeChat = T.tmp.value('@wWeChat', 'NVARCHAR(30)'),      
		wCrtby = T.tmp.value('@wCrtby', 'BIGINT'),
		wCountry = T.tmp.value('@wCountry', 'NVARCHAR(50)'),
		wPassptExpiry = T.tmp.value('@wPassptExpiry', 'DATE'), 
		wIVRPwd = T.tmp.value('@wIVRPwd', 'VARCHAR(64)'),       
		wNoIVR = T.tmp.value('@wNoIVR', 'VARCHAR(1)'),
		wAuthIdentity = T.tmp.value('@wAuthIdentity', 'VARCHAR(10)'),
		wAppliedBy = T.tmp.value('@wAppliedBy', 'NVARCHAR(30)'),
		wFormNumber = T.tmp.value('@wFormNumber', 'VARCHAR(20)'),
		wStatus = T.tmp.value('@wStatus', 'CHAR(1)'),
		wWrittenLang = T.tmp.value('@wWrittenLang','VARCHAR(50)'),  -- added on 17/07/2019
		wContactMethod = T.tmp.value('@wContactMethod', ' VARCHAR(50)'),
		wIsShareGrp = T.tmp.value('@wIsShareGrp', ' VARCHAR(1)'),
		wCounty = T.tmp.value('@wCounty', 'NVARCHAR(50)'),
	    wProvinceCode = T.tmp.value('@wProvinceCode', 'VARCHAR(14)'),
	    wCityCode = T.tmp.value('@wCityCode', 'VARCHAR(14)'),
	    wCountyCode = T.tmp.value('@wCountyCode', 'VARCHAR(14)'),
	    wStreetCode = T.tmp.value('@wStreetCode', 'VARCHAR(14)'),
	    wPlaceOfIssue = T.tmp.value('@wPlaceOfIssue', 'VARCHAR(14)'),
		wFollowByUsrID = T.tmp.value('@wFollowByUsrID', 'VARCHAR(15)'),
		wStaffReferral = T.tmp.value('@wStaffReferral', 'NVARCHAR(30)'),
		wProfessionCode = T.tmp.value('@wProfessionCode', 'VARCHAR(30)'), -- added on 05/10/2020 (OP 40782)
		wProfessionRemark = T.tmp.value('@wProfessionRemark', 'NVARCHAR(1000)'), -- added on 05/10/2020 (OP 40782)
		wProfessionPosition = T.tmp.value('@wProfessionPosition', 'NVARCHAR(100)'), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode = T.tmp.value('@wSourceOfFundCode', 'VARCHAR(30)'), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark = T.tmp.value('@wSourceOfFundRemark', 'NVARCHAR(1000)') -- added on 05/10/2020 (OP 40782)
	FROM @sAgentXML.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

	SELECT 
		@sAppliedBy = wAppliedBy -- added on 06/08/2019
	FROM #sAgentFormTran

	IF @sSMSTelXML IS NOT NULL 
	BEGIN

		DECLARE @vDataSet_SMSTel TABLE
		(
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wType VARCHAR(10),
			wDialCode VARCHAR(5),
			wTel VARCHAR(20),
			wSMSGrp VARCHAR(1000),
			wSeq INT,
			wCountryCode CHAR(3),
			wSunBinding CHAR(1),
			RecordState VARCHAR(1)
		);
	
		CREATE TABLE #sSMSTel
		(
			RowID BIGINT,
			wAgentCodeIn VARCHAR(14),
			wCustomerRid VARCHAR(14), 
			wType VARCHAR(10),
			wUserLineGrp NVARCHAR(10), 
			wDialCode VARCHAR(5),
			wTel VARCHAR(20),
			wSMSGrp VARCHAR(50),
			wSeq INT,
			wManageLvlAgentCodeIn VARCHAR(14), 
			wCountryCode CHAR(3),
			wSunBinding CHAR(1),
			RecordState VARCHAR(1)
		)
	
		INSERT INTO @vDataSet_SMSTel
		(
		    RowID,
		    wAgentCodeIn,
		    wType,
		    wDialCode,
		    wTel,
		    wSMSGrp,
		    wSeq,
		    wCountryCode,
		    wSunBinding,
		    RecordState
		)
		SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
			wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
			wType = T.tmp.value('@wType', 'VARCHAR(10)'),
			wDialCode = T.tmp.value('@wDialCode', 'VARCHAR(5)'),
			wTel = T.tmp.value('@wTel', 'VARCHAR(20)'),
			wSMSGrp = T.tmp.value('@wSMSGrp', 'VARCHAR(1000)'),
			wSeq = T.tmp.value('@wSeq', 'INT'),
			wCountryCode = T.tmp.value('@wCountryCode', 'CHAR(3)'),
			wSunBinding = T.tmp.value('@wSunBinding', 'CHAR(1)'),
			RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
		FROM @sSMSTelXML.nodes('/DataSet/Record') T(tmp)
		WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	
		INSERT INTO #sSMSTel
		(
		    RowID,
		    wAgentCodeIn,
		    wCustomerRid,
		    wType,
		    wUserLineGrp,
		    wDialCode,
		    wTel,
		    wSMSGrp,
		    wSeq,
		    wManageLvlAgentCodeIn,
		    wCountryCode,
		    wSunBinding,
		    RecordState
		)
		SELECT 
			RowID,
			wAgentCodeIn,
			NULL,
			wType,
			NULL,
			wDialCode,
			wTel,
			value AS wSMSGrp,
			wSeq,
			NULL,
			wCountryCode,
			wSunBinding,
			'I' 
		FROM @vDataSet_SMSTel smsT CROSS APPLY STRING_SPLIT(smsT.wSMSGrp, ',') 
	
		SET @sSMSTelXML = '';
	    SELECT
	        @sSMSTelXML = (
	            SELECT RowID,
	                    wAgentCodeIn,
	                    wCustomerRid,
	                    wType,
	                    wUserLineGrp,
	                    wDialCode,
	                    wTel,
	                    wSMSGrp,
	                    wSeq,
	                    wManageLvlAgentCodeIn,
	                    wCountryCode,
	                    wSunBinding,
	                    RecordState FROM #sSMSTel
	            FOR XML RAW('Record'), ROOT('DataSet')
	        );
			
		;WITH cteAgentTelSMS AS (
			-- avoid duplicates in 'SMS_GRP_ACCOUNT', 'SMS_GRP_COMMISSION', 'SMS_GRP_OTHER', 'SMS_GRP_PROMO', 'SMS_GRP_STORE', 'SMS_GRP_TELEBET'
			SELECT DISTINCT
				CASE WHEN wSMSGrp IN ('SMS_GRP_ACCOUNT', 'SMS_GRP_COMMISSION', 'SMS_GRP_OTHER', 'SMS_GRP_PROMO', 'SMS_GRP_STORE', 'SMS_GRP_TELEBET') THEN 'TELSMS' ELSE sst.wSMSGrp END AS RecType,
				sst.wDialCode,
				sst.wTel
			FROM #sSMSTel sst
		)
		INSERT INTO #sAgentTelSMS
		(
			wSMSGrp,
			Tel
		)
		SELECT 
			cats.RecType AS wSMSGrp,
			STRING_AGG( '+' + cats.wDialCode + cats.wTel  , ',') AS Tel
		FROM cteAgentTelSMS cats
		GROUP BY
			cats.RecType
	
		-- INSERT DEFAULT VALUES
		INSERT INTO #sAgentTelSMSCol
		(
			wTel,
			wTelSMS,
			wTelSMS_IOU,
			wTelSMS_Roll,
			wTelSMS_Exp,
			wTelOther
		)
		VALUES
		(   
			NULL,
			NULL, -- wTelSMS - varchar(200)
			NULL, -- wTelSMS_IOU - varchar(200)
			NULL, -- wTelSMS_Roll - varchar(200)
			NULL, -- wTelSMS_Exp - varchar(200)
			NULL  -- wTelOther - varchar(200)
		)
	
		UPDATE satsc
		SET wTel = sats.Tel
		FROM #sAgentTelSMSCol satsc 
		INNER JOIN #sAgentTelSMS sats 
			ON sats.wSMSGrp = 'TEL_GRP_TEL'
	
		UPDATE satsc
		SET wTelSMS = sats.Tel
		FROM #sAgentTelSMSCol satsc 
		INNER JOIN #sAgentTelSMS sats 
			ON sats.wSMSGrp = 'TELSMS'

		UPDATE satsc
		SET satsc.wTelSMS_IOU = sats.Tel
		FROM #sAgentTelSMSCol satsc 
		INNER JOIN #sAgentTelSMS sats 
			ON sats.wSMSGrp = 'SMS_GRP_IOU'
	
		UPDATE satsc
		SET satsc.wTelSMS_Roll = sats.Tel
		FROM #sAgentTelSMSCol satsc 
		INNER JOIN #sAgentTelSMS sats 
			ON sats.wSMSGrp = 'SMS_GRP_ROLLING'
	
		UPDATE satsc
		SET satsc.wTelSMS_Exp = sats.Tel
		FROM #sAgentTelSMSCol satsc 
		INNER JOIN #sAgentTelSMS sats 
			ON sats.wSMSGrp ='SMS_GRP_EXPENSE'
	END

	IF @sSMSGroupSetXML IS NOT NULL  
	BEGIN
		DECLARE @vDataSet_UsrSMSGroupSet TABLE
		(
			RowID BIGINT,
			wSMSGrp VARCHAR(1000), -- this size is needed to store concatenated strings
			wAgentCodeIn VARCHAR(14), 
			wCustomerRid BIGINT,
			wOutputType VARCHAR(10),
			wStatus CHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			RecordState VARCHAR(1)
		);

		CREATE TABLE #sUsrSMSGroupSet
		(
			RowID BIGINT,
			wSMSGrp VARCHAR(50),
			wAgentCodeIn VARCHAR(14),
			wCustomerRid BIGINT,
			wOutputType VARCHAR(10),
			wStatus CHAR(1),
			wUpdBy BIGINT,
			wUpdDt DATETIME2(7),
			RecordState VARCHAR(1)
		);

		DECLARE @sMapping TABLE 
		( 
			wType		VARCHAR(1), 
			wSMSGrp		VARCHAR(30)
		)

		DECLARE @sOutputType TABLE 
		(
			wType		VARCHAR(1),
			wOutputType VARCHAR(10)
		)

		INSERT INTO @sMapping
		(
		    wType,
		    wSMSGrp
		)
		VALUES
		('', 'SMS_GRP_ACCOUNT'),
		('', 'SMS_GRP_COMMISSION'),
		('', 'SMS_GRP_OTHER'),
		('', 'SMS_GRP_PROMO'),
		('', 'SMS_GRP_STORE'),
		('', 'SMS_GRP_MTHINT'), -- added on 08/03/2021, OP# 43090  [Rolipad] 把ROLIPAD『存款與利息』分拆為『存款』和『利息』
		('', 'SMS_GRP_TELEBET'),
		('', 'SMS_GRP_ROLLING'),
		('', 'SMS_GRP_IOU'),
		('', 'SMS_GRP_EXPENSE'),
		('', 'SMS_GRP_BOOKING')

		INSERT INTO @sOutputType
		(
		    wType,
		    wOutputType
		)
		VALUES
		('','SMS_UO'),
		('','APP_UO'),
		('','SMS_SC')

		INSERT INTO @vDataSet_UsrSMSGroupSet
		(
		    RowID,
		    wSMSGrp,
		    wAgentCodeIn,
			wCustomerRid,
		    wOutputType,
		    wStatus,
			wUpdBy,
			wUpdDt,
		    RecordState
		)
		SELECT 
			RowID = T.tmp.value('@RowID', 'BIGINT'),
			wSMSGrp = T.tmp.value('@wSMSGrp', 'VARCHAR(1000)'),
			wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
			wCustomerRid = T.tmp.value('@wCustomerRid', 'BIGINT'),
			wOutputType = T.tmp.value('@wOutputType', 'VARCHAR(10)'),
			wStatus = T.tmp.value('@wStatus', 'CHAR(1)'),
			wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
			wUpdDt = T.tmp.value('@wUpdDt', 'DATETIME2(7)'),
			RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
		FROM @sSMSGroupSetXML.nodes('/DataSet/Record') T(tmp)
		WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

		INSERT INTO #sUsrSMSGroupSet
		(
		    RowID,
		    wSMSGrp,
		    wAgentCodeIn,
			wCustomerRid,
		    wOutputType,
		    wStatus,
			wUpdBy,
			wUpdDt,
		    RecordState
		)
		SELECT 
			smsT.RowID,
		    [value],
		    '' AS wAgentCodeIn,
			smsT.wCustomerRid,
		    smsT.wOutputType,
		    smsT.wStatus,
			smsT.wUpdBy,
			smsT.wUpdDt,
		    smsT.RecordState
		FROM @vDataSet_UsrSMSGroupSet smsT CROSS APPLY STRING_SPLIT(smsT.wSMSGrp, ',') 

		INSERT INTO #sUsrSMSGroupSet
		(
		    RowID,
		    wSMSGrp,
		    wAgentCodeIn,
			wCustomerRid,
		    wOutputType,
		    wStatus,
			wUpdBy,
			wUpdDt,
		    RecordState
		)
		SELECT 
			0 AS RowID,
            sm.wSMSGrp,
            '' AS wAgentCodeIn,
            susgs.wCustomerRid,
            sot.wOutputType,
            'T' wStatus,
            susgs.wUpdBy,
            susgs.wUpdDt,
            'I' AS RecordState
		FROM @sMapping sm
		INNER JOIN @sOutputType sot
			ON sot.wType = sm.wType
		LEFT JOIN #sUsrSMSGroupSet susgs
			ON susgs.wSMSGrp = sm.wSMSGrp
			AND susgs.wOutputType = sot.wOutputType
			AND susgs.wSMSGrp <> ''
		WHERE susgs.RowID IS NULL

		;WITH cteUpdateList AS (
			SELECT 
				TOP 1
				susgs.RowID,                
                susgs.wUpdBy,
                susgs.wUpdDt
			FROM #sUsrSMSGroupSet susgs
			WHERE susgs.wStatus = 'A'
		)		
		UPDATE susgs SET susgs.wUpdBy = cul.wUpdBy, susgs.wUpdDt = cul.wUpdDt
		FROM #sUsrSMSGroupSet susgs
		INNER JOIN cteUpdateList cul
			ON cul.RowID = susgs.RowID
		WHERE 
			susgs.wStatus = 'T'
			   
		SET @sSMSGroupSetXML = '';
		SELECT
		    @sSMSGroupSetXML = (
		        SELECT RowID,
		                wSMSGrp,
		                wAgentCodeIn,
						wCustomerRid,
		                wOutputType,
		                wStatus,
						wUpdBy,
						wUpdDt,
		                RecordState 
				FROM #sUsrSMSGroupSet
				WHERE wSMSGrp <> ''
		        FOR XML RAW('Record'), ROOT('DataSet')
		    );
	END

	--update AUTH upLvlAgentCodeIn
	UPDATE sa
	SET sa.wUpLvlAgentCodeIn = ma.wAgentCodeIn 
	FROM #sAgentFormTran sa
	INNER JOIN RollsMary.dbo.mAgent ma ON ma.wType = 'AGENT'
	INNER JOIN #sAgentAccFormTran saaft ON saaft.FormNumber = ma.wFormNumber
	WHERE sa.wType = 'AUTH'

	-- save wUpLvlAgentCodeIn , wCName to Variable
	-- added on 22/07/2019
	SELECT 
		@sUpLvlAgentCodeIn = wUpLvlAgentCodeIn,
		@sCName = wCName
	FROM #sAgentFormTran


	INSERT INTO #sAgentInsert
	(
	    RowID,
	    wCompNo,
	    wCageCodeIn,
	    wAgentCode,
	    wSubCode,
	    wAgentCodeIn,
	    wCName,
	    wNickName,
	    wSex,
	    wBirthDate,
	    wAddress,
	    wTel,
	    wTelSMS, -- 
	    wIDType,
	    wOthersIDType,
	    wIDNo,
	    wIDExpireDate,
	    wNationality,
	    wProvince,
	    wLang1,
	    wLang2,
	    wEmail,
	    wWebPassword,
	    wAgentLevel,
	    wUpLvlAgentCodeIn,
	    wIntroducerCodeIn,
	    wMemberCardNo,
	    wCreateDate,
	    wLineGrp,
	    wType,
	    wUpdBy,
	    wUpdDt,
	    wStoreLock,
	    wStoreNegative,
	    wStoreNoInt,
	    wIntroducerStaff,
	    wCity,
		wAuthBy, -- may need  -- added on 18/12/2019
	    wGroupNo,
	    wAgentNo,
	    wAgentCode_Old,
	    wShareGrp,
	    wAgentCode_Display,
	    wAcctType,
	    wTitle,
		wTitleOther, -- added on 18/12/2019
	    wPinyin,
		wPhoneOthers,  -- added on 18/12/2019
		wPhoneSameAsSms, -- added on 18/12/2019
		wSmsTested, -- added on 18/12/2019
		wWeibo, -- added on 18/12/2019
		wQQ, -- added on 18/12/2019
		wFacebook, -- added on 18/12/2019
		wOtherSocialMedia, -- added on 18/12/2019
		wPostalCode, -- added on 18/12/2019
		wDtCrt,  -- added on 18/12/2019
		wDtApproved,  -- added on 18/12/2019
		wApprovedby, -- added on 18/12/2019
	
	    wWeChat,
	    wCrtby,
	    wCountry,
	    wPassptExpiry,
		wCanBeElite, -- added on 18/12/2019
	    wIsInterestedInGoft, -- added on 18/12/2019
	    wIsBindingMobileSunApps, -- added on 18/12/2019
		wOverseasVIPExp, -- added on 18/12/2019
	    wOverseasVIPExpDtl, -- added on 18/12/2019
	    wIVRPwd,
	    wNoIVR,
		wOccupation, -- added on 18/12/2019
	    wAssetsReport, -- added on 18/12/2019
	    wOverseasTimes, -- added on 18/12/2019
	    wOverseasArea, -- added on 18/12/2019
	    wOverseasFrequency, -- added on 18/12/2019
	    wOtherCageCredit, -- added on 18/12/2019
	    wOtherCage, -- added on 18/12/2019
	    wOtherCageType, -- added on 18/12/2019
	    wPost, -- added on 18/12/2019
	
	    wAuthIdentity,
	    wAppliedBy,
	    wFormNumber,
	    wStatus,
	    wWrittenLang,
	    wContactMethod,
	    wIsShareGrp,
	    wIsSysTelbPw,
	    wCounty,
	
		wRelation, -- added on 18/12/2019
	    wRelativeName, -- added on 18/12/2019
	    wRelativeDepartment, -- added on 18/12/2019
	    wAgentCreateAmt, -- added on 18/12/2019
	    wPercentAgent, -- added on 18/12/2019
	    wPercentPlayer, -- added on 18/12/2019
	
		wSMS_Remark, -- added on 18/12/2019
	    wWhatsapp, -- added on 18/12/2019
	    wLine, -- added on 18/12/2019
	
		wAccountType, -- added on 30/12/2019
		wAccountType1,
	
	    wProvinceCode,
	    wCityCode,
	    wCountyCode,
	    wStreetCode,
	    wPlaceOfIssue,
		wStaffReferral, -- added on 16/03/2020
		wTelSMS_IOU,   -- added on 17/03/2020
		wTelSMS_Roll,  -- added on 17/03/2020
		wTelSMS_Exp,   -- added on 17/03/2020
		wTelOther      -- added on 17/03/2020
	)
	SELECT 
		RowID,
        wCompNo,
        wCageCodeIn,
        wAgentCode,
        wSubCode,
        wAgentCodeIn,
        wCName,
        wNickName,
        wSex,
        wBirthDate,
        wAddress,
        satsc.wTel,
        satsc.wTelSMS, -- 
        wIDType,
        wOthersIDType,
        wIDNo,
        wIDExpireDate,
        wNationality,
        wProvince,
        wLang1,
        wLang2,
        wEmail,
        wWebPassword,
        wAgentLevel,
        wUpLvlAgentCodeIn,
        wIntroducerCodeIn,
        wMemberCardNo,
        wCreateDate,
        wLineGrp,
        wType,
        wUpdBy,
        wUpdDt,
        'N',
        'N',
		'N',
        wIntroducerStaff,
        wCity,
		wAuthBy, -- wAuthBy -- updated on 12/03/2020
        wGroupNo,
        wAgentNo,
        wAgentCode_Old,
        wShareGrp,
        wAgentCode_Display,
        wAcctType,
        wTitle,
		N'', -- wTitleOther  -- added on 18/12/2019
        wPinyin,
		N'', -- wPhoneOthers -- added on 18/12/2019
		N'', -- wPhoneSameAsSms -- added on 18/12/2019
		'', -- wSmsTested -- added on 18/12/2019
		N'', -- wWeibo -- added on 18/12/2019
		'', -- wQQ -- added on 18/12/2019
		N'', -- wFacebook -- added on 18/12/2019
		N'',-- wOtherSocialMedia -- added on 18/12/2019
		'',--  wPostalCode -- added on 18/12/2019
		-- If the value is a varchar of datetime2, first cast it to a datetime2 and then to a datetime
		CAST(wCreateDate AS DATETIME) AS wDtCrt, --wDtCrt  -- added on 18/12/2019 
		CAST(wCreateDate AS DATETIME) AS wDtApproved, --wDtApproved  -- added on 18/12/2019
		wApprovedby, --wApprovedby -- updated on 12/03/2020
        wWeChat,
        wCrtby,
        wCountry,
        wPassptExpiry,
		'', -- wCanBeElite -- added on 18/12/2019
		'', -- wIsInterestedInGoft -- added on 18/12/2019
		'', --wIsBindingMobileSunApps -- added on 18/12/2019
		'', --wOverseasVIPExp -- added on 18/12/2019
		N'', --wOverseasVIPExpDtl -- added on 18/12/2019
        wIVRPwd,
        wNoIVR,
		N'', --wOccupation, -- added on 18/12/2019
		N'', --wAssetsReport, -- added on 18/12/2019
		N'', --wOverseasTimes, -- added on 18/12/2019
		N'', --wOverseasArea, -- added on 18/12/2019
		N'', --wOverseasFrequency, -- added on 18/12/2019
		N'', --wOtherCageCredit, -- added on 18/12/2019
		N'', --wOtherCage, -- added on 18/12/2019
		'', --wOtherCageType, -- added on 18/12/2019
		N'', --wPost, -- added on 18/12/2019

        wAuthIdentity,
        wAppliedBy,
        wFormNumber,
        wStatus,
		wWrittenLang,  -- added on 17/07/2019
		wContactMethod,
		wIsShareGrp,
		NULL,
		wCounty,
		N'', --wRelation -- added on 18/12/2019
		N'', --wRelativeName -- added on 18/12/2019
		N'', --wRelativeDepartment -- added on 18/12/2019
		N'', --wAgentCreateAmt -- added on 18/12/2019
		N'', --wPercentAgent -- added on 18/12/2019
		N'', --wPercentPlayer -- added on 18/12/2019
		N'', --wSMS_Remark, -- added on 18/12/2019
		N'', --wWhatsapp, -- added on 18/12/2019
		'', --wLine, -- added on 18/12/2019
		N'N01' , --wAccountType --added on 30/12/2019
		'',
		wProvinceCode,
		wCityCode,
		wCountyCode,
		wStreetCode,
		wPlaceOfIssue,
		wStaffReferral, -- added on 16/03/2020
		satsc.wTelSMS_IOU,
		satsc.wTelSMS_Roll,  -- added on 17/03/2020
		satsc.wTelSMS_Exp,   -- added on 17/03/2020
		satsc.wTelOther      -- added on 17/03/2020
	FROM #sAgentFormTran, #sAgentTelSMSCol satsc

	--update 返Agent既wIsSysTelbPw
	UPDATE #sAgentInsert
	SET wIsSysTelbPw = 'Y' WHERE wType = 'AGENT' 

	SET @sXML_AgentInsert = '';
    SELECT @sXML_AgentInsert = (
        SELECT RowID,
               wCompNo,
               wCageCodeIn,
               wAgentCode,
               wSubCode,
               wAgentCodeIn,
               wCName,
               wNickName,
               wSex,
               wBirthDate,
               wAddress,
               wTel,
               wTelSMS,
               wIDType,
               wOthersIDType,
               wIDNo,
               wIDExpireDate,
               wNationality,
               wProvince,
               wLang1,
               wLang2,
               wEmail,
               wWebPassword,
               wAgentLevel,
               wUpLvlAgentCodeIn,
               wIntroducerCodeIn,
               wMemberCardNo,
               wCreateDate,
               wLineGrp,
               wType,
               wUpdBy,
               wUpdDt,
               wStoreLock,
               wStoreNegative,
			   wStoreNoInt,
               wIntroducerStaff,
               wCity,
			   wAuthBy, -- may need  -- added on 18/12/2019
               wGroupNo,
               wAgentNo,
               wAgentCode_Old,
               wShareGrp,
               wAgentCode_Display,
               wAcctType,
               wTitle,
			   wTitleOther, -- added on 18/12/2019
               wPinyin,
			   wPhoneOthers,  -- added on 18/12/2019
			   wPhoneSameAsSms, -- added on 18/12/2019
			   wSmsTested, -- added on 18/12/2019
			   wWeibo, -- added on 18/12/2019
			   wQQ, -- added on 18/12/2019
			   wFacebook, -- added on 18/12/2019
			   wOtherSocialMedia, -- added on 18/12/2019
			   wPostalCode, -- added on 18/12/2019
			   wDtCrt,  -- added on 18/12/2019
			   wDtApproved,  -- added on 18/12/2019
			   wApprovedby, -- added on 18/12/2019
               wWeChat,
               wCrtby,
               wCountry,
               wPassptExpiry,
			   wCanBeElite, -- added on 18/12/2019
			   wIsInterestedInGoft, -- added on 18/12/2019
			   wIsBindingMobileSunApps, -- added on 18/12/2019
			   wOverseasVIPExp, -- added on 18/12/2019
			   wOverseasVIPExpDtl, -- added on 18/12/2019
               wIVRPwd,
               wNoIVR,
			   wOccupation, -- added on 18/12/2019
			   wAssetsReport, -- added on 18/12/2019
			   wOverseasTimes, -- added on 18/12/2019
			   wOverseasArea, -- added on 18/12/2019
			   wOverseasFrequency, -- added on 18/12/2019
			   wOtherCageCredit, -- added on 18/12/2019
			   wOtherCage, -- added on 18/12/2019
			   wOtherCageType, -- added on 18/12/2019
			   wPost, -- added on 18/12/2019
               wAuthIdentity,
               wAppliedBy,
               wFormNumber,
               wStatus,
			   wWrittenLang,  -- added on 17/07/2019
			   wContactMethod,
			   wIsShareGrp,
			   wIsSysTelbPw,
			   wCounty,
			   wRelation, -- added on 18/12/2019
			   wRelativeName, -- added on 18/12/2019
			   wRelativeDepartment, -- added on 18/12/2019
			   wAgentCreateAmt, -- added on 18/12/2019
			   wPercentAgent, -- added on 18/12/2019
			   wPercentPlayer, -- added on 18/12/2019
			   wSMS_Remark, -- added on 18/12/2019
			   wWhatsapp, -- added on 18/12/2019
			   wLine, -- added on 18/12/2019
			   wAccountType, -- added on 30/12/2019
			   wAccountType1,
			   wProvinceCode,
			   wCityCode,
			   wCountyCode,
			   wStreetCode,
			   wPlaceOfIssue,
			   wStaffReferral, -- added on 16/03/2020
			   1000000 AS wSunAppTransferLimit,
			   wTelSMS_IOU,   -- added on 17/03/2020
			   wTelSMS_Roll,  -- added on 17/03/2020
			   wTelSMS_Exp,   -- added on 17/03/2020
			   wTelOther      -- added on 17/03/2020
		FROM #sAgentInsert
        FOR XML RAW('Record'), ROOT('DataSet')
    );


	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';	


	-- call RollsMary.spa.SetAgentInsert with try-catch
	---------------------------------------------------
	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking
        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END


		--- add status -> P -> A
	---------------------------------------------------

		--update返 AgentCodeIn -> A
		
		SET @sAgentXML = ''
		SELECT @sAgentXML = (
			SELECT 
				RowID,
				wCompNo,
				wCageCodeIn,
				wAgentCode,
				wSubCode,
				wAgentCodeIn,
				wCName,
				wNickName,
				wSex,
				wBirthDate,
				wAddress,
				wIDType,
				wOthersIDType,
				wIDNo,
				wIDExpireDate,
				wNationality,
				wProvince,
				wLang1,
				wLang2,
				wEmail,
				wWebPassword,
				wAgentLevel,
				wUpLvlAgentCodeIn,
				wIntroducerCodeIn,
				wMemberCardNo,
				wCreateDate,
				wLineGrp,
				wType,
				wUpdBy,
				wUpdDt,
				wIntroducerStaff,
				wCity,
				wAuthBy, -- updated on 12/03/2020
				wGroupNo,
				wAgentNo,
				wAgentCode_Old,
				wShareGrp,
				wAgentCode_Display,
				wAcctType,
				wTitle,
				wPinyin,
				wApprovedby, -- updated on 12/03/2020
				wWeChat,
				wCrtby,
				wCountry,
				wPassptExpiry,
				wIVRPwd,
				wNoIVR,
				wAuthIdentity,
				wAppliedBy,
				wFormNumber,
				wStatus,
				wWrittenLang,  -- added on 17/07/2019
				wContactMethod,
				wIsShareGrp,
				wCounty,
				wProvinceCode,
				wCityCode,
				wCountyCode,
				wStreetCode,
				wPlaceOfIssue,
				wFollowByUsrID, -- updated on 12/03/2020
				wStaffReferral, -- addded on 16/03/2020
				wProfessionCode, -- added on 05/10/2020 (OP 40782)
				wProfessionRemark, -- added on 05/10/2020 (OP 40782)
				wProfessionPosition, -- added on 05/10/2020 (OP 40782)
				wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
				wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
			FROM #sAgentFormTran          
			FOR XML RAW('Record'), ROOT('DataSet')
		)

		SET @sXML_AgentAccFormTran = '';
        
		SELECT
			@sXML_AgentAccFormTran = (
				SELECT
					@pRowID AS RowID,
					saaft.CompNo AS CompNo,
					saaft.SeqNo,
					saaft.CrtTimestamp,
					saaft.CrtBy,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT,
					saaft.FormNumber,
					saaft.AgentType ,
					saaft.AgentCodeOld ,
					'' AS AgentCodeIn,
					'A' AS RecStatus,
					CONVERT(NVARCHAR(MAX),@sAgentXML) AS AgentXML,
					CONVERT(NVARCHAR(MAX), saaft.UsrSMSTelXML) AS UsrSMSTelXML,
					CONVERT(NVARCHAR(MAX), saaft.UsrSMSGroupSetXML) AS UsrSMSGroupSetXML,
					CONVERT(NVARCHAR(MAX), saaft.AuthAccessXML) AS AuthAccessXML,
					CONVERT(NVARCHAR(MAX), saaft.SunAppsPermissionXML) AS SunAppsPermissionXML,
					saaft.TermsVer AS TermsVer, -- added on 19/07/2019
					saaft.UsrSMSLog -- added on 15/07/2021 OP#44509
				FROM #sAgentAccFormTran saaft 
			    FOR XML RAW('Record'), ROOT('DataSet')
			);

		--update返AgentAccFormTran -> A
		
		EXEC roli.SetAgentAccFormTran @pXML = @sXML_AgentAccFormTran,                 -- xml
		                              @pActionType = 'U',            -- char(1)
		                              @pMainCompNo = @pMainCompNo,             -- int
		                              @pTestMode = @pTestMode,               -- int
		                              @pNonceToken = '',            -- varchar(64)
		                              @pErrCode = @pErrCode OUTPUT, -- int
		                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		---------------------------------------------------

		DECLARE @pRtnCode INT,
		@pErrMessage NVARCHAR(2000);

		INSERT INTO #sAgentDtls	
		EXEC RollsMary.spa.SetAgentInsert	@pSessionInfo = N'',                -- nvarchar(255)
											@pRtnCode = @pRtnCode OUTPUT,       -- int
											@pErrMessage = @pErrMessage OUTPUT, -- nvarchar(2000)
											@pRowCompNo = @pMainCompNo,                    -- int
											@pMAgent = @sXML_AgentInsert,                    -- xml
											@pIsSyncOthLineGrp = 1,          -- bit
											@pUsrSMSTel = @sSMSTelXML,                 -- xml
											@pUsrSMSGroupSet = @sSMSGroupSetXML,             -- xml
											@pLogDetail = NULL                   -- xml

		IF @pRtnCode <> 0
		BEGIN
			RAISERROR(@pErrMessage, 16, 1);
		END;
	
		----------------------------------------------------------------

		SELECT TOP 1 
			@sNewAgentCodeIn = RowID,
			@sNewAgentCodeOld = wAgentCode_Old
		FROM #sAgentDtls 
	

		--update返 AgentCodeIn 
		UPDATE sa 
		SET wAgentCodeIn = @sNewAgentCodeIn 
		FROM #sAgentFormTran sa 

		SET @sAgentXML = ''
		SELECT @sAgentXML = (
			SELECT 
				RowID,
                wCompNo,
                wCageCodeIn,
                wAgentCode,
                wSubCode,
                wAgentCodeIn,
                wCName,
                wNickName,
                wSex,
                wBirthDate,
                wAddress,
                wIDType,
                wOthersIDType,
                wIDNo,
                wIDExpireDate,
                wNationality,
                wProvince,
                wLang1,
                wLang2,
                wEmail,
                wWebPassword,
                wAgentLevel,
                wUpLvlAgentCodeIn,
                wIntroducerCodeIn,
                wMemberCardNo,
                wCreateDate,
                wLineGrp,
                wType,
                wUpdBy,
                wUpdDt,
                wIntroducerStaff,
                wCity,
				wAuthBy, -- updated on 12/03/2020
                wGroupNo,
                wAgentNo,
                wAgentCode_Old,
                wShareGrp,
                wAgentCode_Display,
                wAcctType,
                wTitle,
                wPinyin,
				wApprovedby, -- updated on 12/03/2020
                wWeChat,
                wCrtby,
                wCountry,
                wPassptExpiry,
                wIVRPwd,
                wNoIVR,
                wAuthIdentity,
                wAppliedBy,
                wFormNumber,
				wStatus,
				wWrittenLang,  -- added on 17/07/2019
				wContactMethod,
				wIsShareGrp,
				wCounty,
			    wProvinceCode,
			    wCityCode,
			    wCountyCode,
			    wStreetCode,
			    wPlaceOfIssue,
				wFollowByUsrID, -- updated on 12/03/2020
				wStaffReferral, -- addded on 16/03/2020
				wProfessionCode, -- added on 05/10/2020 (OP 40782)
				wProfessionRemark, -- added on 05/10/2020 (OP 40782)
				wProfessionPosition, -- added on 05/10/2020 (OP 40782)
				wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
				wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
			FROM #sAgentFormTran          
			FOR XML RAW('Record'), ROOT('DataSet')
			)

		SET @sXML_AgentAccFormTran = '';
        
		SELECT
			@sXML_AgentAccFormTran = (
				SELECT
					@pRowID AS RowID,
					saaft.CompNo AS CompNo,
					saaft.SeqNo,
					saaft.CrtTimestamp,
					saaft.CrtBy,
					@pUpdBy AS UpdBy,
					@sNow AS UpdDT,
					saaft.FormNumber,
					saaft.AgentType,
					ISNULL(@sNewAgentCodeOld, N'') AS AgentCodeOld,
					@sNewAgentCodeIn AS AgentCodeIn,
					'C' AS RecStatus, -- updated on 11/03/2020
					CONVERT(NVARCHAR(MAX),@sAgentXML) AS AgentXML,
					CONVERT(NVARCHAR(MAX), saaft.UsrSMSTelXML) AS UsrSMSTelXML,
					CONVERT(NVARCHAR(MAX), saaft.UsrSMSGroupSetXML) AS UsrSMSGroupSetXML,
					CONVERT(NVARCHAR(MAX), saaft.AuthAccessXML) AS AuthAccessXML,
					CONVERT(NVARCHAR(MAX), saaft.SunAppsPermissionXML) AS SunAppsPermissionXML,
					saaft.TermsVer AS TermsVer, -- added on 19/07/2019
					saaft.UsrSMSLog -- added on 15/07/2021 OP#44509
				FROM #sAgentAccFormTran saaft 
				FOR XML RAW('Record'), ROOT('DataSet')
				);

		--update返AgentAccFormTran
		
		EXEC roli.SetAgentAccFormTran @pXML = @sXML_AgentAccFormTran,                 -- xml
		                              @pActionType = 'U',            -- char(1)
		                              @pMainCompNo = @pMainCompNo,             -- int
		                              @pTestMode = @pTestMode,               -- int
		                              @pNonceToken = '',            -- varchar(64)
		                              @pErrCode = @pErrCode OUTPUT, -- int
		                              @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		

		-----------------------------------------------------------------------------
		--Auth Access
		
		IF @sAuthAccessXML IS NOT NULL  
		BEGIN
			DECLARE @vDataSet_AuthAccess TABLE
			(
				RowID BIGINT,
				wAgentCodeIn VARCHAR(14),
				wAuTypeCode VARCHAR(1000),
				wValue CHAR(1),
				wUpdBy BIGINT,
				wUpdDt DATETIME2(7)
			);
			CREATE TABLE #sAuthAccess
			(
				RowID BIGINT,
				wAgentCodeIn VARCHAR(14),
				wAuTypeCode VARCHAR(25),
				wValue CHAR(1),
				wUpdBy BIGINT,
				wUpdDt DATETIME2(7)
			)

			INSERT INTO @vDataSet_AuthAccess
			(
				RowID,
				wAgentCodeIn,
				wAuTypeCode,
				wValue,
				wUpdBy,
				wUpdDt
			)

			SELECT 
				RowID = T.tmp.value('@RowID', 'BIGINT'),
				wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
				wAuTypeCode = T.tmp.value('@wAuTypeCode', 'VARCHAR(1000)'),
				wValue = T.tmp.value('@wValue', 'char(1)'),
				wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
				wUpdDt = T.tmp.value('@wUpdDt', 'DateTime2(7)')		
			FROM @sAuthAccessXML.nodes('/DataSet/Record') T(tmp)
			WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL

			INSERT INTO #sAuthAccess
			(
				RowID,
				wAgentCodeIn,
				wAuTypeCode,
				wValue,
				wUpdBy,
				wUpdDt
			)
			SELECT 
				vdsaa.RowID,
				@sNewAgentCodeIn,
				value,
				vdsaa.wValue,
				vdsaa.wUpdBy,
				vdsaa.wUpdDt
			FROM @vDataSet_AuthAccess vdsaa CROSS APPLY STRING_SPLIT(vdsaa.wAuTypeCode, ',') 

			SET @sAuthAccessXML = '';
				SELECT
					@sAuthAccessXML = (
						SELECT 
							RowID,
							wAgentCodeIn,
							wAuTypeCode,
							wValue,
							wUpdBy,
							wUpdDt 
						FROM #sAuthAccess
						FOR XML RAW('Record'), ROOT('DataSet')
					);

			EXEC RollsMary.spa.SetAgentAuthAccess @pXML = @sAuthAccessXML,                 -- xml
											@pMainCompNo = @pMainCompNo,             -- int
											@pTestMode = @pTestMode,               -- int
											@pNonceToken = '',            -- varchar(64)
											@pErrCode = @pErrCode OUTPUT, -- int
											@pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;

		END

		------------------------------------------------------------------------------------------------------------------------------------------
		-- write to eQueProcs to call WriteApiLog -- added on 06/12/2019
		

		IF (SELECT COUNT(*) FROM dbo.AgentAccFormTran aaft
			WHERE 
			aaft.SunAppsPermissionXML.exist('*') <> 0
			AND aaft.RowID = @pRowID AND aaft.AgentType <> 'AGENT'
			) > 0
		BEGIN

			DECLARE 
				@sSunAppsPermissions XML,
				@sPermissionNames VARCHAR(1000),
				@sSyncUrl AS nvarchar(3000),
				@sSunAppsPermissionDataStr AS NVARCHAR(max) = '',
				@sQueryStr VARCHAR(500),
				@sApiName VARCHAR(50) = 'SUNAppAuthPermission';

			SELECT
				@sSunAppsPermissions = aaft.SunAppsPermissionXML
			FROM dbo.AgentAccFormTran aaft
			WHERE aaft.RowID = @pRowID
			
			SELECT TOP (1)	 		  
				@sPermissionNames = T.tmp.value('@PermissionNames', 'VARCHAR(1000)')
			FROM @sSunAppsPermissions.nodes('/DataSet/Record') T(tmp)
			
			SELECT 
				@sSyncUrl = mst.wValue
			FROM RollsMary.dbo.mSysTable mst
			WHERE mst.wItemCode = 'SUNCITYGRP_SUNAPP_URL'

			SET @sQueryStr = @sSyncUrl + 'SetPermissions' -- http://10.0.8.61:8888/suncitygroup/apiSunApps/SetPermissions as of 06/12/2019 (DEV)

			SET @sSunAppsPermissionDataStr = N'{"Agent_CodeIn":"' + @sNewAgentCodeIn + N'", "permissionNames":"' + @sPermissionNames + N'"}'

			--EXEC RollsMary.spa.WriteApiLog	@pCompNo = @pMainCompNo,                       -- int
			--								@pApiName = @sApiName,                     -- varchar(50)
			--								@pQueryStr = @sQueryStr ,                   -- nvarchar(max)
			--								@pPostData = @sSunAppsPermissionDataStr,                   -- nvarchar(max)
			--								@pTranType = 'O',                    -- varchar(1)
			--								@pSrc = 'RollsMary',                         -- varchar(10)
			--								@pResponse = N'',                   -- nvarchar(max)
			--								@pFailCnt = 0,                      -- int
			--								@pReferRID = 0,                     -- bigint
			--								@pStatus = 'O',                      -- varchar(1)
			--								@pActionDt = NULL, -- datetime2(7)
			--								@pType = '',                        -- varchar(10)
			--								@pRtnCode = @pErrCode OUTPUT,       -- int
			--								@pErrMsg = @pErrMsg OUTPUT          -- nvarchar(2000)

			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
		END

		------------------------------------------------------------------------------------------------------------------------------------------


		DECLARE @sAgentDtl XML, @sAgentExt XML, @sUsrSMSTel XML, @sAuthAccess XML
		SET @sAgentDtl = ''
		SET @sAgentExt = ''
		SET @sUsrSMSTel = ''
		SET @sAuthAccess = ''

		SELECT @sAgentDtl = (
			SELECT 
				RowID,
				wCompNo,
				wCageCodeIn,
				wAgentCode,
				wGroupNo,
				wAgentNo,
				wAgentCode_Src,
				wAgentCode_Old,
				wShareGrp,
				wAgentCode_Display,
				wSubCode,
				wAgentCodeIn,
				wCName,
				wEName,
				wNickName,
				wSex,
				wBirthDate,
				wAddress,
				wTel,
				wTelSMS,
				wTelSMS_Roll,
				wIDType,
				wOthersIDType,
				wIDNo,
				wIDExpireDate,
				wNationality,
				wProvince,
				wLang1,
				wLang2,
				wEmail,
				wRemark,
				wGroupRemark,
				wWebPassword,
				wAgentLevel,
				wUpLvlAgentCodeIn,
				wIntroducerCodeIn,
				wIntroducerCodeIn2,
				wIntroducerRemark,
				wAllLevelAgentCodeIn,
				wMemberCardNo,
				wAuComm,
				wAuStore,
				wAuIOU,
				wAuRoom,
				wAuTicket,
				wAuExp,
				wAuStoreBook,
				wAuShopping,
				wAuOther,
				wAuOtherRemark,
				wRelateAgentCodeIn,
				wAccountType,
				wAccountType1,
				wCreateDate,
				wTerminateDate,
				wLineGrp,
				wStatus,
				wCurAgentCodeIn,
				wCurAgentCode,
				wType,
				wUpdBy,
				wUpdDt,
				wTelSMS_IOU,
				wStoreLock,
				wStoreNegative,
				wSort1,
				wSort2,
				wSort3,
				wShareJoinDate,
				wIsShareGrp,
				wShareLevel,
				wStoreAmt,
				wStoreNoInt,
				wTelSMS_Exp,
				wSmsSingleRoom,
				wTelOther,
				wIntroducerStaff,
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
				wWeChat,
				wQQ,
				wFacebook,
				wSMS_Remark,
				wWhatsapp,
				wLine,
				wOtherSocialMedia,
				wPostalCode,
				wStaffReferral,
				wSpokenLang,
				wSpokenOther,
				wWrittenLang,
				wContactMethod,
				wHasNameCard,
				wCrtby,
				wApprovedby,
				wCountry,
				wDtCrt,
				wPassptExpiry,
				wDtApproved,
				wCanBeElite,
				wIsInterestedInGoft,
				wIsBindingMobileSunApps,
				wIsNameCardProvided,
				wOverseasVIPExp,
				wOverseasVIPExpDtl,
				wRelation,
				wRelativeName,
				wRelativeDepartment,
				wAgentType,
				wLevelType,
				wHoldStoreCashChip,
				wStoreNegativeAmt,
				wExpTerminate,
				wExpAutoTransfer,
				wEliteMember,
				wViewGrp FROM #sAgentDtls   
			FOR XML RAW('Record'), ROOT('DataSet')
			)	 
		
		SELECT @sAgentExt = (
			SELECT 
				mae.wAgentCodeIn,
				mae.wOutsideCreditRemark,
				mae.wIntroducerCredit,
				mae.wStopM,
				-- mae.wStopMRecoverCount,
				mae.wStopSettleTran,
				mae.wCreditBlackList,
				-- mae.wLastSettleDt,
				-- mae.wLastOverdueSettleDt,
				mae.wExpCreditAmt,
				mae.wStopExp,
				mae.wExpAutoPay,
				mae.wMarketLevelType,
				-- mae.wAccAppFormData,
				-- mae.wAccAppFormSignRID,
				mae.wSmallAmount,
				mae.wRollSMSUnderAgent,
				mae.wDownloadSunCityApp,
				mae.wSubscribeSunCity,
				mae.wIntroSunChat,
				mae.wDoNotDistrubList,
				mae.wCardValidFrom,
				mae.wFirstChoiceMessage,
				mae.wMembershipClubRemark,
				mae.wInternalUse,
				saft.wPlaceOfIssue,
				mae.wBindingSunAppTel,
				mae.wUpdBy,
				mae.wUpdDt,
				mae.wIsSupremacy,
				mae.wStoreOutPeriodLimit,
				mae.wStoreOutPeriodLimitAmt,
				mae.wStoreOutOneTimeLimit,
				mae.wStoreOutOneTimeLimitAmt,
				mae.wIsManualAgentType,
				mae.wIsPatron,
				mae.wIsMDCount,
				mae.wMDAdjust,
				mae.wIsNewsSubscripted,
				mae.wIsIntroSunChat,
				mae.wIsOnDontDisturbList,
				mae.wAgentTypeRemark,
				mae.wExtGrpProfitRate,
				mae.wIsExtGrp,
				mae.wLabelCashSecretPlay,
				mae.wLabelCreditSecretPlay,
				mae.wLabelIsFreeMargin,
				mae.wIsFamous,
				mae.wSunAppTransferLimit,
				mae.wIsSpecApprovedCredit,
				saft.wProvinceCode,
				saft.wCityCode,
				saft.wCountyCode,
				saft.wStreetCode,
				mae.wIsCompRelate,
				mae.wAgentCodeIn_CompRelate,
				-- mae.wStatusRecoverCount,
				saft.wFollowByUsrID, -- updated pn 12/03/2020
				mae.wAuRemark,
				mae.wAuRemarkValue,
				mae.wIsSpecialCreateAcct,
				mae.wSpecialCreateDept,
				mae.wSpecialCreateContent,
				mae.wIsSpecialCreateQualified,
				mae.wOtherLineGrpStoreNegative,
				mae.wOtherLineGrpStoreNegativeAmt,
				saft.wProfessionCode, -- added on 05/10/2020 (OP 40782)
				saft.wProfessionRemark, -- added on 05/10/2020 (OP 40782)
				saft.wProfessionPosition, -- added on 05/10/2020 (OP 40782)
				saft.wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
				saft.wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
			FROM RollsMary.dbo.mAgentExt mae 
			INNER JOIN #sAgentFormTran saft 
				ON mae.wAgentCodeIn = saft.wAgentCodeIn  
			FOR XML RAW('Record'), ROOT('DataSet'))  

		SELECT @sUsrSMSTel = (
			SELECT  
				RowID,
				wAgentCodeIn,
				wType,
				wUserLineGrp,
				wDialCode,
				wTel,
				wSMSGrp,
				wManageLvlAgentCodeIn,
				wSeq,
				wCountryCode,
				wSunBinding,
				wUpdBy,
				wUpdDt,
				wStatus 
			FROM RollsMary.dbo.eUsrSMSTel 
			WHERE 
				wAgentCodeIn = @sNewAgentCodeIn 
				AND wStatus <> 'T'
			FOR XML RAW('Record'), ROOT('DataSet'))  

		SELECT @sAuthAccess = (
			SELECT 
				RowID,
				wAgentCodeIn,
				wAuTypeCode,
				wValue,
				wUpdBy,
				wUpdDt 
			FROM RollsMary.dbo.mAgentAuthAccess 
			WHERE wAgentCodeIn = @sNewAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet'))

		--call spa.AgentExt 做update
	
		EXEC RollsMary.spa.SetAgentExt @pXML = @sAgentExt,                 -- xml
									   @pActionType = 'U',            -- char(1)
									   @pMainCompNo = @pMainCompNo,             -- int
									   @pRtnTable = '',              -- char(1)
									   @pNonceToken = '',            -- varchar(64)
									   @pLogDetail = NULL,
									   @pErrCode = @pErrCode OUTPUT, -- int
									   @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
	
		-- Logging after insert success
		SELECT 
			@sFormNumber = FormNumber,
			@sAgentType = AgentType,
			@sSeqNo = SeqNo
		FROM #sAgentAccFormTran

		-- SunAppsPermissions
		CREATE TABLE #sSunAppsPermission 
		(
			PermissionNames VARCHAR(1000)
		);

		INSERT INTO #sSunAppsPermission
		(
		   PermissionNames
		)
		SELECT
			PermissionNames = T.tmp.value('@PermissionNames', 'VARCHAR(1000)')
		FROM @sSunAppsPermissionXML.nodes('/DataSet/Record') T(tmp)
		WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL

		DECLARE @sSunAppsPermissionTrimmedXML XML = NULL;
		SELECT @sSunAppsPermissionTrimmedXML = (
				SELECT 
					PermissionNames
				FROM #sSunAppsPermission
				FOR XML RAW('Record'), ROOT('DataSet')
			);

		EXEC roli.SetAgentAccFormTranLog @pRowID = 0,                  -- bigint
										 @pAgentCodeIn = @sNewAgentCodeIn, --varchar(14)
										 @pXMLAgentData = @sAgentDtl,        -- xml
										 @pXMLAgentExtData = @sAgentExt,     -- xml
										 @pXMLUsrSMSTelData = @sUsrSMSTel,    -- xml
										 @pXMLAuthAccessData = @sAuthAccess,   -- xml
										 @pXMLSunAppsPermissionData = @sSunAppsPermissionTrimmedXML, -- xml
										 @pSeqNo = @sSeqNo,                  -- int
										 @pFormNumber = @sFormNumber,            -- varchar(20)
										 @pAccFormSignID = 0,          -- bigint eDoc個RID
										 @pAgentType = @sAgentType,             -- varchar(10)
										 @pTermsVer = @sTermsVer, -- added on 19/07/2019
										 @pActionType = 'I',            -- char(1)
										 @pMainCompNo = @pMainCompNo,             -- int
										 @pTestMode = @pTestMode,               -- int
										 @pNonceToken = '',            -- varchar(64)
										 @pErrCode = @pErrCode OUTPUT, -- int
										 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
		IF @pErrCode > 0
		BEGIN
			RAISERROR(@pErrMsg, 16, 1);
		END;
		

		--------------------------------------------------------------------------------
		-- 09/03/2020
		-- 新增完agent之後, call. send返個開戶sms
		SELECT @sWelcomeSMSXML = 
			(
				SELECT 
					@sNewAgentCodeIn AS wAgentCodeIn
				FOR XML RAW('Record'), ROOT('DataSet'));

		EXEC RollsMary.[spa].[SetQueProcs] 'ROLLEX_WELCOMESMS', @sWelcomeSMSXML, 0, '';

		--------------------------------------------------------------------------------

		-- if (@sAppliedBy = 'HOLDER')  generate one more AgentAccFormTranLog for AUTH OWNER
		----------------------------------------
		IF @sAppliedBy = 'HOLDER' 
		BEGIN
			-- find the agent from magent by upLvlAgentCodeIn
			DECLARE @sAgentOwnerDtl XML, @sAgentOwnerExt XML, @sOwnerUsrSMSTel XML, @sOwnerAuthAccess XML , @OwnerAgentCodeIn VARCHAR(14)
			SET @sAgentOwnerDtl = ''
			SET @sAgentOwnerExt = ''
			SET @sOwnerUsrSMSTel = ''
			SET @sOwnerAuthAccess = NULL

			-- get @OwnerAgentCodeIn for 
			SELECT TOP (1)
				@OwnerAgentCodeIn = wAgentCodeIn
			FROM RollsMary.dbo.mAgent
			WHERE
				wUpLvlAgentCodeIn = @sNewAgentCodeIn
				AND wFormNumber = @sFormNumber
				AND wType = 'AUTH'
				AND wAuthIdentity = 'OWNER'
				AND wCName = @sCName

			-- 1. first xml
			SELECT @sAgentOwnerDtl = (
				SELECT 
				   RowID,
				   wCompNo,
				   wCageCodeIn,
				   wAgentCode,
				   wGroupNo,
				   wAgentNo,
				   wAgentCode_Src,
				   wAgentCode_Old,
				   wShareGrp,
				   wAgentCode_Display,
				   wSubCode,
				   wAgentCodeIn,
				   wCName,
				   wEName,
				   wNickName,
				   wSex,
				   wBirthDate,
				   wAddress,
				   wTel,
				   wTelSMS,
				   wTelSMS_Roll,
				   wIDType,
				   wOthersIDType,
				   wIDNo,
				   wIDExpireDate,
				   wNationality,
				   wProvince,
				   wLang1,
				   wLang2,
				   wEmail,
				   wRemark,
				   wGroupRemark,
				   wWebPassword,
				   wAgentLevel,
				   wUpLvlAgentCodeIn,
				   wIntroducerCodeIn,
				   wIntroducerCodeIn2,
				   wIntroducerRemark,
				   wAllLevelAgentCodeIn,
				   wMemberCardNo,
				   wAuComm,
				   wAuStore,
				   wAuIOU,
				   wAuRoom,
				   wAuTicket,
				   wAuExp,
				   wAuStoreBook,
				   wAuShopping,
				   wAuOther,
				   wAuOtherRemark,
				   wRelateAgentCodeIn,
				   wAccountType,
				   wAccountType1,
				   wCreateDate,
				   wTerminateDate,
				   wLineGrp,
				   wStatus,
				   wCurAgentCodeIn,
				   wCurAgentCode,
				   wType,
				   wUpdBy,
				   wUpdDt,
				   wTelSMS_IOU,
				   wStoreLock,
				   wStoreNegative,
				   wSort1,
				   wSort2,
				   wSort3,
				   wShareJoinDate,
				   wIsShareGrp,
				   wShareLevel,
				   wStoreAmt,
				   wStoreNoInt,
				   wTelSMS_Exp,
				   wSmsSingleRoom,
				   wTelOther,
				   wIntroducerStaff,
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
				   wWeChat,
				   wQQ,
				   wFacebook,
				   wSMS_Remark,
				   wWhatsapp,
				   wLine,
				   wOtherSocialMedia,
				   wPostalCode,
				   wStaffReferral,
				   wSpokenLang,
				   wSpokenOther,
				   wWrittenLang,
				   wContactMethod,
				   wHasNameCard,
				   wCrtby,
				   wApprovedby,
				   wCountry,
				   wDtCrt,
				   wPassptExpiry,
				   wDtApproved,
				   wCanBeElite,
				   wIsInterestedInGoft,
				   wIsBindingMobileSunApps,
				   wIsNameCardProvided,
				   wOverseasVIPExp,
				   wOverseasVIPExpDtl,
				   wRelation,
				   wRelativeName,
				   wRelativeDepartment,
				   wAgentType,
				   wLevelType,
				   wHoldStoreCashChip,
				   wStoreNegativeAmt,
				   wExpTerminate,
				   wExpAutoTransfer,
				   wEliteMember,
				   wViewGrp 
				FROM RollsMary.[dbo].[mAgent]
				WHERE
				   wAgentCodeIn = @OwnerAgentCodeIn
				FOR XML RAW('Record'), ROOT('DataSet')
				)

			-- 2. second xml
			SELECT @sAgentOwnerExt = (
				SELECT 
					wAgentCodeIn,
                    wOutsideCreditRemark,
                    wIntroducerCredit,
                    wStopM,
                    wStopMRecoverCount,
                    wStopSettleTran,
                    wCreditBlackList,
                    wLastSettleDt,
                    wLastOverdueSettleDt,
                    wExpCreditAmt,
                    wStopExp,
                    wExpAutoPay,
                    wMarketLevelType,
                    wAccAppFormData,
                    wAccAppFormSignRID,
                    wSmallAmount,
                    wRollSMSUnderAgent,
                    wDownloadSunCityApp,
                    wSubscribeSunCity,
                    wIntroSunChat,
                    wDoNotDistrubList,
                    wCardValidFrom,
                    wFirstChoiceMessage,
                    wMembershipClubRemark,
                    wInternalUse,
                    wPlaceOfIssue,
                    wBindingSunAppTel,
                    wUpdBy,
                    wUpdDt,
                    wIsSupremacy,
                    wStoreOutPeriodLimit,
                    wStoreOutPeriodLimitAmt,
                    wStoreOutOneTimeLimit,
                    wStoreOutOneTimeLimitAmt,
                    wIsManualAgentType,
                    wIsPatron,
                    wIsMDCount,
                    wMDAdjust,
                    wIsNewsSubscripted,
                    wIsIntroSunChat,
                    wIsOnDontDisturbList,
                    wAgentTypeRemark,
                    wExtGrpProfitRate,
                    wIsExtGrp,
                    wLabelCashSecretPlay,
                    wLabelCreditSecretPlay,
                    wLabelIsFreeMargin,
                    wIsFamous,
                    wSunAppTransferLimit,
                    wIsSpecApprovedCredit,
                    wProvinceCode,
                    wCityCode,
                    wCountyCode,
                    wStreetCode,
                    wIsCompRelate,
                    wAgentCodeIn_CompRelate,
                    wStatusRecoverCount,
                    wFollowByUsrID,
                    wAuRemark,
                    wAuRemarkValue,
                    wIsSpecialCreateAcct,
                    wSpecialCreateDept,
                    wSpecialCreateContent,
                    wIsSpecialCreateQualified,
                    wOtherLineGrpStoreNegative,
                    wOtherLineGrpStoreNegativeAmt
				FROM RollsMary.dbo.mAgentExt 
				WHERE wAgentCodeIn = @OwnerAgentCodeIn  
				FOR XML RAW('Record'), ROOT('DataSet'))  

			-- 3. third UsrSMSTel  use @sUsrSMSTel
			SET @sOwnerUsrSMSTel = @sUsrSMSTel

		    -- @sOwnerAuthAccess 唔要, 佢係用Agent copy出黎, 無的 , leave it as ''
			-- PRINT @OwnerAgentCodeIn
			EXEC roli.SetAgentAccFormTranLog @pRowID = 0,                  -- bigint
									 @pAgentCodeIn = @OwnerAgentCodeIn, --varchar(14)
	                                 @pXMLAgentData = @sAgentOwnerDtl,        -- xml
	                                 @pXMLAgentExtData = @sAgentOwnerExt,     -- xml
	                                 @pXMLUsrSMSTelData = @sOwnerUsrSMSTel,    -- xml
	                                 @pXMLAuthAccessData = @sOwnerAuthAccess,   -- xml
									 @pXMLSunAppsPermissionData = NULL,
	                                 @pSeqNo = @sSeqNo,                  -- int
	                                 @pFormNumber = @sFormNumber,            -- varchar(20)
	                                 @pAccFormSignID = 0,          -- bigint eDoc個RID
	                                 @pAgentType = 'AUTH',             -- varchar(10)
									 @pTermsVer = @sTermsVer, -- added on 19/07/2019
	                                 @pActionType = 'I',            -- char(1)
	                                 @pMainCompNo = @pMainCompNo,             -- int
	                                 @pTestMode = @pTestMode,               -- int
	                                 @pNonceToken = '',            -- varchar(64)
	                                 @pErrCode = @pErrCode OUTPUT, -- int
	                                 @pErrMsg = @pErrMsg OUTPUT    -- nvarchar(200)
	
			IF @pErrCode > 0
			BEGIN
				RAISERROR(@pErrMsg, 16, 1);
			END;
			

		END -- end of additional log checking


		-------------------------------------------
	

		--Return
		SELECT @sNewAgentCodeIn AS AgentCodeIn
		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE 
                COMMIT;
        END
		
    END TRY
    BEGIN CATCH
		DECLARE @sErrorNum INT ,
                @sCatchErrorMessage NVARCHAR(4000) ,
                @xstate INT ,
                @sProcedureName VARCHAR(100) ,
                @sRtnCodeLog INT ,
                @sErrMessageLog NVARCHAR(4000),
				@sErrorMessage		NVARCHAR(4000);
        
		SET @sErrorNum = ERROR_NUMBER();
        SET @sCatchErrorMessage = ERROR_MESSAGE();
        SET @xstate = XACT_STATE();
        SET @sProcedureName = OBJECT_NAME(@@PROCID);
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @sErrorMessage = CONCAT(@pErrMsg, @sCatchErrorMessage);
        IF (@pErrMsg = '')
		SET @pErrMsg = CONCAT(@pErrMsg, @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 BEGIN
			IF @xstate <> 0
            ROLLBACK;
			        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, 'DB', 'ERROR', @sProcedureName, @sErrorMessage, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT;
		END
		ELSE
			THROW
    END CATCH

	IF OBJECT_ID('tempdb..#sAgentDtls') IS NOT NULL
        DROP TABLE #sAgentDtls;

	IF OBJECT_ID('tempdb..#sAgentInsert') IS NOT NULL
        DROP TABLE #sAgentInsert;

	IF OBJECT_ID('tempdb..#sAgentAccFormTran') IS NOT NULL
        DROP TABLE #sAgentAccFormTran;
		
	IF OBJECT_ID('tempdb..#sAgentFormTran') IS NOT NULL
        DROP TABLE #sAgentFormTran;
	   
	IF OBJECT_ID('tempdb..#sSMSTel') IS NOT NULL
        DROP TABLE #sSMSTel;

	IF OBJECT_ID('tempdb..#sUsrSMSGroupSet') IS NOT NULL
        DROP TABLE #sUsrSMSGroupSet;

	IF OBJECT_ID('tempdb..#sAuthAccess') IS NOT NULL
        DROP TABLE #sAuthAccess;

	IF OBJECT_ID('tempdb..#sSunAppsPermission') IS NOT NULL
        DROP TABLE #sSunAppsPermission;

	IF OBJECT_ID('tempdb..#sAgentTelSMS') IS NOT NULL
        DROP TABLE #sAgentTelSMS;

	IF OBJECT_ID('tempdb..#sAgentTelSMSCol') IS NOT NULL
        DROP TABLE #sAgentTelSMSCol;

END
GO
