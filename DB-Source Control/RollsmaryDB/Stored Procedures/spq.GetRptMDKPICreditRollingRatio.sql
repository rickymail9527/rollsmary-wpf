SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDKPICreditRollingRatio]
(
   --2019-05-28  有從 eTelebetTranInfo_EasyBet讀取EASTBET 的WINLOSS 跟ROLLING 的SP/View都要加上E城數據(TelebetTranDailySnapshot) 
    @pUsrRid  BIGINT,
    @pYearMth VARCHAR(6),
	@pIncludeProgramRolling AS VARCHAR(1) = 'N' --OP#36774,介面&報表加入Program數Section顯示  Y:包括Program  N:不包括Program  O:只顯示Program
)
AS
--DECLARE @pUsrRid BIGINT = 0,
--        @pYearMth VARCHAR(6) = '201904';
BEGIN
    SET NOCOUNT ON;

    DECLARE @rtn TABLE
    (
        wTeamName           NVARCHAR(40),
        wUsrName            NVARCHAR(30),
        wAgentCode_Display  NVARCHAR(30),
        wAgentCName         NVARCHAR(50),
        wTtlCredit          NUMERIC(18, 4),
        wRollingHKD         NUMERIC(18, 4),
        wCreditRollingRatio NUMERIC(12, 4)
    );
    --SELECT *
    --FROM @rtn AS r;
    --RETURN;

    CREATE TABLE #sRtn
    (
        wTeamName           NVARCHAR(40),
        wUsrName            NVARCHAR(30),
        wAgentCode_Display  NVARCHAR(30),
        wAgentCName         NVARCHAR(50),
        wTtlCredit          NUMERIC(18, 4),
        wRollingHKD         NUMERIC(18, 4),
        wCreditRollingRatio NUMERIC(12, 4)
    );

    DECLARE @sRole VARCHAR(30) = 'MEMBER',
            @sHaveHistory CHAR(1) = 'N';

    DECLARE @sBeginTranCount INT = 0;

    SET @sBeginTranCount = @@trancount;

    DECLARE @sCurYearMth VARCHAR(6),
            @sCurDateTime DATETIME2(7),
            @sCurMonthStartDateTime DATETIME2(7),
            @sCurMonthEndDateTime DATETIME2(7),
            @sIsCurrent VARCHAR(1) = 'Y',
            @sDateBeforeThreeMth DATE,
            @sEndDateOfThreeMth DATE;

    SELECT @sCurYearMth = wCurYearMth,
           @sCurDateTime = wCurDateTime,
           @sCurMonthStartDateTime = wCurMonthStartDateTime,
           @sCurMonthEndDateTime = wCurMonthEndDateTime,
           @sIsCurrent = wIsCurrent
    FROM dbo.fnGetMD_MthPeriod(@pYearMth);

    SET @pYearMth = @sCurYearMth;

    --跟進戶口連下線
    CREATE TABLE #sTmpAgentFollow
    (
        wTeamRID                  BIGINT,
        wGroupID                  NVARCHAR(100),
        wUsrRiD                   BIGINT,
        wRole                     VARCHAR(30),
        wLvlAgentCodeIn           VARCHAR(14),
        wAgentCodeIn              VARCHAR(14),
        wIsFollow                 VARCHAR(1),
        wKPIDevelopmentRateType   VARCHAR(10),
        wIncludeCreditRatioTarget VARCHAR(1),
        wIsBossSpecial            VARCHAR(1)
    );

    -- 跟進戶口
    CREATE TABLE #sTmpAgentList
    (
        wUsrRiD      BIGINT,
        wRole        VARCHAR(30),
        wAgentCodeIn VARCHAR(14),
        wTeamRID     BIGINT
    );

    --跟進戶口的下線
    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wUsrRiD         BIGINT,
        wRole           VARCHAR(30),
    );

    CREATE TABLE #sRecentThreeYearMth
    (
        RN             INT,
        wYearMth       VARCHAR(6),
        wYear          VARCHAR(4),
        wMonth         VARCHAR(2),
        wStartDate     DATE,
        wEndDate       DATE,
        wStartDateTime DATETIME2(7),
        wEndDateTime   DATETIME2(7)
    );
    INSERT INTO #sRecentThreeYearMth
    (
        RN,
        wYearMth,
        wYear,
        wMonth,
        wStartDate,
        wEndDate,
        wStartDateTime,
        wEndDateTime
    )
    SELECT ROW_NUMBER() OVER (ORDER BY msp.wYear + msp.wMonth DESC) - 1,
           msp.wYear + msp.wMonth,
           msp.wYear,
           msp.wMonth,
           msp.wStartDate,
           msp.wEndDate,
           msp.wStartDateTime,
           msp.wEndDateTime
    FROM dbo.mSettlePeriod AS msp
    WHERE msp.wCompNo = 95
          AND msp.wYear + msp.wMonth
          BETWEEN dbo.fnAddYearMth(@pYearMth, -2) AND @pYearMth;

    SELECT @sDateBeforeThreeMth = CAST(srtym.wStartDateTime AS DATE)
    FROM #sRecentThreeYearMth AS srtym
    WHERE srtym.RN = 2;

    SELECT @sEndDateOfThreeMth = CAST(srtym.wEndDateTime AS DATE)
    FROM #sRecentThreeYearMth AS srtym
    WHERE srtym.RN = 0;

    CREATE TABLE #sTmpCurrRateMth
    (
        wCurrCode VARCHAR(3),
        wFxRate   DECIMAL(18, 6)
    );

    INSERT INTO #sTmpCurrRateMth
    (
        wCurrCode,
        wFxRate
    )
    SELECT wCurrCode,
           wFxRate
    FROM dbo.fnGetCurrList_All('', 'HKD', @pYearMth, '');

	SELECT wCurrCode,
           wCName,
           wEName,
           wFxRate,
           wFxRateDivide,
           wFxRate_Mth,
           wFxRateDivide_Mth,
           wToCurrCode,
           wCurrCodeAvailable
    INTO #sCurrLst
    FROM dbo.fnGetCurrList_All('', 'HKD', '', '');

    SELECT wCurr AS wCurrCode,
           wToCurr AS wToCurrCode,
           wFxRate,
           'D' AS wRateType
    INTO #sCurrRate
    FROM dbo.fnGetCurrListByDate('HKD', '', dbo.fnUTC8Now());

    CREATE TABLE #tmpCurrRateOpRoll
    (
        wCurrCode       VARCHAR(3),
        wYearMth        VARCHAR(6),
        wFxRate         DECIMAL(18, 6),
        wFxRate_Default DECIMAL(18, 6),
        PRIMARY KEY (
                        wCurrCode,
                        wYearMth
                    )
    );

    INSERT INTO #tmpCurrRateOpRoll
    SELECT DF.wCurrCode,
           DF.wYearMth,
           CU.wFxRate,
           DF.DefaultFxRate
    FROM
    (
        SELECT DISTINCT
               srtym.wYearMth AS wYearMth,
               CP1.wCurrCode,
               CP1.wToCurrCode,
               ISNULL(CP1.wFxRate, 1) AS DefaultFxRate
        FROM dbo.mCurrencyPeriod AS CP1
        INNER JOIN #sRecentThreeYearMth AS srtym
            ON 1 = 1
        WHERE CP1.wToCurrCode = 'HKD'
              AND CP1.wType = 'DEFAULT'
    ) AS DF
    LEFT JOIN
    (
        SELECT wYearMth,
               wCurrCode,
               wToCurrCode,
               wFxRate
        FROM dbo.mCurrencyPeriod
        WHERE wToCurrCode = 'HKD'
              AND wType = 'MONTH'
    ) AS CU
        ON DF.wYearMth = CU.wYearMth
           AND DF.wCurrCode = CU.wCurrCode;

    --***********Get Usr Team & Role******************************************
    --If member > Following Agent & LevelList
    DECLARE @pLineGrp NVARCHAR(10) = '',
            @pRole VARCHAR(10),            --身份 MEMBER | LEADER
            @pIsCurrent VARCHAR(1),
            @pTeamList VARCHAR(1000) = ''; --Filter Team

    SELECT @pRole = etm.wRole,
           @sRole = etm.wRole
    FROM dbo.eTeamMembers AS etm
    WHERE (
              etm.wUsrRID = @pUsrRid
              OR (ISNULL(@pUsrRid, 0) = 0)
          )
          AND etm.wStatus = 'A'
          AND
          (
              (
                  etm.wYearMth = @pYearMth
                  AND @sIsCurrent = 'N'
              )
              OR
              (
                  etm.wYearMth = ''
                  AND @sIsCurrent = 'Y'
              )
          );

    IF (ISNULL(@pUsrRid, 0) = 0)
    BEGIN
        SET @sRole = '';
        SET @pRole = 'LEADER';
    END;

    INSERT INTO #sTmpAgentFollow
    (
        wTeamRID,
        wGroupID,
        wUsrRiD,
        wRole,
        wLvlAgentCodeIn,
        wAgentCodeIn,
        wIsFollow,
        wKPIDevelopmentRateType,
        wIncludeCreditRatioTarget,
        wIsBossSpecial
    )
    SELECT faf.wTeamRID,
           faf.wGroupID,
           faf.wUsrRiD,
           faf.wRole,
           faf.wLvlAgentCodeIn,
           faf.wAgentCodeIn,
           faf.wIsFollow,
           faf.wKPIDevelopmentRateType,
           'Y' AS wIncludeCreditRatioTarget,
           'N' AS wIsBossSpecial
    FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @sCurYearMth, @pLineGrp, @pRole, @sIsCurrent, '') AS faf
    WHERE faf.wRole = 'MEMBER';

    INSERT INTO #sTmpAgentList
    (
        wUsrRiD,
        wRole,
        wAgentCodeIn,
        wTeamRID
    )
    SELECT wUsrRiD,
           wRole,
           wAgentCodeIn,
           wTeamRID
    FROM #sTmpAgentFollow
    WHERE wIsFollow = 'Y';

    --獲取戶口的所有下線
    INSERT INTO #sTmpGrpLevelList
    (
        wAgentCodeIn,
        wLvlAgentCodeIn,
        wUsrRiD,
        wRole
    )
    SELECT wAgentCodeIn,
           wLvlAgentCodeIn,
           wUsrRiD,
           wRole
    FROM #sTmpAgentFollow;

    SELECT DISTINCT
           wAgentCodeIn
    INTO #sAgentList
    FROM #sTmpGrpLevelList;

    /***************************************************************************************************************************************************/

    WITH cteRolling AS (
		SELECT ert.wAgentCodeIn, ert.wInDateTime FROM dbo.eRollTran AS ert WITH (NOLOCK)
		UNION ALL
		SELECT eftd.wAgentCodeIn, eftd.wDate AS wInDateTime FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK) 
		WHERE eftd.wStatusForeign NOT IN ('4', '9')
		UNION ALL
        SELECT ett.wAgentCodeIn, ettieb.wCurDateTime AS wInDateTime FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
		INNER JOIN dbo.eTelebetTran AS ett WITH (NOLOCK) ON ettieb.wSessionID = ett.wSessionID
		WHERE ettieb.wType = 'DAY_END_SETTLE'
		UNION ALL
		--2019-05-28 E城數據
		SELECT tt.AgentCodeIn AS wAgentCodeIn, ttds.CrtTimestamp AS wInDateTime
		FROM SUNERP.dbo.TelebetTranDailySnapshot ttds  WITH (NOLOCK)
		INNER JOIN SUNERP.dbo.TelebetTran tt WITH (NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
	),
	cteIsLost AS
    (
        SELECT stafl.wUsrRiD AS wUsrRiD,
               stafl.wLvlAgentCodeIn AS wAgentCodeIn,
               IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, '1900-01-01'))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days,
               MAX(ISNULL(mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign, 0 + mac.wPokerCreditAmt)) AS wCreditAmt
        FROM #sTmpAgentFollow AS stafl
        LEFT JOIN cteRolling AS ert
            ON stafl.wAgentCodeIn = ert.wAgentCodeIn
        LEFT JOIN dbo.mAgentCredit AS mac
            ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
               AND
               (
                   (
                       mac.wType = 'LIVE'
                       AND @sIsCurrent = 'Y'
                   )
                   OR
                   (
                       mac.wType = 'DATE'
                       AND mac.wDate = CAST(@sCurDateTime AS DATE)
                       AND @sIsCurrent = 'N'
                   )
               )
        WHERE stafl.wIsBossSpecial = 'N'
        GROUP BY stafl.wUsrRiD,
                 stafl.wLvlAgentCodeIn
    )
    SELECT *
    INTO #sRollingIn90Days
    FROM cteIsLost;

    -- 流失戶口
    SELECT DISTINCT
           sla.wAgentCodeIn
    INTO #sLostAgent
    FROM #sRollingIn90Days AS sla
    WHERE /*sla.wCreditAmt = 0
                      AND */ISNULL(sla.wRollIn90Days, 'N') = 'N';

    -- (本月KPI週期 + 前2個月)總轉碼數(A+B+Y+F) 
    ;
    WITH cteAllThreeMthRolling AS
    (
        SELECT staf.wLvlAgentCodeIn,
               ISNULL(SUM(
			   IIF(@pIncludeProgramRolling='O',0,mabrm.wRollingAPlayHKD_WithoutInstant) + 
			   IIF(@pIncludeProgramRolling='O',0,mabrm.wRollingBPlayHKD_WithoutInstant) + 
			   IIF(@pIncludeProgramRolling='O',0,mabrm.wForeignTranHKD) +
			   IIF(@pIncludeProgramRolling='O',mabrm.wProgramRollingAPlayHKD,IIF(@pIncludeProgramRolling='Y',0,(-1)*mabrm.wProgramRollingAPlayHKD)) +
			   IIF(@pIncludeProgramRolling='O',mabrm.wProgramRollingBPlayHKD,IIF(@pIncludeProgramRolling='Y',0,(-1)*mabrm.wProgramRollingBPlayHKD))
			   ), 0) AS wRollingHKD
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sRecentThreeYearMth AS srtym
            ON srtym.wYearMth = mabrm.wYearMth
        --INNER JOIN #sAgentList AS sal
        --	ON sal.wAgentCodeIn = mabrm.wAgentCodeIn
        INNER JOIN #sTmpAgentFollow AS staf
            ON staf.wAgentCodeIn = mabrm.wAgentCodeIn
        LEFT JOIN #sLostAgent AS sla
            ON sla.wAgentCodeIn = staf.wLvlAgentCodeIn
        WHERE ISNULL(sla.wAgentCodeIn, '') = ''
        GROUP BY staf.wLvlAgentCodeIn
        UNION ALL
        SELECT staf.wLvlAgentCodeIn AS wAgentCodeIn,
               ISNULL(SUM(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv))), 0) AS wRollingHKD
        FROM opt.eOPTranDtlSection AS eotds WITH (NOLOCK)
        INNER JOIN #sRecentThreeYearMth AS srtym
            ON eotds.wPeriodCodeIn LIKE '%' + srtym.wYearMth + '%'
        --INNER JOIN #sAgentList AS sal
        --	ON sal.wAgentCodeIn = eotds.wIntroducer
        INNER JOIN #sTmpAgentFollow AS staf
            ON staf.wAgentCodeIn = eotds.wIntroducer
        LEFT JOIN #sLostAgent AS sla
            ON sla.wAgentCodeIn = staf.wLvlAgentCodeIn
        LEFT JOIN #tmpCurrRateOpRoll AS curr
            ON eotds.wCustCurrCode = curr.wCurrCode
               AND curr.wYearMth = srtym.wYearMth
        INNER JOIN dbo.mCompany AS mc
            ON mc.wCompNo = eotds.wCompNo
        WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
              AND ISNULL(sla.wAgentCodeIn, '') = ''
        GROUP BY staf.wLvlAgentCodeIn
    )
    SELECT rt.wLvlAgentCodeIn,
           SUM(rt.wRollingHKD) AS wRollingHKD
    INTO #sAllThreeMthRolling
    FROM cteAllThreeMthRolling AS rt
    GROUP BY rt.wLvlAgentCodeIn;

    -- (本月KPI週期 + 前2個月) 月尾最後一天IOU+公U+營運+海外 額度
    -- OP#22447, MD KPI批額轉碼倍數批額計算公式修改, 2018-10-08
    BEGIN;/*
        WITH cteCreditTranSource AS
        (
            SELECT ect.wAgentCodeIn,
                   ect.wCurrCode,
                   ect.wCreditAmt,
                   ect.wCreditCapitalAmt,
                   ect.wCreditAmtYellow,
                   ect.wCreditAmtForeign,
                   ect.wCurDateTime
            FROM dbo.eCreditTran AS ect WITH (NOLOCK)
            INNER JOIN #sTmpAgentList AS safl
                ON safl.wAgentCodeIn = ect.wAgentCodeIn
            WHERE ect.wCurDateTime < @sEndDateOfThreeMth
            UNION ALL
            SELECT vct.wAgentCodeIn,
                   vct.wCurrCode,
                   vct.wCreditAmt,
                   vct.wCreditCapitalAmt,
                   vct.wCreditAmtYellow,
                   vct.wCreditAmtForeign,
                   vct.wCurDateTime
            FROM arch.vwCreditTran AS vct WITH (NOLOCK)
            INNER JOIN #sTmpAgentList AS safl
                ON safl.wAgentCodeIn = vct.wAgentCodeIn
            WHERE vct.wCurDateTime < @sEndDateOfThreeMth
        ),
             cteData AS
        (
            SELECT /*
                   	ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
                   	                                                   ect.wCurrCode,
                   	                                                   msp.wYear + msp.wMonth
                   	                                      ORDER BY ect.wCurDateTime DESC
                   	                                     ) AS RN,
                   */
                DISTINCT
                ect.wAgentCodeIn,
                ect.wCurrCode,
                ect.wCreditAmt,
                ect.wCreditCapitalAmt,
                ect.wCreditAmtYellow,
                ect.wCreditAmtForeign,
                ect.wCurDateTime,
                msp.wYear,
                msp.wMonth,
                msp.wStartDate,
                msp.wEndDate,
                msp.wStartDateTime,
                msp.wEndDateTime
            FROM cteCreditTranSource AS ect
            INNER JOIN cteCreditTranSource AS cts
                ON cts.wAgentCodeIn = ect.wAgentCodeIn
                   AND CAST(cts.wCurDateTime AS DATE) <= @sDateBeforeThreeMth -- To check if there are aleast three months of credit tran
            INNER JOIN #sRecentThreeYearMth AS msp
                ON ect.wCurDateTime < msp.wEndDateTime
        )
        SELECT ROW_NUMBER() OVER (PARTITION BY d.wAgentCodeIn,
                                               d.wCurrCode,
                                               d.wYear + d.wMonth
                                  ORDER BY d.wCurDateTime DESC
                                 ) AS RN,
               *
        INTO #sTempAllCreditTran
        FROM cteData AS d;

        --SELECT COUNT(1) AS wCnt FROM #sTempAllCreditTran AS stact;

        WITH cteCreditTranSource AS
        (
            SELECT ect.wAgentCodeIn,
                   ect.wCurrCode,
                   ect.wCreditAmt,
                   ect.wCreditCapitalAmt,
                   ect.wCreditAmtYellow,
                   ect.wCreditAmtForeign,
                   ect.wCurDateTime
            FROM dbo.eCreditTran AS ect WITH (NOLOCK)
            INNER JOIN #sTmpAgentList AS safl
                ON safl.wAgentCodeIn = ect.wAgentCodeIn
            WHERE ect.wCurDateTime < @sEndDateOfThreeMth
            UNION ALL
            SELECT vct.wAgentCodeIn,
                   vct.wCurrCode,
                   vct.wCreditAmt,
                   vct.wCreditCapitalAmt,
                   vct.wCreditAmtYellow,
                   vct.wCreditAmtForeign,
                   vct.wCurDateTime
            FROM arch.vwCreditTran AS vct WITH (NOLOCK)
            INNER JOIN #sTmpAgentList AS safl
                ON safl.wAgentCodeIn = vct.wAgentCodeIn
            WHERE vct.wCurDateTime < @sEndDateOfThreeMth
        ),
             cteTmpResult AS
        (
            SELECT d.wAgentCodeIn,
                   d.wCurrCode,
                   d.wCreditAmt,
                   d.wCreditCapitalAmt,
                   d.wCreditAmtYellow,
                   d.wCreditAmtForeign,
                   d.wCurDateTime,
                   d.wYear,
                   d.wMonth,
                   d.wStartDate,
                   d.wEndDate,
                   d.wStartDateTime,
                   d.wEndDateTime
            FROM #sTempAllCreditTran AS d
            WHERE d.RN = 1
            UNION
            SELECT ect.wAgentCodeIn,
                   ect.wCurrCode,
                   ect.wCreditAmt,
                   ect.wCreditCapitalAmt,
                   ect.wCreditAmtYellow,
                   ect.wCreditAmtForeign,
                   ect.wCurDateTime,
                   d.wYear,
                   d.wMonth,
                   d.wStartDate,
                   d.wEndDate,
                   d.wStartDateTime,
                   d.wEndDateTime
            FROM #sTempAllCreditTran AS d
            INNER JOIN cteCreditTranSource AS ect
                ON ect.wAgentCodeIn = d.wAgentCodeIn
                   AND ect.wCurrCode = d.wCurrCode
            WHERE d.RN = 1
                  AND ect.wCurDateTime
                  BETWEEN d.wStartDateTime AND d.wEndDateTime
        )
        SELECT ROW_NUMBER() OVER (PARTITION BY rtn.wAgentCodeIn,
                                               rtn.wCurrCode,
                                               rtn.wYear + rtn.wMonth
                                  ORDER BY MAX(CAST(rtn.wCurDateTime AS DATE))
                                 ) AS RN,
               rtn.wAgentCodeIn,
               rtn.wCurrCode,
               MAX(ISNULL(rtn.wCreditAmt, 0) + ISNULL(rtn.wCreditCapitalAmt, 0) + ISNULL(rtn.wCreditAmtYellow, 0) + ISNULL(rtn.wCreditAmtForeign, 0)
			   - ISNULL(ectp.wCreditCapitalAmt, 0)) * curr.wFxRate  AS wTtlCreditAmt,
               CAST(rtn.wCurDateTime AS DATE) AS wCurDate,
               rtn.wYear,
               rtn.wMonth,
               rtn.wStartDate,
               rtn.wEndDate,
               rtn.wStartDateTime,
               rtn.wEndDateTime,
               DATEDIFF(DAY, rtn.wStartDateTime, rtn.wEndDateTime) AS wNumOfDays
        INTO #sTmpCreditTranResult
        FROM cteTmpResult AS rtn
		LEFT JOIN dbo.eCreditTranPreset ectp ON cast(rtn.wCurDateTime AS date)
			BETWEEN ectp.wCreditStartDate AND ectp.wCreditEndDate
			AND ectp.wCreditTranRefRID IS NOT NULL
			AND ectp.wAgentCodeIn = rtn.wAgentCodeIn
			AND ectp.wCurrCode = rtn.wCurrCode
		LEFT JOIN #sCurrLst AS curr
			ON curr.wCurrCode = rtn.wCurrCode
        GROUP BY CAST(rtn.wCurDateTime AS DATE),
                 DATEDIFF(DAY, rtn.wStartDateTime, rtn.wEndDateTime),
                 rtn.wAgentCodeIn,
                 rtn.wCurrCode,
                 rtn.wYear,
                 rtn.wMonth,
                 rtn.wStartDate,
                 rtn.wEndDate,
                 rtn.wStartDateTime,
                 rtn.wEndDateTime,
				 curr.wFxRate;*/
        --      SELECT *
        --      FROM #sTmpCreditTranResult AS tr
        --ORDER BY tr.wAgentCodeIn, tr.wCurrCode, tr.wYear + tr.wMonth, tr.RN;

        --GOTO ENDLABEL;
        --WHERE tr.wAgentCodeIn = '1600037739'
        --ORDER BY tr.wAgentCodeIn, tr.wCurrCode, tr.wCurDate;

        -- Handle當月多過一條CreditTran的Agent
    --    WITH cteToDoLst AS
    --    (
    --        /**********START Get 當月 beginning Credit Amt**********/
    --        SELECT 0 AS RN,
    --               i.wAgentCodeIn,
    --               i.wCurrCode,
    --               i.wTtlCreditAmt,
    --               i.wStartDate AS wCurDate,
    --               i.wYear,
    --               i.wMonth,
    --               i.wStartDate,
    --               i.wEndDate,
    --               i.wStartDateTime,
    --               i.wEndDateTime,
    --               i.wNumOfDays
    --        FROM
    --        (
				--SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
    --                                                   ect.wCurrCode,
    --                                                   tr.wYear + tr.wMonth
    --                                      ORDER BY ect.wCurDateTime DESC
    --                                     ) AS RN,
    --                   ect.wAgentCodeIn,
    --                   ect.wCurrCode,
    --                   ect.wCurDateTime,
    --                   (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
				--	   - ISNULL(ectp.wCreditCapitalAmt, 0)) * curr.wFxRate AS wTtlCreditAmt,
    --                   tr.wYear,
    --                   tr.wMonth,
    --                   tr.wStartDate,
    --                   tr.wEndDate,
    --                   tr.wStartDateTime,
    --                   tr.wEndDateTime,
    --                   tr.wNumOfDays
    --            FROM dbo.eCreditTran AS ect
    --            INNER JOIN #sTmpCreditTranResult AS tr
    --                ON tr.wAgentCodeIn = ect.wAgentCodeIn
    --                   AND tr.wCurrCode = ect.wCurrCode
    --                   AND CAST(ect.wCurDateTime AS DATE) < tr.wCurDate
    --                   AND tr.RN = 1
				--LEFT JOIN dbo.eCreditTranPreset ectp ON cast(ect.wCurDateTime AS date)
				--	   BETWEEN ectp.wCreditStartDate AND ectp.wCreditEndDate
				--	   AND ectp.wCreditTranRefRID IS NOT NULL
				--	   AND ectp.wAgentCodeIn = ect.wAgentCodeIn
				--	   AND ectp.wCurrCode = ect.wCurrCode
				--LEFT JOIN #sCurrLst AS curr
				--	  ON curr.wCurrCode = ect.wCurrCode
    --            WHERE tr.wCurDate
    --                  BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE)
    --                  AND tr.wCurDate <> tr.wStartDate
    --        ) AS i
    --        WHERE i.RN = 1
    --        /**********END Get 當月 beginning Credit Amt**********/
    --        UNION ALL
    --        SELECT tr.RN,
    --               tr.wAgentCodeIn,
    --               tr.wCurrCode,
    --               tr.wTtlCreditAmt,
    --               IIF(tr.wCurDate BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE), tr.wCurDate, tr.wStartDate) AS wCurDate,
    --               tr.wYear,
    --               tr.wMonth,
    --               tr.wStartDate,
    --               tr.wEndDate,
    --               tr.wStartDateTime,
    --               tr.wEndDateTime,
    --               tr.wNumOfDays
    --        FROM #sTmpCreditTranResult AS tr
    --    --WHERE tr.wCurDate
    --    --BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE)
    --    )
    --    SELECT *
    --    INTO #sToDoLst
    --    FROM cteToDoLst;

	    
	
		SELECT ect.RowID,
			ect.wCompNo,
			ect.wCageCodeIn,
			ect.wCurDateTime,
			ect.wAgentCodeIn,
			ect.wType,
			ect.wCreditDay,
			ect.wCreditAmt,
			ect.wCapitalAmt,
			ect.wMthInterestAmt,
			ect.wPercent,
			ect.wGuarantorCodeIn,
			ect.wCreateDate,
			ect.wRemark,
			ect.wUpdBy,
			ect.wUpdDt,
			ect.wCreditCapitalAmt,
			ect.wStatus,
			ect.wURemark,
			ect.wMasterCasinoCreditAmt,
			ect.wCashLoanAmt,
			ect.wCreditAmtYellow,
			ect.wCreditAmtForeign,
			ect.wCreditYellow_Type,
			ect.wCreditForeign_Type,
			ect.wCreditAmtDiff,
			ect.wCapitalAmtDiff,
			ect.wMthInterestAmtDiff,
			ect.wCreditCapitalAmtDiff,
			ect.wMasterCasinoCreditAmtDiff,
			ect.wCashLoanAmtDiff,
			ect.wCreditAmtYellowDiff,
			ect.wCreditAmtForeignDiff,
			ect.wURemarkDiff,
			ect.wCreditYellow_TypeDiff,
			ect.wCreditForeign_TypeDiff,
			ect.wIOUContractNo,
			ect.wAuthBy,
			ect.wLocationGrp,
			ect.wCurrCode,
			ect.wExpiryDateTime,
			ect.wForeignCapitalAmt,
			ect.wForeignCapitalAmtDiff,
			ect.wFxRate,
			ect.wShareDate,
			ect.wCreditExpiryDate,
			ect.wExtGrpCreditAmt,
			ect.wExtGrpCreditAmtDiff,
			ect.wCentralCreditUpdBy,
			ect.wCentralCreditUpdDt,
			ect.wCreditPresetAmt
		INTO #tmpCreditTran 
		FROM #sTmpAgentList stal
		INNER JOIN dbo.eCreditTran ect
                ON stal.wAgentCodeIn = ect.wAgentCodeIn

		--SELECT ectp.wAgentCodeIn, wCurrCode,wCreditCapitalAmt,ectp.wCreditTranRefRID,ectp.wCreditPresetEndRID
		--INTO #tmpCreditTranPreset
		--FROM #sTmpAgentList cal 
		--INNER JOIN dbo.eCreditTranPreset ectp ON cal.wAgentCodeIn = ectp.wAgentCodeIn
		--WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'

		;WITH cteAgentLst as (
			SELECT safl.wAgentCodeIn
			FROM #sTmpAgentList AS safl
			INNER JOIN #tmpCreditTran ect
                ON safl.wAgentCodeIn = ect.wAgentCodeIn
				AND CAST(ect.wCurDateTime AS DATE) <= @sDateBeforeThreeMth
				GROUP BY safl.wAgentCodeIn
		),cteCreditTranSort AS (
			SELECT ROW_NUMBER() OVER(PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCurDateTime) AS wSort,
				ect.RowID
			FROM cteAgentLst cal
			INNER JOIN #tmpCreditTran ect ON cal.wAgentCodeIn = ect.wAgentCodeIn
		)/*, cteCreditPresetSort AS (
		   			SELECT ectp.wAgentCodeIn, wCurrCode,wCreditCapitalAmt, ccts.wSort AS wStartSort, ISNULL(ccts2.wSort,99999) AS wEndSort
		   			FROM cteAgentLst cal 
		   			INNER JOIN #tmpCreditTranPreset ectp ON cal.wAgentCodeIn = ectp.wAgentCodeIn
		   			LEFT JOIN cteCreditTranSort ccts ON ccts.RowID = ectp.wCreditTranRefRID
		   			LEFT JOIN cteCreditTranSort ccts2 ON ccts2.RowID = ectp.wCreditPresetEndRID
		   			WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'
		   		)*/
		SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
                                                       ect.wCurrCode,
                                                       msp.wYear + msp.wMonth
                                          ORDER BY ect.wCurDateTime
                                         ) AS RN,
                       ect.wAgentCodeIn,
                       ect.wCurrCode,
                       CAST(ect.wCurDateTime AS DATE) AS wCurDateTime,
                       (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
					   - ISNULL(ect.wCreditPresetAmt, 0)/*ISNULL(ectp.wCreditCapitalAmt, 0)*/) AS wTtlCreditAmt,
                       msp.wYear,
                       msp.wMonth,
                       msp.wStartDate,
                       msp.wEndDate,
                       msp.wStartDateTime,
                       msp.wEndDateTime,
                       DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
				INTO #sCreditTran
                FROM cteAgentLst AS cts
				INNER JOIN #tmpCreditTran AS ect
                ON cts.wAgentCodeIn = ect.wAgentCodeIn
				INNER JOIN cteCreditTranSort csort ON ect.RowID = csort.RowID
                INNER JOIN #sRecentThreeYearMth AS msp
                ON ect.wCurDateTime BETWEEN msp.wStartDateTime AND msp.wEndDateTime
				--LEFT JOIN cteCreditPresetSort ectp ON ectp.wAgentCodeIn = ect.wAgentCodeIn
				--	   AND ectp.wCurrCode = ect.wCurrCode
				--	   AND csort.wSort >= ectp.wStartSort AND csort.wSort < ectp.wEndSort
                WHERE ect.wCurDateTime < @sEndDateOfThreeMth
				--AND ect.wAgentCodeIn = '8600022264'

		--SELECT * FROM #sCreditTran AS sct WHERE sct.wAgentCodeIn = '8500020490'
		--RETURN

		;WITH cteAgentLst as (
			SELECT safl.wAgentCodeIn, ect.wCurrCode, max(ect.wCurDateTime) AS wMaxCurDateTime, MAX(msp.RN) as wMthRN --最小月份
			FROM #sTmpAgentList AS safl
			INNER JOIN #tmpCreditTran ect
                ON safl.wAgentCodeIn = ect.wAgentCodeIn
				AND CAST(ect.wCurDateTime AS DATE) <= @sDateBeforeThreeMth
			INNER JOIN #sRecentThreeYearMth AS msp
                ON ect.wCurDateTime < msp.wEndDateTime
			GROUP BY safl.wAgentCodeIn, ect.wCurrCode
		),cteCreditTranSort AS (
			SELECT ROW_NUMBER() OVER(PARTITION BY ect.wAgentCodeIn ORDER BY ect.wCurDateTime) AS wSort,
				ect.RowID
			FROM #tmpCreditTran ect
			INNER JOIN cteAgentLst cal ON cal.wAgentCodeIn = ect.wAgentCodeIn
		)/*, cteCreditPresetSort AS (
		   			SELECT ectp.wAgentCodeIn, ectp.wCurrCode,ectp.wCreditCapitalAmt, ccts.wSort AS wStartSort, ISNULL(ccts2.wSort,99999) AS wEndSort
		   			FROM #tmpCreditTranPreset ectp
		   			INNER JOIN cteAgentLst cal ON cal.wAgentCodeIn = ectp.wAgentCodeIn
		   			LEFT JOIN cteCreditTranSort ccts ON ccts.RowID = ectp.wCreditTranRefRID
		   			LEFT JOIN cteCreditTranSort ccts2 ON ccts2.RowID = ectp.wCreditPresetEndRID
		   			WHERE ectp.wCreditTranRefRID IS NOT NULL --AND ectp.wStatus <> 'D'
		   		)*/
		INSERT INTO #sCreditTran
		(
		    RN,
		    wAgentCodeIn,
		    wCurrCode,
		    wCurDateTime,
		    wTtlCreditAmt,
		    wYear,
		    wMonth,
		    wStartDate,
		    wEndDate,
		    wStartDateTime,
		    wEndDateTime,
		    wNumOfDays
		)
		SELECT DISTINCT	0,
                       ect.wAgentCodeIn,
                       ect.wCurrCode,
                       msp.wStartDate AS  wCurDateTime,
                       (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)
					   - ISNULL(ect.wCreditPresetAmt, 0)/*ISNULL(ectp.wCreditCapitalAmt, 0)*/) AS wTtlCreditAmt,
                       msp.wYear,
                       msp.wMonth,
                       msp.wStartDate,
                       msp.wEndDate,
                       msp.wStartDateTime,
                       msp.wEndDateTime,
                       DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
                FROM #tmpCreditTran AS ect
				INNER JOIN cteAgentLst AS cts
                ON cts.wAgentCodeIn = ect.wAgentCodeIn AND cts.wMaxCurDateTime = ect.wCurDateTime AND cts.wCurrCode = ect.wCurrCode
				--INNER JOIN cteCreditTranSort csort ON ect.RowID = csort.RowID
                INNER JOIN #sRecentThreeYearMth AS msp
                ON wMthRN = msp.RN
				--LEFT JOIN cteCreditPresetSort ectp ON ectp.wAgentCodeIn = ect.wAgentCodeIn
				--	   AND ectp.wCurrCode = ect.wCurrCode
				--	   AND csort.wSort >= ectp.wStartSort AND csort.wSort < ectp.wEndSort
    --            WHERE --ect.wCurDateTime <= @sDateBeforeThreeMth
				----AND 
				--ect.wAgentCodeIn = '8600022264'

					--SELECT * FROM #sCreditTran AS sct WHERE sct.wAgentCodeIn = '8500020490'

			;WITH cteAgentMth AS (
				SELECT sct.wAgentCodeIn, msp.wYear, msp.wMonth, sct.wCurrCode
				FROM #sRecentThreeYearMth msp 
				LEFT JOIN #sCreditTran sct ON sct.wCurDateTime <= msp.wEndDateTime
				GROUP BY sct.wAgentCodeIn, msp.wYear, msp.wMonth, sct.wCurrCode
			), cteAgentMthSum AS (
				SELECT cam.wAgentCodeIn, cam.wYear, cam.wMonth,cam.wCurrCode, SUM(CASE WHEN ISNULL(sct.wAgentCodeIn,'') <> '' THEN 1 ELSE 0 END) AS wSum
				FROM cteAgentMth cam 
				LEFT JOIN #sCreditTran sct ON cam.wAgentCodeIn = sct.wAgentCodeIn AND cam.wYear = sct.wYear AND cam.wMonth = sct.wMonth AND sct.wCurrCode = cam.wCurrCode
				GROUP BY cam.wAgentCodeIn, cam.wYear, cam.wMonth,cam.wCurrCode
			), cteAgentMthMiss AS (
				SELECT cams.wAgentCodeIn, cams.wYear, cams.wMonth,cams.wCurrCode
				FROM cteAgentMthSum cams 
				WHERE cams.wSum = 0
			), cteAgentMthRN AS (
				SELECT camm.wAgentCodeIn, camm.wCurrCode, camm.wYear, camm.wMonth, MAX(sct.wYear) AS wRefYear, MAX(sct.wMonth) AS wRefMonth, MAX(sct.RN) AS wRefRN
				FROM cteAgentMthMiss camm
				LEFT JOIN #sCreditTran sct ON sct.wAgentCodeIn = camm.wAgentCodeIn AND sct.wYear + sct.wMonth < camm.wYear + camm.wMonth AND sct.wCurrCode = camm.wCurrCode
				GROUP BY camm.wAgentCodeIn, camm.wCurrCode, camm.wYear, camm.wMonth/*, sct.wYear, sct.wMonth*/
			)--SELECT * FROM cteAgentMthRN
			INSERT INTO #sCreditTran(
			    RN,
			    wAgentCodeIn,
			    wCurrCode,
			    wCurDateTime,
			    wTtlCreditAmt,
			    wYear,
			    wMonth,
			    wStartDate,
			    wEndDate,
			    wStartDateTime,
			    wEndDateTime,
			    wNumOfDays
			)
			SELECT DISTINCT 
					   1,
                       camr.wAgentCodeIn,
                       camr.wCurrCode,
                       msp.wStartDate AS wCurDateTime,
                       sct.wTtlCreditAmt,
                       msp.wYear,
                       msp.wMonth,
                       msp.wStartDate,
                       msp.wEndDate,
                       msp.wStartDateTime,
                       msp.wEndDateTime,
                       DATEDIFF(DAY, msp.wStartDateTime, msp.wEndDateTime) AS wNumOfDays
                FROM cteAgentMthRN camr
				INNER JOIN #sRecentThreeYearMth AS msp ON msp.wYear = camr.wYear AND msp.wMonth = camr.wMonth
				INNER JOIN #sCreditTran sct ON sct.wAgentCodeIn = camr.wAgentCodeIn AND sct.wCurrCode = camr.wCurrCode 
					AND sct.wYear = camr.wRefYear AND sct.wMonth = camr.wRefMonth AND sct.RN = camr.wRefRN
				LEFT JOIN #sCurrLst AS curr
					  ON curr.wCurrCode = sct.wCurrCode
    --            WHERE --ect.wCurDateTime <= @sDateBeforeThreeMth
				----AND 
				--camr.wAgentCodeIn = '8600022264'

				--SELECT * FROM #sCreditTran sct WHERE sct.wAgentCodeIn = '1600041286'

		-- 如果YearMth 第一日冇 CreditTran, 補番一條上個月last果條Credit既Amt
		;WITH cteTmpAgentMthMissStart AS
		(
			SELECT sct.wAgentCodeIn,
				   sct.wCurrCode,
				   sct.wYear,
				   sct.wMonth
			FROM #sCreditTran AS sct
			GROUP BY sct.wAgentCodeIn,
					 sct.wCurrCode,
					 sct.wYear,
					 sct.wMonth
			HAVING COUNT(IIF(sct.RN = 0, 1, NULL)) = 0
		),
			  cteLastMthCredit AS
		(
				SELECT ROW_NUMBER() OVER (PARTITION BY sct.wAgentCodeIn,
													   sct.wCurrCode,
													   sct.wYear,
													   sct.wMonth
										  ORDER BY sct.RN DESC
										 ) AS RN,
					   sct.wAgentCodeIn,
					   sct.wCurrCode,
					   sct.wCurDateTime,
					   sct.wTtlCreditAmt,
					   sct.wYear,
					   sct.wMonth,
					   sct.wStartDate,
					   sct.wEndDate,
					   sct.wStartDateTime,
					   sct.wEndDateTime,
					   sct.wNumOfDays
				FROM #sCreditTran AS sct
		)
		INSERT INTO #sCreditTran(
			    RN,
			    wAgentCodeIn,
			    wCurrCode,
			    wCurDateTime,
			    wTtlCreditAmt,
			    wYear,
			    wMonth,
			    wStartDate,
			    wEndDate,
			    wStartDateTime,
			    wEndDateTime,
			    wNumOfDays
			)
		SELECT 0,
			   sct.wAgentCodeIn,
               sct.wCurrCode,
               sct.wStartDate AS wCurDateTime,
               lmc.wTtlCreditAmt,
               sct.wYear,
               sct.wMonth,
               sct.wStartDate,
               sct.wEndDate,
               sct.wStartDateTime,
               sct.wEndDateTime,
               sct.wNumOfDays
		FROM cteTmpAgentMthMissStart AS amms
		INNER JOIN #sCreditTran      AS sct
			ON sct.wAgentCodeIn = amms.wAgentCodeIn
			   AND sct.wCurrCode = amms.wCurrCode
			   AND sct.wYear = amms.wYear
			   AND sct.wMonth = amms.wMonth
		INNER JOIN cteLastMthCredit  AS lmc
			ON lmc.wAgentCodeIn = amms.wAgentCodeIn
			   AND lmc.wCurrCode = amms.wCurrCode
			   AND dbo.fnAddYearMth(lmc.wYear + lmc.wMonth, 1) = amms.wYear + amms.wMonth
			   AND lmc.RN = 1
		WHERE sct.RN = 1
			  AND sct.wCurDateTime <> sct.wStartDate

		--SELECT * FROM #sCreditTran AS sct WHERE sct.wAgentCodeIn = '8500020490'

		;WITH cteToDoLst AS
        (
            /**********START Get 當月 beginning Credit Amt**********/
            SELECT i.RN,
                   i.wAgentCodeIn,
                   i.wCurrCode,
                   i.wTtlCreditAmt,
                   i.wCurDateTime AS wCurDate,
                   i.wYear,
                   i.wMonth,
                   i.wStartDate,
                   i.wEndDate,
                   i.wStartDateTime,
                   i.wEndDateTime,
                   i.wNumOfDays
            FROM #sCreditTran i
		--	WHERE i.RN = 1
		--UNION ALL
  --          SELECT tr.RN,
  --                 tr.wAgentCodeIn,
  --                 tr.wCurrCode,
  --                 tr.wTtlCreditAmt,
  --                 IIF(tr.wCurDate BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE), tr.wCurDate, tr.wStartDate) AS wCurDate,
  --                 tr.wYear,
  --                 tr.wMonth,
  --                 tr.wStartDate,
  --                 tr.wEndDate,
  --                 tr.wStartDateTime,
  --                 tr.wEndDateTime,
  --                 tr.wNumOfDays
  --          FROM #sTmpCreditTranResult AS tr
  --      --WHERE tr.wCurDate
  --      --BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE)
        )
        SELECT *
        INTO #sToDoLst
        FROM cteToDoLst ctdl
		ORDER BY ctdl.wAgentCodeIn, ctdl.wCurrCode, ctdl.wYear,ctdl.wMonth, ctdl.RN;

  --      SELECT *
  --      FROM #sToDoLst AS stdl
		--WHERE stdl.wAgentCodeIn = '8600022264' OR stdl.wAgentCodeIn = '9500028767'
  --      ORDER BY stdl.wAgentCodeIn, stdl.wCurrCode, stdl.wYear, stdl.wMonth, stdl.RN;

        --GOTO ENDLABEL;		

        WITH cteProcess AS
        (
            SELECT p.RN,
                   p.wAgentCodeIn,
                   p.wCurrCode,
                   p.wTtlCreditAmt,
                   p.wCurDate,
                   p.wYear,
                   p.wMonth,
                   p.wStartDate,
                   p.wEndDate,
                   p.wStartDateTime,
                   p.wEndDateTime,
                   CAST(p.wNumOfDays AS NUMERIC(12, 4)) AS wNumOfDays,
                   CAST(p.wEndDateTime AS DATE) AS wNextTxDate,
                   CAST(DATEDIFF(DAY, p.wCurDate, CAST(p.wEndDateTime AS DATE)) AS NUMERIC(12, 4)) AS wDays
            FROM #sToDoLst AS p
            INNER JOIN
            (
                SELECT MAX(tdl.RN) AS RN,
                       tdl.wAgentCodeIn,
                       tdl.wCurrCode,
                       tdl.wYear + tdl.wMonth AS wYearMth
                FROM #sToDoLst AS tdl
                GROUP BY tdl.wYear + tdl.wMonth,
                         tdl.wAgentCodeIn,
                         tdl.wCurrCode
            ) AS d
                ON d.wAgentCodeIn = p.wAgentCodeIn
                   AND d.wCurrCode = p.wCurrCode
                   AND d.RN = p.RN
                   AND p.wYear + p.wMonth = d.wYearMth
            UNION ALL
            SELECT t.RN,
                   t.wAgentCodeIn,
                   t.wCurrCode,
                   t.wTtlCreditAmt,
                   t.wCurDate,
                   t.wYear,
                   t.wMonth,
                   t.wStartDate,
                   t.wEndDate,
                   t.wStartDateTime,
                   t.wEndDateTime,
                   CAST(t.wNumOfDays AS NUMERIC(12, 4)) AS wNumOfDays,
                   p.wCurDate AS wNextTxDate,
                   CAST(DATEDIFF(DAY, t.wCurDate, p.wCurDate) AS NUMERIC(12, 4)) AS wDays
            FROM #sToDoLst AS t
            INNER JOIN cteProcess AS p
                ON p.wAgentCodeIn = t.wAgentCodeIn
                   AND p.wCurrCode = t.wCurrCode
                   AND p.wYear = t.wYear
                   AND p.wMonth = t.wMonth
            WHERE t.RN + 1 = p.RN
        ),
             cteTmpResult AS
        (
            SELECT p.wAgentCodeIn,
                   p.wCurrCode,
                   p.wYear + p.wMonth AS wYearMth,
                   p.wTtlCreditAmt,
                   p.wCurDate,
                   p.wNumOfDays,
                   p.wDays,
                   CAST((p.wDays / p.wNumOfDays) AS NUMERIC(12, 4)) AS wRatio
            FROM cteProcess AS p
        )
        SELECT r.wAgentCodeIn AS wLvlAgentCodeIn,
               SUM(r.wTtlCreditAmt * r.wRatio * ISNULL(stcr.wFxRate, 1)) AS wTtlCredit
        INTO #sAllThreeMthCreditTran
        FROM cteTmpResult AS r
        LEFT JOIN #sTmpCurrRateMth AS stcr
            ON stcr.wCurrCode = r.wCurrCode
        GROUP BY r.wAgentCodeIn;

    --SELECT sctr.wLvlAgentCodeIn,
    --       sctr.wTtlCredit
    --FROM #sAllThreeMthCreditTran AS sctr;
    END;

    /* 舊算法
    	WITH cteAllThreeMthCreditTran AS
    	    (
    	        SELECT staf.wAgentCodeIn AS wLvlAgentCodeIn,
    	               SUM(mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign) AS wTtlCredit
    	        FROM dbo.mAgentCredit AS mac
    	        INNER JOIN #sTmpAgentList AS staf
    	            ON staf.wAgentCodeIn = mac.wAgentCodeIn
    	        INNER JOIN dbo.mAgentCredit AS mac2
    	            ON mac2.wAgentCodeIn = staf.wAgentCodeIn
    	               AND mac2.wDate = @sDateBeforeThreeMth
    	        LEFT JOIN #sLostAgent AS sla
    	            ON sla.wAgentCodeIn = staf.wAgentCodeIn
    	        WHERE (
    	                  (
    	                      mac.wType = 'LIVE'
    	                      AND @sIsCurrent = 'Y'
    	                  )
    	                  OR
    	                  (
    	                      mac.wType = 'DATE'
    	                      AND mac.wDate = CAST(@sCurDateTime AS DATE)
    	                      AND @sIsCurrent = 'N'
    	                  )
    	              )
    	              AND ISNULL(sla.wAgentCodeIn, '') = ''
    	        GROUP BY staf.wAgentCodeIn
    	        HAVING SUM(mac2.wCreditAmt + mac2.wCreditCapitalAmt + mac2.wCreditAmtYellow + mac2.wCreditAmtForeign) > 0
    	    )
    	    SELECT ct.wLvlAgentCodeIn,
    	           ct.wTtlCredit
    	    INTO #sAllThreeMthCreditTran
    	    FROM cteAllThreeMthCreditTran AS ct;
    */

    -- 批額轉碼倍數
    SELECT DISTINCT
           staf.wUsrRiD,
           staf.wLvlAgentCodeIn,
           ISNULL(satmr.wRollingHKD, 0) AS wRollingHKD,
           ISNULL(satmct.wTtlCredit, 0) AS wTtlCredit,
           IIF(ISNULL(satmct.wTtlCredit, 0) = 0, 4, ISNULL(satmr.wRollingHKD, 0) / ISNULL(satmct.wTtlCredit, 0)) AS wCreditRollingRatio
    INTO #sCreditRollingRatio
    FROM #sTmpAgentFollow AS staf
    LEFT JOIN #sAllThreeMthCreditTran AS satmct
        ON satmct.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
    LEFT JOIN #sAllThreeMthRolling AS satmr
        ON satmr.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
    WHERE staf.wIsFollow = 'Y'
          AND staf.wIncludeCreditRatioTarget = 'Y';

    INSERT INTO #sRtn
    (
        wTeamName,
        wUsrName,
        wAgentCode_Display,
        wAgentCName,
        wTtlCredit,
        wRollingHKD,
        wCreditRollingRatio
    )
    SELECT mt.wName AS wTeamName,
           mu.wCName AS wUsrName,
           ma.wAgentCode_Display,
           ma.wCName AS wAgentCName,
           scrr.wTtlCredit / 10000,
           scrr.wRollingHKD / 10000,
           scrr.wCreditRollingRatio
    FROM #sCreditRollingRatio AS scrr
    INNER JOIN dbo.eTeamMembers AS etm
        ON etm.wUsrRID = scrr.wUsrRiD
           AND
           (
               (
                   etm.wYearMth = @sCurYearMth
                   AND @sIsCurrent = 'N'
               )
               OR
               (
                   etm.wYearMth = ''
                   AND @sIsCurrent = 'Y'
               )
           )
           AND etm.wStatus = 'A'
    INNER JOIN dbo.mTeam AS mt
        ON mt.wOrgRID = etm.wTeamRID
           AND
           (
               (
                   mt.wYearMth = @sCurYearMth
                   AND @sIsCurrent = 'N'
               )
               OR
               (
                   mt.wYearMth = ''
                   AND @sIsCurrent = 'Y'
               )
           )
           AND mt.wStatus = 'A'
    INNER JOIN dbo.mUsr AS mu
        ON mu.RowID = etm.wUsrRID
    INNER JOIN dbo.mAgent AS ma
        ON ma.wAgentCodeIn = scrr.wLvlAgentCodeIn
    WHERE scrr.wTtlCredit <> 0;

    SELECT *
    FROM #sRtn AS sr;

    ENDLABEL:
    BEGIN
        IF OBJECT_ID('tempdb..#sAgentList') IS NOT NULL
            DROP TABLE #sAgentList;
        IF OBJECT_ID('tempdb..#sAllThreeMthCreditTran') IS NOT NULL
            DROP TABLE #sAllThreeMthCreditTran;
        IF OBJECT_ID('tempdb..#sAllThreeMthRolling') IS NOT NULL
            DROP TABLE #sAllThreeMthRolling;
        IF OBJECT_ID('tempdb..#sCreditRollingRatio') IS NOT NULL
            DROP TABLE #sCreditRollingRatio;
        IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
            DROP TABLE #sCurrRate;
        IF OBJECT_ID('tempdb..#sLostAgent') IS NOT NULL
            DROP TABLE #sLostAgent;
        IF OBJECT_ID('tempdb..#sRecentThreeYearMth') IS NOT NULL
            DROP TABLE #sRecentThreeYearMth;
        IF OBJECT_ID('tempdb..#sRollingIn90Days') IS NOT NULL
            DROP TABLE #sRollingIn90Days;
        IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
            DROP TABLE #sRtn;
        IF OBJECT_ID('tempdb..#sTmpAgentFollow') IS NOT NULL
            DROP TABLE #sTmpAgentFollow;
        IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
        IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
            DROP TABLE #sTmpGrpLevelList;
        IF OBJECT_ID('tempdb..#tmpCurrRateOpRoll') IS NOT NULL
            DROP TABLE #tmpCurrRateOpRoll;
        IF OBJECT_ID('tempdb..#sTmpCreditTranResult') IS NOT NULL
            DROP TABLE #sTmpCreditTranResult;
        IF OBJECT_ID('tempdb..#sToDoLst') IS NOT NULL
            DROP TABLE #sToDoLst;
        IF OBJECT_ID('tempdb..#sTmpCurrRateMth') IS NOT NULL
            DROP TABLE #sTmpCurrRateMth;
        IF OBJECT_ID('tempdb..#sTempAllCreditTran') IS NOT NULL
            DROP TABLE #sTempAllCreditTran;
		IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
            DROP TABLE #sCurrLst;
		IF OBJECT_ID('tempdb..#sCreditTran') IS NOT NULL
			DROP TABLE #sCreditTran
		IF OBJECT_ID('tempdb..#sToDoLst') IS NOT NULL
			DROP TABLE #sToDoLst
		IF OBJECT_ID('tempdb..#tmpCreditTran') IS NOT NULL
			DROP TABLE #tmpCreditTran
		IF OBJECT_ID('tempdb..#tmpCreditTranPreset') IS NOT NULL
			DROP TABLE #tmpCreditTranPreset
    END;

END;








GO
