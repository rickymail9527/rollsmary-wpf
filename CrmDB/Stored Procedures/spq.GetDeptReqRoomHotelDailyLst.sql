SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROC [spq].[GetDeptReqRoomHotelDailyLst]
    @pRoomRID   BIGINT,
    @pStartDate DATE,
    @pEndDate   DATE
AS
    BEGIN
        SET NOCOUNT ON;

        SET @pRoomRID   = ISNULL(IIF(@pRoomRID <= 0, NULL, @pRoomRID), 0);
        SET @pStartDate = ISNULL(@pStartDate, CONVERT(DATE, dbo.fnUTC8Now()));
        SET @pEndDate   = ISNULL(@pEndDate, @pStartDate);

        DECLARE @vDay TABLE ( wRoomRID BIGINT, wDate DATE, PRIMARY KEY(wRoomRID, wDate) );
        -- 把日期範圍轉換成每一天
        IF @pStartDate IS NOT NULL AND @pEndDate IS NOT NULL
        BEGIN
            INSERT INTO @vDay ( wRoomRID, wDate )
            SELECT @pRoomRID, wDate = DATEADD(DAY, number, @pStartDate)
            FROM master.dbo.spt_values WITH(NOLOCK)
            WHERE type = 'P' AND number < DATEDIFF(DAY, @pStartDate, @pEndDate) ;
        END;

        ;WITH tHotelRoomDaily AS (
            SELECT RowID = MAX(RowId)
            FROM dbo.eAllotmentHotelDaily WITH(NOLOCK)
            WHERE @pRoomRID = wRoomRid
                AND @pStartDate <= wDate
                AND wDate < @pEndDate
                AND wStatus = 'A'
            GROUP BY wDate, wRoomRid
        ),
        tResult AS (
            SELECT  ahd.wRoomRid, 
                    ahd.wDate,
                    ahd.wCurrCode,
                    ahd.wRoomCost,
                    ahd.wRoomPrice,
                    ahd.wBreakfastPrice,
                    ahd.wExtraBedPrice
            FROM tHotelRoomDaily tmp
            INNER JOIN dbo.eAllotmentHotelDaily ahd WITH(NOLOCK) ON ahd.RowId = tmp.RowID
        )

        SELECT  wRoomRid            = d.wRoomRID,
                wDate               = d.wDate,
                wCurrCode           = ISNULL(r.wCurrCode, 'HKD'),
                wRoomCost           = ISNULL(r.wRoomCost, 0),
                wRoomPrice          = ISNULL(r.wRoomPrice, 0),
                wBreakfastPrice     = ISNULL(r.wBreakfastPrice, 0),
                wExtraBedPrice      = ISNULL(r.wExtraBedPrice, 0)
        FROM @vDay d
        LEFT JOIN tResult r ON r.wRoomRid = d.wRoomRID AND r.wDate = d.wDate
        WHERE d.wRoomRID > 0;
    END;
GO
