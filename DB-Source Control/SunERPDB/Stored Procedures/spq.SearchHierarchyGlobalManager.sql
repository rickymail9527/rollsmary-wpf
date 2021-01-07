SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[SearchHierarchyGlobalManager]
    @pUserName  NVARCHAR(100),
    @pLangCd    VARCHAR(10) = 'zh-TW'
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pUserName = IIF(NULLIF(@pUserName, '') IS NULL, NULL, CONCAT('%', @pUserName, '%'));
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SELECT  RowID,
                CName    = CONCAT(wUsrId, ' - ', ISNULL(wCName, ''), IIF(ISNULL(wName, '') = '', '', CONCAT('(', wName, ')'))),
                EName    = ISNULL(wName, ''),
                NickName = ISNULL(wNickName, ''),
                UsrID    = ISNULL(wUsrId, '')
        FROM RollsMary.dbo.mUsr WITH (NOLOCK)
        WHERE wStatus = 'ACTIVE'
            AND (@pUserName IS NOT NULL)
            AND (wCName LIKE @pUserName OR wName LIKE @pUserName OR wNickName LIKE @pUserName OR wUsrId LIKE @pUserName);
    END
GO
