SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[SetAgentAccFormTranAction]
	@pXMLAgent		XML,
	@pXMLUsrSMSTel	XML,
	@pXMLUsrSMSGroupSet  XML,
	@pXMLAgentAuthAccess XML,
	@pXMLSunAppsPermission XML,
	@pTermsVer			INT, -- added on 19/07/2019
	@pUsrSMSLog			NVARCHAR(2000) = '',
	@pActionType	CHAR(1),							  
    @pMainCompNo	INT,
	@pTestMode INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
    @pNonceToken	VARCHAR(64), 
    @pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT

AS
BEGIN
	 --SET NOCOUNT ON added to prevent extra result sets from
	 --interfering with SELECT statements.
	 ----------------------------------------------
	 --rolipad 入AGENT 
	 --1.  [roli].[SetAgentAccFormTranAction]
	 --2.  [roli].[GetAgentAccFormTranByFormNumber]
	 --3.  [roli].[SetAgentInsertction]
	 --* groupNo agentCode_Old V線個陣就會入, 唔係就入empty string

	 -- 2020-06-02 OP#38851 R, 外OW, OJ 歸回太陽城, 不屬外團,可開戶時自動綁定太陽城APP
	SET NOCOUNT ON;
	
	DECLARE
        @sFormNumberTableName		VARCHAR(50) = 'mAgentFormNo', -- For RowID
    	@sBeginTranCount			INT = 0,
        @sRecCount					INT = 0,
        @sRuningIndex				INT = 1,
        @sRowID						BIGINT = 0,
		@sNow						DATETIME2(7) = dbo.fnUTC8Now(),
		@sXML						XML,
		@sFormNumber				VARCHAR(20) = '',
		@sFormNumberRID				BIGINT,
		@sUpLvlAgentCodeIn			VARCHAR(14),
		@sLineGrp					NVARCHAR(10) = '',
		@sCrtBy						BIGINT,
		@sUpdBy						BIGINT

	
	CREATE TABLE #sALLXMLDetail
	(
		AgentCodeIn  VARCHAR(14),
		AgentType VARCHAR(50),
		AgentCode_Old NVARCHAR(20),
		CompNo INT,
		SeqNo INT,
		RowNum INT,
		AGENTXML  NVARCHAR(MAX),
		SMSXML	 NVARCHAR(MAX), 
		SMSGroupSet NVARCHAR(MAX),
		AuthAccess	NVARCHAR(MAX), 
		SunAppsPermission NVARCHAR(MAX)
	)

	--@pXMLAgent既col
	CREATE TABLE #sAgentParam 
	(	
		wRowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wSubCode NVARCHAR(5),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(40),
		wSex CHAR(1),
		wBirthDate DATETIME2(7),
		wAddress NVARCHAR(200),
		wIDType VARCHAR(50),
		wOthersIDType NVARCHAR(50),
		wIDNo VARCHAR(50),
		wIDExpireDate  DATETIME2(7),
		wNationality VARCHAR(3),
		wProvince varchar(50),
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
		wCity NVARCHAR(20), -- 常居城市
		wGroupNo NVARCHAR(15), 
		wAgentNo NVARCHAR(20),
		wAgentCode_Old NVARCHAR(20),
		wShareGrp NVARCHAR(10), 
		wAgentCode_Display NVARCHAR(30),
		wAcctType VARCHAR(30),
		wTitle NVARCHAR(30),   
		wPinyin NVARCHAR(30),
		wWeChat NVARCHAR(30),   
		wCrtby BIGINT,
		wPassptExpiry  DATETIME2(7),	
		wIVRPwd VARCHAR(64),   
		wNoIVR VARCHAR(1),
		wAuthIdentity VARCHAR(10), 
		wStatus CHAR(1),
		wWrittenLang VARCHAR(50),
		wContactMethod VARCHAR(50),
		wCounty nvarchar(50), -- 常居地
		wProvinceCode varchar(14), --省
		wCityCode varchar(14), --市
		wCountyCode varchar(14), --县
		wStreetCode varchar(14), --街
		wPlaceOfIssue varchar(14),--簽發地點
		wAppliedBy NVARCHAR(30),
		wAuthBy		BIGINT, -- added on 12/03/2020
		wApprovedby BIGINT, -- added on 12/03/2020
		wFollowByUsrID VARCHAR(15), -- added on 12/03/2020
		wStaffReferral NVARCHAR(30), -- added on 16/03/2020
		wProfessionCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
		wProfessionRemark NVARCHAR(1000), -- added on 05/10/2020 (OP 40782)
		wProfessionPosition NVARCHAR(100), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark NVARCHAR(1000) -- added on 05/10/2020 (OP 40782)

	);


	-- for AGENTXML to call roli.SetAgentAccFormTran
	CREATE Table #sAgent 
	(	
		wRowNum         BIGINT IDENTITY(1, 1) PRIMARY KEY,
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wCompNo INT,
		wCageCodeIn VARCHAR(14),
		wAgentCode NVARCHAR(20),
		wSubCode NVARCHAR(5),
		wCName NVARCHAR(50),
		wNickName NVARCHAR(40),
		wSex CHAR(1),
		wBirthDate DATETIME2(7),
		wAddress NVARCHAR(200),
		wIDType VARCHAR(50),
		wOthersIDType NVARCHAR(50),
		wIDNo VARCHAR(50),
		wIDExpireDate DATETIME2(7),
		wNationality VARCHAR(3),
		wProvince varchar(50),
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
		wPassptExpiry DATETIME2(7),	
		wIVRPwd VARCHAR(64),   
		wNoIVR VARCHAR(1),
		wAuthIdentity VARCHAR(10),
		wAppliedBy NVARCHAR(30),
		wFormNumber VARCHAR(20),
		wStatus CHAR(1),
		wWrittenLang VARCHAR(50),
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
		wProfessionCode VARCHAR(30),  -- added on 05/10/2020 (OP 40782)
		wProfessionRemark NVARCHAR(1000), -- added on 05/10/2020 (OP 40782)
		wProfessionPosition NVARCHAR(100), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode VARCHAR(30), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark NVARCHAR(1000) -- added on 05/10/2020 (OP 40782)
	);

	DECLARE @vDataSet_SetAgentAuthAccess TABLE
	(
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wAuTypeCode VARCHAR(1000),
		wValue CHAR(1),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7)
	);

	DECLARE @vDataSet_SetUsrSMSTel TABLE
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

	DECLARE @vDataSet_SetUsrSMSGroupSet TABLE
	(
		RowID BIGINT,
		wSMSGrp VARCHAR(1000),
		wAgentCodeIn VARCHAR(14),
		wCustomerRid BIGINT,
		wOutputType VARCHAR(1000),
		wStatus CHAR(1)
	);

	CREATE TABLE #sUpperAgentInfo (
		RowID BIGINT,
		wShareGrp NVARCHAR(10),
		wGroupNo NVARCHAR(15),
		wAgentLevel INT,
		wLineGrp NVARCHAR(10)
	)

	DECLARE @vDataSet_SunAppsPermission TABLE
	(
		AgentCodeIn VARCHAR(14),
		PermissionNames VARCHAR(1000)
		
	);

	SET @sBeginTranCount = @@trancount;
    SELECT @pErrCode = 0, @pErrMsg = '';

	INSERT INTO #sAgentParam
	(
	    RowID,
	    wAgentCodeIn,
	    wCompNo,
	    wCageCodeIn,
	    wAgentCode,
	    wSubCode,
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
	    wGroupNo,
	    wAgentNo,
	    wAgentCode_Old,
	    wShareGrp,
	    wAgentCode_Display,
	    wAcctType,
	    wTitle,
	    wPinyin,
	    wWeChat,
	    wCrtby,

	    wPassptExpiry,
	    wIVRPwd,
	    wNoIVR,
	    wAuthIdentity,
	    wStatus,
	    wWrittenLang,
	    wContactMethod,
	    wCounty,
	    wProvinceCode,
	    wCityCode,
	    wCountyCode,
	    wStreetCode,
	    wPlaceOfIssue,
		wAppliedBy,
		wAuthBy, -- added on 12/03/2020
		wApprovedby, -- added on 12/03/2020
		wFollowByUsrID, -- added on 12/03/2020
		wStaffReferral, -- added on 16/03/2020
		wProfessionCode, -- added on 05/10/2020 (OP 40782)
		wProfessionRemark, -- added on 05/10/2020 (OP 40782)
		wProfessionPosition, -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
	)
	SELECT 
		RowID = T.tmp.value('@RowID', 'BIGINT'),	
		wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),   
		wCompNo = T.tmp.value('@wCompNo', 'INT'),
		wCageCodeIn = T.tmp.value('@wCageCodeIn', 'VARCHAR(14)'),
		wAgentCode = T.tmp.value('@wAgentCode', 'NVARCHAR(20)'),
		wSubCode = T.tmp.value('@wSubCode', 'NVARCHAR(5)'),
		wCName = T.tmp.value('@wCName', 'NVARCHAR(50)'),
		wNickName = T.tmp.value('@wNickName', 'NVARCHAR(40)'),    
		wSex = T.tmp.value('@wSex', 'CHAR(1)'),    
		wBirthDate = T.tmp.value('@wBirthDate', 'DATETIME2(7)'),
		wAddress = T.tmp.value('@wAddress', 'NVARCHAR(200)'),
		wIDType = T.tmp.value('@wIDType', 'VARCHAR(50)'),
		wOthersIDType = T.tmp.value('@wOthersIDType', 'NVARCHAR(50)'),
		wIDNo = T.tmp.value('@wIDNo', 'VARCHAR(50)'),
		wIDExpireDate = T.tmp.value('@wIDExpireDate', 'DATETIME2(7)'),
		wNationality = T.tmp.value('@wNationality', 'VARCHAR(3)'),
		wProvince = T.tmp.value('@wProvince', 'VARCHAR(50)'),
		wLang1 = T.tmp.value('@wLang1', 'VARCHAR(50)'),
		wLang2 = T.tmp.value('@wLang2', 'VARCHAR(50)'),
		wEmail = T.tmp.value('@wEmail', 'NVARCHAR(50)'),     
		wWebPassword = T.tmp.value('@wWebPassword', 'VARCHAR(64)'),
		0 AS wAgentLevel, -- edited on 17/07/2019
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
		wGroupNo = T.tmp.value('@wGroupNo', 'NVARCHAR(15)'),
		wAgentNo = T.tmp.value('@wAgentNo', 'NVARCHAR(20)'),       
		wAgentCode_Old = T.tmp.value('@wAgentCode_Old', 'NVARCHAR(20)'),
		N'' AS wShareGrp, -- edited on 17/07/2019
		wAgentCode_Display = T.tmp.value('@wAgentCode_Display', 'NVARCHAR(30)'),
		wAcctType = T.tmp.value('@wAcctType', 'VARCHAR(30)'),    
		wTitle = T.tmp.value('@wTitle', 'NVARCHAR(30)'),    
		wPinyin = T.tmp.value('@wPinyin', 'NVARCHAR(30)'),      
		wWeChat = T.tmp.value('@wWeChat', 'NVARCHAR(30)'),      
		wCrtby = T.tmp.value('@wCrtby', 'BIGINT'),
		wPassptExpiry = T.tmp.value('@wPassptExpiry', 'DATETIME2(7)'), 
		wIVRPwd = T.tmp.value('@wIVRPwd', 'VARCHAR(64)'),       
		wNoIVR = T.tmp.value('@wNoIVR', 'VARCHAR(1)'),
		wAuthIdentity = T.tmp.value('@wAuthIdentity', 'VARCHAR(10)'),
		wStatus = T.tmp.value('@wStatus', 'CHAR(1)'),
		wWrittenLang = T.tmp.value('@wWrittenLang','VARCHAR(50)'),
		wContactMethod = T.tmp.value('@wContactMethod', 'VARCHAR(50)'),
		wCounty = T.tmp.value('@wCounty', 'NVARCHAR(50)'),
		wProvinceCode = T.tmp.value('@wProvinceCode', 'VARCHAR(14)'),
		wCityCode = T.tmp.value('@wCityCode', 'VARCHAR(14)'),
		wCountyCode = T.tmp.value('@wCountyCode', 'VARCHAR(14)'),
		wStreetCode = T.tmp.value('@wStreetCode', 'VARCHAR(14)'),
		wPlaceOfIssue = T.tmp.value('@wPlaceOfIssue', 'VARCHAR(14)'),
		wAppliedBy = T.tmp.value('@wAppliedBy', 'VARCHAR(30)'),
		wAuthBy = T.tmp.value('@wAuthBy', 'BIGINT'),
		wApprovedby = T.tmp.value('@wApprovedby', 'BIGINT'),
		wFollowByUsrID = T.tmp.value('@wFollowByUsrID', 'VARCHAR(15)'),
		wStaffReferral = T.tmp.value('@wStaffReferral', 'NVARCHAR(30)'),
		wProfessionCode = T.tmp.value('@wProfessionCode', 'VARCHAR(30)'), -- added on 05/10/2020 (OP 40782)
		wProfessionRemark = T.tmp.value('@wProfessionRemark', 'NVARCHAR(1000)'), -- added on 05/10/2020 (OP 40782)
		wProfessionPosition = T.tmp.value('@wProfessionPosition', 'NVARCHAR(100)'), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundCode = T.tmp.value('@wSourceOfFundCode', 'VARCHAR(30)'), -- added on 05/10/2020 (OP 40782)
		wSourceOfFundRemark = T.tmp.value('@wSourceOfFundRemark', 'NVARCHAR(1000)') -- added on 05/10/2020 (OP 40782)
	FROM @pXMLAgent.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL
	ORDER BY wType ; --Agent wRowNum會係第一

	--做返dateTime handle
	UPDATE #sAgentParam
	SET wPassptExpiry = NULL WHERE wPassptExpiry = '0001-01-01T00:00:00Z'
	UPDATE #sAgentParam
	SET wBirthDate = NULL WHERE wBirthDate = '0001-01-01T00:00:00Z'
	UPDATE #sAgentParam
	SET wIDExpireDate = NULL WHERE wIDExpireDate = '0001-01-01T00:00:00Z'
	UPDATE #sAgentParam
	SET wCreateDate = NULL WHERE wCreateDate = '0001-01-01T00:00:00Z'
	UPDATE #sAgentParam
	SET wUpdDt = NULL WHERE wUpdDt = '0001-01-01T00:00:00Z'

	SELECT @sUpdBy = wUpdBy, @sCrtBy = wCrtby FROM #sAgentParam WHERE wType = 'AGENT'

	INSERT INTO @vDataSet_SetUsrSMSTel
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
	SELECT 
		RowID = T.tmp.value('@RowID', 'BIGINT'),
		wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
		wType = T.tmp.value('@wType', 'VARCHAR(14)'),
		wDialCode = T.tmp.value('@wDialCode', 'VARCHAR(5)'),
		wTel = T.tmp.value('@wTel', 'VARCHAR(20)'),
		wSMSGrp = T.tmp.value('@wSMSGrp', 'VARCHAR(1000)'),
		wSeq = T.tmp.value('@wSeq', 'INT'),
		wCountryCode = T.tmp.value('@wCountryCode', 'CHAR(3)'),
		wSunBinding = T.tmp.value('@wSunBinding', 'CHAR(1)'),
		RecordState = T.tmp.value('@RecordState', 'VARCHAR(1)')
	FROM @pXMLUsrSMSTel.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


	INSERT INTO @vDataSet_SetUsrSMSGroupSet
	(
		RowID,
		wSMSGrp,
		wAgentCodeIn,
		wOutputType,
		wStatus
	)
	SELECT 
		RowID = T.tmp.value('@RowID', 'BIGINT'),		 
		wSMSGrp = T.tmp.value('@wSMSGrp', 'VARCHAR(1000)'),
		wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
		wOutputType = T.tmp.value('@wOutputType', 'VARCHAR(1000)'),
		wStatus = T.tmp.value('@wStatus', 'CHAR(1)')
	FROM @pXMLUsrSMSGroupSet.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;

	INSERT INTO @vDataSet_SetAgentAuthAccess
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
		wValue = T.tmp.value('@wValue', 'CHAR(1)'),
		wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
		wUpdDt = T.tmp.value('@wUpdDt', 'DATETIME2(7)')
	FROM @pXMLAgentAuthAccess.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@RowID', 'BIGINT') IS NOT NULL;


	INSERT INTO  @vDataSet_SunAppsPermission
	(
	    AgentCodeIn,
	    PermissionNames
	)
	SELECT 	 		  
		AgentCodeIn = T.tmp.value('@AgentCodeIn', 'VARCHAR(14)'),
		PermissionNames = T.tmp.value('@PermissionNames', 'VARCHAR(1000)')
	FROM @pXMLSunAppsPermission.nodes('/DataSet/Record') T(tmp)
	WHERE T.tmp.value('@AgentCodeIn', 'VARCHAR(14)') IS NOT NULL;
	

	SELECT @sUpLvlAgentCodeIn = wUpLvlAgentCodeIn FROM #sAgentParam WHERE wType = 'AGENT'

	INSERT INTO #sUpperAgentInfo
	(
	    RowID,
	    wShareGrp,
	    wGroupNo,
	    wAgentLevel,
	    wLineGrp
	)
	EXEC roli.GetMAgentListByCodeIn @pAgentCodeIn = @sUpLvlAgentCodeIn -- varchar(14)
	

	BEGIN TRY
	    -- Try to make the transaction scope as small as possible to reduce locking

        IF @sBeginTranCount = 0 BEGIN
        	BEGIN TRAN
        END

		

		DECLARE @swAcctNum VARCHAR(20) --戶口號碼
		SELECT @swAcctNum = wAgentNo FROM #sAgentParam WHERE wType = 'AGENT'


		--UPDATE AGENT
		UPDATE sap
		SET  sap.wLineGrp = suai.wLineGrp, sap.wShareGrp = suai.wShareGrp, sap.wAgentLevel = suai.wAgentLevel + 1 FROM #sAgentParam sap
		INNER JOIN #sUpperAgentInfo suai ON sap.wUpLvlAgentCodeIn = suai.RowID
		WHERE sap.wType = 'AGENT'
		--UPDATE AUTH
		UPDATE sap
		SET sap.wLineGrp = suai.wLineGrp, sap.wShareGrp = suai.wShareGrp, sap.wAgentLevel = suai.wAgentLevel + 1 FROM #sAgentParam sap
		INNER JOIN #sUpperAgentInfo suai ON sap.wUpLvlAgentCodeIn = suai.RowID
		WHERE sap.wType = 'AUTH'

		IF (	
			  SELECT COUNT(1) FROM #sUpperAgentInfo 
		   ) = 0
		BEGIN
			SET @pErrCode = 1;
			SET @pErrMsg = N'上線代理不存在'; -- 'UPLVLAGENTCODEIN_NOT_EXIST'
			RAISERROR(@pErrMsg, 11, 1);
		END;

		IF (	
			  SELECT COUNT(1) FROM RollsMary.dbo.mAgentCategory mac
			  INNER JOIN #sAgentParam sap ON sap.wShareGrp + @swAcctNum = mac.wValue
			  WHERE mac.wType = 'RESERVED_ACC_NO' AND sap.wType = 'AGENT' 	  
		   ) > 0
		BEGIN
			SET @pErrCode = 2;
			SET @pErrMsg = N'新開戶保留的戶口不能被選取';  -- 'INVALID_AGENT_NO' -- updatd on 31/07/2020 
			RAISERROR(@pErrMsg, 11, 1);
		END;
	
		DECLARE @sChkAgentNo VARCHAR(50)
		SELECT @sChkAgentNo = CASE WHEN wGroupNo IS NULL OR wGroupNo = '' THEN wShareGrp ELSE wShareGrp END + @swAcctNum FROM #sAgentParam WHERE wType = 'AGENT'
		IF (SELECT COUNT(1) FROM RollsMary.dbo.mAgent WHERE wType IN ('AGENT', 'STORE', 'STOREC')  
			AND wStatus IN ('A', 'I')
			AND (wAgentCode = @sChkAgentNo OR wAgentCode_Old = @sChkAgentNo OR wAgentCode_Src = @sChkAgentNo)
			) > 0
		BEGIN
			SET @pErrCode = 3;
			SET @pErrMsg = N'戶口號碼錯誤';  --'INVALID_AGENT_NO'
			RAISERROR(@pErrMsg, 11, 1);
		END;

	
		DECLARE @sAgentCode_Old nvarchar(20) = '', 
				@sGroupNo nvarchar(15) = '', 
				@sIsNewFormatLineGrp_V CHAR(1) = 'N'

		SELECT @sIsNewFormatLineGrp_V = wValue 
		FROM RollsMary.dbo.mSysTable 
		WHERE wItemCode = 'CHK_AGENTCODE_V'

		SELECT TOP 1 @sLineGrp = sap.wLineGrp, @sGroupNo = sap.wGroupNo FROM #sAgentParam sap

		IF (@sIsNewFormatLineGrp_V = 'Y' AND @sLineGrp = 'V') BEGIN
			SELECT @sAgentCode_Old = wAgentCode_Old, @sGroupNo = wGroupNo FROM #sAgentParam
		END
	
		--check AcctNum岩唔岩 (2352)	
		IF @sLineGrp = 'V' BEGIN
			IF (SELECT COUNT(1)WHERE UPPER(SUBSTRING(@swAcctNum, 1, 1)) LIKE '[A-Z]') = 0 BEGIN
				SET @pErrCode = 4;
				SET @pErrMsg = N'戶口號碼錯誤'; -- 'INVALID_AGENT_NO'
				RAISERROR(@pErrMsg, 11, 1);
			END
		END

		DECLARE @sSkipCheckBindingSunAppTel CHAR(1) = 'N'
		SELECT @sSkipCheckBindingSunAppTel = wValue 
		FROM RollsMary.dbo.mSysTable WHERE wItemCode = 'SkipCheckBindingSunAppTel'

		-- 2020-06-02 OP#38851 R, 外OW, OJ 歸回太陽城, 不屬外團,可開戶時自動綁定太陽城APP
		IF @sSkipCheckBindingSunAppTel = 'N' BEGIN
			IF ((SELECT COUNT(1) FROM #sAgentParam WHERE wType = 'AGENT' AND wLineGrp IN ('Q', 'V', 'EA')) > 0
				AND (SELECT COUNT(1) FROM @vDataSet_SetUsrSMSTel WHERE ISNULL(wSunBinding, 'N') != 'N') > 0) BEGIN -- updated on 05/12/2019
				SET @pErrCode = 5;
				SET @pErrMsg = N'開戶線組不可綁APPS'; -- 'LINEGRP_CANNOT_BINDING_TEL'
				RAISERROR(@pErrMsg, 11, 1);
			END
		END


		--LessThan21 開戶客人未滿21歲.
		IF (SELECT 1 FROM #sAgentParam WHERE CONVERT(VARCHAR(10), wBirthDate, 111) >CONVERT(DATE, DATEADD(YEAR, -21, GETDATE()), 1111)) = 1 BEGIN
			SET @pErrCode = 6;
			SET @pErrMsg = N'開戶客人未滿21歲'; -- 'AGENT_LESS_THAN_21'
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(1) FROM #sAgentParam AS sap WHERE sap.wProfessionCode = '' AND sap.wAgentCodeIn = '.') > 0 BEGIN
			SET @pErrCode = 7;
			SET @pErrMsg = N'第一部分->職業一欄為必選'; 
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(1) FROM #sAgentParam AS sap WHERE sap.wSourceOfFundCode = '' AND sap.wAgentCodeIn = '.') > 0 BEGIN
			SET @pErrCode = 8;
			SET @pErrMsg = N'第一部分->資金來源一欄為必選'; 
			RAISERROR(@pErrMsg, 11, 1);
		END

		-- 職業和資金來源選項 checking
		IF (SELECT COUNT(1) FROM #sAgentParam AS sap WHERE sap.wProfessionCode = 'OTHERS' AND sap.wProfessionRemark = '') > 0 BEGIN
			SET @pErrCode = 9;
			SET @pErrMsg = N'職業選其他時, 備註必選填寫'; 
			RAISERROR(@pErrMsg, 11, 1);
		END

		IF (SELECT COUNT(1) FROM #sAgentParam AS sap WHERE sap.wSourceOfFundCode = 'OTHERS' AND sap.wSourceOfFundRemark = '') > 0 BEGIN
			SET @pErrCode = 10;
			SET @pErrMsg = N'資金來源選其他時, 備註必選填寫'; 
			RAISERROR(@pErrMsg, 11, 1);
		END	

		--GEN FORMNUMBER
		-- EXEC spa.GetRowId @pMainCompNo, @sFormNumberTableName, @sFormNumber OUTPUT

	
		EXEC RollsMary.dbo.spaGetRowID @pCompNo = @pMainCompNo,      -- int
									   @pTableName = @sFormNumberTableName,  -- varchar(50)
									   @pNoOfRecord = 0,  -- int
									   @rtn = @sFormNumberRID OUTPUT -- bigint
	

		-- add 'MM' prefix to form number    added on 17/12/2019
		SET @sFormNumber = 'MM' + CAST(@sFormNumberRID AS VARCHAR(15)) 

		INSERT INTO #sAgent
		(
			RowID,
			wAgentCodeIn,
			wCompNo,
			wCageCodeIn,
			wAgentCode,
			wSubCode,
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
			wAuthBy, -- added on 12/03/2020
			wGroupNo,
			wAgentNo,
			wAgentCode_Old,
			wShareGrp,
			wAgentCode_Display,
			wAcctType,
			wTitle,
			wPinyin,
			wApprovedby, -- added on 12/03/2020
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
			wWrittenLang,
			wContactMethod,
			wIsShareGrp,
			wCounty,
			wProvinceCode,
			wCityCode,
			wCountyCode,
			wStreetCode,
			wPlaceOfIssue,
			wFollowByUsrID, --  added on 12/03/2020
			wStaffReferral, -- added on 16/03/2020
			wProfessionCode, -- added on 05/10/2020 (OP 40782)
			wProfessionRemark, -- added on 05/10/2020 (OP 40782)
			wProfessionPosition, -- added on 05/10/2020 (OP 40782)
			wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
			wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
		)
		SELECT 
			RowID,
			wAgentCodeIn,
			wCompNo,
			wCageCodeIn,
			wAgentCode,
			wSubCode,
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
			wAuthBy, -- added on 12/03/2020
			@sGroupNo,
			CASE WHEN ISNULL(@sGroupNo, '') = '' THEN wShareGrp ELSE '' END + wAgentNo,
			@sAgentCode_Old,
			wShareGrp,
			wAgentCode_Display,
			wAcctType,
			wTitle,
			wPinyin,
			wApprovedby, -- added on 12/03/2020
			wWeChat,
			wCrtby,
			'',
			wPassptExpiry,
			wIVRPwd,
			wNoIVR,
			wAuthIdentity,
			wAppliedBy,
			@sFormNumber,
			wStatus,
			wWrittenLang,
			wContactMethod,
			'',
			wCounty,
			wProvinceCode,
			wCityCode,
			wCountyCode,
			wStreetCode,
			wPlaceOfIssue,
			wFollowByUsrID, --  added on 12/03/2020
			wStaffReferral, -- added on 16/03/2020
			wProfessionCode, -- added on 05/10/2020 (OP 40782)
			wProfessionRemark, -- added on 05/10/2020 (OP 40782)
			wProfessionPosition, -- added on 05/10/2020 (OP 40782)
			wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
			wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
		FROM #sAgentParam	


	
	
		INSERT INTO #sALLXMLDetail
		(
			AgentCodeIn,
			AgentType,
			AgentCode_Old,
			CompNo,
			SeqNo,
			RowNum,
			AGENTXML,
			SMSXML,
			SMSGroupSet,
			AuthAccess,
			SunAppsPermission
		)		
		SELECT 
			sa1.wAgentCodeIn, 
			sa1.wType, 
			sa1.wAgentCode_Old, 
			sa1.wCompNo, 
			CASE WHEN sa1.wType = 'AGENT' THEN 1 ELSE sa1.wRowNum END, 
			sa1.wRowNum,
			(SELECT 
					RowID,
					wAgentCodeIn,
					wCompNo,
					wCageCodeIn,
					wAgentCode,
					wSubCode,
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
					wAuthBy, --  added on 12/03/2020
					wGroupNo,
					wAgentNo,
					wAgentCode_Old,
					wShareGrp,
					wAgentCode_Display,
					wAcctType,
					wTitle,
					wPinyin,
					wApprovedby, --  added on 12/03/2020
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
					wWrittenLang,
					wContactMethod,
					wIsShareGrp,
					wCounty,
					wProvinceCode,
					wCityCode,
					wCountyCode,
					wStreetCode,
					wPlaceOfIssue,
					wFollowByUsrID, --  added on 12/03/2020
					wStaffReferral, -- added on 16/03/2020
					wProfessionCode, -- added on 05/10/2020 (OP 40782)
					wProfessionRemark, -- added on 05/10/2020 (OP 40782)
					wProfessionPosition, -- added on 05/10/2020 (OP 40782)
					wSourceOfFundCode, -- added on 05/10/2020 (OP 40782)
					wSourceOfFundRemark -- added on 05/10/2020 (OP 40782)
					FROM #sAgent sa WHERE sa1.wAgentCodeIn = sa.wAgentCodeIn
					FOR XML RAW('Record'), ROOT('DataSet')),
			(SELECT vdssusms.RowID,
					vdssusms.wAgentCodeIn,
					vdssusms.wType,
					vdssusms.wDialCode,
					vdssusms.wTel,
					vdssusms.wSMSGrp,
					vdssusms.wSeq,
					vdssusms.wCountryCode,
					ISNULL(vdssusms.wSunBinding, 'N') AS wSunBinding,
					vdssusms.RecordState
					 FROM @vDataSet_SetUsrSMSTel vdssusms		 
			WHERE sa1.wAgentCodeIn = vdssusms.wAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet')),
			(SELECT vdsgs.RowID,
					vdsgs.wSMSGrp,
					vdsgs.wAgentCodeIn,
					vdsgs.wCustomerRid,
					vdsgs.wOutputType,
					vdsgs.wStatus,
					@sUpdBy AS wUpdBy,
					@sNow AS wUpdDt,
					'I' AS RecordState FROM @vDataSet_SetUsrSMSGroupSet vdsgs	 
			WHERE sa1.wAgentCodeIn = vdsgs.wAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet')),
			(SELECT vdsaa.RowID,
					vdsaa.wAgentCodeIn,
					vdsaa.wAuTypeCode,
					vdsaa.wValue,
					vdsaa.wUpdBy,
					vdsaa.wUpdDt FROM @vDataSet_SetAgentAuthAccess vdsaa	 
			WHERE sa1.wAgentCodeIn = vdsaa.wAgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet')),
			(SELECT 
					vdsap.AgentCodeIn,
					vdsap.PermissionNames
					FROM @vDataSet_SunAppsPermission vdsap	 
			WHERE sa1.wAgentCodeIn = vdsap.AgentCodeIn
			FOR XML RAW('Record'), ROOT('DataSet'))
		FROM #sAgent sa1 

	

		SET @sXML = '';
		SELECT @sXML = (
			SELECT	
				0 AS RowID,
				CompNo AS CompNo,
				SeqNo AS SeqNo , 
				@sNow AS CrtTimestamp, 
				@sCrtBy AS CrtBy,
				@sUpdBy AS UpdBy,
				@sNow AS UpdDT,
				@sFormNumber AS FormNumber,
				AgentType AS AgentType,
				AgentCode_Old AS AgentCodeOld,
				AgentCodeIn AS AgentCodeIn,
				'P' AS RecStatus,
				AGENTXML AS AgentXML,
				ISNULL(SMSXML, '') AS UsrSMSTelXML,
				ISNULL(SMSGroupSet, '') AS UsrSMSGroupSetXML,
				ISNULL(AuthAccess, '') AS AuthAccessXML,
				ISNULL(SunAppsPermission,'') AS SunAppsPermissionXML,
				@pTermsVer AS TermsVer, -- added on 19/07/2019
				@pUsrSMSLog AS UsrSMSLog
			FROM #sALLXMLDetail
			FOR XML RAW('Record'), ROOT('DataSet'))

							
		EXEC roli.SetAgentAccFormTran @pXML = @sXML,                 -- xml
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
	

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
            IF @pTestMode = 1
                ROLLBACK;
            ELSE
                COMMIT;
        END

		--return FormNumber
        SELECT @sFormNumber AS FormNumber
		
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

	IF OBJECT_ID('tempdb..#sAgent') IS NOT NULL
        DROP TABLE #sAgent;

	IF OBJECT_ID('tempdb..#sAgentParam') IS NOT NULL
        DROP TABLE #sAgentParam;

	IF OBJECT_ID('tempdb..#sUpperAgentInfo') IS NOT NULL
        DROP TABLE #sUpperAgentInfo;	

	IF OBJECT_ID('tempdb..#sALLXMLDetail') IS NOT NULL
        DROP TABLE #sALLXMLDetail;			
	
END
















GO
