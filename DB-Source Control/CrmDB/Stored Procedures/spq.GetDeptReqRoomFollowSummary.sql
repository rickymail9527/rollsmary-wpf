SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDeptReqRoomFollowSummary]
    @pUserRID   BIGINT,
    @pDeptCd    VARCHAR(30),
    @pLangCd    VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------
        --DECLARE @vResult TABLE (
        --    FollowStaff NVARCHAR(64),
        --    UnCompletedQty INT,
        --    CompletedQty INT
        --);
        --SELECT * FROM @vResult;
        -----------------------------------------

        DECLARE @pStartDt   DATETIME2(7),
                @pEndDt     DATETIME2(7),
                @sNow       DATETIME2(7) = dbo.fnUTC8Now();

        CREATE TABLE #vFollowStaff(
            RowID   BIGINT PRIMARY KEY, 
            wCName  NVARCHAR(64) NOT NULL,
            wEName  NVARCHAR(64) NOT NULL
        );

        SET @pDeptCd    = NULLIF(@pDeptCd, '');
        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pStartDt   = CONVERT(DATE, @sNow);
        SET @pEndDt     = CONVERT(DATE, DATEADD(DAY, 1, @sNow));

        -- User設置查看跟進員工
        --------------------------------------------------------
        IF EXISTS (SELECT 1 FROM dbo.eDeptRoomFollowQuery WITH(NOLOCK) WHERE wUserRID = @pUserRID)
        BEGIN
            INSERT INTO #vFollowStaff (RowID, wCName, wEName)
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

            INSERT INTO #vFollowStaff (RowID, wCName, wEName)
            SELECT  RowID   = T.tmp.value('@RowID',         'BIGINT'),
                    wCName  = ISNULL(T.tmp.value('@wCName', 'NVARCHAR(64)'), ''),
                    wEName  = ISNULL(T.tmp.value('@wEName', 'NVARCHAR(64)'), '')
            FROM @sResult.nodes('/OptionLst/StaffLst/Staff') T(tmp)
            WHERE T.tmp.value('@wDept', 'VARCHAR(32)') = 'ROOM';
        END
        --------------------------------------------------------
        
        ;WITH cteResult AS (
            SELECT  FollowStaff     = IIF(@pLangCd = 'en-GB', fs.wEName, fs.wCName),
                    UnCompletedQty  = SUM(IIF(req.wReqStatus = 'P', 1, 0)),
                    CompletedQty    = SUM(IIF(req.wReqStatus IN ('C','CL') AND req.wCrtDt BETWEEN @pStartDt AND @pEndDt, 1, 0))
            FROM dbo.eDeptReqRoom req WITH(NOLOCK)
            INNER JOIN #vFollowStaff fs WITH(NOLOCK) ON fs.RowID = req.wStaffFollowedRid
            WHERE req.wStatus = 'A'
                AND req.wReqStatus IN ('P', 'C','CL')
                AND (@pDeptCd IS NULL OR @pDeptCd = req.wRequestDepartment)
            GROUP BY fs.wCName, fs.wEName
        )

        SELECT * FROM cteResult WHERE UnCompletedQty > 0 OR CompletedQty > 0;
    END
GO
