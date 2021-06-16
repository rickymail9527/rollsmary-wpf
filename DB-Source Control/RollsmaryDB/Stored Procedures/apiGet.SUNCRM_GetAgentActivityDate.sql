SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[SUNCRM_GetAgentActivityDate] (
    /*
		EXEC [test].[SUNCRM_GetAgentActivityDate] '1000024594', '2017-12-08', 0, ''
	*/
    @pAgentCodeIn		VARCHAR(14),
	@pDate				DATE,
    @pErrCode			INT= 0 OUTPUT,
    @pErrMsg			NVARCHAR(200) OUTPUT
)
AS
BEGIN
	 --DBML
	
	--DECLARE @sTmpRtn AS TABLE (
	--	wLastGamingStartDate	DATE,
	--	wLastContactStartDate	DATE,
	--	wLastBookingStartDate	DATE,
	--	wLastComplainStartDate	DATE,
	--	wNextGamingStartDate	DATE,
	--	wNextContactStartDate	DATE,
	--	wNextBookingStartDate	DATE,
	--	wNextComplainStartDate	DATE
	--)

	--SELECT * FROM @sTmpRtn RETURN;
	

	IF (
		SELECT COUNT(1) 
		FROM dbo.mAgent ma
		WHERE ma.wAgentCodeIn = @pAgentCodeIn
		AND ma.wType = 'AGENT'
	) = 0
	BEGIN
		SET @pErrCode = '999'
		SET @pErrMsg = 'Agent not exist.'

		RETURN;
	END
	--------------------------------------------------------------------------
	DECLARE 
		@sLastGamingStartDate	DATE,
		@sLastContactStartDate	DATE,
		@sLastBookingStartDate	DATE,
		@sLastComplainStartDate	DATE,
		@sNextGamingStartDate	DATE,
		@sNextContactStartDate	DATE,
		@sNextBookingStartDate	DATE,
		@sNextComplainStartDate	DATE

	DECLARE 
		@sLastGiftStartDate		DATE,
		@sNextGiftStartDate		DATE
		
	DECLARE
        @sLastBookingRefNo VARCHAR(20),
        @sNextBookingRefNo VARCHAR(20),
        @sLastComplainRefNo VARCHAR(20),
        @sNextComplainRefNo VARCHAR(20);

	--------------------------------------------------------------------------
	-- Gaming
	SELECT TOP 1 @sLastGamingStartDate = CAST(ISNULL(ecwlt.wRealEndTime, ecwlt.wRealStartTime) AS DATE)
	FROM dbo.eCustWinLossTran ecwlt
	INNER JOIN dbo.eRollTran ert
		ON ert.wTranNo = ecwlt.wRollTranNo
	WHERE CAST(ISNULL(ecwlt.wRealEndTime, ecwlt.wRealStartTime) AS DATE) < @pDate
	AND ert.wAgentCodeIn = @pAgentCodeIn
	AND ISNULL(ert.wTelbSessionID, 0) = 0
	ORDER BY CAST(ISNULL(ecwlt.wRealEndTime, ecwlt.wRealStartTime) AS DATE) DESC 

	SELECT TOP 1 @sNextGamingStartDate = CAST(ISNULL(ecwlt.wRealEndTime, ecwlt.wRealStartTime) AS DATE)
	FROM dbo.eCustWinLossTran ecwlt
	INNER JOIN dbo.eRollTran ert
		ON ert.wTranNo = ecwlt.wRollTranNo
	WHERE CAST(ISNULL(ecwlt.wRealEndTime, ecwlt.wRealStartTime) AS DATE) > @pDate
	AND ert.wAgentCodeIn = @pAgentCodeIn
	AND ISNULL(ert.wTelbSessionID, 0) = 0
	ORDER BY CAST(ISNULL(ecwlt.wRealEndTime, ecwlt.wRealStartTime) AS DATE)  

	--------------------------------------------------------------------------
	-- Contact
	SELECT TOP 1 @sLastGiftStartDate = g.wDate
	FROM CRM.dbo.eGift AS g
	WHERE g.wStatus = 'A'
		AND g.wReqAgentCodeIn = @pAgentCodeIn
		AND g.wDate < @pDate
	ORDER BY g.wDate DESC 

	SELECT TOP 1 @sNextGiftStartDate = g.wDate
	FROM CRM.dbo.eGift AS g
	WHERE g.wStatus = 'A'
		AND g.wReqAgentCodeIn = @pAgentCodeIn
		AND g.wDate > @pDate
	ORDER BY g.wDate 

	SELECT TOP 1 @sLastContactStartDate = CASE WHEN (CAST(eac.wContactDateTime AS DATE) > @sLastGiftStartDate OR @sLastGiftStartDate IS NULL) THEN CAST(eac.wContactDateTime AS DATE) ELSE @sLastGiftStartDate END
	FROM dbo.eAgentContact AS eac
	WHERE eac.wAgentCodeIn = @pAgentCodeIn
		AND CAST(eac.wContactDateTime AS DATE) < @pDate
	ORDER BY eac.wContactDateTime DESC 

	SELECT TOP 1 @sNextContactStartDate = CASE WHEN (CAST(eac.wContactDateTime AS DATE) > @sNextGiftStartDate OR @sNextGiftStartDate IS NULL) THEN CAST(eac.wContactDateTime AS DATE) ELSE @sNextGiftStartDate END
	FROM dbo.eAgentContact AS eac
	WHERE eac.wAgentCodeIn = @pAgentCodeIn
		AND CAST(eac.wContactDateTime AS DATE) > @pDate
	ORDER BY eac.wContactDateTime

	--------------------------------------------------------------------------
	-- Booking
	-- 房間（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = ISNULL(br.wStartDate, @sLastBookingStartDate), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingRoom AS br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(br.wStartDate AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(br.wStartDate AS DATE) > @sLastBookingStartDate)
	ORDER BY br.wStartDate DESC, br.RowID DESC;
	-- 房間（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate =  ISNULL(br.wStartDate, @sNextBookingStartDate), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingRoom AS br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(br.wStartDate AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(br.wStartDate AS DATE) < @sNextBookingStartDate)
	ORDER BY br.wStartDate ASC, br.RowID ASC;

	-- 機票（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt), @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingAirTicket AS air
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = air.wBookingRid
	INNER JOIN CRM.dbo.eAirTicketRouteDtl AS ar ON ar.wTypeRid = air.RowID AND ar.wType = 'AIRTICKET' AND ar.wStatus = 'A' AND air.wStatus = 'A' AND ar.wLine = 1 -- 大單第一程航線
	LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A'
	LEFT JOIN CRM.dbo.eAirTicketRouteDtl AS pr ON pr.wTypeRid = pd.RowID AND pr.wType = 'PASSENGER' AND pr.wStatus = 'A' AND pr.wLine = 1 -- 小單第一程航線
	WHERE air.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) AS DATE) > @sLastBookingStartDate)
	ORDER BY ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) DESC, air.RowID DESC;
	-- 機票（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt), @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingAirTicket AS air
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = air.wBookingRid
	INNER JOIN CRM.dbo.eAirTicketRouteDtl AS ar ON ar.wTypeRid = air.RowID AND ar.wType = 'AIRTICKET' AND ar.wStatus = 'A' AND air.wStatus = 'A' AND ar.wLine = 1 -- 大單第一程航線
	LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A'
	LEFT JOIN CRM.dbo.eAirTicketRouteDtl AS pr ON pr.wTypeRid = pd.RowID AND pr.wType = 'PASSENGER' AND pr.wStatus = 'A' AND pr.wLine = 1 -- 小單第一程航線
	WHERE air.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) AS DATE) < @sNextBookingStartDate)
	ORDER BY ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) ASC, air.RowID ASC;

	-- 私人飛機（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(pprd.wTakeOffDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingPrivatePlane AS pp
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pp.wBookingRid
	INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS pprd ON pprd.wBookingPrivatePlaneRid = pp.RowID AND pprd.wLine = 1
	WHERE pp.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(pprd.wTakeOffDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(pprd.wTakeOffDt AS DATE) > @sLastBookingStartDate)
	ORDER BY pprd.wTakeOffDt DESC, pp.RowID DESC;
	-- 私人飛機（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(pprd.wTakeOffDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingPrivatePlane AS pp
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pp.wBookingRid
	INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS pprd ON pprd.wBookingPrivatePlaneRid = pp.RowID AND pprd.wLine = 1
	WHERE pp.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(pprd.wTakeOffDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(pprd.wTakeOffDt AS DATE) < @sNextBookingStartDate)
	ORDER BY pprd.wTakeOffDt ASC, pp.RowID ASC;

	-- 直升機（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(heli.wDepartDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingHeli AS heli
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
	WHERE heli.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(heli.wDepartDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(heli.wDepartDt AS DATE) > @sLastBookingStartDate)
	ORDER BY heli.wDepartDt DESC, heli.RowID DESC;
	-- 直升機（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(heli.wDepartDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingHeli AS heli
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
	WHERE heli.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(heli.wDepartDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(heli.wDepartDt AS DATE) < @sNextBookingStartDate)
	ORDER BY heli.wDepartDt ASC, heli.RowID ASC;

	-- 車務（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(wStartDate, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(CONCAT('LIMO', wOrderID), @sLastBookingRefNo)
	FROM RollsMary.dbo.eLimoOrder
	WHERE wStatus NOT IN ('CANCELLED', 'FAILED ') AND wAgentCodeIn = @pAgentCodeIn
		AND CAST(wStartDate AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(wStartDate AS DATE) > @sLastBookingStartDate)
	ORDER BY wStartDate DESC, RowID DESC;
	-- 車務（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(wStartDate, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(CONCAT('LIMO', wOrderID), @sNextBookingRefNo)
	FROM RollsMary.dbo.eLimoOrder
	WHERE wStatus NOT IN ('CANCELLED', 'FAILED ') AND wAgentCodeIn = @pAgentCodeIn
		AND CAST(wStartDate AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(wStartDate AS DATE) < @sNextBookingStartDate)
	ORDER BY wStartDate DESC, RowID DESC;

	-- 船務（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(bf.wDepartDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingFerry AS bf
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
	WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(bf.wDepartDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(bf.wDepartDt AS DATE) > @sLastBookingStartDate)
	ORDER BY bf.wDepartDt DESC, bf.RowID DESC;
	-- 船務（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(bf.wDepartDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingFerry AS bf
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
	WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(bf.wDepartDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(bf.wDepartDt AS DATE) < @sNextBookingStartDate)
	ORDER BY bf.wDepartDt ASC, bf.RowID ASC;

	-- 餐廳（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(br.wBookingDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingRestaurant As br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(br.wBookingDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(br.wBookingDt AS DATE) > @sLastBookingStartDate)
	ORDER BY br.wBookingDt DESC, br.RowID DESC;
	-- 餐廳（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(br.wBookingDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingRestaurant As br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(br.wBookingDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(br.wBookingDt AS DATE) < @sNextBookingStartDate)
	ORDER BY br.wBookingDt ASC, br.RowID ASC;

	-- 流動登機（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(ci.wArrivalTimeToG15nG16, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingCheckInService AS ci
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid
	WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(ci.wArrivalTimeToG15nG16 AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(ci.wArrivalTimeToG15nG16 AS DATE) > @sLastBookingStartDate)
	ORDER BY ci.wArrivalTimeToG15nG16 DESC, ci.RowId DESC;
	-- 流動登機（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(ci.wArrivalTimeToG15nG16, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingCheckInService AS ci
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid
	WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(ci.wArrivalTimeToG15nG16 AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(ci.wArrivalTimeToG15nG16 AS DATE) < @sNextBookingStartDate)
	ORDER BY ci.wArrivalTimeToG15nG16 ASC, ci.RowId ASC;

	-- 機場貴賓服務（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(ps.wApplyDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingPickUpService AS ps
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ps.wBookingRid
	WHERE ps.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(ps.wApplyDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(ps.wApplyDt AS DATE) > @sLastBookingStartDate)
	ORDER BY ps.wApplyDt DESC, ps.RowID DESC;
	-- 機場貴賓服務（前一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(ps.wApplyDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingPickUpService AS ps
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ps.wBookingRid
	WHERE ps.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(ps.wApplyDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(ps.wApplyDt AS DATE) < @sNextBookingStartDate)
	ORDER BY ps.wApplyDt ASC, ps.RowID ASC;

	-- 警察開路（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(lead.wStartDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingLeading AS lead
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid
	WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(lead.wStartDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(lead.wStartDt AS DATE) > @sLastBookingStartDate)
	ORDER BY lead.wStartDt DESC, lead.RowID DESC;
	-- 警察開路（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(lead.wStartDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingLeading AS lead
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid
	WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(lead.wStartDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(lead.wStartDt AS DATE) < @sNextBookingStartDate)
	ORDER BY lead.wStartDt ASC, lead.RowID ASC;

	-- 導遊（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(tour.wStartDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingTourGuide AS tour
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tour.wBookingRid
	WHERE tour.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(tour.wStartDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(tour.wStartDt AS DATE) > @sLastBookingStartDate)
	ORDER BY tour.wStartDt DESC, tour.RowID DESC;
	-- 導遊（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(tour.wStartDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingTourGuide AS tour
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tour.wBookingRid
	WHERE tour.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(tour.wStartDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(tour.wStartDt AS DATE) < @sNextBookingStartDate)
	ORDER BY tour.wStartDt ASC, tour.RowID ASC;

	--  旅遊套票（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(pkg.wStartDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingTravelPackage AS pkg
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pkg.wBookingRid
	WHERE pkg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(pkg.wStartDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(pkg.wStartDt AS DATE) > @sLastBookingStartDate)
	ORDER BY pkg.wStartDt DESC, pkg.RowID DESC;
	--  旅遊套票（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(pkg.wStartDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingTravelPackage AS pkg
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pkg.wBookingRid
	WHERE pkg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(pkg.wStartDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(pkg.wStartDt AS DATE) < @sNextBookingStartDate)
	ORDER BY pkg.wStartDt ASC, pkg.RowID ASC;

	-- 簽證（前一個預訂）
	SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(visa.wApplyDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	FROM CRM.dbo.eBookingVisa AS visa
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = visa.wBookingRid
	WHERE visa.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(visa.wApplyDt AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR CAST(visa.wApplyDt AS DATE) > @sLastBookingStartDate)
	ORDER BY visa.wApplyDt DESC, visa.RowId DESC;
	-- 簽證（后一個預訂）
	SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(visa.wApplyDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	FROM CRM.dbo.eBookingVisa AS visa
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = visa.wBookingRid
	WHERE visa.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
		AND CAST(visa.wApplyDt AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR CAST(visa.wApplyDt AS DATE) < @sNextBookingStartDate)
	ORDER BY visa.wApplyDt ASC, visa.RowId ASC;

	---- 門票（前一個預訂）
	--SELECT TOP(1) @sLastBookingStartDate = CAST(ISNULL(show.wShowDt, @sLastBookingStartDate) AS DATE), @sLastBookingRefNo = ISNULL(eb.wRefNo, @sLastBookingRefNo)
	--FROM CRM.dbo.eBookingShow AS show
	--INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = show.wBookingRid
	--WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
	--	AND CAST(show.wShowDt AS DATE) < @pDate
	--	AND (@sLastBookingStartDate IS NULL OR CAST(show.wShowDt AS DATE) > @sLastBookingStartDate)
	--ORDER BY show.wShowDt DESC, show.RowID DESC;
	---- 門票（后一個預訂）
	--SELECT TOP(1) @sNextBookingStartDate = CAST(ISNULL(show.wShowDt, @sNextBookingStartDate) AS DATE), @sNextBookingRefNo = ISNULL(eb.wRefNo, @sNextBookingRefNo)
	--FROM CRM.dbo.eBookingShow AS show
	--INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = show.wBookingRid
	--WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn
	--	AND CAST(show.wShowDt AS DATE) > @pDate
	--	AND (@sNextBookingStartDate IS NULL OR CAST(show.wShowDt AS DATE) < @sNextBookingStartDate)
	--ORDER BY show.wShowDt ASC, show.RowID ASC;

	-- 投訴（前一個預訂）
	SELECT TOP(1) @sLastComplainStartDate = CAST(ISNULL(wTranDt, @sLastComplainStartDate) AS DATE), @sLastComplainRefNo = ISNULL(wRefNo, @sLastComplainRefNo)
	FROM CRM.dbo.eComplaint
	WHERE wComplaintStatus != 'CANCEL' AND wAgentCodeIn = @pAgentCodeIn
		AND CAST(wTranDt AS DATE) < @pDate
		AND (@sLastComplainStartDate IS NULL OR CAST(wTranDt AS DATE) > @sLastComplainStartDate)
	ORDER BY wTranDt DESC, RowID DESC;
	-- 投訴（后一個預訂）
	SELECT TOP(1) @sNextComplainStartDate = CAST(ISNULL(wTranDt, @sNextComplainStartDate) AS DATE), @sNextComplainRefNo = ISNULL(wRefNo, @sNextComplainRefNo)
	FROM CRM.dbo.eComplaint
	WHERE wComplaintStatus != 'CANCEL' AND wAgentCodeIn = @pAgentCodeIn
		AND CAST(wTranDt AS DATE) > @pDate
		AND (@sNextComplainStartDate IS NULL OR CAST(wTranDt AS DATE) < @sNextComplainStartDate)
	ORDER BY wTranDt ASC, RowID ASC;



	SELECT wLastGamingStartDate = @sLastGamingStartDate
		   ,wLastContactStartDate = @sLastContactStartDate
		   ,wLastBookingStartDate = @sLastBookingStartDate
		   ,wLastComplainStartDate = @sLastComplainStartDate
		   ,wNextGamingStartDate	= @sNextGamingStartDate
		   ,wNextContactStartDate = @sNextContactStartDate
		   ,wNextBookingStartDate = @sNextBookingStartDate
		   ,wNextComplainStartDate = @sNextComplainStartDate

	--------------------------------------------------------------------------
END


GO
