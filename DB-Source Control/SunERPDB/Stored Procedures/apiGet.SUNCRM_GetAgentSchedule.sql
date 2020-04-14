SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


-- 1.12 GetAgentSchedule
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentSchedule]
	@pAgentCodeIn	VARCHAR(14)
-- Example exec
-- exec [apiGet].[SUNCRM_GetAgentSchedule] '1000010180';
AS
BEGIN
	SET NOCOUNT ON;
	
	IF @@TRANCOUNT = 0
		SET TRANSACTION ISOLATION LEVEL SNAPSHOT;
	
	Declare @tmpRtn TABLE  (
		wSet			VARCHAR(10),
		wDatetime		DATETIME2,
		wEndDatetime	DATETIME2,
		wCategory		VARCHAR(50), -- BOOKING / EVENT / APPOINTMENT
		wCategoryName	NVARCHAR(200),
		wLocationName	NVARCHAR(100) DEFAULT '',
		wRemark			NVARCHAR(2000),
		wStatus			VARCHAR(50)
	)
	--Select * from @tmpRtn RETURN
	

	CREATE TABLE #tmpRtn (
		RowID			BIGINT IDENTITY(1,1) PRIMARY KEY,
		wSet			VARCHAR(10),
		wDatetime		DATETIME2,
		wEndDatetime	DATETIME2,
		wCategory		VARCHAR(50), -- BOOKING / EVENT / APPOINTMENT
		wCategoryName	NVARCHAR(200),
		wReqCounterRid	BIGINT,	
		wLocationName	NVARCHAR(100) DEFAULT '',
		wRemark			NVARCHAR(2000),
		wStatus			VARCHAR(50)
	)

	DECLARE
		@vNowDate DATE = dbo.fnUTC8Now();

	-- 船票
	INSERT INTO
		#tmpRtn (wDatetime, wEndDatetime, wCategory, wCategoryName, wReqCounterRid, wLocationName, wRemark, wStatus)
	SELECT
		bf.wDepartDt, bf.wDepartDt, 'BOOKING', N'船', b.wReqCounterRid, '',
		wRemark = CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle), 
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingFerry bf ON b.RowID = bf.wBookingRid
	LEFT JOIN
		CRM.dbo.mRoute r ON bf.wRouteRid = r.RowID
	LEFT JOIN
		CRM.dbo.mLookUp luTo ON luTo.wLangCd = 'zh-TW' AND luTo.wType = 'FERRY_ROUTE_LOCATION' AND luTo.wCode = r.wRouteTo
	LEFT JOIN
		CRM.dbo.mLookUp luFrom ON luFrom.wLangCd = 'zh-TW' AND luFrom.wType = 'FERRY_ROUTE_LOCATION' AND luFrom.wCode = r.wRouteFrom
	WHERE
		bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 直昇機
	SELECT
		bf.wDepartDt, bf.wDepartDt, 'BOOKING', N'直昇機', b.wReqCounterRid,  '',
		wRemark = CONCAT(luFrom.wTitle, CASE WHEN r.wIsTwoWay = 'Y' THEN '<->' ELSE '->' END, luTo.wTitle), 
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingHeli bf ON b.RowID = bf.wBookingRid
	LEFT JOIN
		CRM.dbo.mRoute r ON bf.wRouteRid = r.RowID
	LEFT JOIN
		CRM.dbo.mLookUp luTo ON luTo.wLangCd = 'zh-TW' AND luTo.wType = 'HELICOPTER_ROUTE_LOCATION' AND luTo.wCode = r.wRouteTo
	LEFT JOIN
		CRM.dbo.mLookUp luFrom ON luFrom.wLangCd = 'zh-TW' AND luFrom.wType = 'HELICOPTER_ROUTE_LOCATION' AND luFrom.wCode = r.wRouteFrom
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 門票
	SELECT
		bf.wShowDt, bf.wShowDt, 'BOOKING', N'門票', b.wReqCounterRid, '',
		wRemark = s.wName,
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingShow bf ON b.RowID = bf.wBookingRid
	INNER JOIN
		CRM.dbo.mShow s ON bf.wShowRid = s.RowID
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 餐廳
	SELECT
		bf.wBookingDt, bf.wBookingDt, 'BOOKING', N'餐飲', b.wReqCounterRid, '',
		wRemark = CONCAT(r.wName, CASE WHEN bf.wNoOfPpl > 0 THEN CONCAT(', ', bf.wNoOfPpl, N'人') ELSE N'' END), 
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingRestaurant bf ON b.RowID = bf.wBookingRid
	LEFT JOIN
		CRM.dbo.mRestaurant r ON bf.wRestaurantRid = r.RowID
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 機票
	SELECT
		firstR.wTakeOffDt, firstR.wTakeOffDt, 'BOOKING', N'飛機', b.wReqCounterRid, '',
		-- 呢到應該要拎頭尾航班資料, 再補
		wRemark = aD.wCName + CASE WHEN firstR.wDepartureAirportRid != firstR.wArrivalAirportRid THEN N'->' + aA.wCName ELSE '' END,
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingAirTicket bf ON b.RowID = bf.wBookingRid
	LEFT JOIN
		CRM.dbo.eAirTicketRouteDtl firstR ON firstR.wType = 'AIRTICKET' AND firstR.wStatus = 'A' AND firstR.wLine = 1 AND bf.RowID = firstR.wTypeRid
	LEFT JOIN
		CRM.dbo.mAirport aD ON firstR.wDepartureAirportRid = aD.RowID
	LEFT JOIN
		crm.dbo.mAirport aA ON firstR.wArrivalAirportRid = aA.RowID
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 私人飛機
	SELECT
		firstR.wTakeOffDt, firstR.wTakeOffDt, 'BOOKING', N'私人飛機', b.wReqCounterRid, '',
		-- 呢到應該要拎頭尾航班資料, 再補
		wRemark = aD.wCName + CASE WHEN firstR.wDepartureAirportRid != firstR.wArrivalAirportRid THEN N'->' + aA.wCName ELSE '' END,
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingPrivatePlane bf ON b.RowID = bf.wBookingRid
	LEFT JOIN
		CRM.dbo.eAirTicketRouteDtl firstR ON firstR.wType = 'AIRTICKET' AND firstR.wStatus = 'A' AND firstR.wLine = 1 AND bf.RowID = firstR.wTypeRid
	LEFT JOIN
		CRM.dbo.mAirport aD ON firstR.wDepartureAirportRid = aD.RowID
	LEFT JOIN
		crm.dbo.mAirport aA ON firstR.wArrivalAirportRid = aA.RowID
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 接機
	SELECT
		bf.wArrivalDt, bf.wArrivalDt, 'BOOKING', N'接機', b.wReqCounterRid, '',
		wRemark = '',
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingPickUpService bf ON b.RowID = bf.wBookingRid
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 登機
	SELECT
		bf.wArrivalDt, bf.wArrivalDt, 'BOOKING', N'登機', b.wReqCounterRid, '',
		wRemark = '',
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingCheckInService bf ON b.RowID = bf.wBookingRid
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 開路
	SELECT
		bf.wStartDt, bf.wStartDt, 'BOOKING', N'警察開路', b.wReqCounterRid, '',
		wRemark = CONCAT(N'地區', lu.wTitle, N'警察數量: ', bf.wNoofPolice),
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingLeading bf ON b.RowID = bf.wBookingRid
	LEFT JOIN
		CRM.dbo.mLookUp lu ON lu.wType = 'REGION' AND lu.wLangCd = 'zh-TW' AND bf.wRegion = lu.wCode
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 導遊
	SELECT
		bf.wStartDt, bf.wEndtDt, 'BOOKING', N'導遊', b.wReqCounterRid, '',
		wRemark = '',
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingTourGuide bf ON b.RowID = bf.wBookingRid
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 酒店
	SELECT
		bf.wStartDate, bf.wEndtDate, 'BOOKING', N'酒店', b.wReqCounterRid, '',
		wRemark = CONCAT(h.wName, ' ', hr.wName),
		CASE WHEN bf.wBookingStatus = 'P' THEN 'PENDING' ELSE 'COMPLETED' END
	FROM
		CRM.dbo.eBooking b
	INNER JOIN
		CRM.dbo.eBookingRoom bf ON b.RowID = bf.wBookingRid
	INNER JOIN
		CRM.dbo.mHotel h ON bf.wHotelRid = h.RowID
	LEFT JOIN
		crm.dbo.mHotelRoom hr ON bf.wHotelRoomRid = hr.RowID
	WHERE
		bf.wStatus = 'A' AND bf.wBookingStatus IN ('P', 'C')
	AND
		b.wReqAgentCodeIn = @pAgentCodeIn
	UNION
	-- 約會
	SELECT
		ct.wDateTo, ct.wDateFrom, 'APPOINTMENT', ct.wContactTypeName, -1, ct.wLocation,
		wRemark = N'',
		'ACCEPT'
	FROM
		CRM.dbo.eContactTran ct
	INNER JOIN
		CRM.dbo.eContactTranParticipant ctp ON ctp.wContactTranRid = ct.RowID
	WHERE
		ct.wStatus = 'A' AND ct.wDateTo >= @vNowDate AND ctp.wStatus = 'A'
	AND
		ctp.wAgentCodeIn = @pAgentCodeIn
	UNION
	-- 節目
	SELECT
		ce.wStartDt, ce.wEndDt, 'EVENT', ce.wName, -1, '',
		wRemark = N'',
		CASE cea.wResponseType 
			WHEN'ATTEND' THEN 'ACCEPT' 
			WHEN 'NOTHING' THEN 'PENDING' 
			ELSE 'REJECT' END
	FROM
		CRM.dbo.eCorpEvent ce
	INNER JOIN
		CRM.dbo.eCorpEventAgent cea ON cea.wCorpEventRid = ce.RowID
	WHERE
		ce.wStatus = 'A' AND ce.wEndDt >= @vNowDate AND cea.wStatus = 'A'
	AND
		cea.wAgentCodeIn = @pAgentCodeIn

	UPDATE 
		tmp
	SET
		wLocationName = c.wCName,
		wSet = CASE WHEN tmp.wDatetime <= @vNowDate THEN 'P' WHEN FORMAT(tmp.wDatetime, 'yyyyMMdd') <= FORMAT(@vNowDate, 'yyyyMMdd') THEN 'C' ELSE 'F' END
	FROM
		#tmpRtn tmp
	INNER JOIN
		CRM.dbo.mServiceCounter sc ON tmp.wReqCounterRid = sc.RowID
	INNER JOIN
		RollsMary.dbo.mCompany c ON sc.wRollexCompNo = c.wCompNo;

	DELETE
		tmp
	FROM
		#tmpRtn tmp
	LEFT JOIN
		(SELECT TOP 10 RowID FROM #tmpRtn WHERE wSet = 'P' ORDER BY wDatetime DESC) AS x ON tmp.RowID = x.RowID
	WHERE
		tmp.wSet = 'P' AND x.RowID IS NULL;
		
		

	SELECT 
		wSet, wDatetime, wEndDatetime, wCategory, wCategoryName, wLocationName, wRemark, wStatus
	FROM 
		#tmpRtn
	ORDER BY
		wDatetime;
	
	DROP TABLE #tmpRtn;	
END
GO
