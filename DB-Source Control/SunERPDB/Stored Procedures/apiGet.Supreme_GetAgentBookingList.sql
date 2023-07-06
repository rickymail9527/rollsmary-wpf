SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetAgentBookingList]
(
	/*
	
	Description:
	************
	OP# 44907 會員資訊 - 訂務記錄功能

	Remarks: 
	********
	

	Example Execution:
	******************
	EXEC [apiGet].[Supreme_GetAgentBookingList] '1000010180', 'PAST' 
	
	*/

--DECLARE
	@pAgentCodeIn		VARCHAR(14),
	@pType				VARCHAR(20)  --TODAY/PAST/FUTURE
	
)
AS
BEGIN

	SET NOCOUNT ON;
	---------------------------------------------------------------------------------------------------
	DECLARE

		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sType					VARCHAR(20) = @pType,
		@sTotalCount			INT = 0,
		@sCount					INT = 0,
		@sCurDate				DATETIME2(7) = CAST( GETDATE() AS DATE)

	/*
	DECLARE @sResult TABLE (
		RowNum			BIGINT	IDENTITY(1, 1),
		BookingType		VARCHAR(30),
		RecTitle		NVARCHAR(2000),
		BookingCount	INT,
		BookingDateTime		DATETIME2(7),
		RefNo			VARCHAR(30),
		RecContent		NVARCHAR(2000),
		StartPointStr	NVARCHAR(500),
		EndPointStr		NVARCHAR(500),

		FooterIconLink	VARCHAR(300), -- sp 出path, api 出url
		RecFooter		NVARCHAR(500)
	)

	SELECT * from @sResult;
	RETURN;
	--*/

	CREATE TABLE #sRtnLst
	( 
		RowNum			INT	IDENTITY(1, 1),
		BookingType		VARCHAR(30),
		RecTitle		NVARCHAR(2000),		--Title
		BookingCount	INT,				--客人數
		RefNo			VARCHAR(30),		--訂單編號
		BookingDateTime	DATETIME2(7),		
		RecContent		NVARCHAR(2000),		
		StartPointStr	NVARCHAR(500),		--出發機場Code
		EndPointStr		NVARCHAR(500),		--抵達機場Code

		FooterIconLink	VARCHAR(300), -- sp 出path, api 出url (Icon)
		RecFooter		NVARCHAR(500)		--{航空公司icon}{航空公司}({艙等}){航班}

	);


	--Limo
		BEGIN
			BEGIN
				SELECT 
						elo.RowID, elo.wOrderID, elo.wAgentCodeIn, elo.wEndDate, elo.wServiceTime, elo.wNumPassengers, elo.wPassengerLst, elo.wDomainCd, elo.wStatus
					INTO #sLimoOrder
					FROM RollsMary.dbo.eLimoOrder AS elo WITH (NOLOCK) 
					WHERE elo.wStatus NOT IN ('CANCELLED','FAILED')
					AND elo.wAgentCodeIn = @sAgentCodeIn
				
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
								SELECT e.RowID, e.wArrivedSeqNo, CONVERT(NVARCHAR(4000), CONCAT(lr.wRoute,' -> ',e.wCheckpointTitle)) AS wRoute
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


			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
		
				SELECT 
					BookingType = 'LIMO',
					RecTitle = N'轎車接送',
					BookingCount = elo.wNumPassengers,
					BookingDateTime = Cast (elo.wServiceTime AS DATE),
					RefNo = elo.wOrderID,
					RecContent = CONCAT(elod.wRoute, CHAR(10) , CONVERT(VARCHAR(16),elo.wServiceTime, 20)), 
					StartPointStr = '',
					EndPointStr = '',
					FooterIconLink = '' ,
					RecFooter =''

					FROM #sLimoOrder AS elo 
					INNER JOIN #tempLIMORoute AS elod ON elod.RowID = elo.RowID 
					AND elod.wArrivedSeqNo = 1
					AND elo.wAgentCodeIn = @sAgentCodeIn
					AND ((@sType = 'TODAY' AND   (CAST (elo.wServiceTime AS DATE) = @sCurDate))
					OR  (@sType = 'PAST' AND (CAST (elo.wServiceTime AS DATE) < @sCurDate))
					OR  (@sType = 'FUTURE' AND (CAST (elo.wServiceTime AS DATE) >  @sCurDate))
					)

			
			END
		END	

	--酒店房間
		BEGIN

		CREATE	TABLE #tRoomBCount
		(
			wRoomBookingRid BIGINT,
			BookingCount int
		)

		INSERT #tRoomBCount
		(
		    wRoomBookingRid,
		    BookingCount
		)
			
			SELECT pd.wRoomBookingRid, COUNT (pd.RowID) as BookingCount
			FROM crm.dbo.ePassengerDetails pd 
			INNER JOIN crm.dbo.eBookingRoom br ON pd.wRoomBookingRid = br.RowID
			INNER JOIN crm.dbo.eBooking eb ON eb.RowID = br.wBookingRid
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn AND pd.wPassengerBookingStatus = 'C'
			GROUP BY pd.wRoomBookingRid
		    
			INSERT INTO #sRtnLst
			(
				BookingType,
				RecTitle, 
				BookingCount,
				BookingDateTime,
				RefNo,
				RecContent,
				StartPointStr,
				EndPointStr,
				FooterIconLink ,
				RecFooter
			)
		
			SELECT DISTINCT
				BookingType = 'ROOM',
				RecTitle = N'酒店住宿',
				BookingCount = bc.BookingCount ,
				BookingDateTime = br.wStartDate,
				RefNo = eb.wRefNo,
				RecContent = CONCAT(h.wName, CHAR(10) ,br.wStartDate , N'至', br.wEndtDate, CHAR(10) , hr.wName , N'1間'), 
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = '' ,
				RecFooter =''

			FROM RollsMary.dbo.mAgent AS a 
			INNER JOIN CRM.dbo.eBooking AS eb ON a.wAgentCodeIn = eb.wReqAgentCodeIn
			INNER JOIN CRM.dbo.eBookingRoom AS br ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'  AND eb.wReqAgentCodeIn = @sAgentCodeIn
            INNER JOIN CRM.dbo.eHotelCheckIn AS hci ON hci.wRoomBookingRid = br.RowID AND hci.wStatus = 'A'
            Left JOIN CRM.dbo.mHotel AS h ON h.RowID = hci.wHotelRid AND h.wLangCd = 'zh-TW' 
			LEFT JOIN CRM.dbo.mHotelRoom AS hr ON br.wHotelRoomRid = hr.RowID 
			INNER JOIN #tRoomBCount AS bc ON bc.wRoomBookingRid = br.RowID
            WHERE 
			br.wBookingStatus IN ('C', 'CI','CO') AND 
			br.wEndtDate != '0001-01-01'
				AND ((@sType = 'TODAY' AND br.wStartDate = @sCurDate)
				OR  (@sType = 'PAST' AND br.wEndtDate < @sCurDate)
				OR  (@sType = 'FUTURE' AND br.wStartDate >  @sCurDate)
				)

		END

	--Ferry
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
			
		    
			INSERT INTO #sRtnLst
			(
				BookingType,
				RecTitle, 
				BookingCount,
				BookingDateTime,
				RefNo,
				RecContent,
				StartPointStr,
				EndPointStr,
				FooterIconLink ,
				RecFooter
			)
		
			SELECT DISTINCT
				BookingType = 'FERRY',
				RecTitle = N'渡輪服務',
				BookingCount = bf.wQuantity, 
				BookingDateTime = cast (bf.wDepartDt AS DATE) ,
				RefNo = eb.wRefNo,
				RecContent = CONCAT(fr.wTitle, CHAR(10) ,CONVERT(VARCHAR(16), bf.wDepartDt,20), CHAR(10), luFrom.wTitle, CHAR(10) ,luTo.wTitle),
				StartPointStr = luFrom.wTitle,
				EndPointStr = luTo.wTitle,
				FooterIconLink = 'demo/c51eb728-28d9-460c-8efc-19cafbeb3c6e.jpeg' ,
				RecFooter = CONCAT(ttype.wTitle ,'(' ,class.wTitle,')') 

			FROM CRM.dbo.eBooking AS eb 
			INNER JOIN CRM.dbo.eBookingFerry AS bf ON eb.RowID = bf.wBookingRid AND eb.	wReqAgentCodeIn = @sAgentCodeIn
			INNER JOIN CRM.dbo.mRoute AS r ON bf.wRouteRid = r.RowID
			INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = r.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luFrom.wType = 'FERRY_ROUTE_LOCATION'
			INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = r.wRouteTo AND luTo.wLangCd = 'zh-TW' AND r.wVehicle = 'FERRY' AND luTo.wType = 'FERRY_ROUTE_LOCATION'
			INNER JOIN CRM.dbo.mLookUp AS ttype ON ttype.wCode = bf.wTicketType AND ttype.wLangCd = 'zh-TW' AND ttype.wtype = 'FERRY_TICKET_TYPE'
			INNER JOIN CRM.dbo.mLookUp AS class ON class.wCode = bf.wClassCd AND class.wLangCd = 'zh-TW' AND class.wtype = 'FERRY_CLASS'
		    LEFT JOIN #tFerryRoute AS fr ON fr.RowID = bf.wRouteRid

		    WHERE bf.wBookingStatus IN ('C')

				AND ((@sType = 'TODAY' AND CAST(bf.wDepartDt AS DATE ) = @sCurDate)
				OR  (@sType = 'PAST' AND CAST (bf.wDepartDt AS DATE) < @sCurDate)
				OR  (@sType = 'FUTURE' AND CAST (bf.wDepartDt AS DATE) >  @sCurDate)
				)

		END

	--AirTicket
	    BEGIN
			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
				
					SELECT DISTINCT
					BookingType = 'TICKET',
					RecTitle = N'機票',
					BookingCount = air.wQuantity, 
					--wLine = rout.wLine,
					BookingDateTime = Cast (rout.wTakeOffDt AS DATE),
					RefNo = eb.wRefNo,
					RecContent = CONCAT ( dcity.wTitle , '>' , acity.wTitle , CHAR(10) , FORMAT(rout.wTakeOffDt, 'HH:mm')	
					, '-', FORMAT(rout.wArrivalDt, 'HH:mm')),     
					--		N'{第n程出發地} > {第n程抵達地}'+ CHAR(10) + N'{出發時間} - {抵達時間} ,
					StartPointStr = da.wCName + CHAR(10) + da.wCode,
					--		N'{第n程出發機場}'+ CHAR(10) + N'{出發機場Code}'
					EndPointStr = aa.wCName + CHAR(10) + aa.wCode,
					FooterIconLink = 'demo/c51eb728-28d9-460c-8efc-19cafbeb3c6e.jpeg' ,
					RecFooter = CONCAT(al.wTitle ,' (' ,class.wTitle,N'客位' ,') ',rout.wDepartFlightNo) 
					--		N'{航空公司}({艙等}){航班}'
					FROM CRM.dbo.eAirTicketRouteDtl AS rout 
					INNER JOIN CRM.dbo.ePassengerDetails AS pd ON pd.RowID = rout.wTypeRid AND pd.wStatus = 'A' AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A'
					INNER JOIN CRM.dbo.eBookingAirTicket AS air ON air.wBookingRid = pd.wBookingRid 
					INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= air.wBookingRid
					LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
					LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
					LEFT JOIN crm.dbo.mLookUp AS class ON class.wCode = rout.wClassCd AND class.wtype = 'AIR_CLASS' AND class.wLangCd ='zh-tw'
					LEFT JOIN crm.dbo.mLookUp AS dcity ON dcity.wCode = da.wCity AND dcity.wtype = 'CITY' AND dcity.wLangCd ='zh-tw'
					LEFT JOIN crm.dbo.mLookUp AS acity ON acity.wCode = aa.wCity AND acity.wtype = 'CITY' AND acity.wLangCd ='zh-tw'
					LEFT JOIN crm.dbo.mLookUp AS al ON al.wCode = rout.wAirline AND al.wtype = 'AIRLINES' AND al.wLangCd ='zh-tw'
					WHERE 
					eb.wReqAgentCodeIn = @sAgentCodeIn 
					AND air.wStatus = 'A'
					AND pd.RowID IS NOT NULL
					--AND (CASE WHEN map.wMap = 2 THEN rout.wArrivalDt ELSE rout.wTakeOffDt END) BETWEEN @pFmDate AND @pToDate
					AND air.wBookingStatus IN ('C')
					AND (
					(@sType = 'TODAY' AND CAST(rout.wTakeOffDt AS DATE ) = @sCurDate)
					OR  (@sType = 'PAST' AND CAST (rout.wTakeOffDt AS DATE) < @sCurDate)
					OR  (@sType = 'FUTURE' AND CAST (rout.wTakeOffDt AS DATE) >  @sCurDate)
					)
		End		

	--HELI
		BEGIN
			CREATE TABLE #tHeliRoute
			(
			RowID BIGINT,
			wRouteTitle NVARCHAR(300),
			wfm NVARCHAR(20),
			wto NVARCHAR(20)
			)

			INSERT INTO #tHeliRoute
			(
				RowID,
				wRouteTitle,
				wfm,
				wto
			)

				SELECT 
				RowID=mr.RowID,
				wRouteTitle = CONCAT(luFrom.wTitle, CASE WHEN mr.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle),
				wfm = luFrom.wTitle,
				wto = luTo.wTitle
				FROM CRM.dbo.mRoute AS mr 
				INNER JOIN CRM.dbo.mLookUp AS luFrom ON luFrom.wCode = mr.wRouteFrom AND luFrom.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
				INNER JOIN CRM.dbo.mLookUp AS luTo ON luTo.wCode = mr.wRouteTo AND luTo.wLangCd = 'zh-TW' AND mr.wVehicle = 'HELI' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION'

			INSERT INTO #sRtnLst
			(
				BookingType,
				RecTitle,
				BookingCount,
				BookingDateTime,
				RefNo,
				RecContent,
				StartPointStr,
				EndPointStr,
				FooterIconLink ,
				RecFooter
			)

			SELECT DISTINCT
				BookingType = 'HELI',
				RecTitle = N'直昇機服務',
				BookingCount = heli.wQuantity, 
				BookingDateTime = Cast (heli.wDepartDt AS DATE),
				RefNo = eb.wRefNo,
				RecContent = CONCAT(
					CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wRouteTitle ELSE pr.wRouteTitle END, CHAR(10) ,
					(FORMAT (heli.wDepartDt, 'HH:mm'))
					), 
				StartPointStr = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wfm ELSE pr.wfm END,
				EndPointStr = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN hr.wto ELSE pr.wto END,
				FooterIconLink = '' ,
				RecFooter =''

			FROM CRM.dbo.eBooking AS eb 
			INNER JOIN CRM.dbo.eBookingHeli AS heli ON eb.RowID = heli.wBookingRid AND eb.wReqAgentCodeIn = @sAgentCodeIn
				LEFT JOIN CRM.dbo.ePassengerDetails AS rpd ON heli.wIsCharteredFlight != 'Y' AND rpd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
				LEFT JOIN #tHeliRoute AS hr ON hr.RowID = heli.wRouteRid	-- 大單航線
				LEFT JOIN #tHeliRoute AS pr ON pr.RowID = rpd.wRouteRid	-- 小單航線
				WHERE (CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wBookingStatus ELSE rpd.wPassengerBookingStatus END) IN ('C')  
				AND heli.wBookingStatus IN ('C')
				AND ((@sType = 'TODAY' AND CAST(heli.wDepartDt AS date)  = @sCurDate)
				OR  (@sType = 'PAST' AND CAST(heli.wDepartDt AS date) < @sCurDate)
				OR  (@sType = 'FUTURE' AND CAST(heli.wDepartDt AS date) >  @sCurDate)
				)

		END

	--門票
		BEGIN
    
			CREATE TABLE #tShowTicket
			(
			wBookingShowRid BIGINT,
			wBookingShowTicketRid BIGINT,
			wName nvarchar (50),
			wVenue nvarchar (50),
			wPerformanceDt datetime2 ,
			wTicketType nvarchar (50),
			wQuantity INT,
			wQConcat NVARCHAR(3000))

			INSERT INTO #tShowTicket
			(	wBookingShowRid,
				wBookingShowTicketRid,
				wName,
				wVenue,
				wPerformanceDt,
				wTicketType,
				wQuantity,
				wQConcat
			)

				SELECT 
				wBookingShowRid = ebst.wBookingShowRid,
				wBookingShowTicketRid = ebst.RowId,
				wName= s.wName,
				wVenue = s.wPerformanceArea,
				wPerformanceDt = es.wShowDt,
				wTicketType = stp.wTicketType,
				wQuantity = ebst.wQuantity,
				wQConcat = CONCAT(stp.wTicketType, ' ' ,ebst.wQuantity , N'張 |')
				

				FROM CRM.dbo.eBookingShow es
				INNER JOIN CRM.dbo.eBookingShowTicket ebst ON ebst.wBookingShowRid = es.RowID
				INNER JOIN CRM.dbo.mShow s ON s.RowID = es.wShowRid
				INNER JOIN crm.dbo.mShowTicketPrice stp ON stp.RowID= ebst.wShowTicketPriceRid 
				INNER JOIN CRM.dbo.eBooking eb ON eb.rowID = es.wBookingRid
				AND eb.wReqAgentCodeIn = @sAgentCodeIn
				AND ebst.wQuantity >0

			
				CREATE TABLE #ttypeAndQ (
				wBookingShowRid BIGINT,
				typeAndQ NVARCHAR(3000),
				wConcat NVARCHAR(3000)
				)

				INSERT #ttypeAndQ
				(
					wBookingShowRid,
					wConcat
				)

				SELECT wBookingShowRid , 
				STRING_AGG(wQConcat,char(10)) WITHIN GROUP (ORDER BY wBookingShowTicketRid) AS wConcat 
				FROM #tShowTicket  
				GROUP BY wBookingShowRid

				
				UPDATE #ttypeAndQ
				set
				wConcat	= (LEFT (wConcat, len(wConcat)-1))
				

		INSERT INTO #sRtnLst
		(
			BookingType,
			RecTitle,
			BookingCount,
			BookingDateTime,
			RefNo,
			RecContent,
			StartPointStr,
			EndPointStr,
			FooterIconLink ,
			RecFooter
		)
			
			SELECT DISTINCT
				BookingType = 'SHOWTICKET',
				RecTitle = N'表演門演',
				BookingCount = show.wTotalQuantity, 
				BookingDateTime = Cast (show.wShowDt AS DATE),
				RefNo = eb.wRefNo,
				RecContent = CONCAT(s.wName,CHAR(10), 
									CONVERT (VARCHAR(16),show.wShowDt,20) ,CHAR(10),
									s.wPerformanceArea,
									tnq.wConcat), 
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = '' ,
				RecFooter =''

			FROM CRM.dbo.eBooking AS eb 
				INNER JOIN CRM.dbo.eBookingShow AS show ON eb.RowID = show.wBookingRid AND eb.wReqAgentCodeIn = @sAgentCodeIn
				INNER JOIN CRM.dbo.eBookingShowTicket AS ebst ON show.RowID = ebst.wBookingShowRid
				INNER JOIN CRM.dbo.mShow AS s ON show.wShowRid = s.RowId
				INNER JOIN crm.dbo.mShowTicketPrice AS sp ON sp.RowID = ebst.wShowTicketPriceRid
				INNER JOIN #ttypeAndQ tnq ON tnq.wBookingShowRid = show.RowId
				WHERE show.wBookingStatus IN ('C') 
				AND show.wShowDt != '0001-01-01 00:00:00.0000000'
				AND ((@sType = 'TODAY' AND CAST(show.wShowDt AS date)  = @sCurDate)
				OR  (@sType = 'PAST' AND CAST(show.wShowDt AS date) < @sCurDate)
				OR  (@sType = 'FUTURE' AND CAST(show.wShowDt AS date) >  @sCurDate)
				)

		END		

	-- 餐廳 
		BEGIN
			INSERT INTO #sRtnLst
			(
				BookingType,
				RecTitle,
				BookingCount,
				BookingDateTime,
				RefNo,
				RecContent,
				StartPointStr,
				EndPointStr,
				FooterIconLink ,
				RecFooter
			)
			
			SELECT 
				BookingType = 'RESTAURANT',
				RecTitle = N'餐廳',
				BookingCount = br.wNoOfPpl, 
				BookingDateTime = cast (br.wBookingDt AS DATE),
				RefNo = eb.wRefNo,
				RecContent = CONCAT(r.wName,CHAR(10), 
									CONVERT(VARCHAR(16),br.wBookingDt,20),CHAR(10),
									r.wAddress),
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = '' ,
				RecFooter =''

			FROM CRM.dbo.eBooking AS eb 
				INNER JOIN CRM.dbo.eBookingRestaurant AS br ON eb.RowID = br.wBookingRid AND eb.wReqAgentCodeIn = @sAgentCodeIn
				LEFT JOIN CRM.dbo.mRestaurant AS r ON r.RowID = br.wRestaurantRid
				WHERE br.wBookingStatus IN ('C') 
			
				AND ((@sType = 'TODAY' AND CAST(br.wBookingDt AS date)  = @sCurDate)
				OR  (@sType = 'PAST' AND CAST(br.wBookingDt AS date) < @sCurDate)
				OR  (@sType = 'FUTURE' AND CAST(br.wBookingDt AS date) >  @sCurDate)
				)
		End

	--私人飛機
		Begin
			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
				
				SELECT 
					BookingType = 'PP',
					RecTitle = N'私人飛機',
					BookingCount = pp.wConfirmPassengerNo, 
					BookingDateTime = Cast (rout.wTakeOffDt AS DATE),
					RefNo = eb.wRefNo,
					RecContent = CONCAT ( dcity.wTitle , '>' , acity.wTitle , CHAR(10) , FORMAT(rout.wTakeOffDt, 'HH:mm')	
					, '-', FORMAT(rout.wArrivalDt, 'HH:mm')), 
					--		N'{第n程出發地} > {第n程抵達地}'+ CHAR(10) + N'{出發時間} - {抵達時間} ,
					StartPointStr = da.wCName + CHAR(10) + da.wCode,
					--		N'{第n程出發機場}'+ CHAR(10) + N'{出發機場Code}'
					EndPointStr = aa.wCName + CHAR(10) + aa.wCode,
					FooterIconLink = '' ,
					RecFooter = ''
				FROM CRM.dbo.ePrivatePlaneRouteDtl AS rout 
				INNER JOIN CRM.dbo.eBookingPrivatePlane AS pp ON pp.RowID = rout.wBookingPrivatePlaneRid
				INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= pp.wBookingRid
				LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = rout.wDepartureAirportRid
				LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = rout.wArrivalAirportRid
				LEFT JOIN crm.dbo.mLookUp AS dcity ON dcity.wCode = da.wCity AND dcity.wtype = 'CITY' AND dcity.wLangCd ='zh-tw'
				LEFT JOIN crm.dbo.mLookUp AS acity ON acity.wCode = aa.wCity AND acity.wtype = 'CITY' AND acity.wLangCd ='zh-tw'
				
				WHERE 
				eb.wReqAgentCodeIn = @sAgentCodeIn
				AND pp.wBookingStatus IN ('C')
				AND (
				(@sType = 'TODAY' AND CAST(rout.wTakeOffDt AS DATE ) = @sCurDate)
				OR  (@sType = 'PAST' AND CAST (rout.wTakeOffDt AS DATE) < @sCurDate)
				OR  (@sType = 'FUTURE' AND CAST (rout.wTakeOffDt AS DATE) >  @sCurDate)
				)
		End

	--流動登機
		BEGIN
		
			CREATE TABLE #tairline
			(
			airline NVARCHAR(10)
			)

			INSERT #tairline
			(
				airline
			)
		
			SELECT DISTINCT LEFT(ci.wFlightNo, 2) AS airline FROM CRM.dbo.eBookingCheckInService AS ci  
			INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= ci.wBookingRid  
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn

		
			CREATE TABLE #tairlineName
			(
			airline NVARCHAR(10),
			wTitle NVARCHAR(50)
			)

			INSERT #tairlineName
			(
				airline,
				wTitle
			)
	
			SELECT airline, al.wTitle FROM #tairline LEFT JOIN crm.dbo.mLookUp AS al ON al.wCode = airline AND al.wtype = 'AIRLINES' AND al.wLangCd ='zh-tw'

			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
				
			SELECT 
				BookingType = 'CHK_IN_SVC',
				RecTitle = N'流動登機',
				BookingCount = (SELECT COUNT (rowID) FROM CRM.dbo.ePassengerDetails WHERE wBookingRid = ci.wBookingRid),
				BookingDateTime = cast (ci.wArrivalTimeToG15nG16 AS DATE),
				RefNo = eb.wRefNo,
				RecContent = CONVERT(VARCHAR(16),ci.wArrivalTimeToG15nG16 ,20) ,
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = 'demo/c51eb728-28d9-460c-8efc-19cafbeb3c6e.jpeg' ,
				RecFooter = CONCAT(aname.wTitle,' ', ci.wFlightNo) 
			FROM CRM.dbo.eBookingCheckInService AS ci 
			INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= ci.wBookingRid
			LEFT JOIN #tairlineName AS aname ON aname.airline = (SELECT LEFT (ci.wFlightNo, 2)) 
			WHERE 
			eb.wReqAgentCodeIn = @sAgentCodeIn
			AND ci.wBookingStatus IN ('C')
			AND (
			(@sType = 'TODAY' AND CAST(ci.wArrivalTimeToG15nG16 AS DATE ) = @sCurDate)
			OR  (@sType = 'PAST' AND CAST (ci.wArrivalTimeToG15nG16 AS DATE) < @sCurDate)
			OR  (@sType = 'FUTURE' AND CAST (ci.wArrivalTimeToG15nG16 AS DATE) >  @sCurDate)
			)
		End

	--Visa
		BEGIN
			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
				
			SELECT 
				BookingType = 'VISA',
				RecTitle = N'簽證服務',
				BookingCount = visa.wQuantity,
				BookingDateTime = cast (visa.wApplyDt AS DATE),
				RefNo = eb.wRefNo,
				RecContent = concat ( place.wTitle, N'簽證服務'),
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = '' ,
				RecFooter = ''
			FROM CRM.dbo.eBookingVisa AS visa 
			INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= visa.wBookingRid
			LEFT JOIN crm.dbo.mLookUp place ON visa.wPlaceOfIssue = place.wCode WHERE place.wLangCd = 'zh-tw' AND place.wtype = 'ID_ISSUE_PLACE'
			AND 
			eb.wReqAgentCodeIn = @sAgentCodeIn
			AND visa.wBookingStatus IN ('C')

			AND (
			(@sType = 'TODAY' AND CAST(visa.wApplyDt AS DATE ) = @sCurDate)
			OR  (@sType = 'PAST' AND CAST (visa.wApplyDt AS DATE) < @sCurDate)
			OR  (@sType = 'FUTURE' AND CAST (visa.wApplyDt AS DATE) >  @sCurDate)
			)


		END

    --機場貴賓服務
		BEGIN

			CREATE TABLE #tpuAirline
			(
			airline NVARCHAR(10)
			)

			INSERT #tpuAirline
			(
				airline
			)
		
			SELECT DISTINCT LEFT(pu.wFlightNo, 2) AS airline FROM CRM.dbo.eBookingPickUpService AS pu  
			INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= pu.wBookingRid  
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn

		
			CREATE TABLE #tpuAirlineName
			(
			airline NVARCHAR(10),
			wTitle NVARCHAR(50)
			)

			INSERT #tpuAirlineName
			(
				airline,
				wTitle
			)
	
			SELECT airline, al.wTitle FROM #tpuAirline LEFT JOIN crm.dbo.mLookUp AS al ON al.wCode = airline AND al.wtype = 'AIRLINES' AND al.wLangCd ='zh-tw'

			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
				
				SELECT 
					BookingType = 'PICKUP_SERVICE',
					RecTitle = N'機場貴賓服務',
					BookingCount = pu.wQuantity, 
					BookingDateTime = cast (pu.wApplyDt AS DATE),
					RefNo = eb.wRefNo,
					RecContent = CONCAT ( CASE wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE NULL END, N'服務',  ' ', CONVERT(VARCHAR(16), pu.wApplyDt,20),CHAR(10) ,
					dcity.wTitle , '>' , acity.wTitle , ' ' , CASE wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'送機' WHEN 'EC' THEN N'快速通關' ELSE NULL END,
					CHAR(10) , FORMAT(pu.wDepartDt, 'HH:mm')	, '-', FORMAT(pu.wArrivalDt, 'HH:mm')),    
					--		N'{第n程出發地} > {第n程抵達地}'+ CHAR(10) + N'{出發時間} - {抵達時間} ,
					StartPointStr = da.wCName + CHAR(10) + da.wCode,
					--		N'{第n程出發機場}'+ CHAR(10) + N'{出發機場Code}'
					EndPointStr = aa.wCName + CHAR(10) + aa.wCode,
					FooterIconLink = 'demo/c51eb728-28d9-460c-8efc-19cafbeb3c6e.jpeg' ,
					RecFooter = CONCAT(aname.wTitle ,pu.wFlightNo) 
					--		N'{航空公司}({艙等}){航班}'
				FROM CRM.dbo.eBookingPickUpService AS pu 
				INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= pu.wBookingRid
				LEFT JOIN CRM.dbo.mAirport AS da ON da.RowID = pu.wDepartAirport
				LEFT JOIN CRM.dbo.mAirport AS aa ON aa.RowID = pu.wDepartAirport
				LEFT JOIN crm.dbo.mLookUp AS dcity ON dcity.wCode = da.wCity AND dcity.wtype = 'CITY' AND dcity.wLangCd ='zh-tw'
				LEFT JOIN crm.dbo.mLookUp AS acity ON acity.wCode = aa.wCity AND acity.wtype = 'CITY' AND acity.wLangCd ='zh-tw'
				LEFT JOIN #tpuAirlineName AS aname ON aname.airline = (SELECT LEFT (pu.wFlightNo, 2))
				WHERE 
				eb.wReqAgentCodeIn = @sAgentCodeIn
				AND pu.wBookingStatus IN ('C')
				AND (
				(@sType = 'TODAY' AND CAST(pu.wApplyDt AS DATE ) = @sCurDate)
				OR  (@sType = 'PAST' AND CAST (pu.wApplyDt AS DATE) < @sCurDate)
				OR  (@sType = 'FUTURE' AND CAST (pu.wApplyDt AS DATE) >  @sCurDate)
				)


		END

	--警察開路
		BEGIN
			INSERT INTO #sRtnLst
			(
				BookingType,
				RecTitle, 
				BookingCount,
				BookingDateTime,
				RefNo,
				RecContent,
				StartPointStr,
				EndPointStr,
				FooterIconLink ,
				RecFooter
			)
				
			SELECT 
				BookingType = 'LEADING_SERVICE',
				RecTitle = N'警察開路',
				BookingCount = '1',
				BookingDateTime = cast (l.wStartDt AS DATE),
				RefNo = eb.wRefNo,
				RecContent = concat ( reg.wTitle, N'警察', l.wNoofPolice, N'人',CHAR(10),
								CONVERT(VARCHAR(16), l.wStartDt , 20)),
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = '' ,
				RecFooter = ''
			FROM CRM.dbo.eBookingLeading AS l 
			INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= l.wBookingRid
			LEFT JOIN crm.dbo.mLookUp reg ON l.wRegion = reg.wCode WHERE reg.wLangCd = 'zh-tw' AND reg.wtype = 'REGION'
			AND 
			eb.wReqAgentCodeIn = @sAgentCodeIn
			AND l.wBookingStatus IN ('C')
			AND (
			(@sType = 'TODAY' AND CAST(l.wStartDt AS DATE ) = @sCurDate)
			OR  (@sType = 'PAST' AND CAST (l.wStartDt AS DATE) < @sCurDate)
			OR  (@sType = 'FUTURE' AND CAST (l.wStartDt AS DATE) >  @sCurDate)
			)
		End

	-- 導遊服務
		BEGIN
			INSERT INTO #sRtnLst
				(
					BookingType,
					RecTitle, 
					BookingCount,
					BookingDateTime,
					RefNo,
					RecContent,
					StartPointStr,
					EndPointStr,
					FooterIconLink ,
					RecFooter
				)
				
			SELECT 
				BookingType = 'TOUR',
				RecTitle = N'導遊服務',
				BookingCount = (SELECT COUNT (rowID) FROM CRM.dbo.ePassengerDetails WHERE wBookingRid = tg.wBookingRid),
				BookingDateTime = cast (tg.wStartDt AS DATE),
				RefNo = eb.wRefNo,
				RecContent = concat ( reg.wTitle, N'導遊服務',CHAR(10),
								CONVERT(VARCHAR(16), tg.wStartDt ,20),N'至',CONVERT(VARCHAR(16), tg.wEndtDt , 20)    ) ,
				StartPointStr = '',
				EndPointStr = '',
				FooterIconLink = '' ,
				RecFooter = ''
			FROM CRM.dbo.eBookingTourGuide AS tg 
			INNER JOIN crm.dbo.eBooking as eb ON eb.RowID= tg.wBookingRid
			LEFT JOIN crm.dbo.mLookUp reg ON tg.wRegion = reg.wCode WHERE reg.wLangCd = 'zh-tw' AND reg.wtype = 'REGION'
			AND 
			eb.wReqAgentCodeIn = @sAgentCodeIn
			AND tg.wBookingStatus IN ('C')
			AND (
			(@sType = 'TODAY' AND CAST(tg.wStartDt AS DATE ) = @sCurDate)
			OR  (@sType = 'PAST' AND CAST (tg.wEndtDt AS DATE) < @sCurDate)
			OR  (@sType = 'FUTURE' AND CAST (tg.wStartDt AS DATE) >  @sCurDate)
			)
		End
	
	-- @sTotalCount
	SELECT @sTotalCount = COUNT(1) FROM #sRtnLst srl

	SELECT		
				ROW_NUMBER() OVER (ORDER BY BookingDateTime ) AS RowNum,
				BookingType,
				RecTitle, 
				BookingCount,
				BookingDateTime,
				RefNo,
				RecContent,
				StartPointStr,
				EndPointStr,
				FooterIconLink ,
				RecFooter ,
				@sTotalCount AS TotalCount
				FROM #sRtnLst ORDER BY BookingDateTime

	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
	IF OBJECT_ID('tempdb..#sLimoOrder') IS NOT NULL
        DROP TABLE #sLimoOrder;
    IF OBJECT_ID('tempdb..#tempLIMORoute') IS NOT NULL
        DROP TABLE #tempLIMORoute;
    IF OBJECT_ID('tempdb..#tFerryRoute') IS NOT NULL
        DROP TABLE #tFerryRoute;
    IF OBJECT_ID('tempdb..#tFlightRoute') IS NOT NULL
        DROP TABLE #tFlightRoute;
	IF OBJECT_ID('tempdb..#tHeliRoute') IS NOT NULL
        DROP TABLE #tHeliRoute
	IF OBJECT_ID('tempdb..#tShowTicket') IS NOT NULL
        DROP TABLE #tShowTicket
	IF OBJECT_ID('tempdb..#ttypeAndQ') IS NOT NULL
        DROP TABLE #ttypeAndQ
	IF OBJECT_ID('tempdb..#tairlineName') IS NOT NULL
        DROP TABLE #tairlineName
	IF OBJECT_ID('tempdb..#tairline') IS NOT NULL
        DROP TABLE #tairline
	IF OBJECT_ID('tempdb..#tpuAirlineName') IS NOT NULL
        DROP TABLE #tpuAirlineName
	IF OBJECT_ID('tempdb..#tpuAirline') IS NOT NULL
        DROP TABLE #tpuAirline
	IF OBJECT_ID('tempdb..#tRoomBCount') IS NOT NULL
        DROP TABLE #tRoomBCount

END
GO
