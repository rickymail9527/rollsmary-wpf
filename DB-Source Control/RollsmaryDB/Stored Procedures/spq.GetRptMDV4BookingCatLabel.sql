SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4BookingCatLabel] (
    @pAgentCodeIn VARCHAR(14),
    @pStartDateTime DATETIME2,
    @pEndDateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sRtn TABLE
	(
		wExpCategory NVARCHAR(50),
		wBackColor VARCHAR(20),
		wTextColor VARCHAR(20)
	);
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

    CREATE TABLE #sExpCategoryMapping
    (
        wExpCategory NVARCHAR(20),
        wBookingType VARCHAR(30),
		wBackColor varchar(20),
		wTextColor varchar(20)
    );
    INSERT INTO #sExpCategoryMapping
    VALUES
    ('TRAVEL', 'AIRTICKET','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'CHK_IN_SVC','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'FERRY','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'HELI','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'LEADING_SERVICE','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'PickUp_SERVICE','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'PP','#D55C5C','#FFFFFF'),
    ('DINE', 'RESTAURANT','#DA82CA','#FFFFFF'),
    ('STAY', 'ROOM','#E6B857','#FFFFFF'),
    ('ENTERTAINMENT', 'SHOWTICKET','#5DC7D6','#FFFFFF'),
    ('TRAVEL', 'TOUR','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'TRAVEL_PACKAGE','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'Visa','#D55C5C','#FFFFFF'),
    ('TRAVEL', 'LIMO','#D55C5C','#FFFFFF');

    SET @pStartDateTime = FORMAT(@pStartDateTime, 'yyyy-MM-dd 00:00:00');
    SET @pEndDateTime = FORMAT(@pEndDateTime, 'yyyy-MM-dd 23:59:59');

    WITH cteBooking AS
    (
        SELECT eb.wBookingType,
               CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END AS wDate
        FROM CRM.dbo.eBookingRoom AS br
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = br.wBookingRid
               AND br.wStatus = 'A'
        INNER JOIN CRM.dbo.eHotelCheckIn AS hci
            ON hci.wRoomBookingRid = br.RowID
               AND hci.wStatus = 'A'
        INNER JOIN CRM.dbo.mHotel AS h
            ON h.RowID = hci.wHotelRid
        LEFT JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wRoomBookingRid = br.RowID
               AND pd.wStatus = 'A'
        LEFT JOIN CRM.dbo.mPerson AS p
            ON p.RowID = pd.wPersonRid
        LEFT JOIN
        (SELECT 1 AS wMap UNION SELECT 2 AS wMap) AS map
            ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
        WHERE br.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND br.wEndtDate != '0001-01-01'
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END)
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT b.wBookingType,
               CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) AS wDate -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
        FROM CRM.dbo.eBookingAirTicket AS air
        INNER JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = air.wBookingRid
               AND pd.wStatus = 'A'
               AND air.wStatus = 'A'
        INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout
            ON rout.wTypeRid = pd.RowID
               AND rout.wType = 'PASSENGER'
               AND rout.wStatus = 'A'
        INNER JOIN CRM.dbo.eBooking AS b
            ON b.RowID = pd.wBookingRid
        LEFT JOIN CRM.dbo.mPerson AS p
            ON p.RowID = pd.wPersonRid
        LEFT JOIN CRM.dbo.mAirport AS da
            ON da.RowID = rout.wDepartureAirportRid
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = rout.wArrivalAirportRid
        LEFT JOIN
        (SELECT 1 AS wMap UNION SELECT 2) AS map
            ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
        WHERE pd.wPassengerBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND pd.RowID IS NOT NULL
              AND b.wReqAgentCodeIn = @pAgentCodeIn
              AND CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE)
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT eb.wBookingType,
               CAST(heli.wDepartDt AS DATETIME2(0)) AS wDate
        FROM CRM.dbo.eBookingHeli AS heli
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = heli.wBookingRid
        LEFT JOIN CRM.dbo.ePassengerDetails AS rpd
            ON heli.wIsCharteredFlight != 'Y'
               AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
        LEFT JOIN CRM.dbo.mPerson AS rp
            ON rp.RowID = rpd.wPersonRid
        WHERE (CASE
                   WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus
                   ELSE rpd.wPassengerBookingStatus
               END
              ) NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND heli.wDepartDt
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT 'LIMO' AS wBookingType,
               elo.wServiceTime
        FROM dbo.eLimoOrder AS elo WITH (NOLOCK)
        WHERE elo.wServiceTime
              BETWEEN @pStartDateTime AND @pEndDateTime
              AND elo.wStatus NOT IN ( 'CANCELLED', 'FAILED' )
              AND elo.wAgentCodeIn = @pAgentCodeIn
        UNION
        SELECT eb.wBookingType,
               CAST(bf.wDepartDt AS DATETIME2(0)) AS wDate
        FROM CRM.dbo.eBookingFerry AS bf
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = bf.wBookingRid
        WHERE bf.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND bf.wDepartDt
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT eb.wBookingType,
               CAST(br.wBookingDt AS DATETIME2(0)) AS wDate
        FROM CRM.dbo.eBookingRestaurant AS br
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = br.wBookingRid
        LEFT JOIN CRM.dbo.mRestaurant AS r
            ON r.RowID = br.wRestaurantRid
        WHERE br.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND br.wBookingDt
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        --SELECT
        --eb.wBookingType,
        --wDate = ebst.wShowDt
        --FROM CRM.dbo.eBookingShow AS ebst
        --INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ebst.wBookingRid
        --WHERE ebst.wShowDt
        --  BETWEEN @pStartDateTime AND @pEndDateTime
        --  AND eb.wReqAgentCodeIn = @pAgentCodeIn
        --  AND ebst.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
        --UNION
        --SELECT
        --eb.wBookingType,
        --wDate = CAST((CASE WHEN map.wMap = 2 THEN ebtp.wEndDt ELSE ebtp.wStartDt END) AS DATE)
        --FROM CRM.dbo.eBookingTravelPackage AS ebtp
        --INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ebtp.wBookingRid
        --LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(ebtp.wStartDt AS DATE) != CAST(ebtp.wEndDt AS DATE)
        --WHERE eb.wReqAgentCodeIn = @pAgentCodeIn
        --  AND CAST((CASE WHEN map.wMap = 2 THEN ebtp.wEndDt ELSE ebtp.wStartDt END) AS DATE)
        --  BETWEEN @pStartDateTime AND @pEndDateTime
        --  AND ebtp.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
        --UNION
        SELECT eb.wBookingType,
               tg.wStartDt AS wDate
        FROM CRM.dbo.eBookingTourGuide AS tg
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = tg.wBookingRid
               AND tg.wStartDt != '0001-01-01'
               AND tg.wEndtDt != '0001-01-01'
        LEFT JOIN CRM.dbo.mLookUp AS region
            ON region.wLangCd = 'zh-TW'
               AND region.wType = 'REGION'
               AND region.wCode = tg.wRegion
        LEFT JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = tg.wBookingRid
        LEFT JOIN CRM.dbo.mPerson AS p
            ON p.RowID = pd.wPersonRid
        WHERE tg.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND tg.wStartDt
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT eb.wBookingType,
               CAST(ci.wArrivalTimeToG15nG16 AS DATETIME2(0)) AS wDate
        FROM CRM.dbo.eBookingCheckInService AS ci
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = ci.wBookingRid
               AND ci.wStatus = 'A'
        LEFT JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = ci.wBookingRid
               AND pd.wStatus = 'A'
        LEFT JOIN CRM.dbo.mPerson AS p
            ON p.RowID = pd.wPersonRid
        LEFT JOIN CRM.dbo.mAirport AS da
            ON da.RowID = ci.wDepartAirport
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = ci.wDestination
        WHERE ci.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND ci.wArrivalTimeToG15nG16
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT eb.wBookingType,
               CAST(pu.wApplyDt AS DATETIME2(0)) AS wDate
        FROM CRM.dbo.eBookingPickUpService AS pu
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = pu.wBookingRid
        LEFT JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = pu.wBookingRid
        LEFT JOIN CRM.dbo.mPerson AS p
            ON p.RowID = pd.wPersonRid
        LEFT JOIN CRM.dbo.mAirport AS da
            ON da.RowID = pu.wDepartAirport
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = pu.wDestination
        WHERE pu.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND pu.wApplyDt
              BETWEEN @pStartDateTime AND @pEndDateTime
        UNION
        SELECT eb.wBookingType,
               CAST(lead.wStartDt AS DATETIME2(0)) AS wDate
        FROM CRM.dbo.eBookingLeading AS lead
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = lead.wBookingRid
               AND lead.wStatus = 'A'
               AND lead.wStartDt != '0001-01-01'
        LEFT JOIN CRM.dbo.mLookUp AS region
            ON region.wLangCd = 'zh-TW'
               AND region.wType = 'REGION'
               AND region.wCode = lead.wRegion
        WHERE lead.wBookingStatus NOT IN ( 'CL', 'UQ', 'RF' )
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
              AND lead.wStartDt
              BETWEEN @pStartDateTime AND @pEndDateTime
    ),
         cteExpCat AS
    (
        SELECT CAST(eb.wDate AS DATE) AS wDate,
               mlu.wTitle AS wExpCategory,
			   secm.wBackColor,
			   secm.wTextColor
        FROM cteBooking AS eb
        INNER JOIN #sExpCategoryMapping AS secm
            ON secm.wBookingType = eb.wBookingType
        LEFT JOIN dbo.mLookUp AS mlu
            ON mlu.wType = 'EXP_CATE_TYPE'
               AND secm.wExpCategory = mlu.wCode
    )
    SELECT DISTINCT
           ec.wExpCategory,wBackColor,wTextColor
    FROM cteExpCat AS ec;

    IF OBJECT_ID('tempdb..#sExpCategoryMapping') IS NOT NULL
        DROP TABLE #sExpCategoryMapping;

END;





GO
