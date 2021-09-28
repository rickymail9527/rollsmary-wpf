SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSMSExpCategoryTrip] (
    @pAgentCodeIn VARCHAR(14),
    @pStartDateTime DATETIME2,
    @pEndDateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;

	DECLARE @sRtn TABLE (
		ExpDate DATE,
		ExpCats NVARCHAR(50)
	);
	--SELECT * FROM @sRtn AS sr;
	--RETURN;

    CREATE TABLE #sExpCategoryMapping (
	   wExpCategory NVARCHAR(20),
	   wBookingType VARCHAR(30)
    );
    INSERT INTO #sExpCategoryMapping
    VALUES
    (
	   'TRAVEL', 'AIRTICKET'
    ),
    (
	   'TRAVEL', 'CHK_IN_SVC'
    ),
    (
	   'TRAVEL', 'FERRY'
    ),
    (
	   'TRAVEL', 'HELI'
    ),
    (
	   'TRAVEL', 'LEADING_SERVICE'
    ),
    (
	   'TRAVEL', 'PickUp_SERVICE'
    ),
    (
	   'TRAVEL', 'PP'
    ),
    (
	   'DINE', 'RESTAURANT'
    ),
    (
	   'STAY', 'ROOM'
    ),
    (
	   'ENTERTAINMENT', 'SHOWTICKET'
    ),
    (
	   'TRAVEL', 'TOUR'
    ),
    (
	   'TRAVEL', 'TRAVEL_PACKAGE'
    ),
    (
	   'TRAVEL', 'Visa'
    ),
    (
	   'TRAVEL', 'LIMO'
    );

	SET @pStartDateTime = FORMAT(@pStartDateTime, 'yyyy-MM-dd 00:00:00');
	SET @pEndDateTime = FORMAT(@pEndDateTime, 'yyyy-MM-dd 23:59:59');

    WITH cteBooking AS
    (
	   SELECT
		  eb.wBookingType,
		  wDate = CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END
	   FROM CRM.dbo.eBookingRoom AS br
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
									AND br.wStatus = 'A'
	   INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID
										 AND hci.wStatus = 'A'
	   INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
	   LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wRoomBookingRid = br.RowID
										   AND pd.wStatus = 'A'
	   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
	   LEFT JOIN (SELECT wMap = 1 UNION SELECT wMap = 2) AS map ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
	   WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND br.wEndtDate != '0001-01-01'
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE hci.wBookingDate END)
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  b.wBookingType,
		  wDate = CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
	   FROM CRM.dbo.eBookingAirTicket AS air
	   INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid
										    AND pd.wStatus = 'A'
										    AND air.wStatus = 'A'
	   INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON rout.wTypeRid = pd.RowID
											  AND rout.wType = 'PASSENGER'
											  AND rout.wStatus = 'A'
	   INNER JOIN CRM.dbo.eBooking AS b ON b.RowID = pd.wBookingRid
	   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
	   LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
	   LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
	   LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
	   WHERE pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND pd.RowID IS NOT NULL
		    AND b.wReqAgentCodeIn = @pAgentCodeIn
		    AND CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE)
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  eb.wBookingType,
		  wDate = CAST(heli.wDepartDt AS DATETIME2(0))
	   FROM CRM.dbo.eBookingHeli AS heli
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
	   LEFT JOIN CRM.dbo.ePassengerDetails AS rpd ON heli.wIsCharteredFlight != 'Y'
										    AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
	   LEFT JOIN CRM.dbo.mPerson AS rp ON rp.RowID = rpd.wPersonRid
	   WHERE (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END) NOT IN ('CL', 'UQ', 'RF')
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND heli.wDepartDt
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  'LIMO' AS wBookingType,
		  elo.wServiceTime
	   FROM RollsMary.dbo.eLimoOrder AS elo WITH (NOLOCK)
	   WHERE elo.wServiceTime
		    BETWEEN @pStartDateTime AND @pEndDateTime
		    AND elo.wStatus NOT IN ('CANCELLED', 'FAILED')
		    AND elo.wAgentCodeIn = @pAgentCodeIn
	   UNION
	   SELECT
		  eb.wBookingType,
		  wDate = CAST(bf.wDepartDt AS DATETIME2(0))
	   FROM CRM.dbo.eBookingFerry AS bf
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
	   WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND bf.wDepartDt
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  eb.wBookingType,
		  wDate = CAST(br.wBookingDt AS DATETIME2(0))
	   FROM CRM.dbo.eBookingRestaurant AS br
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	   LEFT JOIN CRM.dbo.mRestaurant AS r ON r.RowID = br.wRestaurantRid
	   WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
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
	   SELECT
		  eb.wBookingType,
		  wDate = tg.wStartDt
	   FROM CRM.dbo.eBookingTourGuide AS tg
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tg.wBookingRid
									AND tg.wStartDt != '0001-01-01'
									AND tg.wEndtDt != '0001-01-01'
	   LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW'
									  AND region.wType = 'REGION'
									  AND region.wCode = tg.wRegion
	   LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = tg.wBookingRid
	   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
	   WHERE tg.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND tg.wStartDt
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  eb.wBookingType,
		  wDate = CAST(ci.wArrivalTimeToG15nG16 AS DATETIME2(0))
	   FROM CRM.dbo.eBookingCheckInService AS ci
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid
									AND ci.wStatus = 'A'
	   LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = ci.wBookingRid
										   AND pd.wStatus = 'A'
	   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
	   LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = ci.wDepartAirport
	   LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = ci.wDestination
	   WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND ci.wArrivalTimeToG15nG16
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  eb.wBookingType,
		  wDate = CAST(pu.wApplyDt AS DATETIME2(0))
	   FROM CRM.dbo.eBookingPickUpService AS pu
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pu.wBookingRid
	   LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = pu.wBookingRid
	   LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
	   LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pu.wDepartAirport
	   LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pu.wDestination
	   WHERE pu.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND pu.wApplyDt
		    BETWEEN @pStartDateTime AND @pEndDateTime
	   UNION
	   SELECT
		  eb.wBookingType,
		  wDate = CAST(lead.wStartDt AS DATETIME2(0))
	   FROM CRM.dbo.eBookingLeading AS lead
	   INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid
									AND lead.wStatus = 'A'
									AND lead.wStartDt != '0001-01-01'
	   LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW'
									  AND region.wType = 'REGION'
									  AND region.wCode = lead.wRegion
	   WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		    AND eb.wReqAgentCodeIn = @pAgentCodeIn
		    AND lead.wStartDt
		    BETWEEN @pStartDateTime AND @pEndDateTime
    ),
	    cteExpCat AS
    (
	   SELECT
		  CAST(eb.wDate AS DATE) AS wDate,
		  mlu.wTitle AS wExpCategory
	   FROM cteBooking AS eb
	   INNER JOIN #sExpCategoryMapping AS secm ON secm.wBookingType = eb.wBookingType
	   LEFT JOIN RollsMary.dbo.mLookUp AS mlu ON mlu.wType = 'EXP_CATE_TYPE'
								AND secm.wExpCategory = mlu.wCode
    )
    SELECT
	   ec.wDate AS ExpDate,
	   STUFF((SELECT DISTINCT ' ' + '(' + ec2.wExpCategory + ')' FROM cteExpCat AS ec2 WHERE ec2.wDate = ec.wDate FOR XML PATH('')), 1, 1, '') AS ExpCats
    FROM cteExpCat AS ec
    GROUP BY ec.wDate
	ORDER BY ec.wDate;

    IF OBJECT_ID('tempdb..#sExpCategoryMapping') IS NOT NULL
	   DROP TABLE #sExpCategoryMapping;

END;






GO
