SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetRptDeptRequestRoomProgress]
    @pXML       XML,
    @pLangCd    VARCHAR(10),
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------
        --DECLARE @vResult TABLE (
        --    wAgentCodeIn        VARCHAR(14) NOT NULL,   
        --    wAgentCode_Display  NVARCHAR(30) NOT NULL,  -- 戶口號碼
        --    wAgentCodeName      NVARCHAR(50) NOT NULL,  -- 戶口姓名
        --    wAgentAccountType   NVARCHAR(50) NOT NULL,  -- 戶口身份
        --    wRequestNo          VARCHAR(30) NOT NULL,   -- 需求編號
        --    wReqHotelName       NVARCHAR(100) NOT NULL, -- 需求酒店
        --    wReqRoom            NVARCHAR(100) NOT NULL, -- 需求床類
        --    wReqRoomQty         INT NOT NULL,           -- 需求數量
        --    wRespHotelName      NVARCHAR(100) NOT NULL, -- 落實酒店
        --    wRespRoom           NVARCHAR(100) NOT NULL, -- 落實床類
        --    wRespRoomQty        INT NOT NULL,           -- 落實數量
        --    wCrtDT              VARCHAR(20) NOT NULL,   -- 建立日期
        --    wConfirmDT          VARCHAR(20) NOT NULL,   -- 回覆日期
        --    wCompleteDT         NVARCHAR(20) NOT NULL,  -- 完成日期
        --    wConfirmInterval    VARCHAR(20) NOT NULL,   -- 回覆需時
        --    wCompleteInterval   VARCHAR(20) NOT NULL,   -- 完成需時
        --    wReqRoomStatusQty   VARCHAR(100) NOT NULL   -- 五粒數
        --);

        --SELECT * FROM @vResult;
        -----------------------------------------------------------
        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @pStartDate DATE,
                @pEndDate   DATE;

        SELECT  @pStartDate = NULLIF(T.tmp.value('@wStartDate', 'VARCHAR(10)'), ''),
                @pEndDate   = NULLIF(T.tmp.value('@wEndDate',   'VARCHAR(10)'), '')
        FROM @pXML.nodes('Filter') T(tmp);

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        IF @pErrMsg = '' AND @pStartDate IS NULL
            SET @pErrMsg = N'開始日期不能為空';

        IF @pErrMsg = '' AND @pEndDate IS NULL
            SET @pErrMsg = N'結束日期不能為空';

        IF @pErrMsg = '' AND @pStartDate > @pEndDate
            SET @pErrMsg = N'開始日期不能大於結束日期';

        IF @pErrMsg = '' AND DATEDIFF(DAY, @pStartDate, @pEndDate) > 31
            SET @pErrMsg = N'日期範圍不能超過一個月';

        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END

        -- 戶口身份
        --------------------------------------------------------------
        CREATE TABLE #vAgentAccountType (
            wCode       VARCHAR(30) PRIMARY KEY,
            wTitle      NVARCHAR(50),
        );

        INSERT INTO #vAgentAccountType (
            wCode,
            wTitle
        )
        SELECT wCode, wTitle FROM dbo.fnGetAgentAccountType('zh-TW');
        --------------------------------------------------------------

        -- 日期範圍拆分Daily
        --------------------------------------------------------------
        CREATE TABLE #vCheckInDate (wDate DATE PRIMARY KEY);
        
        DECLARE @sDay DATE = @pStartDate;
        
        WHILE @sDay <= @pEndDate
        BEGIN
            INSERT INTO #vCheckInDate (wDate) VALUES(@sDay);

            SET @sDay = DATEADD(DAY, 1, @sDay);
        END
        --------------------------------------------------------------
        
        -- 符合入住日期的大單
        --------------------------------------------------------------
        CREATE TABLE #vDeptReqRoom ( 
            RowID               BIGINT PRIMARY KEY,
            wAgentCodeIn        VARCHAR(14),   
            wAgentCode_Display  NVARCHAR(30),  -- 戶口號碼
            wAgentCodeName      NVARCHAR(50),  -- 戶口姓名
            wAgentAccountType   NVARCHAR(50),  -- 戶口身份
            wRequestNo          VARCHAR(30),   -- 需求編號
            wHotelName          NVARCHAR(100), -- 需求酒店
            wRoom               NVARCHAR(100), -- 需求床類
            wRoomQty            INT,           -- 需求數量
        );

        INSERT INTO #vDeptReqRoom ( RowID )
        SELECT req.RowID
        FROM #vCheckInDate ci
        CROSS JOIN dbo.eDeptReqRoom req WITH(NOLOCK)
        INNER JOIN dbo.eDeptRespRoom resp WITH(NOLOCK) ON resp.wDeptReqRoomRid = req.RowID
        WHERE req.wStatus = 'A'
            AND resp.wStatus = 'A'
            AND resp.wStartDate <= ci.wDate
            AND resp.wEndDate > ci.wDate
        GROUP BY req.RowID;

        UPDATE tmp
        SET wAgentCodeIn        = req.wAgentCodeIn,
            wAgentCode_Display  = ma.wAgentCode_Display,
            wAgentCodeName      = ma.wCName,
            wAgentAccountType   = ISNULL(vat.wTitle, ''),
            wRequestNo          = req.wRequestNo,
            wHotelName          = h.wName,
            wRoom               = CONCAT( IIF(req.wBigBedQty     <= 0, '', CONCAT(N'大床 * ', req.wBigBedQty, CHAR(10))),
                                          IIF(req.wTwinBedQty    <= 0, '', CONCAT(N'雙床 * ', req.wTwinBedQty, CHAR(10))),
                                          IIF(req.wSuiteRoom1Qty <= 0, '', CONCAT(N'套房 * ', req.wSuiteRoom1Qty, CHAR(10))),
                                          IIF(req.wSuiteRoom2Qty <= 0, '', CONCAT(N'套2 * ', req.wSuiteRoom2Qty, CHAR(10))),
                                          IIF(req.wSuiteRoom3Qty <= 0, '', CONCAT(N'套3 * ', req.wSuiteRoom3Qty, CHAR(10)))
                                        ),
            wRoomQty            = req.wBigBedQty + req.wTwinBedQty + req.wSuiteRoom1Qty + req.wSuiteRoom2Qty + req.wSuiteRoom3Qty
        FROM #vDeptReqRoom tmp
        INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = tmp.RowID
        INNER JOIN RollsMary.dbo.mAgent ma WITH(NOLOCK) ON ma.wAgentCodeIn = req.wAgentCodeIn
        INNER JOIN dbo.mHotel h WITH(NOLOCK) ON h.RowID = req.wHotelRid
        LEFT JOIN #vAgentAccountType vat ON vat.wCode = ma.wAccountType;
        --------------------------------------------------------------
        
        -- 小單
        --------------------------------------------------------------
        -- CS第一次確認訂單
        --------------------------------------------------------------
        CREATE TABLE #vDeptRespRoomConfirmAction (
            wDeptRespRoomRID BIGINT PRIMARY KEY,
            wUpdDT DATETIME2(7)
        )

        INSERT INTO #vDeptRespRoomConfirmAction (
            wDeptRespRoomRID,
            wUpdDT
        )
        SELECT  action_log.wDeptRespRoomRid,
                MIN(action_log.wUpdDt)
        FROM #vDeptReqRoom tmp
        INNER JOIN dbo.eDeptRespRoomActionLog action_log ON action_log.wDeptReqRoomRid = tmp.RowID AND action_log.wRecStatus = 'A'
        WHERE action_log.wDeptStatus IN ('CS_RA', 'CS_RC', 'CS_RU', 'CS_AH') -- CS直批、CS確認、CS更正、確認派房
        GROUP BY action_log.wDeptReqRoomRid, action_log.wDeptRespRoomRid;

        -- CS完成訂單
        --------------------------------------------------------------
        CREATE TABLE #vDeptRespRoomCompleteAction (
            wDeptRespRoomRID BIGINT PRIMARY KEY,
            wUpdDT DATETIME2(7)
        )

        INSERT INTO #vDeptRespRoomCompleteAction (
            wDeptRespRoomRID,
            wUpdDT
        )
        SELECT  action_log.wDeptRespRoomRid,
                MIN(action_log.wUpdDt)
        FROM #vDeptReqRoom tmp
        INNER JOIN dbo.eDeptRespRoomActionLog action_log ON action_log.wDeptReqRoomRid = tmp.RowID AND action_log.wRecStatus = 'A'
        WHERE action_log.wRepStatus = 'C'
        GROUP BY action_log.wDeptReqRoomRid, action_log.wDeptRespRoomRid;

        --------------------------------------------------------------
        CREATE TABLE #vDeptRespRoom (
            RowID               BIGINT PRIMARY KEY,
            wDeptReqRoomRid     BIGINT NOT NULL,
            wHotelName          NVARCHAR(100), -- 落實酒店
            wRoom               NVARCHAR(100), -- 落實床類
            wRoomQty            INT,           -- 落實數量
            wCrtDT              VARCHAR(20),   -- 建立日期
            wConfirmDT          VARCHAR(20),   -- 回覆日期
            wCompleteDT         NVARCHAR(20),  -- 完成日期
            wConfirmInterval    BIGINT,        -- 回覆需時
            wCompleteInterval   BIGINT,        -- 完成需時
        );

        INSERT INTO #vDeptRespRoom (
            RowID,
            wDeptReqRoomRid,
            wHotelName,
            wRoom,
            wRoomQty,
            wCrtDT,
            wConfirmDT,
            wCompleteDT,
            wConfirmInterval,
            wCompleteInterval
        )
        SELECT  resp.RowID,
                resp.wDeptReqRoomRid,
                wHotelName      = h.wName,
                wReqRoom        = CONCAT( IIF(resp.wBigBedQty     <= 0, '', CONCAT(N'大床 * ', resp.wBigBedQty, CHAR(10))),
                                          IIF(resp.wTwinBedQty    <= 0, '', CONCAT(N'雙床 * ', resp.wTwinBedQty, CHAR(10))),
                                          IIF(resp.wSuiteRoom1Qty <= 0, '', CONCAT(N'套房 * ', resp.wSuiteRoom1Qty, CHAR(10))),
                                          IIF(resp.wSuiteRoom2Qty <= 0, '', CONCAT(N'套2 * ', resp.wSuiteRoom2Qty, CHAR(10))),
                                          IIF(resp.wSuiteRoom3Qty <= 0, '', CONCAT(N'套3 * ', resp.wSuiteRoom3Qty, CHAR(10)))
                                    ),
                wReqRoomQty     = resp.wBigBedQty + resp.wTwinBedQty + resp.wSuiteRoom1Qty + resp.wSuiteRoom2Qty + resp.wSuiteRoom3Qty,
                wCrtDT          = FORMAT(resp.wCrtDt, 'yyyy-MM-dd HH:mm:ss'),
                wConfirmDT      = FORMAT(conf.wUpdDT, 'yyyy-MM-dd HH:mm:ss'),
                wCompleteDT     = FORMAT(comp.wUpdDT, 'yyyy-MM-dd HH:mm:ss'),
                wConfirmInterval = IIF(conf.wUpdDT IS NULL, NULL, DATEDIFF_BIG(MINUTE, resp.wCrtDt, conf.wUpdDT)),
                wCompleteInterval = IIF(comp.wUpdDT IS NULL, NULL, DATEDIFF_BIG(MINUTE, resp.wCrtDt, comp.wUpdDT))
        FROM #vDeptReqRoom tmp
        INNER JOIN dbo.eDeptRespRoom resp WITH(NOLOCK) ON resp.wDeptReqRoomRid = tmp.RowID AND resp.wStatus = 'A'
        INNER JOIN dbo.mHotel h WITH(NOLOCK) ON h.RowID = resp.wHotelRid
        LEFT JOIN #vDeptRespRoomConfirmAction conf ON conf.wDeptRespRoomRID = resp.RowID
        LEFT JOIN #vDeptRespRoomCompleteAction comp ON comp.wDeptRespRoomRID = resp.RowID;
        --------------------------------------------------------------
        
        -- 五粒數
        --------------------------------------------------------------
        CREATE TABLE #vDeptReqRoomStatusQty (
            RowID                   BIGINT PRIMARY KEY,
            wRequestRoomQty         INT NOT NULL,   -- 需求數量
            wUnCompletedRoomQty     INT NOT NULL,   -- 處理中房間數量
            wCancelledRoomQty       INT NOT NULL,   -- 客人取消房間數量
            wCompletedNotReqRoomQty INT NOT NULL,   -- 非需求酒店房間完成數量
            wCompletedReqRoomQty    INT NOT NULL,   -- 需求酒店房間完成數量
            wCompletedRoomQty       INT NOT NULL    -- 訂單已派房總數
        );

        ;WITH cteRequestRoom AS ( -- 需求數量
            SELECT wDeptReqRoomRid,
                   wRoomQty = SUM(wBigBedQty + wTwinBedQty + wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty)
            FROM dbo.eDeptRespRoom WITH(NOLOCK)
            WHERE wStatus = 'A' 
                AND wRepStatus IN ('P', 'C', 'CL')
                AND wDeptStatus NOT IN ('CS_ST', 'CS_MM')
            GROUP BY wDeptReqRoomRid
        ), cteUnCompletedRoom AS ( -- 處理中房間數量
            SELECT wDeptReqRoomRid,
                   wRoomQty = SUM(wBigBedQty + wTwinBedQty + wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty)
            FROM dbo.eDeptRespRoom WITH(NOLOCK)
            WHERE wStatus = 'A' 
                AND wRepStatus = 'P' 
                AND wDeptStatus NOT IN ('CS_ST', 'CS_MM')
            GROUP BY wDeptReqRoomRid
        ), cteCancelledRoom AS ( -- 客人取消房間數量
            SELECT wDeptReqRoomRid,
                   wRoomQty = SUM(wBigBedQty + wTwinBedQty + wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty)
            FROM dbo.eDeptRespRoom WITH(NOLOCK)
            WHERE wStatus = 'A' 
                AND wRepStatus = 'CL' 
                AND wDeptStatus NOT IN ('CS_ST', 'CS_MM', 'CS_UQ')
            GROUP BY wDeptReqRoomRid
        ), cteCompletedNotReqRoom AS ( -- 非需求酒店房間完成數量
            SELECT resp.wDeptReqRoomRid,
                   wRoomQty = SUM(resp.wBigBedQty + resp.wTwinBedQty + resp.wSuiteRoom1Qty + resp.wSuiteRoom2Qty + resp.wSuiteRoom3Qty)
            FROM dbo.eDeptRespRoom resp WITH(NOLOCK)
            INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = resp.wDeptReqRoomRid
            WHERE resp.wStatus = 'A' 
                AND resp.wRepStatus = 'C' 
                AND resp.wHotelRid <> req.wHotelRid 
                AND wDeptStatus NOT IN ('CS_ST', 'CS_MM')
            GROUP BY wDeptReqRoomRid
        ), cteCompletedReqRoom AS ( -- 需求酒店房間完成數量
            SELECT resp.wDeptReqRoomRid,
                   wRoomQty = SUM(resp.wBigBedQty + resp.wTwinBedQty + resp.wSuiteRoom1Qty + resp.wSuiteRoom2Qty + resp.wSuiteRoom3Qty)
            FROM dbo.eDeptRespRoom resp WITH(NOLOCK)
            INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = resp.wDeptReqRoomRid
            WHERE resp.wStatus = 'A' 
                AND resp.wRepStatus = 'C' 
                AND resp.wHotelRid = req.wHotelRid 
                AND wDeptStatus NOT IN ('CS_ST', 'CS_MM')
            GROUP BY wDeptReqRoomRid
        ), cteCompletedRoom AS ( -- 訂單已派房總數
            SELECT wDeptReqRoomRid,
                   wRoomQty = SUM(wBigBedQty + wTwinBedQty + wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty)
            FROM dbo.eDeptRespRoom WITH(NOLOCK)
            WHERE wStatus = 'A' 
                AND wRepStatus = 'C' 
                AND wDeptStatus NOT IN ('CS_ST', 'CS_MM')
            GROUP BY wDeptReqRoomRid
        )

        INSERT INTO #vDeptReqRoomStatusQty (
            RowID,
            wRequestRoomQty,
            wUnCompletedRoomQty,
            wCancelledRoomQty,
            wCompletedNotReqRoomQty,
            wCompletedReqRoomQty,
            wCompletedRoomQty
        )
        SELECT  req.RowID,
                wRequestRoomQty         = ISNULL(rr.wRoomQty, 0),   -- 需求數量
                wUnCompletedRoomQty     = ISNULL(ucr.wRoomQty, 0),  -- 處理中房間數量
                wCancelledRoomQty       = ISNULL(cr.wRoomQty, 0),   -- 客人取消房間數量
                wCompletedNotReqRoomQty = ISNULL(cnrr.wRoomQty, 0), -- 非需求酒店房間完成數量
                wCompletedReqRoomQty    = ISNULL(crr.wRoomQty, 0),  -- 需求酒店房間完成數量
                wCompletedRoomQty       = ISNULL(cdr.wRoomQty, 0)   -- 訂單已派房總數
        FROM #vDeptReqRoom req
        LEFT JOIN cteRequestRoom AS rr ON rr.wDeptReqRoomRid = req.RowID
        LEFT JOIN cteUnCompletedRoom AS ucr ON ucr.wDeptReqRoomRid = req.RowID
        LEFT JOIN cteCancelledRoom AS cr ON cr.wDeptReqRoomRid = req.RowID
        LEFT JOIN cteCompletedNotReqRoom AS cnrr ON cnrr.wDeptReqRoomRid = req.RowID
        LEFT JOIN cteCompletedReqRoom AS crr ON crr.wDeptReqRoomRid = req.RowID
        LEFT JOIN cteCompletedRoom AS cdr ON cdr.wDeptReqRoomRid = req.RowID;
        --------------------------------------------------------------

        -- Result
        --------------------------------------------------------------
        SELECT  wAgentCodeIn        = req.wAgentCodeIn,   
                wAgentCode_Display  = req.wAgentCode_Display,   -- 戶口號碼
                wAgentCodeName      = req.wAgentCodeName,       -- 戶口姓名
                wAgentAccountType   = req.wAgentAccountType,    -- 戶口身份
                wRequestNo          = req.wRequestNo,           -- 需求編號
                wReqHotelName       = req.wHotelName,           -- 需求酒店
                wReqRoom            = SUBSTRING(req.wRoom, 1, LEN(req.wRoom) - 1),  -- 需求床類
                wReqRoomQty         = req.wRoomQty,             -- 需求數量
                wRespHotelName      = resp.wHotelName,          -- 落實酒店
                wRespRoom           = SUBSTRING(resp.wRoom, 1, LEN(resp.wRoom) - 1),-- 落實床類
                wRespRoomQty        = resp.wRoomQty,            -- 落實數量
                wCrtDT              = resp.wCrtDT,              -- 建立日期
                wConfirmDT          = ISNULL(resp.wConfirmDT, ''),  -- 回覆日期
                wCompleteDT         = ISNULL(resp.wCompleteDT, ''), -- 完成日期
                wConfirmInterval    = IIF(resp.wConfirmInterval IS NULL, '', CONCAT(resp.wConfirmInterval / 60, ':', resp.wConfirmInterval % 60)),      -- 回覆需時
                wCompleteInterval   = IIF(resp.wCompleteInterval IS NULL, '', CONCAT(resp.wCompleteInterval / 60, ':', resp.wCompleteInterval % 60)),   -- 完成需時
                wReqRoomStatusQty   =  CONCAT(  qty.wUnCompletedRoomQty, '/',  -- 五粒數
                                                qty.wCancelledRoomQty, '/', 
                                                qty.wCompletedNotReqRoomQty, '/', 
                                                qty.wCompletedReqRoomQty, '/',
                                                qty.wRequestRoomQty
                                        )  
        FROM #vDeptReqRoom req
        INNER JOIN #vDeptRespRoom resp ON resp.wDeptReqRoomRid = req.RowID
        INNER JOIN #vDeptReqRoomStatusQty qty ON qty.RowID = req.RowID
        ORDER BY req.wRequestNo;

        IF OBJECT_ID('tempdb..#vAgentAccountType') IS NOT NULL
            DROP TABLE #vAgentAccountType;

        IF OBJECT_ID('tempdb..#vCheckInDate') IS NOT NULL
            DROP TABLE #vCheckInDate;

        IF OBJECT_ID('tempdb..#vDeptReqRoom') IS NOT NULL
            DROP TABLE #vDeptReqRoom;

        IF OBJECT_ID('tempdb..#vDeptRespRoomConfirmAction') IS NOT NULL
            DROP TABLE #vDeptRespRoomConfirmAction;

        IF OBJECT_ID('tempdb..#vDeptRespRoomCompleteAction') IS NOT NULL
            DROP TABLE #vDeptRespRoomCompleteAction;

        IF OBJECT_ID('tempdb..#vDeptRespRoom') IS NOT NULL
            DROP TABLE #vDeptRespRoom;

        IF OBJECT_ID('tempdb..#vDeptReqRoomStatusQty') IS NOT NULL
            DROP TABLE #vDeptReqRoomStatusQty;
    END
GO
