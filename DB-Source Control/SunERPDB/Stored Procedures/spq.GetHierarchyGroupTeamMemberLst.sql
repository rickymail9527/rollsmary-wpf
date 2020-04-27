SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetHierarchyGroupTeamMemberLst]
    @pTeamRID   BIGINT,
    @pLangCd    VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pTeamRID = ISNULL(IIF(@pTeamRID <= 0, NULL, @pTeamRID), 0);
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  gtm.RowID,
                gtm.UserRID,
                gtm.TeamRID,
                UserName = CONCAT(mu.wUsrId, ' - ', ISNULL(mu.wCName, ''), IIF(ISNULL(mu.wName, '') = '', '', CONCAT('(', mu.wName, ')')))
        FROM dbo.HierarchyGroupTeamMember gtm WITH(NOLOCK) 
        INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = gtm.UserRID
        WHERE gtm.RecStatus = 'A'
            AND gtm.TeamRID = @pTeamRID;
    END
GO
