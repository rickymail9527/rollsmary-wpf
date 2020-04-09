SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetManagementMonitorListV3] (
/*
    修改Category時需同時修改 SP: apiGet.SUNMD_GetManagementCategory

    EXEC spq.GetManagementMonitorListV3 '2018-03-27', ''
*/
    @pCurDateTime AS DATETIME2,
    @pUsrId AS VARCHAR(40)  --AD Account
)
AS

--SET STATISTICS IO, TIME ON;

--IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
--    DROP TABLE #sTmpAgentList;
--IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
--    DROP TABLE #sTmpGrpLevelList;
--IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
--    DROP TABLE #sTmpAgentListAmt;
--IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
--    DROP TABLE #sSettlePeriod;
--IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
--    DROP TABLE #sTmpAgentFollow;
--IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
--    DROP TABLE #sTmpCurrRate;
--IF OBJECT_ID('tempdb..#sUniAgentFollowLst') IS NOT NULL
--    DROP TABLE #sUniAgentFollowLst;
--IF OBJECT_ID('tempdb..#sAgentMaxRollYearMth') IS NOT NULL
--    DROP TABLE #sAgentMaxRollYearMth;
--IF OBJECT_ID('tempdb..#sAgentCodeType') IS NOT NULL
--    DROP TABLE #sAgentCodeType;
--IF OBJECT_ID('tempdb..#sAllRolling') IS NOT NULL
--    DROP TABLE #sAllRolling;
--IF OBJECT_ID('tempdb..#sContact') IS NOT NULL
--    DROP TABLE #sContact;
--IF OBJECT_ID('tempdb..#TmpMeetingDinner') IS NOT NULL
--    DROP TABLE #TmpMeetingDinner;
--IF OBJECT_ID('tempdb..#sMeetingDinner') IS NOT NULL
--    DROP TABLE #sMeetingDinner;
--IF OBJECT_ID('tempdb..#sTmpData') IS NOT NULL
--    DROP TABLE #sTmpData;
--IF OBJECT_ID('tempdb..#sCategoryMapping') IS NOT NULL
--    DROP TABLE #sCategoryMapping;
--IF OBJECT_ID('tempdb..#sSubCategoryMapping') IS NOT NULL
--    DROP TABLE #sSubCategoryMapping;
--IF OBJECT_ID('tempdb..#sCategory') IS NOT NULL
--    DROP TABLE #sCategory;
--IF OBJECT_ID('tempdb..#sTmp180DaysN3MthRoll') IS NOT NULL
--    DROP TABLE #sTmp180DaysN3MthRoll;
--IF OBJECT_ID('tempdb..#sTmpLastThreeYearMth') IS NOT NULL
--    DROP TABLE #sTmpLastThreeYearMth;
--IF OBJECT_ID('tempdb..#sAllYearMthRolling') IS NOT NULL
--    DROP TABLE #sAllYearMthRolling;
--IF OBJECT_ID('tempdb..#sTmpAllMDAgent') IS NOT NULL
--    DROP TABLE #sTmpAllMDAgent;
--IF OBJECT_ID('tempdb..#sShareAgent') IS NOT NULL
--    DROP TABLE #sShareAgent;
--IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
--    DROP TABLE #sRtn;
--IF OBJECT_ID('tempdb..#sAllContactTran') IS NOT NULL
--    DROP TABLE #sAllContactTran;

--DECLARE @pCurDateTime AS DATETIME2 = '2018-03-27', --dbo.fnUTC8Now(),
--	   @pUsrId AS VARCHAR(15) = 'jj.lam'; --02060089, 02060121, 02030011
BEGIN
    SET NOCOUNT ON;

    PRINT 1; PRINT dbo.fnUTC8Now();

    /*For DBML*/
    DECLARE @sRtn TABLE (
	   wAgentCodeIn	   VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wAgentCName	   NVARCHAR(30),
	   wNickName		   NVARCHAR(40),
	   wMDBossCName	   NVARCHAR(30),
	   wMDBossNickName	   NVARCHAR(40),
	   wCategory		   VARCHAR(50),
	   wCategoryName	   NVARCHAR(200),
	   wSubCategory	   VARCHAR(50),
	   wSubCategoryName   NVARCHAR(200),
	   wHasContact	   VARCHAR(50),
	   wAgentType		   VARCHAR(1),
	   wReferRid		   BIGINT,
	   wType			   VARCHAR(50),
	   wUpdDt		   DATETIME2,
	   wUpdBy		   VARCHAR(50),
	   wUpdByCName	   NVARCHAR(30)
    );
    --SELECT * FROM @sRtn AS sr; RETURN;

    CREATE TABLE #sRtn (
	   wAgentCodeIn	   VARCHAR(14),
	   wAgentCode_Display NVARCHAR(30),
	   wAgentCName	   NVARCHAR(30),
	   wNickName		   NVARCHAR(40),
	   wMDBossCName	   NVARCHAR(30),
	   wMDBossNickName	   NVARCHAR(40),
	   wCategory		   VARCHAR(50),
	   wCategoryName	   NVARCHAR(200),
	   wSubCategory	   VARCHAR(50),
	   wSubCategoryName   NVARCHAR(200),
	   wHasContact	   VARCHAR(50),
	   wAgentType		   VARCHAR(1),
	   wReferRid		   BIGINT,
	   wType			   VARCHAR(50),
	   wUpdDt		   DATETIME2,
	   wUpdBy		   VARCHAR(50),
	   wUpdByCName	   NVARCHAR(30)
    );

    DECLARE
	   @sUsrRid  BIGINT		 = 0,	   -- bigint    
	   @sLineGrp NVARCHAR(10) = N'',	   -- nvarchar(10)
	   @sRole	   VARCHAR(30)	 = 'LEADER', -- varchar(30)
	   @sTeamRID BIGINT		 = 0; -- bigint     

    DECLARE
	   @sStartingDate DATE = '2018-01-01',
	   @sMonthFromStartingDate INT = 0,
	   @sDayFromStartingDate INT = 0;

    CREATE TABLE #sCategory
    (
	   wSubCategory VARCHAR(10),
	   wCategory VARCHAR(10),
	   wCategoryName NVARCHAR(50),
	   wCriteria NVARCHAR(255)
    );
    INSERT INTO #sCategory
    VALUES
    (1, 1, N'飯局名單', N'超過六個月轉碼過億從沒 飯局 [總監] '),
    (2, 1, N'飯局名單', N'超過2000萬批額從沒 飯局 [總監] '),
    (3, 1, N'飯局名單', N'過2億轉碼連升 3個月 飯局 [總監] '),
    (4, 1, N'飯局名單', N'過千萬殺數連升 3個月 飯局 [總監] '),
    (5, 1, N'飯局名單', N'當月殺數及轉碼排名人股東/代理/玩家 飯局 [總監] '),
    (6, 1, N'飯局名單', N'新批額客戶 飯局'),
    (7, 1, N'飯局名單', N'當月星級/批額客戶生日 飯局'),
    (1, 2, N'沒批額業績優越約見名單', N'沒批額3個月平均轉碼過5000萬以上3個月沒有 約見'),
    (2, 2, N'沒批額業績優越約見名單', N'沒批額3個月平均轉碼過1億3個月沒有 約見'),
    (3, 2, N'沒批額業績優越約見名單', N'沒批額單月轉碼過億以上6個月無沒有 約見 '),
    (4, 2, N'沒批額業績優越約見名單', N'沒批額單月轉碼過兩億以上6個月沒有 約見 '),
    (1, 3, N'客下約見名單', N'客下HK$300到HK$1000萬 約見 '),
    (2, 3, N'客下約見名單', N'客下HK$1000到HK$2000萬 約見 '),
    (3, 3, N'客下約見名單', N'客下HK$2000萬以上 約見 '),
    (1, 4, N'大額無入場約見名單', N'大額60天無入場'),
    (2, 4, N'大額無入場約見名單', N'大額90天無入場'),
    (3, 4, N'大額無入場約見名單', N'大額180天無入場'),
    (1, 5, N'星級約見名單', N'所有星級戶口每月 約見'),
    (2, 5, N'星級約見名單', N'星級60天無入場'),
    (3, 5, N'星級約見名單', N'星級90天無入場'),
    (4, 5, N'星級約見名單', N'星級120天無入場'),
    (1, 6, N'轉碼下跌50%約見名單', N'上月過億戶口轉碼下跌50% 約見 '),
    (1, 7, N'新批額約見名單', N'新批額-無轉碼'),
    (2, 7, N'新批額約見名單', N'新批額-轉碼不達5倍'),
    (1, 8, N'批額約見名單', N'所有批額戶口每月 約見'),
    (2, 8, N'批額約見名單', N'批額戶口30天無轉碼 約見'),
    (3, 8, N'批額約見名單', N'批額戶口60天無轉碼 約見 [總監] '),
    (4, 8, N'批額約見名單', N'批額戶口連續 3個月不達五倍 約見 [總監] '),
    (5, 8, N'批額約見名單', N'批額300以上3個月內或從沒 約見'),
    (6, 8, N'批額約見名單', N'批額500以上12個月內或從沒 約見 [總監] '),
    (1, 9, N'連續 3個月轉碼下跌約見名單', N'連續 3個月轉碼下跌 約見 [總監] '),
    (1, 10, N'12個月內或從沒約見名單', N'12個月內或從沒 約見 [總監] '),
    (1, 11, N'指定飯局名單', N'指定飯局'),
    (1, 12, N'投訴/意見/需求', N'投訴'),
    (2, 12, N'投訴/意見/需求', N'意見/需求');

    CREATE TABLE #sTmpData (
	   wGroupCode	  VARCHAR(50),
	   wSubGroupCode VARCHAR(50),
	   wHasContact	  VARCHAR(50),
	   wAgentCodeIn  VARCHAR(14),
	   wRefRID	  BIGINT
    );

    DECLARE
	   @sYearMth		  VARCHAR(6),
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   @sLast30DaysDateTime	  DATETIME2(7),
	   @sLast60DaysDateTime	  DATETIME2(7),
	   @sLast90DaysDateTime	  DATETIME2(7),
	   @sLast120DaysDateTime	  DATETIME2(7),
	   @sLast180DaysDateTime	  DATETIME2(7),
	   @sLast3YearMth		  VARCHAR(6),
	   @sLast6YearMth		  VARCHAR(6),
	   @sLast12YearMth		  VARCHAR(6),
	   @sUseArch			  VARCHAR(1),
	   @sCnt				  INT,
	   @sDefaultMainCompNo	  INT	    = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

    SELECT @sYearMth = dbo.GetMDYearMthByDate(@pCurDateTime);

    SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'));

    --獲取當前月份	
    --本月的開始時間和結束時間
    SELECT
	   @sCurYearMth = wCurYearMth,
	   @sCurDateTime = @pCurDateTime,
	   @sCurMonthStartDate = wCurMonthStartDate,
	   @sCurMonthStartDateTime = wCurMonthStartDateTime,
	   @sCurMonthEndDate = wCurMonthEndDate,
	   @sCurMonthEndDateTime = wCurMonthEndDateTime,
	   @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@sYearMth);

    SET @sMonthFromStartingDate = DATEDIFF(MONTH, @sStartingDate, @sCurDateTime);
    SET @sDayFromStartingDate = DATEDIFF(DAY, @sStartingDate, @sCurDateTime);

    PRINT @sIsCurrent;

    IF ISNULL(@pUsrId, '') = ''
    BEGIN
        SET @sUsrRid = 0;
    END
    ELSE
    BEGIN
        SELECT @sUsrRid = mu.RowID FROM dbo.mUsr AS mu WHERE mu.wADAccount = @pUsrId;
    END

    PRINT '@sUsrRid: ' + CAST(@sUsrRid AS VARCHAR(14));

    SELECT TOP 1
	   @sRole = IIF(ISNULL(etm.wRole, @sRole) <> 'MEMBER', 'LEADER', 'MEMBER')
    FROM dbo.eTeamMembers AS etm
    WHERE (etm.wYearMth = @sCurYearMth
		OR (   @sIsCurrent = 'Y'
			  AND etm.wYearMth = ''
		   ))
		   AND etm.wStatus = 'A'
		   AND etm.wUsrRID = @sUsrRid;

    PRINT @sRole;

    -- 30/60/90/120/180 Days
    SET @sLast30DaysDateTime = DATEADD(DAY, -30, @sCurDateTime);
    SET @sLast60DaysDateTime = DATEADD(DAY, -60, @sCurDateTime);
    SET @sLast90DaysDateTime = DATEADD(DAY, -90, @sCurDateTime);
    SET @sLast120DaysDateTime = DATEADD(DAY, -120, @sCurDateTime);
    SET @sLast180DaysDateTime = DATEADD(DAY, -180, @sCurDateTime);

    PRINT @sLast60DaysDateTime;
    PRINT @sLast30DaysDateTime;
    PRINT @sCurDateTime;
    PRINT @sYearMth;

    -- Last 3 YearMth
    SET @sLast3YearMth = FORMAT(DATEADD(MONTH, -3, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    -- Last 6 YearMth
    SET @sLast6YearMth = FORMAT(DATEADD(MONTH, -6, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    -- Last 12 YearMth
    SET @sLast12YearMth = FORMAT(DATEADD(MONTH, -12, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');

    PRINT @sLast6YearMth;

    CREATE TABLE #sTmpAgentListAmt (
	   wAgentCodeIn					VARCHAR(14),
	   wRollingHKD					NUMERIC(18, 4), --轉碼數，包括下線
	   wLast12YearMthRollingHKD			NUMERIC(18, 4), -- 過去十二個月轉碼數
	   wLastYearMthRollingHKD			NUMERIC(18, 4), --上個月轉碼數
	   wLast2YearMthRollingHKD			NUMERIC(18, 4), --上兩個轉碼數
	   wLast3YearMthRollingHKD			NUMERIC(18, 4), --上三個轉碼數
	   wLast30DaysRollingHKD			NUMERIC(18, 4), --30天轉碼數
	   wCreditAmt						NUMERIC(18, 4), --批額戶口
	   wCreditCapitalAmt				NUMERIC(18, 4), --U可簽額
	   wCreditAmtYellow				NUMERIC(18, 4), --營運
	   wCreditAmtForeign				NUMERIC(18, 4), --海外
	   wLastYearMthCredit				NUMERIC(18, 4), --上個月批額
	   wLast2YearMthCredit				NUMERIC(18, 4), --上兩個月批額
	   wLast3YearMthCredit				NUMERIC(18, 4), --上三個月批額
	   wRollingRatio					NUMERIC(18, 4), --轉碼倍數
	   wLastYearMthRollingRatio			NUMERIC(18, 4), --上個月轉碼倍數
	   wLast2YearMthRollingRatio			NUMERIC(18, 4), --上兩個月轉碼倍數
	   wLast3YearMthRollingRatio			NUMERIC(18, 4), --上三個月轉碼倍數
	   wLineGroup						NVARCHAR(10),	 --線組
	   wIsOverdue						VARCHAR(1),	 --是否過期
	   wDayPassed						INT,			 --過期天數
	   wIsPlaceIn						VARCHAR(1),	 --Y表示已入場，N表示未入場
	   wIsCredit						VARCHAR(1),	 --Y表示批額戶口，N表示不是批額戶口
	   wIsLast12MthsContact				VARCHAR(1),	 --Y表示已經接觸,N表示沒接觸過
	   wIsCurMthsContactMeeting			VARCHAR(1),	 --Y表示已經接觸,N表示沒接觸過
	   wIsLastContactMeeting			VARCHAR(1),	 --Y表示已經接觸,N表示沒接觸過	   
	   wCapitalAmt					NUMERIC(18, 4),
	   wLast60daysCreditDiff				NUMERIC(18, 4), --60天批額
	   wSixMthW10MRolling				VARCHAR(1),	 --6個月內每個月轉碼過億
	   wIsCurMthsContactDinner			VARCHAR(1),	 --Y表示已經接觸,N表示沒接觸過
	   wIsLastContactDinner				VARCHAR(1),	 --Y表示已經接觸,N表示沒接觸過
	   wLast4YearMthRollingHKD			NUMERIC(18, 4), --上四個轉碼
	   wLastYearMthWinLossHKD			NUMERIC(18, 4), --上個月殺數
	   wLast2YearMthWinLossHKD			NUMERIC(18, 4), --上兩個月殺數
	   wLast3YearMthWinLossHKD			NUMERIC(18, 4), --上三個月殺數
	   wLast4YearMthWinLossHKD			NUMERIC(18, 4),	 --上四個月殺數	
	   wWinLossHKD					    NUMERIC(18, 4), --殺數
	   wIsCurMthsContactEntertain			VARCHAR(1),
	   wIsLastContactEntertain				VARCHAR(1),
	   wIsCurMthsContactEntry			VARCHAR(1),
	   wIsLastContactEntry				VARCHAR(1),
	   wIsNewCredit				    VARCHAR(1),
	   wMarketLevelType				    VARCHAR(20),
	   wIsHighDeposit				    VARCHAR(1),
	   wIsBirthDayMth				    VARCHAR(1),
	   wLastRollingDate				    DATETIME2,
	   wLast4YearMthCredit				NUMERIC(18, 4), --上4個月批額
	   wLast5YearMthCredit				NUMERIC(18, 4), --上5個月批額
	   wLast6YearMthCredit				NUMERIC(18, 4) --上6個月批額
    );


    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   wTeamRID		 BIGINT,
	   wGroupID		 NVARCHAR(100),
	   wUsrRiD		 BIGINT,
	   wRole		 VARCHAR(30),
	   wLvlAgentCodeIn VARCHAR(14),
	   wAgentCodeIn	 VARCHAR(14),
	   wIsFollow		 VARCHAR(1)
    );

    -- 跟進戶口
    CREATE TABLE #sTmpAgentList (
	   wUsrRiD	 BIGINT,
	   wRole		 VARCHAR(30),
	   wAgentCodeIn VARCHAR(14),
	   wTeamRID	 BIGINT
    );

    --當前港幣的匯率
    CREATE TABLE #sTmpCurrRate (
	   wCurrCode VARCHAR(3),
	   wFxRate   DECIMAL(18, 6)
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList (
	   wAgentCodeIn    VARCHAR(14),
	   wLvlAgentCodeIn VARCHAR(14),
	   wUsrRiD	    BIGINT,
	   wRole		    VARCHAR(30),
    );

    --當前整年的時間
    CREATE TABLE #sSettlePeriod (
	   RowNum		   INT IDENTITY(0, 1) NOT NULL,
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

    --之前6個月
    CREATE TABLE #sTmpLastThreeYearMth (
	   RowNum		   INT IDENTITY(0, 1) NOT NULL,
	   wYearMth	   VARCHAR(6),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2,
	   wEndDateTime   DATETIME2
    );

    --當前所有貨幣換成港幣的匯率
    INSERT INTO #sTmpCurrRate (   wCurrCode,
						    wFxRate
						)
    SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

    PRINT 1.1; PRINT dbo.fnUTC8Now();

    INSERT INTO #sSettlePeriod (	wYear,
							wMonth,
							wStartDate,
							wEndDate,
							wStartDateTime,
							wEndDateTime
						 )
    SELECT
	   sp.wYear,
	   sp.wMonth,
	   wStartDate = sp.wStartDate,
	   wEndDate = sp.wEndDate,
	   wStartDateTime = sp.wStartDateTime,
	   wEndDateTime = sp.wEndDateTime
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND (sp.wYear + sp.wMonth) BETWEEN @sLast12YearMth AND @sCurYearMth
	ORDER BY sp.wYear + sp.wMonth DESC;

    --SELECT * FROM #sSettlePeriod AS ssp;

    -- Last 3 Months for credit
    INSERT INTO #sTmpLastThreeYearMth (	  wYearMth,
								  wStartDate,
								  wEndDate,
								  wStartDateTime,
								  wEndDateTime
							   )
    SELECT
	   ssp.wYear + ssp.wMonth,
	   ssp.wStartDate,
	   ssp.wEndDate,
	   ssp.wStartDateTime,
	   ssp.wEndDateTime
    FROM #sSettlePeriod AS ssp
    WHERE ssp.wYear + ssp.wMonth >= @sLast6YearMth
    ORDER BY ssp.wYear + ssp.wMonth DESC;

    -- Last 60 Days for credit
    INSERT INTO #sTmpLastThreeYearMth (   wYearMth,
								  wStartDate,
								  wEndDate,
								  wStartDateTime,
								  wEndDateTime
							   )
    VALUES (
			'',
			@sLast60DaysDateTime,
			DATEADD(DAY, -1, @sCurMonthStartDate),
			@sLast60DaysDateTime,
			DATEADD(SECOND, -1, @sCurMonthStartDateTime)
		 );

    PRINT 1.2; PRINT dbo.fnUTC8Now();

    --SELECT * FROM #sTmpLastThreeYearMth AS stltym;

    -- Get all followed Agent and their downline from team and team member
	IF (@sUsrRid = 0 AND ISNULL(@pUsrId, '') = '') OR @sUsrRid <> 0 BEGIN
		INSERT INTO #sTmpAgentFollow (	  wTeamRID,
								 wGroupID,
								 wUsrRiD,
								 wRole,
								 wLvlAgentCodeIn,
								 wAgentCodeIn,
								 wIsFollow
							  )
		SELECT
		   wTeamRID,
		   wGroupID,
		   wUsrRiD,
		   wRole,
		   wLvlAgentCodeIn,
		   wAgentCodeIn,
		   wIsFollow
		FROM dbo.fnGetMD_AgentFollow(@sUsrRid, @sCurYearMth, @sLineGrp, @sRole, @sIsCurrent, @sTeamRID);
	END
    --SELECT * FROM #sTmpAgentFollow AS staf;

    INSERT INTO #sTmpAgentList (	wUsrRiD,
							wRole,
							wAgentCodeIn,
							wTeamRID
						 )
    SELECT wUsrRiD, wRole, wAgentCodeIn, wTeamRID FROM #sTmpAgentFollow WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList (   wAgentCodeIn,
							   wLvlAgentCodeIn,
							   wUsrRiD,
							   wRole
						    )
    SELECT wAgentCodeIn, wLvlAgentCodeIn, wUsrRiD, wRole FROM #sTmpAgentFollow;

    INSERT INTO #sTmpAgentListAmt (   wAgentCodeIn,
							   wRollingHKD,
							   wLast12YearMthRollingHKD,
							   wLastYearMthRollingHKD,
							   wLast2YearMthRollingHKD,
							   wLast3YearMthRollingHKD,
							   wLast30DaysRollingHKD,
							   wCreditAmt,
							   wCreditCapitalAmt,
							   wCreditAmtYellow,
							   wCreditAmtForeign,
							   wLastYearMthCredit,
							   wLast2YearMthCredit,
							   wLast3YearMthCredit,
							   wRollingRatio,
							   wLastYearMthRollingRatio,
							   wLast2YearMthRollingRatio,
							   wLast3YearMthRollingRatio,
							   wLineGroup,
							   wIsOverdue,
							   wDayPassed,
							   wIsPlaceIn,
							   wIsCredit,
							   wIsLast12MthsContact,
							   wIsCurMthsContactMeeting,
							   wIsLastContactMeeting,
							   wCapitalAmt,
							   wLast60daysCreditDiff,
							   wSixMthW10MRolling,
							   wIsCurMthsContactDinner,
							   wIsLastContactDinner,
							   wLast4YearMthRollingHKD,	
							   wLastYearMthWinLossHKD,	
							   wLast2YearMthWinLossHKD,	
							   wLast3YearMthWinLossHKD,	
							   wLast4YearMthWinLossHKD,
							   wWinLossHKD,
							   wIsCurMthsContactEntertain,
							   wIsLastContactEntertain	,
							   wIsCurMthsContactEntry	,
							   wIsLastContactEntry		,
							   wIsNewCredit,
							   wMarketLevelType,
							   wIsHighDeposit,
							   wIsBirthDayMth,
							   wLastRollingDate,
							   wLast4YearMthCredit,
							   wLast5YearMthCredit,
							   wLast6YearMthCredit
						    )
    SELECT
	   sa.wAgentCodeIn,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   '',
	   '',
	   0,
	   '',
	   '',
	   '',
	   '',
	   '',
	   0,
	   0,
	   '',
	   '',
	   '',
	   0,
	   0,
	   0,
	   0,
	   0,
	   0,
	   '',
	   '',
	   '',
	   '',
	   '',
	   '',
	   '',
	   '',
	   NULL,
	   0,
	   0,
	   0
    FROM #sTmpAgentList sa
    GROUP BY sa.wAgentCodeIn;

    PRINT 1.3; PRINT dbo.fnUTC8Now();

    -- 星級
    UPDATE stal
    SET stal.wMarketLevelType = CASE WHEN ISNULL(mi.wValue,'N') = 'Y' THEN 'STAR' ELSE 'EMPTY' END
    FROM #sTmpAgentListAmt AS stal
	LEFT JOIN mAgentIdentity mi ON mi.wAgentCodeIn = stal.wAgentCodeIn AND mi.wType = 'STAR';

    -- 大額
    WITH cteAgentBal AS
    (
	   SELECT
		  wAgentCodeIn,
		  SUM(wStoreCashChip * ISNULL(mcp.wFxRate, 1)) AS wStoreCashChip,
		  SUM(wMthInterestAmt * ISNULL(mcp.wFxRate, 1)) AS wMthInterestAmt
	   FROM mAgentBal ma
	   LEFT JOIN #sTmpCurrRate mcp ON ma.wCurrCode = mcp.wCurrCode
	   GROUP BY wAgentCodeIn
    )
    UPDATE stal
    SET stal.wIsHighDeposit = IIF(ISNULL(wStoreCashChip, 0) + ISNULL(wMthInterestAmt, 0) >= 10000000, 'Y', 'N')
    FROM #sTmpAgentListAmt AS stal
    LEFT JOIN cteAgentBal AS ab ON ab.wAgentCodeIn = stal.wAgentCodeIn;

    PRINT 1.4; PRINT dbo.fnUTC8Now();

    -- 生日月
    UPDATE stal
    SET stal.wIsBirthDayMth = IIF(FORMAT(ma.wBirthDate, 'yyyyMM') = FORMAT(@sCurDateTime, 'yyyyMM'), 'Y', 'N')
    FROM #sTmpAgentListAmt AS stal
    LEFT JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = stal.wAgentCodeIn;

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniAgentFollowLst FROM #sTmpGrpLevelList AS stgll;

    --所有MD Agent
    CREATE TABLE #sTmpAllMDAgent (
	   wAgentCodeIn VARCHAR(14),
	   wUpdDt	  DATETIME2
    );

    INSERT INTO #sTmpAllMDAgent EXEC spq.GetMDAgentLst;

    --SELECT * FROM #sUniAgentFollowLst AS suafl;

    PRINT 2; PRINT dbo.fnUTC8Now();

    WITH cteRollingData AS
    (
	   SELECT
		  ssp.wYear,
		  ssp.wMonth,
		  tl.wAgentCodeIn,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
		  0 AS wWinLossHKD
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sUniAgentFollowLst AS tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS ssp ON SUBSTRING(otds.wPeriodCodeIn, 4, 6) = (ssp.wYear + ssp.wMonth)
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
	   GROUP BY tl.wAgentCodeIn,
			  ssp.wYear,
			  ssp.wMonth
	   UNION ALL
	   SELECT
		  ssp.wYear,
		  ssp.wMonth,
		  tl.wAgentCodeIn,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
		  ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
	   FROM dbo.mAgentBalRollingMonth mabrd WITH (NOLOCK)
	   INNER JOIN #sUniAgentFollowLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS ssp ON mabrd.wYearMth = ssp.wYear + ssp.wMonth
	   --mabrd.wYearMth >= @sLast12YearMth
	   --                         AND mabrd.wYearMth <= @sCurYearMth
	   GROUP BY tl.wAgentCodeIn,
			  ssp.wYear,
			  ssp.wMonth
    ),
	    cteRollingSum AS
    (
	   SELECT
		  ad.wAgentCodeIn,
		  ad.wYear,
		  ad.wMonth,
		  ISNULL(SUM(ad.wRollingHKD), 0) AS wRollingHKD,
		  ISNULL(SUM(ad.wWinLossHKD), 0) AS wWinLossHKD
	   FROM cteRollingData AS ad
	   GROUP BY ad.wAgentCodeIn,
			  ad.wYear,
			  ad.wMonth
    )
    SELECT * INTO #sAllRolling FROM cteRollingSum;

    PRINT 3; PRINT dbo.fnUTC8Now();

    -- All Rolling By YearMth
    WITH cteAgentData AS
    (
	   SELECT DISTINCT
		  stgll.wLvlAgentCodeIn,
		  stgll.wAgentCodeIn,
		  cd.wYear,
		  cd.wMonth,
		  ISNULL(cd.wRollingHKD, 0) AS wRollingHKD,
		  ISNULL(cd.wWinLossHKD, 0) AS wWinLossHKD
	   FROM #sTmpAgentList AS stala
	   INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wLvlAgentCodeIn = stala.wAgentCodeIn
	   LEFT JOIN #sAllRolling AS cd ON cd.wAgentCodeIn = stgll.wAgentCodeIn
    ),
	    cteLvlAgentRollingSum AS
    (
	   SELECT
		  ad.wLvlAgentCodeIn AS wAgentCodeIn,
		  ad.wYear,
		  ad.wMonth,
		  ISNULL(SUM(ad.wRollingHKD), 0) AS wRollingHKD,
		  ISNULL(SUM(ad.wWinLossHKD), 0) AS wWinLossHKD
	   FROM cteAgentData AS ad
	   GROUP BY ad.wLvlAgentCodeIn,
			  ad.wYear,
			  ad.wMonth
    ),
	    cteRollingYearMthRank AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY rs.wAgentCodeIn ORDER BY rs.wRollingHKD DESC, rs.wYear + rs.wMonth) AS wRank,
		  rs.wAgentCodeIn,
		  rs.wYear,
		  rs.wMonth,
		  rs.wRollingHKD,
		  rs.wWinLossHKD
	   FROM cteLvlAgentRollingSum AS rs
    )
    SELECT *
    INTO #sAllYearMthRolling
    FROM cteRollingYearMthRank;

    PRINT 4; PRINT dbo.fnUTC8Now();

    --SELECT * FROM #sAllYearMthRolling AS saymr
    --WHERE saymr.wYear + saymr.wMonth = @sCurYearMth AND saymr.wAgentCodeIn = '3000028242'
    --ORDER BY saymr.wAgentCodeIn,
		  -- saymr.wYear + saymr.wMonth;


    --批額
    WITH cteAllCreditTranSource AS
    (
	   SELECT
		  ect.RowID,
		  ect.wAgentCodeIn,
		  ect.wCreditAmt,
		  ect.wCreditCapitalAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wStatus,
		  ect.wCurrCode,
		  ect.wCreateDate,
		  ect.wCapitalAmt,
		  ect.wCreditAmtDiff,
		  ect.wCreditCapitalAmtDiff,
		  ect.wCreditAmtYellowDiff,
		  ect.wCreditAmtForeignDiff,
		  ect.wUpdDt,
		  tlty.RowNum AS wYearMthRN, --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
		  tlty.wYearMth
	   FROM dbo.eCreditTran AS ect WITH (NOLOCK)
	   --INNER JOIN #sTmpLastThreeYearMth tlty ON FORMAT(ect.wCreateDate,
	   --                                                      'yyyyMM') < tlty.wYearMth
	   INNER JOIN #sTmpLastThreeYearMth tlty ON ect.wCreateDate < tlty.wEndDateTime
	   UNION ALL
	   SELECT
		  vct.RowID,
		  vct.wAgentCodeIn,
		  vct.wCreditAmt,
		  vct.wCreditCapitalAmt,
		  vct.wCreditAmtYellow,
		  vct.wCreditAmtForeign,
		  vct.wStatus,
		  vct.wCurrCode,
		  vct.wCreateDate,
		  vct.wCapitalAmt,
		  vct.wCreditAmtDiff,
		  vct.wCreditCapitalAmtDiff,
		  vct.wCreditAmtYellowDiff,
		  vct.wCreditAmtForeignDiff,
		  vct.wUpdDt,
		  tlty.RowNum AS wYearMthRN, --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
		  tlty.wYearMth
	   FROM arch.vwCreditTran AS vct WITH (NOLOCK)
	   --INNER JOIN #sTmpLastThreeYearMth tlty ON FORMAT(vct.wCreateDate,
	   --                              'yyyyMM') < tlty.wYearMth
	   INNER JOIN #sTmpLastThreeYearMth tlty ON vct.wCreateDate < tlty.wEndDateTime
    ),
	    cteAllCreditTran AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY
							ect.wAgentCodeIn,
							ect.wYearMthRN,
							ect.wYearMth,
							ect.wCurrCode
						 ORDER BY ect.wCreateDate DESC, ect.wUpdDt DESC
						) RN,
		  ect.RowID,
		  ect.wAgentCodeIn,
		  ect.wCreditAmt,
		  ect.wCreditCapitalAmt,
		  ect.wCreditAmtYellow,
		  ect.wCreditAmtForeign,
		  ect.wStatus,
		  ect.wCurrCode,
		  ect.wCapitalAmt,
		  ect.wCreditAmtDiff,
		  ect.wCreditCapitalAmtDiff,
		  ect.wCreditAmtYellowDiff,
		  ect.wCreditAmtForeignDiff,
		  ect.wYearMthRN, --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
		  ect.wYearMth,
		  ect.wCreateDate
	   FROM cteAllCreditTranSource ect
    ),
	   cte60DaysCT AS (
		  SELECT 
			 c.wAgentCodeIn, 
			 c.wYearMthRN,
			 wCreditDiff = CAST(SUM(ISNULL(c.wCreditAmtDiff + c.wCreditCapitalAmtDiff + c.wCreditAmtYellowDiff + c.wCreditAmtForeignDiff, 0)) AS NUMERIC(18, 4)) 
		  FROM cteAllCreditTran AS c WHERE c.wYearMthRN = 7 
			 AND wCreateDate >= @sLast60DaysDateTime 
			 AND ISNULL(c.wCreditAmtDiff + c.wCreditCapitalAmtDiff + c.wCreditAmtYellowDiff + c.wCreditAmtForeignDiff, 0) > 0
		  GROUP BY c.wAgentCodeIn,
				 c.wYearMthRN
		  HAVING CAST(SUM(ISNULL(c.wCreditAmtDiff + c.wCreditCapitalAmtDiff + c.wCreditAmtYellowDiff + c.wCreditAmtForeignDiff, 0)) AS NUMERIC(18, 4)) > 0
    ),
	    cteAgentCredit AS
    (   --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
	   SELECT
		  a.wAgentCodeIn,
		  ct.wYearMthRN, --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
		  ct.wYearMth,
		  wCreditAmt = CAST(SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)),
		  wCreditCapitalAmt = CAST(SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)),
		  wCreditAmtYellow = CAST(SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)),
		  wCreditAmtForeign = CAST(SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)),
		  wCapitalAmt = CAST(SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)) AS NUMERIC(18, 4)),
		  wCreditDiff = MAX(ISNULL(dct.wCreditDiff, 0))
	   FROM #sTmpAgentListAmt a
	   LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
											AND ct.RN = 1
	   LEFT JOIN cte60DaysCT dct ON dct.wAgentCodeIn = a.wAgentCodeIn AND dct.wYearMthRN = ct.wYearMthRN
	   LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
	   WHERE ct.wYearMthRN IS NOT NULL
	   GROUP BY ct.wYearMthRN,
			  ct.wYearMth,
			  a.wAgentCodeIn
    ),
	    cteCreditRtn AS
    (
	   SELECT
		  pv.wAgentCodeIn,
		  pv.wYearMthRN, --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月
		  pv.wYearMth,
		  pv.wType,
		  pv.wAmount
	   FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN(wCreditAmt, wCreditCapitalAmt, wCreditAmtYellow, wCreditAmtForeign, wCreditDiff))pv
    ),
	    cteAgentSum AS
    (	 
	  SELECT
		  rt.wAgentCodeIn,
																									   --當月批額
		  wCreditAmt = SUM(CASE WHEN rt.wYearMthRN = 0 AND rt.wType = 'wCreditAmt' THEN rt.wAmount ELSE 0 END),			   --信貸額
		  wCreditCapitalAmt = SUM(CASE WHEN rt.wYearMthRN = 0 AND rt.wType = 'wCreditCapitalAmt' THEN rt.wAmount ELSE 0 END), --可簽額
		  wCreditAmtYellow = SUM(CASE WHEN rt.wYearMthRN = 0 AND rt.wType = 'wCreditAmtYellow' THEN rt.wAmount ELSE 0 END),   --營運額
		  wCreditAmtForeign = SUM(CASE WHEN rt.wYearMthRN = 0 AND rt.wType = 'wCreditAmtForeign' THEN rt.wAmount ELSE 0 END), --海外額
																									   --上月批額
		  wLastYearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 1 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END),
																									   --上兩個月批額
		  wLast2YearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 2 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END),
																									   --上三個月批額
		  wLast3YearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 3 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END),
																									   --60天批額
		  wLast4YearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 4 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END),
		  wLast5YearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 5 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END),
		  wLast6YearMthCredit = SUM(CASE WHEN rt.wYearMthRN = 6 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END),
		  wLast60daysCreditDiff = SUM(CASE WHEN rt.wYearMthRN = 7 AND rt.wType = 'wCreditDiff' THEN rt.wAmount ELSE 0 END)
	   FROM cteCreditRtn rt
	   GROUP BY rt.wAgentCodeIn
    )
    UPDATE sa
    SET
	   sa.wCreditAmt = rt.wCreditAmt,				  --信貸額
	   sa.wCreditCapitalAmt = rt.wCreditCapitalAmt,	  --可簽額
	   sa.wCreditAmtYellow = rt.wCreditAmtYellow,	  --營運額
	   sa.wCreditAmtForeign = rt.wCreditAmtForeign,	  --海外額
	   sa.wLastYearMthCredit = rt.wLastYearMthCredit,	  --上月批額
	   sa.wLast2YearMthCredit = rt.wLast2YearMthCredit, --上兩月批額
	   sa.wLast3YearMthCredit = rt.wLast3YearMthCredit, --上三月批額
	   sa.wLast4YearMthCredit = rt.wLast4YearMthCredit,
	   sa.wLast5YearMthCredit = rt.wLast5YearMthCredit,
	   sa.wLast6YearMthCredit = rt.wLast6YearMthCredit,
	   sa.wLast60daysCreditDiff = rt.wLast60daysCreditDiff,	  --60天批額
	   sa.wIsCredit = IIF(rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCreditAmtYellow > 0 OR rt.wCreditAmtForeign > 0,
					  'Y',
					  'N')
    FROM #sTmpAgentListAmt sa
    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    PRINT 5; PRINT dbo.fnUTC8Now();

    --SELECT * FROM #sTmpAgentListAmt AS stala WHERE stala.wAgentCodeIn = '9500028749';

    --今個月新批額    
    UPDATE sa
    SET sa.wIsNewCredit = IIF(sa.wLastYearMthCredit = 0 AND (wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign) > 0, 'Y', 'N')
    FROM #sTmpAgentListAmt sa;

    --SELECT * FROM #sTmpAgentListAmt AS stala;

    -- Rolling within Last 6 Mths
    WITH cteLastYearMthLst AS (
	   SELECT 
		  dbo.fnAddYearMth(@sCurYearMth, -1) AS wLastYearMth,
		  dbo.fnAddYearMth(@sCurYearMth, -2) AS wLast2YearMth,
		  dbo.fnAddYearMth(@sCurYearMth, -3) AS wLast3YearMth,
		  dbo.fnAddYearMth(@sCurYearMth, -4) AS wLast4YearMth
    ),
    cteRollingData AS
    (
	   SELECT
		  tl.wAgentCodeIn,
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
		  otds.wDate
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sUniAgentFollowLst AS tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    --AND otds.wDate
		    --BETWEEN @sLast180DaysDateTime AND @sCurDateTime
	   GROUP BY tl.wAgentCodeIn,
			  otds.wDate
	   UNION ALL
	   SELECT
		  tl.wAgentCodeIn,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
		  mabrd.wDate
	   FROM dbo.mAgentBalRollingDay mabrd WITH (NOLOCK)
	   INNER JOIN #sUniAgentFollowLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   --WHERE mabrd.wDate
	   --BETWEEN @sLast180DaysDateTime AND @sCurDateTime
	   GROUP BY tl.wAgentCodeIn,
			  mabrd.wDate
    ),
    cteLastRollingDate AS (
	   SELECT stala.wAgentCodeIn, MAX(rd.wDate) AS wDate 
	   FROM #sTmpAgentList AS stala
	   INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wLvlAgentCodeIn = stala.wAgentCodeIn
	   INNER JOIN cteRollingData AS rd ON rd.wAgentCodeIn = stgll.wAgentCodeIn
	   WHERE rd.wDate <= @sCurDateTime
	   GROUP BY stala.wAgentCodeIn
	   HAVING SUM(rd.wRollingHKD) > 0
    ),
	   -- cteLast180DaysRoll AS
    --(
	   --SELECT DISTINCT
		  --stgll.wLvlAgentCodeIn,
		  --stgll.wAgentCodeIn,
		  --ISNULL(cd.wRollingHKD, 0) AS wRollingHKD,
		  --cd.wDate
	   --FROM #sTmpAgentList AS stala
	   --INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wLvlAgentCodeIn = stala.wAgentCodeIn
	   --LEFT JOIN cteRollingData AS cd ON cd.wAgentCodeIn = stgll.wAgentCodeIn
    --),
	    cteTmpResult AS
    (
	   SELECT
		  l3m.wAgentCodeIn,
		  SUM(IIF(l3m.wYear + l3m.wMonth = @sCurYearMth, l3m.wRollingHKD, 0)) AS wRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLastYearMth, l3m.wRollingHKD, 0)) AS wLastYearMthRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLast2YearMth, l3m.wRollingHKD, 0)) AS wLast2YearMthRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLast3YearMth, l3m.wRollingHKD, 0)) AS wLast3YearMthRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLast4YearMth, l3m.wRollingHKD, 0)) AS wLast4YearMthRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLastYearMth, l3m.wWinLossHKD, 0)) AS wLastYearMthWinLossHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLast2YearMth, l3m.wWinLossHKD, 0)) AS wLast2YearMthWinLossHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLast3YearMth, l3m.wWinLossHKD, 0)) AS wLast3YearMthWinLossHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = ym.wLast4YearMth, l3m.wWinLossHKD, 0)) AS wLast4YearMthWinLossHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth = @sCurYearMth, l3m.wWinLossHKD, 0)) AS wWinLossHKD,
		  --0 AS wLast30DaysRollingHKD,
		  --0 AS wLast60DaysRollingHKD,
		  --0 AS wLast90DaysRollingHKD,
		  --0 AS wLast120DaysRollingHKD,
		  --0 AS wLast180DaysRollingHKD,
		  MIN(IIF(l3m.wYear + l3m.wMonth <> @sCurYearMth, l3m.wRollingHKD, 100000000)) AS wLast6YearMthMinRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth <> @sCurYearMth, 1, 0)) AS wCnt,
		  MAX(rd.wDate) AS wLastRollingDate,
		  MAX(IIF(l3m.wYear + l3m.wMonth <> @sCurYearMth, l3m.wRollingHKD, 0)) AS wLast6YearMthMaxRollingHKD
	   FROM #sAllYearMthRolling AS l3m
	   INNER JOIN cteLastYearMthLst AS ym ON 1 = 1
	   LEFT JOIN cteLastRollingDate AS rd ON rd.wAgentCodeIn = l3m.wAgentCodeIn
	   WHERE l3m.wYear + l3m.wMonth >= @sLast6YearMth
	   GROUP BY l3m.wAgentCodeIn
	   --UNION
	   --SELECT
		  --dr.wLvlAgentCodeIn AS wAgentCodeIn,
		  --0 AS wRollingHKD,
		  --0 AS wLastYearMthRollingHKD,
		  --0 AS wLast2YearMthRollingHKD,
		  --0 AS wLast3YearMthRollingHKD,
		  --0 AS wLast4YearMthRollingHKD,
		  --0 AS wLastYearMthWinLossHKD,
		  --0 AS wLast2YearMthWinLossHKD,
		  --0 AS wLast3YearMthWinLossHKD,
		  --0 AS wLast4YearMthWinLossHKD,
		  --0 AS wWinLossHKD,
		  --ISNULL(SUM(IIF(dr.wDate >= @sLast30DaysDateTime, dr.wRollingHKD, 0)), 0) AS wLast30DaysRollingHKD,
		  --ISNULL(SUM(IIF(dr.wDate >= @sLast60DaysDateTime, dr.wRollingHKD, 0)), 0) AS wLast60DaysRollingHKD,
		  --ISNULL(SUM(IIF(dr.wDate >= @sLast90DaysDateTime, dr.wRollingHKD, 0)), 0) AS wLast90DaysRollingHKD,
		  --ISNULL(SUM(IIF(dr.wDate >= @sLast120DaysDateTime, dr.wRollingHKD, 0)), 0) AS wLast120DaysRollingHKD,
		  --ISNULL(SUM(IIF(dr.wDate >= @sLast180DaysDateTime, dr.wRollingHKD, 0)), 0) AS wLast180DaysRollingHKD,
		  --0 AS wLast6YearMthMinRollingHKD,
		  --0 AS wCnt
	   --FROM cteLast180DaysRoll AS dr
	   --GROUP BY dr.wLvlAgentCodeIn
    )
    SELECT * INTO #sTmp180DaysN3MthRoll FROM cteTmpResult;

    --SELECT * FROM #sTmp180DaysN3MthRoll AS stdnmr WHERE stdnmr.wLast6YearMthMinRollingHKD >= 100000000;

    --SELECT * FROM #sTmp180DaysN3MthRoll;

    WITH cteResult AS
    (
	   SELECT
		  r.wAgentCodeIn,
		  SUM(r.wRollingHKD) AS wRollingHKD,
		  SUM(r.wLastYearMthRollingHKD) AS wLastYearMthRollingHKD,
		  SUM(r.wLast2YearMthRollingHKD) AS wLast2YearMthRollingHKD,
		  SUM(r.wLast3YearMthRollingHKD) AS wLast3YearMthRollingHKD,
		  SUM(r.wLast4YearMthRollingHKD) AS wLast4YearMthRollingHKD,
		  SUM(r.wWinLossHKD) AS wWinLossHKD,
		  SUM(r.wLastYearMthWinLossHKD) AS wLastYearMthWinLossHKD,
		  SUM(r.wLast2YearMthWinLossHKD) AS wLast2YearMthWinLossHKD,
		  SUM(r.wLast3YearMthWinLossHKD) AS wLast3YearMthWinLossHKD,
		  SUM(r.wLast4YearMthWinLossHKD) AS wLast4YearMthWinLossHKD,
		  --SUM(r.wLast30DaysRollingHKD) AS wLast30DaysRollingHKD,
		  SUM(r.wLast6YearMthMinRollingHKD) AS wLast6YearMthMinRollingHKD,
		  SUM(r.wCnt) AS wCnt,
		  MAX((r.wLastRollingDate)) AS wLastRollingDate
	   FROM #sTmp180DaysN3MthRoll AS r
	   GROUP BY r.wAgentCodeIn
    )
    UPDATE
	   stala
    SET
	   stala.wRollingHKD = r.wRollingHKD,
	   stala.wLastYearMthRollingHKD = r.wLastYearMthRollingHKD,
	   stala.wLast2YearMthRollingHKD = r.wLast2YearMthRollingHKD,
	   stala.wLast3YearMthRollingHKD = r.wLast3YearMthRollingHKD,
	   stala.wLast4YearMthRollingHKD = r.wLast4YearMthRollingHKD,
	   stala.wWinLossHKD = r.wWinLossHKD,
	   stala.wLastYearMthWinLossHKD = r.wLastYearMthWinLossHKD,
	   stala.wLast2YearMthWinLossHKD = r.wLast2YearMthWinLossHKD,
	   stala.wLast3YearMthWinLossHKD = r.wLast3YearMthWinLossHKD,
	   stala.wLast4YearMthWinLossHKD = r.wLast4YearMthWinLossHKD,
	   stala.wLastRollingDate = r.wLastRollingDate,
	   --stala.wLast30DaysRollingHKD = r.wLast30DaysRollingHKD,
	   stala.wSixMthW10MRolling = IIF(ISNULL(r.wLast6YearMthMinRollingHKD, 0) < 100000000 OR ISNULL(r.wCnt, 0) < 6, 'N', 'Y'),
	   stala.wRollingRatio = IIF(ISNULL(stala.wCreditAmt + stala.wCreditCapitalAmt + stala.wCreditAmtYellow + stala.wCreditAmtForeign, 0) = 0,
						    0,
						    ISNULL(r.wRollingHKD, 0) / (stala.wCreditAmt + stala.wCreditCapitalAmt + stala.wCreditAmtYellow + stala.wCreditAmtForeign)),
	   stala.wLastYearMthRollingRatio = IIF(ISNULL(stala.wLastYearMthCredit, 0) = 0,
									0,
									ISNULL(r.wLastYearMthRollingHKD, 0) / stala.wLastYearMthCredit),
	   stala.wLast2YearMthRollingRatio = IIF(ISNULL(stala.wLast2YearMthCredit, 0) = 0,
									 0,
									 ISNULL(r.wLast2YearMthRollingHKD, 0) / stala.wLast2YearMthCredit),
	   stala.wLast3YearMthRollingRatio = IIF(ISNULL(stala.wLast2YearMthCredit, 0) = 0,
									 0,
									 ISNULL(r.wLast3YearMthRollingHKD, 0) / stala.wLast2YearMthCredit)
    FROM #sTmpAgentListAmt AS stala
    LEFT JOIN cteResult AS r ON r.wAgentCodeIn = stala.wAgentCodeIn;

    WITH cteContactTran AS
    (
	   SELECT
		  ectp.wAgentCodeIn,
		  ssp.wYear + ssp.wMonth AS wYearMth,
		  ssp.RowNum AS wNumOfMth,
		  MAX(IIF(ect.wCategoryCd LIKE '%04%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact04, --04 華哥飯局
		  MAX(IIF(ect.wCategoryCd LIKE '%05%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact05, --05 總監飯局
		  MAX(IIF(ect.wCategoryCd LIKE '%01%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact01, --01 部門約見
		  MAX(IIF(ect.wCategoryCd LIKE '%03%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact03, --03 華哥約見
		  MAX(IIF(ect.wCategoryCd LIKE '%06%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact06, --06 總監約見
		  MAX(IIF(ect.wCategoryCd LIKE '%07%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact07, --07 高經理約見
		  MAX(IIF(ect.wCategoryCd LIKE '%08%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact08, --08 經理約見
		  MAX(IIF(ect.wCategoryCd LIKE '%09%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact09, --09 Cold Call 應酬
		  MAX(IIF(ect.wCategoryCd LIKE '%02%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact02, --02 部門應酬
		  MAX(IIF(ect.wCategoryCd LIKE '%10%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact10, --10 幕老應酬
		  MAX(IIF(ect.wCategoryCd LIKE '%11%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact11, --11 生日應酬
		  MAX(IIF(ect.wCategoryCd LIKE '%12%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact12, --12 戶口需求應酬
		  --MAX(IIF(ect.wCategoryCd LIKE '%04%', ect.wUpdDt, NULL)) AS wContact04UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%05%', ect.wUpdDt, NULL)) AS wContact05UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%01%', ect.wUpdDt, NULL)) AS wContact01UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%03%', ect.wUpdDt, NULL)) AS wContact03UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%06%', ect.wUpdDt, NULL)) AS wContact06UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%07%', ect.wUpdDt, NULL)) AS wContact07UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%08%', ect.wUpdDt, NULL)) AS wContact08UpdDT,
		  --MAX(IIF(ect.wCategoryCd LIKE '%09%', ect.wUpdDt, NULL)) AS wContactAllUpdDT,
		  MAX(IIF(ect.wCategoryCd LIKE '%04%' OR ect.wCategoryCd LIKE '%05%', ect.wUpdDt, NULL)) AS wContact0405UpdDT, --04 華哥飯局/05 總監飯局
		  MAX(IIF(ect.wCategoryCd LIKE '%04%' OR ect.wCategoryCd LIKE '%05%' OR
				  ect.wCategoryCd LIKE '%03%' OR ect.wCategoryCd LIKE '%06%', ect.wUpdDt, NULL)) AS wContact04050306UpdDT, --飯局/華哥約見/總監約見
		  MAX(	 IIF(ect.wCategoryCd LIKE '%04%'
				   OR ect.wCategoryCd LIKE '%05%'
				   OR ect.wCategoryCd LIKE '%01%'
				   OR ect.wCategoryCd LIKE '%03%'
				   OR ect.wCategoryCd LIKE '%06%'
				   OR ect.wCategoryCd LIKE '%07%'
				   OR ect.wCategoryCd LIKE '%08%', --飯局/約見
				   ect.wUpdDt,
				   NULL)
			) AS wContact01030405060708UpdDT,
		  MAX(IIF(ect.wCategoryCd LIKE '%04%'
				   OR ect.wCategoryCd LIKE '%05%'
				   OR ect.wCategoryCd LIKE '%01%'
				   OR ect.wCategoryCd LIKE '%03%'
				   OR ect.wCategoryCd LIKE '%06%'
				   OR ect.wCategoryCd LIKE '%07%'
				   OR ect.wCategoryCd LIKE '%08%'
				   OR ect.wCategoryCd LIKE '%09%'
				   OR ect.wCategoryCd LIKE '%02%'
				   OR ect.wCategoryCd LIKE '%10%'
				   OR ect.wCategoryCd LIKE '%11%'
				   OR ect.wCategoryCd LIKE '%12%' --飯局/約見/應酬
				   , ect.wUpdDt, NULL)) AS wContactAllUpdDT
	   FROM CRM.dbo.eContactTran AS ect
	   INNER JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
	   INNER JOIN #sTmpAgentListAmt AS stala ON stala.wAgentCodeIn = ectp.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS ssp ON 1 = 1
	   WHERE ect.wDateFrom
		    BETWEEN ssp.wStartDateTime AND ssp.wEndDateTime
		    AND ect.wStatus = 'A'
		    AND ect.wContactStatus <> 'CANCELLED'
	   GROUP BY ssp.wYear + ssp.wMonth,
			  ectp.wAgentCodeIn,
			  ssp.RowNum
    ),
    cteRefRID AS (
	   SELECT
		  d.wAgentCodeIn,
		  d.wYearMth,
		  MAX(d.wContact0405RID) AS wContact0405RID,
		  MAX(d.wContact04050306RID) AS wContact04050306RID,
		  MAX(d.wContact0103060708RID) AS wContact0103060708RID,
		  MAX(d.wContactAllRID) AS wContactAllRID
	   FROM
	   (   SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 ect.RowID AS wContact0405RID,
			 0 AS wContact04050306RID,
			 0 AS wContact0103060708RID,
			 0 AS wContactAllRID
		  FROM CRM.dbo.eContactTran AS ect
		  INNER JOIN cteContactTran AS ct ON ect.wUpdDt = ct.wContact0405UpdDT
		  UNION ALL
		  SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 0 AS wContact0405RID,
			 ect.RowID AS wContact04050306RID,
			 0 AS wContact0103060708RID,
			 0 AS wContactAllRID
		  FROM CRM.dbo.eContactTran AS ect
		  INNER JOIN cteContactTran AS ct ON ect.wUpdDt = ct.wContact04050306UpdDT
		  UNION ALL
		  SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 0 AS wContact0405RID,
			 0 AS wContact04050306RID,
			 ect.RowID AS wContact0103060708RID,
			 0 AS wContactAllRID
		  FROM CRM.dbo.eContactTran AS ect
		  INNER JOIN cteContactTran AS ct ON ect.wUpdDt = ct.wContact01030405060708UpdDT
		  UNION ALL
		  SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 0 AS wContact0405RID,
			 0 AS wContact04050306RID,
			 0 AS wContact0103060708RID,
			 ect.RowID AS wContactAllRID
		  FROM CRM.dbo.eContactTran AS ect
		  INNER JOIN cteContactTran AS ct ON ect.wUpdDt = ct.wContactAllUpdDT
	   ) AS d
	   GROUP BY d.wAgentCodeIn,
			  d.wYearMth
    )
    SELECT ct.wAgentCodeIn,
		 ct.wYearMth,
		 ct.wNumOfMth,
		 ct.wContact04,
		 ct.wContact05,
		 ct.wContact01,
		 ct.wContact03,
		 ct.wContact06,
		 ct.wContact07,
		 ct.wContact08,
		 ct.wContact09,
		 ct.wContact02,
		 ct.wContact10,
		 ct.wContact11,
		 ct.wContact12,
		 rid.wContact0405RID,
		 rid.wContact04050306RID,
		 rid.wContact0103060708RID,
		 rid.wContactAllRID
    INTO #sAllContactTran 
    FROM cteContactTran AS ct 
    LEFT JOIN cteRefRID AS rid ON rid.wAgentCodeIn = ct.wAgentCodeIn AND rid.wYearMth = ct.wYearMth;

    --SELECT * FROM #sAllContactTran;

    --SELECT TOP 100 * FROM #sTmpAgentListAmt AS stala WHERE stala.wAgentCodeIn = '3000028242' ORDER BY stala.wRollingHKD DESC;

    --SELECT * FROM #sTmpAgentListAmt AS stala;

    -- Contact   
/*	WITH    cteCurrMaxYearMthRoll AS
      (
  	   SELECT DISTINCT
  		  rr.wAgentCodeIn,
  		  rr.wYear,
  		  rr.wMonth,
  		  IIF(tala.wIsCurMthsContactMeeting = 'Y' OR tala.wIsCurMthsContactDinner = 'Y' OR tala.wIsCurMthsContactEntertain = 'Y' OR tala.wIsCurMthsContactEntry = 'Y', 'Y', 'N') AS wSecondGroupCode
  	   FROM #sAllYearMthRolling AS rr
  	   LEFT JOIN #sTmpAgentListAmt AS tala ON tala.wAgentCodeIn = rr.wAgentCodeIn
  	   WHERE rr.wRank = 1
  		    AND rr.wYear + rr.wMonth = @sCurYearMth
      )
      SELECT * INTO #sAgentMaxRollYearMth FROM cteCurrMaxYearMthRoll;
  
      INSERT INTO #sTmpData (	wGroupCode,
  						wSubGroupCode,
  						wHasContact,
  						wAgentCodeIn
  					 )
      SELECT 'ContactTypeCnt_BreakRecord', '', samrym.wSecondGroupCode, samrym.wAgentCodeIn FROM #sAgentMaxRollYearMth AS samrym;*/

	 PRINT 6; PRINT dbo.fnUTC8Now();

    --超過6個月轉碼過億從沒有飯局
    WITH cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wSixMthW10MRolling = 'Y'
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) = 'N'
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d
    WHERE @sMonthFromStartingDate >= 6;

    --超過2000萬批額從沒飯局
    WITH cteData AS
    ( --2000萬批額, 無飯局戶口
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE ISNULL(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCreditAmtForeign, 0) > 20000000
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) = 'N'
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '2', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --過2億轉碼連升三個月飯局
    WITH cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wLastYearMthRollingHKD > tala.wLast2YearMthRollingHKD
		    AND tala.wLast2YearMthRollingHKD > tala.wLast3YearMthRollingHKD
		    AND tala.wLast3YearMthRollingHKD > tala.wLast4YearMthRollingHKD
		    AND tala.wLastYearMthRollingHKD > 200000000
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '3', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d
    WHERE @sMonthFromStartingDate >= 4;

    --過千萬殺數連升三個月飯局
    WITH cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wLastYearMthWinLossHKD > tala.wLast2YearMthWinLossHKD
		    AND tala.wLast2YearMthWinLossHKD > tala.wLast3YearMthWinLossHKD
		    AND tala.wLast3YearMthWinLossHKD > tala.wLast4YearMthWinLossHKD
		    AND tala.wLastYearMthWinLossHKD > 10000000
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '4', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d
    WHERE @sMonthFromStartingDate >= 4;

    --當月殺數及轉碼排名名股東/代理/玩家飯局
    WITH cteCreditMaxDate AS
    (
	   SELECT
		  mac.wAgentCodeIn,
		  MAX(mac.wDate) AS wDate
	   FROM dbo.mAgentCredit AS mac
	   WHERE mac.wDate >= @sCurMonthStartDate
		    AND mac.wDate < @sCurMonthEndDate
	   GROUP BY mac.wAgentCodeIn
    ),
	    cteShareAgent AS
    (
	   SELECT mac.wAgentCodeIn
	   FROM dbo.mAgentCredit AS mac
	   INNER JOIN cteCreditMaxDate AS cmd ON cmd.wAgentCodeIn = mac.wAgentCodeIn
									 AND mac.wDate = cmd.wDate
	   WHERE mac.wCapitalAmt > 0
    )
    SELECT * INTO #sShareAgent FROM cteShareAgent;

    WITH cteAllMDAgent AS
    (
	   SELECT
		  CASE WHEN mac.wAgentCodeIn IS NOT NULL THEN 'SHARE' ELSE ISNULL(ma.wAgentType, '')END AS wType,
		  tama.wAgentCodeIn
	   FROM #sTmpAllMDAgent tama
	   INNER JOIN dbo.mAgent ma ON (ma.wAgentCodeIn = tama.wAgentCodeIn)
	   LEFT JOIN #sShareAgent mac ON (mac.wAgentCodeIn = ma.wAgentCodeIn)
    ),
	    cteAgentData AS
    (
	   SELECT DISTINCT
		  mda.wAgentCodeIn,
		  mda.wType,
		  ISNULL((stala.wRollingHKD), 0) AS wRollingHKD,
		  ISNULL((stala.wWinLossHKD), 0) AS wWinLossHKD
	   FROM #sTmpAgentListAmt AS stala
	   INNER JOIN cteAllMDAgent AS mda ON mda.wAgentCodeIn = stala.wAgentCodeIn
	   --GROUP BY mda.wAgentCodeIn,
			 -- mda.wType
    ),
	    cteRank AS
    (
	   SELECT
		  crwld.wAgentCodeIn,
		  crwld.wType,
		  crwld.wRollingHKD,
		  ROW_NUMBER() OVER (PARTITION BY crwld.wType ORDER BY crwld.wRollingHKD DESC, crwld.wAgentCodeIn) AS wRollingRank,
		  ROW_NUMBER() OVER (PARTITION BY crwld.wType ORDER BY crwld.wWinLossHKD DESC, crwld.wAgentCodeIn) AS wWinLossRank
	   FROM cteAgentData crwld
    ),
	    cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  cr.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM cteRank cr
	   INNER JOIN #sTmpAgentListAmt tala ON (tala.wAgentCodeIn = cr.wAgentCodeIn)
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE cr.wRollingRank <= 20
		    OR cr.wWinLossRank <= 0
	   GROUP BY cr.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '5', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --新批額客戶
    WITH cteData AS
    (
	   SELECT DISTINCT
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsNewCredit = 'Y'
		    --AND tala.wLastYearMthRollingRatio < 5
		    --AND tala.wLast2YearMthRollingRatio < 5
		    --AND tala.wLast3YearMthRollingRatio < 5
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '6', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --當月星級/批額客戶生日
    WITH cteData AS
    (
	   SELECT DISTINCT
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE (tala.wIsCredit = 'Y' OR tala.wMarketLevelType = 'STAR') AND tala.wIsBirthDayMth = 'Y'
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '1', '7', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --沒批額3個月平均轉碼過5000萬/1億3個月沒有 約見
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  1 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE (tala.wLastYearMthCredit = 0 AND tala.wLast2YearMthCredit = 0 AND tala.wLast3YearMthCredit = 0) 
	   AND ((tala.wLastYearMthRollingHKD + tala.wLast2YearMthRollingHKD + tala.wLast3YearMthRollingHKD) / 3) >= 50000000
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth BETWEEN 1 AND 3) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  2 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE (tala.wLastYearMthCredit = 0 AND tala.wLast2YearMthCredit = 0 AND tala.wLast3YearMthCredit = 0) 
	   AND ((tala.wLastYearMthRollingHKD + tala.wLast2YearMthRollingHKD + tala.wLast3YearMthRollingHKD) / 3) >= 100000000
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth BETWEEN 1 AND 3) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '2', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --沒批額單月轉碼過兩/億以上6個月沒有 約見 
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  3 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sTmp180DaysN3MthRoll AS stdnmr ON stdnmr.wAgentCodeIn = tala.wAgentCodeIn
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE (tala.wLastYearMthCredit = 0 AND tala.wLast2YearMthCredit = 0 AND tala.wLast3YearMthCredit = 0 AND tala.wLast4YearMthCredit = 0 AND tala.wLast5YearMthCredit = 0 AND tala.wLast6YearMthCredit = 0) 
	   AND @sMonthFromStartingDate >= 6
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth BETWEEN 1 AND 6) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
	   AND MAX(stdnmr.wLast6YearMthMaxRollingHKD) >= 100000000
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  4 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sTmp180DaysN3MthRoll AS stdnmr ON stdnmr.wAgentCodeIn = tala.wAgentCodeIn
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE (tala.wLastYearMthCredit = 0 AND tala.wLast2YearMthCredit = 0 AND tala.wLast3YearMthCredit = 0 AND tala.wLast4YearMthCredit = 0 AND tala.wLast5YearMthCredit = 0 AND tala.wLast6YearMthCredit = 0) 
	   AND @sMonthFromStartingDate >= 6
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth BETWEEN 1 AND 6) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
	   AND MAX(stdnmr.wLast6YearMthMaxRollingHKD) >= 200000000
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '2', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --客下約見名單
    WITH cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  CASE WHEN (MAX(tala.wLastYearMthWinLossHKD) / 10000) BETWEEN -1000 AND -300 THEN 1
			  WHEN (MAX(tala.wLastYearMthWinLossHKD) / 10000) BETWEEN -2000 AND -1000 THEN 2
			  WHEN (MAX(tala.wLastYearMthWinLossHKD) / 10000) < -2000 THEN 3
		  ELSE 0 END AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '3', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d WHERE d.wSubCategory <> 0;

    --大額無入場約見名單 60/90/180 天
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  1 AS wSubCategory,
		  tala.wLastRollingDate,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsHighDeposit = 'Y'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast60DaysDateTime
	   GROUP BY tala.wAgentCodeIn,
			  tala.wLastRollingDate
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  2 AS wSubCategory,
		  tala.wLastRollingDate,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsHighDeposit = 'Y'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast90DaysDateTime
	   GROUP BY tala.wAgentCodeIn,
			  tala.wLastRollingDate
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  3 AS wSubCategory,
		  tala.wLastRollingDate,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsHighDeposit = 'Y'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast180DaysDateTime
		    AND @sDayFromStartingDate >= 180
	   GROUP BY tala.wAgentCodeIn,
			  tala.wLastRollingDate
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '4', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;


    --星級約見名單 所有星級戶口, 60/90/120天無入場
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  1 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wMarketLevelType = 'STAR'
	   GROUP BY tala.wAgentCodeIn
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  2 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wMarketLevelType = 'STAR'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast60DaysDateTime
	   GROUP BY tala.wAgentCodeIn
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  3 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wMarketLevelType = 'STAR'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast90DaysDateTime
	   GROUP BY tala.wAgentCodeIn
	   UNION ALL
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  4 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wMarketLevelType = 'STAR'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast120DaysDateTime
		    AND @sDayFromStartingDate >= 120
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '5', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --轉碼下跌50%約見名單
    WITH cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE IIF(ISNULL(tala.wLast2YearMthRollingHKD, 0) <> 0, (tala.wLast2YearMthRollingHKD - tala.wLastYearMthRollingHKD) / tala.wLast2YearMthRollingHKD, 0) >= 0.5
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '6', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --新批額約見名單
    WITH cteData AS
    (
	   SELECT DISTINCT
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  1 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsNewCredit = 'Y'
			 AND FORMAT(tala.wLastRollingDate, 'yyyyMM') < @sCurYearMth
	   GROUP BY tala.wAgentCodeIn
	   UNION ALL
	   SELECT DISTINCT
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  2 AS wSubCategory,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE (tala.wLast2YearMthCredit = 0 AND tala.wLastYearMthCredit > 0)
		    AND tala.wLastYearMthRollingRatio < 5
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '7', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --所有批額戶口每月
    WITH cteData AS
    ( --30天無轉碼
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsCredit = 'Y'
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '8', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額戶口30天無轉碼約見
    WITH cteData AS
    ( --30天無轉碼
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsCredit = 'Y'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast30DaysDateTime
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '8', '2', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額戶口60天無轉碼約見
    WITH cteData AS
    ( --60天無轉碼
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsCredit = 'Y'
		    AND ISNULL(tala.wLastRollingDate, '') < @sLast60DaysDateTime
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '8', '3', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額戶口連續三個月不達5倍約見
    WITH cteData AS
    (
	   SELECT DISTINCT
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wIsCredit = 'Y'
		    AND tala.wLastYearMthRollingRatio < 5
		    AND tala.wLast2YearMthRollingRatio < 5
		    AND tala.wLast3YearMthRollingRatio < 5
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '8', '4', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額300以上3個月內或從沒 約見
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wLastYearMthCredit > = 3000000
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth BETWEEN 1 AND 3) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '8', '5', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額500以上12個月內或從沒 約見
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wLastYearMthCredit > = 5000000
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '8', '6', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d
    WHERE @sMonthFromStartingDate >= 12;

    --連續3個月轉碼下跌約見	   
    WITH cteData AS
    (
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR  sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   WHERE tala.wLast2YearMthRollingHKD > tala.wLastYearMthRollingHKD
              AND tala.wLast3YearMthRollingHKD > tala.wLast2YearMthRollingHKD
		    AND tala.wLast4YearMthRollingHKD > tala.wLast3YearMthRollingHKD
	   GROUP BY tala.wAgentCodeIn
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '9', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d
    WHERE @sMonthFromStartingDate >= 4;

    --12個月內或從沒約見名單
    WITH cteData AS
    ( 
	   SELECT
		  MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  tala.wAgentCodeIn,
		  MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   GROUP BY tala.wAgentCodeIn
	   HAVING MAX(IIF((sact.wNumOfMth > 0) AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) = 'N'
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn,
						wRefRID
					 )
    SELECT '10', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d
    WHERE @sMonthFromStartingDate >= 12;

    PRINT 7; PRINT dbo.fnUTC8Now();

    -- Advice & Complaint
    WITH cteAdviceAndComplaint AS
    (
	   SELECT
		  a.RowID,
		  IIF(a.wAdviceStatus IN ('CLOSE', 'CANCEL', 'REJECT'),
			 'CLOSE',
			 'OPEN') AS wStatus,
		  tal.wAgentCodeIn,
		  'REQUEST' AS wType,
		  12 AS wCategory,
		  2 AS wSubCategory,
		  a.wUpdDt,
		  a.wUpdBy
	   FROM CRM.dbo.eAdvice a WITH (NOLOCK)
	   INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = a.wAgentCodeIn
	   WHERE ((	a.wDate
		    BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate
			    AND IIF(a.wAdviceStatus IN ('CLOSE', 'CANCEL', 'REJECT'),
					  'CLOSE',
					  'OPEN') = 'CLOSE'
			)
			OR (IIF(a.wAdviceStatus IN ('CLOSE', 'CANCEL', 'REJECT'),
				  'CLOSE',
				  'OPEN') = 'OPEN' AND a.wDate <= @sCurMonthEndDate)
		    )
		    AND a.wStatus = 'A'
	   UNION ALL
	   SELECT
		  c.RowID,
		  IIF(c.wComplaintStatus IN ('RESOLVED', 'CANCEL'),
			 'CLOSE',
			 'OPEN') AS wStatus,
		  tal.wAgentCodeIn,
		  'COMPLAINT' AS wType,
		  12 AS wCategory,
		  1 AS wSubCategory,
		  c.wUpdDt,
		  c.wUpdBy
	   FROM CRM.dbo.eComplaint c WITH (NOLOCK)
	   INNER JOIN #sTmpAgentListAmt tal ON tal.wAgentCodeIn = c.wAgentCodeIn
	   WHERE ((	c.wTranDt
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			    AND IIF(c.wComplaintStatus IN ('RESOLVED', 'CANCEL'),
					  'CLOSE',
					  'OPEN') = 'CLOSE'
			)
			OR (IIF(c.wComplaintStatus IN ('RESOLVED', 'CANCEL'),
				  'CLOSE',
				  'OPEN') = 'OPEN' AND c.wTranDt <= @sCurMonthEndDate)
		    )
		    AND c.wStatus = 'A'
    )
    INSERT INTO #sRtn
    	   ( wAgentCodeIn,
    		wAgentCode_Display,
    		wAgentCName,
    		wNickName,
    		wMDBossCName,
    		wMDBossNickName,
    		wCategory,
    		wCategoryName,
    		wSubCategory,
    		wSubCategoryName,
    		wHasContact,
    		wAgentType,
    		wReferRid,
    		wType,
    		wUpdDt,
    		wUpdBy,
    		wUpdByCName )
    SELECT 
	   ma.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wCName AS wAgentCName,
	   ma.wNickName,
	   ISNULL(ma2.wCName, '') AS wMDBossCName,
	   ISNULL(ma2.wNickName, '') AS wMDBossNickName,
	   ac.wCategory AS wCategory,
	   ISNULL(sc.wCategoryName, '') AS wCategoryName,
	   ac.wSubCategory AS wSubCategory,
	   ISNULL(sc.wCriteria, '') AS wSubCategoryName,
	   IIF(ac.wStatus = 'CLOSE', 'Y', 'N') AS wHasContact,
	   CASE ma.wAgentType WHEN 'AGENT' THEN 'A' WHEN 'GAMBLERS' THEN 'P' ELSE '' END AS wAgentType,
	   ac.RowID AS wReferRid,
	   ac.wType AS wType,
	   ac.wUpdDt,
	   ISNULL(mu.wUsrId, '') AS wUpdBy,
	   ISNULL(mu.wCName, '') AS wUpdByCName
    FROM cteAdviceAndComplaint AS ac
    INNER JOIN dbo.mAgent AS ma ON ac.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN #sCategory AS sc ON sc.wCategory = ac.wCategory AND sc.wSubCategory = ac.wSubCategory
    LEFT JOIN dbo.mAgent AS ma2 ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
							AND ma2.wAuthIdentity = 'MDBOSS'
							AND ma2.wType = 'AUTH'
							AND ma2.wStatus = 'A'
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = ac.wUpdBy
    UNION ALL
    SELECT DISTINCT
	   std.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wCName AS wAgentCName,
	   ma.wNickName,
	   ISNULL(ma2.wCName, '') AS wMDBossCName,
	   ISNULL(ma2.wNickName, '') AS wMDBossNickName,
	   sc.wCategory AS wCategory,
	   ISNULL(sc.wCategoryName, '') AS wCategoryName,
	   sc.wSubCategory AS wSubCategory,
	   ISNULL(sc.wCriteria, '') AS wSubCategoryName,
	   std.wHasContact,
	   CASE ma.wAgentType WHEN 'AGENT' THEN 'A' WHEN 'GAMBLERS' THEN 'P' ELSE '' END AS wAgentType,
	   std.wRefRID AS wReferRid,
	   'CONTACT' AS wType,
	   ect.wUpdDt AS wUpdDt,
	   ISNULL(mu2.wUsrId, '') AS wUpdBy,
	   ISNULL(mu2.wCName, '') AS wUpdByCName
    FROM dbo.mAgent AS ma
    INNER JOIN #sTmpData AS std ON std.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN #sCategory AS sc ON sc.wCategory = std.wGroupCode AND sc.wSubCategory = std.wSubGroupCode
    LEFT JOIN dbo.mAgent AS ma2 ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
							AND ma2.wAuthIdentity = 'MDBOSS'
							AND ma2.wType = 'AUTH'
							AND ma2.wStatus = 'A'
    LEFT JOIN CRM.dbo.eContactTran AS ect ON ect.RowID = std.wRefRID
    LEFT JOIN dbo.mUsr AS mu2 ON mu2.RowID = ect.wUpdBy
	--ORDER BY std.wAgentCodeIn, scm.wCategory, wSubCategory;

	SELECT * FROM #sRtn AS sr;

	PRINT 8; PRINT dbo.fnUTC8Now();

    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sTmpAgentListAmt') IS NOT NULL
	   DROP TABLE #sTmpAgentListAmt;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpCurrRate') IS NOT NULL
	   DROP TABLE #sTmpCurrRate;
    IF OBJECT_ID('tempdb..#sUniAgentFollowLst') IS NOT NULL
	   DROP TABLE #sUniAgentFollowLst;
    IF OBJECT_ID('tempdb..#sAgentMaxRollYearMth') IS NOT NULL
	   DROP TABLE #sAgentMaxRollYearMth;
    IF OBJECT_ID('tempdb..#sAgentCodeType') IS NOT NULL
	   DROP TABLE #sAgentCodeType;
    IF OBJECT_ID('tempdb..#sAllRolling') IS NOT NULL
	   DROP TABLE #sAllRolling;
    IF OBJECT_ID('tempdb..#sContact') IS NOT NULL
	   DROP TABLE #sContact;
    IF OBJECT_ID('tempdb..#sMeetingDinner') IS NOT NULL
	   DROP TABLE #sMeetingDinner;
    IF OBJECT_ID('tempdb..#sTmpData') IS NOT NULL
	   DROP TABLE #sTmpData;
    IF OBJECT_ID('tempdb..#sCategory') IS NOT NULL
	   DROP TABLE #sCategory;
    IF OBJECT_ID('tempdb..#sTmp180DaysN3MthRoll') IS NOT NULL
	   DROP TABLE #sTmp180DaysN3MthRoll;
    IF OBJECT_ID('tempdb..#sTmpLastThreeYearMth') IS NOT NULL
	   DROP TABLE #sTmpLastThreeYearMth;
    IF OBJECT_ID('tempdb..#sAllYearMthRolling') IS NOT NULL
	   DROP TABLE #sAllYearMthRolling;
    IF OBJECT_ID('tempdb..#sTmpAllMDAgent') IS NOT NULL
	   DROP TABLE #sTmpAllMDAgent;
    IF OBJECT_ID('tempdb..#sShareAgent') IS NOT NULL
	   DROP TABLE #sShareAgent;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
	   DROP TABLE #sRtn;
    IF OBJECT_ID('tempdb..#sAllContactTran') IS NOT NULL
	   DROP TABLE #sAllContactTran;
END;




--SET STATISTICS IO, TIME OFF;











GO
GRANT EXECUTE ON  [spq].[GetManagementMonitorListV3] TO [ITUserSU]
GO
