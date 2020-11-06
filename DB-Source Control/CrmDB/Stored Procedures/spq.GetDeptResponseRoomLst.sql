SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
	
CREATE PROCEDURE [spq].[GetDeptResponseRoomLst]
    @pDeptReqRoomRid BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    -- dbml
    ------------------------------------------------
    --DECLARE @vResult TABLE (wValue XML);

    --SELECT * FROM @vResult;
    ------------------------------------------------

    DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

    SELECT  dr.RowID,
            dr.wDeptReqRoomRid,
            dr.wHotelRid,
            dr.wRoomRid,
            dr.wBookingRid,
            dr.wBigBedQty,
            dr.wTwinBedQty,
            dr.wSuiteRoom1Qty,
            dr.wSuiteRoom2Qty,
            dr.wSuiteRoom3Qty,
            dr.wDayOfStay,
            dr.wStartDate ,
            dr.wEndDate,
            dr.wStatus,
            dr.wRepStatus,
            dr.wRemark,
            dr.wTotalAmount,
            dr.wIsApproved,
            dr.wDeptStatus,
            dr.wCrtDt,
            dr.wCrtBy,
            dr.wUpdDt,
            dr.wUpdBy,
            dr.wGUID,
            dr.wIsExtRoom,
            wHotelRefNo = eb.wRefNo,
            wHotelName = h.wName,
            wRoomName = hr.wName,
            wRegionCd = h.wRegion,
            wEventType = CASE WHEN me.RowID IS NOT NULL AND @sNow <= me.wEndDate AND req.wCrtDt < me.wBookingEndDate AND NOT (me.wStartDate >= dr.wEndDate OR me.wEndDate < dr.wStartDate)  THEN 'PRIORITY' -- 優先
                              WHEN me.RowID IS NOT NULL AND @sNow <= me.wEndDate AND req.wCrtDt > me.wBookingEndDate AND NOT (me.wStartDate >= dr.wEndDate OR me.wEndDate < dr.wStartDate)  THEN 'HOLIDAY' -- 節日
                              ELSE '' END
    INTO #vResult
    FROM dbo.eDeptRespRoom dr WITH(NOLOCK)
    INNER JOIN dbo.eDeptReqRoom req WITH(NOLOCK) ON req.RowID = dr.wDeptReqRoomRid
    LEFT JOIN dbo.mHotel h WITH(NOLOCK) ON dr.wHotelRid = h.RowID 
    LEFT JOIN dbo.mHotelRoom hr WITH(NOLOCK) ON dr.wRoomRid = hr.RowID
    LEFT JOIN dbo.eBooking eb WITH(NOLOCK) ON eb.RowID = dr.wBookingRid
    LEFT JOIN dbo.mEvent me WITH(NOLOCK) ON me.RowID = req.wEventRid AND me.wStatus = 'A'
    WHERE dr.wStatus = 'A'
        AND @pDeptReqRoomRid = dr.wDeptReqRoomRid;
    
    -- 2019-02-25：OP#25033，房價要在簡選時顯示最UPDATE的房價(CS確定後不可再UPDATE)
    ----------------------------------------------------------------------------------------------------------------------
    DECLARE @sRecCount      INT ,
            @sRuningIndex   INT,
            @pRowID         BIGINT,
            @pRoomRID       BIGINT,
            @pStartDate     DATE,
            @pEndDate       DATE,
            @sPerRoomAmount NUMERIC(18, 4);

    -- 入住記錄
    DECLARE @vDeptReqRoomCheckIn_DataSet TABLE (
        wDeptRespRoomRID    BIGINT,
        wBookDate           DATE,
        wCurrCode           VARCHAR(10),
        wCost               NUMERIC(18, 4),
        wPrice              NUMERIC(18, 4),
        wBreakfastPrice     NUMERIC(18, 4),
        wExtraBedPrice      NUMERIC(8, 4)
    );

    CREATE TABLE #vDeptRespRoom(
        RowNum          INT, 
        RowID           BIGINT, 
        wTotalRoomQty   INT, 
        wTotalAmount    NUMERIC(18, 4)
    );
    
    CREATE TABLE #vHotelRoomDaily(
        wRoomRid        BIGINT, 
        wDate           DATE, 
        wCurrCode       VARCHAR(6), 
        wRoomCost       NUMERIC(18, 4), 
        wRoomPrice      NUMERIC(18, 4), 
        wBreakfastPrice NUMERIC(18, 4), 
        wExtraBedPrice  NUMERIC(18, 4)
    );

    INSERT INTO #vDeptRespRoom(RowNum, RowID, wTotalRoomQty)
    SELECT RowNum = ROW_NUMBER() OVER (ORDER BY RowID),
           RowID, 
           wTotalRoomQty = wBigBedQty + wTwinBedQty +  wSuiteRoom1Qty + wSuiteRoom2Qty + wSuiteRoom3Qty 
    FROM #vResult 
    WHERE wRoomRid > 0
        AND wRepStatus IN ('NEW', 'P'); -- 只需要计算新增、处理中，有房间类型的最Update房价
    
    SET @sRuningIndex = 1;
    SET @sRecCount = (SELECT COUNT(1) FROM #vDeptRespRoom);
    
    WHILE @sRuningIndex <= @sRecCount
    BEGIN
        DELETE FROM #vHotelRoomDaily;

        SELECT  @pRowID     = r.RowID,
                @pRoomRid   = r.wRoomRid,
                @pStartDate = r.wStartDate,
                @pEndDate   = r.wEndDate
        FROM #vDeptRespRoom drr
        INNER JOIN #vResult r ON r.RowID = drr.RowID
        WHERE RowNum = @sRuningIndex;

        INSERT INTO #vHotelRoomDaily EXEC spq.GetDeptReqRoomHotelDailyLst @pRoomRid, @pStartDate, @pEndDate;
        
        SET @sPerRoomAmount = (SELECT SUM(wRoomPrice + wBreakfastPrice) FROM #vHotelRoomDaily); -- 一個房間總價格

        UPDATE #vDeptRespRoom SET wTotalAmount = ISNULL(@sPerRoomAmount, 0) * ISNULL(wTotalRoomQty, 0) WHERE RowNum = @sRuningIndex;

        INSERT INTO @vDeptReqRoomCheckIn_DataSet (
            wDeptRespRoomRID,
            wBookDate,
            wCurrCode,
            wCost,
            wPrice,
            wBreakfastPrice,
            wExtraBedPrice
        )
        SELECT  wDeptRespRoomRID    = @pRowID,
                wBookDate           = wDate,
                wCurrCode           = wCurrCode,
                wCost               = wRoomCost,
                wPrice              = wRoomPrice,
                wBreakfastPrice     = wBreakfastPrice,
                wExtraBedPrice      = wExtraBedPrice
        FROM #vHotelRoomDaily;

        SET @sRuningIndex = @sRuningIndex + 1;
    END;

    UPDATE r
    SET r.wTotalAmount = drr.wTotalAmount
    FROM #vResult r
    INNER JOIN #vDeptRespRoom drr ON drr.RowID = r.RowID;

    -- 非新增、处理中的历史房价
    INSERT INTO @vDeptReqRoomCheckIn_DataSet (
        wDeptRespRoomRID,
        wBookDate,
        wCurrCode,
        wCost,
        wPrice,
        wBreakfastPrice,
        wExtraBedPrice
    )
    SELECT  ci.wDeptRespRoomRID,
            ci.wBookDate,
            ci.wCurrCode,
            ci.wCost,
            ci.wPrice,
            ci.wBreakfastPrice,
            ci.wExtraBedPrice 
    FROM dbo.eDeptReqRoomCheckIn ci WITH(NOLOCK)
    INNER JOIN #vResult r ON r.RowID = ci.wDeptRespRoomRID
    WHERE ci.wStatus = 'A'
        AND r.wRepStatus NOT IN ('NEW', 'P');
    ----------------------------------------------------------------------------------------------------------------------
    
    DECLARE @vResultXML XML;

    SET @vResultXML = (
        SELECT  r.*,
                (SELECT * FROM @vDeptReqRoomCheckIn_DataSet ci WHERE ci.wDeptRespRoomRID = r.RowID FOR XML RAW('CheckIn'), ROOT('CheckInLst'), TYPE)
        FROM #vResult r
        ORDER BY wCrtDt DESC
        FOR XML RAW('Record'), ROOT('DataSet')
    );

    SELECT wValue = @vResultXML;

    IF OBJECT_ID('tempdb..#vDeptRespRoom') IS NOT NULL
        DROP TABLE #vDeptRespRoom;

    IF OBJECT_ID('tempdb..#vHotelRoomDaily') IS NOT NULL
        DROP TABLE #vHotelRoomDaily;

    IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
        DROP TABLE #vResult;
END;
GO
