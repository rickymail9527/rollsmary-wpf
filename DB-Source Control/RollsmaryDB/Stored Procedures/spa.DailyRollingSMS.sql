SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[DailyRollingSMS]
	/*
		exec spa.DailyRollingSMS 

		--OP#14914 2017-12-7 (mSysTable裡面wItemCode = 'IS_ENABLE_COMPGROUP_ROLLINGSHARE'的wValue = 'Y'用2018年1月1號后的新計法，否則用原來的計法)
		--2018年1月1日開始合併澳門股及馬尼拉股，統一變為集團股、每股為港幣500萬，
		--因此，會對原來澳門及馬尼拉股東的股本數作出調整：
		--"澳門股東"由原來的港幣1000萬為一股轉為兩股港幣500萬
		--"馬尼拉股東"由原來的人民幣500萬為一股轉為一股港幣500萬

		--2019-12-18 每日轉碼(集團股東) tick了 轉碼及上下數的 才需要發送SMS
	*/
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON

	DECLARE @sDate AS DATETIME = GETDATE()
	--DECLARE @sDate	AS DATETIME = '2015-06-10'
	DECLARE @sYear AS NVARCHAR(4)
	DECLARE @sMonth AS NVARCHAR(2)
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn VARCHAR(14)
	DECLARE @sBase INT = 10000
	DECLARE @sLocationGrp NVARCHAR(15) = 'mac01'
	DECLARE @sIsEnable_CompGroup_RollingShare CHAR(1) = 'N'
	
	---------------------------SMS Setting -----------------------------------------
	DECLARE @sUsrID NVARCHAR(300)

	SELECT @sUsrID = wValue
	FROM mSysTable
	WHERE wItemCode = 'SMS_ID'

	DECLARE @sUsrPw NVARCHAR(300)

	SELECT @sUsrPw = wValue
	FROM mSysTable
	WHERE wItemCode = 'SMS_PW'

	DECLARE @sSMSURL NVARCHAR(300)

	SELECT @sSMSURL = wValue
	FROM mSysTable
	WHERE wItemCode = 'SMS_PROVIDER_URL'

	SELECT @sIsEnable_CompGroup_RollingShare = st.wValue 
	FROM dbo.mSysTable st 
	WHERE st.wItemCode = 'IS_ENABLE_COMPGROUP_ROLLINGSHARE'


	-------------------------------------------------------------------------------
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp)
	SELECT
		@sDefaultMainCageCodeIn = MIN(mc.wCageCodeIn)
	FROM dbo.mCage mc
	WHERE mc.wCompNo = @sDefaultMainCompNo
	------------------------------------------------------------------------------------------------------------------------
	--- Get Current Date Shift
	SET @sDate = (
			SELECT MAX(wDate)
			FROM eCompShift cs
			INNER JOIN mCompany c
				ON c.wCompNo = cs.wCompNo
					AND c.wStatus = 'A'
			INNER JOIN (
				SELECT wCompNo
				FROM mCompany
				WHERE (wLocationGrp = @sLocationGrp)
				) lc
				ON lc.wCompNo = c.wCompNo
			WHERE wComplete = 0
			)
	SET @sDate  = DATEADD(DAY,-1,@sDate)
	
	--- 
	SELECT @sYear = wYear,
		@sMonth = wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wCageCodeIn = @sDefaultMainCageCodeIn
		AND wStartDate <= CONVERT(DATE,@sDate)
		AND wEndDate >= CONVERT(DATE,@sDate)
		
	------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sSMS (
		wAgentCodeIn VARCHAR(14) PRIMARY KEY,
		wAgentCode NVARCHAR(20),
		wWrittenLang NVARCHAR(20),
		wMacauShare NUMERIC(18,4),
		wManilaShare NUMERIC(18,4),
		wMacauDailyRolling NUMERIC(22, 4),
		wMacauMonthlyRolling NUMERIC(22, 4),
		--如果是澳門股東身份 包括 澳門A數+韓國A數+墨爾本A數+卡卡灣A數+(卡卡灣B數/2)+馬尼拉A數+(馬尼拉B數/2)
		--如果是雙重股東身份 包括 澳門A數+韓國A數+墨爾本A數
		--(全部變為港幣轉碼)
		wManilaDailyRolling NUMERIC(22, 4),
		wManilaMonthlyRolling NUMERIC(22, 4),
		--只會在馬尼拉身份包括 馬尼拉A數+(馬尼拉B數/2)+卡卡灣A數+(卡卡灣B數/2)
		--(2018年1月1號前用人民幣，否則全部變為港币轉碼)
		wTelSMS NVARCHAR(200),
		wSMS NVARCHAR(4000),
		wSMSType VARCHAR(40)
		-- SMS_SHAREROLLING_MACAU = 澳門股東 SMS_SHAREROLLING_MANILA = 馬尼拉股東 SMS_SHAREROLLING_MIX = 雙重股東
		)

	CREATE TABLE #Rolling(
		wAgentCodeIn  VARCHAR(14),
		wLocationGrp  NVARCHAR(15),
		wCurrCode  CHAR(3),
		wDailyRollAmt  NUMERIC(22,4),
		wMonthlyRollAmt  NUMERIC(22,4)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taRolling ON #Rolling(wAgentCodeIn)

	--CREATE TABLE #Rolling_EasyBet(
	--	wAgentCodeIn  VARCHAR(14),
	--	wLocationGrp  NVARCHAR(15),
	--	wCurrCode  CHAR(3),
	--	wDailyRollAmt  NUMERIC(22,4),
	--	wMonthlyRollAmt  NUMERIC(22,4)
	--)
	--  CREATE CLUSTERED INDEX idx_tmp_taRolling_EasyBet ON #Rolling_EasyBet(wAgentCodeIn)

	CREATE TABLE #AgentLevel(
		wAgentCodeIn	VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT 
	)
	  CREATE CLUSTERED INDEX idx_tmp_taAgentLevel ON #AgentLevel(wAgentCodeIn)


	CREATE TABLE #ChangeAgentUpLvl(
		wOrgAgentCode_Old		NVARCHAR(20),
		wChangeAgentCode_Old	NVARCHAR(20),
		wOrgAgentCodeIn			VARCHAR(14),
		wChangeAgentCodeIn		VARCHAR(14)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taChangeAgentUpLvl ON #ChangeAgentUpLvl(wOrgAgentCode_Old)

	

	CREATE TABLE #ChangeAgentLine(
		wAgentLine		VARCHAR(1),
		wAgentCode_Old	NVARCHAR(20),
		wAgentCodeIn	VARCHAR(14)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taChangeAgentLine ON #ChangeAgentLine(wAgentLine)


	----------------------Hard Code 退股 的Agent 轉到 某一個上線戶口
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AD1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AEA2201', N'AE88')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AG44', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AH9', N'AA1')
	INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ALA568', N'AL1618')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ALC110', N'AL1618')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AN512', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AO607', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'APA7', N'AP1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'APD1', N'AP1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AQ38', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AV1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AX99', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AY109', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAB122', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAD966', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAF1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAG88', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAKA999', N'AAK9')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAL2100', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AALZ2100', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAM8', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAN181', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AARZ7181', N'AAR7')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAU1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAW88', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAY99', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAB111', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAE8', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAG2718', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAI729', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAL176', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAALL888', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAM336', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAS177', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAW77', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAY1', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAZ776', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAC2300', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAI888', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAK108', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAAAS99', N'AA1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BA7', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BJ4449', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BKY8', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BW1', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'BZ22', N'BB1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XA886', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XB912', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XC565', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XD6688', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XE9333', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XF9517', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XG666', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XH9', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XK8818', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XL5', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XN5555', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XO1', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XP1', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XQ8688', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XR999', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XS555', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XT66', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XV999', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XW88', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XY888', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXC168', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXFF369', N'XXF1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXG6868', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXK6688', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'XXY80208', N'XX1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZD36', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZF9999', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZGA1', N'ZG9')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZH8', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZI1581', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZK227', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZL388', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZO999', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZP28', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZQ99', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZT6180', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZTH8888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZUA66', N'ZU88')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZUB888', N'ZU88')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZV888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZW33', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZX1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXA1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXB1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXC1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXD1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXE1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXF1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXG333', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXH18', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXK1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXQ3', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXV1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZXY1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZY77777', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZD1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZE231', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZF20', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZG1', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZH18', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZI8888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZJ2168', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZK888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZN77', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZO8107', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZQ666', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZR6666', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZT888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZU999', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZW888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZX5555', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'ZZY8888', N'ZZ1')
	--INSERT INTO #ChangeAgentUpLvl ( wOrgAgentCode_Old, wChangeAgentCode_Old ) VALUES  ( N'AAP966', N'AA1')


	UPDATE tmp SET wOrgAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentUpLvl tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wOrgAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'

	UPDATE tmp SET wChangeAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentUpLvl tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wChangeAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wLvlAgentCodeIn IN
	(SELECT ec.wAgentCodeIn FROM dbo.eCreditTran ec WHERE ec.wStatus = 'O' AND (ec.wCapitalAmt != 0 or ec.wForeignCapitalAmt !=0))


	DELETE al  FROM #AgentLevel al INNER JOIN 
		(SELECT wAgentCodeIn,MIN(wAgentLevel) AS wAgentLevel FROM #AgentLevel GROUP BY wAgentCodeIn HAVING COUNT(*) >1) dl ON dl.wAgentCodeIn = al.wAgentCodeIn AND dl.wAgentLevel = al.wAgentLevel

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn)
	SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wAgentCodeIn NOT IN
	(SELECT wAgentCodeIn FROM #AgentLevel )

	UPDATE ml SET wLvlAgentCodeIn = tmp.wChangeAgentCodeIn
	FROM #AgentLevel ml  INNER JOIN #ChangeAgentUpLvl tmp ON ml.wLvlAgentCodeIn = tmp.wOrgAgentCodeIn
	--AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn


	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'A', N'AA1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'D', N'AA1')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'W', N'AA1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'B', N'BB1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'C', N'CC31')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'E', N'EE1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'G', N'GG68')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'J', N'JJ1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'K', N'KK222')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'M', N'MM8')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'X', N'XX1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'Y', N'YY95')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'Z', N'ZZ1')


	UPDATE tmp SET wAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentLine tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'
	
	UPDATE tmp SET wLvlAgentCodeIn = cl.wAgentCodeIn
	FROM #AgentLevel tmp

	INNER JOIN 

	(SELECT ma.wLineGrp,ml.wAgentCodeIn,ml.wLvlAgentCodeIn FROM dbo.mAgent ma INNER JOIN  #AgentLevel ml ON ma.wAgentCodein = ml.wAgentCodeIn LEFT JOIN 
	(SELECT al.wAgentCodeIn FROM #AgentLevel al INNER JOIN dbo.eCreditTran ec ON al.wLvlAgentCodeIn = ec.wAgentCodeIn AND ec.wStatus = 'O' AND (ec.wCapitalAmt != 0 or ec.wForeignCapitalAmt !=0)
	 GROUP BY al.wAgentCodeIn

	 )  tm ON ml.wAgentCodeIn = tm.wAgentCodeIn 
	 WHERE 
	 tm.wAgentCodeIn IS NULL) ml ON tmp.wAgentCodeIn  = ml.wAgentCodeIn AND tmp.wLvlAgentCodeIn = ml.wLvlAgentCodeIn 
	 INNER JOIN 
	 #ChangeAgentLine cl ON cl.wAgentLine = ml.wLineGrp 




	------------------------------------------------------------------
	--TEST
	--SET @sDate= '2014-04-04'
	--SET @sYear = '2014'
	--SET @sMonth = '04'
	--

	DECLARE @sYearMth NVARCHAR(6) = @sYear + @sMonth
	

	------------------------------------------------------------------------------------------------------------------------

	--Insert 澳門股東
	;WITH cteCreditTran AS (
		SELECT ec.wAgentCodeIn, MAX(ec.wCurDateTime) AS wCurDateTime,ec.wCurrCode  --, MAX(ec.wUpdDt) AS wUpdDt 
		FROM eCreditTran ec 
		WHERE wCurrCode = 'HKD' AND ec.wCurDateTime <= @sDate
		GROUP BY ec.wAgentCodeIn,ec.wCurrCode
	),cteUsrSMSGroupSet AS( --只需要處理有tick了轉碼及上下數才發
		SELECT wAgentCodeIn
		FROM RollsMary.dbo.eUsrSMSGroupSet
		WHERE wSMSGrp = 'SMS_GRP_ROLLING' AND 
			  wOutputType = 'SMS_UO' AND
			  wStatus = 'A'
		GROUP BY wAgentCodeIn
	)
	INSERT INTO #sSMS
		(wAgentCodeIn,wAgentCode,wTelSMS,wWrittenLang,wMacauShare,wManilaShare,wMacauDailyRolling,wMacauMonthlyRolling,wManilaDailyRolling,wManilaMonthlyRolling)
	SELECT 
		ec.wAgentCodeIn,ma.wAgentCode,ma.wTelSMS_Roll,ma.wWrittenLang, MAX(wCapitalAmt),0,0,0,0,0
	FROM cteCreditTran cct
	INNER JOIN eCreditTran ec ON cct.wAgentCodeIn = ec.wAgentCodeIn AND cct.wCurrCode = ec.wCurrCode AND ec.wCurDateTime = cct.wCurDateTime --AND ec.wUpdDt = cct.wUpdDt
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn
	INNER JOIN cteUsrSMSGroupSet cusgs ON cusgs.wAgentCodeIn = ec.wAgentCodeIn
	WHERE 
		--ec.wStatus = 'O' AND 
		ec.wCurrCode = 'HKD' --AND ec.wCurDateTime <= @sDate
		AND ec.wCapitalAmt <> 0
	GROUP BY ec.wAgentCodeIn,ma.wAgentCode,ma.wTelSMS_Roll,ma.wWrittenLang

	--Insert 馬尼拉股東
	;WITH cteCreditTran AS (
		SELECT ec.wAgentCodeIn, MAX(ec.wCurDateTime) AS wCurDateTime,ec.wCurrCode  --, MAX(ec.wUpdDt) AS wUpdDt 
		FROM eCreditTran ec 
		WHERE wCurrCode = 'HKD' AND ec.wCurDateTime <= @sDate
		GROUP BY ec.wAgentCodeIn,ec.wCurrCode
	),cteUsrSMSGroupSet AS( --只需要處理有tick了轉碼及上下數才發
		SELECT wAgentCodeIn
		FROM RollsMary.dbo.eUsrSMSGroupSet
		WHERE wSMSGrp = 'SMS_GRP_ROLLING' AND 
			  wOutputType = 'SMS_UO' AND
			  wStatus = 'A'
		GROUP BY wAgentCodeIn
	)
	INSERT INTO #sSMS
		(wAgentCodeIn,ma.wAgentCode,wTelSMS,wWrittenLang,wMacauShare,wManilaShare,wMacauDailyRolling,wMacauMonthlyRolling,wManilaDailyRolling,wManilaMonthlyRolling)
	SELECT 
		ec.wAgentCodeIn,ma.wAgentCode,ma.wTelSMS_Roll,ma.wWrittenLang,0,MAX(wForeignCapitalAmt),0,0,0,0
	FROM cteCreditTran cct
	INNER JOIN eCreditTran ec ON cct.wAgentCodeIn = ec.wAgentCodeIn AND cct.wCurrCode = ec.wCurrCode AND ec.wCurDateTime = cct.wCurDateTime --AND ec.wUpdDt = cct.wUpdDt
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
	INNER JOIN cteUsrSMSGroupSet cusgs ON cusgs.wAgentCodeIn = ec.wAgentCodeIn
	LEFT JOIN #sSMS sms ON ec.wAgentCodeIn = sms.wAgentCodeIn
	WHERE 
		--ec.wStatus = 'O' AND 
		ec.wCurrCode = 'CNY'
	AND 
		sms.wAgentCodeIn IS NULL
	AND 
		wForeignCapitalAmt <> 0
	GROUP BY ec.wAgentCodeIn,ma.wAgentCode,ma.wTelSMS_Roll,ma.wWrittenLang

	;WITH cteCreditTran AS (
		SELECT ec.wAgentCodeIn, MAX(ec.wCurDateTime) AS wCurDateTime,ec.wCurrCode 
		FROM eCreditTran ec 
		WHERE wCurrCode = 'HKD' AND ec.wCurDateTime <= @sDate
		GROUP BY ec.wAgentCodeIn,ec.wCurrCode
	)
	UPDATE sms SET 
		wManilaShare = wForeignCapitalAmt
	FROM #sSMS sms INNER JOIN 
	(SELECT 
		ec.wAgentCodeIn,SUM(wForeignCapitalAmt) AS wForeignCapitalAmt
	FROM cteCreditTran cct
	INNER JOIN eCreditTran ec ON cct.wAgentCodeIn = ec.wAgentCodeIn AND cct.wCurrCode = ec.wCurrCode AND ec.wCurDateTime = cct.wCurDateTime
	INNER JOIN #sSMS sms ON ec.wAgentCodeIn = sms.wAgentCodeIn
	WHERE 
		--ec.wStatus = 'O' AND 
		ec.wCurrCode = 'CNY'
	GROUP BY 
		ec.wAgentCodeIn
	HAVING SUM(wForeignCapitalAmt) != 0
	) ec ON ec.wAgentCodeIn = sms.wAgentCodeIn

	
	---------------------------------------------

	UPDATE #sSMS SET 
		wSMSType = 
			CASE WHEN wMacauShare != 0 AND wManilaShare != 0 THEN 'SMS_SHAREROLLING_MIX' ELSE 
				CASE WHEN  wMacauShare != 0 THEN 'SMS_SHAREROLLING_MACAU' ELSE 'SMS_SHAREROLLING_MANILA' END 
			END 
	-- FOR No Muilt Language
	UPDATE #sSMS SET wWrittenLang = 'HKG' 
	--
	--Delete 外線Agent
	DELETE  FROM #sSMS 
	WHERE wAgentCodeIn IN
	(SELECT 
		a.wAgentCodeIn 
	FROM #sSMS a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND wExpireYearMth = '' AND ma.wLineGrp!=''
	WHERE 
		mlg.wCompNo IS NOT NULL
	)	
	-------------------	
		
	/*INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wDailyRollAmt,wMonthlyRollAmt)
		--Gen 當月有 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			wDailyRollAmt = SUM(
							CASE WHEN CONVERT(DATE, rtd.wDate) = CONVERT(DATE, @sDate) THEN 
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END
							ELSE 0 END),
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END)
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sSMS a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sYear
			AND rtd.wMonth = @sMonth
			AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode;*/
	
	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wDailyRollAmt,wMonthlyRollAmt) --計算方法參考：報表-->轉碼報表-->股東轉碼報表
		--Gen 當月有 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			wDailyRollAmt = SUM(
							CASE WHEN CONVERT(DATE, rtd.wDate) = CONVERT(DATE, @sDate) THEN 
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'')IN ('B','BG','BE','BX') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END
							ELSE 0 END),
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','E')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG','BE','BX') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END)
		FROM eRollTran ert WITH (NOLOCK)
		INNER JOIN eRollTranDtl rtd  WITH (NOLOCK)
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc  WITH (NOLOCK)
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sSMS a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sYear
			AND rtd.wMonth = @sMonth
			AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode;
	
	--2019-05-14最新的SMS不會有eTelebetTranInfo_EasyBet的數據了，所以直接Comment
	-- EasyBet Rolling ------------		
      --  INSERT  INTO #Rolling_EasyBet
      --          ( wAgentCodeIn ,
      --            wLocationGrp ,
      --            wCurrCode ,
      --            wDailyRollAmt ,
      --            wMonthlyRollAmt
			   -- )
      --          SELECT --2018-11-24 連下線跟Report不一致,所以更改
				  --    --  ett.wAgentCodeIn ,
					 --   ml.wLvlAgentCodeIn,
      --                  mc.wLocationGrp ,
      --                  ett.wCurrCode ,
      --                  wDailyRollAmt = SUM(CASE WHEN ett.wDate = @sDate
      --                                                AND ett.wRatio = 0 THEN ettieb.wRolling
      --                                           WHEN ett.wDate = @sDate
      --                                                AND ett.wRatio > 0
      --                                                AND ( mc.wLocationGrp = 'philip02'
      --                                                      OR mc.wLocationGrp = 'philip01'
      --                                                    ) THEN ( ettieb.wRolling / 2 )
      --                                           ELSE 0
      --                                      END) ,
      --                  wMonthlyRollAmt = SUM(CASE WHEN ett.wRatio = 0 THEN ettieb.wRolling
      --                                             WHEN ett.wRatio > 0
      --                                                  AND ( mc.wLocationGrp = 'philip02'
      --                                                        OR mc.wLocationGrp = 'philip01'
      --                                                      ) THEN ( ettieb.wRolling / 2 )
      --                                             ELSE 0
      --                                        END)
      --          FROM    dbo.eTelebetTranInfo_EasyBet ettieb WITH ( NOLOCK )
      --                  INNER JOIN dbo.eTelebetTran ett WITH ( NOLOCK ) ON ett.wSessionID = ettieb.wSessionID
      --                  INNER JOIN dbo.mCompany mc WITH ( NOLOCK ) ON mc.wCompNo = ett.wCompNo
      --                  INNER JOIN ( SELECT DISTINCT
      --                                      wAgentCodeIn ,
      --                                      wLvlAgentCodeIn
      --                               FROM   #AgentLevel
      --                             ) ml ON ml.wAgentCodeIn = ett.wAgentCodeIn
      --                  INNER JOIN #sSMS a ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
      --          WHERE   ettieb.wType = 'DAY_END_SETTLE'
      --                  AND ettieb.wDate <= @sDate
      --                  AND ettieb.wYearMth = @sYearMth
      --          GROUP BY --ett.wAgentCodeIn ,
						----2018-11-24 連下線跟Report不一致,所以更改
						--ml.wLvlAgentCodeIn,
      --                  mc.wLocationGrp ,
      --                  ett.wCurrCode;
          
      --  UPDATE  r
      --  SET     r.wDailyRollAmt = r.wDailyRollAmt + eb.wDailyRollAmt ,
      --          r.wMonthlyRollAmt = r.wMonthlyRollAmt + eb.wMonthlyRollAmt
      --  FROM    #Rolling_EasyBet eb
      --          INNER JOIN #Rolling r ON r.wAgentCodeIn = eb.wAgentCodeIn
      --                                   AND r.wLocationGrp = eb.wLocationGrp
      --                                   AND r.wCurrCode = eb.wCurrCode;
	
      --  INSERT  INTO #Rolling
      --          ( wAgentCodeIn ,
      --            wLocationGrp ,
      --            wCurrCode ,
      --            wDailyRollAmt ,
      --            wMonthlyRollAmt
			   -- )
      --          SELECT  eb.wAgentCodeIn ,
      --                  eb.wLocationGrp ,
      --                  eb.wCurrCode ,
      --                  eb.wDailyRollAmt ,
      --                  eb.wMonthlyRollAmt
      --          FROM    #Rolling_EasyBet eb
      --          WHERE   NOT EXISTS ( SELECT *
      --                               FROM   #Rolling r
      --                               WHERE  r.wAgentCodeIn = eb.wAgentCodeIn
      --                                      AND r.wLocationGrp = eb.wLocationGrp
      --                                      AND r.wCurrCode = eb.wCurrCode );

	--------------------------------------------------------------------------------


	--UPDATE 根據身份 Update Rolling 數------------------------------------------------------------------------------------------------------------------
	UPDATE tSMS
	SET 
		wManilaDailyRolling = tManilaFinal.wDailyRolling,
		wManilaMonthlyRolling = tManilaFinal.wMonthlyRolling
	FROM #sSMS  tSMS
	INNER JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRolling),
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currCNY.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('',IIF(@sIsEnable_CompGroup_RollingShare = 'Y','HKD','CNY'),@sYearMth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr 
		WHERE wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' 
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaFinal ON tManilaFinal.wAgentCodeIn = tSMS.wAgentCodeIn
	
	WHERE tSMS.wSMSType = 'SMS_SHAREROLLING_MIX' OR tSMS.wSMSType = 'SMS_SHAREROLLING_MANILA'

	UPDATE tSMS
	SET 
		wMacauDailyRolling = tMacauFinal.wDailyRolling,
		wMacauMonthlyRolling = tMacauFinal.wMonthlyRolling
	FROM #sSMS  tSMS
	INNER JOIN 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRolling),
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauFinal ON tMacauFinal.wAgentCodeIn = tsms.wAgentCodeIn
	
	WHERE tSMS.wSMSType = 'SMS_SHAREROLLING_MIX' OR tSMS.wSMSType = 'SMS_SHAREROLLING_MANILA'

	UPDATE tSMS
	SET 
		wMacauDailyRolling = tMacauFinal.wDailyRolling,
		wMacauMonthlyRolling = tMacauFinal.wMonthlyRolling
	FROM #sSMS  tSMS
	INNER JOIN 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRolling),
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauFinal ON tMacauFinal.wAgentCodeIn = tSMS.wAgentCodeIn
	WHERE tSMS.wSMSType = 'SMS_SHAREROLLING_MACAU' 

	DELETE FROM #sSMS WHERE ISNULL(wMacauDailyRolling,0) = 0  AND ISNULL(wManilaDailyRolling,0) = 0
	------------------------------------------------------------------------------------------------------------------------

	IF @sIsEnable_CompGroup_RollingShare = 'Y'
	BEGIN
		----Update SMS Format------------------------------------------------------------------------------------------
		--GEN SMS
		UPDATE sms
		SET 
			sms.wSMS = ms.wMessage
		FROM #sSMS sms
		INNER JOIN dbo.mSMSLanguage ms
			ON sms.wWrittenLang = ms.wLangCode AND ms.wItemCode = 'SMS_SHAREROLLING_COMPANYGROUP'

		--Update Data to SMS------------------------------
		--Thomas
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wDate>', CONVERT(NVARCHAR, MONTH(@sDate)) + N'月' + CONVERT(NVARCHAR, DAY(@sDate)) + N'日')
		FROM #sSMS sms
	
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wAgentCode>', sms.wAgentCode)
		FROM #sSMS sms
	
		--Update 澳門股本及轉碼數
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wGroupDailyRolling>',  CONVERT(NVARCHAR, FORMAT( (CASE sms.wSMSType WHEN 'SMS_SHAREROLLING_MACAU' THEN ISNULL(sms.wMacauDailyRolling, 0)
																										   WHEN 'SMS_SHAREROLLING_MANILA' THEN ISNULL(sms.wManilaDailyRolling, 0)
																										   WHEN 'SMS_SHAREROLLING_MIX' THEN ISNULL(sms.wMacauDailyRolling, 0) + ISNULL(wManilaDailyRolling,0)
																										   ELSE 0 END) / @sBase, '#,##0.')) )
		FROM #sSMS sms

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wGroupMonthlyRolling>',  CONVERT(NVARCHAR, FORMAT( (CASE sms.wSMSType WHEN 'SMS_SHAREROLLING_MACAU' THEN ISNULL(sms.wMacauMonthlyRolling, 0)
																										   WHEN 'SMS_SHAREROLLING_MANILA' THEN ISNULL(sms.wManilaMonthlyRolling, 0)
																										   WHEN 'SMS_SHAREROLLING_MIX' THEN ISNULL(sms.wMacauMonthlyRolling, 0) + ISNULL(wManilaMonthlyRolling,0)
																										   ELSE 0 END) / (@sBase * 10000), '#,##0.####')) )
		FROM #sSMS sms

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wGroupDailyRollingUnit>',  ms.wMessage )
		FROM #sSMS sms
		INNER JOIN mSMSLanguage ms
			ON ms.wLangCode = 'HKG'
		INNER JOIN mSMSLanguage ms2
			ON ms2.wLangCode = 'HKG'
		WHERE 
			 ms.wItemCode = 'txtTenK'
			AND ms2.wItemCode = 'txtOneHundM'

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wGroupMonthlyRollingUnit>',  ms2.wMessage)
		FROM #sSMS sms
		INNER JOIN mSMSLanguage ms
			ON ms.wLangCode = 'HKG'
		INNER JOIN mSMSLanguage ms2
			ON ms2.wLangCode = 'HKG'
		WHERE 
			 ms.wItemCode = 'txtTenK'
		AND ms2.wItemCode = 'txtOneHundM'

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wGroupShare>',  CONVERT(NVARCHAR, FORMAT((CASE sms.wSMSType WHEN 'SMS_SHAREROLLING_MACAU' THEN ISNULL(sms.wMacauShare, 0)
																								   WHEN 'SMS_SHAREROLLING_MANILA' THEN ISNULL(sms.wManilaShare, 0)
																								   WHEN 'SMS_SHAREROLLING_MIX' THEN ISNULL(sms.wMacauShare, 0) + ISNULL(wManilaShare,0)
																								   ELSE 0 END) / (@sBase * 500), '#,##0.')) )
		FROM #sSMS sms
	
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wGroupMultiple>',  CASE sms.wSMSType WHEN 'SMS_SHAREROLLING_MACAU' THEN (CASE WHEN ROUND(ISNULL(wMacauShare, 0) / (@sBase * 500), 0, 1) = 0 THEN '0' ELSE 
																												CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(sms.wMacauMonthlyRolling, 0) / (@sBase * 500)) / 
																												(ISNULL(wMacauShare, 0) / (@sBase * 500)), 2, 1), '#,##0.##')) END)
																			WHEN 'SMS_SHAREROLLING_MANILA' THEN (CASE WHEN ROUND(ISNULL(wManilaShare, 0) / (@sBase * 500), 0, 1) = 0 THEN '0' ELSE 
																												CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(sms.wManilaMonthlyRolling, 0) / (@sBase * 500)) / 
																												(ISNULL(wManilaShare, 0) / (@sBase * 500)), 2, 1), '#,##0.##')) END)
																			WHEN 'SMS_SHAREROLLING_MIX' THEN (CASE WHEN ROUND((ISNULL(wMacauShare, 0) + ISNULL(wManilaShare,0)) / (@sBase * 500), 0, 1) = 0 THEN '0' ELSE 
																												CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(sms.wMacauMonthlyRolling, 0) + ISNULL(sms.wManilaMonthlyRolling, 0)) / (@sBase * 500)) / 
																												((ISNULL(wMacauShare, 0) + ISNULL(wManilaShare, 0)) / (@sBase * 500)), 2, 1), '#,##0.##')) END)
																			ELSE '0' END)
		FROM #sSMS sms

		--2017-12-8 SMS_SHAREROLLING_MIX,  SMS_SHAREROLLING_MACAU,   SMS_SHAREROLLING_MANILA 這些只是2018年前看到,新的wSMSType為SMS_SHAREROLLING_COMPANYGROUP，即是 轉碼日結(集團)
		UPDATE sms
		SET sms.wSMSType = 'SMS_SHAREROLLING_COMPANYGROUP'
		FROM #sSMS sms 
		------------------------------------------------------------------------------------------------------------------------
		----SEND SMS
	END
	ELSE
	BEGIN
		----Update SMS Format------------------------------------------------------------------------------------------
		--GEN SMS
		UPDATE sms
		SET 
			sms.wSMS = ms.wMessage
		FROM #sSMS sms
		INNER JOIN dbo.mSMSLanguage ms
			ON sms.wWrittenLang = ms.wLangCode AND sms.wSMSType = ms.wItemCode

		--Update Data to SMS------------------------------
		--Thomas
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wDate>', CONVERT(NVARCHAR, MONTH(@sDate)) + N'月' + CONVERT(NVARCHAR, DAY(@sDate)) + N'日')
		FROM #sSMS sms
	
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wAgentCode>', sms.wAgentCode)
		FROM #sSMS sms
	
		--Update 澳門股本及轉碼數
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wMacauDailyRolling>',  CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wMacauDailyRolling, 0) / @sBase, '#,##0.')) )
		FROM #sSMS sms

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wMacauMonthlyRolling>', CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wMacauMonthlyRolling, 0) / (@sBase * 10000), '#,##0.####')) )
		FROM #sSMS sms
	

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wMacauDailyRollingUnit>',  ms.wMessage )
		FROM #sSMS sms
		INNER JOIN mSMSLanguage ms
			ON ms.wLangCode = 'HKG'
		INNER JOIN mSMSLanguage ms2
			ON ms2.wLangCode = 'HKG'
		WHERE 
			 ms.wItemCode = 'txtTenK'
			AND ms2.wItemCode = 'txtOneHundM'

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wMacauMonthlyRollingUnit>',  ms2.wMessage)
		FROM #sSMS sms
		INNER JOIN mSMSLanguage ms
			ON ms.wLangCode = 'HKG'
		INNER JOIN mSMSLanguage ms2
			ON ms2.wLangCode = 'HKG'
		WHERE 
			 ms.wItemCode = 'txtTenK'
		AND ms2.wItemCode = 'txtOneHundM'

	
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wMacauShare>', CONVERT(NVARCHAR, FORMAT(ISNULL(wMacauShare, 0) / (@sBase * 1000), '#,##0.')))
		FROM #sSMS sms
	

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wMacauMultiple>', (CASE WHEN ROUND(ISNULL(wMacauShare, 0) / (@sBase * 1000), 0, 1) = 0 THEN '0' ELSE 
															CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(sms.wMacauMonthlyRolling, 0) / (@sBase * 1000)) / 
																						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 2, 1), '#,##0.##')) END))
		FROM #sSMS sms

			--Update 馬尼拉股本及轉碼數
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wManilaDailyRolling>',  CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wManilaDailyRolling, 0) / @sBase, '#,##0.')))
		FROM #sSMS sms

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wManilaMonthlyRolling>', CONVERT(NVARCHAR, FORMAT(ISNULL(sms.wManilaMonthlyRolling, 0) / (@sBase * 10000), '#,##0.####')))
		FROM #sSMS sms
	

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wManilaDailyRollingUnit>', ms.wMessage)
		FROM #sSMS sms
		INNER JOIN mSMSLanguage ms
			ON ms.wLangCode = 'HKG'
		INNER JOIN mSMSLanguage ms2
			ON ms2.wLangCode = 'HKG'
		WHERE 
			 ms.wItemCode = 'txtTenK'
			AND ms2.wItemCode = 'txtOneHundM'

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wManilaMonthlyRollingUnit>', ms2.wMessage)
		FROM #sSMS sms
		INNER JOIN mSMSLanguage ms
			ON ms.wLangCode = 'HKG'
		INNER JOIN mSMSLanguage ms2
			ON ms2.wLangCode = 'HKG'
		WHERE  ms.wItemCode = 'txtTenK'
		AND ms2.wItemCode = 'txtOneHundM'

	
		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wManilaShare>', CONVERT(NVARCHAR, FORMAT(ISNULL(wManilaShare, 0) / (@sBase * 500), '#,##0.')))
		FROM #sSMS sms
	

		UPDATE sms
		SET 
			sms.wSMS = REPLACE(wSMS, '<wManilaMultiple>', (CASE WHEN ROUND(ISNULL(wManilaShare, 0) / (@sBase * 500), 0, 1) = 0 THEN '0' ELSE 
																	CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(sms.wManilaMonthlyRolling, 0) / (@sBase * 500)) / 
																	(ISNULL(wManilaShare, 0) / (@sBase * 500)), 2, 1), '#,##0.##')) END))
		FROM #sSMS sms

	
		------------------------------------------------------------------------------------------------------------------------
		----SEND SMS
	END
	
BEGIN TRY
	BEGIN TRAN
	--SELECT * FROM #sSMS
	DECLARE @sUpdateCount AS INT,
		@sCTRowNo AS BIGINT
	DECLARE @sSendDate AS DATETIME = GETDATE();
	DECLARE @sBatchNo AS NVARCHAR(20) = FORMAT(@sSendDate, 'yyyyMMddHHmmssfff')

	SELECT @sUpdateCount = COUNT(*)
	FROM #sSMS
	
	EXEC dbo.spaGetRowID 10,
		'eSMS',
		@sUpdateCount,
		@sCTRowNo OUTPUT

	SET @sCTRowNo = @sCTRowNo - @sUpdateCount
		-------------------
		;

	WITH UpdList
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY wAgentCodeIn
				) AS wRecNum,
			*
		FROM #sSMS
	
		)
	--Insert eSMS
	INSERT INTO eSMS (
		RowID,
		wCompNo,
		wCageCodeIn,
		wDate,
		wCurDateTime,
		wShift,
		wSendGrp,
		wMessage,
		wSendDateTime,
		wType,
		wStatus,
		wUpdBy,
		wUpdDt,
		wIsSentUpLvl,
		wBatchNo,
		wLineGrp
		)
	SELECT u.wRecNum + @sCTRowNo,
		10,
		'1000000001',
		@sSendDate,
		@sSendDate,
		4,
		u.wAgentCodeIn + ';',
		u.wSMS,
		@sSendDate,
		u.wSMSType,
		'Q',
		'1000000001',
		@sSendDate,
		'N',
		@sBatchNo,
		''
	FROM UpdList u



	
	-------------------
	--INSERT eSMSDtl
	EXEC dbo.spaGetRowID 10,
		'eSMSDtl',
		@sUpdateCount,
		@sCTRowNo OUTPUT

	SET @sCTRowNo = @sCTRowNo - @sUpdateCount;

	WITH UpdList
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY u.wAgentCodeIn
				) AS wRecNum,
			e.RowID,
			u.wAgentCodeIn,
			u.wSMSType,
			wTelSMS, --= dbo.fnFormatTelSMS(wTelSMS),
			wWrittenLang
		FROM #sSMS u
		INNER JOIN eSMS e
		ON u.wAgentCodeIn + ';' = e.wSendGrp
			AND e.wType = u.wSMSType
			AND e.wBatchNo = @sBatchNo
	), cteAgentTel AS (
		SELECT u.wAgentCodeIn, STRING_AGG('+'+eust.wDialCode+'-'+eust.wTel , ',') AS wTelSMS 
		FROM #sSMS u
		INNER JOIN dbo.eUsrSMSTel AS eust ON eust.wAgentCodeIn = u.wAgentCodeIn AND eust.wSMSGrp = 'SMS_GRP_ROLLING' AND eust.wStatus = 'A' AND eust.wDialCode <> '86'
		GROUP BY u.wAgentCodeIn
	)
	INSERT INTO eSMSDtl (
		RowID,
		wRefRowID,
		wAgentCodeIn,
		wTel,
		wSendDateTime,
		wStatus,
		wSendSMS,
		wLang
		)
	SELECT u.wRecNum + @sCTRowNo,
		u.RowID,
		u.wAgentCodeIn,
		ISNULL(ct.wTelSMS,''),-- dbo.fnFormatTelSMS(u.wTelSMS),
		@sSendDate,
		'O',
		'Y',
		u.wWrittenLang
	FROM UpdList u
	LEFT JOIN cteAgentTel ct ON ct.wAgentCodeIn = u.wAgentCodeIn
			-------------------
	
	EXEC dbo.spaGetRowID 10,
		'eSMSMessage',
		@sUpdateCount,
		@sCTRowNo OUTPUT

	SET @sCTRowNo = @sCTRowNo - @sUpdateCount;
	;

	WITH UpdList
	AS (
		SELECT ROW_NUMBER() OVER (
				ORDER BY u.wAgentCodeIn
				) AS wRecNum,
			e.wMessage,e.RowID,esmsd.wLang
		FROM #sSMS u
		INNER JOIN eSMS e
		ON u.wAgentCodeIn + ';' = e.wSendGrp
			AND e.wType = u.wSMSType
			AND e.wBatchNo = @sBatchNo
		INNER JOIN dbo.eSMSDtl esmsd ON e.RowID = esmsd.wRefRowID
		
		)

	INSERT INTO dbo.eSMSMessage
	        ( RowID, wRefRowID, wLang, wMessage )

	SELECT u.wRecNum + @sCTRowNo,
		RowID,
		wLang,
		wMessage
	FROM UpdList u
			
	EXEC dbo.spaGetRowID 10, 'eAPILog', @sUpdateCount, @sCTRowNo OUTPUT
	SET @sCTRowNo = @sCTRowNo - @sUpdateCount
	
	;WITH UpdList AS (
		SELECT ROW_NUMBER() OVER (ORDER BY wAgentCodeIn) AS wRecNum, wAgentCodeIn,wSMSType,wSMS,wTelSMS
		FROM #sSMS
		WHERE  ISNULL(wSMS,'') !=''
	)
	INSERT INTO RollsMary_Sync.dbo.eAPILog(RowID,wCurDateTime,wApiName,wQueryStr,wPostData,wTranType,wSrc,wResponse,wReferRID,wStatus,wUpdDt)
		SELECT	u.wRecNum + @sCTRowNo,
				@sSendDate,'sms',
				@sSMSURL,
				'type=1&returnMode=1&username=' + @sUsrID + '&password=' + @sUsrPw + '&company=0&number=' + u.wTelSMS/*dbo.fnFormatTelSMS(u.wTelSMS)*/ +'&content=' + u.wSMS + '&roomId=101&FromSQL=1',
				'O' ,
				'Rollex',
				'',
				ed.RowID,
				'O',
				@sSendDate 
		FROM UpdList u 		
		INNER JOIN
			eSMS e ON u.wAgentCodeIn + ';'  = e.wSendGrp and e.wType = u.wSMSType and e.wBatchNo = @sBatchNo
		INNER JOIN
			eSMSDtl ed on e.rowID = ed.wRefRowID

	COMMIT
	END TRY
BEGIN CATCH 
	    
	DECLARE @sA NVARCHAR(50);
	SET @sA = CAST(@@trancount AS NVARCHAR(10)) + ':' + CAST(XACT_STATE() AS NVARCHAR(10));
	IF XACT_STATE() != 0 AND @@trancount > 0 BEGIN
        ROLLBACK TRANSACTION;
	END

	DECLARE @vLogInfo NVARCHAR(MAX), @sProc NVARCHAR(100)
	DECLARE @sRtnCodeLog INT;
	DECLARE @sErrMessageLog NVARCHAR(MAX)
	SET @vLogInfo = N'<SessionInfo: Daily Expense SMS>' +ERROR_MESSAGE()
    SELECT @sProc = OBJECT_NAME(@@PROCID)
			
	EXEC spa.WriteErrorLog 0, 0, @sProc, @vLogInfo  , @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
	--SET @pErrMessage += 'LOG: ' + CAST(@sRtnCodeLog AS NVARCHAR(5)) + @sErrMessageLog
    
END CATCH	
--	SELECT * FROM #sSMS
	


/* remark for Send Email
	DECLARE @sEmail nvarchar(max)
	SET @sEmail = ISNULL((SELECT wTel +CHAR(13) + CHAR(10) + CHAR(13) + CHAR(10) From
								(Select Bl2.wSMS as wTel
									FROM #sSMS Bl2
									
								) as tel
								GROUP BY tel.wTel
								ORDER BY tel.wTel
								FOR XML PATH('')), '')
SET @sEmail = REPLACE(@sEmail,'&#x0D;','')
EXEC msdb.dbo.sp_send_dbmail 'SUNCITY', @recipients='jay@alliance.hk',
			@subject = 'Daily Expense Rolling',
			@body = @sEmail,
			@body_format = 'TEXT' ;

			SELECT * FROM #sSMS
			
	IF OBJECT_ID('tempdb..#sSMS') IS NOT NULL
		DROP TABLE #sSMS
	IF OBJECT_ID('tempdb..#Rolling') IS NOT NULL
		DROP TABLE #Rolling
		--*/

	IF OBJECT_ID('tempdb..#sSMS') IS NOT NULL
		DROP TABLE #sSMS
	IF OBJECT_ID('tempdb..#Rolling') IS NOT NULL
		DROP TABLE #Rolling
	IF OBJECT_ID('tempdb..#AgentLevel') IS NOT NULL
		DROP TABLE #AgentLevel
	IF OBJECT_ID('tempdb..#ChangeAgentUpLvl') IS NOT NULL
		DROP TABLE #ChangeAgentUpLvl
	IF OBJECT_ID('tempdb..#ChangeAgentLine') IS NOT NULL
		DROP TABLE #ChangeAgentLine
    --IF OBJECT_ID('tempdb..#Rolling_EasyBet') IS NOT NULL
    --    DROP TABLE #Rolling_EasyBet;
END



GO
