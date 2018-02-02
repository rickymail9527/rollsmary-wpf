CREATE PROCEDURE [spq].[GetDeptRoomRequestSummaryLst]
(
    @pDeptCd VARCHAR(20),
    @pRegionCd VARCHAR(20),
    @pHotelType VARCHAR(10),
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
    SET @pHotelType = NULLIF(@pHotelType, ''); -- NULL: 全部酒店  HA：有設房額  NA：沒設房額  LH：本館  EH：外館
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

    -- 部門、日期有設置房額的酒店（值為0等於沒設置有房額）
    SELECT 
        ah.wHotelRid
    INTO #tHasAllotmentHotel
    FROM dbo.eAllotmentHotel AS ah
    INNER JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
    INNER JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ahd.wAllotmentGroupRid AND ag.wDept = @pDeptCd
    WHERE ah.wStatus = 'A'
        AND (ah.wStartDate <= @pDate AND (ah.wEndDate IS NULL OR @pDate <= ah.wEndDate))
    GROUP BY ah.wHotelRid
    HAVING (CASE DATEPART(DW, @pDate)
                WHEN 1 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSunQty,0)))
                WHEN 2 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wMonQty,0)))
                WHEN 3 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wTueQty,0)))
                WHEN 4 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wWedQty,0)))
                WHEN 5 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wThuQty,0)))
                WHEN 6 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wFriQty,0)))
                WHEN 7 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSatQty,0)))
                ELSE 0 END
            ) > 0;

    WITH tHotel AS (
        SELECT
            wHotelRid = h.RowID,
            wHotelCd = h.wCode,
            wHotelName = h.wName,
            wRegionCd = h.wRegion
        FROM dbo.mHotel AS h
        LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = h.RowID
        WHERE h.wStatus = 'A'
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            )
            AND (@pHotelRid IS NULL OR @pHotelRid = h.RowID)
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
                                WHEN 1 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSunQty,0)))
                                WHEN 2 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wMonQty,0)))
                                WHEN 3 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wTueQty,0)))
                                WHEN 4 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wWedQty,0)))
                                WHEN 5 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wThuQty,0)))
                                WHEN 6 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wFriQty,0)))
                                WHEN 7 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSatQty,0)))
                                ELSE 0 END
        FROM dbo.mHotelRoom AS hr 
        INNER JOIN dbo.mHotel AS h ON h.RowID = hr.wHotelRid
        LEFT JOIN dbo.eAllotmentHotel AS ah ON ah.wHotelRid = hr.wHotelRid AND ah.wRoomRid = hr.RowID AND ah.wStatus = 'A'
        LEFT JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
        LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ahd.wAllotmentGroupRid AND @pDeptCd = ag.wDept
        WHERE hr.wStatus = 'A'
            AND (ah.wStartDate <= @pDate  AND (ah.wEndDate IS NULL OR @pDate <= ah.wEndDate))
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ahd.wAllotmentHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ahd.wAllotmentHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            );

        -- 所有酒店，需要房額總數
        SELECT @sRequestCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
        FROM dbo.eDeptRespRoom AS dr
        INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid
        WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C')
            AND ( dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            );

        -- 所有酒店，完成房額總數
        SELECT @sCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
        FROM dbo.eDeptRespRoom AS dr
        INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
        LEFT JOIN dbo.mHotel AS h ON h.RowID = dr.wHotelRid
        LEFT JOIN #tHasAllotmentHotel AS ah ON ah.wHotelRid = dr.wHotelRid
        WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
            AND (dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
            AND (@pRegionCd IS NULL OR @pRegionCd = h.wRegion)
            AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
            AND (@pHotelType IS NULL
              OR (@pHotelType = 'HA' AND ah.wHotelRid IS NOT NULL)
              OR (@pHotelType = 'NA' AND ah.wHotelRid IS NULL)
              OR (@pHotelType = 'LH' AND h.wIsBase = '1')
              OR (@pHotelType = 'EH' AND h.wIsBase <> '1')
            );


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
    SELECT
        wHotelRid = hr.wHotelRid,
        wRoomRid = hr.RowID,
        wRoomCd = hr.wCode,
        wRoomName = hr.wName,
        wAllotmentQty = CASE DATEPART(DW, @pDate)
                        WHEN 1 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSunQty,0)))
                        WHEN 2 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wMonQty,0)))
                        WHEN 3 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wTueQty,0)))
                        WHEN 4 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wWedQty,0)))
                        WHEN 5 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wThuQty,0)))
                        WHEN 6 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wFriQty,0)))
                        WHEN 7 THEN SUM(IIF(ag.RowID IS NULL, 0, ISNULL(ahd.wSatQty,0)))
                        ELSE 0 END
    INTO #tAllotmentHotel
    FROM dbo.mHotelRoom AS hr
    INNER JOIN #tHotel AS h ON h.wHotelRid = hr.wHotelRid AND hr.wStatus = 'A'
    LEFT JOIN dbo.eAllotmentHotel AS ah ON ah.wHotelRid = hr.wHotelRid AND ah.wRoomRid = hr.RowID AND ah.wStatus = 'A' AND (ah.wStartDate <= @pDate  AND (ah.wEndDate IS NULL OR @pDate <= ah.wEndDate))
    LEFT JOIN dbo.eAllotmentHotelDtl AS ahd ON ahd.wAllotmentHotelRid = ah.RowID
    LEFT JOIN dbo.mAllotmentGroup AS ag ON ag.RowID = ahd.wAllotmentGroupRid AND @pDeptCd = ag.wDept
	GROUP BY hr.wHotelRid, hr.RowID, hr.wCode, hr.wName;

    -- 需求數量
    SELECT
        dr.wHotelRid,
        dr.wRoomRid,
        wRequestCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
    INTO #tRequestHotel
    FROM dbo.eDeptRespRoom AS dr
    INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
    INNER JOIN #tHotel AS h ON h.wHotelRid = dr.wHotelRid
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus IN ('P', 'C')
        AND (dr.wStartDate <= @pDate AND @pDate < dr.wEndDate)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
    GROUP BY dr.wHotelRid, dr.wRoomRid;
    
    -- 完成數量
    SELECT 
        dr.wHotelRid,
        dr.wRoomRid,
        wCompleteCount = SUM(dr.wBigBedCount + dr.wTwinBedCount + dr.wSetRoomCount)
    INTO #tCompleteHotel
    FROM dbo.eDeptRespRoom AS dr
    INNER JOIN dbo.eDeptReqRoom AS r ON r.RowID = dr.wDeptReqRoomRid
    INNER JOIN #tHotel AS h ON h.wHotelRid = dr.wHotelRid
    WHERE dr.wStatus = 'A' AND r.wStatus = 'A' AND dr.wRepStatus = 'C'
        AND (dr.wStartDate <= @pDate  AND @pDate < dr.wEndDate)
        AND (@pDeptCd IS NULL OR @pDeptCd = r.wRequestDepartment)
    GROUP BY dr.wHotelRid, dr.wRoomRid;
   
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
    LEFT JOIN #tAllotmentHotel AS ta ON ta.wHotelRid = h.wHotelRid
    LEFT JOIN #tRequestHotel AS rh ON rh.wHotelRid = h.wHotelRid AND rh.wRoomRid = ta.wRoomRid AND rh.wRoomRid > 0
    LEFT JOIN #tCompleteHotel AS ch ON ch.wHotelRid = h.wHotelRid AND ch.wRoomRid = ta.wRoomRid AND ch.wRoomRid > 0

    -- 房間類型可以不選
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
        wRoomRid = 0,
        wRoomCd = '',
        wRoomName = '',
        wAllotmentQty = 0,
        rh.wRequestCount,
        ch.wCompleteCount
    FROM #tHotel AS h
    LEFT JOIN #tRequestHotel AS rh ON rh.wHotelRid = h.wHotelRid AND rh.wRoomRid <= 0
    LEFT JOIN #tCompleteHotel AS ch ON ch.wHotelRid = h.wHotelRid AND ch.wRoomRid <= 0
    WHERE rh.wHotelRid IS NOT NULL OR ch.wHotelRid IS NOT NULl

    SELECT * FROM #tResult;

    IF OBJECT_ID('tempdb..#tHotel') IS NOT NULL
        DROP TABLE #tHotel;

    IF OBJECT_ID('tempdb..#tAllotmentHotel') IS NOT NULL
        DROP TABLE #tAllotmentHotel;

    IF OBJECT_ID('tempdb..#tRequestHotel') IS NOT NULL
        DROP TABLE #tRequestHotel;

    IF OBJECT_ID('tempdb..#tCompleteHotel') IS NOT NULL
        DROP TABLE #tCompleteHotel;

    IF OBJECT_ID('tempdb..#tHasAllotmentHotel') IS NOT NULL
        DROP TABLE #tHasAllotmentHotel;

    IF OBJECT_ID('tempdb..#tResult') IS NOT NULL
        DROP TABLE #tResult;
END;