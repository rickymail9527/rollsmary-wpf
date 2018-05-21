CREATE PROCEDURE [spq].[GetDeptRoomCalendarSummary]
(
    @pFilterXML XML,
    @pLangCd VARCHAR(10) = 'zh-TW'
)
AS
BEGIN
    SET NOCOUNT ON;

    ------------------dbml---------------------
    --DECLARE @tResult AS TABLE (
    --    wDate DATE,
    --    wAllotmentQty INT,
    --    wRequestCount INT,
    --    wCompleteCount INT
    --);

    --SELECT * FROM @tResult
    ----------------End dbml-------------------

    DECLARE @sDeptCd VARCHAR(20);
    DECLARE @sRegionCd VARCHAR(20);
    DECLARE @sHotelType VARCHAR(10);
    DECLARE @sHotelRid BIGINT;
    DECLARE @sRoomRid BIGINT;
    DECLARE @sEventRid BIGINT;
    DECLARE @sStartDate DATE;
    DECLARE @sEndDate DATE;
    DECLARE @tDay TABLE ( wDate DATE PRIMARY KEY);

    IF @pFilterXML IS NOT NULL
    BEGIN
        SET @sDeptCd    = @pFilterXML.value('(Filter/@pDeptCd)[1]',    'VARCHAR(20)');
        SET @sRegionCd  = @pFilterXML.value('(Filter/@pRegionCd)[1]',  'VARCHAR(20)');
        SET @sHotelType = @pFilterXML.value('(Filter/@pHotelType)[1]', 'VARCHAR(10)');
        SET @sHotelRid  = @pFilterXML.value('(Filter/@pHotelRid)[1]',  'BIGINT');
        SET @sRoomRid   = @pFilterXML.value('(Filter/@pRoomRid)[1]',   'BIGINT');
        SET @sEventRid  = @pFilterXML.value('(Filter/@pEventRid)[1]',  'BIGINT');
        SET @sStartDate = @pFilterXML.value('(Filter/@pStartDate)[1]', 'DATE');
        SET @sEndDate   = @pFilterXML.value('(Filter/@pEndDate)[1]',   'DATE');
    END;

    SET @sDeptCd = NULLIF(@sDeptCd, '');
    SET @sRegionCd = NULLIF(@sRegionCd, '');
    SET @sHotelType = NULLIF(@sHotelType, ''); -- NULL: 全部酒店  HA：有設房額  NA：沒設房額  LH：本館  EH：外館
    SET @sHotelRid = IIF(@sHotelRid <= 0 , NULL,  @sHotelRid);
    SET @sRoomRid = IIF(@sRoomRid <= 0 , NULL,  @sRoomRid);
    SET @sEventRid = IIF(@sEventRid <= 0, NULL, @sEventRid);
    SET @pLangCd = ISNULL(NULLIF(@pLangCd, ''), 'zh-TW');

    -- 把日期範圍轉換成每一天
    INSERT INTO @tDay ( wDate )
    SELECT wDate = DATEADD(DAY, number, @sStartDate)
    FROM master.dbo.spt_values
    WHERE type = 'P' AND DATEADD(DAY, number, @sStartDate) <= @sEndDate;
    
    -- 部門、日期有設置房額的酒店（值為0等於沒設置有房額）
    SELECT
        d.wDate,
        hr.wHotelRid
    INTO #tHasAllotmentHotel
    FROM @tDay AS d
    INNER JOIN dbo.mHotelRoom AS hr ON 1 = 1
    INNER JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid AND hr.wStatus = 'A' 
    LEFT JOIN dbo.eAllotmentHotelDaily AS ad ON ad.wRoomRid = hr.RowID AND ad.wDate = d.wDate AND ad.wStatus = 'A'
    LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @sDeptCd AND ag.wStatus = 'A'
    WHERE (ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL))
    GROUP BY d.wDate, hr.wHotelRid
    HAVING SUM(ISNULL(ad.wAllotmentQty, 0)) > 0
    OPTION (RECOMPILE);

    -- 所有酒店，所有房額總數
    SELECT
        d.wDate,
        wAllotmentQty = SUM(ISNULL(ad.wAllotmentQty, 0))
    INTO #tAllotmentHotel
    FROM @tDay AS d
    INNER JOIN dbo.mHotelRoom AS hr ON 1 = 1
    INNER JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid AND hr.wStatus = 'A' 
    LEFT JOIN dbo.eAllotmentHotelDaily AS ad ON ad.wRoomRid = hr.RowID AND ad.wDate = d.wDate AND ad.wStatus = 'A'
    LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ad.wAllotmentGroupRid AND ag.wDept = @sDeptCd AND ag.wStatus = 'A'
    WHERE (ad.RowId IS NULL OR (ad.RowId IS NOT NULL AND ag.RowID IS NOT NULL))
        AND (@sRegionCd IS NULL OR @sRegionCd = h.wRegion)
        AND (@sHotelRid IS NULL OR @sHotelRid = hr.wHotelRid)
        AND (@sRoomRid IS NULL OR @sRoomRid = hr.RowID)
        AND (@sHotelType IS NULL
              OR (@sHotelType = 'HA' AND ad.RowId IS NOT NULL)
              OR (@sHotelType = 'NA' AND ad.RowId IS NULL)
              OR (@sHotelType = 'LH' AND h.wIsBase = '1')
              OR (@sHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    -- 所有酒店，需要房額總數
    SELECT
        d.wDate,
        wRequestCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
    INTO #tRequestHotel
    FROM @tDay AS d
    INNER JOIN dbo.eDeptRespRoom AS dr ON 1 = 1
    INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
    LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C' )
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@sEventRid IS NULL OR @sEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的需求總數
        AND (@sRegionCd IS NULL OR @sRegionCd = h.wRegion)
        AND (@sHotelRid IS NULL OR @sHotelRid = dr.wHotelRid)
        AND (@sRoomRid IS NULL OR @sRoomRid = dr.wRoomRid)
        AND (@sDeptCd IS NULL OR @sDeptCd = r.wRequestDepartment)
        AND (@sHotelType IS NULL
            OR (@sHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@sHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@sHotelType = 'LH' AND h.wIsBase = '1')
            OR (@sHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    -- 所有酒店，完成房額總數
    SELECT
        d.wDate,
        wCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
    INTO #tCompleteHotel
    FROM @tDay AS d
    LEFT JOIN dbo.eDeptRespRoom AS dr ON 1 = 1
    LEFT JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
    LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@sEventRid IS NULL OR @sEventRid = r.wEventRid) -- Filter特別事件，只計算特別事件當天的完成總數
        AND (@sRegionCd IS NULL OR @sRegionCd = h.wRegion)
        AND (@sHotelRid IS NULL OR @sHotelRid = dr.wHotelRid)
        AND (@sRoomRid IS NULL OR @sRoomRid = dr.wRoomRid)
        AND (@sDeptCd IS NULL OR @sDeptCd = r.wRequestDepartment)
        AND (@sHotelType IS NULL
            OR (@sHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@sHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@sHotelType = 'LH' AND h.wIsBase = '1')
            OR (@sHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate
    OPTION (RECOMPILE);

    SELECT
        wDate = d.wDate,
        wAllotmentQty = ISNULL(ah.wAllotmentQty , 0),
        wRequestCount = ISNULL(rh.wRequestCount, 0),
        wCompleteCount = ISNULL(ch.wCompleteCount, 0)
    FROM @tDay AS d
    LEFT JOIN #tAllotmentHotel AS ah ON ah.wDate = d.wDate
    LEFT JOIN #tRequestHotel AS rh ON rh.wDate = d.wDate
    LEFT JOIN #tCompleteHotel AS ch ON ch.wDate = d.wDate;

    IF OBJECT_ID('tempdb..#tAllotmentHotel') IS NOT NULL
        DROP TABLE #tAllotmentHotel;

    IF OBJECT_ID('tempdb..#tRequestHotel') IS NOT NULL
        DROP TABLE #tRequestHotel;

    IF OBJECT_ID('tempdb..#tCompleteHotel') IS NOT NULL
        DROP TABLE #tCompleteHotel;

    IF OBJECT_ID('tempdb..#tHasAllotmentHotel') IS NOT NULL
        DROP TABLE #tHasAllotmentHotel;
END;