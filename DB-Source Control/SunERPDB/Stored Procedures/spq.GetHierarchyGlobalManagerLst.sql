SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetHierarchyGlobalManagerLst]
    @pXML           XML,
    @pSort          VARCHAR(100),
    @pLangCd        VARCHAR(10) = 'zh-TW',
    @pPageSize      INT = 20,
    @pPageNum       INT = 1
AS
    BEGIN
        SET NOCOUNT ON;

        WITH tResult AS (
            SELECT  gm.RowID,
                    gm.UserRID,
                    UserName = CONCAT(mu.wUsrId, ' - ', ISNULL(mu.wCName, ''), IIF(ISNULL(mu.wName, '') = '', '', CONCAT('(', mu.wName, ')'))),
                    gm.CrtDT
            FROM dbo.HierarchyGlobalManager gm WITH(NOLOCK) 
            INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = gm.UserRID
            WHERE gm.RecStatus = 'A'
        ),
        tCount AS (
            SELECT RecordCount = COUNT(1) FROM tResult
        )

        SELECT  RowID,
                UserRID,
                UserName,
                RecordCount
        FROM tResult, tCount
        ORDER BY CrtDT DESC
        OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
        FETCH NEXT @pPageSize ROWS ONLY
        OPTION (RECOMPILE );
    END
GO
