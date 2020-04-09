SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [apiGet].[SUNTrip_GetAvailableRoomsAndPrice]
    @pHotelRid      BIGINT,
    @pRoomRid       BIGINT,
    @pRoomCount     INT,
    @pAdultCount    INT,
    @pCheckInDate   DATE,
    @pCheckOutDate  DATE,
    @pErrCode       INT OUTPUT,
    @pErrMsg        NVARCHAR(200) OUTPUT
AS
    BEGIN
        SET NOCOUNT ON;

        -- dbml
        ----------------------------------------------------
        --DECLARE @vResult TABLE(
        --    RowNum               INT            NOT NULL,
        --    wHotelRid            BIGINT         NOT NULL,
        --    wHotelRoomRid        BIGINT         NOT NULL,
        --    wAllotmentGroupRid   BIGINT         NOT NULL,
        --    wRoomCName           NVARCHAR(200)  NOT NULL,
        --    wRoomEName           VARCHAR(100)   NOT NULL,
        --    wDate                DATE           NOT NULL,
        --    wCurrCode            VARCHAR(30)    NOT NULL,
        --    wRoomLeft            INT            NOT NULL,
        --    wRoomPrice           NUMERIC(18,4)  NOT NULL,
        --    wRoomCost            NUMERIC(18,4)  NOT NULL,
        --    wBreakfastPrice      NUMERIC(18,4)  NOT NULL,
        --    wExtraBedPrice       NUMERIC(18,4)  NOT NULL,
        --    wCanExtBedType       CHAR(1)        NOT NULL,
        --    wBreakfastType       VARCHAR(50)    NOT NULL,
        --    wCheckInDate         DATE           NOT NULL,
        --    wCheckOutDate        DATE           NOT NULL
        --);

        --SELECT * FROM @vResult;
        ----------------------------------------------------

        DECLARE @sNow DATETIME2(7) = dbo.fnUTC8Now();

        SET @pErrCode = 0;
        SET @pErrMsg = '';

        SET @pHotelRid      = IIF(@pHotelRid <= 0, NULL, @pHotelRid);
        SET @pRoomRid       = IIF(@pRoomRid <= 0, NULL, @pRoomRid);
        SET @pRoomCount     = IIF(@pRoomCount <= 0, NULL, @pRoomCount);
        SET @pAdultCount    = IIF(@pAdultCount <= 0, NULL, @pAdultCount );
        SET @pCheckInDate   = NULLIF(@pCheckInDate, '0001-01-01');
        SET @pCheckOutDate  = NULLIF(@pCheckOutDate, '0001-01-01');
        
        -- Checking
        ---------------------------------------------------------------------------------------
        IF @pErrMsg = '' AND @pHotelRid IS NULL
            SET @pErrMsg = N'HotelRid is invalid';

        IF @pErrMsg = '' AND @pRoomRid IS NULL
            SET @pErrMsg = N'RoomRid is invalid';

        IF @pErrMsg = '' AND @pRoomCount IS NULL
            SET @pErrMsg = N'RoomCount is invalid';

        IF @pErrMsg = '' AND @pAdultCount IS NULL
            SET @pErrMsg = N'AdultCount is invalid';

        IF @pErrMsg = '' AND (@pCheckInDate IS NULL OR @pCheckOutDate IS NULL OR @pCheckInDate >= @pCheckOutDate)
            SET @pErrMsg = N'CheckInDate or CheckOutDate is invalid';

        IF @pErrMsg <> ''
        BEGIN
            SET @pErrCode = 50001;
            RETURN;
        END
        ---------------------------------------------------------------------------------------
        
        -- 把日期範圍轉換成每一天
        ---------------------------------------------------------------------------
        DECLARE @vDay INT; -- 入住天數
        CREATE TABLE #vDay(wDate DATE PRIMARY KEY)

        SET @vDay = DATEDIFF(DAY, @pCheckInDate, @pCheckOutDate);
        INSERT INTO #vDay ( wDate )
        SELECT wDate = DATEADD(DAY, number, @pCheckInDate)
        FROM master.dbo.spt_values
        WHERE [type] = 'P' AND number < @vDay;
        ---------------------------------------------------------------------------

        -- 床類
        ---------------------------------------------------------------------------
        CREATE TABLE #vBedType(
            wCode NVARCHAR(30) PRIMARY KEY, 
            wCName NVARCHAR(100), 
            wEName NVARCHAR(100)
        );

        INSERT INTO #vBedType(wCode, wCName, wEName)
        SELECT cn.wCode, wCName = cn.wTitle, wEName = en.wTitle 
        FROM CRM.dbo.mLookUp cn WITH(NOLOCK)
        INNER JOIN CRM.dbo.mLookUp en WITH(NOLOCK) ON en.wType = cn.wType AND en.wCode = cn.wCode
        WHERE cn.wStatus = 'A'
            AND en.wStatus = 'A'
            AND cn.wLangCd = 'zh-TW' 
            AND en.wLangCd = 'en-GB' 
            AND cn.wType = 'BOOKING_BED_TYPE';
        ---------------------------------------------------------------------------

        -- 哪些酒店，哪些日期滿足條件
        ---------------------------------------------------------------------------
        CREATE TABLE #vResult(
            RowNum              INT,
            wDate               DATE, 
            wHotelRid           BIGINT, 
            wHotelRoomRid       BIGINT, 
            wAllotmentGroupRid  BIGINT, 
            wRoomLeft           INT, 
            wStatus             CHAR(1), 
            PRIMARY KEY(wDate, wHotelRid, wHotelRoomRid, wAllotmentGroupRid)
        );

        INSERT INTO #vResult(wDate, wHotelRid, wHotelRoomRid, wAllotmentGroupRid, wRoomLeft)
        SELECT  d.wDate,
                wHotelRid = h.RowID,
                wHotelRoomRid = hr.RowID, 
                wAllotmentGroupRid = ag.RowID,
                wRoomLeft = SUM(ad.wAllotmentQty + ad.wExtraQty - ad.wBookedQty)
        FROM #vDay d
        INNER JOIN CRM.dbo.eAllotmentHotelDaily ad WITH(NOLOCK) ON ad.wDate = d.wDate AND ad.wStatus = 'A'
        INNER JOIN CRM.dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.wStatus = 'A'
        INNER JOIN CRM.dbo.mAllotmentGroupDtl agd WITH(NOLOCK) ON agd.wAllotmentGroupRid = ag.RowID AND ag.wStatus = 'A'
        INNER JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = ad.wRoomRid AND hr.wStatus = 'A' 
        INNER JOIN CRM.dbo.mHotel h WITH(NOLOCK) ON h.RowID = hr.wHotelRid AND h.wDebitServiceCounter = agd.wCounterRid AND h.wStatus = 'A'
        WHERE h.RowID = @pHotelRid
            AND hr.RowID = @pRoomRid
            -- AND hr.wMaxPeopleQty >= @pAdultCount -- 入住人數不得超過房間預設最大入住數量 (209-10-15，拿掉這個條件)
            AND h.wIsBase = '1'
            AND h.wIsSunTrip = 'Y'  -- 只需要出SunTrip部份的本館酒店（外館不管）
            AND hr.wIsSunTrip = 'Y' -- 只需要出SunTrip部份的房間類型
            AND ag.wDept = 'ROOM'   -- 只需要[服務部]房額
        GROUP BY d.wDate, h.RowID, hr.RowID, ag.RowID
        HAVING SUM(ad.wAllotmentQty + ad.wExtraQty - ad.wBookedQty) >= @pRoomCount
        OPTION(RECOMPILE);
        ---------------------------------------------------------------------------
        
        -- 檢查酒店是否每天都可以提供指定數量的房間（必須@pCheckInDate, @pCheckOutDate期間，每天都滿足條件，如果中間有一天或幾天不能滿足條件，則不返回此酒店）
        -- 如果每天都可以提供房間，那麼按酒店分組排序的RowNum應該會等於DATEDIFF(DAY, @pCheckInDate, @pCheckOutDate)
        ---------------------------------------------------------------------------
        WITH tResult AS (
            SELECT wDate, wHotelRid, wHotelRoomRid, wAllotmentGroupRid FROM (
                SELECT  RowNum = ROW_NUMBER() OVER (PARTITION BY wHotelRid, wHotelRoomRid, wAllotmentGroupRid ORDER BY wDate),
                        wDate,
                        wHotelRid,
                        wHotelRoomRid,
                        wAllotmentGroupRid
                FROM #vResult
            ) tmp WHERE tmp.RowNum = @vDay -- 只需要取最後一天的酒店RowID（1 ~ N-1 的RowID是一樣的），這樣會自動去掉那些不滿足@pCheckInDate, @pCheckOutDate條件的酒店（如果中間有一天或幾天不能滿足條件，那麼RowNum就會小於入住天數@sDay）
        )
        
        UPDATE vr
        SET wStatus = 'A'
        FROM #vResult vr
        INNER JOIN tResult tr ON tr.wHotelRid = vr.wHotelRid AND tr.wHotelRoomRid = vr.wHotelRoomRid AND tr.wAllotmentGroupRid = vr.wAllotmentGroupRid AND tr.wDate = vr.wDate;
            
        -- 刪掉不符合條件的房間
        DELETE FROM #vResult WHERE wStatus IS NULL OR wStatus <> 'A';
        -- 添加行號（組別）
        ;WITH cteAllotmentGroup AS (
            SELECT  RowNum = ROW_NUMBER() OVER (ORDER BY @sNow),
                    wAllotmentGroupRid
            FROM #vResult
            GROUP BY wAllotmentGroupRid
        )

        UPDATE vr
        SET vr.RowNum = ag.RowNum
        FROM #vResult vr
        INNER JOIN cteAllotmentGroup ag ON ag.wAllotmentGroupRid = vr.wAllotmentGroupRid;
        ---------------------------------------------------------------------------
        
        SELECT  vr.RowNum,               -- 房額組別（同一房額，編號一樣）
                vr.wHotelRid,            -- 酒店
                vr.wHotelRoomRid,        -- 房間
                vr.wAllotmentGroupRid,   -- 配額
                wRoomCName = hr.wName,   -- 房間名稱(中)
                wRoomEName = hr.wEname,  -- 房間名稱(英)
                ad.wDate,                -- 入住日期
                ad.wCurrCode,            -- 貨幣
                wRoomLeft = ad.wAllotmentQty + ad.wExtraQty - ad.wBookedQty, -- 剩餘數量
                ad.wRoomPrice,           -- 價格
                ad.wRoomCost,            -- 成本
                ad.wBreakfastPrice,      -- 早餐費用
                ad.wExtraBedPrice,       -- 加床費用
                hr.wCanExtBedType,       -- 加床
                hr.wBreakfastType,       -- 早餐
                wCheckInDate = @pCheckInDate,  -- 入住日期
                wCheckOutDate = @pCheckOutDate -- 退房日期
        FROM #vResult vr
        INNER JOIN CRM.dbo.mHotelRoom hr WITH(NOLOCK) ON hr.RowID = vr.wHotelRoomRid AND hr.wHotelRid = vr.wHotelRid AND hr.wStatus = 'A'
        INNER JOIN CRM.dbo.eAllotmentHotelDaily ad WITH(NOLOCK) ON ad.wRoomRid = hr.RowID AND ad.wAllotmentGroupRid = vr.wAllotmentGroupRid AND ad.wStatus = 'A'
        INNER JOIN CRM.dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ad.wAllotmentGroupRid AND ag.RowID = vr.wAllotmentGroupRid AND ag.wStatus = 'A'
        LEFT JOIN #vBedType bt ON bt.wCode = hr.wBedType
        WHERE @pCheckInDate <= ad.wDate AND ad.wDate < @pCheckOutDate;
        
        IF OBJECT_ID('tempdb..#vDay') IS NOT NULL
            DROP TABLE #vDay;

        IF OBJECT_ID('tempdb..#vBedType') IS NOT NULL
            DROP TABLE #vBedType;

        IF OBJECT_ID('tempdb..#vResult') IS NOT NULL
            DROP TABLE #vResult;
    END
GO
