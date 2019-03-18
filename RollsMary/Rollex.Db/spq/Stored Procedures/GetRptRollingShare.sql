
CREATE PROCEDURE [spq].[GetRptRollingShare]
	/*
		版面:報表-->轉碼報表-->股東轉碼報表
		exec spq.GetRptRollingShare '2015-10-31',''
	*/
	@pDate AS DATETIME,
	@pLineGrp AS NVARCHAR(10) --2017-05-16 R#30577 加上wLineGrp處理
AS
BEGIN
	SET NOCOUNT ON
	SET XACT_ABORT ON
	DECLARE @sDate AS DATETIME = @pDate
	--DECLARE @sDate	AS DATETIME = '2015-06-10'
	DECLARE @sYear AS NVARCHAR(4)
	DECLARE @sMonth AS NVARCHAR(2)
	DECLARE @sLstYear AS NVARCHAR(4)
	DECLARE @sLstMonth AS NVARCHAR(2)
	DECLARE @sLstTwoYear AS NVARCHAR(4)
	DECLARE @sLstTwoMonth AS NVARCHAR(2)
	DECLARE @sLstPrvYear AS NVARCHAR(4)
	DECLARE @sLstPrvMonth AS NVARCHAR(2)
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sDefaultMainCageCodeIn varchar(14)
	DECLARE @sBase INT = 10000
	DECLARE @sLocationGrp NVARCHAR(15) = 'mac01'
	DECLARE @sMaxManliaRolling AS NUMERIC(22,4) = 30000000
	
	-------------------------------------------------------------------------------
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp)
	Select @sDefaultMainCageCodeIn = wCageCodeIn from mCage Where wCompNo = @sDefaultMainCompNo AND wCageCode ='001'
	------------------------------------------------------------------------------------------------------------------------
	SELECT @sYear = wYear,
		@sMonth = wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
		AND wCageCodeIn = @sDefaultMainCageCodeIn
		AND wStartDate <= CONVERT(DATE,@sDate)
		AND wEndDate >= CONVERT(DATE,@sDate)
	
	SET @sLstMonth =  @sMonth  - 1
	SET @sLstYear =  @sYear

	IF (@sLstMonth = 0) BEGIN 
		SET @sLstMonth =  '12'
		SET @sLstYear = @sLstYear - 1
	END 

	SET @sLstMonth =  RIGHT('0' + CAST(@sLstMonth AS VARCHAR(2)),2)

	SET @sLstTwoMonth =  @sLstMonth  - 1
	SET @sLstTwoYear =  @sLstYear

	IF (@sLstTwoMonth = 0) BEGIN 
		SET @sLstTwoMonth =  '12'
		SET @sLstTwoYear = @sLstYear - 1
	END 

	SET @sLstTwoMonth =  right('0' + CAST(@sLstTwoMonth AS VARCHAR(2)),2)
	
	SET @sLstPrvYear = CAST(YEAR(DATEADD(YEAR,-1,LEFT(@sYear + @sMonth, 4) + '-' + RIGHT(@sYear + @sMonth, 2) + '-01')) AS VARCHAR(4))
	SET @sLstPrvMonth =  CAST(right('0'+ CAST(MONTH(DATEADD(MONTH,1,LEFT(@sYear + @sMonth, 4) + '-' + RIGHT(@sYear + @sMonth, 2) + '-01')) AS VARCHAR(2)),2)AS VARCHAR(2))


	/*
	-- For edmx
	DECLARE @taRtnLst TABLE
    (
    	wAgentCodeIn VARCHAR(14),
		wShareGrp NVARCHAR(10),
		wAgentNo NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wMacauShare NUMERIC(18,4),
		wManilaShare NUMERIC(18,4),
		wShareType NVARCHAR(10), -- MACAU = 澳門股東 MANLIA = 馬尼拉股東 Mix = 雙重股東
		wMacauDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wExtDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthMultiple VARCHAR(20) ,
		wMacauMthRanking INT,

		wMacauLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstMthMultiple VARCHAR(20),
		wMacauLstMthRanking INT,

		wMacauLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstTwoMthMultiple VARCHAR(20),
		wMacauLstTwoMthRanking INT,
		
		wMacauLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstYearMthMultiple VARCHAR(20),
		wMacauLstYearMthRanking INT,

		--如果是澳門股東身份 包括 澳門A數+韓國A數+墨爾本A數+卡卡灣A數+(卡卡灣B數/2)+馬尼拉A數+(馬尼拉B數/2)
		--如果是雙重股東身份 包括 澳門A數+韓國A數+墨爾本A數
		--(全部變為港幣轉碼)

		wManilaDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthMultiple VARCHAR(20),
		wManilaMthRanking INT,

		wManilaLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstMthRanking INT,

		wManilaLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstTwoMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstTwoMthRanking INT,

		wManilaLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstYearMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstYearMthRanking INT,

		--只會在馬尼拉身份包括 馬尼拉A數+(馬尼拉B數/2)+卡卡灣A數+(卡卡灣B數/2)
		--(全部變為人民幣轉碼)
		wDefCurrCode VARCHAR(3) DEFAULT 'CNY',
		wLineGrp NVARCHAR(10) DEFAULT ''
    )

	select * from @taRtnLst					
	return;
	--*/

	------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sRtnLst (
		wAgentCodeIn VARCHAR(14) PRIMARY KEY,
		wShareGrp NVARCHAR(10),
		wAgentNo NVARCHAR(20),
		wAgentCName NVARCHAR(30),
		wMacauShare NUMERIC(18,4),
		wMacauShareYearMth VARCHAR(6),
		wMacauShareMth INT,
		wManilaShare NUMERIC(18,4),
		wManilaShareYearMth VARCHAR(6),
		wManilaShareMth INT,
		wShareType NVARCHAR(10), -- MACAU = 澳門股東 MANLIA = 馬尼拉股東 Mix = 雙重股東
		wMacauDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wExtDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauMthMultiple VARCHAR(20) ,
		wMacauMthRanking INT,

		wMacauLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstMthMultiple VARCHAR(20),
		wMacauLstMthRanking INT,

		wMacauLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstTwoMthMultiple VARCHAR(20),
		wMacauLstTwoMthRanking INT,

		wMacauLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wExtLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wImportLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wMacauLstYearMthMultiple VARCHAR(20),
		wMacauLstYearMthRanking INT,
		
		--如果是澳門股東身份 包括 澳門A數+韓國A數+墨爾本A數+卡卡灣A數+(卡卡灣B數/2)+馬尼拉A數+(馬尼拉B數/2)
		--如果是雙重股東身份 包括 澳門A數+韓國A數+墨爾本A數
		--(全部變為港幣轉碼)

		wManilaDailyRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaMthMultiple VARCHAR(20),
		wManilaMthRanking INT,

		wManilaLstMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstMthRanking INT,

		wManilaLstTwoMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstTwoMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstTwoMthRanking INT,

		wManilaLstYearMthRolling NUMERIC(22, 4) DEFAULT 0,
		wManilaLstYearMthMultiple VARCHAR(20) DEFAULT 0,
		wManilaLstYearMthRanking INT,

		--只會在馬尼拉身份包括 馬尼拉A數+(馬尼拉B數/2)+卡卡灣A數+(卡卡灣B數/2)
		--(全部變為人民幣轉碼)
		wDefCurrCode VARCHAR(3) DEFAULT 'CNY',
		wLineGrp NVARCHAR(10) DEFAULT ''
		)

	CREATE TABLE #Rolling(
		wAgentCodeIn  VARCHAR(14),
		wLocationGrp  NVARCHAR(15),
		wCurrCode  CHAR(3),
		wDailyRollAmt  NUMERIC(22,4),
		wMonthlyRollAmt  NUMERIC(22,4),
		wYearMth NVARCHAR(6)
	)
	  CREATE CLUSTERED INDEX idx_tmp_taRolling ON #Rolling(wAgentCodeIn)

	CREATE TABLE #AgentLevel(
		wAgentCodeIn	VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT 
	)
	  CREATE CLUSTERED INDEX idx_tmp_taAgentLevel ON #AgentLevel(wAgentCodeIn)

	CREATE TABLE #MacauAgentLevel(
		wAgentCodeIn	VARCHAR(14),
		wLvlAgentCodeIn VARCHAR(14),
		wAgentLevel INT 
	)
	  CREATE CLUSTERED INDEX idx_tmp_taMacauAgentLevel ON #MacauAgentLevel(wAgentCodeIn)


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


	
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'A', N'AA1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'D', N'AA1')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'W', N'AA1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'B', N'BB1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'C', N'CC31')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'E', N'EE1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'I', N'I')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'G', N'GG68')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'J', N'J')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'K', N'KK222')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'M', N'MM8')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'X', N'XX1')
	INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'Y', N'YY95')
	--INSERT INTO  #ChangeAgentLine(wAgentLine,wAgentCode_Old) VALUES  ( 'Z', N'ZZ1')


	UPDATE tmp SET wAgentCodeIn = ma.wAgentCodeIn
	FROM #ChangeAgentLine tmp INNER JOIN dbo.mAgent ma ON ma.wAgentCode_Old = tmp.wAgentCode_Old
	WHERE ma.wType = 'AGENT' AND ma.wStatus != 'T'


	;WITH cteCreditDtl AS
	(
	   SELECT RowID,
			 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn ORDER BY wCreateDate DESC, wCurDateTime DESC) AS rn
	   FROM eCreditTran
	   WHERE CONVERT(DATE,wCreateDate) <= @pDate  And  wCurrCode = 'HKD'
	)
	
		SELECT  cd.RowID,wAgentCodeIn
		INTO #MacauShare
		FROM cteCreditDtl cd
		INNER JOIN eCreditTran ct ON cd.RowID = ct.RowID
		WHERE rn = 1
		 AND wCapitalAmt != 0

	;WITH cteCreditDtl AS
	(
	   SELECT RowID,
			 ROW_NUMBER() OVER (PARTITION BY wAgentCodeIn ORDER BY wCreateDate DESC, wCurDateTime DESC) AS rn
	   FROM eCreditTran
	   WHERE CONVERT(DATE,wCreateDate) <= @pDate  And  wCurrCode = 'CNY' 
	)
	
		SELECT  cd.RowID,wAgentCodeIn
		INTO #ManilaShare
		FROM cteCreditDtl cd
		INNER JOIN eCreditTran ct ON cd.RowID = ct.RowID
		WHERE rn = 1
		AND wForeignCapitalAmt != 0
	

	-------------------------------------#AgentLevel 搵番 澳門股東 及馬尼拉股東的下線 一線股東不會包含二次股東的Agnet

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND ( wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #ManilaShare) OR wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #MacauShare))
	


	DELETE al  FROM #AgentLevel al INNER JOIN 
		(SELECT wAgentCodeIn,MIN(wAgentLevel) AS wAgentLevel FROM #AgentLevel GROUP BY wAgentCodeIn HAVING COUNT(*) >1) dl ON dl.wAgentCodeIn = al.wAgentCodeIn AND dl.wAgentLevel = al.wAgentLevel

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn)
	SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE 
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wAgentCodeIn NOT IN
	(SELECT wAgentCodeIn FROM #AgentLevel )

	UPDATE ml SET wLvlAgentCodeIn = tmp.wChangeAgentCodeIn
	FROM #AgentLevel ml  INNER JOIN #ChangeAgentUpLvl tmp ON ml.wLvlAgentCodeIn = tmp.wOrgAgentCodeIn
	--AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn


	
	UPDATE tmp SET wLvlAgentCodeIn = cl.wAgentCodeIn
	FROM #AgentLevel tmp

	INNER JOIN 

	(SELECT ma.wLineGrp,ml.wAgentCodeIn,ml.wLvlAgentCodeIn FROM dbo.mAgent ma INNER JOIN  #AgentLevel ml ON ma.wAgentCodein = ml.wAgentCodeIn LEFT JOIN 
	(SELECT al.wAgentCodeIn FROM #AgentLevel al  WHERE ( wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #ManilaShare) OR wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #MacauShare))
	 GROUP BY al.wAgentCodeIn

	 )  tm ON ml.wAgentCodeIn = tm.wAgentCodeIn 
	 WHERE 
	 tm.wAgentCodeIn IS NULL) ml ON tmp.wAgentCodeIn  = ml.wAgentCodeIn AND tmp.wLvlAgentCodeIn = ml.wLvlAgentCodeIn 
	 INNER JOIN 
	 #ChangeAgentLine cl ON cl.wAgentLine = ml.wLineGrp 


	 ---------------------------------------------------------------------------------------------------------------
	 

	 -------------------------------------#AgentLevel 搵番 澳門股東的下線 一線股東不會包含二次股東的Agnet 如果是馬尼拉股東的非馬尼拉的轉碼會歸番澳門股東

	INSERT INTO #MacauAgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wLvlAgentCodeIn IN
	(SELECT wAgentCodeIn FROM #MacauShare)


	DELETE al  FROM #MacauAgentLevel al INNER JOIN 
		(SELECT wAgentCodeIn,MIN(wAgentLevel) AS wAgentLevel FROM #MacauAgentLevel GROUP BY wAgentCodeIn HAVING COUNT(*) >1) dl ON dl.wAgentCodeIn = al.wAgentCodeIn AND dl.wAgentLevel = al.wAgentLevel

	INSERT INTO #MacauAgentLevel (wAgentCodeIn,wLvlAgentCodeIn)
	SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wAgentCodeIn NOT IN
	(SELECT wAgentCodeIn FROM #MacauAgentLevel )

	UPDATE ml SET wLvlAgentCodeIn = tmp.wChangeAgentCodeIn
	FROM #MacauAgentLevel ml  INNER JOIN #ChangeAgentUpLvl tmp ON ml.wLvlAgentCodeIn = tmp.wOrgAgentCodeIn
	--AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn


	
	UPDATE tmp SET wLvlAgentCodeIn = cl.wAgentCodeIn
	FROM #MacauAgentLevel tmp

	INNER JOIN 

	(SELECT ma.wLineGrp,ml.wAgentCodeIn,ml.wLvlAgentCodeIn FROM dbo.mAgent ma INNER JOIN  #MacauAgentLevel ml ON ma.wAgentCodein = ml.wAgentCodeIn LEFT JOIN 
	(SELECT al.wAgentCodeIn FROM #MacauAgentLevel al WHERE  al.wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #MacauShare)
	 GROUP BY al.wAgentCodeIn

	 )  tm ON ml.wAgentCodeIn = tm.wAgentCodeIn 
	 WHERE 
	 tm.wAgentCodeIn IS NULL) ml ON tmp.wAgentCodeIn  = ml.wAgentCodeIn AND tmp.wLvlAgentCodeIn = ml.wLvlAgentCodeIn 
	 INNER JOIN 
	 #ChangeAgentLine cl ON cl.wAgentLine = ml.wLineGrp 


	 ---------------------------------------------------------------------------------------------------------------



	 


	------------------------------------------------------------------
	--TEST
	--SET @sDate= '2014-04-04'
	--SET @sYear = '2014'
	--SET @sMonth = '04'
	--

	DECLARE @sYearMth NVARCHAR(6) = @sYear + @sMonth
	
	
	------------------------------------------------------------------------------------------------------------------------

	

	
	
	--Insert 澳門股東
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wMacauShare,wManilaShare)
	SELECT 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName, SUM(wCapitalAmt),0
	FROM eCreditTran ec
		INNER JOIN #MacauShare cct ON cct.RowID = ec.RowID
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
	WHERE 
	--	CONVERT(DATE,ec.wCreateDate) <= @pDate And  wCurrCode = 'HKD'
	--AA9999 不顯示
	--AND 
		ma.wStatus != 'T' AND ma.wAgentCodeIn != '1000031235'
	GROUP BY 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName
	HAVING SUM(wCapitalAmt) != 0


	--Insert 馬尼拉股東
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wMacauShare,wManilaShare)
	SELECT 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName,0,SUM(wForeignCapitalAmt)
	FROM eCreditTran ec
		INNER JOIN #ManilaShare cct ON cct.RowID = ec.RowID
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
		LEFT JOIN #sRtnLst rtl ON ec.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE 
	--	CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate) 
	--AND wCurrCode = 'CNY'
	--AND 
		rtl.wAgentCodeIn IS NULL
     --AA9999 不顯示
	AND ma.wStatus != 'T' AND ma.wAgentCodeIn != '1000031235'
	GROUP BY
		 ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentCode,wCName
	HAVING SUM(wForeignCapitalAmt) != 0


	UPDATE rtl SET 
		wManilaShare = wForeignCapitalAmt
	FROM #sRtnLst rtl INNER JOIN 
	(SELECT 
		ec.wAgentCodeIn,SUM(wForeignCapitalAmt) AS wForeignCapitalAmt
	FROM 
		eCreditTran ec
		INNER JOIN #ManilaShare cct ON cct.RowID = ec.RowID
		INNER JOIN #sRtnLst rtl ON ec.wAgentCodeIn = rtl.wAgentCodeIn
	--WHERE 
	-- CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate) 
	--AND wCurrCode = 'CNY'
	
	GROUP BY 
		ec.wAgentCodeIn
	HAVING SUM(wForeignCapitalAmt) != 0
	) ec ON ec.wAgentCodeIn = rtl.wAgentCodeIn

	
	---------------------------------------------

	UPDATE #sRtnLst SET 
		wShareType = 
			CASE WHEN wMacauShare != 0 AND wManilaShare != 0 THEN 'MIX' ELSE 
				CASE WHEN  wMacauShare != 0 THEN 'MACAU' ELSE 'MANLIA' END 
			END 
	WHERE wLineGrp = ''
	
	--
	--Delete 外線Agent
	DELETE  FROM #sRtnLst 
	WHERE wAgentCodeIn IN
	(SELECT 
		a.wAgentCodeIn 
	FROM #sRtnLst a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND 
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	
	 AND ma.wLineGrp!=''
	 AND ma.wStatus != 'T'
	WHERE 
		mlg.wCompNo IS NOT NULL
		AND mlg.wCageCodeIn IS NOT NULL
	)	

	DELETE  FROM #AgentLevel 
	WHERE wAgentCodeIn IN
	(SELECT 
		a.wAgentCodeIn 
	FROM #AgentLevel a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND 
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	
	 AND ma.wLineGrp!=''
	 AND ma.wStatus != 'T'
	WHERE 
		mlg.wCompNo IS NOT NULL
		AND mlg.wCageCodeIn IS NOT NULL
	)	

	

	----------加外線團
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wLineGrp,wShareType)
	SELECT 
		ma.wAgentCodeIn,ma.wAgentCode_Old,ma.wAgentNo,wCName,wLineGrp,'OTHER'
	FROM 
		 dbo.mAgent ma 
	WHERE 
		wAgentCode IN (SELECT wLineGrp FROM dbo.mCompanyLineGrp mlg WHERE  (
		wEffectYearMth <= @sYear + @sMonth
		AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
		)
	
	 AND ma.wLineGrp!='')
	AND ma.wStatus != 'T'
	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wLineGrp != '')
	AND wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #AgentLevel)

	-------------------	


	----------加雜線
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wAgentCName,wLineGrp,wShareType)
	SELECT 
		ma.wAgentCodeIn,CASE WHEN ma.wAgentCode_Old = '' THEN wAgentNo ELSE ma.wAgentCode_Old END ,ma.wAgentNo,wCName,CASE WHEN ma.wAgentCode_Old = '' THEN wAgentNo ELSE ma.wAgentCode_Old END ,'OTHERMIX'
	FROM 
		 dbo.mAgent ma 
	WHERE 
	(	wAgentCode IN ('E','I','O','TT','WW','X','Z','J','SS','LL')
	OR 
		wAgentCode_Src  IN ('E','I','O','TT','WW','X','Z','J','SS','LL') 
	OR 
		wAgentNo  IN ('E','I','O','TT','WW','X','Z','J','SS','LL') 
	OR 
		wAgentCode_Old  IN ('E','I','O','TT','WW','X','Z','J','SS','LL')
	) AND wStatus != 'T'

	
	DELETE  FROM #AgentLevel 
	WHERE wAgentCodeIn IN(
	SELECT wAgentCodeIn FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wLineGrp != '' AND wShareType = 'OTHERMIX')
	)
	 AND wAgentCodeIn NOT IN ( SELECT er.wAgentCodeIn FROM #AgentLevel er INNER JOIN #sRtnLst rl ON er.wlvlAgentCodeIn =rl.wAgentCodeIn WHERE wLineGrp ='')


	 

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wLineGrp != '' AND wShareType = 'OTHERMIX')
	AND wAgentCodeIn NOT IN (SELECT wAgentCodeIn FROM #AgentLevel)


	DELETE  FROM #AgentLevel 
	WHERE wAgentCodeIn IN(
	SELECT wAgentCodeIn FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

	AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareGrp = 'JO')
	)
	


	 

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE  
	(
		wEffectYearMth <= @sYear + @sMonth
	AND (
			wExpireYearMth = ''
		OR wExpireYearMth >= @sYear + @sMonth
		)
	)

		AND wLvlAgentCodeIn IN (SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareGrp = 'JO')
	
	--Get 澳門開股日期
		-- 找現有股東
	declare @sCurrCode varchar(3)
	set @sCurrCode ='HKD'
	;with cteActiveShare as (
	SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareType = 'MACAU' OR wShareType = 'Mix'
	)
	-- History中, 曾經是退了股
	, cteBeginIsNotShare as(
	   SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	 FROM 
	  dbo.eCreditTran with (nolock)
	 WHERE 
	  wCapitalAmt=0
	  and wStatus='C'
	  and wCurrCode=@sCurrCode
	  and wAgentCodeIn in (Select wAgentCodeIn from cteActiveShare)
	 group by wAgentCodeIn 
	), 
	   -- History 一直已是股東,從來未退過股
	 cteNonZeroTran as(
	 SELECT wAgentCodeIn, min(wCurDateTime) as wCurDateTime
	  FROM 
	   dbo.eCreditTran with (nolock)
	  WHERE 
	   --wAgentCodeIn = '7000029954' and 
	   wCapitalAmt>0
	   and wCurrCode=@sCurrCode
	   and wAgentCodeIn not in (Select wAgentCodeIn from cteBeginIsNotShare)
	   and wAgentCodeIn in     (Select wAgentCodeIn from cteActiveShare)
	   AND wCurDateTime <= @pDate
	 group by wAgentCodeIn 
  
	),
	 cteLastZeroTran as(
	 SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	  FROM 
	   dbo.eCreditTran with (nolock)
	  WHERE 
	   wCurrCode=@sCurrCode
	   and wAgentCodeIn  in (Select wAgentCodeIn from cteActiveShare)
	   and wCapitalAmt=0
	   AND wCurDateTime <= @pDate
	  group by wAgentCodeIn 
	),
	cteNextZeroTran as (
	 SELECT e.wAgentCodeIn, min(e.wCurDateTime) as wCurDateTime
	 FROM dbo.eCreditTran e with (nolock)
	 inner join cteLastZeroTran z on z.wAgentCodeIn =e.wAgentCodeIn
	 where wCurrCode=@sCurrCode
		and e.wCurDateTime>z.wCurDateTime   
		AND e.wCurDateTime <= @pDate  
	 group by e.wAgentCodeIn
	),
	cteAgent AS (
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2)) AS wYearMth from cteNextZeroTran
		union all
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2))  AS wYearMth from cteNonZeroTran
	--ORDER by wAgentCodeIn
	)
	UPDATE rt SET wMacauShareYearMth = ca.wYearMth
	FROM #sRtnLst rt INNER JOIN cteAgent ca ON ca.wAgentCodeIn = rt.wAgentCodeIn 


	--Get 馬尼拉開股日期
		-- 找現有股東
	--DECLARE @sCurrCode varchar(3)
	set @sCurrCode ='CNY'
	;with cteActiveShare as (
	SELECT wAgentCodeIn FROM #sRtnLst WHERE wShareType = 'MANLIA' OR wShareType = 'Mix'
	)
	-- History中, 曾經是退了股
	, cteBeginIsNotShare as(
	   SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	 FROM 
	  dbo.eCreditTran with (nolock)
	 WHERE 
	  wForeignCapitalAmt=0
	  and wStatus='C'
	  and wCurrCode=@sCurrCode
	  and wAgentCodeIn in (Select wAgentCodeIn from cteActiveShare)
	 group by wAgentCodeIn 
	), 
	   -- History 一直已是股東,從來未退過股
	 cteNonZeroTran as(
	 SELECT wAgentCodeIn, min(wCurDateTime) as wCurDateTime
	  FROM 
	   dbo.eCreditTran with (nolock)
	  WHERE 
	   --wAgentCodeIn = '7000029954' and 
	   wForeignCapitalAmt>0
	   and wCurrCode=@sCurrCode
	   and wAgentCodeIn not in (Select wAgentCodeIn from cteBeginIsNotShare)
	   and wAgentCodeIn in     (Select wAgentCodeIn from cteActiveShare)
	   AND wCurDateTime <= @pDate
	 group by wAgentCodeIn 
  
	),
	 cteLastZeroTran as(
	 SELECT wAgentCodeIn, max(wCurDateTime) as wCurDateTime
	  FROM 
	   dbo.eCreditTran with (nolock)
	  WHERE 
	   wCurrCode=@sCurrCode
	   and wAgentCodeIn  in (Select wAgentCodeIn from cteActiveShare)
	   and wForeignCapitalAmt=0
	   AND wCurDateTime <= @pDate
	  group by wAgentCodeIn 
	),
	cteNextZeroTran as (
	 SELECT e.wAgentCodeIn, min(e.wCurDateTime) as wCurDateTime
	 FROM dbo.eCreditTran e with (nolock)
	 inner join cteLastZeroTran z on z.wAgentCodeIn =e.wAgentCodeIn
	 where wCurrCode=@sCurrCode
		and e.wCurDateTime>z.wCurDateTime   
		AND e.wCurDateTime <= @pDate  
	 group by e.wAgentCodeIn
	),
	cteAgent AS (
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2)) AS wYearMth from cteNextZeroTran
		union all
		Select wAgentCodeIn, CAST(YEAR(wCurDateTime) AS VARCHAR(4)) + CAST(right('0'+ CAST(MONTH(wCurDateTime) AS VARCHAR(2)),2) AS VARCHAR(2))  AS wYearMth from cteNonZeroTran
	--ORDER by wAgentCodeIn
	)
	UPDATE rt SET wManilaShareYearMth = ca.wYearMth
	FROM #sRtnLst rt INNER JOIN cteAgent ca ON ca.wAgentCodeIn = rt.wAgentCodeIn 

	UPDATE #sRtnLst SET wManilaShareYearMth = CASE WHEN wManilaShareYearMth <= @sLstPrvYear + @sLstPrvMonth THEN @sLstPrvYear + @sLstPrvMonth ELSE wManilaShareYearMth END,
						wMacauShareYearMth = CASE WHEN wMacauShareYearMth <= @sLstPrvYear + @sLstPrvMonth THEN @sLstPrvYear + @sLstPrvMonth ELSE wMacauShareYearMth END
	

	UPDATE #sRtnLst SET wMacauShareMth = DATEDIFF(MONTH,LEFT(wMacauShareYearMth, 4) + '-' + RIGHT(wMacauShareYearMth, 2) + '-01',LEFT(@sYear +@sMonth, 4) + '-' + RIGHT(@sYear +@sMonth, 2) + '-01') +1 ,
						wManilaShareMth = DATEDIFF(MONTH,LEFT(wManilaShareYearMth, 4) + '-' + RIGHT(wManilaShareYearMth, 2) + '-01',LEFT(@sYear +@sMonth, 4) + '-' + RIGHT(@sYear +@sMonth, 2) + '-01') +1 
	-------------------	
	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wMonthlyRollAmt,wYearMth) 
		--Gen 全年 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','BX')  THEN 
									CASE WHEN wMacauShareYearMth IS NULL OR wManilaShareYearMth IS NULL 
										OR  (wMacauShareYearMth IS NOT NULL AND (mc.wLocationGrp  != 'philip02' AND mc.wLocationGrp  != 'philip01') AND wMacauShareYearMth <= rtd.wYear + rtd.wMonth)
										OR (wManilaShareYearMth IS NOT NULL AND (mc.wLocationGrp  = 'philip02' or mc.wLocationGrp  = 'philip01') AND wManilaShareYearMth <= rtd.wYear + rtd.wMonth)
										 THEN rtd.wRolling * rtd.wFxRateChip ELSE 0 END
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG') THEN 
										--(rtd.wRolling/2) * rtd.wFxRateChip			
										CASE WHEN wMacauShareYearMth IS NULL OR wManilaShareYearMth IS NULL 
										OR  (wMacauShareYearMth IS NOT NULL AND (mc.wLocationGrp  != 'philip02' AND mc.wLocationGrp  != 'philip01') AND wMacauShareYearMth <= rtd.wYear + rtd.wMonth)
										OR (wManilaShareYearMth IS NOT NULL AND (mc.wLocationGrp  = 'philip02' or mc.wLocationGrp  = 'philip01') AND wManilaShareYearMth <= rtd.wYear + rtd.wMonth)
										 THEN rtd.wRolling/2 * rtd.wFxRateChip ELSE 0 END
									ELSE 
										0
									END
								END),''
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear + rtd.wMonth >= @sLstPrvYear + @sLstPrvMonth AND  rtd.wYear + rtd.wMonth <= @sYear +@sMonth AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode


		
	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wMonthlyRollAmt,wYearMth)
		--Gen 前月 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','BX')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END),@sLstYear + @sLstMonth
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sLstYear
			AND rtd.wMonth = @sLstMonth
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode



	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wMonthlyRollAmt,wYearMth)
		--Gen 前兩月有 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','BX')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END),@sLstTwoYear + @sLstTwoMonth
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON cg.wCageCodeIn = rtd.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sLstTwoYear
			AND rtd.wMonth = @sLstTwoMonth
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode

	INSERT INTO #Rolling (wAgentCodeIn,wLocationGrp,wCurrCode,wDailyRollAmt,wMonthlyRollAmt,wYearMth)
		--Gen 當月有 Rolling 數的 Agent
		SELECT wAgentCodeIn = ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode,
			-- 轉碼數只包A 數 除了 馬尼拉會包B數 (B數/2)
			wDailyRollAmt = SUM(
							CASE WHEN CONVERT(DATE, rtd.wDate) = CONVERT(DATE, @sDate) THEN 
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','BX')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'')IN ('B','BG') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END
							ELSE 0 END),
			wMonthlyRollAmt = SUM(
								CASE WHEN  ISNULL(ert.wShowType,'') in ('','BX')  THEN 
									 rtd.wRolling * rtd.wFxRateChip 
								ELSE 
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') IN ('B','BG') THEN 
										(rtd.wRolling/2) * rtd.wFxRateChip			
									ELSE 
										0
									END
								END),@sYear +@sMonth
		FROM eRollTran ert
		INNER JOIN eRollTranDtl rtd
			ON ert.wTranNo = rtd.wTranNo
		INNER JOIN dbo.mCompany mc
			ON rtd.wCompNo = mc.wCompNo
		INNER JOIN dbo.mCage cg
			ON rtd.wCageCodeIn = cg.wCageCodeIn
		INNER JOIN (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #AgentLevel) ml
			ON ml.wAgentCodeIn = rtd.wAgentCodeIn
		INNER JOIN #sRtnLst a
			ON a.wAgentCodeIn = ml.wLvlAgentCodeIn
		WHERE rtd.wYear = @sYear
			AND rtd.wMonth = @sMonth
			AND rtd.wDate <= @sDate
		GROUP BY ml.wLvlAgentCodeIn,
			mc.wLocationGrp,
			ert.wCurrCode
	
	
	--UPDATE 根據身份 Update Rolling 數------------------------------------------------------------------------------------------------------------------
	UPDATE rtl
	SET 
		wManilaDailyRolling = ISNULL(tManilaFinal.wDailyRolling,0),
		wManilaMthRolling = ISNULL(tManilaFinal.wMonthlyRolling,0),
		wManilaLstMthRolling = ISNULL(tManilaLstFinal.wMonthlyRolling,0),
		wManilaLstTwoMthRolling =  ISNULL(tManilaLstTwoFinal.wMonthlyRolling,0),
		wManilaLstYearMthRolling = ISNULL(tManilaYearFinal.wMonthlyRolling,0)/ 12		
	FROM #sRtnLst  rtl
	LEFT JOIN 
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
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','CNY',@sYearMth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr

		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' )
			AND cr.wYearMth = @sYearMth
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaFinal ON tManilaFinal.wAgentCodeIn = rtl.wAgentCodeIn

	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','CNY',@sLstYear + @sLstMonth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr 
		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' ) 
		 AND cr.wYearMth = @sLstYear + @sLstMonth
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaLstFinal ON tManilaLstFinal.wAgentCodeIn = rtl.wAgentCodeIn
	
	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','CNY',@sLstTwoYear + @sLstTwoMonth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr  
		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' )
		AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaLstTwoFinal ON tManilaLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	LEFT JOIN 
	(
	SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currCNY.wFxRate,1)) 
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','CNY',@sYearMth,'','') 
			currCNY ON cr.wCurrCode  =currCNY.wCurr

		WHERE (wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' )
			AND wYearMth = ''
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaYearFinal ON tManilaYearFinal.wAgentCodeIn = rtl.wAgentCodeIn



	WHERE rtl.wShareType = 'MIX' OR rtl.wShareType = 'MANLIA'

	UPDATE rtl
	SET 
		wMacauDailyRolling = ISNULL(tMacauFinal.wDailyRolling,0),
		wMacauMthRolling = ISNULL(tMacauFinal.wMonthlyRolling,0),
		wMacauLstMthRolling = ISNULL(tMacauLstFinal.wMonthlyRolling,0),
		wMacauLstTwoMthRolling =  ISNULL(tMacauLstTwoFinal.wMonthlyRolling,0),
		wMacauLstYearMthRolling =  ISNULL(tMacauYearFinal.wMonthlyRolling,0)/ISNULL(rtl.wMacauShareMth,12)
	FROM #sRtnLst  rtl
	LEFT JOIN 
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
		AND  cr.wYearMth = @sYearMth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauFinal ON tMacauFinal.wAgentCodeIn = rtl.wAgentCodeIn
	
	LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD', @sLstYear + @sLstMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		AND  cr.wYearMth = @sLstYear + @sLstMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauLstFinal ON tMacauLstFinal.wAgentCodeIn = rtl.wAgentCodeIn
	
	LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling) 
	FROM
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD', @sLstTwoYear + @sLstTwoMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr 
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauLstTwoFinal ON tMacauLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	LEFT JOIN
	(SELECT 
		wAgentCodeIn,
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
			AND wYearMth = ''
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauYearFinal ON tMacauYearFinal.wAgentCodeIn = rtl.wAgentCodeIn

	WHERE rtl.wShareType = 'MIX' OR rtl.wShareType = 'MANLIA'

	UPDATE rtl
	SET 
		wMacauDailyRolling = ISNULL(tMacauFinal.wDailyRolling,0),
		wMacauMthRolling = ISNULL(tMacauFinal.wMonthlyRolling,0),
		wMacauLstMthRolling = ISNULL(tMacauLstFinal.wMonthlyRolling,0),
		wMacauLstTwoMthRolling =  ISNULL(tMacauLstTwoFinal.wMonthlyRolling,0),
		wMacauLstYearMthRolling =  ISNULL(tMacauLstYearFinal.wMonthlyRolling,0)/ISNULL(rtl.wManilaShareMth,12)
	FROM #sRtnLst  rtl
	LEFT JOIN 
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
		WHERE  cr.wYearMth = @sYearMth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauFinal ON tMacauFinal.wAgentCodeIn = rtl.wAgentCodeIn

	 LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr 
			WHERE cr.wYearMth = @sLstYear + @sLstMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstFinal ON tMacauLstFinal.wAgentCodeIn = rtl.wAgentCodeIn

	 LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr 
			WHERE cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstTwoFinal ON tMacauLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	 LEFT JOIN 
	(SELECT 
		wAgentCodeIn,
		wMonthlyRolling = SUM(wMonthlyRolling)
	FROM 
	(SELECT 
		wAgentCodeIn,
		wDailyRolling = SUM(wDailyRollAmt * ISNULL(currHKD.wFxRate,1)),
		wMonthlyRolling = SUM(wMonthlyRollAmt * ISNULL(currHKD.wFxRate,1))  
		FROM 
			#Rolling cr LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','') 
			currHKD ON cr.wCurrCode  =currHKD.wCurr
		WHERE wYearMth = ''
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstYearFinal ON tMacauLstYearFinal.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE rtl.wShareType = 'MACAU' OR rtl.wShareType = 'OTHERMIX' OR rtl.wShareType ='OTHER'


	---Update 馬尼拉股東的非馬尼拉的數到澳門股東
	

	UPDATE rtl
	SET 
		wExtDailyRolling =  ISNULL(nManilaRolling.wMacauDailyRolling,0),
		wExtMthRolling =  ISNULL(nManilaRolling.wMacauMonthlyRolling,0),
		wExtLstMthRolling =  ISNULL(nManilaRolling.wMacauLstRolling,0),
		wExtLstTwoMthRolling =  ISNULL(nManilaRolling.wMacauLstTwoMthRolling,0)
	FROM #sRtnLst  rtl 
	INNER JOIN 
	(SELECT wLvlAgentCodeIn AS wAgentCodeIn,SUM(wMacauDailyRolling) AS wMacauDailyRolling,SUM(wMacauMthRolling) AS wMacauMonthlyRolling
			,SUM(wMacauLstMthRolling) AS wMacauLstRolling,SUM(wMacauLstTwoMthRolling) AS wMacauLstTwoMthRolling
	FROM  (SELECT DISTINCT wAgentCodeIn,wLvlAgentCodeIn FROM #MacauAgentLevel)  mmal 
	INNER JOIN  #sRtnLst rtl ON mmal.wAgentCodeIn = rtl.wAgentCodeIn WHERE wShareType = 'MANLIA' GROUP BY mmal.wLvlAgentCodeIn)
	 AS nManilaRolling ON 
	rtl.wAgentCodeIn = nManilaRolling.wAgentCodeIn


	UPDATE rtl
	SET 
		wMacauDailyRolling = wMacauDailyRolling + wExtDailyRolling,
		wMacauMthRolling = wMacauMthRolling + wExtMthRolling,
		wMacauLstMthRolling =  wMacauLstMthRolling +wExtLstMthRolling,
		wMacauLstTwoMthRolling = wMacauLstTwoMthRolling + wExtLstTwoMthRolling
	FROM #sRtnLst  rtl 


	

	--UPDATE rtl 
	--SET	
	--	wImportMthRolling =CASE WHEN rtl.wManilaMthRolling > @sMaxManliaRolling THEN  rtl.wManilaMthRolling ELSE 0 END,
	--	wManilaMthRolling =CASE WHEN rtl.wManilaMthRolling > @sMaxManliaRolling THEN  @sMaxManliaRolling ELSE  rtl.wManilaMthRolling END  
	--FROM #sRtnLst rtl 
	--LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	--WHERE wShareType = 'MIX' AND wLineGrp  = ''

	--UPDATE rtl 
	--SET	
	--	wImportLstMthRolling =CASE WHEN rtl.wManilaLstMthRolling > @sMaxManliaRolling THEN  rtl.wManilaLstMthRolling ELSE 0 END,
	--	wManilaLstMthRolling = CASE WHEN rtl.wManilaLstMthRolling > @sMaxManliaRolling THEN @sMaxManliaRolling ELSE  rtl.wManilaLstMthRolling END  
	--FROM #sRtnLst rtl 
	--LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	--WHERE wShareType = 'MIX' AND wLineGrp  = ''

	--UPDATE rtl 
	--SET	
	--	wImportLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > @sMaxManliaRolling THEN  rtl.wManilaLstTwoMthRolling ELSE 0 END,
	--	wManilaLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > @sMaxManliaRolling THEN @sMaxManliaRolling ELSE  rtl.wManilaLstTwoMthRolling END 
	--FROM #sRtnLst rtl 
	--LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	--WHERE wShareType = 'MIX' AND wLineGrp  = ''

	DECLARE @sMultipleBase INT = 6;

	UPDATE rtl 
	SET	
		wImportMthRolling =CASE WHEN rtl.wManilaMthRolling > wManilaShare * @sMultipleBase THEN  (rtl.wManilaMthRolling - (wManilaShare * @sMultipleBase)) * currHKD.wFxRate ELSE 0 END
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wImportLstMthRolling =CASE WHEN rtl.wManilaLstMthRolling > (wManilaShare * @sMultipleBase) THEN  (rtl.wManilaLstMthRolling -  (wManilaShare * @sMultipleBase)) * currHKD.wFxRate ELSE 0 END
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wImportLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > (wManilaShare * @sMultipleBase) THEN  (rtl.wManilaLstTwoMthRolling -  (wManilaShare * @sMultipleBase)) * currHKD.wFxRate ELSE 0 END
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''


	UPDATE rtl 
	SET	
		wMacauMthMultiple = CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauMthRolling, 0) + ISNULL(rtl.wImportMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 3, 1), '#,##0.##')),
		wMacauLstMthMultiple = CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstMthRolling, 0) + ISNULL(rtl.wImportLstMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 3, 1), '#,##0.##')),
		wMacauLstTwoMthMultiple =CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstTwoMthRolling, 0) + ISNULL(rtl.wImportLstTwoMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 3, 1), '#,##0.##')),
		wMacauLstYearMthMultiple =CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstYearMthRolling, 0) + ISNULL(rtl.wImportLstYearMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 3, 1), '#,##0.##'))
		
	FROM #sRtnLst rtl WHERE wShareType IN ('MACAU','MIX') AND wLineGrp  = ''
	

	UPDATE rtl
	SET 
		wManilaMthMultiple =CONVERT(NVARCHAR,FORMAT(ROUND((ISNULL(rtl.wManilaMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##')),
		wManilaLstMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##') ),
		wManilaLstTwoMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstTwoMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##') ),
		wManilaLstYearMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstYearMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 3, 1), '#,##0.##') )
		
	FROM #sRtnLst rtl WHERE wShareType IN ('MANLIA','MIX') AND wLineGrp  = ''

	;WITH cteManlia AS (
		SELECT wAgentCodeIn,
			(ROW_NUMBER() over (order by wManilaMthRolling DESC )) as wManilaMthRanking,
			(ROW_NUMBER() over (order by wManilaLstMthRolling DESC )) AS wManilaLstMthRanking,
			(ROW_NUMBER() over (order by wManilaLstTwoMthRolling DESC )) AS wManilaLstTwoMthRanking
		FROM #sRtnLst WHERE wShareType IN ('MANLIA','MIX') AND wLineGrp  = ''
	)

	UPDATE rtl SET wManilaMthRanking = cm.wManilaMthRanking,wManilaLstMthRanking = cm.wManilaLstMthRanking,wManilaLstTwoMthRanking = cm.wManilaLstTwoMthRanking
	  FROM #sRtnLst rtl INNER JOIN cteManlia cm ON rtl.wAgentCodeIn = cm.wAgentCodeIn

	;WITH cteMacau AS (
		SELECT wAgentCodeIn,
			(ROW_NUMBER() over (order by (ISNULL(wMacauMthRolling, 0) + ISNULL(wImportMthRolling,0)) DESC )) as wMacauMthRanking,
			(ROW_NUMBER() over (order by (ISNULL(wMacauLstMthRolling, 0) + ISNULL(wImportLstMthRolling,0)) DESC )) AS wMacauLstMthRanking,
			(ROW_NUMBER() over (order by (ISNULL(wMacauLstTwoMthRolling, 0) + ISNULL(wImportLstTwoMthRolling,0)) DESC )) AS wMacauLstTwoMthRanking
	  FROM #sRtnLst WHERE wShareType IN ('MACAU','MIX') AND wLineGrp  = ''
	  )

	  UPDATE rtl SET wMacauMthRanking = cm.wMacauLstMthRanking,wMacauLstMthRanking = cm.wMacauLstMthRanking,wMacauLstTwoMthRanking = cm.wMacauLstTwoMthRanking
	  FROM #sRtnLst rtl INNER JOIN cteMacau cm ON rtl.wAgentCodeIn = cm.wAgentCodeIn

		
	
	SELECT rtn.* 
	FROM #sRtnLst rtn
	LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = rtn.wAgentCodeIn
	WHERE (@pLineGrp = '' OR @pLineGrp IN(ma.wLineGrp,ma.wViewGrp)) --2017-05-16 R#30577 加上wLineGrp處理
	 	
	
		IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst

		IF OBJECT_ID('tempdb..#Rolling') IS NOT NULL
		DROP TABLE #Rolling

		IF OBJECT_ID('tempdb..#AgentLevel') IS NOT NULL
		DROP TABLE #AgentLevel
		
		IF OBJECT_ID('tempdb..#MacauAgentLevel') IS NOT NULL
		DROP TABLE #MacauAgentLevel

		IF OBJECT_ID('tempdb..#ChangeAgentUpLvl') IS NOT NULL
		DROP TABLE #ChangeAgentUpLvl
		
		IF OBJECT_ID('tempdb..#ChangeAgentLine') IS NOT NULL
		DROP TABLE #ChangeAgentLine

		IF OBJECT_ID('tempdb..#ManilaShare') IS NOT NULL
		DROP TABLE #ManilaShare

		IF OBJECT_ID('tempdb..#MacauShare') IS NOT NULL
		DROP TABLE #MacauShare





END