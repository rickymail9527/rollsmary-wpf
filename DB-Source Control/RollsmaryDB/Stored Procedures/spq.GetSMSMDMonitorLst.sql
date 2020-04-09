SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSMDMonitorLst]
(@pCurDateTime AS DATETIME2)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sRtn TABLE
    (
        wGroupID    NVARCHAR(50),
        wType       VARCHAR(50),
        wTtlCnt     DECIMAL(18, 4),
        wContactCnt DECIMAL(18, 4),
        wRatio      DECIMAL(18, 4),
        wYearMth    VARCHAR(6)
    );

    DECLARE @sYearMth VARCHAR(6);

    CREATE TABLE #sTypeLst
    (
        wGroupID NVARCHAR(50),
        wType    VARCHAR(50)
    );

    INSERT INTO #sTypeLst
    (
        wGroupID,
        wType
    )
    VALUES
    (N'AGENT', 'NOTSTANDARDCONTACT'),
    (N'PLAYER', 'NOTSTANDARDCONTACT'),
    (N'AGENT', 'DINNER'),
    (N'PLAYER', 'DINNER'),
    (N'AGENT', 'MEETING'),
    (N'PLAYER', 'MEETING');

    --SELECT *
    --FROM @sRtn AS sr;
    --RETURN;

    CREATE TABLE #sManagementMonitorList
    (
        wAgentCodeIn           VARCHAR(14),
        wAgentCode_Display     NVARCHAR(30),
        wAgentCName            NVARCHAR(30),
        wNickName              NVARCHAR(40),
        wMDBossCName           NVARCHAR(30),
        wMDBossNickName        NVARCHAR(40),
        wCategory              VARCHAR(50),
        wCategoryName          NVARCHAR(200),
        wSubCategory           VARCHAR(50),
        wSubCategoryName       NVARCHAR(200),
        wHasContact            VARCHAR(50),
        wAgentType             VARCHAR(1),
        wReferRid              BIGINT,
        wType                  VARCHAR(50),
        wTypeName              NVARCHAR(200),
        wMDContactCategory     VARCHAR(50),
        wMDContactCategoryName NVARCHAR(200),
        wUpdDt                 DATETIME2(7),
        wUpdBy                 VARCHAR(50),
        wUpdByCName            NVARCHAR(30),
        wStatus                VARCHAR(50),
        wStatusName            NVARCHAR(200),
        wTheme                 NVARCHAR(MAX),
        wRemark                NVARCHAR(MAX),
        wSorting               INT,
        wTypePriority          INT,
        wDeptCode              VARCHAR(15),
        wGroupID               NVARCHAR(50),
        wTeamRid               BIGINT,
        wTeamName              NVARCHAR(40),
        wUsrRid                BIGINT,
        wUsrCName              NVARCHAR(30)
    );

    CREATE INDEX md_idx
    ON #sManagementMonitorList (
                                   wCategory ASC,
                                   wSubCategory ASC,
                                   wAgentCodeIn ASC
                               );

    CREATE TABLE #sRtn
    (
        wGroupID    NVARCHAR(50),
        wType       VARCHAR(50),
        wTtlCnt     DECIMAL(18, 4),
        wContactCnt DECIMAL(18, 4),
        wRatio      DECIMAL(18, 4),
        wYearMth    VARCHAR(6)
    );

    INSERT INTO #sManagementMonitorList
    EXEC spq.GetManagementMonitorListV4 @pCurDateTime, '';

    --SELECT COUNT(1)
    --FROM #sManagementMonitorList AS smml;

    -- 不達標
    INSERT INTO #sRtn
    (
        wGroupID,
        wType,
        wTtlCnt,
        wContactCnt,
        wRatio
    )
    SELECT smml.wGroupID,
           'NOTSTANDARDCONTACT',
           COUNT(1),
           COUNT(IIF(smml.wHasContact = 'Y', 1, NULL)),
           0
    FROM #sManagementMonitorList AS smml
    WHERE smml.wCategory = 4
          OR
          (
              smml.wCategory = 5
              AND smml.wSubCategory <> 1
          )
    GROUP BY smml.wGroupID;

    -- 飯局
    INSERT INTO #sRtn
    (
        wGroupID,
        wType,
        wTtlCnt,
        wContactCnt,
        wRatio
    )
    SELECT smml.wGroupID,
           'DINNER',
           COUNT(1),
           COUNT(IIF(smml.wHasContact = 'Y', 1, NULL)),
           0
    FROM #sManagementMonitorList AS smml
    WHERE smml.wCategory = 1
    GROUP BY smml.wGroupID;

    -- 約會
    WITH cteDinner AS
    (
        SELECT DISTINCT
               smml.wAgentCodeIn
        FROM #sManagementMonitorList AS smml
        WHERE smml.wCategory = 1
    )
    INSERT INTO #sRtn
    (
        wGroupID,
        wType,
        wTtlCnt,
        wContactCnt,
        wRatio
    )
    SELECT smml.wGroupID,
           'MEETING',
           COUNT(1),
           COUNT(IIF(smml.wHasContact = 'Y', 1, NULL)),
           0
    FROM #sManagementMonitorList AS smml
    LEFT JOIN cteDinner AS d
        ON d.wAgentCodeIn = smml.wAgentCodeIn
    WHERE smml.wCategory <> 1
          AND d.wAgentCodeIn IS NULL
    GROUP BY smml.wGroupID;

    UPDATE sr
    SET sr.wRatio = IIF(sr.wTtlCnt = 0, 0, sr.wContactCnt / sr.wTtlCnt)
    FROM #sRtn AS sr;

    SELECT @sYearMth = msp.wYear + msp.wMonth
    FROM dbo.mSettlePeriod AS msp
    WHERE @pCurDateTime
          BETWEEN msp.wStartDateTime AND msp.wEndDateTime
          AND msp.wCompNo = 95;

    SELECT stl.wGroupID,
           stl.wType,
           ISNULL(sr.wTtlCnt, 0) AS wTtlCnt,
           ISNULL(sr.wContactCnt, 0) AS wContactCnt,
           ISNULL(sr.wRatio, 0) AS wRatio,
           @sYearMth AS wYearMth
    FROM #sTypeLst AS stl
    LEFT JOIN #sRtn AS sr
        ON sr.wGroupID = stl.wGroupID
           AND sr.wType = stl.wType;

    IF OBJECT_ID('tempdb..#sManagementMonitorList') IS NOT NULL
        DROP TABLE #sManagementMonitorList;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;
END;



GO
