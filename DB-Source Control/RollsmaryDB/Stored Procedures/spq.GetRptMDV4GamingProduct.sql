SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4GamingProduct]
(
    /*
		客戶報表V4 - 博彩產品 (燈箱)
	*/

    @pAgentCodeIn AS  VARCHAR(14),
    @pShowSubLevel AS VARCHAR(1)
)
AS
BEGIN
    SET NOCOUNT ON;

	/*
    DECLARE @sRtn TABLE
    (
        wLocation VARCHAR(50),
        wType     VARCHAR(1),
        wHasValue VARCHAR(1),
        wHasCNY   VARCHAR(1)
    );
	SELECT * FROM @sRtn AS sr;
	RETURN;
	--*/

    DECLARE @sCurYearMth VARCHAR(6),
            @sCount INT = 0,
            @sAgentLvl INT,
            @sGrpAgentLvl INT,
            @sNow DATETIME2 = dbo.fnUTC8Now();

    DECLARE @LastDate DATE = DATEADD(yy, DATEDIFF(yy, 0, GETDATE()) + 1, -1);
    DECLARE @StartDate DATE;

    SELECT @StartDate = wCreateDate
    FROM dbo.mAgent
    WHERE wAgentCodeIn = @pAgentCodeIn;

    CREATE TABLE #tmpShowYear
    (
        wRowID   INT,
        wYearMth VARCHAR(6)
    );

    WITH cteDateRange AS
    (
        SELECT 0 AS RowID,
               @StartDate AS dt
        UNION ALL
        SELECT s.RowID + 1,
               DATEADD(MM, 1, s.dt)
        FROM cteDateRange AS s
        WHERE DATEADD(MM, 1, s.dt) <= @LastDate
    )
    INSERT INTO #tmpShowYear
    (
        wRowID,
        wYearMth
    )
    SELECT cteDateRange.RowID,
           CAST(cteDateRange.dt AS VARCHAR(4)) + RIGHT('00' + CONVERT(VARCHAR(2), MONTH(cteDateRange.dt)), 2) AS wYearMTH
    FROM cteDateRange
    OPTION (MAXRECURSION 0);

    CREATE TABLE #sTmpGrpLevelList
    (
        wAgentCodeIn    VARCHAR(14),
        wLvlAgentCodeIn VARCHAR(14),
        wYearMth        VARCHAR(6),
        PRIMARY KEY (
                        wAgentCodeIn,
                        wLvlAgentCodeIn,
                        wYearMth
                    )
    );

    DECLARE @CountMth INT;
    SELECT @CountMth = COUNT(*)
    FROM #tmpShowYear;

    WHILE (@sCount <= @CountMth - 1)
    BEGIN
        SELECT @sCurYearMth = wYearMth
        FROM #tmpShowYear
        WHERE wRowID = @sCount;

        IF @pShowSubLevel = 'N'
        BEGIN
            INSERT #sTmpGrpLevelList
            (
                wAgentCodeIn,
                wLvlAgentCodeIn,
                wYearMth
            )
            VALUES
            (@pAgentCodeIn, @pAgentCodeIn, @sCurYearMth);
        END;
        ELSE
        BEGIN
            ---------------------------------------------------
            --get 本戶連下線		
            INSERT #sTmpGrpLevelList
            (
                wAgentCodeIn,
                wLvlAgentCodeIn,
                wYearMth
            )
            SELECT mal.wAgentCodeIn,
                   mal.wLvlAgentCodeIn,
                   @sCurYearMth
            FROM dbo.mAgentLevel AS mal
            WHERE mal.wEffectYearMth <= @sCurYearMth
                  AND
                  (
                      mal.wExpireYearMth = ''
                      OR mal.wExpireYearMth >= @sCurYearMth
                  )
                  AND mal.wLvlAgentCodeIn = @pAgentCodeIn
                  AND
                  (
                      @pShowSubLevel = 'Y'
                      OR mal.wAgentCodeIn = mal.wLvlAgentCodeIn
                  )
            GROUP BY mal.wAgentCodeIn,
                     mal.wLvlAgentCodeIn;
        END;
        SET @sCount += 1;
    END;

    CREATE TABLE #sRollType
    (
        wType VARCHAR(1)
    );

    INSERT INTO #sRollType
    (
        wType
    )
    VALUES
    ('A'),
    ('B'),
    ('T'),
    ('Y'),
    ('E');

    CREATE TABLE #sLocation
    (
        wLocation VARCHAR(50)
    );
    INSERT INTO #sLocation
    VALUES
    ('australia'),
    ('cambodia'),
    ('korea'),
    ('macau'),
    ('philippines'),
    ('vietnam'),
    ('foreign');

    WITH cteData AS
    (
        SELECT mc.wLocation,
               'A' AS wType,
               IIF(SUM(mabrm.wRollingAPlay_WithoutInstant) <> 0, 'Y', 'N') AS wHasValue,
               IIF(SUM(IIF(mabrm.wCurrCode = 'CNY', mabrm.wRollingAPlay_WithoutInstant, 0)) <> 0, 'Y', 'N') AS wHasCNY
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS stgll
            ON stgll.wAgentCodeIn = mabrm.wAgentCodeIn
               AND stgll.wYearMth = mabrm.wYearMth
        INNER JOIN dbo.mCompany AS mc
            ON mc.wCompNo = mabrm.wCompNo
        GROUP BY mc.wLocation
        UNION ALL
        SELECT mc.wLocation,
               'B' AS wType,
               IIF(SUM(mabrm.wRollingBPlay_WithoutInstant) <> 0, 'Y', 'N') AS wHasValue,
               IIF(SUM(IIF(mabrm.wCurrCode = 'CNY', mabrm.wRollingBPlay_WithoutInstant, 0)) <> 0, 'Y', 'N') AS wHasCNY
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS stgll
            ON stgll.wAgentCodeIn = mabrm.wAgentCodeIn
               AND stgll.wYearMth = mabrm.wYearMth
        INNER JOIN dbo.mCompany AS mc
            ON mc.wCompNo = mabrm.wCompNo
        GROUP BY mc.wLocation
        UNION ALL
        SELECT mc.wLocation,
               'T' AS wType,
               IIF(SUM(mabrm.wTelAPlay + mabrm.wTelBPlay) <> 0, 'Y', 'N') AS wHasValue,
               IIF(SUM(IIF(mabrm.wCurrCode = 'CNY', mabrm.wTelAPlay + mabrm.wTelBPlay, 0)) <> 0, 'Y', 'N') AS wHasCNY
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS stgll
            ON stgll.wAgentCodeIn = mabrm.wAgentCodeIn
               AND stgll.wYearMth = mabrm.wYearMth
        INNER JOIN dbo.mCompany AS mc
            ON mc.wCompNo = mabrm.wCompNo
        GROUP BY mc.wLocation
        UNION ALL
        SELECT mc.wLocation,
               'Y' AS wType,
               IIF(SUM(mabrm.wRolling) <> 0, 'Y', 'N') AS wHasValue,
               IIF(SUM(IIF(mabrm.wCustCurrCode = 'CNY', mabrm.wRolling, 0)) <> 0, 'Y', 'N') AS wHasCNY
        FROM opt.eOPTranDtlSection AS mabrm WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS stgll
            ON stgll.wAgentCodeIn = mabrm.wAgentCodeIn
               AND mabrm.wPeriodCodeIn LIKE '%' + stgll.wYearMth + '%'
        INNER JOIN dbo.mCompany AS mc
            ON mc.wCompNo = mabrm.wCompNo
        WHERE mabrm.wStatusOperate NOT IN ( '4', '9' )
        GROUP BY mc.wLocation
        UNION ALL
        SELECT mc.wLocation,
               'E' AS wType,
               IIF(SUM(mabrm.wEasyBetAPlay + mabrm.wEasyBetBPlay) <> 0, 'Y', 'N') AS wHasValue,
               IIF(SUM(IIF(mabrm.wCurrCode = 'CNY', mabrm.wEasyBetAPlay + mabrm.wEasyBetBPlay, 0)) <> 0, 'Y', 'N') AS wHasCNY
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS stgll
            ON stgll.wAgentCodeIn = mabrm.wAgentCodeIn
               AND stgll.wYearMth = mabrm.wYearMth
        INNER JOIN dbo.mCompany AS mc
            ON mc.wCompNo = mabrm.wCompNo
        GROUP BY mc.wLocation
        UNION ALL
        SELECT 'foreign' AS wLocation,
               'A' AS wType,
               IIF(SUM(mabrm.wForeignTran) <> 0, 'Y', 'N') AS wHasValue,
               IIF(SUM(IIF(mabrm.wCurrCode = 'CNY', mabrm.wForeignTran, 0)) <> 0, 'Y', 'N') AS wHasCNY
        FROM dbo.mAgentBalRollingMonth AS mabrm WITH (NOLOCK)
        INNER JOIN #sTmpGrpLevelList AS stgll
            ON stgll.wAgentCodeIn = mabrm.wAgentCodeIn
               AND stgll.wYearMth = mabrm.wYearMth
    )
    SELECT sl.wLocation,
           srt.wType,
           ISNULL(d.wHasValue, 'N') AS wHasValue,
           ISNULL(d.wHasCNY, 'N') AS wHasCNY
    FROM #sLocation AS sl
    INNER JOIN #sRollType AS srt
        ON 1 = 1
    LEFT JOIN cteData AS d
        ON d.wLocation = sl.wLocation
           AND d.wType = srt.wType
    ORDER BY sl.wLocation,
             srt.wType;

    IF OBJECT_ID('tempdb..#sTmpGrpLevelList') IS NOT NULL
        DROP TABLE #sTmpGrpLevelList;
    IF OBJECT_ID('tempdb..#tmpShowYear') IS NOT NULL
        DROP TABLE #tmpShowYear;
    IF OBJECT_ID('tempdb..#sLocation') IS NOT NULL
        DROP TABLE #sLocation;
    IF OBJECT_ID('tempdb..#sRollType') IS NOT NULL
        DROP TABLE #sRollType;
END;

GO
