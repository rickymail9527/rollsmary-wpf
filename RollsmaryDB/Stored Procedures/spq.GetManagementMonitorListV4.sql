SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetManagementMonitorListV4] (
/*
    修改Category時需同時修改 SP: apiGet.SUNMD_GetManagementCategory

    EXEC [spq].[GetManagementMonitorListV4] '2018-04-15', 'jj.lam'
*/
    @pCurDateTime AS DATETIME2(7),
    @pUsrId AS VARCHAR(40)  --AD Account
)
AS

--DECLARE @pCurDateTime AS DATETIME2 = '2018-12-31 10:00', --dbo.fnUTC8Now(),
--	   @pUsrId AS VARCHAR(15) = 'alvin'; --02060089, 02060121, 02030011

BEGIN
    SET NOCOUNT ON;

	if exists(select * from sys.servers where name = N'RMDB-RLM-DB01' and [catalog] = 'Rollsmary') BEGIN
		exec [RMDB-RLM-DB01].[Rollsmary].[spq].[GetManagementMonitorListV4] @pCurDateTime, @pUsrId
		Return;
	END

    PRINT 1; PRINT dbo.fnUTC8Now();

    /*For DBML*/
    DECLARE @sRtn TABLE (
	   wAgentCodeIn		  VARCHAR(14),
	   wAgentCode_Display	  NVARCHAR(30),
	   wAgentCName			  NVARCHAR(30),
	   wNickName			  NVARCHAR(40),
	   wMDBossCName		  NVARCHAR(30),
	   wMDBossNickName		  NVARCHAR(40),
	   wCategory			  VARCHAR(50),
	   wCategoryName		  NVARCHAR(200),
	   wSubCategory		  VARCHAR(50),
	   wSubCategoryName		  NVARCHAR(200),
	   wHasContact			  VARCHAR(50),
	   wAgentType			  VARCHAR(1),
	   wReferRid			  BIGINT,
	   wType				  VARCHAR(50),
	   wTypeName			  NVARCHAR(200),
	   wMDContactCategory	  VARCHAR(50),
	   wMDContactCategoryName  NVARCHAR(200),
	   wStatus			  VARCHAR(50),
	   wStatusName			  NVARCHAR(200),
	   wTheme				  NVARCHAR(MAX),
	   wRemark				  NVARCHAR(MAX),
	   wUpdDt				  DATETIME2,
	   wUpdBy				  VARCHAR(50),
	   wUpdByCName			  NVARCHAR(30),
	   wSorting			  INT,
	   wTypePriority		  INT,
	   wDeptCode			  VARCHAR(15),
	   wGroupID			  NVARCHAR(50),
	   wTeamRid			  BIGINT,
	   wTeamName			  NVARCHAR(40),
	   wUsrRid			  BIGINT,
	   wUsrCName			  NVARCHAR(30)
    );
    --SELECT * FROM @sRtn AS sr; RETURN;

    CREATE TABLE #sGetManagementMonitorListRtn (
	   wAgentCodeIn		  VARCHAR(14),
	   wAgentCode_Display	  NVARCHAR(30),
	   wAgentCName		  NVARCHAR(30),
	   wNickName			  NVARCHAR(40),
	   wMDBossCName		  NVARCHAR(30),
	   wMDBossNickName		  NVARCHAR(40),
	   wCategory			  VARCHAR(50),
	   wCategoryName		  NVARCHAR(200),
	   wSubCategory		  VARCHAR(50),
	   wSubCategoryName	  NVARCHAR(200),
	   wHasContact		  VARCHAR(50),
	   wAgentType			  VARCHAR(1),
	   wReferRid			  BIGINT,
	   wType				  VARCHAR(50),
	   wTypeName			  NVARCHAR(200),
	   wMDContactCategory	  VARCHAR(50),
	   wMDContactCategoryName NVARCHAR(200),
	   wUpdDt			  DATETIME2,
	   wUpdBy			  VARCHAR(50),
	   wUpdByCName		  NVARCHAR(30),
	   wStatus			  VARCHAR(50),
	   wStatusName		  NVARCHAR(200),
	   wTheme			  NVARCHAR(MAX),
	   wRemark			  NVARCHAR(MAX),
    );

    DECLARE
	   @sUsrRid  BIGINT		 = 0,	   -- bigint    
	   @sLineGrp NVARCHAR(10) = N'',	   -- nvarchar(10)
	   @sRole	   VARCHAR(30)	 = 'LEADER', -- varchar(30)
	   @sTeamRID BIGINT		 = 0; -- bigint     

    CREATE TABLE #sCategory
    (
	   wSorting INT,
	   wSubCategory VARCHAR(10),
	   wCategory VARCHAR(10),
	   wCategoryName NVARCHAR(50),
	   wCriteria NVARCHAR(255),
	   wTypeName NVARCHAR(50),
	   wMDContactCategoryName NVARCHAR(50),
	   wType VARCHAR(50),
	   wMDContactCategory VARCHAR(50)
    );
    INSERT INTO #sCategory
    VALUES
    (1 , 1, 1, N'飯局名單', N'超過六個月轉碼過億從沒 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (2 , 2, 1, N'飯局名單', N'超過2000萬批額從沒 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (3 , 3, 1, N'飯局名單', N'過2億轉碼連升 3個月 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (4 , 4, 1, N'飯局名單', N'過千萬殺數連升 3個月 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (5 , 5, 1, N'飯局名單', N'當月殺數及轉碼排名人股東/代理/玩家 飯局 [總監] ', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (6 , 6, 1, N'飯局名單', N'新批額客戶 飯局', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (7 , 7, 1, N'飯局名單', N'當月星級/批額客戶生日 飯局', N'飯局', N'業績優異接觸', 'DINNER', 'EXCELPERFCONTACT'),
    (9 , 1, 2, N'沒批額業績優越約見名單', N'沒批額3個月平均轉碼過5000萬以上3個月沒有 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (8 , 2, 2, N'沒批額業績優越約見名單', N'沒批額3個月平均轉碼過1億3個月沒有 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (11, 3, 2, N'沒批額業績優越約見名單', N'沒批額單月轉碼過億以上6個月無沒有 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (10, 4, 2, N'沒批額業績優越約見名單', N'沒批額單月轉碼過兩億以上6個月沒有 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (14, 1, 3, N'客下約見名單', N'客下HK$300到HK$1000萬 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (13, 2, 3, N'客下約見名單', N'客下HK$1000到HK$2000萬 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (12, 3, 3, N'客下約見名單', N'客下HK$2000萬以上 約見 ',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (30, 1, 4, N'大額無入場約見名單', N'大額60天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (29, 2, 4, N'大額無入場約見名單', N'大額90天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (28, 3, 4, N'大額無入場約見名單', N'大額180天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (15, 1, 5, N'星級約見名單', N'所有星級戶口每月 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (25, 2, 5, N'星級約見名單', N'星級60天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (24, 3, 5, N'星級約見名單', N'星級90天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (23, 4, 5, N'星級約見名單', N'星級120天無入場',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (22, 1, 6, N'轉碼下跌50%約見名單', N'上上月過億戶口上月轉碼下跌50% 約見 ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (31, 1, 7, N'新批額約見名單', N'上上月新批額-上月無轉碼',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (32, 2, 7, N'新批額約見名單', N'上上月新批額-上月轉碼不達5倍',N'應酬', N'不達標約見', 'ENTERTAIN', 'NOTSTANDARDCONTACT'),
    (16, 1, 8, N'批額約見名單', N'所有批額戶口每月 約見',N'約見', N'業績優異接觸', 'MEETING', 'EXCELPERFCONTACT'),
    (27, 2, 8, N'批額約見名單', N'批額戶口30天無轉碼 約見',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (18, 3, 8, N'批額約見名單', N'批額戶口60天無轉碼 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (19, 4, 8, N'批額約見名單', N'批額戶口連續 3個月不達五倍 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (26, 5, 8, N'批額約見名單', N'批額300以上3個月內或從沒 約見',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (17, 6, 8, N'批額約見名單', N'批額500以上12個月內或從沒 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (20, 1, 9, N'連續 3個月轉碼下跌約見名單', N'(批額/星級) 連續 3個月轉碼下跌 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (21, 1, 10, N'12個月內或從沒約見名單', N'(批額/星級) 12個月內或從沒 約見 [總監] ',N'約見', N'不達標約見', 'MEETING', 'NOTSTANDARDCONTACT'),
    (33, 1, 11, N'指定飯局名單', N'指定飯局',N'指定飯局', N'指定飯局', 'APPOINTDINNER', 'APPOINTCONTACT'),
    (98, 1, 12, N'投訴/意見/需求', N'投訴',N'投訴', N'','COMPLAINT',''),
    (99, 2, 12, N'投訴/意見/需求', N'意見/需求',N'意見/需求', N'','REQUEST','');

    CREATE TABLE #sTypePriority (
	   wPriority INT,
	   wType VARCHAR(50)
    );
    INSERT INTO #sTypePriority
    	   ( wPriority, wType )
    VALUES
	   (1, 'DINNER'), 
	   (2, 'MEETING'), 
	   (3, 'ENTERTAIN'),
	   (7, 'APPOINTDINNER'),
	   (8, 'COMPLAINT'),
	   (9, 'REQUEST');

    --CREATE TABLE #sTmpData (
	   --wGroupCode	  VARCHAR(50),
	   --wSubGroupCode VARCHAR(50),
	   --wHasContact	  VARCHAR(50),
	   --wAgentCodeIn  VARCHAR(14),
	   --wRefRID	  BIGINT
    --);

    DECLARE
	   @sYearMth		  VARCHAR(6),
	   @sCurYearMth		  VARCHAR(6),
	   @sCurDateTime		  DATETIME2(7),
	   @sCurMonthStartDate	  DATE,
	   @sCurMonthStartDateTime DATETIME2(7),
	   @sCurMonthEndDateTime	  DATETIME2(7),
	   @sCurMonthEndDate	  DATE,
	   @sIsCurrent			  VARCHAR(1)  = 'Y',
	   --@sLast30DaysDateTime	  DATETIME2(7),
	   --@sLast60DaysDateTime	  DATETIME2(7),
	   --@sLast90DaysDateTime	  DATETIME2(7),
	   --@sLast120DaysDateTime	  DATETIME2(7),
	   --@sLast180DaysDateTime	  DATETIME2(7),
	   --@sLastYearMth		  VARCHAR(6),
	   --@sLast3YearMth		  VARCHAR(6),
	   --@sLast6YearMth		  VARCHAR(6),
	   @sLast12YearMth		  VARCHAR(6),
	   --@sUseArch			  VARCHAR(1),
	   --@sCnt				  INT,
	   @sDefaultMainCompNo	  INT	    = 95, --直接用澳門中央賬房來獲取時間，因為每個月的31號都算下一個月
	   @sDefaultMainCageCodeIn VARCHAR(14) = '9500000001';

    SELECT @sYearMth = dbo.GetMDYearMthByDate(@pCurDateTime);

    --SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sYearMth, '01'));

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
    --SET @sLast30DaysDateTime = DATEADD(DAY, -30, @sCurDateTime);
    --SET @sLast60DaysDateTime = DATEADD(DAY, -60, @sCurDateTime);
    --SET @sLast90DaysDateTime = DATEADD(DAY, -90, @sCurDateTime);
    --SET @sLast120DaysDateTime = DATEADD(DAY, -120, @sCurDateTime);
    --SET @sLast180DaysDateTime = DATEADD(DAY, -180, @sCurDateTime);

    --PRINT @sLast60DaysDateTime;
    --PRINT @sLast30DaysDateTime;
    PRINT @sCurDateTime;
    PRINT @sYearMth;

    -- Last YearMth
    --SET @sLastYearMth = FORMAT(DATEADD(MONTH, -1, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    ---- Last 3 YearMth
    --SET @sLast3YearMth = FORMAT(DATEADD(MONTH, -3, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    ---- Last 6 YearMth
    --SET @sLast6YearMth = FORMAT(DATEADD(MONTH, -6, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    -- Last 12 YearMth
    SET @sLast12YearMth = FORMAT(DATEADD(MONTH, -12, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');

    --PRINT @sLast6YearMth;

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
    --CREATE TABLE #sTmpCurrRate (
	   --wCurrCode VARCHAR(3),
	   --wFxRate   DECIMAL(18, 6)
    --);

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
    --CREATE TABLE #sTmpLastSixYearMth (
	   --RowNum		   INT IDENTITY(0, 1) NOT NULL,
	   --wYearMth	   VARCHAR(6),
	   --wStartDate	   DATE,
	   --wEndDate	   DATE,
	   --wStartDateTime DATETIME2,
	   --wEndDateTime   DATETIME2
    --);

    --當前所有貨幣換成港幣的匯率
    --INSERT INTO #sTmpCurrRate (   wCurrCode,
				--		    wFxRate
				--		)
    --SELECT wCurrCode, wFxRate FROM dbo.fnGetCurrList_All('', 'HKD', @sCurYearMth, '');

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

   -- -- Last 6 Months for credit
   -- INSERT INTO #sTmpLastSixYearMth (	  wYearMth,
			--					  wStartDate,
			--					  wEndDate,
			--					  wStartDateTime,
			--					  wEndDateTime
			--				   )
   -- SELECT
	  -- ssp.wYear + ssp.wMonth,
	  -- ssp.wStartDate,
	  -- ssp.wEndDate,
	  -- ssp.wStartDateTime,
	  -- ssp.wEndDateTime
   -- FROM #sSettlePeriod AS ssp
   -- WHERE ssp.wYear + ssp.wMonth >= @sLast6YearMth
   -- ORDER BY ssp.wYear + ssp.wMonth DESC;

   -- -- Last 60 Days for credit
   -- INSERT INTO #sTmpLastSixYearMth (   wYearMth,
			--					  wStartDate,
			--					  wEndDate,
			--					  wStartDateTime,
			--					  wEndDateTime
			--				   )
   -- VALUES (
			--'',
			--@sLast60DaysDateTime,
			--DATEADD(DAY, -1, @sCurMonthStartDate),
			--@sLast60DaysDateTime,
			--DATEADD(SECOND, -1, @sCurMonthStartDateTime)
		 --);

    PRINT 1.2; PRINT dbo.fnUTC8Now();

    --SELECT * FROM #sTmpLastSixYearMth AS stltym;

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

    SELECT DISTINCT stal.wAgentCodeIn INTO #sAgentLst FROM #sTmpAgentList AS stal;

    --SELECT DISTINCT
	   --mmmml.wDate,
	   --mmmml.wAgentCodeIn,
	   --mmmml.wAgentCode_Display,
	   --mmmml.wAgentCName,
	   --mmmml.wNickName,
	   --mmmml.wAgentType,
	   --mmmml.wMDBossCName,
	   --mmmml.wMDBossNickName,
	   --mmmml.wCategory,
	   --mmmml.wCategoryName,
	   --mmmml.wSubCategory,
	   --mmmml.wSubCategoryName,
	   --mmmml.wType,
	   --mmmml.wTypeName,
	   --mmmml.wMDContactCategory,
	   --mmmml.wMDContactCategoryName
    --INTO #sManagementMonitorList
    --FROM dbo.mMDManagementMonitorList AS mmmml
    --INNER JOIN #sAgentLst AS sal ON sal.wAgentCodeIn = mmmml.wAgentCodeIn
    --WHERE mmmml.wDate = CAST(@pCurDateTime AS DATE);

    --SELECT * FROM #sManagementMonitorList AS smml;

	SELECT ect.RowID, ect.wCategoryCd, ect.wContactStatus, ect.wStatus, ect.wUpdDt,ect.wDateFrom
	INTO #sContactTran
	FROM #sAgentLst stala
	INNER JOIN CRM.dbo.eContactTranParticipant AS ectp ON stala.wAgentCodeIn = ectp.wAgentCodeIn
	INNER JOIN CRM.dbo.eContactTran AS ect ON ectp.wContactTranRid = ect.RowID

    ;WITH cteContactTran AS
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
		  MAX(IIF(ect.wCategoryCd LIKE '%13%' AND ect.wContactStatus = 'FINISHED', 'Y', 'N')) AS wContact13, --13 指定飯局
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
	   --INTO #sContactTranSum
	   FROM #sContactTran AS ect
	   INNER JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
	   INNER JOIN #sAgentLst AS stala ON stala.wAgentCodeIn = ectp.wAgentCodeIn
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
		  FROM cteContactTran AS ct
		  INNER JOIN Crm.dbo.eContactTran AS ect ON ect.wUpdDt = ct.wContact0405UpdDT
		  UNION ALL
		  SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 0 AS wContact0405RID,
			 ect.RowID AS wContact04050306RID,
			 0 AS wContact0103060708RID,
			 0 AS wContactAllRID
		  FROM cteContactTran AS ct
		  INNER JOIN Crm.dbo.eContactTran AS ect ON ect.wUpdDt = ct.wContact04050306UpdDT
		  UNION ALL
		  SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 0 AS wContact0405RID,
			 0 AS wContact04050306RID,
			 ect.RowID AS wContact0103060708RID,
			 0 AS wContactAllRID
		  FROM cteContactTran AS ct
		  INNER JOIN Crm.dbo.eContactTran AS ect ON ect.wUpdDt = ct.wContact01030405060708UpdDT
		  UNION ALL
		  SELECT
			 ct.wAgentCodeIn,
			 ct.wYearMth,
			 0 AS wContact0405RID,
			 0 AS wContact04050306RID,
			 0 AS wContact0103060708RID,
			 ect.RowID AS wContactAllRID
		  FROM cteContactTran AS ct
		  INNER JOIN Crm.dbo.eContactTran AS ect ON ect.wUpdDt = ct.wContactAllUpdDT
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

    --SELECT TOP 100 * FROM #sAgentLst AS stala WHERE stala.wAgentCodeIn = '3000028242' ORDER BY stala.wRollingHKD DESC;

    --SELECT * FROM #sAgentLst AS stala;

    -- Contact   
/*	WITH    cteCurrMaxYearMthRoll AS
      (
  	   SELECT DISTINCT
  		  rr.wAgentCodeIn,
  		  rr.wYear,
  		  rr.wMonth,
  		  IIF(tala.wIsCurMthsContactMeeting = 'Y' OR tala.wIsCurMthsContactDinner = 'Y' OR tala.wIsCurMthsContactEntertain = 'Y' OR tala.wIsCurMthsContactEntry = 'Y', 'Y', 'N') AS wSecondGroupCode
  	   FROM #sAllYearMthRolling AS rr
  	   LEFT JOIN #sAgentLst AS tala ON tala.wAgentCodeIn = rr.wAgentCodeIn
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
    --WITH cteData AS
    --(
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --超過2000萬批額從沒飯局
    --WITH cteData AS
    --( --2000萬批額, 無飯局戶口
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '2', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --過2億轉碼連升三個月飯局
    --WITH cteData AS
    --(
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '3', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --過千萬殺數連升三個月飯局
    --WITH cteData AS
    --(
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '4', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --當月殺數及轉碼排名名股東/代理/玩家飯局
    --WITH cteCreditMaxDate AS
    --(
	   --SELECT
		  --mac.wAgentCodeIn,
		  --MAX(mac.wDate) AS wDate
	   --FROM dbo.mAgentCredit AS mac
	   --WHERE mac.wDate >= @sCurMonthStartDate
		  --  AND mac.wDate < @sCurMonthEndDate
	   --GROUP BY mac.wAgentCodeIn
    --),
	   -- cteShareAgent AS
    --(
	   --SELECT mac.wAgentCodeIn
	   --FROM dbo.mAgentCredit AS mac
	   --INNER JOIN cteCreditMaxDate AS cmd ON cmd.wAgentCodeIn = mac.wAgentCodeIn
				--					 AND mac.wDate = cmd.wDate
	   --WHERE mac.wCapitalAmt > 0
    --)
    --SELECT * INTO #sShareAgent FROM cteShareAgent;

    --WITH cteData AS
    --(
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '5', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --新批額客戶
    --WITH cteData AS
    --(
	   --SELECT DISTINCT
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '6', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --當月星級/批額客戶生日
    --WITH cteData AS
    --(
	   --SELECT DISTINCT
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0405RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '1', '7', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --沒批額3個月平均轉碼過5000萬/1億3個月沒有 約見
    --WITH cteData AS
    --( 
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --1 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
	   --UNION ALL
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --2 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn	   
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '2', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --沒批額單月轉碼過兩/億以上6個月沒有 約見 
    --WITH cteData AS
    --( 
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --3 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
	   --UNION ALL
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --4 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '2', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --客下約見名單
    --WITH cteData AS
    --(
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --1 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
	   --UNION ALL
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --2 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
	   --UNION ALL
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --3 AS wSubCategory,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '3', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d WHERE d.wSubCategory <> 0;

    --大額無入場約見名單 60/90/180 天
   -- WITH cteData AS
   -- ( 
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 1 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
	  -- UNION ALL
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 2 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
	  -- UNION ALL
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 3 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '4', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;


    --星級約見名單 所有星級戶口, 60/90/120天無入場
   -- WITH cteData AS
   -- ( 
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 1 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
	  -- UNION ALL
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 2 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
	  -- UNION ALL
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 3 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
	  -- UNION ALL
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- 4 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '5', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --轉碼下跌50%約見名單
   -- WITH cteData AS
   -- (
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '6', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --新批額約見名單
   -- WITH cteData AS
   -- (
	  -- SELECT DISTINCT
		 -- tala.wAgentCodeIn,
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- 1 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
	  -- UNION ALL
	  -- SELECT DISTINCT
		 -- tala.wAgentCodeIn,
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y' OR 
			--sact.wContact02 = 'Y' OR sact.wContact09 = 'Y' OR sact.wContact10 = 'Y' OR sact.wContact11 = 'Y' OR sact.wContact12 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- 2 AS wSubCategory,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContactAllRID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '7', wSubCategory, d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --所有批額戶口每月
   -- WITH cteData AS
   -- ( --30天無轉碼
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '8', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額戶口30天無轉碼約見
   -- WITH cteData AS
   -- ( --30天無轉碼
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '8', '2', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額戶口60天無轉碼約見
    --WITH cteData AS
    --( --60天無轉碼
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '8', '3', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額戶口連續三個月不達5倍約見
    --WITH cteData AS
    --(
	   --SELECT DISTINCT
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '8', '4', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額300以上3個月內或從沒 約見
   -- WITH cteData AS
   -- ( 
	  -- SELECT
		 -- MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR 
			--sact.wContact01 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y' OR sact.wContact07 = 'Y' OR sact.wContact08 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		 -- tala.wAgentCodeIn,
		 -- MAX(IIF(sact.wNumOfMth = 0, sact.wContact0103060708RID, 0)) AS wRefRID
	  -- FROM #sAgentLst tala
	  -- INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	  -- GROUP BY tala.wAgentCodeIn
   -- )
   -- INSERT INTO #sTmpData (	 wGroupCode,
			--			wSubGroupCode,
			--			wHasContact,
			--			wAgentCodeIn,
			--			wRefRID
			--		 )
   -- SELECT '8', '5', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --批額500以上12個月內或從沒 約見
    --WITH cteData AS
    --( 
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '8', '6', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --連續3個月轉碼下跌約見	   
    --WITH cteData AS
    --(
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR  sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '9', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    --12個月內或從沒約見名單
    --WITH cteData AS
    --( 
	   --SELECT
		  --MAX(IIF(sact.wNumOfMth = 0 AND (sact.wContact04 = 'Y' OR sact.wContact05 = 'Y' OR sact.wContact03 = 'Y' OR sact.wContact06 = 'Y'), 'Y', 'N')) AS wSecondGroupCode,
		  --tala.wAgentCodeIn,
		  --MAX(IIF(sact.wNumOfMth = 0, sact.wContact04050306RID, 0)) AS wRefRID
	   --FROM #sAgentLst tala
	   --INNER JOIN #sAllContactTran AS sact ON sact.wAgentCodeIn = tala.wAgentCodeIn
	   --GROUP BY tala.wAgentCodeIn	   
    --)
    --INSERT INTO #sTmpData (	 wGroupCode,
				--		wSubGroupCode,
				--		wHasContact,
				--		wAgentCodeIn,
				--		wRefRID
				--	 )
    --SELECT '10', '1', d.wSecondGroupCode, d.wAgentCodeIn, d.wRefRID FROM cteData AS d;

    PRINT 7; PRINT dbo.fnUTC8Now();

    --指定飯局
    WITH cteData AS
    (
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY esd.RowID ORDER BY ect.wDateFrom) AS RN,
		  esd.RowID,
		  esd.wTheme,
		  esd.wRemark,
		  tala.wAgentCodeIn,
		  ect.wContactStatus,
		  ect.RowID AS wRefRID,
		  ect.wUpdBy,
		  ect.wUpdDt
	   FROM #sAgentLst tala
	   INNER JOIN dbo.eSpecifyDinner AS esd ON esd.wAgentCodeIn = tala.wAgentCodeIn
	   LEFT JOIN CRM.dbo.eContactTran AS ect ON ect.wCategoryCd LIKE '%13%'
									    AND esd.wCurDateTime <= ect.wDateFrom
	   LEFT JOIN CRM.dbo.eContactTranParticipant AS ectp ON ectp.wContactTranRid = ect.RowID
												 AND ectp.wAgentCodeIn = esd.wAgentCodeIn
	   WHERE (   esd.wCurDateTime
		    BETWEEN @sCurMonthStartDateTime AND @sCurMonthEndDateTime
			   OR ISNULL(ect.wContactStatus, '') IN ('', 'INPROGRESS', 'PENDING')
		    )
    ),
	    cteTmpResult AS
    (
	   SELECT
		  d.wAgentCodeIn,
		  d.wTheme,
		  d.wRemark,
		  11 AS wCategory,
		  1 AS wSubCategory,
		  d.wContactStatus,
		  d.wRefRID,
		  d.wUpdBy,
		  d.wUpdDt
	   FROM cteData AS d
	   WHERE RN = 1
    )
    SELECT * INTO #sAppointDinner FROM cteTmpResult;    

    -- Advice & Complaint
    WITH cteAdviceAndComplaint AS
    (
	   SELECT
		  a.RowID,
		  IIF(a.wAdviceStatus IN ('CLOSE', 'CANCEL', 'REJECT'),
			 'CLOSE',
			 'OPEN') AS wOCStatus,
		  tal.wAgentCodeIn,
		  'REQUEST' AS wType,
		  12 AS wCategory,
		  2 AS wSubCategory,
		  a.wUpdDt,
		  a.wUpdBy,
		  a.wAdviceStatus AS wStatus,
		  mlu.wTitle AS wStatusName,
		  a.wRefNo + ' ' + a.wAim AS wTheme
	   FROM CRM.dbo.eAdvice a WITH (NOLOCK)
	   INNER JOIN #sAgentLst tal ON tal.wAgentCodeIn = a.wAgentCodeIn
	   LEFT JOIN CRM.dbo.mLookUp AS mlu ON mlu.wCode = a.wAdviceStatus AND mlu.wType = 'ADVICE_STATUS' AND mlu.wLangCd = 'zh-tw'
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
			 'OPEN') AS wOCStatus,
		  tal.wAgentCodeIn,
		  'COMPLAINT' AS wType,
		  12 AS wCategory,
		  1 AS wSubCategory,
		  c.wUpdDt,
		  c.wUpdBy,
		  c.wComplaintStatus AS wStatus,
		  mlu.wTitle AS wStatusName,
		  c.wRefNo + c.wIntroduction AS wTheme
	   FROM CRM.dbo.eComplaint c WITH (NOLOCK)
	   INNER JOIN #sAgentLst tal ON tal.wAgentCodeIn = c.wAgentCodeIn
	   LEFT JOIN CRM.dbo.mLookUp AS mlu ON mlu.wCode = c.wComplaintStatus AND mlu.wType = 'OTHER_COMPLAINT' AND mlu.wLangCd = 'zh-tw'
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
    INSERT INTO #sGetManagementMonitorListRtn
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
    		wTypeName,
    		wMDContactCategory,
    		wMDContactCategoryName,
    		wUpdDt,
    		wUpdBy,
    		wUpdByCName,
		wStatus,
		wStatusName,
		wTheme,
		wRemark )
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
	   IIF(ac.wOCStatus = 'CLOSE', 'Y', 'N') AS wHasContact,
	   CASE ma.wAgentType WHEN 'AGENT' THEN 'A' WHEN 'GAMBLERS' THEN 'P' ELSE '' END AS wAgentType,
	   ac.RowID AS wReferRid,
	   sc.wType,
		 sc.wTypeName,
		 sc.wMDContactCategory,
		 sc.wMDContactCategoryName,
	   ac.wUpdDt,
	   ISNULL(mu.wUsrId, '') AS wUpdBy,
	   ISNULL(mu.wCName, '') AS wUpdByCName,
	   ISNULL(ac.wStatus, '') AS wStatus,
	   ISNULL(ac.wStatusName, '') AS wStatusName,
	   ISNULL(dbo.fnTrim(ac.wTheme), '') AS wTheme,
	   '' AS wRemark
    FROM cteAdviceAndComplaint AS ac
    INNER JOIN dbo.mAgent AS ma ON ac.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN #sCategory AS sc ON sc.wCategory = ac.wCategory AND sc.wSubCategory = ac.wSubCategory
    LEFT JOIN dbo.mAgent AS ma2 ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
							AND ma2.wAuthIdentity = 'MDBOSS'
							AND ma2.wType = 'AUTH'
							AND ma2.wStatus = 'A'
    LEFT JOIN dbo.mUsr AS mu ON mu.RowID = ac.wUpdBy
   -- UNION ALL
   -- SELECT 
		 --smml.wAgentCodeIn,
		 --smml.wAgentCode_Display,
		 --smml.wAgentCName,
		 --smml.wNickName,
		 --smml.wMDBossCName,
		 --smml.wMDBossNickName,
		 --smml.wCategory,
		 --smml.wCategoryName,
		 --smml.wSubCategory,
		 --smml.wSubCategoryName,
		 --ISNULL(std.wHasContact, 'N') AS wHasContact,
		 --smml.wAgentType,
		 --ISNULL(std.wRefRID, 0) AS wRefRID,
		 --smml.wType,
		 --smml.wTypeName,
		 --smml.wMDContactCategory,
		 --smml.wMDContactCategoryName,
		 --ect.wUpdDt AS wUpdDt,
		 --ISNULL(mu2.wUsrId, '') AS wUpdBy,
		 --ISNULL(mu2.wCName, '') AS wUpdByCName,
		 --ISNULL(ect.wContactStatus, '') AS wStatus,
		 --ISNULL(mlu.wTitle, '') AS wStatusName, 
		 --'' AS wTheme,
		 --'' AS wRemark
   -- FROM #sManagementMonitorList AS smml
   -- LEFT JOIN #sTmpData AS std ON std.wAgentCodeIn = smml.wAgentCodeIn AND std.wGroupCode = smml.wCategory AND std.wSubGroupCode = smml.wSubCategory
   -- LEFT JOIN CRM.dbo.eContactTran AS ect ON ect.RowID = std.wRefRID
   -- LEFT JOIN CRM.dbo.mLookUp AS mlu ON mlu.wCode = ect.wContactStatus AND mlu.wType = 'CONTACT_TRAN_STATUS' AND mlu.wLangCd = 'zh-tw'
   -- LEFT JOIN dbo.mUsr AS mu2 ON mu2.RowID = ect.wUpdBy
    UNION ALL
    SELECT 
		 ma.wAgentCodeIn,
		 ma.wAgentCode_Display,
		 ma.wCName AS wAgentCName,
		 ma.wNickName,
		 ISNULL(ma2.wCName, '') AS wMDBossCName,
		 ISNULL(ma2.wNickName, '') AS wMDBossNickName,
		 sc.wCategory,
		 sc.wCategoryName,
		 sc.wSubCategory,
		 sc.wCriteria,
		 IIF(ISNULL(smml.wContactStatus, '') = 'FINISHED', 'Y', 'N') AS wHasContact,
		 CASE ma.wAgentType WHEN 'AGENT' THEN 'A' WHEN 'GAMBLERS' THEN 'P' ELSE '' END AS wAgentType,
		 ISNULL(smml.wRefRID, 0) AS wRefRID,
		 sc.wType,
		 sc.wTypeName,
		 sc.wMDContactCategory,
		 sc.wMDContactCategoryName,
		 smml.wUpdDt AS wUpdDt,
		 ISNULL(mu2.wUsrId, '') AS wUpdBy,
		 ISNULL(mu2.wCName, '') AS wUpdByCName,
		 ISNULL(smml.wContactStatus, '') AS wStatus,
		 ISNULL(mlu.wTitle, '') AS wStatusName,
		 smml.wTheme,
		 smml.wRemark
    FROM #sAppointDinner AS smml
    INNER JOIN dbo.mAgent AS ma ON smml.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN CRM.dbo.mLookUp AS mlu ON mlu.wCode = smml.wContactStatus AND mlu.wType = 'CONTACT_TRAN_STATUS' AND mlu.wLangCd = 'zh-tw'
    LEFT JOIN dbo.mUsr AS mu2 ON mu2.RowID = smml.wUpdBy
    LEFT JOIN #sCategory AS sc ON sc.wCategory = smml.wCategory AND sc.wSubCategory = smml.wSubCategory
    LEFT JOIN dbo.mAgent AS ma2 ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
							AND ma2.wAuthIdentity = 'MDBOSS'
							AND ma2.wType = 'AUTH'
							AND ma2.wStatus = 'A';

    -- Return Result
    WITH cteAgentFollow AS (
	   SELECT DISTINCT
		  ROW_NUMBER() OVER (PARTITION BY maf.wAgentCodeIn ORDER BY mafd.wUsrRid) AS RN,
		  md.wDeptCode_CRM AS wDeptCode,
		  mt.wGroupID,
		  mt.RowId AS wTeamRid,
		  mt.wName AS wTeamName,
		  meb.RowID AS wUsrRid,
		  meb.wCName AS wUsrCName,
		  maf.wAgentCodeIn
	   FROM dbo.mAgentFollow AS maf
	   LEFT JOIN dbo.mAgentFollowDtl AS mafd ON mafd.wAgentFollowRid = maf.RowID
	   LEFT JOIN dbo.mTeam AS mt ON mt.RowId = maf.wTeamRid
	   LEFT JOIN dbo.mDepartment AS md ON md.RowID = maf.wDeptRid
	   LEFT JOIN dbo.mUsr AS meb ON meb.RowID = mafd.wUsrRid
	   WHERE maf.wStatus = 'A'
		    AND maf.wYearMth = ''
		    AND mafd.wStatus = 'A'
		    AND mafd.wYearMth = ''
		    AND mafd.wIsMainInCharge = 'Y'
		    AND mt.wStatus = 'A'
		    AND mt.wYearMth = ''
		    AND md.wDeptCode_CRM = 'MD'
    )
    SELECT
	   sr.wAgentCodeIn,
	   sr.wAgentCode_Display,
	   sr.wAgentCName,
	   sr.wNickName,
	   sr.wMDBossCName,
	   sr.wMDBossNickName,
	   sr.wCategory,
	   sr.wCategoryName,
	   sr.wSubCategory,
	   sr.wSubCategoryName,
	   sr.wHasContact,
	   sr.wAgentType,
	   sr.wReferRid,
	   sr.wType,
	   sr.wTypeName,
	   sr.wMDContactCategory,
	   sr.wMDContactCategoryName,
	   sr.wUpdDt,
	   sr.wUpdBy,
	   sr.wUpdByCName,
	   sr.wStatus,
	   sr.wStatusName,
	   sr.wTheme,
	   sr.wRemark,
	   sc.wSorting,
	   ISNULL(stp.wPriority, 10) AS wTypePriority,
	   caf.wDeptCode,
	   caf.wGroupID,
	   caf.wTeamRid,
	   caf.wTeamName,
	   caf.wUsrRid,
	   caf.wUsrCName
    FROM #sGetManagementMonitorListRtn AS sr
    LEFT JOIN #sCategory AS sc ON sc.wCategory = sr.wCategory
						    AND sc.wSubCategory = sr.wSubCategory
    LEFT JOIN #sTypePriority AS stp ON stp.wType = sr.wType
    LEFT JOIN cteAgentFollow AS caf ON caf.wAgentCodeIn = sr.wAgentCodeIn
    WHERE caf.RN = 1;

    PRINT 8; PRINT dbo.fnUTC8Now();
	
    IF OBJECT_ID('tempdb..#sTypePriority') IS NOT NULL
	   DROP TABLE #sTypePriority;
    IF OBJECT_ID('tempdb..#sGetManagementMonitorListRtn') IS NOT NULL
	   DROP TABLE #sGetManagementMonitorListRtn;
    IF OBJECT_ID('tempdb..#sCategory') IS NOT NULL
	   DROP TABLE #sCategory;
    IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
	   DROP TABLE #sTmpAgentList;
    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
	   DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#sAgentLst') IS NOT NULL
	   DROP TABLE #sAgentLst;
    IF OBJECT_ID('tempdb..#sSettlePeriod') IS NOT NULL
	   DROP TABLE #sSettlePeriod;
    IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
	   DROP TABLE #sTmpAgentFollow;
    IF OBJECT_ID('tempdb..#sTmpData') IS NOT NULL
	   DROP TABLE #sTmpData;
    --IF OBJECT_ID('tempdb..#sShareAgent') IS NOT NULL
	   --DROP TABLE #sShareAgent;
    IF OBJECT_ID('tempdb..#sAllContactTran') IS NOT NULL
	   DROP TABLE #sAllContactTran;
    IF OBJECT_ID('tempdb..#sAppointDinner') IS NOT NULL
	   DROP TABLE #sAppointDinner;
	IF OBJECT_ID('tempdb..#sContactTran') IS NOT NULL 
		DROP TABLE #sContactTran
END;




--SET STATISTICS IO, TIME OFF;

















GO
