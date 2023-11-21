SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[SUNCRM_GetRptDeptRoomSummary]
    @pFilterXML XML,
    @pLangCd    VARCHAR(10) = 'zh-TW',
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        ----------------------dbml--------------------
        --DECLARE @vResult TABLE (
        --    wType           VARCHAR(30) NOT NULL,
        --    wDate           DATE NOT NULL,
        --    RowID           BIGINT NOT NULL,
        --    wCode           VARCHAR(30) NOT NULL,
        --    wName           NVARCHAR(100) NOT NULL,
        --    wAllotmentQty   INT NOT NULL,
        --    wBookedQty      INT NOT NULL,
        --    wBalanceQty     INT NOT NULL,
        --    wPendingQty     INT NOT NULL,
        --    wUnCompletedQty INT NOT NULL,
        --    wSeqNo          INT NOT NULL
        --)
        
        --SELECT * FROM @vResult;
        --------------------END dbml------------------
        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

        DECLARE @pADAccount         VARCHAR(64),
                @pDept              VARCHAR(20),
                @pRegion            VARCHAR(20),
                @pHotelRID          BIGINT,
                @pEventRID          BIGINT,
                @pStartDate         DATE,
                @pEndDate           DATE,
                @pIncludeLongRoom   NVARCHAR(1); -- 包含長房

        SELECT  @pADAccount         = T.tmp.value('@pADAccount',        'VARCHAR(64)'),
                @pDept              = T.tmp.value('@pDept',             'VARCHAR(20)'),
                @pRegion            = T.tmp.value('@pRegion',           'VARCHAR(20)'),
                @pHotelRID          = T.tmp.value('@pHotelRID',         'BIGINT'),
                @pEventRID          = T.tmp.value('@pEventRID',         'BIGINT'),
                @pStartDate         = NULLIF(T.tmp.value('@pStartDate', 'VARCHAR(10)'), ''),
                @pEndDate           = NULLIF(T.tmp.value('@pEndDate',   'VARCHAR(10)'), ''),
                @pIncludeLongRoom   = T.tmp.value('@pIncludeLongRoom',  'VARCHAR(1)')
        FROM @pFilterXML.nodes('Filter') T(tmp);

        SET @pADAccount         = NULLIF(@pADAccount, '');
        SET @pDept              = ISNULL(NULLIF(@pDept, ''), 'ROOM');
        SET @pRegion            = NULLIF(@pRegion, '');
        SET @pHotelRID          = IIF(@pHotelRID <= 0, NULL, @pHotelRID);  
        SET @pEventRID          = IIF(@pEventRID <= 0, NULL, @pEventRID);
        SET @pStartDate         = NULLIF(@pStartDate, '0001-01-01');
        SET @pEndDate           = NULLIF(@pEndDate, '0001-01-01');
        SET @pIncludeLongRoom   = IIF(@pIncludeLongRoom = 'Y', 'Y', 'N');
        SET @pLangCd            = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        -- Checking
        -------------------------------------------------------------------------------------------
        IF @pErrMsg = '' AND NOT EXISTS ( SELECT 1 FROM RollsMary.dbo.mUsr WITH(NOLOCK) WHERE @pADAccount IS NOT NULL AND wADAccount = @pADAccount )
            SET @pErrMsg = N'adAccount is invalid';

        IF @pErrMsg = '' AND @pRegion IS NULL
            SET @pErrMsg = N'region is invalid';

        IF @pErrMsg = '' AND @pHotelRID IS NOT NULL AND NOT EXISTS (SELECT 1 FROM dbo.mHotel WHERE RowID = @pHotelRID)
            SET @pErrMsg = N'hotel is invalid';

        IF @pErrMsg = '' AND @pStartDate IS NULL
            SET @pErrMsg = N'startDate is invalid';

        IF @pErrMsg = '' AND @pEndDate IS NULL
            SET @pErrMsg = N'endDate is invalid';

        IF @pErrMsg = '' AND @pStartDate > @pEndDate
            SET @pErrMsg = N'startDate must less than or equal endDate';

        IF @pErrMsg = '' AND DATEDIFF(DAY, @pStartDate, @pEndDate) > 7
            SET @pErrMsg = 'date range should be less than or equals one week';
            
        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END
        -------------------------------------------------------------------------------------------

        -- 日期區間轉Daily
        CREATE TABLE #vDay ( wDate DATE PRIMARY KEY );
        INSERT INTO #vDay ( wDate )
        SELECT wDate = DATEADD(DAY, number, @pStartDate)
        FROM master.dbo.spt_values
        WHERE type = 'P' AND number <= DATEDIFF(DAY, @pStartDate, @pEndDate);

        CREATE TABLE #vResult (
            wType           VARCHAR(30) NOT NULL,
            wDate           DATE NOT NULL,
            RowID           BIGINT NOT NULL,
            wCode           VARCHAR(30) NOT NULL,
            wName           NVARCHAR(100) NOT NULL,
            wAllotmentQty   INT NOT NULL,
            wBookedQty      INT NOT NULL,
            wBalanceQty     INT NOT NULL,
            wPendingQty     INT NOT NULL,
            wUnCompletedQty INT NOT NULL,
            wSeqNo          INT NOT NULL
        );

        -- 酒店房間類型
        SELECT  wHotelRid     = h.RowID,
                wHotelRoomRid = hr.RowID,
                wHotelCd      = h.wCode,
                wHotelName    = h.wName,
                wHotelSeqNo   = h.wSeqNo
        INTO #vHotel
        FROM CRM.dbo.mHotel h WITH(NOLOCK)
        INNER JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.wHotelRid = h.RowID
        WHERE h.wStatus = 'A'
            AND hr.wStatus = 'A'
            AND ( @pRegion IS NULL OR h.wRegion = @pRegion )
            AND ( @pHotelRID IS NULL OR h.RowID = @pHotelRID )
            AND ( @pIncludeLongRoom = 'Y' OR hr.wIsLongRoom <> 'Y' ); -- OP#32140，長房設定

        -- 房間配額數量 + 額外房數量
        -- 已訂數量（需求狀態 = 已完成）
        -- 2019-03-11：已訂數 = 每日房間配置的已訂房數，不是需求“完成”的房數
        SELECT  d.wDate,
                h.wHotelRid,
                wAllotmentQty = SUM(IIF(ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL, ad.wAllotmentQty + ad.wExtraQty, 0)), -- 如果房間每日房間配置非空，房額類型也不能為空（如果值參@sDeptCd IS NULL， 就會導致每日配置不為空，房額類型為空，此時會取到其他部門的房額）
                wBookedQty = SUM(IIF(ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL, ad.wBookedQty, 0))
        INTO #vAllotmentHotel
        FROM #vDay d
        CROSS JOIN #vHotel h
        LEFT JOIN CRM.dbo.eAllotmentHotelDaily ad WITH(NOLOCK) ON ad.wRoomRid = h.wHotelRoomRid AND ad.wDate = d.wDate AND ad.wStatus = 'A'
        LEFT JOIN CRM.dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @pDept -- AND ag.wStatus = 'A' -- 歷史記錄，原來是有效的，用完后中止，此處不需要Check狀態
        GROUP BY d.wDate, h.wHotelRid;

        -- 待覆數量（需求狀態=處理中，部門狀態=CS確認，CS更正）
        -- 需求數量（需求狀態 = 處理中）
        ;WITH tHotel AS (
            SELECT wHotelRid
            FROM #vHotel 
            GROUP BY wHotelRid
        )

        SELECT d.wDate, 
                h.wHotelRid,
                wPendingQty = SUM(IIF(dr.wDeptStatus IN ('CS_RC', 'CS_RU', 'CS_RA', 'CS_AH', 'RC', 'CB','RA'), dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty, 0)),
                wUnCompletedQty = SUM(dr.wBigBedQty + dr.wTwinBedQty + dr.wSuiteRoom1Qty + dr.wSuiteRoom2Qty + dr.wSuiteRoom3Qty)
        INTO #vRequestHotel
        FROM #vDay d
        CROSS JOIN CRM.dbo.eDeptReqRoom r WITH(NOLOCK)
        INNER JOIN CRM.dbo.eDeptRespRoom dr WITH(NOLOCK) ON dr.wDeptReqRoomRid = r.RowID
        INNER JOIN tHotel h ON h.wHotelRid = dr.wHotelRid
        WHERE r.wStatus = 'A' AND dr.wStatus = 'A' AND dr.wRepStatus = 'P'
            AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
            AND (@pEventRID IS NULL OR @pEventRID = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
            AND (@pDept IS NULL OR @pDept = r.wRequestDepartment)
        GROUP BY d.wDate, h.wHotelRid
        OPTION (RECOMPILE);

        ;WITH tHotel AS (
            SELECT  wHotelRid, 
                    wHotelCd, 
                    wHotelName,
                    wHotelSeqNo
            FROM #vHotel 
            GROUP BY wHotelRid, wHotelCd, wHotelName, wHotelSeqNo
        )

        -- 房間數量
        INSERT INTO #vResult
        SELECT  wType            = 'Hotel',
                wDate            = d.wDate,
                RowID            = h.wHotelRid,
                wCode            = h.wHotelCd,
                wName            = h.wHotelName,
                wAllotmentQty    = ISNULL(SUM(ah.wAllotmentQty), 0),
                wBookedQty       = ISNULL(SUM(ah.wBookedQty), 0),
                wBalanceQty      = ISNULL(SUM(ah.wAllotmentQty), 0) - ISNULL(SUM(ah.wBookedQty), 0),
                wPendingQty      = ISNULL(SUM(rh.wPendingQty), 0),
                wUnCompletedQty  = ISNULL(SUM(rh.wUnCompletedQty), 0),
                wSeqNo           = h.wHotelSeqNo
        FROM #vDay d
        CROSS JOIN tHotel h
        LEFT JOIN #vAllotmentHotel ah ON ah.wDate = d.wDate AND ah.wHotelRid = h.wHotelRid
        LEFT JOIN #vRequestHotel rh ON rh.wDate = d.wDate AND rh.wHotelRid = h.wHotelRid
        GROUP BY d.wDate, h.wHotelRid, h.wHotelCd, h.wHotelName, h.wHotelSeqNo;
        
        ;WITH cteHotel AS (
            SELECT  wHotelRid, 
                    wHotelCd, 
                    wHotelName,
                    wHotelSeqNo
            FROM #vHotel 
            GROUP BY wHotelRid, wHotelCd, wHotelName, wHotelSeqNo
        )

        -- 所有酒店數量匯總（界面第一列房間類型要用到）
        INSERT INTO #vResult
        SELECT  wType            = 'Hotel',
                wDate            = '0001-01-01',
                RowID            = h.wHotelRid,
                wCode            = h.wHotelCd,
                wName            = h.wHotelName,
                wAllotmentQty    = SUM(r.wAllotmentQty),
                wBookedQty       = SUM(r.wBookedQty),
                wBalanceQty      = SUM(r.wAllotmentQty - r.wBookedQty),
                wPendingQty      = SUM(r.wPendingQty),
                wUnCompletedQty  = SUM(r.wUnCompletedQty),
                wSeqNo           = h.wHotelSeqNo
        FROM cteHotel h
        LEFT JOIN #vResult r ON r.RowID = h.wHotelRid AND r.wType = 'Hotel'
        GROUP BY h.wHotelRid, h.wHotelCd, h.wHotelName, h.wHotelSeqNo;

        -- 刪除沒有房間配額的房間類型
        DELETE FROM #vResult WHERE wDate = '0001-01-01' AND wAllotmentQty = 0 AND wType = 'Hotel';
        -- 刪除6天都沒有房間配額房間類型
        DELETE vr 
        FROM #vResult vr
        LEFT JOIN #vResult r ON r.RowID = vr.RowID AND r.wDate = '0001-01-01'  AND vr.wType = 'Hotel' AND r.wType = 'Hotel'
        WHERE r.RowID IS NULL AND vr.wType = 'Hotel';

        SELECT * FROM #vResult;

        IF OBJECT_ID('tempdb..#vDay') IS NOT NULL
            DROP TABLE #vDay;

        IF OBJECT_ID('tempdb..#vHotel') IS NOT NULL
            DROP TABLE #vHotel;

        IF OBJECT_ID('tempdb..#vAllotmentHotel') IS NOT NULL
            DROP TABLE #vAllotmentHotel;

        IF OBJECT_ID('tempdb..#vRequestHotel') IS NOT NULL
            DROP TABLE #vRequestHotel;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
