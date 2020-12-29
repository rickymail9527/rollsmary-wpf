SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetComplaintRequestSummary]
    @pXML       XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        -----------------------------------------------------------
        DECLARE @vResult TABLE (
            wType           NVARCHAR(30),   -- Complaint/Advice/Request
            wTitle          NVARCHAR(30),   -- 投訴/意見/需求
            wTodoPercent    NUMERIC(18, 2), -- 待處理占比
            wDoingPercent   NUMERIC(18, 2), -- 處理中占比
            wDonePercent    NUMERIC(18, 2), -- 已處理占比
            wTodoQty        INT, -- 待處理數量
            wDoingQty       INT, -- 處理中數量
            wDoneQty        INT, -- 已處理數量
            wDoingQty30Day  INT, -- 處理時間 <= 30 數量（未完成）
            wDoneQty30Day   INT, -- 處理時間 <= 30 數量（已處理）
            wDoingQty60Day  INT, -- 處理時間 <= 60 數量（未完成）
            wDoneQty60Day   INT, -- 處理時間 <= 60 數量（已處理）
            wDoingQtyOther  INT, -- 處理時間 >  60 數量（未完成）
            wDoneQtyOther   INT  -- 處理時間 >  60 數量（已處理）
        );

        -- SELECT * FROM @vResult;
        -----------------------------------------------------------

        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @pDayType   VARCHAR(30);

        SELECT @pDayType = T.tmp.value('@DayType',   'VARCHAR(30)')
        FROM @pXML.nodes('DataSet/Record') T(tmp); 

        SET @pDayType = ISNULL(@pDayType, '');

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        IF @pDayType NOT IN ('30', 'all')
            SET @pErrMsg = N'dayType is invalid.';

        IF @pErrMsg <> ''
            SET @pErrCode = 50001;

        IF @pErrMsg = ''
        BEGIN
            DECLARE @sTotalQty      INT, -- 總數
                    @sTodoQty       INT, -- 未處理數量
                    @sDoingQty      INT, -- 處理中數量
                    @sDoneQty       INT, -- 已處理數量
                    @sDoingQty30Day INT, -- 未處理 & 處理中數量，處理時間 <= 30 天
                    @sDoneQty30Day  INT, -- 已處理 & 已取消數量，處理時間 <= 30 天
                    @sDoingQty60Day INT, -- 未處理 & 處理中數量，處理時間 > 30 & <= 60 天
                    @sDoneQty60Day  INT, -- 已處理 & 已取消數量，處理時間 > 30 & <= 60 天
                    @sDoingQtyOther INT, -- 未處理 & 處理中數量，處理時間 > 60 天
                    @sDoneQtyOther  INT; -- 已處理 & 已取消數量，處理時間 > 60 天

            -- 投訴
            -----------------------------------------------------------------------------------
            WITH cteComplaintDoneResult AS ( -- 通過Log獲取首次取消、解決投訴的時間
                SELECT  wComplaintRid,
                        wUpdDt = MIN(wUpdDt)
                FROM dbo.eComplaintActionLog WITH(NOLOCK)
                WHERE wStatus = 'A'
                    AND wComplaintStatus IN ('CANCEL', 'RESOLVED')
                GROUP BY wComplaintRid
            )

            SELECT  c.RowID, 
                    c.wComplaintStatus,
                    wDateRange = DATEDIFF(DAY, c.wCrtDt, ISNULL(cdr.wUpdDt, c.wUpdDt)) -- 問題解決的時長
            INTO #vComplaintResult
            FROM dbo.eComplaint c WITH(NOLOCK)
            LEFT JOIN cteComplaintDoneResult cdr ON cdr.wComplaintRid = c.RowID
            WHERE wStatus = 'A'
                AND (@pDayType = 'all' OR (@pDayType = '30' AND DATEDIFF(DAY, c.wUpdDt, @sNow) <= 30));
                
            SET @sTotalQty = (SELECT COUNT(1) FROM #vComplaintResult);
            SET @sTodoQty = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus = 'UNTREATED');
            SET @sDoingQty = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus = 'PROGRESS');
            SET @sDoneQty = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('CANCEL', 'RESOLVED'));
            SET @sDoingQty30Day = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('UNTREATED', 'PROGRESS') AND wDateRange <= 30);
            SET @sDoneQty30Day = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('CANCEL', 'RESOLVED') AND wDateRange <= 30);
            SET @sDoingQty60Day = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('UNTREATED', 'PROGRESS') AND wDateRange > 30 AND wDateRange <= 60);
            SET @sDoneQty60Day = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('CANCEL', 'RESOLVED') AND wDateRange > 30 AND wDateRange <= 60);
            SET @sDoingQtyOther = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('UNTREATED', 'PROGRESS') AND wDateRange > 60 );
            SET @sDoneQtyOther = (SELECT COUNT(1) FROM #vComplaintResult WHERE wComplaintStatus IN ('CANCEL', 'RESOLVED') AND wDateRange > 60 );
            
            INSERT INTO @vResult (
                wType,
                wTitle,
                wTodoPercent,
                wDoingPercent,
                wDonePercent,
                wTodoQty,
                wDoingQty,
                wDoneQty,
                wDoingQty30Day,
                wDoneQty30Day,
                wDoingQty60Day,
                wDoneQty60Day,
                wDoingQtyOther,
                wDoneQtyOther
            )
            VALUES (
                'Complaint',
                N'投訴',
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sTodoQty, 0) * 100.0 / @sTotalQty),
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sDoingQty, 0) * 100.0 / @sTotalQty),
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sDoneQty, 0) * 100.0 / @sTotalQty),
                ISNULL(@sTodoQty, 0),
                ISNULL(@sDoingQty, 0),
                ISNULL(@sDoneQty, 0),
                ISNULL(@sDoingQty30Day, 0),
                ISNULL(@sDoneQty30Day, 0),
                ISNULL(@sDoingQty60Day, 0),
                ISNULL(@sDoneQty60Day, 0),
                ISNULL(@sDoingQtyOther, 0),
                ISNULL(@sDoneQtyOther, 0)
            );
            -----------------------------------------------------------------------------------

            -- 意見
            -----------------------------------------------------------------------------------
            WITH cteAdviceDoneResult AS (
                SELECT  wAdviceRid,
                        wUpdDt = MIN(wUpdDt)
                FROM dbo.eAdviceActionLog WITH(NOLOCK)
                WHERE wStatus = 'A'
                    AND wType = '01'
                    AND wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT')
                GROUP BY wAdviceRid
            )

            SELECT  a.RowID, 
                    a.wAdviceStatus,
                    wDateRange = DATEDIFF(DAY, a.wCrtDt, ISNULL(adr.wUpdDt, a.wUpdDt))
            INTO #vAdviceResult
            FROM dbo.eAdvice a WITH(NOLOCK)
            LEFT JOIN cteAdviceDoneResult adr ON adr.wAdviceRid = a.RowID
            WHERE a.wStatus = 'A'
                AND a.wType = '01'
                AND (@pDayType = 'all' OR (@pDayType = '30' AND DATEDIFF(DAY, a.wUpdDt, @sNow) <= 30));
                
            SET @sTotalQty = (SELECT COUNT(1) FROM #vAdviceResult);
            SET @sTodoQty = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus = 'OPEN');
            SET @sDoingQty = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus = 'INPROGRESS');
            SET @sDoneQty = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT'));
            SET @sDoingQty30Day = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('OPEN', 'INPROGRESS') AND wDateRange <= 30);
            SET @sDoneQty30Day = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT') AND wDateRange <= 30);
            SET @sDoingQty60Day = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('OPEN', 'INPROGRESS') AND wDateRange > 30 AND wDateRange <= 60);
            SET @sDoneQty60Day = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT') AND wDateRange > 30 AND wDateRange <= 60);
            SET @sDoingQtyOther = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('OPEN', 'INPROGRESS') AND wDateRange > 60 );
            SET @sDoneQtyOther = (SELECT COUNT(1) FROM #vAdviceResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT') AND wDateRange > 60 );
            
            INSERT INTO @vResult (
                wType,
                wTitle,
                wTodoPercent,
                wDoingPercent,
                wDonePercent,
                wTodoQty,
                wDoingQty,
                wDoneQty,
                wDoingQty30Day,
                wDoneQty30Day,
                wDoingQty60Day,
                wDoneQty60Day,
                wDoingQtyOther,
                wDoneQtyOther
            )
            VALUES (
                'Advice',
                N'意見',
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sTodoQty, 0) * 100.0 / @sTotalQty),
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sDoingQty, 0) * 100.0 / @sTotalQty),
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sDoneQty, 0) * 100.0 / @sTotalQty),
                ISNULL(@sTodoQty, 0),
                ISNULL(@sDoingQty, 0),
                ISNULL(@sDoneQty, 0),
                ISNULL(@sDoingQty30Day, 0),
                ISNULL(@sDoneQty30Day, 0),
                ISNULL(@sDoingQty60Day, 0),
                ISNULL(@sDoneQty60Day, 0),
                ISNULL(@sDoingQtyOther, 0),
                ISNULL(@sDoneQtyOther, 0)
            );
            -----------------------------------------------------------------------------------

            -- 需求
            -----------------------------------------------------------------------------------
            WITH cteRequestDoneResult AS (
                SELECT  wAdviceRid,
                        wUpdDt = MIN(wUpdDt)
                FROM dbo.eAdviceActionLog WITH(NOLOCK)
                WHERE wStatus = 'A'
                    AND wType = '02'
                    AND wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT')
                GROUP BY wAdviceRid
            )

            SELECT  r.RowID, 
                    r.wAdviceStatus,
                    wDateRange = DATEDIFF(DAY, r.wCrtDt, ISNULL(rdr.wUpdDt, r.wUpdDt))
            INTO #vRequestResult
            FROM dbo.eAdvice r WITH(NOLOCK)
            LEFT JOIN cteRequestDoneResult rdr ON rdr.wAdviceRid = r.RowID
            WHERE r.wStatus = 'A'
                AND r.wType = '02'
                AND (@pDayType = 'all' OR (@pDayType = '30' AND DATEDIFF(DAY, r.wUpdDt, @sNow) <= 30));
                
            SET @sTotalQty = (SELECT COUNT(1) FROM #vRequestResult);
            SET @sTodoQty = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus = 'OPEN');
            SET @sDoingQty = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus = 'INPROGRESS');
            SET @sDoneQty = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT'));    
            SET @sDoingQty30Day = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('OPEN', 'INPROGRESS') AND wDateRange <= 30);
            SET @sDoneQty30Day = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT') AND wDateRange <= 30);
            SET @sDoingQty60Day = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('OPEN', 'INPROGRESS') AND wDateRange > 30 AND wDateRange <= 60);
            SET @sDoneQty60Day = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT') AND wDateRange > 30 AND wDateRange <= 60);
            SET @sDoingQtyOther = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('OPEN', 'INPROGRESS') AND wDateRange > 60 );
            SET @sDoneQtyOther = (SELECT COUNT(1) FROM #vRequestResult WHERE wAdviceStatus IN ('CANCEL', 'CLOSE', 'REJECT') AND wDateRange > 60 );
            
            INSERT INTO @vResult (
                wType,
                wTitle,
                wTodoPercent,
                wDoingPercent,
                wDonePercent,
                wTodoQty,
                wDoingQty,
                wDoneQty,
                wDoingQty30Day,
                wDoneQty30Day,
                wDoingQty60Day,
                wDoneQty60Day,
                wDoingQtyOther,
                wDoneQtyOther
            )
            VALUES (
                'Request',
                N'需求',
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sTodoQty, 0) * 100.0 / @sTotalQty),
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sDoingQty, 0) * 100.0 / @sTotalQty),
                IIF(ISNULL(@sTotalQty, 0) = 0, 0, ISNULL(@sDoneQty, 0) * 100.0 / @sTotalQty),
                ISNULL(@sTodoQty, 0),
                ISNULL(@sDoingQty, 0),
                ISNULL(@sDoneQty, 0),
                ISNULL(@sDoingQty30Day, 0),
                ISNULL(@sDoneQty30Day, 0),
                ISNULL(@sDoingQty60Day, 0),
                ISNULL(@sDoneQty60Day, 0),
                ISNULL(@sDoingQtyOther, 0),
                ISNULL(@sDoneQtyOther, 0)
            );
            -----------------------------------------------------------------------------------
            
        END

        SELECT * FROM @vResult;

        IF OBJECT_ID('tempdb..#vComplaintResult') IS NOT NULL
            DROP TABLE #vComplaintResult;

        IF OBJECT_ID('tempdb..#vAdviceResult') IS NOT NULL
            DROP TABLE #vAdviceResult;

        IF OBJECT_ID('tempdb..#vRequestResult') IS NOT NULL
            DROP TABLE #vRequestResult;
    END
GO
