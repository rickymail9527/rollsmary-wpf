SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptAccAppFormV2]
	/* 貴賓會申請表 (開戶表) for Rolipad V2 */
	@pAgentCodeIn varchar(14)
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE 
		@sAgentData xml, 
		@sUsrSMSTelData XML,
		@sAuthAccessData XML,
		@sAccAppFormSignRID bigint, 
		@sFormNumber VARCHAR(20),
		@sLoopStart	INT = 1;
	

	DECLARE @sRtn TABLE (		
		wAgentCodeIn varchar(14),
		wAgentCode nvarchar(20),
		wUpLvlAgentCodeIn  varchar(14),
		wUpAgentCode nvarchar(20),
		wCreateDate datetime,
		wCompNo int,
		wCompCName nvarchar(30),
		wIntroducerStaff nvarchar(50),
		wFollowStaff nvarchar(50),
		wAcctType varchar(30),
		wAcctTypeCName nvarchar(50),
		wAppliedBy nvarchar(30),
		wAppliedByCName nvarchar(50),
		wCName nvarchar(30),
		wPinyin nvarchar(30),
		wNationality varchar(3),
		wNationalityCName nvarchar(100),
		wIDType varchar(50),
		wIDTypeCName nvarchar(50),
		wIDNo varchar(50),
		wIDExpireDate date,
		wTel nvarchar(200), -- 聯絡電話
		wTelSMS nvarchar(200),  -- 短信號碼
		wTelSMS_IOU nvarchar(200), -- 貨款號碼
		wTelSMS_ROLL nvarchar(200), -- 轉碼號碼
		wTelSMS_STORE nvarchar(200), -- 存取
		wTelSMS_EXPENSE nvarchar(200), -- 消費號碼
		wTelSMS_COMMISSION nvarchar(200), -- 即出
		wTelSMS_TELEBET nvarchar(200), -- 電投信息
		wTelSMS_PROMO nvarchar(200), -- 推廣信息
		wTelSMS_OTHER nvarchar(200), -- 其他

		wHandledByName NVARCHAR(200),
		wHandledByID VARCHAR(15),
		wApprovedByName NVARCHAR(200),
		wApprovedByID VARCHAR(15),
		wSignRID bigint,

		
		wAgentCodeIn_Auth varchar(14),
		wCName_Auth nvarchar(30),
		wPinyin_Auth nvarchar(30),
		wNationality_Auth varchar(3),
		wNationalityCName_Auth Nvarchar(100),
		wIDType_Auth varchar(50),
		wIDTypeCName_Auth nvarchar(50),
		wIDNo_Auth varchar(50),
		wIDExpireDate_Auth date,
		wTel_Auth nvarchar(200),
		wTelSMS_Auth nvarchar(200),
		wTelSMS_IOU_Auth nvarchar(200),
		wTelSMS_ROLL_Auth nvarchar(200),
		wTelSMS_STORE_Auth nvarchar(200),
		wTelSMS_EXPENSE_Auth nvarchar(200),
		wTelSMS_COMMISSION_Auth nvarchar(200),
		wTelSMS_TELEBET_Auth nvarchar(200),
		wTelSMS_PROMO_Auth nvarchar(200),
		wTelSMS_OTHER_Auth nvarchar(200),
		wAuthIdentity_Auth varchar(10),
		wSignRID_Auth bigint,
		
		wAuComm char(1), -- 取佣
		wAuStore char(1), -- 取存碼
		wAuIOU char(1), -- 簽貸款
		wAuRoom char(1), -- 取房
		wAuFreeCar char(1), -- 免費車
		wAuChargedCar char(1), -- 收費車
		wAuPlaceExpenseCateF char(1), -- 場面食單
		wAuSignTheBill char(1), -- 餐廳簽單
		wAuBoat char(1), -- 船
		wAuShowTicket char(1), -- 門票
		wAuTicket char(1), -- 機票
		wAuFlight char(1), -- 直升機
		wAuPrivatePlaneBooking char(1), -- 私人飛機
		wAuCheckinBooking char(1), -- 流動登機
		wAuVisa char(1), -- 簽證
		wAuShopping char(1), -- 購物
		wAuYacht char(1), -- 遊艇
		wAuSunTrip char(1), -- 連結SUNTRIP
		wAuWallet char(1), -- 錢包消費
		wAuCheckPoint char(1) -- 查詢積分
	)
	--select * from @sRtn return


	SELECT 
	@sFormNumber = FormNumber
	FROM SUNERP.dbo.AgentAccFormTran WHERE AgentCodeIn = @pAgentCodeIn

	-- temp tables
	CREATE TABLE #sAgentAccFormTranLog(
		RowNum INT,
		AgentCodeIn  VARCHAR(14),
		AgentType VARCHAR(10),
		FormNumber VARCHAR(20),
		AgentData XML,
		UsrSMSTelData XML,
		AuthAccessData XML,
		AccFormSignID BIGINT
	)

	INSERT INTO #sAgentAccFormTranLog
	(
	    RowNum,
	    AgentCodeIn,
	    AgentType,
	    FormNumber,
	    AgentData,
	    UsrSMSTelData,
	    AuthAccessData,
	    AccFormSignID
	)
	SELECT 
	ROW_NUMBER() OVER (ORDER BY acct.RowID),
	acftl.AgentCodeIn,
	acftl.AgentType,
	acftl.FormNumber,
	acftl.AgentData,
	acftl.UsrSMSTelData,
	acftl.AuthAccessData,
	acftl.AccFormSignID
	FROM SUNERP.dbo.AgentAccFormTran acct
	INNER JOIN SUNERP.dbo.AgentAccFormTranLog acftl
	ON acct.AgentCodeIn = acftl.AgentCodeIn
	WHERE acftl.FormNumber = @sFormNumber


	CREATE TABLE #sAgentData (
		wAgentCodeIn		VARCHAR(14),
		wAgentCode			NVARCHAR(20),
		wUpLvlAgentCodeIn	VARCHAR(14),
		wCreateDate			DATETIME2(7),
		wCompNo				INT,
		wIntroducerStaff	NVARCHAR(50),
		wAcctType			VARCHAR(30),
		wAppliedBy			NVARCHAR(30),
		wCName				NVARCHAR(30),
		wPinyin				NVARCHAR(30),
		wNationality		VARCHAR(50),
		wIDType				VARCHAR(50),
		wIDNo				VARCHAR(50),
		wIDExpireDate		DATE, -- use wIDExpireDate instead of wPassptExpiry
		wAuthIdentity		VARCHAR(10),
		wUpdBy				BIGINT,
		wApprovedby			BIGINT,
		wAgentType			VARCHAR(10) -- for grouping result
	);

	CREATE TABLE #sUsrSMSTelXml (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wType VARCHAR(10),
		wDialCode VARCHAR(5),
		wTel VARCHAR(20),
		wSMSGrp VARCHAR(1000),
		wSeq INT,
		wCountryCode CHAR(3),
		wSunBinding CHAR(1),
		wAgentType			VARCHAR(10) -- for grouping result
	);

	CREATE TABLE #sAuthAccessXml (
		RowID BIGINT,
		wAgentCodeIn VARCHAR(14),
		wAuTypeCode VARCHAR(1000),
		wValue CHAR(1),
		wUpdBy BIGINT,
		wUpdDt DATETIME2(7),
		wAgentType			VARCHAR(10) -- for grouping result
	);

	-- set loopstart
	SET @sLoopStart = 1
	WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sAgentAccFormTranLog))
	BEGIN
		
		-- Get xml data for each agent/auth
		SELECT 
			@sAgentData = AgentData,
			@sUsrSMSTelData = UsrSMSTelData,
			@sAuthAccessData = AuthAccessData
		FROM #sAgentAccFormTranLog saaftl
			WHERE 
			RowNum = @sLoopStart

		-- extract needed fields from @sAgentXML into #sAgentData
		INSERT INTO #sAgentData
		(
			wAgentCodeIn,
		    wAgentCode,
		    wUpLvlAgentCodeIn,
		    wCreateDate,
		    wCompNo,
		    wIntroducerStaff,
		    wAcctType,
		    wAppliedBy,
		    wCName,
		    wPinyin,
		    wNationality,
		    wIDType,
		    wIDNo,
		    wIDExpireDate,
			wAuthIdentity,
			wUpdBy,
			wApprovedby,
		    wAgentType
		)
		SELECT 
		wAgentCodeIn	= T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
		wAgentCode			= T.tmp.value('@wAgentCode', 'NVARCHAR(20)'),
		wUpLvlAgentCodeIn	= T.tmp.value('@wUpLvlAgentCodeIn', 'VARCHAR(14)'),
		wCreateDate			= T.tmp.value('@wCreateDate', 'DATETIME2(7)'),
		wCompNo				= T.tmp.value('@wCompNo', 'INT'),
		wIntroducerStaff	= T.tmp.value('@wIntroducerStaff', 'NVARCHAR(50)'),
		wAcctType			= T.tmp.value('@wAcctType', 'VARCHAR(30)'),
		wAppliedBy			= T.tmp.value('@wAppliedBy', 'VARCHAR(30)'),
		wCName				= T.tmp.value('@wCName', 'NVARCHAR(50)'),
		wPinyin				= T.tmp.value('@wPinyin', 'NVARCHAR(30)'),
		wNationality		= T.tmp.value('@wNationality', 'VARCHAR(50)'),
		wIDType				= T.tmp.value('@wIDType', 'VARCHAR(50)'),
		wIDNo				= T.tmp.value('@wIDNo', 'VARCHAR(50)'),
		wIDExpireDate		= T.tmp.value('@wIDExpireDate', 'DATE'),
		wAuthIdentity		= T.tmp.value('@wAuthIdentity', 'VARCHAR(10)'),
		wUpdBy				= T.tmp.value('@wUpdBy', 'BIGINT'),
		wApprovedby			= T.tmp.value('@wApprovedby', 'BIGINT'),
		wAgentType			= T.tmp.value('@wAgentType', 'VARCHAR(10)')

		FROM @sAgentData.nodes('/DataSet/Record') T(tmp)

		-- get agent/auth's tel + smsTel in @sUsrSMSTelData
		INSERT INTO #sUsrSMSTelXml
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
			wAgentType
		)
		SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),
			   wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
			   wType = T.tmp.value('@wType', 'VARCHAR(14)'),
			   wDialCode = T.tmp.value('@wDialCode', 'VARCHAR(5)'),
			   wTel = T.tmp.value('@wTel', 'VARCHAR(20)'),
			   wSMSGrp = T.tmp.value('@wSMSGrp', 'VARCHAR(1000)'),
			   wSeq = T.tmp.value('@wSeq', 'INT'),
			   wCountryCode = T.tmp.value('@wCountryCode', 'CHAR(3)'),
			   wSunBinding = T.tmp.value('@wSunBinding', 'CHAR(1)'),
			   saaftl.AgentType AS wAgentType
		FROM @sUsrSMSTelData.nodes('/DataSet/Record') T(tmp)
		INNER JOIN #sAgentAccFormTranLog saaftl
		ON saaftl.AgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)')


		INSERT INTO #sAuthAccessXml
		(
			RowID,
			wAgentCodeIn,
			wAuTypeCode,
			wValue,
			wUpdBy,
			wUpdDt,
			wAgentType
		)
		SELECT RowID = T.tmp.value('@RowID', 'BIGINT'),		 		  
				wAgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)'),
				wAuTypeCode = T.tmp.value('@wAuTypeCode', 'VARCHAR(1000)'),
				wValue = T.tmp.value('@wValue', 'CHAR(1)'),
				wUpdBy = T.tmp.value('@wUpdBy', 'BIGINT'),
				wUpdDt = T.tmp.value('@wUpdDt', 'DATETIME2(7)'),
				saaftl.AgentType AS wAgentType
		FROM @sAuthAccessData.nodes('/DataSet/Record') T(tmp)
		INNER JOIN  #sAgentAccFormTranLog saaftl
		ON saaftl.AgentCodeIn = T.tmp.value('@wAgentCodeIn', 'VARCHAR(14)')



		SET @sLoopStart = @sLoopStart + 1

	END
	

	;WITH cteAllUsrSMSTel AS(
		SELECT 
		sust.wAgentCodeIn,
		sust.wSMSGrp,
		STRING_AGG('+' + sust.wDialCode + sust.wTel, ',') AS wTel
		FROM #sUsrSMSTelXml sust
		GROUP BY sust.wAgentCodeIn, sust.wSMSGrp
	),
	cteUserSMSTel AS (
		SELECT
		sacct.AgentCodeIn,
		sacct.AgentType,
		ISNULL(tel.wTel, '') AS wTel,
		ISNULL(telac.wTel, '') AS wTelSMS,
		ISNULL(teliou.wTel, '') AS wTelSMS_IOU,
		ISNULL(telroll.wTel, '') AS wTelSMS_ROLL,
		ISNULL(telstr.wTel, '') AS wTelSMS_STORE,
		ISNULL(telexp.wTel, '') AS wTelSMS_EXPENSE,
		ISNULL(telcomm.wTel, '') AS wTelSMS_COMMISSION,
		ISNULL(teltelbet.wTel, '') AS wTelSMS_TELEBET,
		ISNULL(telpro.wTel, '') AS wTelSMS_PROMO,
		ISNULL(teloth.wTel, '') AS wTelSMS_OTHER
		FROM #sAgentAccFormTranLog sacct
		INNER JOIN cteAllUsrSMSTel tel
		ON sacct.AgentCodeIn = tel.wAgentCodeIn AND tel.wSMSGrp = 'TEL_GRP_TEL'
		LEFT JOIN cteAllUsrSMSTel telac
		ON sacct.AgentCodeIn = telac.wAgentCodeIn AND telac.wSMSGrp = 'SMS_GRP_ACCOUNT'
		LEFT JOIN cteAllUsrSMSTel teliou
		ON sacct.AgentCodeIn = teliou.wAgentCodeIn AND teliou.wSMSGrp = 'SMS_GRP_IOU'
		LEFT JOIN cteAllUsrSMSTel telroll
		ON sacct.AgentCodeIn = telroll.wAgentCodeIn AND telroll.wSMSGrp = 'SMS_GRP_ROLLING'
		LEFT JOIN cteAllUsrSMSTel telexp
		ON sacct.AgentCodeIn = telexp.wAgentCodeIn AND telexp.wSMSGrp = 'SMS_GRP_EXPENSE'
		LEFT JOIN cteAllUsrSMSTel telstr
		ON sacct.AgentCodeIn = telstr.wAgentCodeIn AND telstr.wSMSGrp = 'SMS_GRP_STORE' -- 存取
		LEFT JOIN cteAllUsrSMSTel telcomm
		ON sacct.AgentCodeIn = telcomm.wAgentCodeIn AND telcomm.wSMSGrp = 'SMS_GRP_COMMISSION' -- 即出
		LEFT JOIN cteAllUsrSMSTel teltelbet
		ON sacct.AgentCodeIn = teltelbet.wAgentCodeIn AND teltelbet.wSMSGrp = 'SMS_GRP_TELEBET' -- 電投信息
		LEFT JOIN cteAllUsrSMSTel telpro
		ON sacct.AgentCodeIn = telpro.wAgentCodeIn AND telpro.wSMSGrp = 'SMS_GRP_PROMO' -- 推廣信息
		LEFT JOIN cteAllUsrSMSTel teloth
		ON sacct.AgentCodeIn = teloth.wAgentCodeIn AND teloth.wSMSGrp = 'SMS_GRP_OTHER' -- 其他

	),
	cteAllAuthAccess AS (
		SELECT 
		saax.wAgentCodeIn,
		ISNULL(STRING_AGG(saax.wAuTypeCode, ','), '') AS AuCode
		FROM #sAuthAccessXml saax
		GROUP BY saax.wAgentCodeIn
	),
	cteAuthAccess AS (
		SELECT 
		caaa.wAgentCodeIn,
		CASE WHEN PATINDEX('%AU_COMM%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuComm, -- 取佣
		CASE WHEN PATINDEX('%AU_STORE%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuStore, -- 取存碼
		CASE WHEN PATINDEX('%AU_IOU%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuIOU, -- 簽貸款
		CASE WHEN PATINDEX('%AU_ROOM%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuRoom, -- 取房
		CASE WHEN PATINDEX('%AU_FREE_CAR%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuFreeCar, -- 免費車
		CASE WHEN PATINDEX('%AU_CHARGED_CAR%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuChargedCar, -- 收費車 
		CASE WHEN PATINDEX('%AU_PLACE_EXPENSE_CATE_F%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuPlaceExpenseCateF, -- 場面食單
		CASE WHEN PATINDEX('%AU_SIGNTHE_BILL%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuSignTheBill, -- 餐廳簽單
		CASE WHEN PATINDEX('%AU_BOAT%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuBoat, -- 船
		CASE WHEN PATINDEX('%AU_SHOW_TICKET%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuShowTicket, -- 門票
		CASE WHEN PATINDEX('%AU_TICKET%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuTicket, -- 機票
		CASE WHEN PATINDEX('%AU_FLIGHT%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuFlight, -- 直升機
		CASE WHEN PATINDEX('%AU_PRIVATE_PLANE_BOOKING%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuPrivatePlaneBooking, -- 私人飛機
		CASE WHEN PATINDEX('%AU_CHECKIN_BOOKING%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuCheckinBooking, -- 流動登機
		CASE WHEN PATINDEX('%AU_VISA%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuVisa, -- 簽證
		CASE WHEN PATINDEX('%AU_SHOPPING%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuShopping, -- 購物
		CASE WHEN PATINDEX('%AU_YACHT%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuYacht, -- 遊艇
		CASE WHEN PATINDEX('%AU_SUN_TRIP%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuSunTrip, -- 連結SUNTRIP
		CASE WHEN PATINDEX('%AU_WALLET%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuWallet, -- 錢包消費
		CASE WHEN PATINDEX('%AU_CHECK_POINT%', caaa.AuCode) > 0 THEN 'Y' ELSE 'N' END AS AuCheckPoint -- 查詢積分
		FROM cteAllAuthAccess caaa
		

	),
	cteAuthAgent as (
		SELECT 
		sad.wUpLvlAgentCodeIn,
		sad.wAgentCodeIn,
		sad.wCName,
		sad.wPinyin,
		sad.wNationality,
		sad.wIDType,
		sad.wIDNo,
		sad.wIDExpireDate,
		cust.wTel, -- 聯絡電話
		cust.wTelSMS,  -- 短信號碼
		cust.wTelSMS_IOU, -- 貨款號碼
		cust.wTelSMS_ROLL, -- 轉碼號碼
		cust.wTelSMS_STORE, -- 存取
		cust.wTelSMS_EXPENSE,  -- 消費號碼
		cust.wTelSMS_COMMISSION, -- 即出
		cust.wTelSMS_TELEBET,  -- 電投信息
		cust.wTelSMS_PROMO, -- 推廣信息
		cust.wTelSMS_OTHER, -- 其他

		sad.wAuthIdentity,
		caa.AuComm AS wAuComm, -- 取佣
		caa.AuStore AS wAuStore, -- 取存碼
		caa.AuIOU AS wAuIOU, -- 簽貸款
		caa.AuRoom AS wAuRoom, -- 取房
		caa.AuFreeCar AS wAuFreeCar, -- 免費車
		caa.AuChargedCar AS wAuChargedCar, -- 收費車 
		caa.AuPlaceExpenseCateF AS wAuPlaceExpenseCateF, -- 場面食單
		caa.AuSignTheBill AS wAuSignTheBill, -- 餐廳簽單
		caa.AuBoat AS wAuBoat, -- 船
		caa.AuShowTicket AS wAuShowTicket, -- 門票
		caa.AuTicket AS wAuTicket, -- 機票
		caa.AuFlight AS wAuFlight, -- 直升機
		caa.AuPrivatePlaneBooking AS wAuPrivatePlaneBooking, -- 私人飛機
		caa.AuCheckinBooking AS wAuCheckinBooking, -- 流動登機
		caa.AuVisa AS wAuVisa, -- 簽證
		caa.AuShopping AS wAuShopping, -- 購物
		caa.AuYacht AS wAuYacht, -- 遊艇
		caa.AuSunTrip AS wAuSunTrip, -- 連結SUNTRIP
		caa.AuWallet AS wAuWallet, -- 錢包消費
		caa.AuCheckPoint AS wAuCheckPoint, -- 查詢積分
		sacct.AccFormSignID,
		CASE WHEN sad.wAuthIdentity = 'BOSS' THEN 1 ELSE 0 END AS wSort
		FROM #sAgentAccFormTranLog sacct
		INNER JOIN #sAgentData sad
			ON sacct.AgentCodeIn = sad.wAgentCodeIn
		INNER JOIN cteUserSMSTel cust
			ON sacct.AgentCodeIn = cust.AgentCodeIn
		LEFT JOIN cteAuthAccess caa
			ON sacct.AgentCodeIn = caa.wAgentCodeIn
		WHERE sacct.AgentType = 'AUTH'
	)
	select 
		sad.wAgentCodeIn,
		sad.wAgentCode, -- 戶口號碼
		sad.wUpLvlAgentCodeIn,
		ua.wAgentCode as wUpAgentCode, -- 上線戶口號碼
		sad.wCreateDate, -- 開戶日期
		sad.wCompNo,
		mc.wCName as wCompCName, -- 開戶場館
		sad.wIntroducerStaff, -- 介紹員工及員工號碼
		ISNULL(mu.wCName, mae.wFollowByUsrID) AS wFollowStaff, -- 已接受消費自動轉賬
		sad.wAcctType, -- 申請類型
		luiat.Title as wAcctTypeCName, -- 申請類型 
		sad.wAppliedBy, -- 申請人身份
		luiab.Title as wAppliedByCName, -- 申請人身份 
		sad.wCName, -- 姓名
		sad.wPinyin, -- 英文拼音
		sad.wNationality, -- 國籍
		c.wCName as wNationalityCName, -- 國籍
		sad.wIDType, -- 證件類型
		luipt.Title as wIDTypeCName, -- 證件類型 
		sad.wIDNo, -- 證件號碼
		sad.wIDExpireDate, -- 有效日期
		cust.wTel, -- 聯絡電話
		cust.wTelSMS,  -- 短信號碼
		cust.wTelSMS_IOU, -- 貨款號碼
		cust.wTelSMS_ROLL, -- 轉碼號碼
		cust.wTelSMS_STORE, -- 存取
		cust.wTelSMS_EXPENSE,  -- 消費號碼
		cust.wTelSMS_COMMISSION, -- 即出
		cust.wTelSMS_TELEBET,  -- 電投信息
		cust.wTelSMS_PROMO, -- 推廣信息
		cust.wTelSMS_OTHER, -- 其他

		hu.wCName AS wHandledByName,
		hu.wUsrId AS wHandledByID,
		au.wCName AS wApprovedByName,
		au.wUsrId AS wApprovedByID,

		saaftl.AccFormSignID as wSignRID,
		
		ctea.wAgentCodeIn as wAgentCodeIn_Auth,
		ctea.wCName as wCName_Auth,
		ctea.wPinyin as wPinyin_Auth,
		ctea.wNationality as wNationality_Auth,
		c2.wCName as wNationalityCName_Auth,
		ctea.wIDType as wIDType_Auth,
		luipt2.Title as wIDTypeCName_Auth, 
		ctea.wIDNo as wIDNo_Auth,
		ctea.wIDExpireDate as wIDExpireDate_Auth,
		
		-- 
		ctea.wTel AS wTel_Auth, -- 聯絡電話
		ctea.wTelSMS AS wTelSMS_Auth,  -- 短信號碼
		ctea.wTelSMS_IOU AS wTelSMS_IOU_Auth, -- 貨款號碼
		ctea.wTelSMS_ROLL AS wTelSMS_ROLL_Auth, -- 轉碼號碼
		ctea.wTelSMS_STORE AS wTelSMS_STORE_Auth, -- 存取
		ctea.wTelSMS_EXPENSE AS wTelSMS_EXPENSE_Auth,  -- 消費號碼
		ctea.wTelSMS_COMMISSION AS wTelSMS_COMMISSION_Auth, -- 即出
		ctea.wTelSMS_TELEBET AS wTelSMS_TELEBET_Auth,  -- 電投信息
		ctea.wTelSMS_PROMO AS wTelSMS_PROMO_Auth, -- 推廣信息
		ctea.wTelSMS_OTHER AS wTelSMS_OTHER_Auth, -- 其他
		--
		ctea.wAuthIdentity AS wAuthIdentity_Auth,
		ctea.AccFormSignID AS wSignRID_Auth,
		--,
		ctea.wAuComm, -- 取佣
		ctea.wAuStore, -- 取存碼
		ctea.wAuIOU, -- 簽貸款
		ctea.wAuRoom, -- 取房
		ctea.wAuFreeCar, -- 免費車
		ctea.wAuChargedCar, -- 收費車 
		ctea.wAuPlaceExpenseCateF, -- 場面食單
		ctea.wAuSignTheBill, -- 餐廳簽單
		ctea.wAuBoat, -- 船
		ctea.wAuShowTicket, -- 門票
		ctea.wAuTicket, -- 機票
		ctea.wAuFlight, -- 直升機
		ctea.wAuPrivatePlaneBooking, -- 私人飛機
		ctea.wAuCheckinBooking, -- 流動登機
		ctea.wAuVisa, -- 簽證
		ctea.wAuShopping, -- 購物
		ctea.wAuYacht, -- 遊艇
		ctea.wAuSunTrip, -- 連結SUNTRIP
		ctea.wAuWallet, -- 錢包消費
		ctea.wAuCheckPoint -- 查詢積分

	from #sAgentData sad
	INNER JOIN dbo.mAgentExt mae
		ON mae.wAgentCodeIn = sad.wAgentCodeIn
	INNER JOIN #sAgentAccFormTranLog saaftl -- FOR AGENT SIGN ID
		ON sad.wAgentCodeIn = saaftl.AgentCodeIn
	INNER JOIN cteUserSMSTel cust
		ON sad.wAgentCodeIn = cust.AgentCodeIn
	left join mAgent ua
		on ua.wAgentCodeIn = sad.wUpLvlAgentCodeIn
	inner join mCompany mc
		on mc.wCompNo = sad.wCompNo
	left join cteAuthAgent ctea
		on ctea.wUpLvlAgentCodeIn = sad.wAgentCodeIn
	left join mCountry c
		on c.wCountryCode = sad.wNationality
	LEFT JOIN SUNERP.dbo.LookUpItem luiab -- AppliedBy
		ON luiab.RecCode = sad.wAppliedBy AND luiab.RecType = 'ACCT_APPLIEDBY' AND luiab.RecStatus = 'A'
	LEFT JOIN SUNERP.dbo.LookUpItem luiat -- AppType
		ON luiat.RecCode = sad.wAcctType AND luiat.RecType = 'ACCT_APPTYPE' AND luiat.RecStatus = 'A'
	LEFT JOIN SUNERP.dbo.LookUpItem luipt -- PassType
		ON luipt.RecCode = sad.wIDType AND luipt.RecType = 'ACCT_PASSPTTYPE' AND luipt.RecStatus = 'A'
	LEFT JOIN SUNERP.dbo.LookUpItem luipt2 -- PassType for Auth
		ON luipt2.RecCode = ctea.wIDType AND luipt2.RecType = 'ACCT_PASSPTTYPE' AND luipt2.RecStatus = 'A'
	left join mCountry c2
		on c2.wCountryCode = ctea.wNationality
	LEFT JOIN dbo.mUsr hu
		ON hu.RowID = sad.wUpdBy
	LEFT JOIN dbo.mUsr au
		ON au.RowID = sad.wApprovedby
	LEFT JOIN dbo.mUsr mu
		ON mu.wUsrId = mae.wFollowByUsrID
	where 
		sad.wAgentCodeIn = @pAgentCodeIn
	order by 
		ctea.wSort

	
	IF OBJECT_ID('tempdb..#sDataSet') IS NOT NULL
		DROP TABLE #sDataSet
	IF OBJECT_ID('tempdb..#sAgentAccFormTranLog') IS NOT NULL
		DROP TABLE #sAgentAccFormTranLog
	IF OBJECT_ID('tempdb..#sAgentData') IS NOT NULL
		DROP TABLE #sAgentData
	
	IF OBJECT_ID('tempdb..#sUsrSMSTelXml') IS NOT NULL
		DROP TABLE #sUsrSMSTelXml
	IF OBJECT_ID('tempdb..#sAuthAccessXml') IS NOT NULL
		DROP TABLE #sAuthAccessXml	


END
GO
