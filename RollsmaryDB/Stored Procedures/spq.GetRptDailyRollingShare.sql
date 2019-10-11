SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetRptDailyRollingShare]
	/*
		exec spq.GetRptDailyRollingShare '2015-06-30'
	*/
	@pDate AS DATETIME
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
	DECLARE @sDefaultMainCompNo INT
	DECLARE @sBase INT = 10000
	DECLARE @sLocationGrp NVARCHAR(15) = 'mac01'
	DECLARE @sMaxManliaRolling AS NUMERIC(22,4) = 30000000
	
	-------------------------------------------------------------------------------
	SET @sDefaultMainCompNo = dbo.fnGetMainCompNo(NULL, @sLocationGrp)
	------------------------------------------------------------------------------------------------------------------------
	SELECT @sYear = wYear,
		@sMonth = wMonth
	FROM mSettlePeriod
	WHERE wCompNo = @sDefaultMainCompNo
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
	
	------------------------------------------------------------------------------------------------------------------------
	CREATE TABLE #sRtnLst (
		wAgentCodeIn VARCHAR(14) PRIMARY KEY,
		wShareGrp NVARCHAR(10),
		wAgentNo NVARCHAR(20),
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


	-------------------------------------#AgentLevel 搵番 澳門股東 及馬尼拉股東的下線 一線股東不會包含二次股東的Agnet

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel)
	SELECT wAgentCodeIn,wLvlAgentCodeIn,wAgentLevel FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wLvlAgentCodeIn IN
	(SELECT ec.wAgentCodeIn FROM dbo.eCreditTran ec WHERE CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate)  AND (ec.wCapitalAmt != 0 or ec.wForeignCapitalAmt !=0))


	DELETE al  FROM #AgentLevel al INNER JOIN 
		(SELECT wAgentCodeIn,MIN(wAgentLevel) AS wAgentLevel FROM #AgentLevel GROUP BY wAgentCodeIn HAVING COUNT(*) >1) dl ON dl.wAgentCodeIn = al.wAgentCodeIn AND dl.wAgentLevel = al.wAgentLevel

	INSERT INTO #AgentLevel (wAgentCodeIn,wLvlAgentCodeIn)
	SELECT wAgentCodeIn,wLvlAgentCodeIn FROM dbo.mAgentLevel WHERE wExpireYearMth = ''
	AND wAgentCodeIn NOT IN
	(SELECT wAgentCodeIn FROM #AgentLevel )

	UPDATE ml SET wLvlAgentCodeIn = tmp.wChangeAgentCodeIn
	FROM #AgentLevel ml  INNER JOIN #ChangeAgentUpLvl tmp ON ml.wLvlAgentCodeIn = tmp.wOrgAgentCodeIn
	--AND ml.wLvlAgentCodeIn != ml.wAgentCodeIn


	
	UPDATE tmp SET wLvlAgentCodeIn = cl.wAgentCodeIn
	FROM #AgentLevel tmp

	INNER JOIN 

	(SELECT ma.wLineGrp,ml.wAgentCodeIn,ml.wLvlAgentCodeIn FROM dbo.mAgent ma INNER JOIN  #AgentLevel ml ON ma.wAgentCodein = ml.wAgentCodeIn LEFT JOIN 
	(SELECT al.wAgentCodeIn FROM #AgentLevel al INNER JOIN dbo.eCreditTran ec ON al.wLvlAgentCodeIn = ec.wAgentCodeIn AND CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate)  AND (ec.wCapitalAmt != 0 or ec.wForeignCapitalAmt !=0)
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
	(SELECT ec.wAgentCodeIn FROM dbo.eCreditTran ec WHERE CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate)  AND (ec.wCapitalAmt != 0))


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
	(SELECT al.wAgentCodeIn FROM #MacauAgentLevel al INNER JOIN dbo.eCreditTran ec ON al.wLvlAgentCodeIn = ec.wAgentCodeIn AND CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate)  AND (ec.wCapitalAmt != 0 )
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
		(wAgentCodeIn,wShareGrp,wAgentNo,wMacauShare,wManilaShare)
	SELECT 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentNo, SUM(wCapitalAmt),0
	FROM eCreditTran ec
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
	WHERE 
		CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate)  AND wCurrCode = 'HKD'
	GROUP BY 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentNo
	HAVING SUM(wCapitalAmt) != 0


	--Insert 馬尼拉股東
	INSERT INTO #sRtnLst
		(wAgentCodeIn,wShareGrp,wAgentNo,wMacauShare,wManilaShare)
	SELECT 
		ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentNo,0,SUM(wForeignCapitalAmt)
	FROM eCreditTran ec
		INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ec.wAgentCodeIn 
		LEFT JOIN #sRtnLst rtl ON ec.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE 
		CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate) 
	AND wCurrCode = 'CNY'
	AND 
		rtl.wAgentCodeIn IS null
	GROUP BY
		 ec.wAgentCodeIn,ma.wShareGrp,ma.wAgentNo
	HAVING SUM(wForeignCapitalAmt) != 0


	UPDATE rtl SET 
		wManilaShare = wForeignCapitalAmt
	FROM #sRtnLst rtl INNER JOIN 
	(SELECT 
		ec.wAgentCodeIn,SUM(wForeignCapitalAmt) AS wForeignCapitalAmt
	FROM 
		eCreditTran ec
		INNER JOIN #sRtnLst rtl ON ec.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE 
	 CONVERT(DATE,ec.wCreateDate) <= @pDate And (ec.wStatus = 'O' or CONVERT(DATE,ec.wUpdDt) > @pDate) 
	AND wCurrCode = 'CNY'
	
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
	
	--
	--Delete 外線Agent
	UPDATE rtl SET wLineGrp =  ma.wLineGrp
	FROM  #sRtnLst rtl INNER JOIN 
	(SELECT 
		a.wAgentCodeIn ,ma.wLineGrp
	FROM #sRtnLst a
	INNER JOIN dbo.mAgent ma ON ma.wAgentCodeIn = a.wAgentCodeIn
	LEFT JOIN dbo.mCompanyLineGrp mlg ON mlg.wLineGrp = ma.wLineGrp AND wExpireYearMth = '' AND ma.wLineGrp!=''
	WHERE 
		mlg.wCompNo IS NOT NULL
	)	ma ON ma.wAgentCodeIn = rtl.wAgentCodeIn
	-------------------	
		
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
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') = 'B' THEN 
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
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') = 'B' THEN 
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
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') = 'B' THEN 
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
									CASE WHEN (mc.wLocationGrp  = 'philip02' OR mc.wLocationGrp  = 'philip01' ) AND ISNULL(ert.wShowType,'') = 'B' THEN 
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
		wManilaLstTwoMthRolling =  ISNULL(tManilaLstTwoFinal.wMonthlyRolling,0)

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
			currCNY ON cr.wCurrCode  =currCNY.wCurr AND cr.wYearMth = @sYearMth + @sMonth
		WHERE wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' 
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
			currCNY ON cr.wCurrCode  =currCNY.wCurr AND cr.wYearMth = @sLstYear + @sLstMonth
		WHERE wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' 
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
			currCNY ON cr.wCurrCode  =currCNY.wCurr AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		WHERE wLocationGrp = 'philip02' OR wLocationGrp  = 'philip01' 
		GROUP BY wAgentCodeIn,currCNY.wFxRate) tManila
	GROUP BY wAgentCodeIn
		) tManilaLstTwoFinal ON tManilaLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn

	WHERE rtl.wShareType = 'MIX' OR rtl.wShareType = 'MANLIA'

	UPDATE rtl
	SET 
		wMacauDailyRolling = ISNULL(tMacauFinal.wDailyRolling,0),
		wMacauMthRolling = ISNULL(tMacauFinal.wMonthlyRolling,0),
		wMacauLstMthRolling = ISNULL(tMacauLstFinal.wMonthlyRolling,0),
		wMacauLstTwoMthRolling =  ISNULL(tMacauLstTwoFinal.wMonthlyRolling,0)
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
			currHKD ON cr.wCurrCode  =currHKD.wCurr AND cr.wYearMth = @sYearMth + @sMonth
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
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
			currHKD ON cr.wCurrCode  =currHKD.wCurr AND cr.wYearMth = @sLstYear + @sLstMonth
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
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
			currHKD ON cr.wCurrCode  =currHKD.wCurr AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		WHERE (wLocationGrp != 'philip02' AND wLocationGrp != 'philip01')
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	) tMacauLstTwoFinal ON tMacauLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn


	WHERE rtl.wShareType = 'MIX' OR rtl.wShareType = 'MANLIA'

	UPDATE rtl
	SET 
		wMacauDailyRolling = ISNULL(tMacauFinal.wDailyRolling,0),
		wMacauMthRolling = ISNULL(tMacauFinal.wMonthlyRolling,0),
		wMacauLstMthRolling = ISNULL(tMacauLstFinal.wMonthlyRolling,0),
		wMacauLstTwoMthRolling =  ISNULL(tMacauLstTwoFinal.wMonthlyRolling,0)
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
			currHKD ON cr.wCurrCode  =currHKD.wCurr AND cr.wYearMth = @sYearMth + @sMonth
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
			currHKD ON cr.wCurrCode  =currHKD.wCurr AND cr.wYearMth = @sLstYear + @sLstMonth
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
			currHKD ON cr.wCurrCode  =currHKD.wCurr AND cr.wYearMth = @sLstTwoYear + @sLstTwoMonth
		GROUP BY wAgentCodeIn,currHKD.wFxRate) tMacau
	GROUP BY wAgentCodeIn
	)
	 tMacauLstTwoFinal ON tMacauLstTwoFinal.wAgentCodeIn = rtl.wAgentCodeIn
	WHERE rtl.wShareType = 'MACAU' 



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


	

	UPDATE rtl 
	SET	
		wImportMthRolling =CASE WHEN rtl.wManilaMthRolling > @sMaxManliaRolling THEN  rtl.wManilaMthRolling ELSE 0 END,
		wManilaMthRolling =CASE WHEN rtl.wManilaMthRolling > @sMaxManliaRolling THEN  @sMaxManliaRolling ELSE  rtl.wManilaMthRolling END  
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sYearMth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wImportLstMthRolling =CASE WHEN rtl.wManilaLstMthRolling > @sMaxManliaRolling THEN  rtl.wManilaLstMthRolling ELSE 0 END,
		wManilaLstMthRolling = CASE WHEN rtl.wManilaLstMthRolling > @sMaxManliaRolling THEN @sMaxManliaRolling ELSE  rtl.wManilaLstMthRolling END  
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstYear + @sLstMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wImportLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > @sMaxManliaRolling THEN  rtl.wManilaLstTwoMthRolling ELSE 0 END,
		wManilaLstTwoMthRolling =CASE WHEN rtl.wManilaLstTwoMthRolling > @sMaxManliaRolling THEN @sMaxManliaRolling ELSE  rtl.wManilaLstTwoMthRolling END 
	FROM #sRtnLst rtl 
	LEFT JOIN dbo.fnGetCurrList('','HKD',@sLstTwoYear + @sLstTwoMonth,'','')  currHKD ON rtl.wDefCurrCode  =currHKD.wCurr
	WHERE wShareType = 'MIX' AND wLineGrp  = ''

	UPDATE rtl 
	SET	
		wMacauMthMultiple = CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauMthRolling, 0) + ISNULL(rtl.wImportMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 2, 1), '#,##0.##')),
		wMacauLstMthMultiple = CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstMthRolling, 0) + ISNULL(rtl.wImportLstMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 2, 1), '#,##0.##')),
		wMacauLstTwoMthMultiple =CONVERT(NVARCHAR, FORMAT(ROUND(((ISNULL(rtl.wMacauLstTwoMthRolling, 0) + ISNULL(rtl.wImportLstTwoMthRolling,0)) / (@sBase * 1000)) / 
						(ISNULL(wMacauShare, 0) / (@sBase * 1000)), 2, 1), '#,##0.##'))
	FROM #sRtnLst rtl WHERE wShareType IN ('MACAU','MIX') AND wLineGrp  = ''


	UPDATE rtl
	SET 
		wManilaMthMultiple =CONVERT(NVARCHAR,FORMAT(ROUND((ISNULL(rtl.wManilaMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 2, 1), '#,##0.##')),
		wManilaLstMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 2, 1), '#,##0.##') ),
		wManilaLstTwoMthMultiple=CONVERT(NVARCHAR, FORMAT(ROUND((ISNULL(rtl.wManilaLstTwoMthRolling, 0) / (@sBase * 500)) / 
						(ISNULL(wManilaShare, 0) / (@sBase * 500)), 2, 1), '#,##0.##') )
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

	--DELETE FROM #sSMS WHERE wMacauDailyRolling = 0  AND wManilaDailyRolling = 0


	------------------------------------------------------------------------------------------------------------------------
	SELECT * FROM #sRtnLst ORDER BY  wShareGrp
	
	------------------------------------------------------------------------------------------------------------------------
	----SEND SMS
	


END



GO
