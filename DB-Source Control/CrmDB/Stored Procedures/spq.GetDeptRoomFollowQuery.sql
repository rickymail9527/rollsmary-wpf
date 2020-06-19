SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetDeptRoomFollowQuery]
    @pUserRID BIGINT,
    @pLangCd CHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -------------------------------------
        --DECLARE @vResult TABLE(
        --    RowID   BIGINT PRIMARY KEY, 
        --    wCName  NVARCHAR(64) NOT NULL,
        --    wEName  NVARCHAR(64) NOT NULL
        --);
        --SELECT * FROM @vResult;
        -------------------------------------

        SET @pUserRID = ISNULL(@pUserRID, 0);
        SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        /*
        IF EXISTS (SELECT 1 FROM dbo.eDeptRoomFollowQuery WITH(NOLOCK) WHERE wUserRID = @pUserRID)
        BEGIN
            SELECT  mu.RowID,
                    wCName = ISNULL(mu.wCName, ''),
                    wEName = ISNULL(mu.wName, '')
            FROM dbo.eDeptRoomFollowQuery fq WITH(NOLOCK)
            INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = fq.wFollowUserRID
            WHERE fq.wStatus = 'A'
                AND mu.wStatus = 'ACTIVE'
                AND fq.wUserRID = @pUserRID;
        END
        ELSE IF @pUserRID > 0
        BEGIN
            -- 如果沒有設置查看哪些跟進人，返回所有跟進人
            DECLARE @sResult XML;

            EXEC spq.GetDeptRoomOptionLst @pLangCd, @sResult OUTPUT;

            SELECT  RowID   = T.tmp.value('@RowID',         'BIGINT'),
                    wCName  = ISNULL(T.tmp.value('@wCName', 'NVARCHAR(64)'), ''),
                    wEName  = ISNULL(T.tmp.value('@wEName', 'NVARCHAR(64)'), '')
            FROM @sResult.nodes('/OptionLst/StaffLst/Staff') T(tmp)
            WHERE T.tmp.value('@wDept', 'VARCHAR(32)') = 'ROOM';
        END
        */

        SELECT  mu.RowID,
                wCName = ISNULL(mu.wCName, ''),
                wEName = ISNULL(mu.wName, '')
        FROM dbo.eDeptRoomFollowQuery fq WITH(NOLOCK)
        INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = fq.wFollowUserRID
        WHERE fq.wStatus = 'A'
            AND mu.wStatus = 'ACTIVE'
            AND fq.wUserRID = @pUserRID;
    END
GO
