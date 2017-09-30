
CREATE PROCEDURE [spq].[GetRptCheckBookingExpense]
      @pAgentCodeIn VARCHAR(14),
      @pDebitCounter NVARCHAR(MAX),
      @pFromDt DATETIME2(7),
      @pToDt DATETIME2(7),
      @pLangCd VARCHAR(10) = 'zh-TW',
      @pErrMsg NVARCHAR(200) = '' OUTPUT
AS
BEGIN
	SET NOCOUNT ON;
	IF @@trancount = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;    

	SET @pAgentCodeIn = ISNULL(@pAgentCodeIn, '');
	SET @pDebitCounter = ISNULL(@pDebitCounter, '');
	SET @pLangCd = ISNULL(@pLangCd, 'zh-TW');
	SET @pFromDt = FORMAT(@pFromDt, 'yyyy-MM-dd');
	SET @pToDt = FORMAT(DATEADD(DAY, 1, @pToDt), 'yyyy-MM-dd');

	-- use temp table when report done
	DECLARE @tmpResult AS TABLE (
		wBookingType			NVARCHAR(30),				-- 消費類型
		wRefNo					VARCHAR(30) DEFAULT '',		-- 訂單編號
		wRelatedBookingRefNo	VARCHAR(30) DEFAULT '',		-- 相關訂務
		wDebitCounterRid		BIGINT DEFAULT 0,			-- 扣數場館
		wReqCounterRid			BIGINT DEFAULT 0,			-- 要求場館
		wDebitAgentCodeIn		VARCHAR(14),				-- 扣數戶口 code
		wReqAgentCodeIn			VARCHAR(14),				-- 要求戶口 code
		wTranvalAgencyName		NVARCHAR(100),				-- 供應商名稱
		wOrderNo				NVARCHAR(100),				-- 單號
		wPaymentMethod			VARCHAR(30),				-- 付款方式
		wReceiptNo				NVARCHAR(100),				-- 現金單號
		wTotalCost				NUMERIC(18, 4),				-- 總成本
		wDateString				NVARCHAR(MAX),				-- 日期
		wQuantity				INT,						-- 數量
		wRouteString			NVARCHAR(MAX),				-- 航線
		wTicketType				NVARCHAR(100),				-- 票類型
		wHotel					NVARCHAR(500),				-- 酒店
		wDetail					NVARCHAR(MAX),				-- 明細
		wCustomer				NVARCHAR(MAX),				-- 客人
		wBookingStatus			VARCHAR(30),				-- 訂單狀態
		wRemark					NVARCHAR(MAX),				-- 備註
		wCancelReasonCd			VARCHAR(30),				-- 取消原因 code
		wOtherReason			VARCHAR(200),				-- 其它取消原因			
		wAsstBooker				NVARCHAR(100),				-- 代訂人
		wAsstBookerTel			VARCHAR(100),				-- 代訂人電話
		wAssBookerEmail			NVARCHAR(100),				-- 代訂人電郵
		wDeptFollowedCd			VARCHAR(30),				-- 跟進部門
		wStaffFollowedRid		BIGINT,						-- 跟進同事
		wApprovalAgentCodeIn	VARCHAR(14),				-- 確認戶主/授權人
		wEventCodeRid			BIGINT,						-- 活動代碼
		wReqDepartment			VARCHAR(30),				-- 要求部門
		wReqUserRid				BIGINT,						-- 要求同事
		wTravelPkgRid			BIGINT,						-- 旅遊套票
		wUseBlackCard			NCHAR(1),					-- 黑卡?
		wSameDebitDtCnt			VARCHAR(10),				-- 最終要顯示  '1/wSameDebitDtCnt'
		-- using for joining eExpTran
		wBookingRid				BIGINT DEFAULT -1,
		wBookingDtlRid			BIGINT DEFAULT -1,			-- Passenger or room
		wHotelChangeRid			BIGINT DEFAULT -1			-- For hotel
	);

	DECLARE @vFilterCounter AS TABLE (
		wCounterRid	BIGINT
	);

	IF @pDebitCounter != '' BEGIN
		INSERT INTO 
			@vFilterCounter (wCounterRid)
		SELECT
			CAST(item AS BIGINT)
		FROM
			dbo.fnSplit(@pDebitCounter, ',');
	END

	-- Insert Data to temp table with booking details one by one
	INSERT INTO @tmpResult (
		wBookingType,
		wRefNo,
		wRelatedBookingRefNo,
		wDebitCounterRid,
		wReqCounterRid,
		wDebitAgentCodeIn,
		wReqAgentCodeIn,
		wTranvalAgencyName,
		wOrderNo,
		wPaymentMethod,
		wReceiptNo,
		wTotalCost,
		wDateString,
		wQuantity,
		wRouteString,
		wTicketType,
		wHotel,
		wDetail,
		wCustomer,
		wBookingStatus,
		wRemark,
		wCancelReasonCd,
		wOtherReason,
		wAsstBooker,
		wAsstBookerTel,
		wAssBookerEmail,
		wDeptFollowedCd,
		wStaffFollowedRid,
		wApprovalAgentCodeIn,
		wEventCodeRid,
		wReqDepartment,
		wReqUserRid,
		wTravelPkgRid,
		wUseBlackCard,
		wSameDebitDtCnt,
		wBookingRid,
		wBookingDtlRid,
		wHotelChangeRid
	)
	-- FERRY
	SELECT 
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL, 
		eb.wDebitCounterRid, 
		eb.wReqCounterRid, 
		eb.wDebitAgentCodeIn, 
		eb.wReqAgentCodeIn, 
		wTranvalAgencyName = ta.wName, 
		ferry.wOrderNo, 
		ferry.wPaymentMethod, 
		ferry.wReceiptNo, 
		ferry.wCost, 
		wDateString = CASE WHEN ferry.wDepartDt IS Not NULL THEN FORMAT(ferry.wDepartDt, 'yyyy-MM-dd HH:mm:00') ELSE NULL END, 
		ferry.wQuantity, 
		wRouteString = r.wRouteTitle, 
		wTicketType = ticketType.wName, 
		wHotel = NULL, 
		wDetail = CONCAT(N'艙等: ', lu.wTitle, CHAR(10), N'申請豁免: ', CASE WHEN ferry.wWaived = 'Y' THEN N'是' ELSE N'否' END), 
		wCustomer, 
		ferry.wBookingStatus, 
		ferry.wRemark, 
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker, 
		eb.wAssBookerTel, 
		eb.wAsstBookerEmail, 
		eb.wDeptFollwedCd, 
		eb.wStaffFollwedRid, 
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid, 
		eb.wReqDepartment, 
		eb.wReqUserRid, 
		eb.wTravePkgRid, 
		wUseBlackCard = ferry.wUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingFerry WHERE wStatus = 'A') ferry
	INNER JOIN dbo.eBooking eb ON eb.RowID = ferry.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN (
		SELECT   mr.RowID ,
				CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle
                ELSE lpFrom.wTitle + '->' + lpTo.wTitle END AS wRouteTitle
                FROM     [CRM].[dbo].mRoute mr
                INNER JOIN dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom
                                                AND lpFrom.wLangCd = @pLangCd
                                                AND ( (mr.wVehicle = 'FERRY'
                                                AND lpFrom.wType = 'FERRY_ROUTE_LOCATION')
                                                )
                INNER JOIN dbo.mLookUp lpTo ON lpTo.wCode = mr.wRouteTo
                                            AND lpTo.wLangCd = @pLangCd
                                            AND ( (mr.wVehicle = 'FERRY'
                                                AND lpTo.wType = 'FERRY_ROUTE_LOCATION')
                                                )
				WHERE mr.wStatus = 'A'
	) r ON r.RowID = ferry.wRouteRid
	LEFT JOIN dbo.mLookUp lu ON ferry.wClassCd = lu.wCode AND lu.wType = 'FERRY_CLASS' AND lu.wLangCd = @pLangCd
	LEFT JOIN (
		SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'FERRY_TICKET_TYPE' AND wLangCd = @pLangCd
	) AS ticketType ON ticketType.wCode = ferry.wTicketType
	LEFT JOIN dbo.mTravelAgency ta ON ferry.wTravelAgencyRid = ta.RowID
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- UNION the rest
	---- HELI
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		heli.wOrderNo,
		heli.wPaymentMethod,
		heli.wReceiptNo,
		wTotalCost = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN heli.wCost ELSE (
				SELECT TOP 1 tp.wCost 
				FROM dbo.eTicketPricing AS tp
				WHERE tp.wRouteId = heli.wRouteRid
				  AND tp.wVehicleType = 'HELI'
				  AND tp.wStatus = 'A'
				  AND (
						(tp.wIsSpecialPeriod = 'Y' AND heli.wDepartDt BETWEEN tp.wStartDate AND tp.wEndDate) 
					OR  (tp.wIsSpecialPeriod != 'Y' AND heli.wDepartDt >= tp.wStartDate)
				)
				ORDER BY tp.wUpdDt DESC
			) END,
		wDateString = FORMAT(heli.wDepartDt, 'yyyy-MM-dd'),
		wQuantity = 1,
		wRouteString = r.wRouteTitle,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(N'包機：', CASE heli.wIsCharteredFlight WHEN 'Y' THEN N'是' ELSE N'否' END),
		wCustomer = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN p.wCustomer ELSE (CASE WHEN @pLangCd = 'en-GB' THEN mp.wEName ELSE mp.wCName END) END,
		heli.wBookingStatus,
		heli.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = heli.wUseBlackCardFlag,
		wSameDebitDtCnt = '1',
		eb.RowID,
		wBookingDtlRid = CASE WHEN heli.wIsCharteredFlight = 'Y' THEN -1 ELSE pd.RowID END,
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingHeli WHERE wStatus = 'A') AS heli
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + (CASE WHEN @pLangCd = 'en-GB' THEN p.wEName ELSE p.wCName END) From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN dbo.ePassengerDetails AS pd ON heli.wIsCharteredFlight != 'Y' AND pd.wBookingRid = heli.wBookingRid --非包機，才有可能小單消費
	LEFT JOIN dbo.mPerson AS mp ON pd.wPersonRid = mp.RowID
	LEFT JOIN (			
				SELECT  wCode AS wCode ,
						wTitle AS wName
                FROM    dbo.mLookUp
                WHERE   wType = 'HELICOPTER_BOOKING_LOCATION' AND wLangCd = @pLangCd
                UNION
                SELECT  wCode AS wCode ,
                        wName AS wName
                FROM    dbo.mTravelAgency
                WHERE   wIsHelicopter = 'Y') AS ta ON ta.wCode = heli.wBookingLocation
	LEFT JOIN (
		SELECT  mr.RowID ,
                CASE WHEN wIsTwoWay = 'Y'
                        THEN lpFrom.wTitle + '<->' + lpTo.wTitle
                        ELSE lpFrom.wTitle + '->' + lpTo.wTitle
                END AS wRouteTitle
        FROM dbo.mRoute mr
        INNER JOIN mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom
                                        AND lpFrom.wLangCd = @pLangCd
                                        AND ((mr.wVehicle = 'HELI' AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'))
        INNER JOIN mLookUp lpTo ON lpTo.wCode = mr.wRouteTo
                                    AND lpTo.wLangCd = @pLangCd
                                    AND ( (mr.wVehicle = 'HELI' AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'))
	) AS r ON r.RowID = heli.wRouteRid
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)
	
	---- AIR
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		air.wOrderNo,
		air.wPaymentMethod,
		air.wReceiptNo,
		wTotalCost = pd.wCost,
		wDateString = r.wRouteTime,
		air.wQuantity,
		wRouteString = r.wRouteTitle,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(N'預訂類型', ticketType.wName, char(10), 
						 N'航空公司：', ta.wName, char(10), 
						 N'到期日：', CASE WHEN air.wExpiryDt IS NOT NULL THEN FORMAT(air.wExpiryDt, 'yyyy-MM-dd') ELSE '' END, char(10),
						 r.wFlight, char(10),
						 N'票號：', CASE WHEN ISNULL(pd.wClientTicketNo, '') != '' THEN CONCAT((CASE WHEN @pLangCd = 'en-GB' THEN p.wEName ELSE p.wCName END), '(', pd.wClientTicketNo , ') ') ELSE NULL END
						 ),
		wCustomer = CASE WHEN @pLangCd = 'en-GB' THEN p.wEName ELSE p.wCName END,
		air.wBookingStatus,
		air.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = NULL,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = pd.RowID, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingAirTicket WHERE wStatus = 'A') AS air
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = air.wBookingRid
	LEFT JOIN dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid
	LEFT JOIN dbo.mPerson AS p ON pd.wPersonRid = p.RowID
	--LEFT JOIN(
	--		SELECT
	--			a.wBookingRid,
	--			wCustomer = STUFF(
	--		(SELECT CHAR(10) + p.wCName From dbo.ePassengerDetails pd
	--				INNER JOIN
	--					dbo.mPerson p ON pd.wPersonRid = p.RowID 
	--				WHERE
	--					pd.wBookingRid = a.wBookingRid
	--				FOR XML PATH(''),TYPE)
	--		.value('text()[1]','nvarchar(max)'),1,1,N''),
	--		wTicket = STUFF(
	--		(SELECT CASE WHEN ISNULL(pd.wClientTicketNo, '') != '' THEN CONCAT(p.wCName, '(', pd.wClientTicketNo , ') ') ELSE '' END From dbo.ePassengerDetails pd
	--				INNER JOIN
	--					dbo.mPerson p ON pd.wPersonRid = p.RowID 
	--				WHERE
	--					pd.wBookingRid = a.wBookingRid
	--				FOR XML PATH(''),TYPE)
	--		.value('text()[1]','nvarchar(max)'),1,0,N'')
	--		FROM dbo.ePassengerDetails AS a
	--		GROUP BY a.wBookingRid
	--	) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN (SELECT RowID, wCode, wName FROM dbo.mTravelAgency WHERE wIsAirTic = 'Y' AND wStatus = 'A') AS ta ON air.wTravelAgencyRid = ta.RowID
	LEFT JOIN (
		SELECT
			 a.wTypeRid,
			 wRouteTitle = STUFF(
				(SELECT CHAR(10) + ma1.wName + '>' + ma2.wName 
				 FROM dbo.eAirTicketRouteDtl AS atr
				 LEFT JOIN (SELECT RowID, CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport) AS ma1 ON ma1.RowID = atr.wDepartureAirportRid
				 LEFT JOIN (SELECT RowID, CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport) AS ma2 ON ma2.RowID = atr.wArrivalAirportRid
				 WHERE atr.wTypeRid = a.wTypeRid
				 FOR XML PATH(''), TYPE
				).value('text()[1]','nvarchar(max)'),1,1,N''),
			wRouteTime = STUFF(
				(SELECT CHAR(10) + FORMAT(atr.wTakeOffDt, 'yyyy-MM-dd HH:mm') + '>' + FORMAT(atr.wArrivalDt, 'yyyy-MM-dd HH:mm')
				 FROM dbo.eAirTicketRouteDtl AS atr
				 WHERE atr.wTypeRid = a.wTypeRid
				 FOR XML PATH(''), TYPE
				).value('text()[1]','nvarchar(max)'),1,1,N''),
			wFlight = STUFF(
				(SELECT CHAR(10) + CONCAT(N'第', CAST(atr.wLine AS VARCHAR), N'程航班：', atr.wDepartFlightNo, ', ', atr.wArrivalTerminal)
				 FROM dbo.eAirTicketRouteDtl AS atr
				 WHERE atr.wTypeRid = a.wTypeRid
				 ORDER BY atr.wLine
				 FOR XML PATH(''), TYPE
				).value('text()[1]','nvarchar(max)'),1,1,N'')
			FROM dbo.eAirTicketRouteDtl AS a WHERE wType = 'AIRTICKET' AND wStatus = 'A' GROUP BY a.wTypeRid
	) AS r ON r.wTypeRid = air.RowID
	LEFT JOIN (SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'AIR_TICKET_TYPE' AND wLangCd = @pLangCd) AS ticketType ON ticketType.wCode = air.wFlightType
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- HOTEL & ROOM
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		room.wOrderNo,
		room.wPaymentMethod,
		room.wReceiptNo,
		room.wTotalCost,
		wDateString = CONCAT(N'變動入住日期：', ( 
												CASE hc.wAction
												WHEN 'C'	THEN FORMAT(hc.wNewStartDate, 'yyyy-MM-dd')
												WHEN 'RF'	THEN FORMAT(hc.wOriStartDate, 'yyyy-MM-dd')
												WHEN 'EX'	THEN FORMAT(hc.wOriEndDate, 'yyyy-MM-dd')
												WHEN 'ECI'	THEN FORMAT(hc.wNewStartDate, 'yyyy-MM-dd')
												WHEN 'LC'	THEN FORMAT(hc.wOriStartDate, 'yyyy-MM-dd')
												WHEN 'ECO'	THEN FORMAT(hc.wNewEndDate, 'yyyy-MM-dd')
												ELSE NULL END
												), 
												'  ', 
							 N'變動退房日期：', (
												CASE hc.wAction
												WHEN 'C'	THEN FORMAT(hc.wNewEndDate, 'yyyy-MM-dd')
												WHEN 'RF'	THEN FORMAT(hc.wOriEndDate, 'yyyy-MM-dd')
												WHEN 'EX'	THEN FORMAT(hc.wNewEndDate, 'yyyy-MM-dd')
												WHEN 'ECI'	THEN FORMAT(hc.wOriStartDate, 'yyyy-MM-dd')
												WHEN 'LC'	THEN FORMAT(hc.wNewStartDate, 'yyyy-MM-dd')
												WHEN 'ECO'	THEN FORMAT(hc.wOriEndDate, 'yyyy-MM-dd')
												ELSE NULL END
											   )
							 ),
		wQuantity = NULL,
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = (
			CASE @pLangCd
			WHEN 'en-GB' THEN h.wEname
			ELSE h.wName END
		),
		wDetail = CONCAT(N'動作：', actionType.wName, char(10),  
						 N'房型：', CASE WHEN @pLangCd = 'en-gb' THEN hr.wEname ELSE hr.wName END, CHAR(10), 
						 N'配額類型：', mhr.wName, char(10),
						 N'床類：', bedType.wName, char(10),
						 N'房號：', room.wRoomNo, char(10),
						 N'是否含早餐：', CASE WHEN room.wIncludeBreakfast = 'Y' THEN N'是' ELSE N'否' END, char(10),
						 N'確認號：', room.wConfirmationNo),
		p.wCustomer,
		room.wBookingStatus,
		room.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		room.wUseMemberCard,
		wSameDebitDtCnt = CASE WHEN hca.wCount > 1 THEN CONCAT('1', '/', CAST(hca.wCount AS VARCHAR)) ELSE '1' END,
		hotel.wBookingRid, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = hc.RowID
	FROM dbo.eHotelChange AS hc
	INNER JOIN dbo.eBookingRoom AS room ON hc.wRoomBookingRid = room.RowID
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = room.wBookingRid
	INNER JOIN dbo.eBookingHotel AS hotel ON hotel.RowID = room.wHotelBookingRid
	LEFT JOIN dbo.mHotelRoom AS hr ON hr.RowID = room.wHotelRoomRid
	LEFT JOIN dbo.mHotel AS h ON h.RowID = room.wHotelRid
	LEFT JOIN dbo.mAllotmentGroup AS mhr ON mhr.RowID = room.wAllotmentGroupRid
	LEFT JOIN (SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'HOTEL_BOOKING_ACTION' AND wLangCd = @pLangCd) AS actionType ON actionType.wCode = hc.wAction
	LEFT JOIN (SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'BED_TYPE' AND wLangCd = @pLangCd) AS bedType ON bedType.wCode = room.wBedType
	LEFT JOIN dbo.mTravelAgency AS ta ON hotel.RowID > 0 AND ta.RowID = hotel.wTravelAgencyRid --外館酒店供應商
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	--同一個大單號，同一個動作，扣數日期同一個為一個ORDER
	LEFT JOIN (
			SELECT
				wHotelBookingRid = hotel.RowID,
				hc.wAction,
				wDebitDt = FORMAT(hc.wDebitDt, 'yyyy-MM-dd'),
				wCount = COUNT(*)
			FROM dbo.eHotelChange AS hc
			INNER JOIN dbo.eBookingRoom AS room ON room.RowID = hc.wRoomBookingRid
			INNER JOIN dbo.eBookingHotel AS hotel ON hotel.RowID = room.wHotelBookingRid
			GROUP BY hotel.RowID, hc.wAction, FORMAT(hc.wDebitDt, 'yyyy-MM-dd')
		) AS hca ON hca.wHotelBookingRid = hotel.RowID AND hca.wAction = hc.wAction AND hca.wDebitDt = FORMAT(hc.wDebitDt, 'yyyy-MM-dd')
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- LEADING
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		lead.wOrderNo,
		lead.wPaymentMethod,
		lead.wReceiptNo,
		lead.wTotalCost,
		wDateString = FORMAT(lead.wStartDt, 'yyyy-MM-dd HH:mm'),
		wQuantity = 1,
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(N'地區：', region.wName, CHAR(10), N'警察數量：', lead.wNoofPolice),
		wCustomer = NULL,
		lead.wBookingStatus,
		lead.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = lead.wUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingLeading WHERE wStatus = 'A') As lead
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid
	LEFT JOIN dbo.mTravelAgency AS ta ON ta.RowID = lead.wTravelAgencyRid
	LEFT JOIN (
		SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'REGION' AND wLangCd = @pLangCd
	) AS region ON region.wCode = lead.wRegion
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- VISA
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		visa.wOrderNo,
		visa.wPaymentMethod,
		visa.wReceiptNo,
		visa.wCost,
		wDateString = FORMAT(visa.wApplyDt, 'yyyy-MM-dd'),
		visa.wQuantity,
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CASE WHEN place.wName IS NULL OR place.wName = '' THEN NUll ELSE CONCAT(N'簽發地：', place.wName) END,
		p.wCustomer,
		visa.wBookingStatus,
		visa.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = visa.wUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingVisa WHERE wStatus = 'A') AS visa
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = visa.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN (SELECT wCode, wTitle As wName FROM dbo.mLookUp WHERE wType = 'ID_ISSUE_PLACE' AND wLangCd = @pLangCd) AS place ON place.wCode = visa.wPlaceOfIssue
	LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = visa.wTravelAgencyRid
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- CHECKIN
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		ci.wOrderNo,
		ci.wPaymentMethod,
		ci.wReceiptNo,
		ci.wCost,
		wDateString = FORMAT(ci.wArrivalTimeToG15nG16, 'yyyy-MM-dd HH:mm'),
		ci.wQuantity,
		wRouteString = CONCAT(da.wName, CASE WHEN aa.wName IS NULL OR aa.wName = '' THEN NULL ELSE '->' END, aa.wName),
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(N'行李件數：', CAST(CONVERT(BIGINT, ci.wNoOfBaggage) AS VARCHAR), CHAR(10), 
						 N'貴賓包廂：', CASE WHEN ci.wVIPRoom = 'Y' THEN N'是' ELSE N'否' END, CHAR(10),
						 N'貴賓包廂數量：', 1, CHAR(10),
						 N'坐位要求：', ci.wSeatRequest),
		p.wCustomer,
		ci.wBookingStatus,
		ci.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = NULL,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingCheckInService WHERE wStatus = 'A') AS ci
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = ci.wSupplier
	LEFT JOIN ( SELECT RowID, CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport ) AS da ON da.RowID =ci.wDepartAirport
	LEFT JOIN ( SELECT RowID, CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport ) AS aa ON aa.RowID = ci.wDestination
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- PICKUP
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		pickup.wOrderNo,
		pickup.wPaymentMethod,
		pickup.wReceiptNo,
		pickup.wTotalCost,
		wDateString = FORMAT(pickup.wApplyDt, 'yyyy-MM-dd HH:mm'),
		wQuantity = 1,
		wRouteString = CONCAT(da.wName, CASE WHEN aa.wName IS NULL OR aa.wName = '' THEN NULL ELSE '->' END, aa.wName),
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(N'服務類型：', CASE pickup.wServiceType WHEN 'PU' THEN N'接機' WHEN 'DO' Then N'關機' WHEN 'EC' THEN N'快速通關' ELSE '' END, CHAR(10),
						 N'顯示名稱：', pickup.wDisplayName),
		p.wCustomer,
		pickup.wBookingStatus,
		pickup.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = pickup.wUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingPickUpService WHERE wStatus = 'A') AS pickup
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = pickup.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN dbo.mTravelAgency AS ta ON ta.RowID = pickup.wTravelAgencyRid
	LEFT JOIN ( SELECT RowID, CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport ) AS da ON da.RowID =pickup.wDepartAirport
	LEFT JOIN ( SELECT RowID, CASE WHEN @pLangCd = 'en-GB' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport ) AS aa ON aa.RowID = pickup.wDestination
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- ADDTIONAL EXPENSE
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		CASE WHEN b.wRefNo IS NOT NULL AND b.wRefNo != eb.wRefNo THEN b.wRefNo ELSE NULL END,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		ae.wOrderNo,
		ae.wPaymentMethod,
		ae.wReceiptNo,
		ae.wCost,
		wDateString = NULL,
		wQuantity = 1,
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(CASE WHEN et.wName IS NULL OR et.wName = '' THEN NULL ELSE N'消費類型：' + et.wName + CHAR(10) END, 
						 CASE WHEN est.wName IS NULL OR est.wName = '' THEN NULL ELSE N'消費副類型：' + est.wName + CHAR(10) END,
						 CASE WHEN mr.wName IS NULL OR mr.wName = '' THEN '' ELSE N'餐廳：' + mr.wName END),
		wCustomer = NULL,
		ae.wBookingStatus,
		ae.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = ae.wIsUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eAdditionalExpense WHERE wStatus = 'A') AS ae
	INNER JOIN (SELECT * FROM dbo.eBooking WHERE wBookingType = 'ADDITIONALEXPENSES')  AS eb ON eb.RowID = ae.wBookingRefRid --自己本身
	LEFT JOIN dbo.eBooking AS b ON b.RowID = ae.wBookingRid --相關訂務
	LEFT JOIN dbo.mExpenseType AS et ON et.RowID = ae.wExpenseType
	LEFT JOIN dbo.mExpenseSubtype AS est ON est.RowID = ae.wExpenseSubtype
	LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = ae.wTravelAgencyRid
	LEFT JOIN dbo.mRestaurant mr ON mr.RowID = ae.wRestaurantRid
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- SHOW TICKET
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = '',
		show.wOrderNo,
		show.wPaymentMethod,
		show.wReceiptNo,
		show.wTotalCost,
		wDateString = FORMAT(show.wShowDt, 'yyyy-MM-dd HH:mm'),
		wQuantity = show.wTotalQuantity,
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(CASE WHEN ms.wName IS NULL OR ms.wName = '' THEN NULL ELSE N'表演：' + ms.wName + CHAR(10) END, CASE WHEN bs.wTicket IS NULL OR bs.wTicket = '' THEN NULL ELSE N' 區域：' + bs.wTicket END ),
		wCustomer = NULL,
		show.wBookingStatus,
		show.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = show.wUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingShow WHERE wStatus = 'A') AS show
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = show.wBookingRid
	LEFT JOIN dbo.mShow AS ms ON ms.RowID = show.wShowRid
	LEFT JOIN (
			SELECT
				wBookingShowRid,
				wTicket = STUFF(
			(SELECT N', ' + price.wTicketType + '-' + CAST(pd.wQuantity AS VARCHAR) + N'張  ' From dbo.eBookingShowTicket pd
					INNER JOIN mShowTicketPrice price ON price.RowID = pd.wShowTicketPriceRid
					WHERE pd.wBookingShowRid = a.wBookingShowRid AND pd.wQuantity > 0
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.eBookingShowTicket a
			GROUP BY a.wBookingShowRid
		) bs ON bs.wBookingShowRid = show.RowID
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- TRAVEL PACKAGE
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = '',
		wOrderNo = NULL,
		pkg.wPaymentMethod,
		pkg.wReceiptNo,
		pkg.wTotalCost,
		wDateString = CONCAT(N'出發日期：', FORMAT(pkg.wStartDt, 'yyyy-MM-dd'), ', ', N'結束日期：', FORMAT(pkg.wEndDt, 'yyyy-MM-dd')),
		wQuantity = 1,
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(CASE WHEN dept.wName IS NULL OR dept.wName = '' THEN NULL ELSE N'出發城市：' + dept.wName + CHAR(10) END, 
						 CASE WHEN dest.wName IS NULL OR dest.wName = '' THEN NULL ELSE N'目的地：' + dest.wName + CHAR(10) END,  
						 CASE WHEN bookingType.wBookingTitle IS NULL OR bookingType.wBookingTitle = '' THEN NULL ELSE N'預訂項目：' + bookingType.wBookingTitle END),
		p.wCustomer,
		pkg.wBookingStatus,
		pkg.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = NULL,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingTravelPackage WHERE wStatus = 'A') AS pkg
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = pkg.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN (SELECT wCode, wTitle AS wName FROM [dbo].[mLookUp] WHERE wType = 'CITY' AND wLangCd = @pLangCd) AS dept ON dept.wCode = pkg.wDeptCd
	LEFT JOIN (SELECT wCode, wTitle AS wName FROM [dbo].[mLookUp] WHERE wType = 'CITY' AND wLangCd = @pLangCd) AS dest ON dest.wCode = pkg.wDestCd
	LEFT JOIN (
		SELECT 
			wTravePkgRid,
			wBookingTitle = STUFF(
			(	
				SELECT N', ' + (
					CASE b.wBookingType
					WHEN 'AIRTICKET'		THEN N'機票'
					WHEN 'CHK_IN_SVC'		THEN N'流動登機服務'
					WHEN 'FERRY'			THEN N'船票'
					WHEN 'HELI'				THEN N'直升機票'
					WHEN 'HOTEL'			THEN N'酒店'
					WHEN 'LEADING_SERVICE'	THEN N'警察開路'
					WHEN 'PickUp_SERVICE'	THEN N'機場貴賓服務'
					WHEN 'PP'				THEN N'私人飛機'
					WHEN 'RESTAURANT'		THEN N'餐廳'
					WHEN 'ROOM'				THEN N'房間'
					WHEN 'SHOWTICKET'		THEN N'門票'
					WHEN 'TOUR'				THEN N'導遊'
					WHEN 'Visa'				THEN N'簽證'
					ELSE NULL END
				) 
				FROM (SELECT DISTINCT wTravePkgRid, wBookingType FROM dbo.eBooking WHERE wTravePkgRid > 0) AS b
				WHERE b.wTravePkgRid = a.wTravePkgRid
				FOR XML PATH(''), TYPE
			).value('text()[1]','nvarchar(max)'),1,2,N'')
		FROM eBooking AS a
		WHERE a.wTravePkgRid > 0
		GROUP BY a.wTravePkgRid
	) AS bookingType ON pkg.RowID = bookingType.wTravePkgRid
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- PRIVATE PLANE
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		pp.wOrderNo,
		pp.wPaymentMethod,
		pp.wReceiptNo,
		pp.wTotalCost,
		wDateString = rout.wRouteTime,
		wQuantity = pp.wConfirmPassengerNo,
		wRouteString = rout.wRouteTitle,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT( N'預訂類型：', ticketType.wName, CHAR(10),
						  N'飛機型號：', pp.wPlaneModel, CHAR(10),
						  N'吸煙：', CASE WHEN pp.wIsSmoking = 'Y' THEN N'是' ELSE N'否' END, CHAR(10),
						  N'語言：', pp.wServiceLang, CHAR(10),
						  N'WIFI：', CASE WHEN pp.wHasWifi = 'Y' THEN N'是' ELSE N'否' END, CHAR(10),
						  N'客服人數：', CAST(pp.wNoOfServiceStaff AS VARCHAR)),
		p.wCustomer,
		pp.wBookingStatus,
		pp.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = pp.wIsUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingPrivatePlane WHERE wStatus = 'A') AS pp
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = pp.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN (
		SELECT   RowID AS RowId ,
                                wCode AS wCode ,
                                wName AS wName
                       FROM     mTravelAgency
                       WHERE    wIsPrivatePlane = 'Y'
                       UNION
                       SELECT   RowID AS RowId ,
                                wCode AS wCode ,
                                (
									CASE @pLangCd
									WHEN 'en-GB' THEN h.wEname
									ELSE h.wName END
								) AS wName
                       FROM     mHotel AS h
	) ta ON ta.RowId = pp.wHotelRid OR ta.RowId = pp.wTravelAgencyRid
	LEFT JOIN (
		SELECT 
			a.wBookingPrivatePlaneRid,
			wRouteTitle = STUFF(
				(SELECT CHAR(10) + ma1.wName + '>' + ma2.wName 
				 FROM dbo.ePrivatePlaneRouteDtl AS pprd
				 LEFT JOIN (SELECT RowID, CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport) AS ma1 ON ma1.RowID = pprd.wDepartureAirportRid
				 LEFT JOIN (SELECT RowID, CASE WHEN @pLangCd = 'en-gb' THEN wEName ELSE wCName END AS wName FROM dbo.mAirport) AS ma2 ON ma2.RowID = pprd.wArrivalAirportRid
				 WHERE pprd.wBookingPrivatePlaneRid = a.wBookingPrivatePlaneRid
				 FOR XML PATH(''), TYPE
				).value('text()[1]','nvarchar(max)'),1,1,N''),
			wRouteTime = STUFF(
				(SELECT CHAR(10) + FORMAT(pprd.wTakeOffDt, 'yyyy-MM-dd HH:mm') + '>' + FORMAT(pprd.wArrivalDt, 'yyyy-MM-dd HH:mm')
				 FROM dbo.ePrivatePlaneRouteDtl AS pprd
				 WHERE pprd.wBookingPrivatePlaneRid = a.wBookingPrivatePlaneRid
				 FOR XML PATH(''), TYPE
				).value('text()[1]','nvarchar(max)'),1,1,N'')
		FROM dbo.ePrivatePlaneRouteDtl a
		GROUP BY a.wBookingPrivatePlaneRid
	) AS rout ON rout.wBookingPrivatePlaneRid = pp.RowID
	LEFT JOIN (SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'AIR_TICKET_TYPE' AND wLangCd = @pLangCd) AS ticketType ON ticketType.wCode = pp.wBookingType
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	---- TOUR
	UNION
	SELECT
		wBookingType = eb.wBookingType,
		eb.wRefNo,
		NULL,
		eb.wDebitCounterRid,
		eb.wReqCounterRid,
		eb.wDebitAgentCodeIn,
		eb.wReqAgentCodeIn,
		wTranvalAgencyName = ta.wName,
		tour.wOrderNo,
		tour.wPaymentMethod,
		tour.wReceiptNo,
		wTotalCost = tour.wCost,
		wDateString = CASE WHEN tour.wStartDt IS NOT NULL THEN FORMAT(tour.wStartDt, 'yyyy-MM-dd HH:mm:00') ELSE NULL END, --日期為開始日期
		wQuantity = 1, --數量永遠為1
		wRouteString = NULL,
		wTicketType = NULL,
		wHotel = NULL,
		wDetail = CONCAT(N'地區：', region.wName, CHAR(10),
						 N'語言：', lang.wName, CHAR(10),
						 N'時數：', tour.wPeriod),
		p.wCustomer,
		tour.wBookingStatus,
		tour.wRemark,
		eb.wCancelReasonCd,
		eb.wOtherReason,
		eb.wAsstBooker,
		eb.wAssBookerTel,
		eb.wAsstBookerEmail,
		eb.wDeptFollwedCd,
		eb.wStaffFollwedRid,
		eb.wApprovalAgentCodeIn,
		eb.wEventCodeRid,
		eb.wReqDepartment,
		eb.wReqUserRid,
		eb.wTravePkgRid,
		wUseBlackCard = tour.wIsUseBlackCard,
		wSameDebitDtCnt = '1',
		eb.RowID, 
		wBookingDtlRid = -1, 
		wHotelChangeRid = -1
	FROM (SELECT * FROM dbo.eBookingTourGuide WHERE wStatus = 'A') AS tour
	INNER JOIN dbo.eBooking AS eb ON eb.RowID = tour.wBookingRid
	LEFT JOIN(
			SELECT
				a.wBookingRid,
				wCustomer = STUFF(
			(SELECT N', ' + p.wCName From dbo.ePassengerDetails pd
					INNER JOIN
						dbo.mPerson p ON pd.wPersonRid = p.RowID 
					WHERE
						pd.wBookingRid = a.wBookingRid
					FOR XML PATH(''),TYPE)
			.value('text()[1]','nvarchar(max)'),1,2,N'')
			FROM dbo.ePassengerDetails AS a
			GROUP BY a.wBookingRid
		) AS p ON p.wBookingRid = eb.RowID
	LEFT JOIN dbo.mTravelAgency ta ON ta.RowID = tour.wTravelAgencyRid
	LEFT JOIN (
		SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'REGION' AND wLangCd = @pLangCd
	) AS region ON region.wCode = tour.wRegion
	LEFT JOIN (
		SELECT wCode, wTitle AS wName FROM dbo.mLookUp WHERE wType = 'SPEAK_LANG' AND wLangCd = @pLangCd
	) AS lang ON lang.wCode = tour.wLang
	LEFT JOIN @vFilterCounter fil ON eb.wDebitCounterRid = fil.wCounterRid
	WHERE (@pAgentCodeIn = '' OR eb.wDebitAgentCodeIn = @pAgentCodeIn)
		AND (@pDebitCounter = '' OR fil.wCounterRid IS NOT NULL)
		AND (eb.wDebitDt BETWEEN @pFromDt AND @pToDt OR ISNULL(eb.wCancelDebitDt, '1990-01-01') BETWEEN @pFromDt AND @pToDt)

	SELECT 
		wBookingType = (
			CASE @pLangCd 
			WHEN 'en-GB' THEN UPPER(tmp.wBookingType)
			ELSE ( 
				CASE tmp.wBookingType
				WHEN 'ADDITIONALEXPENSES'	THEN N'其他消費'
				WHEN 'AIRTICKET'			THEN N'機票'
				WHEN 'CHANGEHOTEL'			THEN N'房間'
				WHEN 'CHK_IN_SVC'			THEN N'流動登機'
				WHEN 'FERRY'				THEN N'船票'
				WHEN 'HELI'					THEN N'直升機'
				WHEN 'HOTEL'				THEN N'房間'
				WHEN 'LEADING_SERVICE'		THEN N'警察開路'
				WHEN 'PickUp_SERVICE'		THEN N'機場貴賓服務'
				WHEN 'PP'					THEN N'私人飛機'
				WHEN 'RESTAURANT'			THEN N'餐廳'
				WHEN 'ROOM'					THEN N'房間'
				WHEN 'SHOWTICKET'			THEN N'門票'
				WHEN 'TOUR'					THEN N'導遊服務'
				WHEN 'TRAVEL_PACKAGE'		THEN N'旅遊套票'
				WHEN 'Visa'					THEN N'簽證服務'
				ELSE UPPER(tmp.wBookingType) END
			) END
		),				-- 消費類型
		tmp.wRefNo,		-- 訂單編號
		tmp.wRelatedBookingRefNo,   --相關訂務
		wDebitCounterName = dsc.wName,			-- 扣數場館
		wReqCounterName = rsc.wName,			-- 要求場館
		wDebitAgentCode = aDebit.wAgentCode,
		wDebitAgentName = CASE WHEN @pLangCd = 'en-GB' THEN aDebit.wEName ELSE aDebit.wCName END,				-- 扣數戶口
		wReqAgentCode = aReq.wAgentCode,
		wReqAgentName = CASE WHEN @pLangCd = 'en-GB' THEN aReq.wEName ELSE aReq.wCName END,				-- 要求戶口
		tmp.wTranvalAgencyName,				-- 供應商名稱
		tmp.wOrderNo,				-- 單號
		wPayMethod = (
			CASE tmp.wBookingType
			WHEN 'CHANGEHOTEL' THEN hotelPay.wPayName
			WHEN 'HOTEL' THEN hotelPay.wPayName
			WHEN 'ROOM' THEN hotelPay.wPayName
			Else pay.wPayName END
		),				-- 付款方式
		tmp.wReceiptNo,				-- 現金單號
		wTotalCost = CASE tmp.wBookingStatus WHEN 'RF' THEN -1 * tmp.wTotalCost ELSE tmp.wTotalCost END,				-- 總成本
		tmp.wDateString,				-- 日期
		tmp.wQuantity,						-- 數量
		tmp.wRouteString,				-- 航線
		tmp.wTicketType,				-- 票類型
		tmp.wHotel,				-- 酒店
		wDetail = CASE WHEN ev.wVoucher IS NULL OR ev.wVoucher = '' THEN tmp.wDetail ELSE CONCAT(tmp.wDetail, CHAR(10), N'消費券：', ev.wVoucher) END,				-- 明細
		tmp.wCustomer,				-- 客人
		wBookingStatus = (
			CASE tmp.wBookingStatus
			WHEN 'P'	THEN N'處理中'
			WHEN 'C'	THEN N'完成'
			WHEN 'RF'	THEN N'已退款'
			WHEN 'UQ'	THEN N'不達標'
			ELSE NULL END
		) ,				-- 訂單狀態
		tmp.wRemark,				-- 備註
		wCancelReason = CASE WHEN tmp.wCancelReasonCd = '05' THEN tmp.wOtherReason ELSE cancel.wTitle END,				-- 取消原因 code
		tmp.wAsstBooker,				-- 代訂人
		tmp.wAsstBookerTel,				-- 代訂人電話
		tmp.wAssBookerEmail,				-- 代訂人電郵
		wDeptFollowedName = dFollow.wDeptName,				-- 跟進部門
		wStaffFollowedName = CASE WHEN @pLangCd = 'en-GB' THEN uFollow.wName ELSE uFollow.wCName END,						-- 跟進同事
		wApprovalAgentCode = aApproval.wAgentCode,				-- 確認戶主/授權人
		wApprovalAgentName = CASE WHEN @pLangCd = 'en-GB' THEN aApproval.wEName ELSE aApproval.wCName END,
		wEventCode = CASE WHEN @pLangCd = 'en-GB' THEN code.wEName ELSE code.wCName END,						-- 活動代碼
		wDeptReqName = dReq.wDeptName,				-- 要求部門
		wStaffReqName = CASE WHEN @pLangCd = 'en-GB' THEN uReq.wName ELSE uReq.wCName END,						-- 要求同事
		wTravelPkgRefNo = pkg.wRefNo,						-- 旅遊套票
		wUseBlackCard = (
			CASE tmp.wUseBlackCard
			WHEN 'T' THEN 'Y'
			WHEN 'F' THEN 'N'
			ELSE tmp.wUseBlackCard
			END
		),					-- 黑卡?
		tmp.wSameDebitDtCnt,						-- 最終要顯示  '1/wHotelSameDebitDtCnt'
		wDebitDt = et.wDate,
		et.wAmount,
		et.wAmountActual_CRM,
		et.wExpCategory
	FROM @tmpResult tmp
	INNER JOIN RollsMary.dbo.mAgent aDebit ON tmp.wDebitAgentCodeIn = aDebit.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent aReq ON tmp.wReqAgentCodeIn = aReq.wAgentCodeIn
	INNER JOIN RollsMary.dbo.eExpTran et ON et.wExpGroup IN ('CRM', 'RCRM') AND et.wReferId = CAST(tmp.wBookingRid AS VARCHAR) 
			AND (tmp.wBookingDtlRid = -1 OR tmp.wBookingDtlRid = et.wRefRid) 
			AND (tmp.wHotelChangeRid = -1 OR CAST(tmp.wHotelChangeRid AS VARCHAR(40)) = et.wShopName)
	LEFT JOIN RollsMary.dbo.mAgent aApproval ON aApproval.wAgentCodeIn = tmp.wApprovalAgentCodeIn
	LEFT JOIN dbo.mServiceCounter AS dsc ON tmp.wDebitCounterRid = dsc.RowID
	LEFT JOIN dbo.mServiceCounter AS rsc ON tmp.wDebitCounterRid = rsc.RowID
	LEFT JOIN RollsMary.dbo.mUsr uFollow ON tmp.wStaffFollowedRid = uFollow.RowID
	LEFT JOIN RollsMary.dbo.mUsr uReq ON tmp.wReqUserRid = uReq.RowID
	LEFT JOIN dbo.mEventCode AS code ON code.RowID = tmp.wEventCodeRid
	LEFT JOIN ( --旅遊套票
		SELECT 
			p.RowID,
			p.wBookingRid,
			b.wRefNo
		FROM eBookingTravelPackage p
		INNER JOIN dbo.eBooking b ON b.RowID = p.wBookingRid
	) as pkg ON pkg.RowID = tmp.wTravelPkgRid
	LEFT JOIN ( SELECT   wCode AS wDeptCode ,
                                wTitle AS wDeptName
                       FROM     dbo.mLookUp
                       WHERE    wType = 'DEPARTMENT' AND wLangCd = @pLangCd ) dFollow ON dFollow.wDeptCode = tmp.wDeptFollowedCd
	LEFT JOIN ( SELECT   wCode AS wDeptCode ,
                                wTitle AS wDeptName
                       FROM     dbo.mLookUp
                       WHERE    wType = 'DEPARTMENT' AND wLangCd = @pLangCd ) dReq ON dReq.wDeptCode = tmp.wReqDepartment
	LEFT JOIN (SELECT   wCode AS wPayCode ,
                        wTitle AS wPayName
                FROM    dbo.mLookUp
                WHERE   wType = 'PAYMENT_TYPE' AND wLangCd = @pLangCd) AS pay ON pay.wPayCode = tmp.wPaymentMethod
	LEFT JOIN (SELECT   wCode AS wPayCode ,
                        wTitle AS wPayName
                FROM     dbo.mLookUp
                WHERE    wType = 'PAYMENT_TYPE_HOTEL' AND wLangCd = @pLangCd) AS hotelPay ON hotelPay.wPayCode = tmp.wPaymentMethod
	LEFT JOIN (SELECT   wCode,
                        wTitle
				FROM     dbo.mLookUp
				WHERE    wType = 'CANCEL_REASON' AND wLangCd = @pLangCd ) AS cancel ON cancel.wCode = tmp.wCancelReasonCd
	LEFT JOIN (
			SELECT
					v.wBookingRid,
					wVoucher = STUFF(
				(SELECT N', ' + CAST(m.wVoucherRefNo AS NVARCHAR) From dbo.eVoucher pd
						INNER JOIN dbo.mVoucher m ON m.RowID = pd.wVoucherRid
						WHERE pd.wBookingRid = v.wBookingRid
						FOR XML PATH(''),TYPE)
				.value('text()[1]','nvarchar(max)'),1,2,N'')
				FROM dbo.eVoucher AS v
				GROUP BY v.wBookingRid
			) AS ev ON ev.wBookingRid = tmp.wBookingRid
	ORDER BY tmp.wBookingType, tmp.wRefNo, et.wDate
	;
END