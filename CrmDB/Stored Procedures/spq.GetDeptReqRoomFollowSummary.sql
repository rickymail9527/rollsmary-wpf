SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetDeptReqRoomFollowSummary]
    @pDeptCd  VARCHAR(30),
    @pLangCd VARCHAR(10)
AS
    BEGIN
        SET NOCOUNT ON;

        DECLARE @pStartDt   DATETIME2(7),
                @pEndDt     DATETIME2(7),
                @sNow       DATETIME2(7) = dbo.fnUTC8Now();

        SET @pDeptCd    = NULLIF(@pDeptCd, '');
        SET @pLangCd    = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');
        SET @pStartDt   = CONVERT(DATE, @sNow);
        SET @pEndDt     = CONVERT(DATE, DATEADD(DAY, 1, @sNow));

        SELECT  FollowStaff     = IIF(@pLangCd = 'en-GB', mu.wName, mu.wCName),
                UnCompletedQty  = SUM(IIF(req.wReqStatus = 'P', 1, 0)),
                CompletedQty    = SUM(IIF(req.wReqStatus = 'C', 1, 0))
        FROM dbo.eDeptReqRoom req WITH(NOLOCK)
        INNER JOIN RollsMary.dbo.mUsr mu WITH(NOLOCK) ON mu.RowID = req.wStaffFollowedRid
        WHERE req.wStatus = 'A'
            AND req.wReqStatus IN ('P', 'C')
            AND req.wCrtDt BETWEEN @pStartDt AND @pEndDt
            AND (@pDeptCd IS NULL OR @pDeptCd = req.wRequestDepartment)
        GROUP BY mu.wCName, mu.wName;
    END
GO
