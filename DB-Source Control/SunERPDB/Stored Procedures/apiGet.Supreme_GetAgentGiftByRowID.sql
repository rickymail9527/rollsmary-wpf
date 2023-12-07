SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [apiGet].[Supreme_GetAgentGiftByRowID]
	/*
	
	Description:
	************
	OP# 44845 會員訊息 - 禮遇記錄功能
	Sunsupreme
	booking
	清單詳情

	Remarks: 
	********
	


	Example Execution:
	******************
	EXEC [apiGet].[Supreme_GetAgentGiftByRowID] 1,'HELI'
	
	*/


	@pRowID	BIGINT  ,   ---ebooking RowId or eStockSales RowId or eLimoOrder OrderID
	@pRecType VARCHAR (30) --'HELI' / 'ADDITIONALEXPENSES' etc


AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;
	 

	DECLARE 
	@sRowID	BIGINT = @pRowID,
	@sRecType VARCHAR(30) = @pRecType,
	@sCount INT = 0


	CREATE TABLE #sRtnTable(
		RowID				BIGINT,
		AgentDisplay		NVARCHAR(200),
		BookingType			VARCHAR(30),
		BookingTitle		NVARCHAR(500),
		BookingDateTime		DATETIME2(7),
		BookingDetail		NVARCHAR(3000)
		)

----直昇機
	IF @sRecType = 'HELI'
		BEGIN
		
		CREATE TABLE #tHeliRoute
		(
		RowID BIGINT,
		wRouteTitle NVARCHAR(3000)
		)

		INSERT INTO #tHeliRoute
		(
		    RowID,
		    wRouteTitle
		)

			SELECT 
			RowID=mr.RowID,
			wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
			FROM CRM.dbo.mRoute AS mr
			INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
			INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION'
			INNER JOIN crm.dbo.eBookingHeli AS heli ON heli.wRouteRid = mr.RowID AND heli.wBookingRid = @sRowID
		
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)
				SELECT DISTINCT
					RowID = heli.wBookingRid,
					AgentDisplay = a.wAgentCode_Display,
					BookingType = @sRecType ,
					BookingTitle = N'直昇機服務'+ CHAR(10) + N'時間 : ' + Format (heli.wDepartDt,'yyyy-MM-dd HH:mm'),
					BookingDateTime = heli.wDepartDt,
					BookingDetail =  (N'航線 : '  + (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wRouteTitle ELSE pr.wRouteTitle END) + CHAR(10) + 
									N'出發時間 : ' + Format (heli.wDepartDt,'yyyy-MM-dd HH:mm')+ CHAR(10) + 
									N'客人名稱 : '+ (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN
													STUFF((SELECT CONCAT(', ', p.wCName)
															FROM CRM.dbo.ePassengerDetails AS spd
															INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = spd.wPersonRid AND spd.wStatus = 'A'
															WHERE spd.wBookingRid = @sRowID
															GROUP BY p.wCName
															FOR XML PATH('')), 1, 1, N'')
													ELSE  STUFF((SELECT CONCAT(', ', rp.wCName)
															FROM CRM.dbo.ePassengerDetails AS spd
															INNER JOIN CRM.dbo.mPerson AS rp ON rp.RowID = spd.wPersonRid AND spd.wStatus = 'A'
															WHERE spd.wBookingRid = @sRowID
															GROUP BY rp.wCName
															FOR XML PATH('')), 1, 1, N'')
													END)
									)
							
				FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
				INNER JOIN CRM.dbo.eBookingHeli AS heli ON eb.RowID = heli.wBookingRid AND heli.wBookingRid = @sRowID
				LEFT JOIN CRM.dbo.ePassengerDetails AS rpd ON heli.wIsCharteredFlight != 'Y' AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
				LEFT JOIN CRM.dbo.mPerson AS rp ON rp.RowID = rpd.wPersonRid
				LEFT JOIN #tHeliRoute AS hr ON hr.RowID = heli.wRouteRid	-- 大單航線
				LEFT JOIN #tHeliRoute AS pr ON pr.RowID = rpd.wRouteRid	-- 小單航線
				--WHERE (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END) NOT IN ('CL', 'UQ', 'RF')


		END
		
----其他消費
	IF @sRecType = 'ADDITIONALEXPENSES'

		BEGIN
				INSERT INTO #sRtnTable
				(
					RowID,
					AgentDisplay,
					BookingType,
					BookingTitle,
					BookingDateTime,
					BookingDetail
				)

				SELECT 
					RowID = aexp.wBookingRid,
					AgentDisplay = a.wAgentCode_Display,
					BookingType = 'ADDITIONALEXPENSES',
					BookingTitle = N'禮遇'+ CHAR(10) + N'時間 : ' + Format (aexp.wCrtDt,'yyyy-MM-dd HH:mm'),
					BookingDateTime = aexp.wCrtDt,
					BookingDetail = N'內容 : '+ etype.wName +
									(CASE WHEN aexp.wExpenseSubtype = 0 THEN ('')
										WHEN aexp.wExpenseSubtype != 0 THEN (' - ' + estype.wName)
										END)
									
				FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn 
				INNER JOIN CRM.dbo.eAdditionalExpense AS aexp ON eb.RowID = aexp.wBookingRid 
				AND aexp.wBookingRid = @sRowID
				left JOIN crm.dbo.mExpenseType etype on aexp.wExpenseType = etype.RowID
				left JOIN crm.dbo.mExpenseSubtype estype ON  aexp.wExpenseSubtype = estype.RowID
		End	
----酒店房間
	IF @sRecType = 'ROOM'

		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)
            SELECT DISTINCT
                RowID = br.wBookingRid,
                AgentDisplay = a.wAgentCode_Display,
                BookingType = 'ROOM',
				BookingTitle = N'酒店住宿' + CHAR(10) + N'時間 : ' + Format (br.wStartDate,'yyyy-MM-dd HH:mm'),
				BookingDateTime = br.wStartDate,
				BookingDetail = N'酒店 : '+ h.wName  + ' - ' + hr.wName + CHAR(10) +
								N'入住時間 :' + cast (br.wStartDate AS VARCHAR(20)) + N' 至 ' + cast (br.wEndtDate AS VARCHAR(20)) + 
								N'(1間, ' + cast (br.wDayOfStay AS VARCHAR(10)) + N' 晚) '+ CHAR(10) +
								N'客人名稱 : ' + 
								(SELECT STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
                                   INNER JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
                                   WHERE pd.wRoomBookingRid = br.RowID
								   AND pd.wStatus = 'A'
                                   GROUP BY p.wCName -- 去重名
                                   FOR XML PATH('')), 1, 1, N''))


			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingRoom AS br ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'  AND br.wBookingRid = @sRowID 
            INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
            INNER JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid
            LEFT JOIN (SELECT wMap = 1 UNION SELECT wMap = 2) AS map ON hci.wBookingDate = DATEADD(DAY, -1, br.wEndtDate) -- 最後一天的入住記錄拆分成兩條記錄
			LEFT JOIN CRM.dbo.mHotelRoom AS hr ON br.wHotelRoomRid = hr.RowID
            WHERE 
			--br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND 
			br.wEndtDate != '0001-01-01'
	            --AND (CASE WHEN map.wMap = 2 THEN br.wEndtDate ELSE br.wBookingDate END) BETWEEN @pFmDate AND @pToDate
		END

----機票
	IF @sRecType = 'AIRTICKET'
		
		BEGIN
       
			CREATE TABLE #tFlightRoute
			(
			wBookingRid BIGINT,
			wConcat NVARCHAR(3000),
			wLine [INT],
			wRouteTitle NVARCHAR(3000),
			wTakeOffDt datetime2 ,
			wArrivalDt DATETIME2,
			wAirline varchar (10),
			wClassCd nvarchar (50)
			)

			INSERT INTO #tFlightRoute
			(
				wBookingRid,
				wConcat,
				wLine,
				wRouteTitle,
				wTakeOffDt,
				wArrivalDt,
				wAirline,
				wClassCd
			)
				
				SELECT DISTINCT
				wBookingRid=air.wBookingRid,
				wConcat=CONCAT(N'第' + CAST(rout.wLine AS VARCHAR(10)) + N'程 : '  , da.wCName,  ' > ' , aa.wCName + CHAR(10)+ 
								N'出發時間 : '+ (FORMAT (rout.wTakeOffDt,'yyyy-MM-dd HH:mm'))+ CHAR(10)+
								N'抵達時間 : '+ (FORMAT (rout.wArrivalDt,'yyyy-MM-dd HH:mm'))+ CHAR(10)+
								N'航班 : ' + rout.wDepartFlightNo + N' '+ class.wTitle
								),
			
				wLine = rout.wLine,
				wRouteTitle = CONCAT(da.wCName,  ' > ' , aa.wCName),
				wTakeOffDt =  FORMAT (rout.wTakeOffDt,'yyyy-MM-dd HH:mm'),
				wArrivalDt =  FORMAT (rout.wArrivalDt,'yyyy-MM-dd HH:mm'),
				wAirline = rout.wDepartFlightNo,
				wClassCd = class.wTitle
						


				FROM CRM.dbo.eAirTicketRouteDtl AS rout 
				INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.RowID = rout.wTypeRid AND pd.wStatus = 'A' AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
				INNER JOIN CRM.dbo.eBookingAirTicket AS air ON air.wBookingRid = pd.wBookingRid AND air.wBookingRid = @sRowID
				LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
				LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
				LEFT JOIN crm.dbo.mLookUp AS class ON class.wCode = rout.wClassCd AND class.wtype = 'AIR_CLASS' AND class.wLangCd ='zh-tw'

			INSERT INTO #sRtnTable
				(
					RowID,
					AgentDisplay,
					BookingType,
					BookingTitle,
					BookingDateTime,
					BookingDetail
				)

				SELECT DISTINCT
					RowID = air.wBookingRid,
					AgentDisplay = a.wAgentCode_Display,
					BookingType = 'AIRTICKET',
					BookingTitle = N'機票'+ CHAR(10) + N'時間 : ' + CAST ((SELECT TOP 1 #tFlightRoute.wTakeOffDt FROM #tFlightRoute ORDER BY wLine) AS VARCHAR(40)),
					BookingDateTime = (SELECT TOP 1 #tFlightRoute.wTakeOffDt FROM #tFlightRoute ORDER BY wLine),
					BookingDetail =''
					--BookingDetail = (SELECT STRING_AGG(wConcat,char(10)) WITHIN GROUP (ORDER BY wline) FROM #tFlightRoute) + CHAR(10) +
									--N'客人名稱 : '+ 
									--(SELECT STUFF((SELECT CONCAT(',', p.wCName)
									--   FROM CRM.dbo.ePassengerDetails AS pd
									--   inner JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
									--   WHERE pd.wBookingRid = @sRowID                                   
									--   GROUP BY p.wCName
									--   FOR XML PATH('')), 1, 1, N''))
								
									
				FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN CRM.dbo.eBooking AS b ON a.wAgentCodeIn = b.wReqAgentCodeIn
				INNER JOIN CRM.dbo.eBookingAirTicket AS air ON b.RowID = air.wBookingRid AND air.wBookingRid = @sRowID
				INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A'
				INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON  rout.wTypeRid = pd.RowID AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
				INNER JOIN #tFlightRoute frout ON frout.wBookingRid = air.wBookingRid
				LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
				LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
				WHERE air.wStatus = 'A'
					AND pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
					AND pd.RowID IS NOT NULL
					--AND (CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) 

		END	

----門票
	IF @sRecType = 'SHOWTICKET'

		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

            SELECT 
                RowID = show.wBookingRid,
                AgentDisplay = a.wAgentCode_Display,
                BookingType = 'SHOWTICKET',
				BookingTitle = N'表演門票' + CHAR(10) + N'時間 : ' + Format (show.wShowDt,'yyyy-MM-dd HH:mm'),
				BookingDateTime = show.wShowDt,
				BookingDetail = N'表演 : '+ s.wName  + ' ' +(Cast(show.wTotalQuantity AS VARCHAR(10))) + N'張' + CHAR(10) +
								N'表演日期 : ' + Format (show.wShowDt,'yyyy/MM/dd HH:mm') 


			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON eb.wReqAgentCodeIn = a.wAgentCodeIn
			INNER JOIN CRM.dbo.eBookingShow AS show ON eb.RowID = show.wBookingRid AND show.wStatus = 'A' --AND show.wStartDt != '0001-01-01' 
			AND show.wBookingRid = 10000000010200
			INNER JOIN CRM.dbo.mShow AS s ON show.wShowRid = s.RowId
			--WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND show.wShowDt BETWEEN @pFmDate AND @pToDate

		END

----私人飛機
	IF @sRecType = 'PP'

		BEGIN
			CREATE TABLE #tPPRoute
			(
			wBookingRid BIGINT,
			wConcat NVARCHAR(3000),
			wLine [INT],
			wRouteTitle NVARCHAR(3000),
			wTakeOffDt datetime2 ,
			wArrivalDt DATETIME2,

			)

			INSERT INTO #tPPRoute
			(
				wBookingRid,
				wConcat,
				wLine,
				wRouteTitle,
				wTakeOffDt,
				wArrivalDt
			)
				
			SELECT DISTINCT
				wBookingRid=pp.wBookingRid,
				wConcat=CONCAT(N'第' +CAST(rout.wLine AS VARCHAR(10)) + N'程 : '  + da.wCName,  ' > ' , aa.wCName + CHAR(10)+ 
								N'出發時間 : '+ (FORMAT (rout.wTakeOffDt,'yyyy-MM-dd HH:mm'))+ CHAR(10)+
								N'抵達時間 : '+ (FORMAT (rout.wArrivalDt,'yyyy-MM-dd HH:mm'))
								),
			
				wLine = rout.wLine,
				wRouteTitle = CONCAT(da.wCName,  ' > ' , aa.wCName),
				wTakeOffDt =  FORMAT (rout.wTakeOffDt,'yyyy-MM-dd HH:mm'),
				wArrivalDt =  FORMAT (rout.wArrivalDt,'yyyy-MM-dd HH:mm')
				FROM CRM.dbo.ePrivatePlaneRouteDtl AS rout 
				INNER JOIN CRM.dbo.eBookingPrivatePlane AS pp ON pp.RowID = rout.wBookingPrivatePlaneRid AND pp.wBookingRid = @sRowID
				LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
				LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
						
			INSERT INTO #sRtnTable
				(
					RowID,
					AgentDisplay,
					BookingType,
					BookingTitle,
					BookingDateTime,
					BookingDetail
				)

				SELECT DISTINCT
					RowID = pp.wBookingRid,
					AgentDisplay = a.wAgentCode_Display,
					BookingType = 'PP',
					BookingTitle = N'私人飛機'+ CHAR(10) + N'時間 : ' + CAST ((SELECT TOP 1 wTakeOffDt FROM #tPPRoute ORDER BY wLine) AS VARCHAR(40)),
					BookingDateTime = (SELECT TOP 1 wTakeOffDt FROM #tPPRoute ORDER BY wLine),
					BookingDetail = (SELECT STRING_AGG(wConcat,char(10)) WITHIN GROUP (ORDER BY wline) FROM #tPPRoute) + CHAR(10) +
									N'客人名稱 : '+ 
									(SELECT STUFF((SELECT CONCAT(',', p.wCName)
									   FROM CRM.dbo.ePassengerDetails AS pd
									   inner JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
									   WHERE pd.wBookingRid = @sRowID                                   
									   GROUP BY p.wCName
									   FOR XML PATH('')), 1, 1, N''))
								
									
				FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN CRM.dbo.eBooking AS b ON a.wAgentCodeIn = b.wReqAgentCodeIn
				INNER JOIN CRM.dbo.eBookingPrivatePlane AS pp ON b.RowID = pp.wBookingRid AND pp.wBookingRid = @sRowID
				INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = pp.wBookingRid AND pd.wStatus = 'A'
				--INNER JOIN CRM.dbo.eAirTicketRouteDtl AS rout ON  rout.wTypeRid = pd.RowID AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
				INNER JOIN #tPPRoute ppr ON ppr.wBookingRid = pp.wBookingRid
				--LEFT JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid
				--LEFT JOIN (SELECT wMap = 1 UNION SELECT 2) AS map ON CAST(rout.wTakeOffDt AS DATE) != CAST(rout.wArrivalDt AS DATE) -- 起飛日期和到達日期不是同一天，拆分成兩條數據
				WHERE pp.wStatus = 'A'
					AND pd.wPassengerBookingStatus NOT IN ('CL', 'UQ', 'RF')
					AND pd.RowID IS NOT NULL
			--AND (CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) 
	
		END

----流動登機
	IF @sRecType = 'CHK_IN_SVC'
		
		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

			SELECT DISTINCT
				RowID = ci.wBookingRid,
				AgentDisplay = a.wAgentCode_Display,
				BookingType = @sRecType,
				BookingTitle = N'流動登機'+ CHAR(10) + N'時間 : ' + Format (ci.wArrivalTimeToG15nG16,'yyyy-MM-dd HH:mm'),
				BookingDateTime = ci.wArrivalTimeToG15nG16,
				BookingDetail = N'出發地 : '+ da.wCName + CHAR(10) +
								N'航班 : '+ ci.wFlightNo + CHAR(10) +
								N'到達G17/G18時間 : ' + Format (ci.wArrivalTimeToG15nG16,'yyyy/MM/dd HH:mm') + CHAR(10) +
								N'客人名稱 : '+ 
								
								(SELECT STUFF((SELECT CONCAT(',', p.wCName)
									FROM CRM.dbo.ePassengerDetails AS pd
									inner JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
									WHERE pd.wBookingRid = @sRowID                                   
									GROUP BY p.wCName
									FOR XML PATH('')), 1, 1, N''))

			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingCheckInService AS ci ON eb.RowID = ci.wBookingRid AND ci.wStatus = 'A' AND ci.wBookingRid = @sRowID
			LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = ci.wDepartAirport
			--WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND ci.wArrivalTimeToG15nG16 BETWEEN @pFmDate AND @pToDate
		End	
	
----簽證
	IF @sRecType = 'VISA'

		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

            SELECT DISTINCT
                RowID = visa.wBookingRid,
                AgentDisplay = a.wAgentCode_Display,
                BookingType = 'VISA',
				BookingTitle = N'簽證服務'+ CHAR(10) + N'時間 : ' + Format (visa.wApplyDt,'yyyy-MM-dd HH:mm'),
				BookingDateTime = visa.wApplyDt,
				BookingDetail = CASE WHEN visa.wPlaceOfIssue ='' THEN ''
									WHEN visa.wPlaceOfIssue IS NOT NULL THEN (N'簽發地 : '+ region.wTitle + CHAR(10) ) END +
								N'客人名稱 : '+ 
								(SELECT STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
			                       inner JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                   WHERE pd.wBookingRid = @sRowID                                 
								   GROUP BY p.wCName
                                   FOR XML PATH('')), 1, 1, N''))
			
			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingVisa AS visa ON eb.RowID = visa.wBookingRid AND visa.wBookingRid = @sRowID
            Left JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'ID_ISSUE_PLACE' AND (visa.wPlaceOfIssue ='' or visa.wPlaceOfIssue = region.wCode)

		END	

----機場貴賓服務
	IF @sRecType = 'PICKUP_SERVICE'
	
		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

            SELECT DISTINCT
                RowID = pu.wBookingRid,
                AgentDisplay = a.wAgentCode_Display,
                BookingType = 'PICKUP_SERVICE',
				BookingTitle = N'機場貴賓服務'+ CHAR(10) + N'時間 : ' + Format (pu.wApplyDt,'yyyy-MM-dd HH:mm'),
				BookingDateTime = pu.wApplyDt,
				BookingDetail = N'服務 : '+ 
								CASE WHEN pu.wServiceType = 'PU' THEN N'接機' 
									WHEN  pu.wServiceType = 'DO' THEN N'送機'
									WHEN  pu.wServiceType = 'EC' THEN N'快速通關' END
									+ CHAR(10) +
								N'航班 : '+ pu.wFlightNo + CHAR(10) +
								N'出發地 : '+ da.wCName + CHAR(10) +
								N'出發時間 : ' + Format (pu.wDepartDt,'yyyy-MM-dd HH:mm') + CHAR(10) +
								N'目的地 : '+ aa.wCName + CHAR(10) +
								N'抵達時間 : ' + Format (pu.wArrivalDt,'yyyy-MM-dd HH:mm') + CHAR(10) +
								N'客人名稱 : '+ 
								
								(SELECT STUFF((SELECT CONCAT(',', p.wCName)
                                   FROM CRM.dbo.ePassengerDetails AS pd
			                       inner JOIN CRM.dbo.mPerson AS p ON p.RowID = pd.wPersonRid AND pd.wStatus = 'A'
                                   WHERE pd.wBookingRid = @sRowID                                 
								   GROUP BY p.wCName
                                   FOR XML PATH('')), 1, 1, N''))
			
			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
            INNER JOIN CRM.dbo.eBookingPickUpService AS pu ON eb.RowID = pu.wBookingRid AND pu.wBookingRid = @sRowID
            LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pu.wDepartAirport
            LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pu.wDestination
            --WHERE pu.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND pu.wApplyDt BETWEEN @pFmDate AND @pToDate
		END	

----警察開路
	IF @sRecType = 'LEADING_SERVICE'

		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

            SELECT 
                RowID = police.wBookingRid,
                AgentDisplay = a.wAgentCode_Display,
                BookingType = 'LEADING_SERVICE',
				BookingTitle = N'警察開路'+ CHAR(10) + N'時間 : ' + Format (police.wStartDt,'yyyy-MM-dd HH:mm'),
				BookingDateTime = police.wStartDt,
				BookingDetail = N'地區 : '+ region.wTitle + CHAR(10) +
				 				N'日期 : '+ Format (police.wStartDt,'yyyy-MM-dd HH:mm') + CHAR(10) +
								N'警察數量  : '+ (CAST(police.wNoofPolice as varchar(10)) + N'人')

			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn 
            INNER JOIN CRM.dbo.eBookingLeading AS police ON eb.RowID = police.wBookingRid 
			AND police.wStatus = 'A' 
			AND police.wStartDt != '0001-01-01' 
			AND police.wBookingRid = @sRowID
            LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = police.wRegion
            --WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND lead.wStartDt BETWEEN @pFmDate AND @pToDate
		END	

----導遊預訂
	IF @sRecType = 'TOUR'

		BEGIN
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

			SELECT 
				RowID = tg.wBookingRid,
				AgentDisplay = a.wAgentCode_Display,
				BookingType = 'TOUR',
				BookingTitle = N'導遊服務'+ CHAR(10) + N'時間 : ' + Format (tg.wStartDt,'yyyy-MM-dd HH:mm'),
				BookingDateTime = tg.wStartDt,
				BookingDetail = N'地區 : '+ region.wTitle + CHAR(10) +
				 				N'時間 : '+ Format (tg.wStartDt,'yyyy-MM-dd HH:mm') + N' - ' + FORMAT (tg.wEndtDt,'yyyy-MM-dd HH:mm')


			FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
				INNER JOIN CRM.dbo.eBookingTourGuide AS tg ON eb.RowID = tg.wBookingRid 
				AND tg.wStartDt != '0001-01-01' AND tg.wEndtDt != '0001-01-01'
				AND tg.wBookingRid  = @sRowID
				LEFT JOIN CRM.dbo.mLookUp AS region ON region.wLangCd = 'zh-TW' AND region.wType = 'REGION' AND region.wCode = tg.wRegion
				--WHERE tg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND tg.wStartDt BETWEEN @pFmDate AND @pToDate
		END	

----Limo預訂 
	IF @sRecType = 'LIMO'

		BEGIN
			SET @sCount = 0

				SELECT 
					elo.RowID, elo.wOrderID, elo.wAgentCodeIn, elo.wEndDate, elo.wServiceTime, elo.wNumPassengers, elo.wPassengerLst, elo.wDomainCd, elo.wStatus
				INTO #sLimoOrder
				FROM RollsMary.dbo.eLimoOrder AS elo WITH (NOLOCK) 
				WHERE 
						elo.wStatus NOT IN ('CANCELLED','FAILED')
						AND elo.wOrderID = @sRowID

				-- Get eLimoOrderDtl
				CREATE TABLE #tempLIMORoute (
					RowID					BIGINT,
					wCheckpointTitle		NVARCHAR(100),
					wArrivedSeqNo			int,
					wRoute					NVARCHAR(4000)
				)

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
				FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN #sLimoOrder AS elo ON a.wAgentCodeIn = elo.wAgentCodeIn
				INNER JOIN RollsMary.dbo.eLimoOrderDtl AS elods ON elods.wLimoOrderRid = elo.RowID
				Order by RowID, wArrivedSeqNo
	
	
				SELECT @sCount = count(1) FROM #tempLIMORoute trt

				IF (@sCount > 0)
					BEGIN 
						;WITH cteLimoRoute
						AS
						(
							-- Anchor member definition
							SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(4000), e.wCheckpointTitle) AS wRoute
							FROM #tempLIMORoute AS e
							WHERE e.wArrivedSeqNo=1
							UNION ALL
							---- Recursive member definition
							SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(4000), CONCAT(lr.wRoute,' > ',e.wCheckpointTitle)) AS wRoute
							FROM #tempLIMORoute AS e
							INNER JOIN cteLimoRoute AS lr ON e.RowID=lr.RowID AND e.wArrivedSeqNo=lr.wArrivedSeqNo + 1
						)
						,cteLimoRouteUpdate AS (
							SELECT rn.wRowID, 1 AS wArrivedSeqNo, rn.wRoute 
							FROM
								(SELECT (ROW_NUMBER() OVER (PARTITION BY e.RowID ORDER BY e.wArrivedSeqNo DESC)) AS wRowNum, e.ROWID AS wRowID, e.wRoute
									FROM cteLimoRoute e) AS rn
							WHERE rn.wRowNum=1
						)
						UPDATE tlr
							SET tlr.wRoute = rupd.wRoute
							FROM cteLimoRouteUpdate rupd
							INNER JOIN #tempLIMORoute tlr ON tlr.RowID = rupd.wRowID AND tlr.wArrivedSeqNo = 1	
	
					END 

				INSERT INTO #sRtnTable
				(
					RowID,
					AgentDisplay,
					BookingType,
					BookingTitle,
					BookingDateTime,
					BookingDetail
				)


				SELECT RowID = elo.wOrderID,
					AgentDisplay = a.wAgentCode_Display,
					BookingType = 'LIMO',
					BookingTitle = N'轎車接送' + CHAR(10) +  N'時間 : ' + Format (elo.wServiceTime,'yyyy-MM-dd HH:mm'),
					BookingDateTime = elo.wServiceTime,
					BookingDetail = 
			
					CONCAT(
					N'地區：' ,(CASE WHEN (elo.wDomainCd = 'BDMACAU') THEN N'澳門' 
							WHEN (elo.wDomainCd = 'CSDEPT') THEN N'澳門' 
							WHEN (elo.wDomainCd = 'MACAU') THEN N'澳門' 
							WHEN (elo.wDomainCd = 'MANILA') THEN N'馬尼拉' 
							WHEN (elo.wDomainCd = 'MDMACAU') THEN N'澳門' 
							ELSE N'其他' END),CHAR(10),
				 
					N'預約時間：', FORMAT(elo.wServiceTime, 'yyyy-MM-dd HH:mm'), CHAR(10), 
					N'行程：', elod.wRoute, CHAR(10),
					N'客人：', elo.wPassengerLst)
	
				FROM RollsMary.dbo.mAgent AS a
				INNER JOIN #sLimoOrder AS elo ON a.wAgentCodeIn = elo.wAgentCodeIn
				INNER JOIN #tempLIMORoute AS elod ON elod.RowID = elo.RowID AND elod.wArrivedSeqNo = 1
		END

----船票 
	IF @sRecType = 'FERRY'

		BEGIN
			CREATE TABLE #tFerryRoute
				(
				RowID BIGINT,
				wTitle NVARCHAR(3000)
				)

				INSERT INTO #tFerryRoute
				(
					RowID,
					wTitle
				)

					SELECT 
						RowId = r.RowID,
						wTitle = CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle)
					FROM CRM.dbo.mRoute AS r
					INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = r.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
					INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = r.wRouteTo AND luTo.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luTo.wType = 'FERRY_ROUTE_LOCATION'
			


				INSERT INTO #sRtnTable
				(
					RowID,
					AgentDisplay,
					BookingType,
					BookingTitle,
					BookingDateTime,
					BookingDetail
				)

				SELECT 
					RowID = bf.wBookingRid,
					AgentDisplay = a.wAgentCode_Display,
					BookingType = 'FERRY',
					BookingTitle = N'渡輪服務'+ CHAR(10) + N'時間 : ' + Format (bf.wDepartDt,'yyyy-MM-dd HH:mm'),
					BookingDateTime = bf.wDepartDt,
					BookingDetail = N'航線 : '+ fr.wTitle + CHAR(10) +
									N'艙等 : ' + class.wTitle + ' ' + (Cast (bf.wQuantity AS VARCHAR(10))) + N' 張'+ CHAR(10) +
				 					N'航班時間 : '+ Format (bf.wDepartDt,'yyyy-MM-dd HH:mm')


					FROM RollsMary.dbo.mAgent AS a 
						INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
						INNER JOIN CRM.dbo.eBookingFerry AS bf ON eb.RowID = bf.wBookingRid 
						AND bf.wBookingRid  = @sRowID
						LEFT JOIN #tFerryRoute AS fr ON fr.RowID = bf.wRouteRid
						LEFT JOIN crm.dbo.mLookUp class ON class.wCode = bf.wClassCd AND class.wType = 'FERRY_CLASS' AND class.wLangCd = 'zh-tw'
						WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		END	


----庫存的銷售單
	IF @sRecType = 'STOCKSALES'

		BEGIN
	    
			INSERT INTO #sRtnTable
			(
				RowID,
				AgentDisplay,
				BookingType,
				BookingTitle,
				BookingDateTime,
				BookingDetail
			)

			  SELECT 
				RowID = ss.RowID,
				AgentDisplay = a.wAgentCode_Display,
				BookingType = 'STOCKSALES',
				BookingTitle = N'禮遇'+ CHAR(10) + N'時間 : ' + Format (ss.wSalesDt,'yyyy-MM-dd HH:mm'),
				BookingDateTime = ss.wSalesDt,
				BookingDetail = N'內容  : '+ CHAR(10) +
					(SELECT  
					STRING_AGG(item.wCName + ' X ' + ( CAST (ssd.wQty AS VARCHAR(10))), CHAR(10))  AS A
						FROM CRM.dbo.eStockSalesDtl AS ssd 
						INNER JOIN CRM.dbo.eStockSales ss ON ssd.wStockSalesRid = ss.RowID
						AND ss.RowID  = @sRowID
						INNER JOIN crm.dbo.mItem AS item ON item.RowID = ssd.wItemRid )
				FROM RollsMary.dbo.mAgent AS a 
				INNER JOIN CRM.dbo.eStockSales AS ss ON a.wAgentCodeIn = ss.wDebitAgentCodeIn
				AND ss.RowID  = @sRowID

		END


	/*
	DECLARE @sResult TABLE (
		
		RowID				BIGINT,
		AgentDisplay		NVARCHAR(200),
		BookingType			VARCHAR(30),
		BookingTitle		NVARCHAR(500),
		BookingDateTime		DATETIME2(7),
		BookingDetail		NVARCHAR(2000)
	)

	SELECT * from @sResult;
	RETURN;
	--*/
	
	-- pseudo result

	SELECT RowID,
			AgentDisplay,
			BookingType,
			BookingTitle,
			BookingDateTime,
			BookingDetail FROM #sRtnTable

	
	IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
    DROP TABLE #tHeliRoute;

	IF OBJECT_ID('tempdb..#tFerryRoute') IS NOT NULL
    DROP TABLE #tFerryRoute;

	IF OBJECT_ID('tempdb..#tFlightRoute') IS NOT NULL
	DROP TABLE #tFlightRoute
	
	IF OBJECT_ID('tempdb..#tPPRoute') IS NOT NULL
	DROP TABLE #tPPRoute
	
	IF OBJECT_ID('tempdb..#sRtnTable') IS NOT NULL
    DROP TABLE #sRtnTable;

	IF OBJECT_ID('tempdb..#tempLIMORoute') IS NOT NULL
	DROP TABLE #tempLIMORoute;

	IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
	DROP TABLE #sLimoOrder;


END
GO
