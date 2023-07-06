SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNTrip_SearchAvailableHotelRoom]
    @pXML       XML,
    @pErrCode   INT OUTPUT,
    @pErrMsg    NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        --------------------------------------------------------
        --DECLARE @vResult TABLE (wValue XML);

        --SELECT * FROM @vResult;
        --------------------------------------------------------

        DECLARE @pAdultCount    INT,    -- 入住人数，NOT NULL
                @pRoomCount     INT,    -- 房间数量，NOT NULL
                @pCheckInDate   DATE,   -- 入住日期，NOT NULL
                @pCheckOutDate  DATE,   -- 退房日期，NOT NULL
                @pRegion        VARCHAR(30), -- 地区，NOT NULL
                @pHotelRid      BIGINT; -- 酒店，NULL（如果有值就只判斷該酒店）

        SELECT  @pAdultCount    = T.tmp.value('@pAdultCount',           'INT'),
                @pRoomCount     = T.tmp.value('@pRoomCount',            'INT'),
                @pCheckInDate   = NULLIF(T.tmp.value('@pCheckInDate',   'VARCHAR(10)'), ''),
                @pCheckOutDate  = NULLIF(T.tmp.value('@pCheckOutDate',  'VARCHAR(10)'), ''),
                @pRegion        = T.tmp.value('@pRegion',               'VARCHAR(30)'),
                @pHotelRid      = T.tmp.value('@pHotelRid',             'BIGINT')
        FROM @pXML.nodes('Filter')  T(tmp);

        SET @pAdultCount    = IIF(@pAdultCount <= 0, NULL, @pAdultCount);
        SET @pRoomCount     = IIF(@pRoomCount <= 0, NULL, @pRoomCount);
        SET @pCheckInDate   = NULLIF(@pCheckInDate, '0001-01-01');
        SET @pCheckOutDate  = NULLIF(@pCheckOutDate, '0001-01-01');
        SET @pRegion        = NULLIF(@pRegion, '');
        SET @pHotelRid      = IIF(@pHotelRid <= 0, NULL, @pHotelRid);
        SET @pRegion        = IIF(@pHotelRid > 0, NULL, @pRegion); -- 如果HotelRid大于0，地区条件无效

        SET @pErrMsg = '';
        SET @pErrCode = 0;

        -- Checking
        ---------------------------------------------------------------------------
        IF @pErrMsg = '' AND @pAdultCount IS NULL
            SET @pErrMsg = N'adultCount is invalid';

        IF @pErrMsg = '' AND @pRoomCount IS NULL
            SET @pErrMsg = N'roomCout is invalid';

        IF @pErrMsg = '' AND (@pCheckInDate IS NULL OR @pCheckOutDate IS NULL OR @pCheckInDate >= @pCheckOutDate)
            SET @pErrMsg = N'checkInDate Or checkOutDate is invalid';

        IF @pErrMsg = '' AND (@pRegion IS NULL AND @pHotelRid IS NULL)
            SET @pErrMsg = N'region is invalid';
        
        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END
        ---------------------------------------------------------------------------

        -- 把日期範圍轉換成每一天
        ---------------------------------------------------------------------------
        DECLARE @sDay INT; -- 入住天數
        CREATE TABLE #vDay(wDate DATE PRIMARY KEY)

        SET @sDay = DATEDIFF(DAY, @pCheckInDate, @pCheckOutDate);
        INSERT INTO #vDay ( wDate )
        SELECT wDate = DATEADD(DAY, number, @pCheckInDate)
        FROM master.dbo.spt_values WITH(NOLOCK)
        WHERE [type] = 'P' AND number < @sDay;
        ---------------------------------------------------------------------------
            
        -- 指定地區酒店
        ---------------------------------------------------------------------------
        CREATE TABLE #vHotelResult ( 
            RowID BIGINT PRIMARY KEY, 
            wDebitServiceCounter BIGINT 
        );

        INSERT INTO #vHotelResult (RowID, wDebitServiceCounter)
        SELECT  RowID, 
                wDebitServiceCounter 
        FROM CRM.dbo.mHotel h WITH(NOLOCK)
        WHERE h.wStatus = 'A'
            AND h.wIsBase = '1'     -- 只需要出本馆酒店
            AND h.wIsSunTrip = 'Y'  -- 只需要出SunTrip部份的本館酒店（外館不管）
            AND (@pRegion IS NULL OR @pRegion = h.wRegion)
            AND (@pHotelRid IS NULL OR @pHotelRid = h.RowID); -- 地区、酒店二选一
        ---------------------------------------------------------------------------
            
        -- 房間類型
        ---------------------------------------------------------------------------
        CREATE TABLE #vRoomResult (
            RowID BIGINT PRIMARY KEY,
            wHotelRid BIGINT,
            wMaxPeopleQty INT
        );

        INSERT INTO #vRoomResult ( RowID, wHotelRid, wMaxPeopleQty )
        SELECT  hr.RowID,
                hr.wHotelRid,
                hr.wMaxPeopleQty
        FROM CRM.dbo.mHotelRoom hr WITH(NOLOCK)
        INNER JOIN #vHotelResult h ON h.RowID = hr.wHotelRid
        WHERE hr.wStatus = 'A'
            AND hr.wIsSunTrip = 'Y'; -- 只需要出SunTrip部份的房間類型
        ---------------------------------------------------------------------------
            
        -- 房間配額
        -- 哪些酒店，哪些日期滿足條件
        ---------------------------------------------------------------------------
        CREATE TABLE #vDailyResult(
            wDate               DATE, 
            wHotelRid           BIGINT, 
            wRoomRid            BIGINT, 
            wAllotmentGroupRid  BIGINT, 
            wRoomLeft           INT, 
            PRIMARY KEY(wDate, wHotelRid, wRoomRid, wAllotmentGroupRid)
        );

        INSERT INTO #vDailyResult(wDate, wHotelRid, wRoomRid, wAllotmentGroupRid, wRoomLeft)
        SELECT d.wDate,
                wHotelRid = h.RowID,
                wRoomRid = hr.RowID, 
                wAllotmentGroupRid = ag.RowID,
                wRoomLeft = SUM(ad.wAllotmentQty + ad.wExtraQty - ad.wBookedQty)
        FROM #vDay d
        INNER JOIN CRM.dbo.eAllotmentHotelDaily ad WITH(NOLOCK) ON ad.wDate = d.wDate AND ad.wStatus = 'A'
        INNER JOIN CRM.dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wStatus = 'A'
        INNER JOIN CRM.dbo.mAllotmentGroupDtl agd WITH(NOLOCK) ON agd.wAllotmentGroupRid = ag.RowID AND ag.wStatus = 'A'
        INNER JOIN #vRoomResult hr WITH(NOLOCK) ON hr.RowID = ad.wRoomRid 
        INNER JOIN #vHotelResult h ON h.RowID = hr.wHotelRid AND h.wDebitServiceCounter = agd.wCounterRid
        WHERE ag.wDept = 'ROOM'   -- 只需要[服務部]房額
            -- AND hr.wMaxPeopleQty >= @pAdultCount -- 入住人數不得超過房間預設最大入住數量 (209-10-15，拿掉這個條件)
        GROUP BY d.wDate, h.RowID, hr.RowID, ag.RowID
        HAVING SUM(ad.wAllotmentQty + ad.wExtraQty - ad.wBookedQty) >= @pRoomCount
        OPTION(RECOMPILE);
        ---------------------------------------------------------------------------
            
        -- 檢查酒店是否每天都可以提供指定數量的房間（必須@pCheckInDate, @pCheckOutDate期間，每天都滿足條件，如果中間有一天或幾天不能滿足條件，則不返回此酒店）
        -- 如果每天都可以提供房間，那麼按酒店分組排序的RowNum應該會等於DATEDIFF(DAY, @pCheckInDate, @pCheckOutDate)
        ---------------------------------------------------------------------------
        --CREATE TABLE #vAvaliableHotelRoomResult ( wHotelRid BIGINT, wRoomRid BIGINT, PRIMARY KEY(wHotelRid, wRoomRid) );

        --INSERT INTO #vAvaliableHotelRoomResult ( wHotelRid, wRoomRid )
        --SELECT  tmp.wHotelRid, 
        --        tmp.wRoomRid
        --FROM (
        --    SELECT RowNum = ROW_NUMBER() OVER (PARTITION BY wHotelRid, wRoomRid, wAllotmentGroupRid ORDER BY wDate),
        --            wDate,
        --            wHotelRid,
        --            wRoomRid,
        --            wAllotmentGroupRid
        --    FROM #vDailyResult
        --) tmp 
        --WHERE tmp.RowNum = @sDay -- 只需要取最後一天的酒店RowID（1 ~ N-1 的RowID是一樣的），這樣會自動去掉那些不滿足@pCheckInDate, @pCheckOutDate條件的酒店（如果中間有一天或幾天不能滿足條件，那麼RowNum就會小於入住天數@sDay）
        --GROUP BY tmp.wHotelRid, tmp.wRoomRid;
        ---------------------------------------------------------------------------

        -- 2019-12-05: OP#35650
        ---------------------------------------------------------------------------
        CREATE TABLE #vAvaliableHotelRoomResult ( 
            wHotelRid   BIGINT, 
            wRoomRid    BIGINT, 
            wDate       DATE, 
            PRIMARY KEY(wHotelRid, wRoomRid, wDate)
        );

        INSERT INTO #vAvaliableHotelRoomResult ( 
            wHotelRid, 
            wRoomRid, 
            wDate 
        )
        SELECT  wHotelRid, 
                wRoomRid, 
                wDate
        FROM #vDailyResult
        GROUP BY wHotelRid, wRoomRid, wDate;
        ---------------------------------------------------------------------------

        SELECT wValue = (
            SELECT  h.RowID,
                    (   SELECT hr.RowID, d.wDate, wIsEnabled = IIF(r.wRoomRid IS NULL, 'N', 'Y') 
                        FROM #vRoomResult hr
                        CROSS JOIN #vDay d
                        LEFT JOIN #vAvaliableHotelRoomResult r ON r.wHotelRid = hr.wHotelRid AND r.wRoomRid = hr.RowID AND r.wDate = d.wDate
                        WHERE hr.wHotelRid = h.RowID
                        FOR XML RAW('Room'), ROOT('RoomLst'), TYPE)
            FROM #vHotelResult h
            INNER JOIN #vRoomResult rr ON rr.wHotelRid = h.RowID
            GROUP BY h.RowID
            FOR XML RAW('Hotel'), ROOT('HotelLst')
        );
        
        IF OBJECT_ID('tempdb..#vDay') IS NOT NULL
            DROP TABLE #vDay;

        IF OBJECT_ID('tempdb..#vHotelResult') IS NOT NULL
            DROP TABLE #vHotelResult;

        IF OBJECT_ID('tempdb..#vRoomResult') IS NOT NULL
            DROP TABLE #vRoomResult;

        IF OBJECT_ID('tempdb..#vDailyResult') IS NOT NULL
            DROP TABLE #vDailyResult;

        IF OBJECT_ID('tempdb..#vAvaliableHotelRoomResult') IS NOT NULL
            DROP TABLE #vAvaliableHotelRoomResult;
    END
GO
