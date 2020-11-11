SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetHierarchyGroupLst]
    @pXML           XML,
    @pSort          VARCHAR(100),
    @pLangCd        VARCHAR(10) = 'zh-TW',
    @pPageSize      INT = 20,
    @pPageNum       INT = 1
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ------------------------------------------------
        --DECLARE @vResult TABLE (
        --    GroupRID        BIGINT, 
        --    GroupGUID       VARCHAR(36), 
        --    GroupCName      NVARCHAR(100), 
        --    GroupEName      NVARCHAR(100), 
        --    TeamRID         BIGINT, 
        --    TeamGUID        VARCHAR(36), 
        --    TeamCName       NVARCHAR(100), 
        --    TeamEName       NVARCHAR(100),
        --    DeptCd          VARCHAR(30),
        --    DeptName        NVARCHAR(100),
        --    Region          VARCHAR(30),
        --    RegionName      NVARCHAR(100),
        --    CrtDT           VARCHAR(20),
        --    UpdDT           VARCHAR(20),
        --    UpdByName       NVARCHAR(100),
        --    RecordCount     INT
        --);

        --SELECT * FROM @vResult;
        ------------------------------------------------

        DECLARE @pDeptCd    VARCHAR(50),
                @pGroupName NVARCHAR(100),
                @pRegion    VARCHAR(50);

        SELECT  @pDeptCd    = T.tmp.value('@DeptCd',        'VARCHAR(50)'),
                @pGroupName = T.tmp.value('@GroupName',     'NVARCHAR(100)'),
                @pRegion    = T.tmp.value('@Region',        'VARCHAR(50)')
        FROM @pXML.nodes('DataSet/Record') T(tmp);

        SET @pDeptCd    = NULLIF(@pDeptCd, '');
        SET @pGroupName = IIF(NULLIF(@pGroupName, '') IS NULL, NULL, '%' + @pGroupName + '%');
        SET @pRegion    = NULLIF(@pRegion, '');
        SET @pSort      = ISNULL(@pSort, '');
        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pPageSize  = ISNULL(IIF(@pPageSize <= 0, NULL, @pPageSize), 20);
        SET @pPageNum   = ISNULL(IIF(@pPageNum <= 0, NULL, @pPageNum), 1);

        -- 部門
        CREATE TABLE #vDepartment ( wCode VARCHAR(30), wName NVARCHAR(100), PRIMARY KEY (wCode, wName) );
        INSERT INTO #vDepartment ( wCode, wName )
        SELECT  wCode,
                wName = IIF(@pLangCd = 'en-GB', wEName, wCName)
        FROM RollsMary.dbo.mDepartment WITH(NOLOCK)
        WHERE wActive = 'A' AND wUserLineGrp = '';

        -- 地區
        CREATE TABLE #vRegion (wCode VARCHAR(30), wName NVARCHAR(100), PRIMARY KEY (wCode, wName) )
        INSERT INTO #vRegion  ( wCode, wName )
        SELECT wCode,
                wTitle
        FROM CRM.dbo.mLookUp WITH(NOLOCK)
        WHERE wStatus = 'A'
            AND wType = 'REGION'
            AND wLangCd = @pLangCd;

        WITH tResult AS (
            SELECT  GroupRID = g.RowID,
                    GroupGUID = CONVERT(VARCHAR(36), g.[GUID]),
                    GroupCName = g.CName,
                    GroupEName = g.EName,
                    TeamRID = ISNULL(gt.RowID, 0),
                    TeamGUID = ISNULL(CONVERT(VARCHAR(36), gt.[GUID]), ''),
                    TeamCName = ISNULL(gt.CName, ''),
                    TeamEName = ISNULL(gt.EName, ''),
                    TeamType = ISNULL(gt.[Type], ''),
                    g.DeptCd,
                    DeptName = ISNULL(d.wName, ''),
                    g.Region,
                    RegionName = ISNULL(reg.wName, ''),
                    wCrtDt = g.CrtDT, -- sorting
                    CrtDT = FORMAT(g.CrtDT, 'yyyy-MM-dd HH:mm'),
                    UpdDT = FORMAT(g.UpdDT, 'yyyy-MM-dd HH:mm'),
                    g.UpdBy, -- sorting
                    UpdByName = CONCAT(upd_u.wUsrId, ' - ', ISNULL(upd_u.wCName, ''), IIF(ISNULL(upd_u.wName, '') = '', '', CONCAT('(', upd_u.wName, ')')))
            FROM dbo.HierarchyGroup g WITH(NOLOCK)
            LEFT JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.GroupRID = g.RowID AND gt.RecStatus = 'A' AND gt.UpLvlTeamRID = 0 AND gt.[Level] = 1
            LEFT JOIN #vDepartment d ON d.wCode = g.DeptCd
            LEFT JOIN #vRegion reg ON reg.wCode = g.Region
            LEFT JOIN RollsMary.dbo.mUsr upd_u WITH(NOLOCK) ON upd_u.RowID = g.UpdBy
            WHERE g.RecStatus = 'A'
                AND (@pDeptCd IS NULL OR @pDeptCd = g.DeptCd)
                AND (@pGroupName IS NULL OR g.CName LIKE @pGroupName OR g.EName LIKE @pGroupName)
                AND (@pRegion IS NULL OR @pRegion = g.Region)
        ),
        tCount AS (
            SELECT RecordCount = COUNT(1) FROM tResult
        )

        SELECT  GroupRID, 
                GroupGUID, 
                GroupCName, 
                GroupEName, 
                TeamRID, 
                TeamGUID, 
                TeamCName, 
                TeamEName,
                TeamType,
                DeptCd,
                DeptName,
                Region,
                RegionName,
                CrtDT,
                UpdDT,
                UpdByName,
                RecordCount
        FROM tResult, tCount
        ORDER BY CASE @pSort WHEN 'DeptName ASC'        THEN DeptName END ASC,
                 CASE @pSort WHEN 'DeptName DESC'       THEN DeptName END DESC,
                 CASE @pSort WHEN 'GroupCName ASC'      THEN GroupCName END ASC,
                 CASE @pSort WHEN 'GroupCName DESC'     THEN GroupCName END DESC,
                 CASE @pSort WHEN 'RegionName ASC'      THEN RegionName END ASC,
                 CASE @pSort WHEN 'RegionName DESC'     THEN RegionName END DESC,
                 CASE @pSort WHEN 'CrtDT ASC'           THEN CrtDT END ASC,
                 CASE @pSort WHEN 'CrtDT DESC'          THEN CrtDT END DESC,
                 CASE @pSort WHEN 'UpdDT ASC'           THEN UpdDT END ASC,
                 CASE @pSort WHEN 'UpdDT DESC'          THEN UpdDT END DESC,
                 CASE @pSort WHEN 'UpdByName ASC'       THEN UpdBy END ASC,
                 CASE @pSort WHEN 'UpdByName DESC'      THEN UpdBy END DESC,
                 wCrtDt DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION (RECOMPILE );

        IF OBJECT_ID('tempdb..#vDepartment') IS NOT NULL
            DROP TABLE #vDepartment;

        IF OBJECT_ID('tempdb..#vRegion') IS NOT NULL
            DROP TABLE #vRegion;
    END
GO
