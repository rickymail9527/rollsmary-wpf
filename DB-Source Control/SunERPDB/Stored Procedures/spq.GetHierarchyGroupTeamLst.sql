SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetHierarchyGroupTeamLst]
    @pGroupRID  BIGINT,
    @pLangCd    VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------------------
        --DECLARE @vResult TABLE ( [Value] XML);

        --SELECT * FROM @vResult;
        -------------------------------------------------

        DECLARE @vXMLResult XML;

        SELECT  wCompNo,
                wCName,
                wEName
        INTO #vCompany
        FROM RollsMary.dbo.mCompany WITH(NOLOCK);

        SELECT  gt.RowID,
                gt.[GUID],
                gt.CName,
                gt.EName,
                gt.[Type],
                gt.UpLvlTeamRID, 
                gtl.[Level],
                UpLvlTeamCName = ISNULL(gt_lvl.CName, ''),
                UpLvlTeamEName = ISNULL(gt_lvl.EName, ''),
                gt.GroupRID
        INTO #vResult
        FROM dbo.HierarchyGroupTeamLevel gtl WITH(NOLOCK)
        INNER JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.RowID = gtl.TeamRID -- 組
        LEFT JOIN dbo.HierarchyGroupTeam gt_lvl WITH(NOLOCK) ON gt_lvl.RowID = gt.UpLvlTeamRID -- 上層
        WHERE gtl.RecStatus = 'A'
            AND gt.RecStatus = 'A'
            AND gtl.TeamRID = gtl.UpLvlTeamRID -- Team每一層都會Mapping所有的上層，所以只需要Get自己那一層出來
            AND @pGroupRID = gtl.GroupRID;

        SET @vXMLResult = (
            SELECT  RowID,
                    [GUID],
                    CName,
                    EName,
                    [Type],
                    UpLvlTeamRID,
                    UpLvlTeamCName,
                    UpLvlTeamEName,
                    GroupRID,
                    CompNo = STUFF((SELECT CONCAT(',', gtc.CompNo) FROM dbo.HierarchyGroupTeamCompany gtc WITH(NOLOCK) WHERE gtc.TeamRID = r.RowID AND gtc.RecStatus = 'A' FOR XML PATH('')), 1, 1, N''),
                    CompName = STUFF((SELECT CONCAT(',', c.wCName) FROM dbo.HierarchyGroupTeamCompany gtc WITH(NOLOCK) INNER JOIN #vCompany c ON c.wCompNo = gtc.CompNo WHERE gtc.TeamRID = r.RowID AND gtc.RecStatus = 'A' FOR XML PATH('')), 1, 1, N''),
                    (SELECT gtm.RowID,
                            gtm.UserRID,
                            gtm.TeamRID,
                            UserName = CONCAT(mu.wUsrId, ' - ', ISNULL(mu.wCName, ''), IIF(ISNULL(mu.wName, '') = '', '', CONCAT('(', mu.wName, ')')))
                    FROM dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) 
                    INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = gtm.UserRID
                    WHERE gtm.TeamRID = r.RowID 
                        AND gtm.RecStatus = 'A'
                    FOR XML RAW('Member'), ROOT('MemberLst'), TYPE)
            FROM #vResult r
            ORDER BY r.[Level], r.[UpLvlTeamCName], r.[CName]
            FOR XML RAW('Team'), ROOT('TeamLst')
        );

        SELECT [Value] = @vXMLResult;

        IF OBJECT_ID('tempdb..#vCompany') IS NOT NULL
            DROP TABLE #vCompany;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
