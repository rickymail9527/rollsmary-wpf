SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetMDAssetByCurrCodeV2]
(
    /*		
		客戶報表 V3 - 資產分佈
		EXEC [spq].[GetMDAssetByCurrCodeV2] '1000010180', '2015', '10', 'N';

	*/
    @pAgentCodeIn AS  VARCHAR(14),
    @pYear AS         VARCHAR(4),
    @pMonth AS        VARCHAR(2),
    @pShowSubLevel AS VARCHAR(1)
)
AS
--DECLARE @pAgentCodeIn AS VARCHAR(14) = '4000029818',
--        @pYear AS VARCHAR(4) = '2018',
--        @pMonth AS VARCHAR(2) = '10',
--		@pShowSubLevel AS VARCHAR(1) = 'Y';



BEGIN
    SET NOCOUNT ON;

    -- Jay: Clone for VS get DataStructure ------
    /*
    DECLARE @sRtnLst TABLE
    (
    	   RowID				 BIGINT,
	   wCompNo			 INT,
	   wCageCodeIn			 VARCHAR(14),
	   wLocation			 VARCHAR(50),
	   wCurrCode			 VARCHAR(3),
	   wCurrCName			 NVARCHAR(20),
	   wAgentCodeIn		 VARCHAR(14),
	   wIOUPenalty			 NUMERIC(18, 4) DEFAULT 0,
	   wBAmount			 NUMERIC(18, 4) DEFAULT 0,	   
	   wCapitalAmt		 NUMERIC(18, 4) DEFAULT 0,
	   wMthInterestAmt		 NUMERIC(18, 4) DEFAULT 0,
	   wHoldChipAmt		 NUMERIC(18, 4) DEFAULT 0,
	   wCreditAmt		      NUMERIC(18, 4) DEFAULT 0,
	   wFreezeAmt		      NUMERIC(18, 4) DEFAULT 0
	)
	SELECT * FROM @sRtnLst
	RETURN;
	--*/

    DECLARE @sYearMth VARCHAR(6) = CONCAT(@pYear, @pMonth);

    DECLARE @sUseArch VARCHAR(1);
    SELECT @sUseArch = dbo.fnGetUseArch(@sYearMth + '01');


    -- End ---------------------------------------
    CREATE TABLE #RtnList
    (
        RowID           BIGINT,
        wCompNo         INT,
        wCageCodeIn     VARCHAR(14),
        wLocation       VARCHAR(50),
        wCurrCode       VARCHAR(3),
        wCurrCName      NVARCHAR(20),
        wAgentCodeIn    VARCHAR(14),
        wIOUPenalty     NUMERIC(18, 4) DEFAULT 0,
        wBAmount        NUMERIC(18, 4) DEFAULT 0,
        wCapitalAmt     NUMERIC(18, 4) DEFAULT 0,
        wMthInterestAmt NUMERIC(18, 4) DEFAULT 0,
        wHoldChipAmt    NUMERIC(18, 4) DEFAULT 0,
        wCreditAmt      NUMERIC(18, 4) DEFAULT 0,
        wFreezeAmt      NUMERIC(18, 4) DEFAULT 0
    );


    --SELECT * FROM @sRtnLst
    -- SHR_MODE ----------------------------------------------------------------	
    CREATE TABLE #sTmpLevelList
    (
        wAgentCodeIn VARCHAR(14)
    );

    DECLARE @sSHRInterfaceOn VARCHAR(1) = 'N',
            @sIntroducer NVARCHAR(100) = '',
            @sHoldChipAmt NUMERIC(18, 4) = 0,
            @sBonusPoints NUMERIC(18, 4) = 0;

    CREATE TABLE #sCurrRate
    (
        wCurrCode      VARCHAR(3),
        wFxRate        NUMERIC(12, 6),
        wFxRateMonth   NUMERIC(12, 6),
        wFxRateDefault NUMERIC(12, 6)
    );

    INSERT INTO #sTmpLevelList
    SELECT wAgentCodeIn
    FROM dbo.fnGetLevelListWithFilter(NULL, @sYearMth, 'N', 'N', '', @pAgentCodeIn, 0, 'Y');


    --Get Agent 
    CREATE TABLE #tmpAgentLvl
    (
        wAgentCodeIn      VARCHAR(14),
        wAgentLevel       INT,
        wUpLvlAgentCodeIn VARCHAR(14)
    );
    CREATE INDEX tmpAgentLvl_idx
    ON #tmpAgentLvl (
                        wAgentCodeIn ASC,
                        wAgentLevel ASC
                    );

    INSERT INTO #tmpAgentLvl
    SELECT lv.wAgentCodeIn,
           ag.wAgentLevel,
           ag.wUpLvlAgentCodeIn
    FROM dbo.mAgentLevel AS lv
    INNER JOIN dbo.mAgent AS ag
        ON lv.wAgentCodeIn = ag.wAgentCodeIn
    WHERE lv.wLvlAgentCodeIn = @pAgentCodeIn
          AND lv.wExpireYearMth = '';

    ----------------------------------------------------------------------------
    ----------wHoldChipAmt
    CREATE TABLE #tmpHoldChipAmt
    (
        wAgentCodeIn VARCHAR(14),
        wCurrCode    VARCHAR(3),
        wHoldChipAmt NUMERIC(18, 4) DEFAULT 0
    );

    INSERT INTO #tmpHoldChipAmt
    SELECT wAgentCodeIn,
           wCurrCode,
           SUM(wHoldChipAmt) AS wHoldChipAmt
    FROM dbo.mAgentBal
    WHERE wAgentCodeIn = @pAgentCodeIn
    GROUP BY wAgentCodeIn,
             wCurrCode;

    --SELECT * FROM #tmpHoldChipAmt thca
    ----------------------------------------------------------------------------

    DECLARE @sPrvYearMth VARCHAR(6),
            @sPrvMthEndExist VARCHAR(1),
            @sLineGrp NVARCHAR(10);
    DECLARE @sCutOffDate DATETIME;
    --

    --- In ('V','P','Q','F')		
    --Select @sLineGrp = (CASE WHEN wLineGrp In ('V','P','Q','F') THEN wLineGrp ELSE '' END)  
    --		From mAgent Where wAgentCodeIn = @pAgentCodeIn	
    SELECT @sLineGrp = g.wLineGrp
    FROM dbo.mAgent AS m
    INNER JOIN
    (
        SELECT wLineGrp
        FROM dbo.fnSettleExcludeLineGrp('', @sYearMth, '')
    ) AS g
        ON g.wLineGrp = m.wLineGrp
    WHERE m.wAgentCodeIn = @pAgentCodeIn;

    IF (@sLineGrp IS NULL)
    BEGIN
        SET @sLineGrp = N'';
    END;

    --- Check Month End Exist 
    -- (if Previous Month End haven't Run, don't show BF Drink of Next Month, Prevent confuse of using Remain BF Drink at Day 1-6)
    --SET @sPrvYearMth = Convert(VARCHAR(6), DATEADD(month, - 1, CONVERT(DATETIME, Left(@sYearMth, 4) + '/' + Right(@sYearMth, 2) + '/01')), 112)
    SET @sPrvYearMth = CONVERT(VARCHAR(6), DATEADD(MONTH, -1, CONVERT(DATETIME, @sYearMth + '01', 112)), 112);

    IF (@sYearMth <= '201206')
        SET @sPrvMthEndExist = 'Y';
    ELSE
    BEGIN
        SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@sPrvYearMth, '01'));
        WITH cteAllSettleTran AS
        (
            SELECT est.wYearMth,
                   est.wSettleLineGrp
            FROM dbo.eSettleTran AS est
            UNION ALL
            SELECT vst.wYearMth,
                   vst.wSettleLineGrp
            FROM arch.vwSettleTran AS vst
            WHERE @sUseArch = 'Y'
        )
        SELECT @sPrvMthEndExist = (CASE WHEN COUNT(*) > 0 THEN 'Y' ELSE 'N' END)
        FROM cteAllSettleTran
        WHERE cteAllSettleTran.wYearMth = @sPrvYearMth
              AND cteAllSettleTran.wSettleLineGrp = @sLineGrp;

        -- For V Line, because no settlement Tran until now
        IF @sLineGrp = 'V'
            SET @sPrvMthEndExist = 'Y';
    END;

    -- Get Current Date of Shift
    --Select top 1 @sCutOffDate=wDate from eCompShift Where wCompNo = 10 Order by wDate desc, wShift desc
    SET @sCutOffDate = CONVERT(DATE, GETDATE());

    INSERT INTO #sCurrRate
    SELECT mc.wCurrCode,
           (
               SELECT TOP 1
                      mcp.wFxRate
               FROM dbo.mCurrencyPeriod AS mcp
               WHERE mc.wCurrCode = mcp.wCurrCode
                     AND mcp.wDate <= @sCutOffDate
                     AND mcp.wToCurrCode = 'HKD'
                     AND mcp.wType = 'DATE'
               ORDER BY mcp.wDate DESC
           ),
           (
               SELECT TOP 1
                      mcp.wFxRate
               FROM dbo.mCurrencyPeriod AS mcp
               WHERE mc.wCurrCode = mcp.wCurrCode
                     AND mcp.wYearMth <= @sYearMth
                     AND mcp.wToCurrCode = 'HKD'
                     AND mcp.wType = 'MONTH'
               ORDER BY mcp.wYearMth DESC
           ),
           ISNULL(
           (
               SELECT TOP 1
                      mcp.wFxRate
               FROM dbo.mCurrencyPeriod AS mcp
               WHERE mc.wCurrCode = mcp.wCurrCode
                     AND mcp.wType = 'DEFAULT'
               ORDER BY mcp.wYearMth DESC
           ),
           1
                 )
    FROM dbo.mCurrency AS mc;

    CREATE TABLE #tmpCurrRate
    (
        wCurrCode          VARCHAR(3),
        wCName             NVARCHAR(30),
        wEName             VARCHAR(30),
        wFxRate            DECIMAL(18, 6),
        wFxRateDivide      DECIMAL(18, 6),
        wFxRate_Mth        DECIMAL(18, 6),
        wFxRateDivide_Mth  DECIMAL(18, 6),
        wToCurrCode        VARCHAR(3),
        wCurrCodeAvailable CHAR(1)
    );

    INSERT INTO #tmpCurrRate
    --exec [spq].[GetCurrList] '', 'HKD', '', ''
    SELECT *
    FROM dbo.fnGetCurrList_All('', '', '', '');

	DECLARE @sFixCurrCode VARCHAR(100) = 'HKD,CNY,USD,VND,TWD,KRW,PHP,AUD'

    --------------------------------------------------------------------------------------------------------------------------------

    ;WITH comp (wCompNo, wCageCodeIn, wLocation, wCName, wCageCName, wStatus, wSortSeq, wCurrCode, wCurrCodeAvailable) AS
    (
        SELECT mc.wCompNo,
               cg.wCageCodeIn,
               mc.wLocation,
               mc.wCName,
               cg.wCName,
               cg.wStatus,
               mc.wSortSeq,
               --CAST(LEFT(mc.wCurrCodeAvailable, CHARINDEX(',', mc.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX)),
               --STUFF(mc.wCurrCodeAvailable, 1, CHARINDEX(',', mc.wCurrCodeAvailable + ','), '')
			   CAST(LEFT(@sFixCurrCode, CHARINDEX(',', @sFixCurrCode + ',') - 1) AS NVARCHAR(MAX)),
			   STUFF(@sFixCurrCode, 1, CHARINDEX(',', @sFixCurrCode + ','), '') AS wCurrCodeAvailable
        FROM dbo.mCompany AS mc
        INNER JOIN dbo.mCage AS cg
            ON cg.wCompNo = mc.wCompNo
        UNION ALL
        SELECT comp.wCompNo,
               comp.wCageCodeIn,
               comp.wLocation,
               comp.wCName,
               comp.wCageCName,
               comp.wStatus,
               comp.wSortSeq,
               CAST(LEFT(comp.wCurrCodeAvailable, CHARINDEX(',', comp.wCurrCodeAvailable + ',') - 1) AS NVARCHAR(MAX)),
               STUFF(comp.wCurrCodeAvailable, 1, CHARINDEX(',', comp.wCurrCodeAvailable + ','), '')
			   --@sFixCurrCode
        FROM comp
        WHERE comp.wCurrCodeAvailable > ''
    )
    INSERT INTO #RtnList
    (
        RowID,
        wCompNo,
        wCageCodeIn,
        wLocation,
        wCurrCode,
        wCurrCName,
        wAgentCodeIn,
        wIOUPenalty,
        wBAmount,
        wCapitalAmt,
        wMthInterestAmt,
        wHoldChipAmt,
        wCreditAmt,
        wFreezeAmt
    )
    SELECT ROW_NUMBER() OVER (ORDER BY comp.wSortSeq) AS RowID,
           comp.wCompNo,
           comp.wCageCodeIn,
           comp.wLocation,
           comp.wCurrCode,
           mcc.wCName AS wCurrCName,
           @pAgentCodeIn AS wAgentCodeIn,
           0 AS wIOUPenalty,
           ISNULL(chipb.wBAmount, 0) AS wBAmount,
           ISNULL(chipb.wCapitalAmt, 0) AS wCapitalAmt,
           ISNULL(chipb.wMthInterestAmt, 0) AS wMthInterestAmt,
           0 AS wHoldChipAmt,
           0 AS wCreditAmt,
           0 AS wFreezeAmt
    FROM comp AS comp
    LEFT JOIN dbo.mCurrency AS mcc
        ON mcc.wCurrCode = comp.wCurrCode
    LEFT JOIN
    -- Get Deposit (B)
    (
        SELECT mab.wCompNo,
               mab.wCageCodeIn,
               mab.wCurrCode AS wCurrCode,
               SUM(mab.wStoreCashChip) AS wBAmount,
               SUM(mab.wCapitalAmt) AS wCapitalAmt,
               SUM(mab.wMthInterestAmt) AS wMthInterestAmt
        FROM dbo.mAgentBal AS mab
        WHERE mab.wAgentCodeIn = @pAgentCodeIn
        GROUP BY mab.wCompNo,
                 mab.wCageCodeIn,
                 mab.wCurrCode
    ) AS chipb
        ON chipb.wCurrCode = comp.wCurrCode
           AND chipb.wCompNo = comp.wCompNo
           AND chipb.wCageCodeIn = comp.wCageCodeIn
    LEFT JOIN dbo.mLookUp AS ml
        ON comp.wLocation = ml.wCode
           AND ml.wType = 'COUNTRY'
    WHERE comp.wStatus <> 'T';

    --------------------------------------------------------------------------------------------------------------
    --BEGIN
    CREATE TABLE #tmpIOUPenalty
    (
        wLocation      VARCHAR(50),
        wCurrCode      VARCHAR(3),
        wIOUPenalty    NUMERIC(18, 4) DEFAULT 0,
        wIOUPenaltyHKD NUMERIC(18, 4) DEFAULT 0,
        wCompNo        INT,
        wCageCodeIn    VARCHAR(14)
    );

    IF @sSHRInterfaceOn = 'Y'
    BEGIN;
        WITH cteAllIOUPenalty AS
        (
            SELECT eip.RowID,
                   eip.wCurrCode,
                   eip.wCurPenalty,
                   eip.wTotSettleAmt,
                   eip.wCurPenaltyHKD,
                   eip.wTotSettleAmtHKD,
                   eip.wCompNo,
                   eip.wAgentCodeIn,
                   eip.wActionType,
                   eip.wDisable_Current,
                   eip.wDisable_Permanent,
                   eip.wStatus
            FROM dbo.eIOUPenalty AS eip
        )
        INSERT INTO #tmpIOUPenalty
        SELECT mc.wLocation AS wLocation,
               ip.wCurrCode,
               SUM(ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)) AS wIOUPenalty,
               SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) AS wIOUPenaltyHKD,
               ip.wCompNo,
               cg.wCageCodeIn
        FROM cteAllIOUPenalty AS ip
        INNER JOIN #sTmpLevelList AS v
            ON v.wAgentCodeIn = ip.wAgentCodeIn
        INNER JOIN dbo.mCompany AS mc
            ON ip.wCompNo = mc.wCompNo
        INNER JOIN dbo.mCage AS cg
            ON mc.wCompNo = cg.wCompNo
               AND cg.wCageCode = '001'
        WHERE ip.wActionType = ''
              AND ip.wDisable_Current != 1
              AND ip.wDisable_Permanent != 1
              AND ip.wStatus = 'O'
        GROUP BY mc.wLocation,
                 ip.wCurrCode,
                 ip.wCompNo,
                 cg.wCageCodeIn;
    END;
    ELSE
    BEGIN;
        WITH cteAllIOUPenalty AS
        (
            SELECT eip.RowID,
                   eip.wCurrCode,
                   eip.wCurPenalty,
                   eip.wTotSettleAmt,
                   eip.wCurPenaltyHKD,
                   eip.wTotSettleAmtHKD,
                   eip.wCompNo,
                   eip.wAgentCodeIn,
                   eip.wActionType,
                   eip.wDisable_Current,
                   eip.wDisable_Permanent,
                   eip.wStatus
            FROM dbo.eIOUPenalty AS eip
        )
        INSERT INTO #tmpIOUPenalty
        SELECT mc.wLocation AS wLocation,
               ip.wCurrCode,
               SUM(ISNULL(ip.wCurPenalty, 0) - ISNULL(ip.wTotSettleAmt, 0)) AS wIOUPenalty,
               SUM(ISNULL(ip.wCurPenaltyHKD, 0) - ISNULL(ip.wTotSettleAmtHKD, 0)) AS wIOUPenaltyHKD,
               ip.wCompNo,
               cg.wCageCodeIn
        FROM cteAllIOUPenalty AS ip
        INNER JOIN dbo.mCompany AS mc
            ON ip.wCompNo = mc.wCompNo
        INNER JOIN dbo.mCage AS cg
            ON mc.wCompNo = cg.wCompNo
               AND cg.wCageCode = '001'
        WHERE ip.wActionType = ''
              AND ip.wDisable_Current != 1
              AND ip.wDisable_Permanent != 1
              AND ip.wStatus = 'O'
              AND ip.wAgentCodeIn = @pAgentCodeIn
        GROUP BY mc.wLocation,
                 ip.wCurrCode,
                 ip.wCompNo,
                 cg.wCageCodeIn;

    END;

    --SELECT * FROM #tmpIOUPenalty

    UPDATE rl
    SET rl.wIOUPenalty = ip.wIOUPenalty
    FROM #RtnList AS rl
    INNER JOIN #tmpIOUPenalty AS ip
        ON rl.wCurrCode = ip.wCurrCode
           AND rl.wCompNo = ip.wCompNo
           AND rl.wCageCodeIn = ip.wCageCodeIn;

    --SELECT * FROM #RtnList
    --RETURN
    -------------------------------------------------------------------------------------------------------------------------

    WITH cteAllCreditTran AS
    (
        SELECT ect.RowID,
               ect.wCompNo,
               ect.wCageCodeIn,
               ect.wCreateDate,
               ect.wCurrCode,
               ect.wCurDateTime,
               ect.wCreditAmt,
               ect.wCapitalAmt,
               ect.wMthInterestAmt,
               ect.wCreditCapitalAmt,
               ect.wMasterCasinoCreditAmt,
			   ect.wCreditPresetAmt
        FROM dbo.eCreditTran AS ect
        INNER JOIN dbo.mSettlePeriod AS msp
            ON ect.wCreateDate < msp.wEndDate
        WHERE msp.wYear = @pYear
              AND msp.wMonth = @pMonth
              AND ect.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vct.RowID,
               vct.wCompNo,
               vct.wCageCodeIn,
               vct.wCreateDate,
               vct.wCurrCode,
               vct.wCurDateTime,
               vct.wCreditAmt,
               vct.wCapitalAmt,
               vct.wMthInterestAmt,
               vct.wCreditCapitalAmt,
               vct.wMasterCasinoCreditAmt,
			   vct.wCreditPresetAmt
        FROM arch.vwCreditTran AS vct
        INNER JOIN dbo.mSettlePeriod AS msp
            ON vct.wCreateDate < msp.wEndDate
        WHERE msp.wYear = @pYear
              AND msp.wMonth = @pMonth
              AND vct.wAgentCodeIn = @pAgentCodeIn
              AND @sUseArch = 'Y'
    ),
         cteAllCreditTranPreset AS
    (
        SELECT ectp.wCreditTranRefRID,
               ectp.wCreditCapitalAmt
        FROM dbo.eCreditTranPreset AS ectp
        WHERE ectp.wAgentCodeIn = @pAgentCodeIn
        UNION ALL
        SELECT vctp.wCreditTranRefRID,
               vctp.wCreditCapitalAmt
        FROM arch.vwCreditTranPreset AS vctp
        WHERE vctp.wAgentCodeIn = @pAgentCodeIn
              AND @sUseArch = 'Y'
    ),
         cteAllTranWithRank AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY act.wCurrCode
                                  ORDER BY act.wCreateDate DESC,
                                           act.wCurDateTime DESC
                                 ) AS RN,
               act.wCompNo,
               act.wCageCodeIn,
               act.wCurrCode,
               act.wCreditAmt + act.wCapitalAmt + act.wMthInterestAmt + act.wCreditCapitalAmt + act.wMasterCasinoCreditAmt - act.wCreditPresetAmt AS wTtlCreditAmt
        FROM cteAllCreditTran AS act
    )
    UPDATE rl
    SET rl.wCreditAmt = d.wTtlCreditAmt
    FROM #RtnList AS rl
    INNER JOIN cteAllTranWithRank AS d
        ON d.wCurrCode = rl.wCurrCode
           AND d.wCompNo = rl.wCompNo
           AND d.wCageCodeIn = rl.wCageCodeIn
    WHERE d.RN = 1;

    -------------------------------------------------------------------------------------------------------------------------
    SELECT @sHoldChipAmt = SUM(thca.wHoldChipAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault))
    FROM #tmpHoldChipAmt AS thca
    LEFT JOIN #sCurrRate AS mcp
        ON thca.wCurrCode = mcp.wCurrCode;


    INSERT INTO #RtnList
    (
        RowID,
        wCompNo,
        wCageCodeIn,
        wLocation,
        wCurrCode,
        wCurrCName,
        wAgentCodeIn,
        wIOUPenalty,
        wBAmount,
        wCapitalAmt,
        wMthInterestAmt,
        wHoldChipAmt,
        wCreditAmt
    )
    SELECT
        (
            SELECT COUNT(*) FROM #RtnList
        ),
        0 AS wCompNo,
        '' AS wCageCodeIn,
        NULL AS wLocation,
        '' AS wCurrCode,
        N'折算港幣總和' AS wCurrCName,
        @pAgentCodeIn AS wAgentCodeIn,
        ISNULL(
        (
            SELECT SUM(wIOUPenaltyHKD) FROM #tmpIOUPenalty
        ),
        0
              ) AS wIOUPenalty,
        SUM(rl.wBAmount * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wBAmount,
        SUM(rl.wCapitalAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wCapitalAmt,
        SUM(rl.wMthInterestAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wMthInterestAmt,
        @sHoldChipAmt AS wHoldChipAmt,
        SUM(rl.wCreditAmt * ISNULL(mcp.wFxRate, mcp.wFxRateDefault)) AS wCreditAmt
    FROM #RtnList AS rl
    LEFT JOIN #sCurrRate AS mcp
        ON rl.wCurrCode = mcp.wCurrCode;
    --------------------------------------------------------------------------------------

    WITH cteAllFreezeAmt AS
    (
        SELECT
            --ISNULL(SUM(mab.wFreezeAmt * (1 / curr.wFxRate)), 0) AS wFreezeAmt
            mab.wAgentCodeIn,
            mab.wCompNo,
            mab.wCageCodeIn,
            mab.wFreezeAmt,
            mab.wCurrCode
        FROM dbo.mAgentBal AS mab
        INNER JOIN #sTmpLevelList AS stll
            ON stll.wAgentCodeIn = mab.wAgentCodeIn
        WHERE (
                  stll.wAgentCodeIn = @pAgentCodeIn
                  AND @pShowSubLevel = 'N'
              )
              OR @pShowSubLevel = 'Y'
    ),
         cteTmpResult AS
    (
        SELECT SUM(cfa.wFreezeAmt) AS wFreezeAmt,
               cfa.wCurrCode,
               cfa.wCompNo,
               cfa.wCageCodeIn
        FROM cteAllFreezeAmt AS cfa
        GROUP BY cfa.wCurrCode,
                 cfa.wCompNo,
                 cfa.wCageCodeIn
        UNION ALL
        SELECT ISNULL(SUM(cfa.wFreezeAmt * (1 / curr.wFxRate)), 0) AS wFreezeAmt,
               '' AS wCurrCode,
               0 AS wCompNo,
               '' AS wCageCodeIn
        FROM cteAllFreezeAmt AS cfa
        LEFT JOIN #tmpCurrRate AS curr
            ON curr.wCurrCode = 'HKD'
               AND curr.wToCurrCode = cfa.wCurrCode
    )
    UPDATE rl
    SET rl.wFreezeAmt = ISNULL(tr.wFreezeAmt, 0)
    FROM #RtnList AS rl
    LEFT JOIN cteTmpResult AS tr
        ON tr.wCurrCode = rl.wCurrCode
           AND tr.wCompNo = rl.wCompNo
           AND tr.wCageCodeIn = rl.wCageCodeIn;

    --------------------------------------------------------------------------------------

    -- Return
    WITH cteTran AS
    (
        SELECT ROW_NUMBER() OVER (ORDER BY rt.wCurrCode) AS RowID,
               rt.wCurrCode,
               rt.wCurrCName AS wCurrCName,
               @pAgentCodeIn AS wAgentCodeIn,
               SUM(rt.wIOUPenalty) AS wIOUPenalty,
               SUM(rt.wBAmount) AS wBAmount,
               SUM(rt.wCapitalAmt) AS wCapitalAmt,
               SUM(rt.wMthInterestAmt) AS wMthInterestAmt,
               SUM(rt.wHoldChipAmt) AS wHoldChipAmt,
               SUM(rt.wCreditAmt) AS wCreditAmt,
               SUM(rt.wFreezeAmt) AS wFreezeAmt
        FROM #RtnList AS rt
        GROUP BY rt.wCurrCode,
                 wCurrCName
    )
    SELECT e.RowID,
           e.wCurrCode,
           e.wCurrCName,
           e.wAgentCodeIn,
           e.wIOUPenalty,
           e.wBAmount,
           e.wCapitalAmt,
           e.wMthInterestAmt,
           CASE WHEN e.wCurrCode = '' THEN ISNULL(e.wHoldChipAmt, 0) ELSE ISNULL(thca.wHoldChipAmt, 0) END AS wHoldChipAmt,
           e.wCreditAmt,
           e.wFreezeAmt
    FROM cteTran AS e
    LEFT JOIN #tmpHoldChipAmt AS thca
        ON e.wCurrCode = thca.wCurrCode;


    --END

    IF OBJECT_ID('tempdb..#tmpIOUPenalty') IS NOT NULL
        DROP TABLE #tmpIOUPenalty;

    IF OBJECT_ID('tempdb..#RtnList') IS NOT NULL
        DROP TABLE #RtnList;

    IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
        DROP TABLE #sCurrRate;

    IF OBJECT_ID('tempdb..#sTmpLevelList') IS NOT NULL
        DROP TABLE #sTmpLevelList;

    IF OBJECT_ID('tempdb..#tmpHoldChipAmt') IS NOT NULL
        DROP TABLE #tmpHoldChipAmt;

    IF OBJECT_ID('tempdb..#tmpAgentLvl') IS NOT NULL
        DROP TABLE #tmpAgentLvl;

    IF OBJECT_ID('tempdb..#tmpCurrRate') IS NOT NULL
        DROP TABLE #tmpCurrRate;

END;

SET ANSI_NULLS ON;













GO
