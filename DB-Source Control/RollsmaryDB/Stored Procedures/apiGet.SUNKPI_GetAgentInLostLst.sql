SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNKPI_GetAgentInLostLst]
(
    @pUsrRid AS BIGINT,
    @pYearMth AS VARCHAR(6),
	@pShowType AS VARCHAR(10),  --CurMth, Lost
	@pSearchKey AS NVARCHAR(50),
	@pPageNum INT = 1,
    @pPageSize INT = 50
)
AS
--DECLARE   @pUsrRid AS BIGINT = 0, --1000002988
--		  @pYearMth AS VARCHAR(6) = '201911',
--		@pShowType AS VARCHAR(10) = '',  
--		@pSearchKey AS NVARCHAR(50) = '',
--		@pPageNum INT = 1,
--		  @pPageSize INT = 99999
BEGIN
    /*
	exec [apiGet].[SUNKPI_GetAgentInLostLst] 10000000011226, '201807', '', ''
	exec [apiGet].[SUNKPI_GetAgentInLostLst] 1000002252, '201701', '', ''

	select * from musr WHERE wDept = 'DEVELOP'
*/
    SET NOCOUNT ON;

	--SET @pYearMth = '201802';
	SET @pPageSize = 99999;
	
	/*
	DECLARE @sRtn TABLE
	(
		wAgentCodeIn        VARCHAR(14),
		wAgentCode_Display  NVARCHAR(30),
		wAgentCName         NVARCHAR(50),
		wAgentNickName      NVARCHAR(40),
		wMDBossCName        NVARCHAR(30),
		wMDBossNickName     NVARCHAR(40),
		wAccountType        NVARCHAR(50),
		wStayArea           NVARCHAR(460),
		wLanguage           NVARCHAR(20),
		wFollowTeam         NVARCHAR(40),
		wFollowMember       NVARCHAR(30),
		wActivePeriodInDays INT,
		wLatestCompCName    NVARCHAR(30),
		wLatestInDateTime   DATETIME2(7), -- 本月最後一次入場
		wIsCurMth           VARCHAR(1),
		wIsLost             VARCHAR(1),
		wIsNonStdRolling    VARCHAR(1),
		wThreeMthRolling    NUMERIC(22, 4),
		wThreeMthTtlCredit  NUMERIC(22, 4),
		wCreditRollingRatio NUMERIC(12, 6),
		wLatestCapital      NUMERIC(22, 4),
		wLatestRolling      NUMERIC(22, 4),
		wLatestWinLoss      NUMERIC(22, 4),
		wIsBossSpecial      VARCHAR(1),
		wDaysNoRoll			NUMERIC(18, 4)
	);
    SELECT * FROM @sRtn AS sr;
	RETURN
	--*/

    DECLARE @sRole VARCHAR(20),
            @sNow DATETIME2 = dbo.fnUTC8Now();

	DECLARE @sCurYearMth VARCHAR(6) ,
            @sCurDateTime DATETIME2(7) ,
            @sCurMonthStartDateTime DATETIME2(7) ,
            @sCurMonthEndDateTime DATETIME2(7) ,
            @sIsCurrent VARCHAR(1) = 'Y',
			@sDateBeforeThreeMth DATE,
			@sEndDateOfThreeMth DATE,
			@sCreditRollingRatioStd NUMERIC(12, 6) = 3.15; -- 批額倍數N倍目標, OP#22126;

	SELECT  @sCurYearMth = wCurYearMth ,
            @sCurDateTime = wCurDateTime ,
            @sCurMonthStartDateTime = wCurMonthStartDateTime ,
            @sCurMonthEndDateTime = wCurMonthEndDateTime ,
            @sIsCurrent = wIsCurrent
    FROM    [dbo].[fnGetMD_MthPeriod](@pYearMth);

    SELECT TOP 1
           @sRole = etm.wRole
    FROM dbo.eTeamMembers AS etm
    WHERE etm.wUsrRID = @pUsrRid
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
          )
          AND etm.wStatus = 'A';

    --SELECT @sRole;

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

    SELECT @sDateBeforeThreeMth = srtym.wStartDate
    FROM #sRecentThreeYearMth AS srtym
    WHERE srtym.RN = 2;

	SELECT @sEndDateOfThreeMth = CAST(srtym.wEndDateTime AS DATE)
    FROM #sRecentThreeYearMth AS srtym
    WHERE srtym.RN = 0;

    --SELECT fgmaf.wTeamRID,
    --       fgmaf.wGroupID,
    --       fgmaf.wUsrRiD,
    --       fgmaf.wRole,
    --       fgmaf.wLvlAgentCodeIn,
    --       fgmaf.wAgentCodeIn,
    --       fgmaf.wIsFollow,
    --       fgmaf.wKPIDevelopmentRateType,
    --       fgmaf.wIncludeCreditRatioTarget,
    --       fgmaf.wIsBossSpecial
    --INTO #sTmpAgentFollowLst
    --FROM dbo.fnGetMDKPI_AgentFollow(@pUsrRid, @pYearMth, '', @sRole, @sIsCurrent, 0) AS fgmaf;

	CREATE TABLE #sTmpAgentFollowLst
	(
		wTeamRID                  BIGINT,
		wGroupID                  NVARCHAR(100),
		wUsrRiD                   BIGINT,
		wRole                     VARCHAR(10),
		wLvlAgentCodeIn           VARCHAR(14),
		wAgentCodeIn              VARCHAR(14),
		wIsFollow                 VARCHAR(1),
		wKPIDevelopmentRateType   VARCHAR(10),
		wIncludeCreditRatioTarget VARCHAR(1),
		wIsBossSpecial            VARCHAR(1)
	);

	DECLARE @pJsonOutput NVARCHAR(MAX);
	EXEC spq.GetMDKPI_AgentFollow @pUsrRid = @pUsrRid,                       
								  @pYearMth = @pYearMth,               
								  @pLineGrp = '',                    
								  @pRole = @sRole,                  
								  @pIsCurrent = @sIsCurrent,                  
								  @pTeamList = '',                    
								  @pJsonOutput = @pJsonOutput OUTPUT;

	INSERT INTO #sTmpAgentFollowLst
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
		   faf.wIncludeCreditRatioTarget,
		   faf.wIsBossSpecial
	FROM
		OPENJSON(@pJsonOutput)
		WITH
		(
			wTeamRID BIGINT '$.wTeamRID',
			wGroupID NVARCHAR(100) '$.wGroupID',
			wUsrRiD BIGINT '$.wUsrRiD',
			wRole VARCHAR(10) '$.wRole',
			wLvlAgentCodeIn VARCHAR(14) '$.wLvlAgentCodeIn',
			wAgentCodeIn VARCHAR(14) '$.wAgentCodeIn',
			wIsFollow VARCHAR(1) '$.wIsFollow', -- 'Y' = Follow Agent    
			wKPIDevelopmentRateType VARCHAR(10) '$.wKPIDevelopmentRateType',
			wIncludeCreditRatioTarget VARCHAR(1) '$.wIncludeCreditRatioTarget',
			wIsBossSpecial VARCHAR(1) '$.wIsBossSpecial'
		) AS faf;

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

	CREATE NONCLUSTERED INDEX TmpAgentFollowLst_01 ON #sTmpAgentFollowLst (wAgentCodeIn, wLvlAgentCodeIn); 

    SELECT DISTINCT
           stafl.wLvlAgentCodeIn AS wAgentCodeIn
    INTO #sUniAgentFollowLst
    FROM #sTmpAgentFollowLst AS stafl;

	-- 跟進戶口
    CREATE TABLE #sTmpAgentList
    (
        wUsrRiD      BIGINT,
        wRole        VARCHAR(30),
        wAgentCodeIn VARCHAR(14),
        wTeamRID     BIGINT
    );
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
    FROM #sTmpAgentFollowLst
    WHERE wIsFollow = 'Y';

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

    --SELECT * FROM #sUniAgentFollowLst AS suafl;

    --SELECT *
    --FROM #sTmpAgentFollowLst AS stafl;

    --GOTO END_LABEL;

	-- 最後轉碼日期

	BEGIN -- 最後A/B轉碼 Temp Table
	    PRINT '1: ' + CAST(dbo.fnUTC8Now() AS VARCHAR(50));
	    	SELECT ertd.wAgentCodeIn,
				   ertd.wYear + ertd.wMonth AS wYearMth,
				   MAX(ertd.wDate) AS wDate
			INTO #sTemp
			FROM dbo.eRollTranDtl AS ertd WITH (NOLOCK)
			WHERE EXISTS (SELECT 1 FROM #sTmpAgentFollowLst AS stafl WHERE stafl.wAgentCodeIn = ertd.wAgentCodeIn)
			GROUP BY ertd.wYear + ertd.wMonth,
					 ertd.wAgentCodeIn;

	    	;WITH cteData AS
	    	(
	    		SELECT ert.wAgentCodeIn,
	    			   MAX(ert.wDate) AS wDate
	    		FROM #sTemp AS ert WITH (NOLOCK)	
	    		WHERE ert.wYearMth <= @pYearMth
	    		GROUP BY ert.wAgentCodeIn
	    	)
	    	SELECT * INTO #sLastRollDate FROM cteData;

			IF OBJECT_ID('tempdb..#sTemp') IS NOT NULL
				DROP TABLE #sTemp;
	    
	    	PRINT '2: ' + CAST(dbo.fnUTC8Now() AS VARCHAR(50));
	    	;WITH cteCustWinLossTran AS
	    	(    
	    		SELECT pt.RollTranNo AS wRollTranNo,
	    			   (SUM(IIF(ptc.RecType = 'LEAVE', ptc.Amt, 0)) - SUM(IIF(ptc.RecType = 'CAPITAL', ptc.Amt, 0))) AS wWinLoss
	    		FROM #sTmpAgentFollowLst             AS stafl
	    		INNER JOIN SUNERP.dbo.PitTran        AS pt
	    			ON pt.AgentCodeIn = stafl.wAgentCodeIn
	    		INNER JOIN SUNERP.dbo.PitTranCapital AS ptc
	    			ON pt.RowID = ptc.PitTranRID
	    		WHERE ptc.RecStatus = 'A'
	    			  AND pt.PitYear + pt.PitMonth <= @pYearMth
	    		GROUP BY pt.RollTranNo
	    	),
	    		cteData AS
	    	(
	    		SELECT ROW_NUMBER() OVER (PARTITION BY stafl.wLvlAgentCodeIn ORDER BY ertd.wRollDateTime DESC) AS RN,
	    			   stafl.wUsrRiD                                                                           AS wUsrRiD,
	    			   stafl.wLvlAgentCodeIn,
	    			   stafl.wKPIDevelopmentRateType,
	    			   ertd.wCompNo,
	    			   ertd.wDate,
	    			   ertd.wYear + ertd.wMonth                                                                AS wYearMth,
	    			   'N'																					   AS wIsForeign,
	    			   ertd.wCurrCode                                                                          AS wCurrCode,
	    			   ISNULL(ert.wRollingKey * curr.wFxRate, 0)                                               AS wCapital,
	    			   ISNULL(ert.wRolling * curr.wFxRate, 0)                                                  AS wRolling,
	    			   ISNULL(wl.wWinLoss * curr.wFxRate, 0)                                                   AS wWinLoss
	    		FROM #sTmpAgentFollowLst    AS stafl
	    		INNER JOIN #sLastRollDate   AS slrd
	    			ON slrd.wAgentCodeIn = stafl.wAgentCodeIn
	    		INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
	    			ON ertd.wAgentCodeIn = slrd.wAgentCodeIn
	    			   AND ertd.wDate = slrd.wDate
	    		INNER JOIN dbo.eRollTran    AS ert WITH (NOLOCK)
	    			ON ert.wTranNo = ertd.wTranNo
	    		LEFT JOIN cteCustWinLossTran AS wl 
	    			ON wl.wRollTranNo = ert.wTranNo
	    		LEFT JOIN #sCurrLst         AS curr
	    			ON ert.wCurrCode = curr.wCurrCode
	    	)
	    	SELECT *
	    	INTO #sTmpRollTranDtl
	    	FROM cteData AS d
	    	WHERE d.RN = 1;		
	    
	    	PRINT '4: ' + CAST(dbo.fnUTC8Now() AS VARCHAR(50));
	END

	;WITH cteData AS
	(
		--SELECT stafl.wUsrRiD          AS wUsrRiD,
		--	   stafl.wLvlAgentCodeIn,
		--	   --stafl.wAgentCodeIn,
		--	   stafl.wKPIDevelopmentRateType,
		--	   ert.wCompNo,
		--	   ert.wDate,
		--	   ert.wYear + ert.wMonth AS wYearMth,
		--	   'N'                    AS wIsForeign,
		--	   ert.wCurrCode AS wCurrCode,
		--	   ert2.wRollingKey * curr.wFxRate AS wCapital,
		--	   ert.wRollingHKD * curr.wFxRate AS wRolling,
		--	   wlt.wWinLoss * curr.wFxRate AS wWinLoss
		--FROM #sTmpAgentFollowLst       AS stafl
		--INNER JOIN dbo.eRollTranDtl AS ert WITH (NOLOCK)
		--	ON stafl.wAgentCodeIn = ert.wAgentCodeIn
		--INNER JOIN dbo.eRollTran AS ert2 WITH (NOLOCK) 
		--	ON ert2.wTranNo = ert.wTranNo
		--LEFT JOIN cteCustWinLossTran AS wlt 
		--	ON wlt.wRollTranNo = ert2.wTranNo		
		--INNER JOIN dbo.mAgent       AS ma
		--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
		--	   AND
		--	   (
		--		   (
		--			   ma.wAgentType = 'GAMBLERS'
		--			   AND stafl.wIsFollow = 'Y'
		--		   )
		--		   OR ma.wAgentType <> 'GAMBLERS'
		--	   )
		--LEFT JOIN #sCurrLst curr
		--	   ON ert2.wCurrCode = curr.wCurrCode
		--WHERE ert.wYear + ert.wMonth <= @pYearMth
		--UNION
		SELECT strtd.wUsrRiD,
               strtd.wLvlAgentCodeIn,
               strtd.wKPIDevelopmentRateType,
               strtd.wCompNo,
               strtd.wDate,
               strtd.wYearMth,
               strtd.wIsForeign,
               strtd.wCurrCode,
               strtd.wCapital,
               strtd.wRolling,
               strtd.wWinLoss 
		FROM #sTmpRollTranDtl AS strtd
		UNION
		SELECT stafl.wUsrRiD                    AS wUsrRiD,
			   stafl.wLvlAgentCodeIn,
			   --stafl.wAgentCodeIn,
			   stafl.wKPIDevelopmentRateType,
			   ettieb.CompNo                    AS wCompNo,
			   ettieb.PitDate                   AS wDate,
			   ettieb.PitYear + ettieb.PitMonth AS wYearMth,
			   'N'                              AS wIsForeign,
			   ett.CurrCode AS wCurrCode,
			   (tghb.CustCurTableBal - tghb.WinlossAmt + tghb.Tips) * curr.wFxRate AS wCapital,
			   tghb.RollingAmt * curr.wFxRate AS wRolling,
			   tghb.WinlossAmt * curr.wFxRate AS wWinLoss
		FROM #sTmpAgentFollowLst                          AS stafl
		INNER JOIN SUNERP.dbo.TelebetTran              AS ett WITH (NOLOCK)
			ON stafl.wAgentCodeIn = ett.AgentCodeIn
		INNER JOIN SUNERP.dbo.TelebetTranDailySnapshot AS ettieb WITH (NOLOCK)
			ON ettieb.AdmissionID = ett.AdmissionID
		INNER JOIN sunerp.dbo.TelebetGameHistBal AS tghb WITH (NOLOCK)
			ON tghb.AdmissionID = ett.AdmissionID
		--INNER JOIN dbo.mAgent                          AS ma
		--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
		--	   AND
		--	   (
		--		   (
		--			   ma.wAgentType = 'GAMBLERS'
		--			   AND stafl.wIsFollow = 'Y'
		--		   )
		--		   OR ma.wAgentType <> 'GAMBLERS'
		--	   )
		LEFT JOIN #sCurrLst curr
			   ON ett.CurrCode = curr.wCurrCode
		WHERE ettieb.PitYear + ettieb.PitMonth <= @pYearMth
		UNION
		SELECT stafl.wUsrRiD AS wUsrRiD,
			   stafl.wLvlAgentCodeIn,
			   --stafl.wAgentCodeIn,
			   stafl.wKPIDevelopmentRateType,
			   ettieb.wCompNo,
			   ett.wDate,
			   ettieb.wYearMth,
			   'N'           AS wIsForeign,
			   ett.wCurrCode AS wCurrCode,
			   ettieb.wCapital * curr.wFxRate AS wCapital,
			   ettieb.wRolling * curr.wFxRate AS wRolling,
			   ettieb.wWinLoss * curr.wFxRate AS wWinLoss
		FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
		INNER JOIN dbo.eTelebetTran       AS ett WITH (NOLOCK)
			ON ettieb.wSessionID = ett.wSessionID
		INNER JOIN #sTmpAgentFollowLst       AS stafl
			ON stafl.wAgentCodeIn = ett.wAgentCodeIn
		--INNER JOIN dbo.mAgent             AS ma
		--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
		--	   AND
		--	   (
		--		   (
		--			   ma.wAgentType = 'GAMBLERS'
		--			   AND stafl.wIsFollow = 'Y'
		--		   )
		--		   OR ma.wAgentType <> 'GAMBLERS'
		--	   )
		LEFT JOIN #sCurrLst curr
			   ON ett.wCurrCode = curr.wCurrCode
		WHERE ettieb.wYearMth <= @pYearMth
			  AND ettieb.wType = 'DAY_END_SETTLE'
		UNION
		SELECT stafl.wUsrRiD          AS wUsrRiD,
			   stafl.wLvlAgentCodeIn,
			   --stafl.wAgentCodeIn,
			   stafl.wKPIDevelopmentRateType,
			   eftd.wCompNo,
			   eftd.wDate,
			   msp.wYear + msp.wMonth AS wYearMth,
			   'Y'                    AS wIsForeign,
			   eftd.wCapitalCurrCode AS wCurrCode,
			   eftd.wCapital * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) AS wCapital,
			   eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) AS wRolling,
			   eftd.wWinLoss * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) AS wWinLoss
		FROM dbo.eForeignTranDtl     AS eftd WITH (NOLOCK)
		INNER JOIN #sTmpAgentFollowLst  AS stafl
			ON stafl.wAgentCodeIn = eftd.wAgentCodeIn
		--INNER JOIN dbo.mAgent        AS ma
		--	ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
		--	   AND
		--	   (
		--		   (
		--			   ma.wAgentType = 'GAMBLERS'
		--			   AND stafl.wIsFollow = 'Y'
		--		   )
		--		   OR ma.wAgentType <> 'GAMBLERS'
		--	   )
		INNER JOIN dbo.mSettlePeriod AS msp
			ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
		LEFT JOIN dbo.mCurrencyPeriod mcp 
			    ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
	    LEFT JOIN dbo.mCurrencyPeriod mcp2 
			    ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
		WHERE msp.wYear + msp.wMonth <= @pYearMth
			  AND eftd.wStatusForeign NOT IN ( '4', '9' )
			  AND eftd.wGameSite NOT IN ('203', '205') -- OP#32059, Exclude 墨爾本皇冠和悉尼星城的海外點業績
		UNION
		SELECT stafl.wUsrRiD                                                                                                                   AS wUsrRiD,
			   stafl.wLvlAgentCodeIn,
			   --stafl.wAgentCodeIn,
			   stafl.wKPIDevelopmentRateType,
			   eotds.wCompNo,
			   eotds.wDate,
			   msp.wYear + msp.wMonth                                                                                                          AS wYearMth,
			   'N'                                                                                                                             AS wIsForeign,
			   curr.wCurrCode,
			   ISNULL(eotds.wCapital * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv)), 0) AS wCapital,
			   ISNULL(eotds.wRolling * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv)), 0) AS wRolling,
			   ISNULL(eotds.wWinLoss * (eotds.wMutiplyPercentage / 100) * ISNULL(curr.wFxRate, (eotds.wCustFxRate / eotds.wCustFxRateDiv)), 0) AS wWinLoss
		FROM opt.eOPTranDtlSection     AS eotds WITH (NOLOCK)
		INNER JOIN dbo.mSettlePeriod   AS msp
			ON msp.wPeriodCodeIn = eotds.wPeriodCodeIn
		INNER JOIN #sTmpAgentFollowLst AS stafl
			ON stafl.wAgentCodeIn = eotds.wIntroducer
		LEFT JOIN #tmpCurrRateOpRoll   AS curr
			ON eotds.wCustCurrCode = curr.wCurrCode
			   AND curr.wYearMth = msp.wYear + msp.wMonth
		WHERE eotds.wStatusOperate NOT IN ( '4', '9' )
	),
		  cteLastRolling AS
	(
		SELECT ROW_NUMBER() OVER (PARTITION BY cteData.wLvlAgentCodeIn ORDER BY cteData.wDate DESC) AS RN,
			   cteData.wUsrRiD,
			   cteData.wLvlAgentCodeIn,
			   --cteData.wAgentCodeIn,
			   cteData.wKPIDevelopmentRateType,
			   cteData.wCompNo,
			   cteData.wDate,
			   cteData.wYearMth,
			   cteData.wIsForeign,
               cteData.wCurrCode,
               cteData.wCapital,
               cteData.wRolling,
               cteData.wWinLoss
		FROM cteData
	)
	SELECT *
	INTO #sLastRolling
	FROM cteLastRolling
	WHERE cteLastRolling.RN = 1;

	PRINT '5: ' + CAST(dbo.fnUTC8Now() AS VARCHAR(50));

	--SELECT * FROM #sLastRolling AS slr;

	WITH cteRolling AS (
		--SELECT ert.wAgentCodeIn, ert.wDate AS wInDateTime FROM dbo.eRollTranDtl AS ert WITH (NOLOCK)
		--UNION ALL
		--SELECT eftd.wAgentCodeIn, eftd.wDate AS wInDateTime FROM dbo.eForeignTranDtl AS eftd WITH (NOLOCK) 
		--WHERE eftd.wStatusForeign NOT IN ('4', '9')
		--UNION ALL
  --      SELECT ett.wAgentCodeIn, ettieb.wDate AS wInDateTime FROM dbo.eTelebetTranInfo_EasyBet AS ettieb WITH (NOLOCK)
		--INNER JOIN dbo.eTelebetTran AS ett WITH (NOLOCK) ON ettieb.wSessionID = ett.wSessionID
		--WHERE ettieb.wType = 'DAY_END_SETTLE'
		--UNION
		--SELECT tt.AgentCodeIn AS wAgentCodeIn, ttds.PitDate AS wInDateTim FROM SUNERP.dbo.TelebetTranDailySnapshot AS ttds WITH (NOLOCK)
		--INNER JOIN SUNERP.dbo.TelebetTran AS tt WITH (NOLOCK) ON tt.AdmissionID = ttds.AdmissionID
		SELECT slr.wLvlAgentCodeIn AS wAgentCodeIn, slr.wDate AS wInDateTime FROM #sLastRolling AS slr
	),
	cteIsLost AS
    (
        SELECT stafl.wUsrRiD AS wUsrRiD,
               stafl.wLvlAgentCodeIn AS wAgentCodeIn,
               IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, ma.wCreateDate))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days
               --MAX(ISNULL(mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign, 0)) AS wCreditAmt,
        FROM #sTmpAgentFollowLst AS stafl
		INNER JOIN dbo.mAgent AS ma ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
		--INNER JOIN dbo.mAgent AS ma
  --              ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
  --                 AND
  --                 (
  --                     (
  --                         ma.wAgentType = 'GAMBLERS'
  --                         AND stafl.wIsFollow = 'Y'
  --                     )
  --                     OR ma.wAgentType <> 'GAMBLERS'
  --                 )
        LEFT JOIN cteRolling AS ert
            ON stafl.wAgentCodeIn = ert.wAgentCodeIn
        --LEFT JOIN dbo.mAgentCredit AS mac
        --    ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
        --       AND
        --       (
        --           (
        --               mac.wType = 'LIVE'
        --               AND @sIsCurrent = 'Y'
        --           )
        --           OR
        --           (
        --               mac.wType = 'DATE'
        --               AND mac.wDate = CAST(@sCurDateTime AS DATE)
        --               AND @sIsCurrent = 'N'
        --           )
        --       )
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
               ISNULL(SUM(mabrm.wRollingAPlayHKD_WithoutInstant + mabrm.wRollingBPlayHKD_WithoutInstant + mabrm.wForeignTranHKD), 0) AS wRollingHKD
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sRecentThreeYearMth AS srtym
            ON srtym.wYearMth = mabrm.wYearMth
        --INNER JOIN #sAgentList AS sal
        --	ON sal.wAgentCodeIn = mabrm.wAgentCodeIn
        INNER JOIN #sTmpAgentFollowLst AS staf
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
        INNER JOIN #sTmpAgentFollowLst AS staf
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

	--SELECT * FROM #sAllThreeMthRolling AS satmr;

    -- (本月KPI週期 + 前2個月) 月尾最後一天IOU+公U+營運+海外 額度
	-- OP#22447, MD KPI批額轉碼倍數批額計算公式修改, 2018-10-08
    BEGIN;
        /*WITH cteCreditTranSource AS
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
               MAX(ISNULL(rtn.wCreditAmt, 0) + ISNULL(rtn.wCreditCapitalAmt, 0) + ISNULL(rtn.wCreditAmtYellow, 0) + ISNULL(rtn.wCreditAmtForeign, 0)) AS wTtlCreditAmt,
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
        GROUP BY CAST(rtn.wCurDateTime AS DATE),
                 DATEDIFF(DAY, rtn.wStartDateTime, rtn.wEndDateTime),
                 rtn.wAgentCodeIn,
                 rtn.wCurrCode,
                 rtn.wYear,
                 rtn.wMonth,
                 rtn.wStartDate,
                 rtn.wEndDate,
                 rtn.wStartDateTime,
                 rtn.wEndDateTime;

        --      SELECT *
        --      FROM #sTmpCreditTranResult AS tr
        --ORDER BY tr.wAgentCodeIn, tr.wCurrCode, tr.wYear + tr.wMonth, tr.RN;

        --GOTO ENDLABEL;
        --WHERE tr.wAgentCodeIn = '1600037739'
        --ORDER BY tr.wAgentCodeIn, tr.wCurrCode, tr.wCurDate;

        -- Handle當月多過一條CreditTran的Agent
        WITH cteToDoLst AS
        (
            /**********START Get 當月 beginning Credit Amt**********/
            SELECT 0 AS RN,
                   i.wAgentCodeIn,
                   i.wCurrCode,
                   i.wTtlCreditAmt,
                   i.wStartDate AS wCurDate,
                   i.wYear,
                   i.wMonth,
                   i.wStartDate,
                   i.wEndDate,
                   i.wStartDateTime,
                   i.wEndDateTime,
                   i.wNumOfDays
            FROM
            (
                SELECT ROW_NUMBER() OVER (PARTITION BY ect.wAgentCodeIn,
                                                       ect.wCurrCode,
                                                       tr.wYear + tr.wMonth
                                          ORDER BY ect.wCurDateTime DESC
                                         ) AS RN,
                       ect.wAgentCodeIn,
                       ect.wCurrCode,
                       ect.wCurDateTime,
                       (ISNULL(ect.wCreditAmt, 0) + ISNULL(ect.wCreditCapitalAmt, 0) + ISNULL(ect.wCreditAmtYellow, 0) + ISNULL(ect.wCreditAmtForeign, 0)) AS wTtlCreditAmt,
                       tr.wYear,
                       tr.wMonth,
                       tr.wStartDate,
                       tr.wEndDate,
                       tr.wStartDateTime,
                       tr.wEndDateTime,
                       tr.wNumOfDays
                FROM dbo.eCreditTran AS ect
                INNER JOIN #sTmpCreditTranResult AS tr
                    ON tr.wAgentCodeIn = ect.wAgentCodeIn
                       AND tr.wCurrCode = ect.wCurrCode
                       AND CAST(ect.wCurDateTime AS DATE) < tr.wCurDate
                       AND tr.RN = 1
                WHERE tr.wCurDate
                      BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE)
                      AND tr.wCurDate <> tr.wStartDate
            ) AS i
            WHERE i.RN = 1
            /**********END Get 當月 beginning Credit Amt**********/
            UNION ALL
            SELECT tr.RN,
                   tr.wAgentCodeIn,
                   tr.wCurrCode,
                   tr.wTtlCreditAmt,
                   IIF(tr.wCurDate BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE), tr.wCurDate, tr.wStartDate) AS wCurDate,
                   tr.wYear,
                   tr.wMonth,
                   tr.wStartDate,
                   tr.wEndDate,
                   tr.wStartDateTime,
                   tr.wEndDateTime,
                   tr.wNumOfDays
            FROM #sTmpCreditTranResult AS tr
        --WHERE tr.wCurDate
        --BETWEEN CAST(tr.wStartDateTime AS DATE) AND CAST(tr.wEndDateTime AS DATE)
        )
        SELECT *
        INTO #sToDoLst
        FROM cteToDoLst;
		*/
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

		--SELECT * FROM #sCreditTran sct WHERE sct.wAgentCodeIn = '1600041286'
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

			--SELECT * FROM #sCreditTran sct WHERE sct.wAgentCodeIn = '1600041286'			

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

				--SELECT * FROM #sCreditTran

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

        --SELECT *
        --FROM #sToDoLst AS stdl
        --ORDER BY stdl.wAgentCodeIn, stdl.wCurrCode, stdl.wYear, stdl.wMonth, stdl.RN;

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
           IIF(ISNULL(satmct.wTtlCredit, 0) = 0, @sCreditRollingRatioStd, ISNULL(satmr.wRollingHKD, 0) / ISNULL(satmct.wTtlCredit, 0)) AS wCreditRollingRatio,
		   staf.wIncludeCreditRatioTarget
    INTO #sCreditRollingRatio
    FROM #sTmpAgentFollowLst AS staf
    LEFT JOIN #sAllThreeMthCreditTran AS satmct
        ON satmct.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
    LEFT JOIN #sAllThreeMthRolling AS satmr
        ON satmr.wLvlAgentCodeIn = staf.wLvlAgentCodeIn
    WHERE staf.wIsFollow = 'Y';
          --AND staf.wIncludeCreditRatioTarget = 'Y';

	--SELECT * FROM #sCreditRollingRatio AS scrr;

	---- E City Telebet >= 2019-03-31
	--WITH cteLastTelebet AS
	--(
	--	SELECT ROW_NUMBER() OVER (PARTITION BY stafl.wLvlAgentCodeIn
	--							  ORDER BY tgh.PitDate DESC
	--							 )        AS RN,
	--		   stafl.wLvlAgentCodeIn,
	--		   tt.AgentCodeIn,
	--		   tgh.CompNo,
	--		   tt.CurrCode,
	--		   tgh.AdmissionID,
	--		   tgh.PitDate,
	--		   tgh.PitYear + tgh.PitMonth AS YearMth
	--	FROM #sTmpAgentFollowLst              AS stafl
	--	INNER JOIN SUNERP.dbo.TelebetTran     AS tt WITH (NOLOCK)
	--		ON tt.AgentCodeIn = stafl.wAgentCodeIn
	--	INNER JOIN SUNERP.dbo.TelebetTranDailySnapshot AS tgh WITH (NOLOCK)
	--		ON tgh.AdmissionID = tt.AdmissionID
	--	INNER JOIN dbo.mAgent                 AS ma
	--		ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
	--		   AND
	--		   (
	--			   (
	--				   ma.wAgentType = 'GAMBLERS'
	--				   AND stafl.wIsFollow = 'Y'
	--			   )
	--			   OR ma.wAgentType <> 'GAMBLERS'
	--		   )
	--	WHERE tgh.PitYear + tgh.PitMonth <= @pYearMth
	--)
	--SELECT cltb.wLvlAgentCodeIn                                                AS wAgentCodeIn,
	--	   cltb.CompNo                                                         AS wCompNo,
	--	   cltb.PitDate                                                        AS wInDateTime,
	--	   IIF(cltb.YearMth = @pYearMth, 'Y', 'N')                             AS wIsCurMth,
	--	   'N'                                                                 AS wIsForeign,
	--	   (tghb.CustCurTableBal - tghb.WinlossAmt + tghb.Tips) * curr.wFxRate AS wLatestCapital,
	--	   (tghb.RollingAmt) * curr.wFxRate                                    AS wLatestRolling,
	--	   (tghb.WinlossAmt) * curr.wFxRate                                    AS wLatestWinLoss,
	--	   cltb.YearMth                                                        AS wYearMth
	--INTO #sECityTelebet
	--FROM cteLastTelebet                      AS cltb
	--INNER JOIN SUNERP.dbo.TelebetGameHistBal AS tghb WITH (NOLOCK)
	--	ON tghb.AdmissionID = cltb.AdmissionID
	--	   AND cltb.RN = 1
	--LEFT JOIN #sCurrLst                      AS curr
	--	ON cltb.CurrCode = curr.wCurrCode
	--WHERE cltb.YearMth <= @pYearMth;
    
	---- 入場日期要逐日計, 所以先從 eRollTranDtl query
	--SELECT ertd.wAgentCodeIn,
	--	   ertd.wTranNo,
	--	   MAX(ertd.wDate) AS wInDateTime,
	--	   MAX(ertd.wYear + ertd.wMonth) AS wYearMth
	--INTO #sLastRolling
	--FROM #sTmpAgentFollowLst    AS stafl
	--INNER JOIN dbo.eRollTranDtl AS ertd WITH (NOLOCK)
	--	ON ertd.wAgentCodeIn = stafl.wAgentCodeIn
	--WHERE ertd.wYear + ertd.wMonth <= @pYearMth
	--GROUP BY ertd.wAgentCodeIn,
	--		 ertd.wTranNo;
	

 --   WITH cteRollTran_Tmp AS
 --   (
 --       SELECT --ROW_NUMBER() OVER (PARTITION BY stafl.wLvlAgentCodeIn ORDER BY ert.wInDateTime DESC) AS RN,
 --              stafl.wLvlAgentCodeIn AS wAgentCodeIn,
 --              ert.wCompNo,
 --              ertd.wInDateTime,
 --              IIF(ertd.wYearMth = @pYearMth, 'Y', 'N') AS wIsCurMth,
	--		   'N' AS wIsForeign,
	--		   ert.wRollingKey * curr.wFxRate AS wLatestCapital,
	--		   ert.wRolling * curr.wFxRate AS wLatestRolling,
	--		   ccwlt.wWinLoss * curr.wFxRate  AS wLatestWinLoss,
	--		   ertd.wYearMth
 --       FROM #sTmpAgentFollowLst AS stafl
	--	INNER JOIN dbo.eRollTran AS ert ON stafl.wAgentCodeIn = ert.wAgentCodeIn
	--	INNER JOIN #sLastRolling AS ertd ON ert.wTranNo = ertd.wTranNo
 --           INNER JOIN dbo.mAgent AS ma
 --               ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
 --                  AND
 --                  (
 --                      (
 --                          ma.wAgentType = 'GAMBLERS'
 --                          AND stafl.wIsFollow = 'Y'
 --                      )
 --                      OR ma.wAgentType <> 'GAMBLERS'
 --                  )
 --           --INNER JOIN dbo.mSettlePeriod AS msp
 --           --    ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
	--		LEFT JOIN cteCustWinLossTran ccwlt
	--		    ON ert.wTranNo=ccwlt.wRollTranNo
	--		LEFT JOIN #sCurrLst AS curr
	--		    ON curr.wCurrCode = ert.wCurrCode
	--		WHERE ertd.wYearMth <= @pYearMth
	--	UNION 
	--	SELECT stafl.wLvlAgentCodeIn AS wAgentCodeIn,
 --              ettieb.wCompNo,
 --              ettieb.wDate AS wInDateTime,
 --              IIF(ettieb.wYearMth = @pYearMth, 'Y', 'N') AS wIsCurMth,
	--		   'N' AS wIsForeign,
	--		   ettieb.wCapital * curr.wFxRate AS wLatestCapital,
	--		   ettieb.wRolling * curr.wFxRate AS wLatestRolling,
	--		   ettieb.wWinLoss * curr.wFxRate  AS wLatestWinLoss,
	--		   ettieb.wYearMth
	--	FROM dbo.eTelebetTranInfo_EasyBet AS ettieb
	--	INNER JOIN dbo.eTelebetTran AS ett 
	--	        ON ettieb.wSessionID = ett.wSessionID
	--	INNER JOIN #sTmpAgentFollowLst AS stafl
 --               ON stafl.wAgentCodeIn = ett.wAgentCodeIn
 --           INNER JOIN dbo.mAgent AS ma
 --               ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
 --                  AND
 --                  (
 --                      (
 --                          ma.wAgentType = 'GAMBLERS'
 --                          AND stafl.wIsFollow = 'Y'
 --                      )
 --                      OR ma.wAgentType <> 'GAMBLERS'
 --                  )
	--	LEFT JOIN #sCurrLst curr
	--		   ON ett.wCurrCode = curr.wCurrCode 
	--		WHERE ettieb.wYearMth <= @pYearMth AND ettieb.wType = 'DAY_END_SETTLE'
	--	UNION
	--	SELECT --ROW_NUMBER() OVER (PARTITION BY stafl.wLvlAgentCodeIn ORDER BY ert.wInDateTime DESC) AS RN,
 --              stafl.wLvlAgentCodeIn AS wAgentCodeIn,
 --              eftd.wCompNo,
 --              eftd.wDate AS wInDateTime,
 --              IIF(msp.wYear + msp.wMonth = @pYearMth, 'Y', 'N') AS wIsCurMth,
	--		   'Y' AS wIsForeign,
	--		   eftd.wCapital * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) AS wLatestCapital,
	--		   eftd.wRolling * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv) AS wLatestRolling,
	--		   eftd.wWinLoss * ISNULL(mcp.wFxRateDivide,mcp2.wFxRateDivide * eftd.wCapitalFxRate / eftd.wCapitalFxRateDiv)  AS wLatestWinLoss,
	--		   msp.wYear + msp.wMonth AS wYearMth
 --       FROM dbo.eForeignTranDtl AS eftd
 --           INNER JOIN #sTmpAgentFollowLst AS stafl
 --               ON stafl.wAgentCodeIn = eftd.wAgentCodeIn
 --           INNER JOIN dbo.mAgent AS ma
 --               ON ma.wAgentCodeIn = stafl.wLvlAgentCodeIn
 --                  AND
 --                  (
 --                      (
 --                          ma.wAgentType = 'GAMBLERS'
 --                          AND stafl.wIsFollow = 'Y'
 --                      )
 --                      OR ma.wAgentType <> 'GAMBLERS'
 --                  )
 --           INNER JOIN dbo.mSettlePeriod AS msp
 --               ON msp.wPeriodCodeIn = eftd.wPeriodCodeIn
 --           LEFT JOIN dbo.mCurrencyPeriod mcp 
	--		    ON mcp.wCurrCode = 'HKD' AND mcp.wToCurrCode = eftd.wCapitalCurrCode AND mcp.wDate = eftd.wDate
	--        LEFT JOIN dbo.mCurrencyPeriod mcp2 
	--		    ON mcp2.wCurrCode = 'HKD' AND mcp2.wToCurrCode = eftd.wCustCurrCode AND mcp2.wDate = eftd.wDate
	--		WHERE msp.wYear + msp.wMonth <= @pYearMth AND eftd.wStatusForeign NOT IN ('4', '9')
	--	UNION
	--	SELECT sect.wAgentCodeIn,
 --              sect.wCompNo,
 --              sect.wInDateTime,
 --              sect.wIsCurMth,
 --              sect.wIsForeign,
 --              sect.wLatestCapital,
 --              sect.wLatestRolling,
 --              sect.wLatestWinLoss,
 --              sect.wYearMth 
	--	FROM #sECityTelebet AS sect
 --   ), cteRollTran AS 
	--(
	--	SELECT ROW_NUMBER() OVER (PARTITION BY stafl.wAgentCodeIn ORDER BY stafl.wInDateTime DESC) AS RN,
	--		stafl.wAgentCodeIn, stafl.wCompNo, stafl.wInDateTime, stafl.wIsCurMth, stafl.wIsForeign, stafl.wLatestCapital,
	--		stafl.wLatestRolling, stafl.wLatestWinLoss
	--	FROM cteRollTran_Tmp stafl
	--)
	--SELECT * INTO #sRollTran FROM cteRollTran WHERE cteRollTran.RN = 1;

	SELECT wLvlAgentCodeIn AS wAgentCodeIn,
               slr.wCompNo,
               slr.wDate AS wInDateTime,
               IIF(slr.wYearMth = @pYearMth, 'Y', 'N') AS wIsCurMth,
               slr.wIsForeign,
               slr.wCapital AS wLatestCapital,
               slr.wRolling AS wLatestRolling,
               slr.wWinLoss AS wLatestWinLoss,
			   slr.wYearMth
		INTO #sRollTran
		FROM #sLastRolling AS slr;


		--cteIsLost AS
  --  (
		--SELECT stafl.wLvlAgentCodeIn AS wAgentCodeIn,
		--	   IIF(DATEADD(DAY, 90, MAX(ISNULL(ert.wInDateTime, '1900-01-01'))) > @sCurDateTime, 'Y', 'N') AS wRollIn90Days,
		--	   MAX(ISNULL(mac.wCreditAmt + mac.wCreditCapitalAmt + mac.wCreditAmtYellow + mac.wCreditAmtForeign, 0)) AS wCreditAmt
		--FROM dbo.eRollTran AS ert
		--INNER JOIN #sTmpAgentFollowLst AS stafl
		--	ON stafl.wAgentCodeIn = ert.wAgentCodeIn
		--LEFT JOIN dbo.mAgentCredit AS mac
		--	ON mac.wAgentCodeIn = stafl.wLvlAgentCodeIn
		--	   AND
		--	   (
		--		   (
		--			   mac.wType = 'LIVE'
		--			   AND @sIsCurrent = 'Y'
		--		   )
		--		   OR
		--		   (
		--			   mac.wType = 'DATE'
		--			   AND mac.wDate = CAST(@sCurDateTime AS DATE)
		--			   AND @sIsCurrent = 'N'
		--		   )
		--	   )
		----INNER JOIN dbo.mSettlePeriod AS msp
		----	ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		--WHERE stafl.wIsBossSpecial = 'N'
		--GROUP BY stafl.wLvlAgentCodeIn
  --  ),
    WITH cteAgentInOutPeriod AS
    (
        SELECT maiop.wAgentCodeIn,
               ISNULL(SUM(maiop.wInDateCount), 0) AS wInDays,
               ISNULL(SUM(maiop.wInCount), 0) AS wInCount,
               ISNULL(SUM(maiop.wOutDateCount), 0) AS wOutDays,
               ISNULL(SUM(maiop.wOutCount), 0) AS wOutCount
        FROM dbo.mAgentInOutPeriod AS maiop
        WHERE maiop.wType = 'A'
        GROUP BY maiop.wAgentCodeIn
    ),
         cteAgentFollow AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY stafl.wAgentCodeIn ORDER BY mu.wUsrId) AS RN,
               stafl.wTeamRID,
               stafl.wUsrRiD,
               mt.wName,
               mu.wCName,
               stafl.wAgentCodeIn
        FROM #sTmpAgentFollowLst AS stafl
            INNER JOIN dbo.mTeam AS mt
                ON mt.RowId = stafl.wTeamRID
            INNER JOIN dbo.mUsr AS mu
                ON mu.RowID = stafl.wUsrRiD
        WHERE stafl.wIsFollow = 'Y'
    ), 
	
	     cteResult AS 
    (
       SELECT ma.wAgentCodeIn,
           ma.wAgentCode_Display,
           ma.wCName AS wAgentCName,
           ma.wNickName AS wAgentNickName,
           ISNULL(ma2.wCName, '') AS wMDBossCName,
           ISNULL(ma2.wNickName, '') AS wMDBossNickName,
           mlu.wTitle AS wAccountType,
           ISNULL(mc.wCName, '') + ISNULL(mcd.wCName, '') + ISNULL(mcd.wCSuffix, '') + ISNULL(mcd2.wCName, '')
           + ISNULL(mcd2.wCSuffix, '') + ISNULL(mcd3.wCName, '') + ISNULL(mcd3.wCSuffix, '') AS wStayArea,
           ISNULL(mal.wCName, '') AS wLanguage,
           ISNULL(caf.wName, '') AS wFollowTeam,
           ISNULL(caf.wCName, '') AS wFollowMember,
           (CASE
                WHEN iop.wOutCount <> 0 THEN
                    iop.wOutDays / iop.wOutCount
                ELSE
                    0
            END
           ) AS wActivePeriodInDays,
           IIF(crt.wIsForeign = 'Y', N'海外', ISNULL(mc2.wCName, '')) AS wLatestCompCName,
           crt.wInDateTime AS wLatestInDateTime,
           ISNULL(crt.wIsCurMth, 'N') AS wIsCurMth,
           IIF(cil.wAgentCodeIn IS NOT NULL, 'Y', 'N') AS wIsLost,
		   IIF(scrr.wCreditRollingRatio < @sCreditRollingRatioStd AND scrr.wIncludeCreditRatioTarget = 'Y', 'Y', 'N') AS wIsNonStdRolling,
		   CAST((ISNULL(scrr.wRollingHKD, 0) / 10000) AS NUMERIC(22, 4)) AS wThreeMthRolling,
		   CAST((ISNULL(scrr.wTtlCredit, 0) / 10000) AS NUMERIC(22, 4)) AS wThreeMthTtlCredit,
		   ROUND(ISNULL(scrr.wCreditRollingRatio, 0), 2, 1) AS wCreditRollingRatio,
		   CAST(ROUND((ISNULL(crt.wLatestCapital,0) / 10000),0,1) AS NUMERIC(22, 4)) AS wLatestCapital,
		   CAST(ROUND((ISNULL(crt.wLatestRolling,0) / 10000),0,1) AS NUMERIC(22, 4)) AS wLatestRolling,
		   CAST(ROUND((ISNULL(crt.wLatestWinLoss,0) / 10000),0,1) AS NUMERIC(22, 4)) AS wLatestWinLoss,
		   ISNULL(mai.wValue,'N') AS wIsBossSpecial,
		   CAST(ROUND(DATEDIFF(MINUTE, ISNULL(crt.wInDateTime, ma.wCreateDate), @sCurDateTime) / (60.0 * 24.0), 4) AS NUMERIC(18, 4)) AS wDaysNoRoll
    FROM #sUniAgentFollowLst AS suafl
        INNER JOIN dbo.mAgent AS ma   
            ON ma.wAgentCodeIn = suafl.wAgentCodeIn
        INNER JOIN dbo.mAgentExt AS mae  
            ON mae.wAgentCodeIn = ma.wAgentCodeIn  
		LEFT JOIN dbo.mAgentIdentity mai  
		    ON mai.wAgentCodeIn = ma.wAgentCodeIn 
			   AND mai.wType='BOSS_SPECIAL' 
			   AND mai.wValue='Y'
        LEFT JOIN #sRollTran AS crt  
            ON crt.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN #sLostAgent AS cil
            ON cil.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN dbo.mAgent AS ma2  
            ON ma.wAgentCodeIn = ma2.wUpLvlAgentCodeIn
               AND ma2.wAuthIdentity = 'MDBOSS'
               AND ma2.wType = 'AUTH'
               AND ma2.wStatus = 'A'
        LEFT JOIN cteAgentFollow AS caf 
            ON caf.wAgentCodeIn = ma.wAgentCodeIn
               AND caf.RN = 1
        LEFT JOIN cteAgentInOutPeriod AS iop  
            ON iop.wAgentCodeIn = ma.wAgentCodeIn
        LEFT JOIN dbo.mLookUp AS mlu
            ON mlu.wCode = ma.wAccountType
               AND mlu.wType = 'AGENT_ACCT_TYPE'
        LEFT JOIN dbo.mCountry AS mc         
            ON mc.wCountryCode = ma.wNationality 
        LEFT JOIN dbo.mCountryDtl mcd         
            ON mcd.wCountryDtlCode = mae.wProvinceCode
        LEFT JOIN dbo.mCountryDtl mcd2         
            ON mcd2.wCountryDtlCode = mae.wCityCode
        LEFT JOIN dbo.mCountryDtl mcd3         
            ON mcd3.wCountryDtlCode = mae.wCountyCode
        LEFT JOIN dbo.mAgentLang AS mal           
            ON mal.wLangCode = ma.wLang1
        LEFT JOIN dbo.mCompany AS mc2
            ON mc2.wCompNo = crt.wCompNo
		LEFT JOIN #sCreditRollingRatio AS scrr 
			ON scrr.wLvlAgentCodeIn = suafl.wAgentCodeIn 
			   --AND scrr.wCreditRollingRatio < @sCreditRollingRatioStd
		WHERE (@pSearchKey = '' OR ma.wAgentCode_Display LIKE '%' + @pSearchKey +'%' OR ma.wAgentCode LIKE '%' + @pSearchKey +'%' OR ma.wCName LIKE '%' + @pSearchKey +'%' OR ma.wEName LIKE '%' + @pSearchKey +'%')
	)

    SELECT *
    FROM cteResult AS sr
	WHERE ((@pShowType = 'CurMth' AND sr.wIsCurMth = 'Y') OR 
		(@pShowType = 'Lost' AND sr.wIsLost = 'Y') OR 
		(@pShowType = ''))
	ORDER BY wAgentCode_Display 
	OFFSET @pPageSize * (@pPageNum - 1) ROWS

	FETCH NEXT @pPageSize ROWS ONLY OPTION (RECOMPILE);

    END_LABEL:
    BEGIN
        IF OBJECT_ID('tempdb..#sTmpAgentFollowLst') IS NOT NULL
            DROP TABLE #sTmpAgentFollowLst;
        IF OBJECT_ID('tempdb..#sUniAgentFollowLst') IS NOT NULL
            DROP TABLE #sUniAgentFollowLst;
		IF OBJECT_ID('tempdb..#sAllThreeMthCreditTran') IS NOT NULL
            DROP TABLE #sAllThreeMthCreditTran;
		IF OBJECT_ID('tempdb..#sAllThreeMthRolling') IS NOT NULL
            DROP TABLE #sAllThreeMthRolling;
		IF OBJECT_ID('tempdb..#sCreditRollingRatio') IS NOT NULL
            DROP TABLE #sCreditRollingRatio;
		IF OBJECT_ID('tempdb..#sLostAgent') IS NOT NULL
            DROP TABLE #sLostAgent;
		IF OBJECT_ID('tempdb..#sRecentThreeYearMth') IS NOT NULL
            DROP TABLE #sRecentThreeYearMth;
		IF OBJECT_ID('tempdb..#sRollingIn90Days') IS NOT NULL
            DROP TABLE #sRollingIn90Days;
		IF OBJECT_ID('tempdb..#sTmpAgentList') IS NOT NULL
            DROP TABLE #sTmpAgentList;
		IF OBJECT_ID('tempdb..#sTmpCreditTranResult') IS NOT NULL
            DROP TABLE #sTmpCreditTranResult;
		IF OBJECT_ID('tempdb..#sTmpCurrRateMth') IS NOT NULL
            DROP TABLE #sTmpCurrRateMth;
		IF OBJECT_ID('tempdb..#sToDoLst') IS NOT NULL
            DROP TABLE #sToDoLst;
		IF OBJECT_ID('tempdb..#tmpCurrRateOpRoll') IS NOT NULL
            DROP TABLE #tmpCurrRateOpRoll;
		IF OBJECT_ID('tempdb..#sTempAllCreditTran') IS NOT NULL
            DROP TABLE #sTempAllCreditTran;
		IF OBJECT_ID('tempdb..#sCurrLst') IS NOT NULL
			DROP TABLE #sCurrLst;
		IF OBJECT_ID('tempdb..#tmpCreditTran') IS NOT NULL
			DROP TABLE #tmpCreditTran
		IF OBJECT_ID('tempdb..#tmpCreditTranPreset') IS NOT NULL
			DROP TABLE #tmpCreditTranPreset
		IF OBJECT_ID('tempdb..#sCreditTran') IS NOT NULL
			DROP TABLE #sCreditTran;
		IF OBJECT_ID('tempdb..#sRollTran') IS NOT NULL
			DROP TABLE #sRollTran;
		IF OBJECT_ID('tempdb..#sLastRolling') IS NOT NULL
			DROP TABLE #sLastRolling;
		IF OBJECT_ID('tempdb..#sECityTelebet') IS NOT NULL
			DROP TABLE #sECityTelebet;
		IF OBJECT_ID('tempdb..#sTmpRollTranDtl') IS NOT NULL
			DROP TABLE #sTmpRollTranDtl;
		IF OBJECT_ID('tempdb..#sLastRollTranDtlPerAgent') IS NOT NULL
			DROP TABLE #sLastRollTranDtlPerAgent;
		IF OBJECT_ID('tempdb..#sLastRollDate') IS NOT NULL
			DROP TABLE #sLastRollDate;
    END;
END




















GO
