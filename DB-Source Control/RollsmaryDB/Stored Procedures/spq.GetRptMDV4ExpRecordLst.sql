SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRptMDV4ExpRecordLst]
(@pAgentCodeIn AS VARCHAR(14))
AS
BEGIN
    SET NOCOUNT ON;

    /*For DBML*/
    DECLARE @sRtn TABLE
    (
        wDate        DATETIME2,
        wRemark      NVARCHAR(4000),
        wExpCategory VARCHAR(50),
        wFollowedUsr NVARCHAR(30)
    );
    --SELECT * FROM @sRtn AS sr;
    --RETURN;

    CREATE TABLE #sRtn
    (
        wDate        DATETIME2,
        wRemark      NVARCHAR(4000),
        wExpCategory VARCHAR(50),
        wFollowedUsr NVARCHAR(30)
    );

    --------------------------------------------------------------------------
    -- Booking
    -- 酒店
    BEGIN
        SELECT DISTINCT TOP 10
               br.RowID AS RowId,
               br.wBookingRid AS wBookingRid,
               h.wName AS wHotelName,           -- 酒店名稱
                                                --eb.wExpDt AS wDate,
               br.wStartDate AS wStartDateTime, -- 開始日期
               br.wEndtDate AS wEndDateTime,    -- 結束日期
                                                --p.wCName AS wCustomer,
               br.wBookingStatus AS wBookingStatus,
               h.wRegion AS wRegion,
               ISNULL(dep.wDeptCode_CRM, '') AS wReqDeptCodeCRM,
               ISNULL(usr.wCName, '') AS wReqUserName,
               eb.wExpDt,
               ISNULL(mhr.wName, '') AS wHotelRoomType
        INTO #tHotelResult
        FROM CRM.dbo.eBookingRoom AS br
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = br.wBookingRid
               AND br.wStatus = 'A'
        INNER JOIN CRM.dbo.eHotelCheckIn AS hci
            ON hci.wRoomBookingRid = br.RowID
               AND hci.wStatus = 'A'
        INNER JOIN CRM.dbo.mHotel AS h
            ON h.RowID = hci.wHotelRid
        --LEFT JOIN CRM.dbo.ePassengerDetails AS pd
        --    ON pd.wRoomBookingRid = br.RowID
        --       AND pd.wStatus = 'A'
        --LEFT JOIN CRM.dbo.mPerson AS p
        --    ON p.RowID = pd.wPersonRid
        LEFT JOIN CRM.dbo.mHotelRoom AS mhr
            ON mhr.RowID = br.wHotelRoomRid
        --LEFT JOIN
        --(SELECT 1 AS wMap UNION SELECT 2 AS wMap) AS map
        --    ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
        LEFT JOIN dbo.mDepartment AS dep
            ON eb.wReqDepartment = dep.wCode
               AND dep.wIsRealDept = 'Y'
               AND NULLIF(dep.wUserLineGrp, '') IS NULL
               AND dep.wActive = 'A'
        LEFT JOIN dbo.mUsr AS usr
            ON usr.RowID = eb.wReqUserRid
        WHERE br.wBookingStatus = 'C'
              AND br.wEndtDate != '0001-01-01'
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
        ORDER BY eb.wExpDt DESC;

        WITH cteHotelRtnLst AS
        (
            SELECT 'BOOKING' AS wCategoryType,
                   'HOTEL' AS wCategoryDetailType,
                   MIN(rhr.wBookingRid) AS wBookingRid,
                                                                                        --rhr.wDate AS wDate,
                   FORMAT(rhr.wStartDateTime, 'yyyy-MM-dd 16:00:00') AS wStartDateTime, -- 每條record都包含【開始入住日期】,
                   FORMAT(rhr.wEndDateTime, 'yyyy-MM-dd 12:00:00') AS wEndDateTime,     -- 最後一天記錄【退房】才包含【退房日期】，其他都是NULL
                   N'酒店' AS wCategoryName,
                   rhr.wHotelName AS wLocationName,
                   MIN(rhr.wRegion) AS wRegion,
                   (CONCAT(
                              rhr.wHotelName,
                              IIF(rhr.wHotelRoomType <> '', ' | ' + rhr.wHotelRoomType, ''),
                              CHAR(10),
                              N'入住日期：',
                              FORMAT(rhr.wStartDateTime, 'yyyy-MM-dd 16:00'),
                              N' - ',
                              FORMAT(rhr.wEndDateTime, 'yyyy-MM-dd 12:00'),
                              ' (',
                    (
                        SELECT COUNT(1)
                        FROM
                        (
                            SELECT DISTINCT
                                   RowId
                            FROM #tHotelResult
                            WHERE wBookingStatus = rhr.wBookingStatus
                                  AND wHotelName = rhr.wHotelName
                                  --AND wDate = rhr.wDate
                                  AND wStartDateTime = rhr.wStartDateTime
                                  AND wEndDateTime = rhr.wEndDateTime
                                  AND wReqDeptCodeCRM = rhr.wReqDeptCodeCRM
                                  AND wReqUserName = rhr.wReqUserName
                                  AND wExpDt = rhr.wExpDt
                        ) AS hr
                    ),
                              N'間',
                              ', ',
                              DATEDIFF(DAY, rhr.wStartDateTime, rhr.wEndDateTime),
                              N'晚',
                              ')'
                          )
                   ) AS wRemark,
                   rhr.wReqUserName,
                   (CASE WHEN rhr.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END) AS wStatus,
                   rhr.wExpDt
            FROM #tHotelResult AS rhr
            GROUP BY rhr.wBookingStatus,
                     rhr.wHotelName,
                     --wDate,
                     rhr.wStartDateTime,
                     rhr.wEndDateTime,
                     rhr.wReqDeptCodeCRM,
                     rhr.wReqUserName,
                     rhr.wHotelRoomType,
                     rhr.wExpDt
        )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT chrl.wExpDt,
               chrl.wRemark,
               'STAY',
               chrl.wReqUserName
        FROM cteHotelRtnLst AS chrl;

    END;

    -- 機票
    BEGIN
        SELECT DISTINCT
               air.wBookingRid AS wBookingRid,
               CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE ' > ' END, aa.wCName) AS wRouteTitle,
                                                                        --CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) AS wDate, -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
               CAST(rout.wTakeOffDt AS DATETIME2(0)) AS wStartDateTime, -- 起飛時間
               CAST(rout.wArrivalDt AS DATETIME2(0)) AS wEndDateTime,   -- 抵達時間
               pd.wPassengerBookingStatus AS wBookingStatus,
                                                                        --p.wCName AS wCustomer,
               CONCAT(da.wCity, ',', aa.wCity) AS wRegion,
               dep.wDeptCode_CRM AS wReqDeptCodeCRM,
               usr.wCName AS wReqUserName,
               b.wExpDt,
               rout.wIsDestination,
               mlu.wTitle AS wAirline
        INTO #tAirTicket
        FROM CRM.dbo.eBookingAirTicket AS air
        INNER JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = air.wBookingRid
               AND pd.wStatus = 'A'
               AND air.wStatus = 'A'
        INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout
            ON rout.wTypeRid = pd.RowID
               AND rout.wType = 'PASSENGER'
               AND rout.wStatus = 'A'
               AND rout.wIsReturn = 'N'
        INNER JOIN CRM.dbo.eBooking AS b
            ON b.RowID = pd.wBookingRid
        --LEFT JOIN CRM.dbo.mPerson AS p
        --    ON p.RowID = pd.wPersonRid
        LEFT JOIN CRM.dbo.mAirport AS da
            ON da.RowID = rout.wDepartureAirportRid
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = rout.wArrivalAirportRid
        LEFT JOIN CRM.dbo.mLookUp AS mlu
            ON mlu.wType = 'AIRLINES'
               AND mlu.wCode = rout.wAirline
               AND mlu.wLangCd = 'zh-tw'
        --LEFT JOIN
        --(SELECT 1 AS wMap UNION SELECT 2) AS map
        --    ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
        LEFT JOIN dbo.mDepartment AS dep
            ON b.wReqDepartment = dep.wCode
               AND dep.wIsRealDept = 'Y'
               AND NULLIF(dep.wUserLineGrp, '') IS NULL
               AND dep.wActive = 'A'
        LEFT JOIN dbo.mUsr AS usr
            ON usr.RowID = b.wReqUserRid
        WHERE pd.wPassengerBookingStatus = 'C'
              AND pd.RowID IS NOT NULL
              AND b.wReqAgentCodeIn = @pAgentCodeIn;
        --ORDER BY b.wExpDt DESC;

        --SELECT *
        --FROM #tAirTicket AS tat
        --ORDER BY tat.wExpDt DESC;

        ;
        WITH cteAirTicketRtnLst AS
        (
            SELECT MIN(rat.wBookingRid) AS wBookingRid,
                   'BOOKING' AS wCategoryType,
                   'FLIGHT' AS wCategoryDetailType,
                   --rat.wDate AS wDate,
                   rat.wStartDateTime AS wStartDateTime,
                   rat.wEndDateTime AS wEndDateTime,
                   N'飛機' AS wCategoryName,
                   rat.wRouteTitle AS wLocationName,
                   CONCAT(   rat.wAirline,
                             ' ',
                             rat.wRouteTitle,
                             CHAR(10),
                             N'航班日期/時間：',
                             FORMAT(rat.wStartDateTime, 'yyyy-MM-dd HH:mm'),
                             ' - ',
                             --N'抵達日期/時間：',
                             FORMAT(rat.wEndDateTime, 'yyyy-MM-dd HH:mm')
                         ) AS wRemark,
                   CASE WHEN rat.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                   MIN(rat.wRegion) AS wRegion,
                   rat.wReqUserName,
                   rat.wExpDt,
                   rat.wIsDestination
            FROM #tAirTicket AS rat
            GROUP BY rat.wBookingStatus,
                     rat.wRouteTitle,
                     wStartDateTime,
                     wEndDateTime,
                     rat.wReqDeptCodeCRM,
                     rat.wReqUserName,
                     rat.wExpDt,
                     rat.wIsDestination,
                     rat.wAirline
        )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT DISTINCT TOP 10
               r.wExpDt,
               N'飛機' + CHAR(10) + STUFF(
                                           (
                                               SELECT CHAR(10) + CHAR(10) + l.wRemark
                                               FROM cteAirTicketRtnLst AS l
                                               WHERE l.wBookingRid = r.wBookingRid
                                               ORDER BY l.wIsDestination,
                                                        l.wStartDateTime
                                               FOR XML PATH, TYPE
                                           ).value(N'.[1]', N'nvarchar(max)'),
                                           1,
                                           2,
                                           N''
                                       ) AS wRemark,
               'TRAVEL',
               r.wReqUserName
        FROM cteAirTicketRtnLst AS r
        ORDER BY r.wExpDt DESC;

    END;

    --私人飛機
    BEGIN
        SELECT DISTINCT
               air.wBookingRid AS wBookingRid,
               CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE ' > ' END, aa.wCName) AS wRouteTitle,
                                                                        --CAST((CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) AS DATE) AS wDate, -- 日程(起飛日期和到達日期不是同一天，第一天是起飛日期，第二天是到達日期)
               CAST(rout.wTakeOffDt AS DATETIME2(0)) AS wStartDateTime, -- 起飛時間
               CAST(rout.wArrivalDt AS DATETIME2(0)) AS wEndDateTime,   -- 抵達時間
               pd.wPassengerBookingStatus AS wBookingStatus,
                                                                        --p.wCName AS wCustomer,
               CONCAT(da.wCity, ',', aa.wCity) AS wRegion,
               dep.wDeptCode_CRM AS wReqDeptCodeCRM,
               usr.wCName AS wReqUserName,
               b.wExpDt,
               rout.wIsDestination
        INTO #tPrivatePlane
        FROM CRM.dbo.eBookingPrivatePlane AS air
        INNER JOIN CRM.dbo.ePassengerDetails AS pd
            ON pd.wBookingRid = air.wBookingRid
               AND pd.wStatus = 'A'
               AND air.wStatus = 'A'
        INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS rout
            ON rout.wBookingPrivatePlaneRid = air.RowID
               AND rout.wStatus = 'A'
        INNER JOIN CRM.dbo.eBooking AS b
            ON b.RowID = pd.wBookingRid
        --LEFT JOIN CRM.dbo.mPerson AS p
        --    ON p.RowID = pd.wPersonRid
        LEFT JOIN CRM.dbo.mAirport AS da
            ON da.RowID = rout.wDepartureAirportRid
        LEFT JOIN CRM.dbo.mAirport AS aa
            ON aa.RowID = rout.wArrivalAirportRid
        --LEFT JOIN
        --(SELECT 1 AS wMap UNION SELECT 2) AS map
        --    ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
        LEFT JOIN dbo.mDepartment AS dep
            ON b.wReqDepartment = dep.wCode
               AND dep.wIsRealDept = 'Y'
               AND NULLIF(dep.wUserLineGrp, '') IS NULL
               AND dep.wActive = 'A'
        LEFT JOIN dbo.mUsr AS usr
            ON usr.RowID = b.wReqUserRid
        WHERE pd.wPassengerBookingStatus = 'C'
              AND pd.RowID IS NOT NULL
              AND b.wReqAgentCodeIn = @pAgentCodeIn;
        --ORDER BY b.wExpDt DESC;

        ;
        WITH cteAirTicketRtnLst AS
        (
            SELECT MIN(rat.wBookingRid) AS wBookingRid,
                   'BOOKING' AS wCategoryType,
                   'PP' AS wCategoryDetailType,
                   --rat.wDate AS wDate,
                   rat.wStartDateTime AS wStartDateTime,
                   rat.wEndDateTime AS wEndDateTime,
                   N'私人飛機' AS wCategoryName,
                   rat.wRouteTitle AS wLocationName,
                   CONCAT(
                             rat.wRouteTitle,
                             CHAR(10),
                             N'航班日期/時間：',
                             FORMAT(rat.wStartDateTime, 'yyyy-MM-dd HH:mm'),
                             ' - ',
                             FORMAT(rat.wEndDateTime, 'yyyy-MM-dd HH:mm')
                         ) AS wRemark,
                   CASE WHEN rat.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                   MIN(rat.wRegion) AS wRegion,
                   rat.wReqUserName,
                   rat.wExpDt,
                   rat.wIsDestination
            FROM #tPrivatePlane AS rat
            GROUP BY rat.wBookingStatus,
                     rat.wRouteTitle,
                     rat.wExpDt,
                     wStartDateTime,
                     wEndDateTime,
                     rat.wReqDeptCodeCRM,
                     rat.wReqUserName,
                     rat.wIsDestination
        )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT r.wExpDt,
               N'私人飛機' + CHAR(10) + STUFF(
                                             (
                                                 SELECT CHAR(10) + CHAR(10) + l.wRemark
                                                 FROM cteAirTicketRtnLst AS l
                                                 WHERE l.wBookingRid = r.wBookingRid
                                                 ORDER BY l.wIsDestination,
                                                          l.wStartDateTime
                                                 FOR XML PATH, TYPE
                                             ).value(N'.[1]', N'nvarchar(max)'),
                                             1,
                                             2,
                                             N''
                                         ) AS wRemark,
               'TRAVEL',
               r.wReqUserName
        FROM cteAirTicketRtnLst AS r;

    END;

    -- 直升機
    BEGIN
        SELECT mr.RowID,
               CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN ' <> ' ELSE ' > ' END, luTo.wTitle) AS wRouteTitle
        INTO #tHeliRoute
        FROM CRM.dbo.mRoute AS mr
        INNER JOIN CRM.dbo.mLookUp AS luFrom
            ON luFrom.wCode = mr.wRouteFrom
               AND luFrom.wLangCd = 'zh-TW'
               AND mr.wVehicle = 'HELI'
               AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
        INNER JOIN CRM.dbo.mLookUp AS luTo
            ON luTo.wCode = mr.wRouteTo
               AND luTo.wLangCd = 'zh-TW'
               AND mr.wVehicle = 'HELI'
               AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION';

        SELECT TOP 10
               heli.wBookingRid,
               heli.wIsCharteredFlight AS wIsCharteredFlight,
               CAST(heli.wDepartDt AS DATETIME2(0)) AS wDateTime,
               CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wRouteTitle ELSE pr.wRouteTitle END AS wRouteTitle,
               --CASE
               --    WHEN heli.wIsCharteredFlight = 'Y' THEN STUFF(
               --                                            (
               --                                                SELECT CONCAT(', ', p.wCName)
               --                                                FROM CRM.dbo.ePassengerDetails AS spd
               --                                                INNER JOIN CRM.dbo.mPerson AS p
               --                                                    ON p.RowID = spd.wPersonRid
               --                                                       AND spd.wBookingRid = heli.wBookingRid
               --                                                       AND spd.wStatus = 'A'
               --                                                FOR XML PATH('')
               --                                            ),
               --                                            1,
               --                                            2,
               --                                            N''
               --                                                 )
               --    ELSE rp.wCName
               --END AS wCustomer,
               CASE
                   WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus
                   ELSE rpd.wPassengerBookingStatus
               END AS wBookingStatus,
               dep.wDeptCode_CRM AS wReqDeptCodeCRM,
               usr.wCName AS wReqUserName,
               eb.wExpDt
        INTO #tHeliResult
        FROM CRM.dbo.eBookingHeli AS heli
        INNER JOIN CRM.dbo.eBooking AS eb
            ON eb.RowID = heli.wBookingRid
        LEFT JOIN CRM.dbo.ePassengerDetails AS rpd
            ON heli.wIsCharteredFlight != 'Y'
               AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
        --LEFT JOIN CRM.dbo.mPerson AS rp
        --    ON rp.RowID = rpd.wPersonRid
        LEFT JOIN #tHeliRoute AS hr
            ON hr.RowID = heli.wRouteRid -- 大單航線
        LEFT JOIN #tHeliRoute AS pr
            ON pr.RowID = rpd.wRouteRid -- 小單航線
        LEFT JOIN dbo.mDepartment AS dep
            ON eb.wReqDepartment = dep.wCode
               AND dep.wIsRealDept = 'Y'
               AND NULLIF(dep.wUserLineGrp, '') IS NULL
               AND dep.wActive = 'A'
        LEFT JOIN dbo.mUsr AS usr
            ON usr.RowID = eb.wReqUserRid
        WHERE (CASE
                   WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus
                   ELSE rpd.wPassengerBookingStatus
               END
              ) = 'C'
              AND eb.wReqAgentCodeIn = @pAgentCodeIn
        ORDER BY eb.wExpDt DESC;

        WITH cteHeliRtnLst AS
        (
            SELECT 'BOOKING' AS wCategoryType,
                   'FLIGHT' AS wCategoryDetailType,
                   MIN(rhr.wBookingRid) AS wBookingRid,
                   CAST(rhr.wDateTime AS DATE) AS wDate,
                   rhr.wDateTime AS wStartDateTime,
                   NULL AS wEndDateTime,
                   N'直昇機' AS wCategoryName,
                   rhr.wRouteTitle AS wLocationName,
                   'MFM' AS wRegion,
                   CONCAT(N'直昇機', ' | ', rhr.wRouteTitle, CHAR(10), N'出發時間：', FORMAT(rhr.wDateTime, 'yyyy-MM-dd HH:mm')) AS wRemark,
                   CASE WHEN rhr.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                   rhr.wReqUserName,
                   rhr.wExpDt
            FROM #tHeliResult AS rhr
            GROUP BY rhr.wIsCharteredFlight,
                     rhr.wBookingStatus,
                     rhr.wDateTime,
                     rhr.wRouteTitle,
                     rhr.wReqDeptCodeCRM,
                     rhr.wReqUserName,
                     rhr.wExpDt
        )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT r.wExpDt,
               r.wRemark,
               'TRAVEL',
               r.wReqUserName
        FROM cteHeliRtnLst AS r;

    END;

    -- LIMO
    BEGIN

        -- Get LimoOrder
        SELECT TOP 10
               elo.RowID,
               elo.wAgentCodeIn,
               elo.wEndDate,
               elo.wServiceTime,
               elo.wNumPassengers,
               elo.wPassengerLst,
               elo.wDomainCd,
               elo.wStatus
        INTO #sLimoOrder
        FROM dbo.eLimoOrder AS elo WITH (NOLOCK)
        WHERE elo.wStatus NOT IN ( 'CANCELLED', 'FAILED' )
              AND elo.wAgentCodeIn = @pAgentCodeIn
        ORDER BY elo.wServiceTime DESC;

        -- Get LimoRoute
        CREATE TABLE #tempLIMORoute
        (
            RowID            BIGINT,
            wCheckpointTitle NVARCHAR(100),
            wArrivedSeqNo    INT,
            wRoute           NVARCHAR(4000)
        );

        INSERT INTO #tempLIMORoute
        (
            RowID,
            wCheckpointTitle,
            wArrivedSeqNo,
            wRoute
        )
        SELECT elo.RowID,
               elods.wCheckpointTitle,
               elods.wArrivedSeqNo,
               '' AS wRoute
        FROM #sLimoOrder AS elo
        INNER JOIN dbo.eLimoOrderDtl AS elods
            ON elods.wLimoOrderRid = elo.RowID
        ORDER BY RowID,
                 elods.wArrivedSeqNo;

        DECLARE @count INT = 0;

        SELECT @count = COUNT(1)
        FROM #tempLIMORoute AS trt;

        IF (@count > 0)
        BEGIN

            ;WITH cteLimoRoute AS
             (
                 -- Anchor member definition
                 SELECT e.RowID,
                        e.wArrivedSeqNo,
                        CONVERT(NVARCHAR(500), e.wCheckpointTitle) AS wRoute
                 FROM #tempLIMORoute AS e
                 WHERE e.wArrivedSeqNo = 1
                 UNION ALL
                 ---- Recursive member definition
                 SELECT e.RowID,
                        e.wArrivedSeqNo,
                        CONVERT(NVARCHAR(500), CONCAT(lr.wRoute, ' > ', e.wCheckpointTitle)) AS wRoute
                 FROM #tempLIMORoute AS e
                 INNER JOIN cteLimoRoute AS lr
                     ON e.RowID = lr.RowID
                        AND e.wArrivedSeqNo = lr.wArrivedSeqNo + 1
             ),
                  cteLimoRouteUpdate AS
             (
                 SELECT rn.wRowID,
                        1 AS wArrivedSeqNo,
                        rn.wRoute
                 FROM
                 (
                     SELECT (ROW_NUMBER() OVER (PARTITION BY e.RowID ORDER BY e.wArrivedSeqNo DESC)) AS wRowNum,
                            e.RowID AS wRowID,
                            e.wRoute
                     FROM cteLimoRoute AS e
                 ) AS rn
                 WHERE rn.wRowNum = 1
             )
            UPDATE tlr
            SET tlr.wRoute = rupd.wRoute
            FROM cteLimoRouteUpdate AS rupd
            INNER JOIN #tempLIMORoute AS tlr
                ON tlr.RowID = rupd.wRowID
                   AND tlr.wArrivedSeqNo = 1;

        /*
				DECLARE @merge_cursor_limo CURSOR
				DECLARE @curRowID BIGINT
				DECLARE @curRoute NVARCHAR(4000) = ''

				SET @merge_cursor_limo = CURSOR FAST_FORWARD FOR SELECT tr.RowID FROM #tempLIMORoute tr
				
				OPEN @merge_cursor_limo
				
				FETCH NEXT FROM @merge_cursor_limo INTO @curRowID
				
				WHILE @@FETCH_STATUS = 0
				BEGIN
					SELECT @curRoute = CASE WHEN r.wArrivedSeqNo = 1 THEN r.wCheckpointTitle ELSE CONCAT(@curRoute,' > ',r.wCheckpointTitle) END
					FROM #tempLIMORoute r
					WHERE r.RowID = @curRowID

					UPDATE tlr
					SET tlr.wRoute = @curRoute
					FROM #tempLIMORoute tlr
					WHERE tlr.RowID = @curRowID
						AND tlr.wArrivedSeqNo = 1
			
					FETCH NEXT FROM @merge_cursor_limo INTO @curRowID
				END
				
				CLOSE @merge_cursor_limo 
				DEALLOCATE @merge_cursor_limo 
			*/
        END;

        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT elo.wServiceTime,
               CONCAT(N'車務', CHAR(10), elod.wRoute, CHAR(10), N'預約時間：', FORMAT(elo.wServiceTime, 'yyyy-MM-dd HH:mm')),
               'TRAVEL',
               ''
        FROM #sLimoOrder AS elo
        INNER JOIN #tempLIMORoute AS elod
            ON elod.RowID = elo.RowID
               AND elod.wArrivedSeqNo = 1
        LEFT JOIN dbo.eTripDtl AS etd
            ON etd.wTableName = 'eLimoOrder'
               AND elo.RowID = etd.wTableRid
               AND etd.wStatus = 'A'
        LEFT JOIN dbo.eTrip AS et
            ON et.RowID = etd.wTripRid;
    END;

    -- 船務
    BEGIN
        SELECT r.RowID AS RowId,
               CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN ' <> ' ELSE ' > ' END, luTo.wTitle) AS wTitle
        INTO #tFerryRoute
        FROM CRM.dbo.mRoute AS r
        INNER JOIN CRM.dbo.mLookUp AS luFrom
            ON luFrom.wCode = r.wRouteFrom
               AND luFrom.wLangCd = 'zh-TW'
               AND r.wVehicle = 'FERRY'
               AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
        INNER JOIN CRM.dbo.mLookUp AS luTo
            ON luTo.wCode = r.wRouteTo
               AND luTo.wLangCd = 'zh-TW'
               AND r.wVehicle = 'FERRY'
               AND luTo.wType = 'FERRY_ROUTE_LOCATION';
        WITH tFerryResult AS
        (
            SELECT bf.wBookingRid,
                   CAST(bf.wDepartDt AS DATETIME2(0)) AS wDateTime, -- 航班時間
                   fr.wTitle AS wRouteTitle,                        -- 航線
                   bf.wQuantity AS wQuantity,                       -- 票數（人數）,
                   bf.wBookingStatus AS wBookingStatus,
                   dep.wDeptCode_CRM AS wReqDeptCodeCRM,
                   usr.wCName AS wReqUserName,
                   eb.wExpDt
            FROM CRM.dbo.eBookingFerry AS bf
            INNER JOIN CRM.dbo.eBooking AS eb
                ON eb.RowID = bf.wBookingRid
            LEFT JOIN #tFerryRoute AS fr
                ON fr.RowId = bf.wRouteRid
            LEFT JOIN dbo.mDepartment AS dep
                ON eb.wReqDepartment = dep.wCode
                   AND dep.wIsRealDept = 'Y'
                   AND NULLIF(dep.wUserLineGrp, '') IS NULL
                   AND dep.wActive = 'A'
            LEFT JOIN dbo.mUsr AS usr
                ON usr.RowID = eb.wReqUserRid
            WHERE bf.wBookingStatus = 'C'
                  AND eb.wReqAgentCodeIn = @pAgentCodeIn
        ),
             cteFerryRtnLst AS
        (
            SELECT ROW_NUMBER() OVER (ORDER BY tFerryResult.wExpDt DESC) AS RN,
                   'BOOKING' AS wCategoryType,
                   'FERRY' AS wCategoryDetailType,
                   MIN(tFerryResult.wBookingRid) AS wBookingRid,
                   CAST(tFerryResult.wDateTime AS DATE) AS wDate,
                   tFerryResult.wDateTime AS wStartDateTime,
                   NULL AS wEndDateTime,
                   N'船務' AS wCategoryName,
                   tFerryResult.wRouteTitle AS wLocationName,
                   CONCAT(
                             N'船務',
                             ' | ',
                             tFerryResult.wRouteTitle,
                             CHAR(10),
                             N'航班日期/時間：',
                             FORMAT(tFerryResult.wDateTime, 'yyyy-MM-dd HH:mm'),
                             ' ',
                             N'人數：',
                             SUM(tFerryResult.wQuantity),
                             N'位'
                         ) AS wRemark,
                   CASE WHEN tFerryResult.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                   'MFM' AS wRegion,
                   tFerryResult.wReqUserName,
                   tFerryResult.wExpDt
            FROM tFerryResult
            GROUP BY tFerryResult.wBookingStatus,
                     tFerryResult.wDateTime,
                     tFerryResult.wRouteTitle,
                     tFerryResult.wReqDeptCodeCRM,
                     tFerryResult.wReqUserName,
                     tFerryResult.wExpDt
        )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT r.wExpDt,
               r.wRemark,
               'TRAVEL',
               r.wReqUserName
        FROM cteFerryRtnLst AS r
        WHERE r.RN <= 10;

    END;

    --餐廳
    BEGIN
        ;WITH tRestaurantResult AS
         (
             SELECT br.wBookingRid,
                    r.wName AS wRestaurantName,                       -- 餐廳名字
                    CAST(br.wBookingDt AS DATETIME2(0)) AS wDateTime, -- 預約時間
                    br.wNoOfPpl AS wQuantity,                         -- 客人數量
                    br.wReserveName AS wBooker,                       -- 預約人
                    br.wBookingStatus AS wBookingStatus,
                    r.wRegion,
                    dep.wDeptCode_CRM AS wReqDeptCodeCRM,
                    usr.wCName AS wReqUserName,
                    eb.wExpDt
             FROM CRM.dbo.eBookingRestaurant AS br
             INNER JOIN CRM.dbo.eBooking AS eb
                 ON eb.RowID = br.wBookingRid
             LEFT JOIN CRM.dbo.mRestaurant AS r
                 ON r.RowID = br.wRestaurantRid
             LEFT JOIN dbo.mDepartment AS dep
                 ON eb.wReqDepartment = dep.wCode
                    AND dep.wIsRealDept = 'Y'
                    AND NULLIF(dep.wUserLineGrp, '') IS NULL
                    AND dep.wActive = 'A'
             LEFT JOIN dbo.mUsr AS usr
                 ON usr.RowID = eb.wReqUserRid
             WHERE br.wBookingStatus = 'C'
                   AND eb.wReqAgentCodeIn = @pAgentCodeIn
         ),
              cteRestaurantRtnlst AS
         (
             SELECT ROW_NUMBER() OVER (ORDER BY tRestaurantResult.wExpDt DESC) AS RN,
                    'BOOKING' AS wCategoryType,
                    'OTHERS' AS wCategoryDetailType,
                    MIN(tRestaurantResult.wBookingRid) AS wBookingRid,
                    CAST(tRestaurantResult.wDateTime AS DATE) AS wDate,
                    tRestaurantResult.wDateTime AS wStartDateTime,
                    NULL AS wEndDateTime,
                    N'餐廳' AS wCategoryName,
                    tRestaurantResult.wRestaurantName AS wLocationName,
                    CONCAT(
                              N'餐廳',
                              ' | ',
                              N'地點：',
                              tRestaurantResult.wRestaurantName,
                              CHAR(10),
                              N'預約時間：',
                              FORMAT(tRestaurantResult.wDateTime, 'yyyy-MM-dd HH:mm'),
                              ' ',
                              N'人數：',
                              SUM(tRestaurantResult.wQuantity),
                              N'位'
                          ) AS wRemark,
                    CASE WHEN tRestaurantResult.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                    MIN(tRestaurantResult.wRegion) AS wRegion,
                    tRestaurantResult.wExpDt,
                    tRestaurantResult.wReqUserName
             FROM tRestaurantResult
             GROUP BY tRestaurantResult.wBookingStatus,
                      tRestaurantResult.wDateTime,
                      tRestaurantResult.wBooker,
                      tRestaurantResult.wRestaurantName,
                      tRestaurantResult.wReqDeptCodeCRM,
                      tRestaurantResult.wReqUserName,
                      tRestaurantResult.wExpDt
         )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT r.wExpDt,
               r.wRemark,
               'DINE',
               r.wReqUserName
        FROM cteRestaurantRtnlst AS r
        WHERE r.RN <= 10;

    END;

    -- 流動登機
    BEGIN
        ;WITH tCheckInResult AS
         (
             SELECT ci.wBookingRid,
                    CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE ' > ' END, aa.wCName) AS wRouteTitle,
                    CAST(ci.wArrivalTimeToG15nG16 AS DATETIME2(0)) AS wDateTime,
                    p.wCName AS wCustomer,
                    ci.wBookingStatus,
                    CONCAT(da.wCity, ',', aa.wCity) AS wRegion,
                    dep.wDeptCode_CRM AS wReqDeptCodeCRM,
                    usr.wCName AS wReqUserName,
                    eb.wExpDt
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
             LEFT JOIN dbo.mDepartment AS dep
                 ON eb.wReqDepartment = dep.wCode
                    AND dep.wIsRealDept = 'Y'
                    AND NULLIF(dep.wUserLineGrp, '') IS NULL
                    AND dep.wActive = 'A'
             LEFT JOIN dbo.mUsr AS usr
                 ON usr.RowID = eb.wReqUserRid
             WHERE ci.wBookingStatus = 'C'
                   AND eb.wReqAgentCodeIn = @pAgentCodeIn
         ),
              cteCheckInRtn AS
         (
             SELECT ROW_NUMBER() OVER (ORDER BY rci.wExpDt DESC) AS RN,
                    'BOOKING' AS wCategoryType,
                    'OTHERS' AS wCategoryDetailType,
                    MIN(rci.wBookingRid) AS wBookingRid,
                    CAST(rci.wDateTime AS DATE) AS wDate,
                    rci.wDateTime AS wStartDateTime,
                    NULL AS wEndDateTime,
                    N'流動登機' AS wCategoryName,
                    rci.wRouteTitle AS wLocationName,
                    MIN(rci.wRegion) AS wRegion,
                    CONCAT(N'流動登機', ' | ', rci.wRouteTitle, CHAR(10), N'出發日期/時間：', FORMAT(rci.wDateTime, 'yyyy-MM-dd HH:mm')) AS wRemark,
                    CASE WHEN rci.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                    rci.wExpDt,
                    rci.wReqUserName
             FROM tCheckInResult AS rci
             GROUP BY rci.wBookingStatus,
                      rci.wDateTime,
                      rci.wRouteTitle,
                      rci.wReqDeptCodeCRM,
                      rci.wReqUserName,
                      rci.wExpDt
         )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT ccir.wExpDt,
               ccir.wRemark,
               'TRAVEL',
               ccir.wReqUserName
        FROM cteCheckInRtn AS ccir
        WHERE ccir.RN <= 10;

    END;

    --機場貴賓服務
    BEGIN
        ;WITH tPickupResult AS
         (
             SELECT pu.wBookingRid,
                    CONCAT(da.wCName, CASE WHEN NULLIF(aa.wCName, '') IS NULL THEN NULL ELSE ' > ' END, aa.wCName) AS wRouteTitle,
                    CAST(pu.wApplyDt AS DATETIME2(0)) AS wDateTime,
                    pu.wServiceType AS wServiceType,
                    p.wCName AS wCustomer,
                    pu.wBookingStatus,
                    CONCAT(da.wCity, ',', aa.wCity) AS wRegion,
                    dep.wDeptCode_CRM AS wReqDeptCodeCRM,
                    usr.wCName AS wReqUserName,
                    eb.wExpDt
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
             LEFT JOIN dbo.mDepartment AS dep
                 ON eb.wReqDepartment = dep.wCode
                    AND dep.wIsRealDept = 'Y'
                    AND NULLIF(dep.wUserLineGrp, '') IS NULL
                    AND dep.wActive = 'A'
             LEFT JOIN dbo.mUsr AS usr
                 ON usr.RowID = eb.wReqUserRid
             WHERE pu.wBookingStatus = 'C'
                   AND eb.wReqAgentCodeIn = @pAgentCodeIn
         ),
              ctePickupRtnLst AS
         (
             SELECT ROW_NUMBER() OVER (ORDER BY rpu.wExpDt DESC) AS RN,
                    'BOOKING' AS wCategoryType,
                    'OTHERS' AS wCategoryDetailType,
                    MIN(rpu.wBookingRid) AS wBookingRid,
                    CAST(rpu.wDateTime AS DATE) AS wDate,
                    rpu.wDateTime AS wStartDateTime,
                    NULL AS wEndDateTime,
                    N'機場貴賓服務' AS wCategoryName,
                    rpu.wRouteTitle AS wLocationName,
                    MIN(rpu.wRegion) AS wRegion,
                    CONCAT(N'機場貴賓服務', ' | ', rpu.wRouteTitle, CHAR(10), N'使用時間：', FORMAT(rpu.wDateTime, 'yyyy-MM-dd HH-mm')) AS wRemark,
                    CASE WHEN rpu.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                    rpu.wReqUserName,
                    rpu.wExpDt
             FROM tPickupResult AS rpu
             GROUP BY rpu.wBookingStatus,
                      rpu.wDateTime,
                      rpu.wRouteTitle,
                      rpu.wServiceType,
                      rpu.wReqDeptCodeCRM,
                      rpu.wReqUserName,
                      rpu.wExpDt
         )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT r.wExpDt,
               r.wRemark,
               'TRAVEL',
               r.wReqUserName
        FROM ctePickupRtnLst AS r
        WHERE r.RN <= 10;

    END;

    --警察開路
    BEGIN
        ;WITH tLeadResult AS
         (
             SELECT lead.wBookingRid,
                    CAST(lead.wStartDt AS DATETIME2(0)) AS wDateTime,
                    region.wTitle AS wRegion,
                    lead.wNoofPolice AS wQuantity,
                    lead.wBookingStatus AS wBookingStatus,
                    lead.wRegion AS wRegionCd,
                    dep.wDeptCode_CRM AS wReqDeptCodeCRM,
                    usr.wCName AS wReqUserName,
                    eb.wExpDt
             FROM CRM.dbo.eBookingLeading AS lead
             INNER JOIN CRM.dbo.eBooking AS eb
                 ON eb.RowID = lead.wBookingRid
                    AND lead.wStatus = 'A'
                    AND lead.wStartDt != '0001-01-01'
             LEFT JOIN CRM.dbo.mLookUp AS region
                 ON region.wLangCd = 'zh-TW'
                    AND region.wType = 'REGION'
                    AND region.wCode = lead.wRegion
             LEFT JOIN dbo.mDepartment AS dep
                 ON eb.wReqDepartment = dep.wCode
                    AND dep.wIsRealDept = 'Y'
                    AND NULLIF(dep.wUserLineGrp, '') IS NULL
                    AND dep.wActive = 'A'
             LEFT JOIN dbo.mUsr AS usr
                 ON usr.RowID = eb.wReqUserRid
             WHERE lead.wBookingStatus = 'C'
                   AND eb.wReqAgentCodeIn = @pAgentCodeIn
         ),
              cteLeadRtnLst AS
         (
             SELECT ROW_NUMBER() OVER (ORDER BY tLeadResult.wExpDt DESC) AS RN,
                    'BOOKING' AS wCategoryType,
                    'OTHERS' AS wCategoryDetailType,
                    MIN(tLeadResult.wBookingRid) AS wBookingRid,
                    CAST(tLeadResult.wDateTime AS DATE) AS wDate,
                    tLeadResult.wDateTime AS wStartDateTime,
                    NULL AS wEndDateTime,
                    N'警察開路' AS wCategoryName,
                    tLeadResult.wRegion AS wLocationName,
                    MIN(tLeadResult.wRegionCd) AS wRegion,
                    CONCAT(
                              N'警察開路',
                              ' | ',
                              tLeadResult.wRegion,
                              CHAR(10),
                              N'使用時間：',
                              FORMAT(tLeadResult.wDateTime, 'yyyy-MM-dd HH:mm'),
                              CHAR(10),
                              N'警察數量:',
                              CAST(tLeadResult.wQuantity AS VARCHAR(10))
                          ) AS wRemark,
                    CASE WHEN tLeadResult.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                    tLeadResult.wReqUserName,
                    tLeadResult.wExpDt
             FROM tLeadResult
             GROUP BY tLeadResult.wBookingStatus,
                      tLeadResult.wDateTime,
                      tLeadResult.wRegion,
                      tLeadResult.wReqDeptCodeCRM,
                      tLeadResult.wReqUserName,
                      tLeadResult.wExpDt,
                      tLeadResult.wQuantity
         )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT clrl.wExpDt,
               clrl.wRemark,
               'TRAVEL',
               clrl.wReqUserName
        FROM cteLeadRtnLst AS clrl
        WHERE clrl.RN <= 10;

    END;


    --門票內容
    BEGIN
        ;WITH tShowResult AS
         (
             SELECT show.wBookingRid,
                    CAST(show.wShowDt AS DATETIME2(0)) AS wDateTime,
                    s.wVenue AS wRegion,
                    show.wBookingStatus AS wBookingStatus,
                    s.wPerformanceArea AS wPerformanceArea,
                                                      -- wRegionCd = show.wRegion,
                    s.wName AS wShowName,             --remark
                    SUM(ebst.wQuantity) AS wQuantity, --remark
                    mlu.wTitle AS wTicketType,
                    eb.wExpDt,
                    usr.wCName AS wReqUserName
             FROM CRM.dbo.eBookingShow AS show
             INNER JOIN CRM.dbo.eBooking AS eb
                 ON eb.RowID = show.wBookingRid
                    AND show.wStatus = 'A' --AND show.wStartDt != '0001-01-01' 
             INNER JOIN CRM.dbo.eBookingShowTicket AS ebst
                 ON show.RowID = ebst.wBookingShowRid
             INNER JOIN CRM.dbo.mShow AS s
                 ON show.wShowRid = s.RowID
             INNER JOIN CRM.dbo.mLookUp AS mlu
                 ON mlu.wCode = s.wShowCatCode
                    AND mlu.wType = 'SHOW_CATEGORY'
                    AND mlu.wLangCd = 'zh-tw'
             LEFT JOIN dbo.mUsr AS usr
                 ON usr.RowID = eb.wReqUserRid
             WHERE show.wBookingStatus = 'C'
                   AND eb.wReqAgentCodeIn = @pAgentCodeIn
             GROUP BY CAST(show.wShowDt AS DATETIME2(0)),
                      show.wBookingRid,
                      s.wVenue,
                      show.wBookingStatus,
                      s.wPerformanceArea,
                      s.wName,
                      eb.wExpDt,
                      usr.wCName,
                      mlu.wTitle
         ),
              cteShowRtnLst AS
         (
             SELECT ROW_NUMBER() OVER (ORDER BY tShowResult.wExpDt DESC) AS RN,
                    'BOOKING' AS wCategoryType,
                    'SHOWTICKET' AS wCategoryDetailType,
                    MIN(tShowResult.wBookingRid) AS wBookingRid,
                    CAST(tShowResult.wDateTime AS DATE) AS wDate,
                    tShowResult.wDateTime AS wStartDateTime,
                    NULL AS wEndDateTime,
                    N'門票' AS wCategoryName,
                    tShowResult.wPerformanceArea AS wLocationName,
                    tShowResult.wRegion,
                    CONCAT(
                              N'門票',
                              IIF(ISNULL(tShowResult.wTicketType, '') = '', '', ' | ' + tShowResult.wTicketType),
                              ' | ',
                              tShowResult.wShowName,
                              CHAR(10),
                              N'表演日期/時間：',
                              tShowResult.wDateTime,
                              ' ',
                              N'門票數量：',
                              tShowResult.wQuantity,
                              N'張'
                          ) AS wRemark,
                    CASE WHEN tShowResult.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                    tShowResult.wExpDt,
                    tShowResult.wReqUserName
             FROM tShowResult
             GROUP BY tShowResult.wBookingStatus,
                      tShowResult.wDateTime,
                      tShowResult.wRegion,
                      tShowResult.wPerformanceArea,
                      tShowResult.wShowName,
                      tShowResult.wQuantity,
                      tShowResult.wExpDt,
                      tShowResult.wTicketType,
                      tShowResult.wReqUserName
         )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT clrl.wExpDt,
               clrl.wRemark,
               'ENTERTAINMENT',
               clrl.wReqUserName
        FROM cteShowRtnLst AS clrl
        WHERE clrl.RN <= 10;

    END;


    --導遊
    BEGIN
        ;WITH tTourResult AS
         (
             SELECT tg.wBookingRid,
                    CAST(tg.wStartDt AS DATETIME2(0)) AS wStartDateTime,
                    CAST(tg.wEndtDt AS DATETIME2(0)) AS wEndDateTime,
                    region.wTitle AS wRegion,
                    p.wCName AS wCustomer,
                    tg.wBookingStatus,
                    tg.wRegion AS wRegionCd,
                    dep.wDeptCode_CRM AS wReqDeptCodeCRM,
                    usr.wCName AS wReqUserName,
                    eb.wExpDt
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
             LEFT JOIN dbo.mDepartment AS dep
                 ON eb.wReqDepartment = dep.wCode
                    AND dep.wIsRealDept = 'Y'
                    AND NULLIF(dep.wUserLineGrp, '') IS NULL
                    AND dep.wActive = 'A'
             LEFT JOIN dbo.mUsr AS usr
                 ON usr.RowID = eb.wReqUserRid
             WHERE tg.wBookingStatus = 'C'
                   AND eb.wReqAgentCodeIn = @pAgentCodeIn
         ),
              cteTourRtnLst AS
         (
             SELECT ROW_NUMBER() OVER (ORDER BY rt.wExpDt DESC) AS RN,
                    'BOOKING' AS wCategoryType,
                    'OTHERS' AS wCategoryDetailType,
                    MIN(rt.wBookingRid) AS wBookingRid,
                    CAST(rt.wStartDateTime AS DATE) AS wDate,
                    rt.wStartDateTime AS wStartDateTime,
                    rt.wEndDateTime AS wEndDateTime,
                    N'導遊' AS wCategoryName,
                    rt.wRegion AS wLocationName,
                    MIN(rt.wRegionCd) AS wRegion,
                    CONCAT(
                              N'導遊',
                              ' | ',
                              rt.wRegion,
                              CHAR(10),
                              N'日期:',
                              FORMAT(rt.wStartDateTime, 'yyyy-MM-dd HH:mm'),
                              ' - ',
                              FORMAT(rt.wEndDateTime, 'yyyy-MM-dd HH:mm')
                          ) AS wRemark,
                    CASE WHEN rt.wBookingStatus = 'P' THEN N'未確認' ELSE N'已確認' END AS wStatus,
                    rt.wExpDt,
                    rt.wReqUserName
             FROM tTourResult AS rt
             GROUP BY rt.wBookingStatus,
                      rt.wRegion,
                      wStartDateTime,
                      wEndDateTime,
                      rt.wReqDeptCodeCRM,
                      rt.wReqUserName,
                      rt.wExpDt
         )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT ctrl.wExpDt,
               ctrl.wRemark,
               'TRAVEL',
               ctrl.wReqUserName
        FROM cteTourRtnLst AS ctrl
        WHERE ctrl.RN <= 10;
    END;

    -- 銷售管理
    BEGIN;
        WITH cteAllPurchase AS
        (
            SELECT ep.wReceiptDate,
                   mi.wCName,
                   epd.wQty,
                   ep.RowID AS wPurchaseRid,
                   ep.wType
            FROM CRM.dbo.ePurchase AS ep
            INNER JOIN CRM.dbo.ePurchaseDtl AS epd
                ON epd.wPurchaseRid = ep.RowID
            INNER JOIN CRM.dbo.mItem AS mi
                ON mi.RowID = epd.wItemRid
            INNER JOIN CRM.dbo.mItemCategory AS mic
                ON mic.RowID = mi.wCategoryRid
            WHERE ep.wAgentCodeIn <> ''
                  AND ep.wPurchaseStatus = 'COMPLETE'
                  AND ep.wStatus = 'A'
                  AND ep.wAgentCodeIn = @pAgentCodeIn
				  AND ep.wType = 'BTM'
        ),
             cteGrpLst AS
        (
            SELECT DISTINCT
                   p.wPurchaseRid,
                   p.wReceiptDate,
                   'SHOPPING' AS wExpCategory,
                   STUFF(
                   (
                       SELECT DISTINCT
                              CHAR(10) + (N'產品：' + ap.wCName + N' 數量：' + CAST(ap.wQty AS NVARCHAR(10)))
                       FROM cteAllPurchase AS ap
                       WHERE ap.wPurchaseRid = p.wPurchaseRid
                       FOR XML PATH('')
                   ),
                   1,
                   1,
                   ''
                        ) AS wRemark,
                   p.wType
            FROM cteAllPurchase AS p
        ),
             cteTmpResult AS
        (
            SELECT ROW_NUMBER() OVER (ORDER BY gl.wReceiptDate DESC) AS RN,
                   gl.wPurchaseRid,
                   gl.wReceiptDate,
                   gl.wExpCategory,
                   IIF(gl.wType = 'BTM', N'提貸', N'一般銷售') + CHAR(10) + gl.wRemark + CHAR(10) + N'銷售時間：' + IIF(gl.wReceiptDate IS NOT NULL, FORMAT(gl.wReceiptDate, 'yyyy-MM-dd HH:mm'), '') AS wRemark
            FROM cteGrpLst AS gl
        )
        INSERT INTO #sRtn
        (
            wDate,
            wRemark,
            wExpCategory,
            wFollowedUsr
        )
        SELECT r.wReceiptDate,
               r.wRemark,
               'SHOPPING',
               ''
        FROM cteTmpResult AS r
        WHERE r.RN <= 10;
    END;


    --SELECT *
    --FROM #sRtnTable AS srt;

    WITH cteRtn AS
    (
        SELECT ROW_NUMBER() OVER (PARTITION BY sr.wExpCategory ORDER BY sr.wDate DESC) AS RN,
               *
        FROM #sRtn AS sr
    )
    SELECT *
    FROM cteRtn AS r
    WHERE r.RN <= 10;

    IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
        DROP TABLE #sLimoOrder;
    IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
        DROP TABLE #sRtnTable;
    IF OBJECT_ID('tempdb..#tAirTicket') IS NOT NULL
        DROP TABLE #tAirTicket;
    IF OBJECT_ID('tempdb..#tempLIMORoute') IS NOT NULL
        DROP TABLE #tempLIMORoute;
    IF OBJECT_ID('tempdb..#tFerryRoute') IS NOT NULL
        DROP TABLE #tFerryRoute;
    IF OBJECT_ID('tempdb..#tHeliResult') IS NOT NULL
        DROP TABLE #tHeliResult;
    IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
        DROP TABLE #tHeliRoute;
    IF OBJECT_ID('tempdb..#sRtn') IS NOT NULL
        DROP TABLE #sRtn;
    IF OBJECT_ID('tempdb..#tHotelResult') IS NOT NULL
        DROP TABLE #tHotelResult;
    IF OBJECT_ID('tempdb..#tPrivatePlane') IS NOT NULL
        DROP TABLE #tPrivatePlane;
END;



GO
