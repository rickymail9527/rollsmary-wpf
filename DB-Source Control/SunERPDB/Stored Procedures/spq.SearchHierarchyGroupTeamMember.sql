SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[SearchHierarchyGroupTeamMember]
    @pTeamRID  BIGINT,
    @pUserName  NVARCHAR(100),
    @pLangCd    VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @pDeptCd VARCHAR(30);

        SET @pTeamRID = ISNULL(IIF(@pTeamRID <= 0, NULL, @pTeamRID), 0);
        SET @pUserName = IIF(NULLIF(@pUserName, '') IS NULL, NULL, CONCAT('%', @pUserName, '%'));
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT @pDeptCd = DeptCd 
        FROM dbo.HierarchyGroup g WITH(NOLOCK) 
        INNER JOIN dbo.HierarchyGroupTeam gt WITH(NOLOCK) ON gt.GroupRID = g.RowID
        WHERE gt.RowID = @pTeamRID;

        SELECT  RowID,
                CName    = CONCAT(wUsrId, ' - ', ISNULL(wCName, ''), IIF(ISNULL(wName, '') = '', '', CONCAT('(', wName, ')'))),
                EName    = ISNULL(wName, ''),
                NickName = ISNULL(wNickName, ''),
                UsrID    = ISNULL(wUsrId, '')
        FROM RollsMary.dbo.mUsr WITH (NOLOCK)
        WHERE wStatus = 'ACTIVE'
            AND wDept = @pDeptCd
            AND (@pUserName IS NULL OR wCName LIKE @pUserName OR wName LIKE @pUserName OR wNickName LIKE @pUserName OR wUsrId LIKE @pUserName);
    END
GO
