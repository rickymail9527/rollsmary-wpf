CREATE PROCEDURE [spq].[GetDeptRoomCalendarSummary]
(
    @pDeptCd VARCHAR(20),
    @pRegionCd VARCHAR(20),
    @pHotelRid BIGINT,
    @pStartDate DATE,
    @pEndDate DATE
)
AS
BEGIN
    SET NOCOUNT ON;

    /* dbml
    DECLARE @tmpResult AS TABLE (
        wDate DATE,
        wAllotmentQty INT,
        wRequestCount INT,
        wCompleteCount INT
    );

    SELECT * FROM @tmpResult
    */

    SET @pDeptCd = NULLIF(@pDeptCd, '');
    SET @pRegionCd = NULLIF(@pRegionCd, '');
    SET @pHotelRid = IIF(ISNULL(@pHotelRid, 0) <= 0 , NULL,  @pHotelRid);

    -- 把日期範圍轉換成每一天
    WITH tDay AS (
        SELECT
            wDate = DATEADD(DAY, number, @pStartDate)
        FROM master.dbo.spt_values
        WHERE type = 'P' AND DATEADD(DAY, number, @pStartDate) <= @pEndDate
    ),
    -- 所有酒店，所有房額總數
    tAllotmentHotel AS (
        SELECT
            d.wDate,
            wAllotmentQty = CASE DATEPART(DW, d.wDate)
                            WHEN 1 THEN SUM(ISNULL(ahd.wSunQty,0))
                            WHEN 2 THEN SUM(ISNULL(ahd.wMonQty,0))
                            WHEN 3 THEN SUM(ISNULL(ahd.wTueQty,0))
                            WHEN 4 THEN SUM(ISNULL(ahd.wWedQty,0))
                            WHEN 5 THEN SUM(ISNULL(ahd.wThuQty,0))
                            WHEN 6 THEN SUM(ISNULL(ahd.wFriQty,0))
                            WHEN 7 THEN SUM(ISNULL(ahd.wSatQty,0))
                            ELSE 0 END
        FROM tDay AS d
        LEFT JOIN dbo.mHotelRoom AS hr ON 1 = 1 AND hr.wStatus = 'A'
        LEFT JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid
        LEFT JOIN dbo.eAllotmentHotel AS ah ON ah.wHotelRid = hr.wHotelRid AND ah.wRoomRid = hr.RowID AND ah.wStatus = 'A' 
        LEFT JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
        WHERE (d.wDate >= ah.wStartDate AND (ah.wEndDate IS NULL OR d.wDate <= ah.wEndDate))
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = hr.wHotelRid)
            AND (@pDeptCd IS NULL OR @pDeptCd = ah.wDepartment OR ah.wDepartment = '0')
        GROUP BY d.wDate
    ),
    -- 所有酒店，需要房額總數
    tRequestHotel AS (
        SELECT
            d.wDate,
            wRequestCount = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM tDay AS d
        LEFT JOIN dbo.eDeptReqRoom AS dr ON 1 = 1
        LEFT JOIN dbo.mHotel AS h ON dr.wHotelRid = h.RowID
        WHERE d.wDate >= wStartDate AND d.wDate < wEndDate
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
            AND (@pDeptCd IS NULL OR @pDeptCd = dr.wRequestDepartment)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
        GROUP BY d.wDate
    ),
    -- 所有酒店，完成房額總數
    tCompleteHotel AS (
        SELECT
            d.wDate,
            wCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
        FROM tDay AS d
        LEFT JOIN dbo.eDeptRespRoom AS dr ON 1 = 1
        LEFT JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        WHERE dr.wRepStatus = 'C' AND d.wDate >= dr.wStartDate AND d.wDate < dr.wEndDate
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = dr.wHotelRid)
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
         GROUP BY d.wDate
    )

    SELECT
        wDate = d.wDate,
        wAllotmentQty = ISNULL(ah.wAllotmentQty , 0),
        wRequestCount = ISNULL(rh.wRequestCount, 0),
        wCompleteCount = ISNULL(ch.wCompleteCount, 0)
    FROM tDay AS d
    LEFT JOIN tAllotmentHotel AS ah ON ah.wDate = d.wDate
    LEFT JOIN tRequestHotel AS rh ON rh.wDate = d.wDate
    LEFT JOIN tCompleteHotel AS ch ON ch.wDate = d.wDate
END;