SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [roli].[GetAgentAccFormTranLog]
/*
	Description:
	************
	This SP is used to get the data needed for PDF Preview in Rolipad V2

	Remarks: 
	********
	
	
	Example Execution:
	******************
	exec [roli].[GetAgentAccFormTranLog] '80000000010328'
	*/
	@pAgentCodeIn VARCHAR(14) = ''
AS
BEGIN
    SET NOCOUNT ON;

	-- DECLARE input param 
	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn;

	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		SeqNo				INT, 
		AgentType			VARCHAR(10),
		AgentCodeIn			VARCHAR(14),
		FormNumber			VARCHAR(20),
		

		AuthorizedType		VARCHAR(10), -- 獲授權類型及資料 (JUST AUTH)
		-- Agent Fields 
		AcctType			VARCHAR(30), -- 申請類型
		Title				NVARCHAR(30), -- 稱呼 (AUTH)
		CName				NVARCHAR(50), -- 姓名 
		Pinyin				NVARCHAR(30), -- 拼音 (AUTH)
		NickName			NVARCHAR(40),  -- 䁥稱
		Lang1				VARCHAR(50), -- 主語言
		WrittenLang		VARCHAR(50), -- 文字訊息
		BirthDate			DATE, -- 出生日期 (AUTH)
		Nationality		VARCHAR(3), -- 國藉 (AUTH)
		Province			NVARCHAR(120),-- 出生地點 (AUTH)

		--  from  mAgentExt
		PlaceOfIssue		NVARCHAR(100), -- 簽發地點, after 出生地點 (mAgentExt xml)
		--

		Address			NVARCHAR(200), -- 地址 
		IDType				VARCHAR(50), -- 護照/旅遊證件 (AUTH)
		OthersIDType		NVARCHAR(50), -- 其他護照／旅遊證件 (AUTH)
		IDNo				VARCHAR(50), -- 證件號碼 (AUTH)
		PassptExpiry		DATE, -- 有效日期  (AUTH)
		ContactMethod		VARCHAR(50),	-- 聯系方式
		--

		Email				NVARCHAR(50), -- 電郵 
		WeChat				NVARCHAR(30), -- 微信 
		MemberCardNo		VARCHAR(50), -- 會員號碼
		StaffReferral		NVARCHAR(30), -- 介紹職員
		IntroducerCName		NVARCHAR(50), -- 介紹人 
		UpLvlAgentCName		NVARCHAR(50), -- 上線代理
		AcctNum				NVARCHAR(20), -- 戶口號碼 (wAgentNo in mAgent xml)
		CreateDate			DATETIME2(7), -- 開戶日期 
		
		UsrSMSTelData		XML, -- (AUTH)
        AuthAccessData		XML, -- (JUST AUTH)
		SunAppsPermissionData XML,-- (JUST AUTH) -- 是否綁定查數易  -- added on 27/11/2019

		AppTerms			XML, -- (AUTH)
		SignatureDoc			VARBINARY(MAX), -- (AUTH)
		FollowByCName		NVARCHAR(30),
		CrtbyCName			NVARCHAR(30),
		-- 批准人
		Approvedby			VARCHAR(15),
		ApprovedbyCName		NVARCHAR(30),
		ApprovedbyCageCName	NVARCHAR(30),
		-- 經手人
		AuthBy				VARCHAR(15),
		AuthByCName			NVARCHAR(30),
		AuthByCageCName		NVARCHAR(30)

	);

	*/
	DECLARE
	@sFormNumber VARCHAR(20),
	@sLoopStart	INT = 1,
	@sRowID BIGINT = 0,
	@sAgentXML				XML,
	@sAgentExtXML			XML,
	@sAppTermsXML			XML,
	@sSMSTelData			XML

	

	-- first , DECLARE temp table for dbo.AgentAccFormTranLog
	CREATE TABLE #sAgentAccFormTranLog(
		RowNum			INT,
		RowID			BIGINT,
        SeqNo			INT,
        AgentType		VARCHAR(10),
		AgentCodeIn		VARCHAR(14),
        FormNumber		VARCHAR(20),
		TermsVer		INT,
        AgentData		XML,		
        AgentExtData	XML,
        AccFormSignID	BIGINT,
        UsrSMSTelData	XML,
        AuthAccessData	XML,
		SunAppsPermissionData XML, -- added on 27/11/2019
		AppTermsData    XML
	);



	CREATE TABLE #sAgentXmlColumns(
		RowID				BIGINT,
		wAcctType			VARCHAR(30), -- 申請類型
		wTitle				NVARCHAR(30), -- 稱呼 (AUTH)
		wCName				NVARCHAR(50), -- 姓名 
		wPinyin				NVARCHAR(30), -- 拼音 (AUTH)
		wNickName			NVARCHAR(40), -- 䁥稱
		wLang1				VARCHAR(50), -- 主語言
		wWrittenLang		VARCHAR(50), -- 文字訊息
		wBirthDate			DATE, -- 出生日期
		wNationality		VARCHAR(3), -- 國藉 (AUTH)
		wProvince			VARCHAR(50),-- 出生地點 (AUTH)
		wAddress			NVARCHAR(200), -- 地址 
		wIDType				VARCHAR(50), -- 護照/旅遊證件 (AUTH)
		wOthersIDType		NVARCHAR(50), -- 其他護照／旅遊證件 (AUTH)
		wIDNo				VARCHAR(50), -- 證件號碼 (AUTH)
		wPassptExpiry		DATE, -- 有效日期  (AUTH)
		wContactMethod VARCHAR(50),	-- 聯系方式

		--

		wEmail				NVARCHAR(50), -- 電郵 
		wWeChat				NVARCHAR(30), -- 微信 
		wMemberCardNo		VARCHAR(50), -- 會員號碼
		wStaffReferral		NVARCHAR(30), -- 介紹職員
		wIntroducerCodeIn	VARCHAR(14), -- 介紹人
		wUpLvlAgentCodeIn	VARCHAR(14), -- 上線代理
		wAcctNum			NVARCHAR(20), -- 戶口號碼 (wAgentNo in mAgent xml)
		wCreateDate			DATETIME2(7) -- 開戶日期 
	);

	CREATE TABLE #sSMSTelData
	(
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
		wUpdBy		BIGINT,
		wUpdDt		DATETIME2(7),
		wStatus		CHAR(1)
	)

	CREATE TABLE #sSMSTelTemp(
		AgentCodeIn VARCHAR(14),
		UsrSMSTelData  XML
	)


	CREATE TABLE #sAgentExtXmlColumns(
		RowID				BIGINT,
		wPlaceOfIssue		VARCHAR(14),
		
	);

	CREATE TABLE #sAgentCodeIn(
		wAgentCodeIn	VARCHAR(14),
		wCName			NVARCHAR(50)
	)

	-- 1. 
	-- Get FormNumber
	SELECT 
	@sFormNumber = FormNumber
	FROM SUNERP.dbo.AgentAccFormTran
	WHERE AgentCodeIn = @sAgentCodeIn

	INSERT INTO #sAgentAccFormTranLog
	(
		RowNum,
	    RowID,
	    SeqNo,
	    AgentType,
	    AgentCodeIn,
	    FormNumber,
		TermsVer,
	    AgentData,
	    AgentExtData,
	    AccFormSignID,
	    UsrSMSTelData,
	    AuthAccessData,
		SunAppsPermissionData, -- added on 27/11/2019
		AppTermsData
	)
	SELECT
		ROW_NUMBER() OVER (ORDER BY aaftl.RowID) AS RowNum,
		aaftl.RowID,
		aaftl.SeqNo,
		aaftl.AgentType,
		aaftl.AgentCodeIn,
	    aaftl.FormNumber,
		aaftl.TermsVer,
	    aaftl.AgentData,
	    aaftl.AgentExtData,
	    aaftl.AccFormSignID,
	    aaftl.UsrSMSTelData,
	    aaftl.AuthAccessData,
		aaftl.SunAppsPermissionData, -- added on 27/11/2019
		NULL AS AppTermsData
	FROM SUNERP.dbo.AgentAccFormTran acct
	INNER JOIN dbo.AgentAccFormTranLog aaftl
	ON acct.AgentCodeIn = aaftl.AgentCodeIn
	WHERE aaftl.FormNumber = @sFormNumber -- updated on 03/01/2020



	

	-- start LOOP
	SET @sLoopStart = 1
	WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sAgentAccFormTranLog))
	BEGIN
		-- extract xmls to variables
		SELECT 
		@sRowID = saaftl.RowID,
		@sAgentXML = saaftl.AgentData,
		@sAgentExtXML = saaftl.AgentExtData,
		@sSMSTelData = saaftl.UsrSMSTelData
		FROM #sAgentAccFormTranLog saaftl 
		WHERE 
		RowNum = @sLoopStart


		-- get Appterms 
		SET @sAppTermsXML = ( 
		SELECT 
		sat.RowID,
		sat.TermsVer,
		sat.CrtTimestamp,
		sat.RecStatus,
		sat.TermsValue,
		sat.TermsType,
		sat.ParentRID,
		sat.SeqNo,
		sat.InnerSeqNo		
		FROM dbo.AppTerms sat 
		INNER JOIN #sAgentAccFormTranLog saaftl
		ON sat.TermsVer = saaftl.TermsVer AND sat.RecType = saaftl.AgentType
		WHERE 
		sat.RecStatus = 'A'
		AND 
		RowNum = @sLoopStart
		FOR XML RAW('Record'), ROOT('DataSet')		
		)

		-- update AppTerms xml to each log record
		UPDATE saaftl
		SET  AppTermsData = @sAppTermsXML
		FROM #sAgentAccFormTranLog saaftl
		WHERE RowNum = @sLoopStart

		-- extract needed fields from @sAgentXML into #sAgentXmlColumns

		INSERT INTO #sAgentXmlColumns
		(
			RowID,
			wAcctType,
			wTitle,
			wCName,
			wPinyin,
			wNickName,
			wLang1,
			wWrittenLang,
			wBirthDate,
			wNationality,
			wProvince,
			wAddress,
			wIDType,
			wOthersIDType,
			wIDNo,
			wPassptExpiry,
			wContactMethod,

			wEmail,
			wWeChat,
			wMemberCardNo,
			wStaffReferral,
			wIntroducerCodeIn,
			wUpLvlAgentCodeIn,
			wAcctNum,
			wCreateDate
		)
		SELECT
		RowID				= @sRowID,
		wAcctType			= T.tmp.value('@wAcctType', 'VARCHAR(30)'),
		wTitle				=  T.tmp.value('@wTitle', 'NVARCHAR(30)'),
		wCName				=  T.tmp.value('@wCName','NVARCHAR(50)'),
		wPinyin				=  T.tmp.value('@wPinyin','NVARCHAR(30)'),
		wNickName			=  T.tmp.value('@wNickName','NVARCHAR(40)'),
		wLang1				=  T.tmp.value('@wLang1','VARCHAR(50)'),
		wWrittenLang		=  T.tmp.value('@wWrittenLang','VARCHAR(50)'),
		wBirthDate			=  T.tmp.value('@wBirthDate','DATE'),
		wNationality		=  T.tmp.value('@wNationality','VARCHAR(3)'),
		wProvince			=  T.tmp.value('@wProvince','VARCHAR(50)'),
		wAddress			=  T.tmp.value('@wAddress','NVARCHAR(200)'),
		wIDType				=  T.tmp.value('@wIDType','VARCHAR(50)'),
		wOthersIDType		=  T.tmp.value('@wOthersIDType','NVARCHAR(50)'),
		wIDNo				=  T.tmp.value('@wIDNo','VARCHAR(50)'),
		wPassptExpiry		=  T.tmp.value('@wPassptExpiry','DATE'),
		wContactMethod		=  T.tmp.value('@wContactMethod','VARCHAR(50)'),
		
		wEmail				=  T.tmp.value('@wEmail','NVARCHAR(50)'),
		wWeChat				=  T.tmp.value('@wWeChat','NVARCHAR(30)'),
		wMemberCardNo		=  T.tmp.value('@wMemberCardNo','VARCHAR(50)'),
		wStaffReferral		=  T.tmp.value('@wStaffReferral','NVARCHAR(30)'),
		wIntroducerCodeIn	=  T.tmp.value('@wIntroducerCodeIn','VARCHAR(14)'),
		wUpLvlAgentCodeIn	=  T.tmp.value('@wUpLvlAgentCodeIn','VARCHAR(14)'),
		wAcctNum			=  T.tmp.value('@wAgentNo','NVARCHAR(20)'),
		wCreateDate			=  T.tmp.value('@wCreateDate','DATETIME2(7)')
		FROM @sAgentXML.nodes('/DataSet/Record') T(tmp)

		

		-- #sAgentExtXmlColumns
		INSERT INTO #sAgentExtXmlColumns
		(
			RowID,
			wPlaceOfIssue
		)
		SELECT 
		RowID		  = @sRowID,
		wPlaceOfIssue =  T.tmp.value('@wPlaceOfIssue', 'VARCHAR(14)')
		FROM @sAgentExtXML.nodes('/DataSet/Record') T(tmp)


		-- grouping handle in SMSTel

		INSERT INTO #sSMSTelData
		(
			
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
		    wUpdBy,
		    wUpdDt,
		    wStatus
		)
		SELECT 
		
		wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
		wCustomerRid = T.tmp.value('@wCustomerRid', 'VARCHAR(14)'),
		wType = T.tmp.value('@wType', 'VARCHAR(10)'),
		wUserLineGrp = T.tmp.value('@wUserLineGrp', 'NVARCHAR(10)'),
		wDialCode = T.tmp.value('@wDialCode', 'VARCHAR(5)'),
		wTel = T.tmp.value('@wTel', 'VARCHAR(20)'),
		wSMSGrp = T.tmp.value('@wSMSGrp', 'VARCHAR(1000)'),
		wSeq = T.tmp.value('@wSeq', 'INT'),
		wManageLvlAgentCodeIn = T.tmp.value('@wManageLvlAgentCodeIn', 'VARCHAR(14)'),
		wCountryCode = T.tmp.value('@wCountryCode', 'CHAR(3)'),
		wSunBinding = T.tmp.value('@wSunBinding', 'CHAR(1)'),
		wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
		wUpdDt = T.tmp.value('@wUpdDt', 'DATETIME2(7)'),
		wStatus = T.tmp.value('@wStatus', 'CHAR(1)')
		FROM @sSMSTelData.nodes('/DataSet/Record') T(tmp)



		SET @sSMSTelData = ''
		SELECT  @sSMSTelData = (
				SELECT  
					wAgentCodeIn,
					wCustomerRid,
                    wType,
					wUserLineGrp,
                    wDialCode,
                    wTel,
                    STRING_AGG(wSMSGrp, ',') AS wSMSGrp,
                    wSeq,
					wManageLvlAgentCodeIn,
                    wCountryCode,
                    wSunBinding,
					wUpdBy,
					wUpdDt,
					wStatus 
				FROM #sSMSTelData sstd
				INNER JOIN #sAgentAccFormTranLog saaftl
					ON saaftl.AgentCodeIn = sstd.wAgentCodeIn
				WHERE 
					saaftl.RowNum = @sLoopStart
					AND wSMSGrp <> 'TEL_GRP_APP'
				GROUP BY wAgentCodeIn, wCustomerRid, wType, wUserLineGrp, wManageLvlAgentCodeIn, wSeq, wCountryCode, wSunBinding, wUpdBy, wUpdDt, wStatus, wDialCode, wTel
				FOR XML RAW('Record'), ROOT('DataSet'))  

		INSERT INTO #sSMSTelTemp
		(
		    AgentCodeIn,
		    UsrSMSTelData
		)
		SELECT
		saaftl.AgentCodeIn,
		@sSMSTelData AS UsrSMSTelData
		FROM #sAgentAccFormTranLog saaftl
		WHERE saaftl.RowNum = @sLoopStart


	
		Set @sLoopStart = @sLoopStart + 1
	END

	-- last step: insert into #sLogPreview


	SELECT
	saaftl.RowID,
	saaftl.SeqNo,
	saaftl.AgentType,
	saaftl.AgentCodeIn,
	saaftl.FormNumber,
	CASE WHEN saaftl.AgentType = 'AUTH' THEN ISNULL(ma.wAuthIdentity, '') ELSE '' END AS AuthorizedType, -- NOT FOUND YET
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wAcctType, '') ELSE '' END AS AcctType,
	ISNULL(saxc.wTitle, N'') AS Title,
	ISNULL(saxc.wCName, N'') AS CName,
	saxc.wPinyin AS Pinyin,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wNickName, '') ELSE '' END AS NickName,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wLang1, '') ELSE '' END AS Lang1,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wWrittenLang, '') ELSE '' END AS WrittenLang,
	saxc.wBirthDate AS BirthDate,
	saxc.wNationality AS Nationality,
	ISNULL(mcoundtl.wCName, N'') + ISNULL(mcoundtl.wCSuffix , N'') AS Province,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN 
		CASE WHEN saexc.wPlaceOfIssue LIKE '%[0-9]%' THEN 
			ISNULL(mcounpoi.wCName, N'') + ISNULL(mcounpoi.wCSuffix , N'')
		ELSE
			ISNULL(mcoun.wCName,N'') 
		END
	ELSE N'' END AS PlaceOfIssue,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wAddress, N'') ELSE N'' END AS AgentAddress,
	ISNULL(saxc.wIDType, '') AS IDType,
	ISNULL(saxc.wOthersIDType, N'') AS OthersIDType,
	ISNULL(saxc.wIDNo, '') AS IDNo,
	saxc.wPassptExpiry AS PassptExpiry,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN  ISNULL(saxc.wContactMethod, '') ELSE '' END AS ContactMethod,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wEmail, N'') ELSE N'' END AS Email,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wWeChat, N'') ELSE N'' END AS WeChat,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wMemberCardNo, '') ELSE '' END AS MemberCardNo,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wStaffReferral, N'') ELSE N'' END AS StaffReferral,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(mai.wCName, N'') + CASE WHEN mai.wShareGrp IS NOT NULL THEN  ' (' + ISNULL(mai.wShareGrp, N'') + ') ' ELSE N'' END  + ISNULL(mai.wAgentCode, N'')ELSE N'' END AS IntroducerCName,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(mau.wCName, N'') +  CASE WHEN mau.wShareGrp IS NOT NULL THEN  ' (' + ISNULL(mau.wShareGrp, N'') + ') ' ELSE N'' END + ISNULL(mau.wAgentCode, N'') ELSE N'' END AS UpLvlAgentCName,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(saxc.wAcctNum, N'') ELSE N'' END AS AcctNum,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN saxc.wCreateDate ELSE NULL END AS CreateDate,
	sstt.UsrSMSTelData AS UsrSMSTelData,
	ISNULL(saaftl.AuthAccessData, '')	AS AuthAccessData,
	ISNULL(saaftl.SunAppsPermissionData, '') AS SunAppsPermissionData, -- added on 27/11/2019
	ISNULL(saaftl.AppTermsData, N'') AS AppTerms,
	ed.wFileData AS SignatureDoc,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(mufollow.wCName, N'') ELSE N'' END AS FollowByCName,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(mucrt.wCName, N'')  ELSE N'' END AS CrtbyCName,
	-- 批准人
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(muapprv.wUsrId,'') ELSE '' END AS Approvedby, -- StaffNumber
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(muapprv.wCName, N'') ELSE N'' END AS ApprovedbyCName,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(mc.wCName, N'') ELSE N'' END AS ApprovedbyCageCName, -- Agent係邊個場開戶 (location)
	-- 經手人
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(muauth.wUsrId, '') ELSE '' END AS AuthBy,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(muauth.wCName, N'') ELSE N'' END AS AuthByCName,
	CASE WHEN saaftl.AgentType = 'AGENT' THEN ISNULL(mc.wCName, N'') ELSE N'' END AS AuthByCageCName -- Agent係邊個場開戶 (location)
	FROM
	#sAgentAccFormTranLog saaftl
	INNER JOIN #sAgentXmlColumns saxc ON saaftl.RowID = saxc.RowID
	INNER JOIN #sAgentExtXmlColumns saexc ON  saaftl.RowID = saexc.RowID
	INNER JOIN RollsMary.dbo.mAgent ma	ON ma.wAgentCodeIn = saaftl.AgentCodeIn
	INNER JOIN RollsMary.dbo.mAgentExt mae ON  mae.wAgentCodeIn = saaftl.AgentCodeIn
	INNER JOIN RollsMary.dbo.mCage mc ON ma.wCageCodeIn =  mc.wCageCodeIn -- Agent係邊個場開戶 
	INNER JOIN #sSMSTelTemp sstt ON saaftl.AgentCodeIn = sstt.AgentCodeIn -- added on 16/02/2020 
	LEFT JOIN RollsMary.dbo.mCountry mcoun ON saexc.wPlaceOfIssue = mcoun.wCountryCode
	LEFT JOIN RollsMary.dbo.mCountryDtl mcounpoi ON saexc.wPlaceOfIssue = mcounpoi.wCountryDtlCode -- add on 12/03/2020
	LEFT JOIN RollsMary.dbo.mCountryDtl mcoundtl ON saxc.wProvince = mcoundtl.wCountryDtlCode
	LEFT JOIN RollsMary.dbo.mUsr mufollow ON mufollow.wUsrId = mae.wFollowByUsrID
	LEFT JOIN RollsMary.dbo.mUsr mucrt ON mucrt.RowID = ma.wCrtby
	LEFT JOIN RollsMary.dbo.mUsr muapprv ON muapprv.RowID = ma.wApprovedby
	LEFT JOIN RollsMary.dbo.mUsr muauth ON muauth.RowID = ma.wAuthBy
	LEFT JOIN RollsMary_Doc.dbo.eDocument ed ON ed.RowID = saaftl.AccFormSignID
	LEFT JOIN RollsMary.dbo.mAgent mai ON mai.wAgentCodeIn = saxc.wIntroducerCodeIn
	LEFT JOIN RollsMary.dbo.mAgent mau ON mau.wAgentCodeIn = saxc.wUpLvlAgentCodeIn
	
	
	


	IF OBJECT_ID('tempdb..#sAgentAccFormTranLog') IS NOT NULL
        DROP TABLE #sAgentAccFormTranLog;
	IF OBJECT_ID('tempdb..#sLogPreview') IS NOT NULL
        DROP TABLE #sLogPreview;
	IF OBJECT_ID('tempdb..#sAgentXmlColumns') IS NOT NULL
        DROP TABLE #sAgentXmlColumns;
	IF OBJECT_ID('tempdb..#sAgentExtXmlColumns') IS NOT NULL
        DROP TABLE #sAgentExtXmlColumns;
	IF OBJECT_ID('tempdb..#sAgentCodeIn') IS NOT NULL
        DROP TABLE #sAgentCodeIn;
	IF OBJECT_ID('tempdb..#sSMSTelData') IS NOT NULL
        DROP TABLE #sSMSTelData;
	IF OBJECT_ID('tempdb..#sSMSTelTemp') IS NOT NULL
        DROP TABLE #sSMSTelTemp;
	
	

		
		
END
GO
