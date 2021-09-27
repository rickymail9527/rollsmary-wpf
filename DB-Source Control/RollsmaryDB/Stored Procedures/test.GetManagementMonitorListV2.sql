SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetManagementMonitorListV2] (
    @pCurDateTime AS DATETIME2
)
AS
/*
    EXEC spq.GetManagementMonitorListV2 '2018-01-05'
*/
--DECLARE @pCurDateTime AS DATETIME2 = '2018-01-15';
BEGIN
    SET NOCOUNT ON;

    /*For DBML*/
    --DECLARE @sRtn TABLE (
    --wAgentCodeIn	  VARCHAR(14),
    --wAgentCode_Display NVARCHAR(30),
    --wAgentCName		  NVARCHAR(30),
    --wNickName		  NVARCHAR(40),
    --wMDBossCName	  NVARCHAR(30),
    --wCategory		  VARCHAR(50),
    --wSubCategory	  VARCHAR(50),
    --wHasContact		  VARCHAR(50),
    --wAgentType	    VARCHAR(1)
    --);
    --SELECT * FROM @sRtn AS sr; RETURN;

    DECLARE
	   @sUsrRid  BIGINT		 = 0,	   -- bigint    
	   @sLineGrp NVARCHAR(10) = N'',	   -- nvarchar(10)
	   @sRole	   VARCHAR(30)	 = 'LEADER', -- varchar(30)
	   @sTeamRID BIGINT		 = 0; -- bigint

    DECLARE
	   @sLoopStart		    INT = 1,
	   @sRecordCount	    INT = 0,
	   @sTmpFirstGroupCode  VARCHAR(50),
	   @sTmpSecondGroupCode VARCHAR(50),
	   @sHasContact	    VARCHAR(50),
	   @sTmpAgentLstStr	    VARCHAR(MAX);

    CREATE TABLE #sCategoryMapping (
	   wCategory VARCHAR(50),
	   wCode	   VARCHAR(50)
    );

    CREATE TABLE #sSubCategoryMapping (
	   wCategory VARCHAR(50),
	   wCode	   VARCHAR(50)
    );

    INSERT INTO #sCategoryMapping (   wCategory,
							   wCode
						    )
    VALUES
    (
	   '1', 'Credit60DaysNoRolling'
    ),
    (
	   '2', 'Credit3MthsLt5'
    ),
    (
	   '3', 'FallRolling3Mths'
    ),
    (
	   '4', 'ContactTypeCnt_BreakRecord'
    ),
    (
	   '5', 'CurMthNewCreditNComms'
    ),
    (
	   '6', 'Dinner'
    );

    INSERT INTO #sSubCategoryMapping (	 wCategory,
								 wCode
							  )
    VALUES
    (
	   '1', 'Rolling100M'
    ),
    (
	   '2', 'CreditOver20M'
    ),
    (
	   '3', 'RiseRolling200M'
    ),
    (
	   '4', 'RiseWinLoss10M'
    ),
    (
	   '5', 'CurMthWinLossNRollingRank'
    );

    CREATE TABLE #TmpMeetingDinner (
	   wGroupType		    VARCHAR(30),
	   wFirstGroupCode	    VARCHAR(50),
	   wFirstGroupName	    NVARCHAR(50),
	   wSecondGroupCode	    VARCHAR(50),
	   wSecondGroupName	    NVARCHAR(50),
	   wSeqNo			    INT,
	   wGroupAgentCnt	    INT,
	   wGroupOtherCnt	    INT,
	   wGroupAmtHKD	    DECIMAL(18, 4),
	   wGroupOtherAmtHKD    DECIMAL(18, 4),
	   wGroupAgentList	    VARCHAR(MAX),
	   wGroupOtherAgentList VARCHAR(MAX)
    );

    CREATE TABLE #sTmpData (
	   wGroupCode	  VARCHAR(50),
	   wSubGroupCode VARCHAR(50),
	   wHasContact	  VARCHAR(50),
	   wAgentCodeIn  VARCHAR(14)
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
	   @sLast3YearMth		  VARCHAR(6),
	   @sLast6YearMth		  VARCHAR(6),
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

    -- 30/60 Days
    SET @sLast30DaysDateTime = DATEADD(DAY, -30, @sCurDateTime);
    SET @sLast60DaysDateTime = DATEADD(DAY, -60, DATEADD(SECOND, -1, @sCurMonthStartDateTime));

    PRINT @sLast60DaysDateTime;
    PRINT @sLast30DaysDateTime;
    PRINT @sCurDateTime;
    PRINT @sYearMth;

    -- Last 3 YearMth
    SET @sLast3YearMth = FORMAT(DATEADD(MONTH, -3, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');
    -- Last 6 YearMth
    SET @sLast6YearMth = FORMAT(DATEADD(MONTH, -6, DATEFROMPARTS(LEFT(@sCurYearMth, 4), RIGHT(@sCurYearMth, 2), 1)), 'yyyyMM');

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
	   wIsLastContactEntry				VARCHAR(1)
    );


    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow (
	   [wTeamRID]		 BIGINT,
	   [wGroupID]		 NVARCHAR(100),
	   [wUsrRiD]		 BIGINT,
	   [wRole]		 VARCHAR(10),
	   [wLvlAgentCodeIn] VARCHAR(14),
	   [wAgentCodeIn]	 VARCHAR(14),
	   [wIsFollow]		 VARCHAR(1)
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
	   wYear		   VARCHAR(4),
	   wMonth		   VARCHAR(2),
	   wStartDate	   DATE,
	   wEndDate	   DATE,
	   wStartDateTime DATETIME2(7),
	   wEndDateTime   DATETIME2(7)
    );

    --之前三個月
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
	   wStartDate = DATEADD(DAY, 1, DATEADD(MONTH, -1, CAST(sp.wYear + sp.wMonth + '25' AS DATE))),
	   wEndDate = CAST(sp.wYear + sp.wMonth + '25' AS DATE),
	   wStartDateTime = MIN(ISNULL(ecs.wStartDateTime, DATEADD(DAY, 1, DATEADD(MONTH, -1, CAST(sp.wYear + sp.wMonth + '25' AS DATETIME2))))),
	   wEndDateTime = MAX(ISNULL(ecs.wEndDateTime, CAST(sp.wYear + sp.wMonth + '25 23:59:59' AS DATETIME2)))
    FROM dbo.mSettlePeriod sp WITH (NOLOCK)
    LEFT JOIN dbo.eCompShift AS ecs ON ecs.wCompNo = sp.wCompNo
							    AND ecs.wCageCodeIn = sp.wCageCodeIn
							    AND ecs.wDate
							    BETWEEN DATEADD(DAY, 1, DATEADD(MONTH, -1, CAST(sp.wYear + sp.wMonth + '25' AS DATE))) AND CAST(sp.wYear + sp.wMonth + '25' AS DATE)
    WHERE sp.wCompNo = @sDefaultMainCompNo
		AND sp.wCageCodeIn = @sDefaultMainCageCodeIn
		AND sp.wYear + sp.wMonth <= @sCurYearMth
    GROUP BY sp.wYear,
		   sp.wMonth;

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
    WHERE ssp.wYear + ssp.wMonth >= @sLast3YearMth
    ORDER BY ssp.wYear + ssp.wMonth DESC;

    -- Last 60 Days for credit
    INSERT INTO #sTmpLastThreeYearMth (	  wYearMth,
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

    --SELECT * FROM #sTmpLastThreeYearMth AS stltym;

    -- Get all followed Agent and their downline from team and team member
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
							   wIsLastContactEntry		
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
	   ''
    FROM #sTmpAgentList sa
    GROUP BY sa.wAgentCodeIn;

    SELECT DISTINCT stgll.wAgentCodeIn INTO #sUniAgentFollowLst FROM #sTmpGrpLevelList AS stgll;

    --所有MD Agent
    SELECT wAgentCodeIn INTO #sTmpAllMDAgent FROM dbo.fnGetMDAgentLst();

    --SELECT * FROM #sUniAgentFollowLst AS suafl;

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
	   INNER JOIN #sSettlePeriod AS ssp ON otds.wDate
								    BETWEEN ssp.wStartDate AND ssp.wEndDate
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
	   FROM dbo.mAgentBalRollingDay mabrd WITH (NOLOCK)
	   INNER JOIN #sUniAgentFollowLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   INNER JOIN #sSettlePeriod AS ssp ON mabrd.wDate
								    BETWEEN ssp.wStartDate AND ssp.wEndDate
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
		  ect.wYearMth
	   FROM cteAllCreditTranSource ect
    ),
	    cteAgentCredit AS
    (    --判斷是否有批額 參考: [spq].[GetAgentSummaryCredit_UpLvl]
	   SELECT
		  a.wAgentCodeIn,
		  ct.wYearMthRN, --0 : 當月, 1: 上個月, 2:上兩個月, 3: 上三個月, 4: 60 Days from last YearMth End DT
		  ct.wYearMth,
		  wCreditAmt = SUM(ISNULL(ct.wCreditAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditCapitalAmt = SUM(ISNULL(ct.wCreditCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtYellow = SUM(ISNULL(ct.wCreditAmtYellow, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCreditAmtForeign = SUM(ISNULL(ct.wCreditAmtForeign, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCapitalAmt = SUM(ISNULL(ct.wCapitalAmt, 0) * ISNULL(mcp.wFxRate, 1)),
		  wCredfitDiff = SUM(ct.wCreditAmtDiff + ct.wCreditCapitalAmtDiff + ct.wCreditAmtYellowDiff + ct.wCreditAmtForeignDiff)
	   FROM #sTmpAgentListAmt a
	   LEFT JOIN cteAllCreditTran ct WITH (NOLOCK) ON a.wAgentCodeIn = ct.wAgentCodeIn
											AND ct.RN = 1
	   LEFT JOIN #sTmpCurrRate mcp ON ct.wCurrCode = mcp.wCurrCode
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
	   FROM cteAgentCredit UNPIVOT(wAmount FOR wType IN([wCreditAmt], [wCreditCapitalAmt], [wCreditAmtYellow], [wCreditAmtForeign]))pv
    ),
	    cteAgentSum AS
    (
	   SELECT csum.wAgentCodeIn,
			SUM(csum.wCreditAmt) AS wCreditAmt,
			SUM(csum.wCreditCapitalAmt) AS wCreditCapitalAmt,
			SUM(csum.wCreditAmtYellow) AS wCreditAmtYellow,
			SUM(csum.wCreditAmtForeign) AS wCreditAmtForeign,
			SUM(csum.wLastYearMthCredit) AS wLastYearMthCredit,
			SUM(csum.wLast2YearMthCredit) AS wLast2YearMthCredit,
			SUM(csum.wLast3YearMthCredit) AS wLast3YearMthCredit,
			SUM(csum.wLast60daysCreditDiff) AS wLast60daysCreditDiff
	   FROM (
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
			 wLast60daysCreditDiff = 0
		  FROM cteCreditRtn rt
		  GROUP BY rt.wAgentCodeIn
		  UNION ALL
		  SELECT
			 rt.wAgentCodeIn,
																										  --當月批額
			 wCreditAmt = 0,			   --信貸額
			 wCreditCapitalAmt = 0, --可簽額
			 wCreditAmtYellow = 0,   --營運額
			 wCreditAmtForeign = 0, --海外額
																										  --上月批額
			 wLastYearMthCredit = 0,
																										  --上兩個月批額
			 wLast2YearMthCredit = 0,
																										  --上三個月批額
			 wLast3YearMthCredit = 0,
																										  --60天批額
			 wLast60daysCreditDiff = SUM(CASE WHEN rt.wYearMthRN = 4 AND rt.wType IN ('wCreditAmt', 'wCreditCapitalAmt', 'wCreditAmtYellow', 'wCreditAmtForeign') THEN rt.wAmount ELSE 0 END)
		  FROM cteCreditRtn rt
		  GROUP BY rt.wAgentCodeIn
	   ) AS csum
	   GROUP BY csum.wAgentCodeIn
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
	   sa.wLast60daysCreditDiff = rt.wLast60daysCreditDiff,	  --60天批額
	   sa.wIsCredit = IIF(rt.wCreditAmt > 0 OR rt.wCreditCapitalAmt > 0 OR rt.wCreditAmtYellow > 0 OR rt.wCreditAmtForeign > 0,
					  'Y',
					  'N')
    FROM #sTmpAgentListAmt sa
    LEFT JOIN cteAgentSum rt ON sa.wAgentCodeIn = rt.wAgentCodeIn;

    -- Rolling within Last 6 Mths & 30 Days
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
		  ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD
	   FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   INNER JOIN #sUniAgentFollowLst AS tl ON tl.wAgentCodeIn = otds.wAgentCodeIn
	   WHERE otds.wStatusOperate NOT IN ('4', '9')
		    AND otds.wDate
		    BETWEEN @sLast30DaysDateTime AND @sCurDateTime
	   GROUP BY tl.wAgentCodeIn
	   UNION ALL
	   SELECT
		  tl.wAgentCodeIn,
		  ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD
	   FROM dbo.mAgentBalRollingDay mabrd WITH (NOLOCK)
	   INNER JOIN #sUniAgentFollowLst tl ON tl.wAgentCodeIn = mabrd.wAgentCodeIn
	   WHERE mabrd.wDate
	   BETWEEN @sLast30DaysDateTime AND @sCurDateTime
	   GROUP BY tl.wAgentCodeIn
    ),
	    cteLast30DaysRoll AS
    (
	   SELECT DISTINCT
		  stgll.wLvlAgentCodeIn,
		  stgll.wAgentCodeIn,
		  ISNULL(cd.wRollingHKD, 0) AS wRollingHKD
	   FROM #sTmpAgentList AS stala
	   INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wLvlAgentCodeIn = stala.wAgentCodeIn
	   LEFT JOIN cteRollingData AS cd ON cd.wAgentCodeIn = stgll.wAgentCodeIn
    ),
	   -- cteLast6YearMthRoll AS
    --(
	   --SELECT DISTINCT
		  --stgll.wLvlAgentCodeIn,
		  --stgll.wAgentCodeIn,
		  --cd.wYear,
		  --cd.wMonth,
		  --ISNULL(cd.wRollingHKD, 0) AS wRollingHKD
	   --FROM #sTmpAgentList AS stala
	   --INNER JOIN #sTmpGrpLevelList AS stgll ON stgll.wLvlAgentCodeIn = stala.wAgentCodeIn
	   --LEFT JOIN #sAllRolling AS cd ON cd.wAgentCodeIn = stgll.wAgentCodeIn
	   --WHERE cd.wYear + cd.wMonth >= @sLast6YearMth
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
		  0 AS wLast30DaysRollingHKD,
		  MIN(IIF(l3m.wYear + l3m.wMonth <> @sCurYearMth, l3m.wRollingHKD, 100000000)) AS wLast6YearMthMinRollingHKD,
		  SUM(IIF(l3m.wYear + l3m.wMonth <> @sCurYearMth, 1, 0)) AS wCnt
	   FROM #sAllYearMthRolling AS l3m
	   INNER JOIN cteLastYearMthLst AS ym ON 1 = 1
	   WHERE l3m.wYear + l3m.wMonth >= @sLast6YearMth
	   GROUP BY l3m.wAgentCodeIn
	   UNION
	   SELECT
		  dr.wLvlAgentCodeIn AS wAgentCodeIn,
		  0 AS wRollingHKD,
		  0 AS wLastYearMthRollingHKD,
		  0 AS wLast2YearMthRollingHKD,
		  0 AS wLast3YearMthRollingHKD,
		  0 AS wLast4YearMthRollingHKD,
		  0 AS wLastYearMthWinLossHKD,
		  0 AS wLast2YearMthWinLossHKD,
		  0 AS wLast3YearMthWinLossHKD,
		  0 AS wLast4YearMthWinLossHKD,
		  0 AS wWinLossHKD,
		  ISNULL(SUM(dr.wRollingHKD), 0) AS wLast30DaysRollingHKD,
		  0 AS wLast6YearMthMinRollingHKD,
		  0 AS wCnt
	   FROM cteLast30DaysRoll AS dr
	   GROUP BY dr.wLvlAgentCodeIn
    )
    SELECT * INTO #sTmp30DaysN3MthRoll FROM cteTmpResult;

    --SELECT * FROM #sTmp30DaysN3MthRoll AS stdnmr WHERE stdnmr.wLast6YearMthMinRollingHKD >= 100000000;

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
		  SUM(r.wLast30DaysRollingHKD) AS wLast30DaysRollingHKD,
		  SUM(r.wLast6YearMthMinRollingHKD) AS wLast6YearMthMinRollingHKD,
		  SUM(r.wCnt) AS wCnt
	   FROM #sTmp30DaysN3MthRoll AS r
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
	   stala.wLast30DaysRollingHKD = r.wLast30DaysRollingHKD,
	   stala.wSixMthW10MRolling = IIF(r.wLast6YearMthMinRollingHKD < 100000000 OR r.wCnt < 6, 'N', 'Y'),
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

    WITH    cteAgentContact AS 
    ( SELECT   ac.wAgentCodeIn ,
			 MAX(IIF(ac.wContactMethod = 'MEETING' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactMeeting , --今個月約見
			 MAX(IIF(ac.wContactMethod = 'MEETING' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactMeeting, --之前約見
			 MAX(IIF(ac.wContactMethod = 'DINNER' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactDinner , --今個月飯局
			 MAX(IIF(ac.wContactMethod = 'DINNER' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactDinner, --之前飯局

			 MAX(IIF(ac.wContactMethod = 'ENTERTAIN' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactEntertain ,
			 MAX(IIF(ac.wContactMethod = 'ENTERTAIN' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactEntertain,

			 MAX(IIF(ac.wContactMethod = 'ENTRY' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactEntry ,
			 MAX(IIF(ac.wContactMethod = 'ENTRY' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactEntry
	   FROM     dbo.eAgentContact ac
			 INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
									   AND ac.wContactMethod IN ('MEETING', 'DINNER', 'ENTERTAIN', 'ENTRY')
									   AND ac.wStatus = 'A'

															  
	   GROUP BY ac.wAgentCodeIn
	   UNION ALL
	   SELECT   ac.wAgentCodeIn ,
			 MAX(IIF(ac.wContactMethod = 'MEETING' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactMeeting , --今個月約見
			 MAX(IIF(ac.wContactMethod = 'MEETING' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactMeeting, --之前約見
			 MAX(IIF(ac.wContactMethod = 'DINNER' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactDinner , --今個月飯局
			 MAX(IIF(ac.wContactMethod = 'DINNER' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactDinner, --之前飯局

			 MAX(IIF(ac.wContactMethod = 'ENTERTAIN' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactEntertain ,
			 MAX(IIF(ac.wContactMethod = 'ENTERTAIN' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactEntertain,

			 MAX(IIF(ac.wContactMethod = 'ENTRY' AND ac.wContactDateTime BETWEEN @sCurMonthStartDateTime
								    AND
									   @sCurMonthEndDateTime, 'Y', 'N')) AS wIsCurMthsContactEntry ,
			 MAX(IIF(ac.wContactMethod = 'ENTRY' AND ac.wContactDateTime < @sCurMonthStartDateTime, 'Y', 'N')) AS wIsLastContactEntry
	   FROM     arch.vwAgentContact ac
			 INNER JOIN #sTmpAgentList tal ON tal.wAgentCodeIn = ac.wAgentCodeIn
	   WHERE    @sUseArch = 'Y'
			 AND ac.wContactMethod IN ('MEETING', 'DINNER', 'ENTERTAIN', 'ENTRY')
			 AND ac.wStatus = 'A'
	   GROUP BY ac.wAgentCodeIn
	   )
    UPDATE tala
    SET
	   tala.wIsCurMthsContactMeeting = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsCurMthsContactMeeting),
	   tala.wIsLastContactMeeting = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLastContactMeeting),
	   tala.wIsCurMthsContactDinner = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsCurMthsContactDinner),
	   tala.wIsLastContactDinner = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLastContactDinner),

	   tala.wIsCurMthsContactEntertain = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsCurMthsContactEntertain),
	   tala.wIsLastContactEntertain = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLastContactEntertain),
	   tala.wIsCurMthsContactEntry = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsCurMthsContactEntry),
	   tala.wIsLastContactEntry = IIF(cac.wAgentCodeIn IS NULL, 'N', cac.wIsLastContactEntry)
    FROM #sTmpAgentListAmt tala
    LEFT JOIN cteAgentContact cac ON tala.wAgentCodeIn = cac.wAgentCodeIn;

    --SELECT TOP 100 * FROM #sTmpAgentListAmt AS stala WHERE stala.wAgentCodeIn = '3000028242' ORDER BY stala.wRollingHKD DESC;

    -- Contact   
	WITH    cteCurrMaxYearMthRoll AS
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
    SELECT 'ContactTypeCnt_BreakRecord', '', samrym.wSecondGroupCode, samrym.wAgentCodeIn FROM #sAgentMaxRollYearMth AS samrym;

    -- Meeting

    --連續二個月轉碼下跌約見	   
    WITH cteData AS
    (
	   SELECT
		  IIF(tala.wIsCurMthsContactMeeting = 'Y' OR tala.wIsCurMthsContactDinner = 'Y' OR tala.wIsCurMthsContactEntertain = 'Y' OR tala.wIsCurMthsContactEntry = 'Y', 'Y', 'N') AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wLast2YearMthRollingHKD > tala.wLastYearMthRollingHKD
              AND tala.wLast3YearMthRollingHKD > tala.wLast2YearMthRollingHKD
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'FallRolling3Mths', '', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

    --批額戶口連續三個月不達5倍約見
    WITH cteNewCreditTran AS
    ( --新批額戶口
	   SELECT
		  ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCreateDate) AS RN,
		  ect.wAgentCodeIn,
		  ect.wCreditAmtDiff
	   FROM dbo.eCreditTran ect
	   WHERE ect.wStatus = 'A'
    ),
	    cteData AS
    (
	   SELECT DISTINCT
		  tala.wAgentCodeIn,
		  CASE WHEN cnct.wAgentCodeIn IS NOT NULL THEN 'NewCredit3MthsLt5' ELSE 'Credit3MthsLt5' END AS wFirstGroupCode, -- 是否新批額
		  IIF(tala.wIsCurMthsContactMeeting = 'Y' OR tala.wIsCurMthsContactDinner = 'Y' OR tala.wIsCurMthsContactEntertain = 'Y' OR tala.wIsCurMthsContactEntry = 'Y', 'Y', 'N') AS wSecondGroupCode
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN cteNewCreditTran cnct ON (   tala.wAgentCodeIn = cnct.wAgentCodeIn
									  AND cnct.RN = 1
									  AND cnct.wCreditAmtDiff > 0
								   )
	   WHERE tala.wIsCredit = 'Y'
		    AND tala.wLastYearMthRollingRatio < 5
		    AND tala.wLast2YearMthRollingRatio < 5
		    AND tala.wLast3YearMthRollingRatio < 5
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT
	   'Credit3MthsLt5',
	   '',
	   d.wSecondGroupCode,
	   d.wAgentCodeIn
    FROM cteData AS d
    WHERE d.wFirstGroupCode = 'Credit3MthsLt5';

    --批額戶口30天無轉碼約見
    WITH cteData AS
    ( --30天無轉碼
	   SELECT
		  IIF(tala.wIsCurMthsContactMeeting = 'Y' OR tala.wIsCurMthsContactDinner = 'Y' OR tala.wIsCurMthsContactEntertain = 'Y' OR tala.wIsCurMthsContactEntry = 'Y', 'Y', 'N') AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wIsCredit = 'Y'
		    AND ISNULL(tala.wLast30DaysRollingHKD, 0) = 0
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'Credit60DaysNoRolling', '', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

    --60天內新增批額及佣金條件反映業績下跌或不轉碼下跌或不轉碼
    WITH cteBetterCommision AS
    ( -- 給予更好佣金條件
	   SELECT DISTINCT
		  eacc.wAgentCodeIn
	   FROM dbo.eAgentCommissionCondition eacc
	   WHERE eacc.wCrtDt
	   BETWEEN @sLast60DaysDateTime AND DATEADD(SECOND, -1, @sCurMonthStartDateTime)
    --eacc.wPeriod = @sCurYearMth
    ),
	    cteData AS
    (	--(當月新增(加額)批額 OR 給予更好佣金條件) AND (戶口 轉碼下跌(和上月比) &  OR 無轉碼)
	   SELECT
		  IIF(tala.wIsCurMthsContactMeeting = 'Y' OR tala.wIsCurMthsContactDinner = 'Y' OR tala.wIsCurMthsContactEntertain = 'Y' OR tala.wIsCurMthsContactEntry = 'Y', 'Y', 'N') AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   LEFT JOIN cteBetterCommision cbc ON (cbc.wAgentCodeIn = tala.wAgentCodeIn)
	   WHERE tala.wIsCredit = 'Y'
		    AND (   tala.wLast60daysCreditDiff > 0 --60天新增批額
				  OR cbc.wAgentCodeIn IS NOT NULL -- 給予更好佣金條件
			   )
		    AND (   tala.wLast2YearMthRollingHKD > tala.wLastYearMthRollingHKD
				  OR tala.wLastYearMthRollingHKD = 0
			   )
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'CurMthNewCreditNComms', '', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;


	WITH cteBetterCommision AS
    ( -- 給予更好佣金條件
	   SELECT DISTINCT
		  eacc.wAgentCodeIn
	   FROM dbo.eAgentCommissionCondition eacc
	   WHERE eacc.wCrtDt
	   BETWEEN @sLast60DaysDateTime AND DATEADD(SECOND, -1, @sCurMonthStartDateTime)
    --eacc.wPeriod = @sCurYearMth
    )SELECT tala.wLast60daysCreditDiff,cbc.wAgentCodeIn,tala.wLast2YearMthRollingHKD,tala.wLastYearMthRollingHKD,* FROM #sTmpAgentListAmt tala 
	LEFT JOIN cteBetterCommision cbc ON (cbc.wAgentCodeIn = tala.wAgentCodeIn)
	WHERE tala.wAgentCodeIn = '1000010256'

    --SELECT * FROM #sTmpData AS std WHERE std.wGroupCode = 'CurMthNewCreditNComms' ORDER BY std.wAgentCodeIn;

    -- Dinner

    --超過6個月轉碼過億從沒有飯局
    ;WITH cteData AS
    (
	   SELECT
		  IIF(tala.wIsCurMthsContactDinner = 'Y', 'Y', 'N') AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wSixMthW10MRolling = 'Y'
		    AND (   tala.wIsLastContactDinner = 'N'
			   )
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'Dinner', 'Rolling100M', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

    --超過2000萬批額從沒飯局
    WITH cteData AS
    ( --2000萬批額, 無飯局戶口
	   SELECT
		  IIF(tala.wIsCurMthsContactDinner = 'Y', 'Y', 'N') AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE ISNULL(tala.wCreditAmt + tala.wCreditCapitalAmt + tala.wCreditAmtForeign, 0) > 20000000
		    AND (   tala.wIsLastContactDinner = 'N'
			   )
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'Dinner', 'CreditOver20M', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

    --過2億轉碼連升三個月飯局
    WITH cteData AS
    (
	   SELECT
		  tala.wIsCurMthsContactDinner AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wLastYearMthRollingHKD > tala.wLast2YearMthRollingHKD
		    AND tala.wLast2YearMthRollingHKD > tala.wLast3YearMthRollingHKD
		    AND tala.wLast3YearMthRollingHKD > tala.wLast4YearMthRollingHKD
		    AND tala.wLastYearMthRollingHKD > 200000000
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'Dinner', 'RiseRolling200M', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

    --過千萬殺數連升三個月飯局
    WITH cteData AS
    (
	   SELECT
		  tala.wIsCurMthsContactDinner AS wSecondGroupCode,
		  tala.wAgentCodeIn
	   FROM #sTmpAgentListAmt tala
	   WHERE tala.wLastYearMthWinLossHKD > tala.wLast2YearMthWinLossHKD
		    AND tala.wLast2YearMthWinLossHKD > tala.wLast3YearMthWinLossHKD
		    AND tala.wLast3YearMthWinLossHKD > tala.wLast4YearMthWinLossHKD
		    AND tala.wLastYearMthWinLossHKD > 10000000
    )
    INSERT INTO #sTmpData (	 wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'Dinner', 'RiseWinLoss10M', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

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
	   -- cteRollingNWinLossData AS
    --(
	   --SELECT
		  --cama.wAgentCodeIn,
		  --cama.wType,
		  --ISNULL(SUM(otds.wMutiplyPercentage / 100 * otds.wRolling * tcr.wFxRate), 0) AS wRollingHKD,
		  --0 AS wWinLossHKD
	   --FROM opt.eOPTranDtlSection otds WITH (NOLOCK)
	   --INNER JOIN #sTmpCurrRate tcr ON tcr.wCurrCode = otds.wSettleCurrCode
	   --INNER JOIN cteAllMDAgent cama ON cama.wAgentCodeIn = otds.wAgentCodeIn
	   --WHERE otds.wStatusOperate NOT IN ('4', '9')
		  --  --AND SUBSTRING(otds.wPeriodCodeIn, 4, 6) = @sCurYearMth
		  --  AND otds.wDate
		  --  BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate
	   --GROUP BY cama.wAgentCodeIn,
			 -- cama.wType
	   --UNION ALL
	   --SELECT
		  --cama.wAgentCodeIn,
		  --cama.wType,
		  --ISNULL(SUM(mabrd.wRollingAPlayHKD + mabrd.wRollingBPlayHKD + mabrd.wForeignTranHKD), 0) AS wRollingHKD,
		  --ISNULL(SUM(mabrd.wWinLossAPlayHKD + mabrd.wWinLossBPlayHKD + mabrd.wWinLossForeignHKD), 0) AS wWinLossHKD
	   ----FROM     dbo.mAgentBalRollingMonth mabrd WITH ( NOLOCK )
	   --FROM dbo.mAgentBalRollingDay mabrd WITH (NOLOCK)
	   --INNER JOIN cteAllMDAgent cama ON cama.wAgentCodeIn = mabrd.wAgentCodeIn
	   ----WHERE    mabrd.wYearMth = @sCurYearMth
	   --WHERE mabrd.wDate
	   --BETWEEN @sCurMonthStartDate AND @sCurMonthEndDate
	   --GROUP BY cama.wAgentCodeIn,
			 -- cama.wType
    --),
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
		  tala.wIsCurMthsContactDinner AS wSecondGroupCode,
		  cr.wAgentCodeIn
	   FROM cteRank cr
	   INNER JOIN #sTmpAgentListAmt tala ON (tala.wAgentCodeIn = cr.wAgentCodeIn)
	   WHERE cr.wRollingRank <= 20
		    OR cr.wWinLossRank <= 0
    )
    INSERT INTO #sTmpData (	wGroupCode,
						wSubGroupCode,
						wHasContact,
						wAgentCodeIn
					 )
    SELECT 'Dinner', 'CurMthWinLossNRollingRank', d.wSecondGroupCode, d.wAgentCodeIn FROM cteData AS d;

    --SELECT * FROM #sTmpData AS std WHERE std.wSubGroupCode = 'CurMthWinLossNRollingRank' ORDER BY std.wAgentCodeIn;

    SELECT DISTINCT
	   std.wAgentCodeIn,
	   ma.wAgentCode_Display,
	   ma.wCName AS wAgentCName,
	   ma.wNickName,
	   ISNULL(ma2.wCName, '') AS wMDBossCName,
	   scm.wCategory,
	   ISNULL(sscm.wCategory, '') AS wSubCategory,
	   std.wHasContact,
	   CASE ma.wAgentType WHEN 'AGENT' THEN 'A' WHEN 'GAMBLERS' THEN 'P' ELSE '' END AS wAgentType
    FROM dbo.mAgent AS ma
    INNER JOIN #sTmpData AS std ON std.wAgentCodeIn = ma.wAgentCodeIn
    LEFT JOIN #sCategoryMapping AS scm ON scm.wCode = std.wGroupCode
    LEFT JOIN #sSubCategoryMapping AS sscm ON sscm.wCode = std.wSubGroupCode
    LEFT JOIN dbo.mAgent AS ma2 ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
							AND ma2.wAuthIdentity = 'MDBOSS'
							AND ma2.wType = 'AUTH'
							AND ma2.wStatus = 'A'
	ORDER BY std.wAgentCodeIn, scm.wCategory, wSubCategory;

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
    IF OBJECT_ID('tempdb..#TmpMeetingDinner') IS NOT NULL
	   DROP TABLE #TmpMeetingDinner;
    IF OBJECT_ID('tempdb..#sMeetingDinner') IS NOT NULL
	   DROP TABLE #sMeetingDinner;
    IF OBJECT_ID('tempdb..#sTmpData') IS NOT NULL
	   DROP TABLE #sTmpData;
    IF OBJECT_ID('tempdb..#sCategoryMapping') IS NOT NULL
	   DROP TABLE #sCategoryMapping;
    IF OBJECT_ID('tempdb..#sSubCategoryMapping') IS NOT NULL
	   DROP TABLE #sSubCategoryMapping;
    IF OBJECT_ID('tempdb..#sTmp30DaysN3MthRoll') IS NOT NULL
	   DROP TABLE #sTmp30DaysN3MthRoll;
    IF OBJECT_ID('tempdb..#sTmpLastThreeYearMth') IS NOT NULL
	   DROP TABLE #sTmpLastThreeYearMth;
    IF OBJECT_ID('tempdb..#sAllYearMthRolling') IS NOT NULL
	   DROP TABLE #sAllYearMthRolling;
    IF OBJECT_ID('tempdb..#sTmpAllMDAgent') IS NOT NULL
	   DROP TABLE #sTmpAllMDAgent;
    IF OBJECT_ID('tempdb..#sShareAgent') IS NOT NULL
	   DROP TABLE #sShareAgent;
END;



GO
