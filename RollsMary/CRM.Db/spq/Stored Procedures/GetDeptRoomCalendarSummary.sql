CREATE PROCEDURE [spq].[GetDeptRoomCalendarSummary]
(
    @pDeptCd VARCHAR(20),
    @pRegionCd VARCHAR(20),
    @pHotelType VARCHAR(10),
    @pHotelRid BIGINT,
    @pRoomRid BIGINT,
    @pStartDate DATE,
    @pEndDate DATE
)
AS
BEGIN
    SET NOCOUNT ON;

    -- dbml
    --DECLARE @tmpResult AS TABLE (
    --    wDate DATE,
    --    wAllotmentQty INT,
    --    wRequestCount INT,
    --    wCompleteCount INT
    --);

    --SELECT * FROM @tmpResult
    

    SET @pDeptCd = NULLIF(@pDeptCd, '');
    SET @pRegionCd = NULLIF(@pRegionCd, '');
    SET @pHotelType = NULLIF(@pHotelType, ''); -- NULL: 全部酒店  HA：有設房額  NA：沒設房額  LH：本館  EH：外館
    SET @pHotelRid = IIF(ISNULL(@pHotelRid, 0) <= 0 , NULL,  @pHotelRid);
    SET @pRoomRid = IIF(ISNULL(@pRoomRid, 0) <= 0 , NULL,  @pRoomRid);

    -- 把日期範圍轉換成每一天
    SELECT
        wDate = DATEADD(DAY, number, @pStartDate)
    INTO #tDay
    FROM master.dbo.spt_values
    WHERE type = 'P' AND DATEADD(DAY, number, @pStartDate) <= @pEndDate;
    
    -- 部門、日期有設置房額的酒店（值為0等於沒設置有房額）
    SELECT
        d.wDate,
        ah.wHotelRid
    INTO #tHasAllotmentHotel
    FROM #tDay AS d
    INNER JOIN dbo.eAllotmentHotel AS ah ON 1 = 1
    INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
    INNER JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ahd.wAllotmentGroupRid AND ag.wDept = @pDeptCd
    WHERE ah.wStatus = 'A'
        AND (ah.wStartDate <= d.wDate AND (ah.wEndDate IS NULL OR d.wDate <= ah.wEndDate))
    GROUP BY d.wDate, ah.wHotelRid
    HAVING (CASE DATEPART(DW, d.wDate)
                WHEN 1 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSunQty,0)))
                WHEN 2 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wMonQty,0)))
                WHEN 3 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wTueQty,0)))
                WHEN 4 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wWedQty,0)))
                WHEN 5 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wThuQty,0)))
                WHEN 6 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wFriQty,0)))
                WHEN 7 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSatQty,0)))
                ELSE 0 END
            ) > 0

    -- 所有酒店，所有房額總數
    SELECT
        d.wDate,
        wAllotmentQty = CASE DATEPART(DW, d.wDate)
                        WHEN 1 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSunQty,0)))
                        WHEN 2 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wMonQty,0)))
                        WHEN 3 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wTueQty,0)))
                        WHEN 4 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wWedQty,0)))
                        WHEN 5 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wThuQty,0)))
                        WHEN 6 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wFriQty,0)))
                        WHEN 7 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSatQty,0)))
                        ELSE 0 END
    INTO #tAllotmentHotel
    FROM #tDay AS d
    INNER JOIN dbo.mHotelRoom AS hr ON 1 = 1
    INNER JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid
    LEFT JOIN dbo.eAllotmentHotel AS ah ON ah.wHotelRid = hr.wHotelRid AND ah.wRoomRid = hr.RowID AND ah.wStatus = 'A' 
    LEFT JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
    LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ahd.wAllotmentGroupRid AND @pDeptCd = ag.wDept
    WHERE hr.wStatus = 'A'
        AND (ah.wStartDate <= d.wDate AND (ah.wEndDate IS NULL OR d.wDate <= ah.wEndDate))
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = hr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = hr.RowID)
        AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ahd.wAllotmentHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ahd.wAllotmentHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate;

    -- 所有酒店，需要房額總數
    SELECT
        d.wDate,
        wRequestCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
    INTO #tRequestHotel
    FROM #tDay AS d
    INNER JOIN dbo.eDeptRespRoom AS dr ON 1 = 1
    INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
    LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C' )
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = dr.wRoomRid)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        AND (@pHotelType IS NULL
            OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@pHotelType = 'LH' AND h.wIsBase = '1')
            OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate;

    -- 所有酒店，完成房額總數
    SELECT
        d.wDate,
        wCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
    INTO #tCompleteHotel
    FROM #tDay AS d
    LEFT JOIN dbo.eDeptRespRoom AS dr ON 1 = 1
    LEFT JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
    LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid AND ah.wDate = d.wDate
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
        AND (dr.wStartDate <= d.wDate AND d.wDate < dr.wEndDate)
        AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
        AND (@pRoomRid IS NULL OR @pRoomRid = dr.wRoomRid)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        AND (@pHotelType IS NULL
            OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
            OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
            OR (@pHotelType = 'LH' AND h.wIsBase = '1')
            OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
        )
    GROUP BY d.wDate

    SELECT
        wDate = d.wDate,
        wAllotmentQty = ISNULL(ah.wAllotmentQty , 0),
        wRequestCount = ISNULL(rh.wRequestCount, 0),
        wCompleteCount = ISNULL(ch.wCompleteCount, 0)
    FROM #tDay AS d
    LEFT JOIN #tAllotmentHotel AS ah ON ah.wDate = d.wDate
    LEFT JOIN #tRequestHotel AS rh ON rh.wDate = d.wDate
    LEFT JOIN #tCompleteHotel AS ch ON ch.wDate = d.wDate;

    IF OBJECT_ID('tempdb..#tDay') IS NOT NULL
        DROP TABLE #tDay;

    IF OBJECT_ID('tempdb..#tAllotmentHotel') IS NOT NULL
        DROP TABLE #tAllotmentHotel;

    IF OBJECT_ID('tempdb..#tRequestHotel') IS NOT NULL
        DROP TABLE #tRequestHotel;

    IF OBJECT_ID('tempdb..#tCompleteHotel') IS NOT NULL
        DROP TABLE #tCompleteHotel;

    IF OBJECT_ID('tempdb..#tHasAllotmentHotel') IS NOT NULL
        DROP TABLE #tHasAllotmentHotel;
END;