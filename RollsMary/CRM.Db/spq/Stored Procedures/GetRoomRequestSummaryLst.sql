CREATE PROCEDURE [spq].[GetRoomRequestSummaryLst]
(
    @pDeptCd VARCHAR(20),
    @pRegionCd VARCHAR(20),
    @pHotelRid BIGINT,
    @pDate DATE,
    @pPageSize INT,
    @pPageNum INT
)
AS
BEGIN  
	SET NOCOUNT ON;

    -- dbml
    /*
    DECLARE @tmpResult AS TABLE (
        wHotelRid BIGINT,
        wHotelCd VARCHAR(20),
        wHotelName NVARCHAR(100),
        wRegionCd VARCHAR(20),
        wRecordCount INT,
        wRoomRid BIGINT,
        wRoomCd VARCHAR(30),
        wRoomName NVARCHAR(100),
        wAllotmentQty INT,
        wRequestCount INT,
        wCompleteCount INT
    );

    SELECT * FROM @tmpResult
    */

    SET @pDeptCd = NULLIF(@pDeptCd, '');
    SET @pRegionCd = NULLIF(@pRegionCd, '');
    SET @pDate = ISNULL(@pDate, CAST(GETDATE() AS DATE));
    SET @pHotelRid = IIF(ISNULL(@pHotelRid, 0) <= 0 , NULL,  @pHotelRid);
    SET @pPageSize = IIF(ISNULL(@pPageSize, 0) <= 0, 20, @pPageSize );
    SET @pPageNum = IIF(ISNULL(@pPageNum, 0) <= 0, 1, @pPageNum);

    CREATE TABLE #tResult (
        wHotelRid BIGINT,
        wHotelCd VARCHAR(20),
        wHotelName NVARCHAR(100),
        wRegionCd VARCHAR(20),
        wRecordCount INT,
        wRoomRid BIGINT,
        wRoomCd VARCHAR(30),
        wRoomName NVARCHAR(100),
        wAllotmentQty INT,
        wRequestCount INT,
        wCompleteCount INT
    );

    WITH tHotel AS (
        SELECT
            wHotelRid = RowID,
            wHotelCd = wCode,
            wHotelName = wName,
            wRegionCd = wRegion
        FROM dbo.mHotel
        WHERE wStatus = 'A'
            AND (@pHotelRid IS NULL OR @pHotelRid = RowID)
            AND (@pRegionCd IS NULL OR @pRegionCd = wRegion)
    ),
    tCount AS (
        SELECT wRecordCount = COUNT(1) FROM tHotel
    )

    SELECT
        wHotelRid,
        wHotelCd,
        wHotelName,
        wRegionCd,
        wRecordCount
    INTO #tHotel
    FROM tHotel, tCount
    ORDER BY wHotelRid
    OFFSET @pPageSize * ( @pPageNum - 1 ) ROWS
	FETCH NEXT @pPageSize ROWS ONLY;

    -- 如果沒有指定酒店，返回【全部酒店】的Record， 此句要放在#tHotel之後（要取記錄數量）
    IF(@pHotelRid IS NULL)
    BEGIN
        DECLARE @sRecordCount INT;
        DECLARE @sAllotmentQty INT;
        DECLARE @sRequestCount INT;
        DECLARE @sCompleteCount INT;

        -- 酒店總數
        SELECT TOP(1) @sRecordCount = wRecordCount FROM #tHotel;

        -- 所有酒店，所有房額總數
        SELECT @sAllotmentQty = CASE DATEPART(DW, @pDate)
                            WHEN 1 THEN SUM(ISNULL(ahd.wSunQty,0))
                            WHEN 2 THEN SUM(ISNULL(ahd.wMonQty,0))
                            WHEN 3 THEN SUM(ISNULL(ahd.wTueQty,0))
                            WHEN 4 THEN SUM(ISNULL(ahd.wWedQty,0))
                            WHEN 5 THEN SUM(ISNULL(ahd.wThuQty,0))
                            WHEN 6 THEN SUM(ISNULL(ahd.wFriQty,0))
                            WHEN 7 THEN SUM(ISNULL(ahd.wSatQty,0))
                            ELSE 0 END
        FROM dbo.mHotel AS h
        LEFT JOIN dbo.mHotelRoom AS hr ON hr.wHotelRid = h.RowID
        LEFT JOIN dbo.eAllotmentHotel AS ah ON ah.wHotelRid = hr.wHotelRid AND ah.wRoomRid = hr.RowID AND ah.wStatus = 'A' AND (@pDate >= ah.wStartDate AND (ah.wEndDate IS NULL OR @pDate <= ah.wEndDate))
        LEFT JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
        WHERE hr.wStatus = 'A'
            AND (@pDeptCd IS NULL OR @pDeptCd = ah.wDepartment OR ah.wDepartment = '0')
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)

        -- 所有酒店，需要房額總數
        SELECT @sRequestCount = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptReqRoom AS dr
        LEFT JOIN dbo.mHotel AS h ON dr.wHotelRid = h.RowID
        WHERE @pDate >= wStartDate AND @pDate < wEndDate
            AND (@pDeptCd IS NULL OR @pDeptCd = dr.wRequestDepartment)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)

        -- 所有酒店，完成房額總數
        SELECT @sCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
        FROM dbo.eDeptRespRoom AS dr
        INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        WHERE dr.wRepStatus = 'C' AND @pDate >= dr.wStartDate AND @pDate < dr.wEndDate
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)


        INSERT INTO #tResult (
            wHotelRid,
            wHotelCd,
            wHotelName,
            wRegionCd,
            wRecordCount,
            wRoomRid,
            wRoomCd,
            wRoomName,
            wAllotmentQty,
            wRequestCount,
            wCompleteCount
       )
       SELECT
            wHotelRid = -1,
            wHotelCd = '',
            wHotelName = N'全部酒店',
            wRegionCd = '',
            wRecordCount = @sRecordCount,
            wRoomRid = -1,
            wRoomCd = '',
            wRoomName = N'',
            wAllotmentQty = @sAllotmentQty,
            wRequestCount = @sRequestCount,
            wCompleteCount = @sCompleteCount;
    END;

    -- 房間總配額數量（區分房型，不區分房客名稱）
    WITH tAllotmentHotel AS (
        SELECT
            wHotelRid = h.wHotelRid,
            wRoomRid = hr.RowID,
            wRoomCd = hr.wCode,
            wRoomName = hr.wName,
            wAllotmentQty = CASE DATEPART(DW, @pDate)
                            WHEN 1 THEN SUM(ISNULL(ahd.wSunQty,0))
                            WHEN 2 THEN SUM(ISNULL(ahd.wMonQty,0))
                            WHEN 3 THEN SUM(ISNULL(ahd.wTueQty,0))
                            WHEN 4 THEN SUM(ISNULL(ahd.wWedQty,0))
                            WHEN 5 THEN SUM(ISNULL(ahd.wThuQty,0))
                            WHEN 6 THEN SUM(ISNULL(ahd.wFriQty,0))
                            WHEN 7 THEN SUM(ISNULL(ahd.wSatQty,0))
                            ELSE 0 END
            FROM #tHotel AS h
            LEFT JOIN dbo.mHotelRoom AS hr ON hr.wHotelRid = h.wHotelRid AND hr.wStatus = 'A'
            LEFT JOIN dbo.eAllotmentHotel AS ah ON ah.wHotelRid = hr.wHotelRid AND ah.wRoomRid = hr.RowID AND (@pDate >= ah.wStartDate AND (ah.wEndDate IS NULL OR @pDate <= ah.wEndDate)) AND ah.wStatus = 'A'
            LEFT JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
            WHERE (@pDeptCd IS NULL OR @pDeptCd = ah.wDepartment OR ah.wDepartment = '0')
	        GROUP BY h.wHotelRid, hr.RowID, hr.wCode, hr.wName
    ),
    -- 需求數量
    tRequestHotel AS (
        SELECT
            dr.wHotelRid,
            dr.wRoomRid,
            wRequestCount = SUM(wBigBedCount + wTwinBedCount + wSetRoomCount)
        FROM dbo.eDeptReqRoom AS dr
        INNER JOIN #tHotel AS h ON h.wHotelRid = dr.wHotelRid
        WHERE @pDate >= wStartDate AND @pDate < wEndDate
            AND (@pDeptCd IS NULL OR @pDeptCd = dr.wRequestDepartment)
        GROUP BY dr.wHotelRid, dr.wRoomRid
    ),
    -- 完成數量
    tCompleteHotel AS (
        SELECT 
            dr.wHotelRid,
            dr.wRoomRid,
            wCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
        FROM dbo.eDeptRespRoom AS dr
        INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
        INNER JOIN #tHotel AS h ON h.wHotelRid = dr.wHotelRid
        WHERE dr.wRepStatus = 'C' AND @pDate >= dr.wStartDate AND @pDate < dr.wEndDate
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
        GROUP BY dr.wHotelRid, dr.wRoomRid
    )
   
   INSERT INTO #tResult (
        wHotelRid,
        wHotelCd,
        wHotelName,
        wRegionCd,
        wRecordCount,
        wRoomRid,
        wRoomCd,
        wRoomName,
        wAllotmentQty,
        wRequestCount,
        wCompleteCount
   )
    SELECT
        h.wHotelRid,
        h.wHotelCd,
        h.wHotelName,
        h.wRegionCd,
        h.wRecordCount,
        ta.wRoomRid,
        ta.wRoomCd,
        ta.wRoomName,
        ta.wAllotmentQty,
        rh.wRequestCount,
        ch.wCompleteCount
    FROM #tHotel AS h
    LEFT JOIN tAllotmentHotel AS ta ON ta.wHotelRid = h.wHotelRid
    LEFT JOIN tRequestHotel AS rh ON rh.wHotelRid = ta.wHotelRid AND rh.wRoomRid = ta.wRoomRid
    LEFT JOIN tCompleteHotel AS ch ON ch.wHotelRid = ta.wHotelRid AND ch.wRoomRid = ta.wRoomRid;

    SELECT * FROM #tResult;

    IF OBJECT_ID('tempdb..#tHotel') IS NOT NULL BEGIN
		DROP TABLE #tHotel;
	END;

    IF OBJECT_ID('tempdb..#tResult') IS NOT NULL BEGIN
		DROP TABLE #tResult;
	END;
END;