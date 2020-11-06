SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[SUNCRM_GetAgentActivityDate] (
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
	/* --DBML
	
	DECLARE @sTmpRtn AS TABLE (
		wLastGamingStartDate	DATE,
		wLastContactStartDate	DATE,
		wLastBookingStartDate	DATE,
		wLastComplainStartDate	DATE,
		wNextGamingStartDate	DATE,
		wNextContactStartDate	DATE,
		wNextBookingStartDate	DATE,
		wNextComplainStartDate	DATE
	)

	SELECT * FROM @sTmpRtn RETURN;
	
	--*/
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
	-- Complain
	-- 房間（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(br.wStartDate), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingRoom AS br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(br.wStartDate AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR br.wStartDate > @sLastBookingStartDate);
	-- 房間（后一個預訂）
	SELECT @sNextBookingStartDate =  ISNULL(MIN(br.wStartDate), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingRoom AS br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(br.wStartDate AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR br.wStartDate < @sNextBookingStartDate);

	-- 機票（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt)), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingAirTicket AS air
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = air.wBookingRid
	INNER JOIN CRM.dbo.eAirTicketRouteDtl AS ar ON ar.wTypeRid = air.RowID AND ar.wType = 'AIRTICKET' AND ar.wStatus = 'A' AND ar.wLine = 1 -- 大單第一程航線
	LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A' AND air.wStatus = 'A'
	LEFT JOIN CRM.dbo.eAirTicketRouteDtl AS pr ON pr.wTypeRid = pd.RowID AND pr.wType = 'PASSENGER' AND pr.wStatus = 'A' AND pr.wLine = 1 -- 小單第一程航線
	LEFT JOIN CRM.dbo.eBooking AS b ON b.RowID = pd.wBookingRid
	WHERE air.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		AND (eb.wReqAgentCodeIn = @pAgentCodeIn OR b.wReqAgentCodeIn = @pAgentCodeIn)
		AND CAST(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) AS DATE) < @pDate
		AND (@sLastBookingStartDate IS NULL OR ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) > @sLastBookingStartDate)
	-- 機票（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt)), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingAirTicket AS air
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = air.wBookingRid
	INNER JOIN CRM.dbo.eAirTicketRouteDtl AS ar ON ar.wTypeRid = air.RowID AND ar.wType = 'AIRTICKET' AND ar.wStatus = 'A' AND ar.wLine = 1 -- 大單第一程航線
	LEFT JOIN CRM.dbo.ePassengerDetails AS pd ON pd.wBookingRid = air.wBookingRid AND pd.wStatus = 'A' AND air.wStatus = 'A'
	LEFT JOIN CRM.dbo.eAirTicketRouteDtl AS pr ON pr.wTypeRid = pd.RowID AND pr.wType = 'PASSENGER' AND pr.wStatus = 'A' AND pr.wLine = 1 -- 小單第一程航線
	LEFT JOIN CRM.dbo.eBooking AS b ON b.RowID = pd.wBookingRid
	WHERE air.wBookingStatus NOT IN ('CL', 'UQ', 'RF')
		AND (eb.wReqAgentCodeIn = @pAgentCodeIn OR b.wReqAgentCodeIn = @pAgentCodeIn)
		AND CAST(ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) AS DATE) > @pDate
		AND (@sNextBookingStartDate IS NULL OR ISNULL(pr.wTakeOffDt, ar.wTakeOffDt) > @sNextBookingStartDate)

	---- 私人飛機（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(pprd.wTakeOffDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingPrivatePlane AS pp
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pp.wBookingRid
	INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS pprd ON pprd.wBookingPrivatePlaneRid = pp.RowID AND pprd.wLine = 1
	WHERE pp.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(pprd.wTakeOffDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR pprd.wTakeOffDt > @sLastBookingStartDate)
	-- 私人飛機（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(pprd.wTakeOffDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingPrivatePlane AS pp
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pp.wBookingRid
	INNER JOIN CRM.dbo.ePrivatePlaneRouteDtl AS pprd ON pprd.wBookingPrivatePlaneRid = pp.RowID AND pprd.wLine = 1
	WHERE pp.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(pprd.wTakeOffDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR pprd.wTakeOffDt < @sNextBookingStartDate)

	-- 直升機（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(heli.wDepartDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingHeli AS heli
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
	WHERE heli.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(heli.wDepartDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR heli.wDepartDt > @sLastBookingStartDate);
	-- 直升機（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(heli.wDepartDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingHeli AS heli
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = heli.wBookingRid
	WHERE heli.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(heli.wDepartDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR heli.wDepartDt < @sNextBookingStartDate);

	-- 車務（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(wStartDate), @sLastBookingStartDate)
	FROM .dbo.eLimoOrder
	WHERE wStatus NOT IN ('CANCELLED', 'FAILED ') AND wAgentCodeIn = @pAgentCodeIn AND CAST(wStartDate AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR wStartDate > @sLastBookingStartDate)
	-- 車務（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(wStartDate), @sNextBookingStartDate)
	FROM dbo.eLimoOrder
	WHERE wStatus NOT IN ('CANCELLED', 'FAILED ') AND wAgentCodeIn = @pAgentCodeIn AND CAST(wStartDate AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR wStartDate < @sNextBookingStartDate)

	-- 船務（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(bf.wDepartDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingFerry AS bf
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
	WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(bf.wDepartDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR bf.wDepartDt > @sLastBookingStartDate)
	-- 船務（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(bf.wDepartDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingFerry AS bf
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = bf.wBookingRid
	WHERE bf.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(bf.wDepartDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR bf.wDepartDt < @sNextBookingStartDate)

	-- 餐廳（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(br.wBookingDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingRestaurant As br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(br.wBookingDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR br.wBookingDt > @sLastBookingStartDate)
	-- 餐廳（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(br.wBookingDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingRestaurant As br
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid
	WHERE br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(br.wBookingDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR br.wBookingDt < @sNextBookingStartDate)

	-- 流動登機（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(ci.wArrivalTimeToG15nG16), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingCheckInService AS ci
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid
	WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(ci.wArrivalTimeToG15nG16 AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR ci.wArrivalTimeToG15nG16 > @sLastBookingStartDate)
	-- 流動登機（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(ci.wArrivalTimeToG15nG16), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingCheckInService AS ci
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ci.wBookingRid
	WHERE ci.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(ci.wArrivalTimeToG15nG16 AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR ci.wArrivalTimeToG15nG16 < @sNextBookingStartDate)

	-- 機場貴賓服務（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(ps.wArrivalDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingPickUpService AS ps
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ps.wBookingRid
	WHERE ps.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(ps.wArrivalDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR ps.wApplyDt > @sLastBookingStartDate)
	-- 機場貴賓服務（前一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(ps.wArrivalDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingPickUpService AS ps
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = ps.wBookingRid
	WHERE ps.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(ps.wArrivalDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR ps.wApplyDt < @sNextBookingStartDate)

	-- 警察開路（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(lead.wStartDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingLeading AS lead
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid
	WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(lead.wStartDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR lead.wStartDt > @sLastBookingStartDate)
	-- 警察開路（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(lead.wStartDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingLeading AS lead
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = lead.wBookingRid
	WHERE lead.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(lead.wStartDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR lead.wStartDt < @sNextBookingStartDate)

	-- 導遊（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(tour.wStartDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingTourGuide AS tour
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tour.wBookingRid
	WHERE tour.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(tour.wStartDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR tour.wStartDt > @sLastBookingStartDate)
	-- 導遊（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(tour.wStartDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingTourGuide AS tour
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = tour.wBookingRid
	WHERE tour.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(tour.wStartDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR tour.wStartDt < @sNextBookingStartDate)

	--  旅遊套票（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(pkg.wStartDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingTravelPackage AS pkg
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pkg.wBookingRid
	WHERE pkg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(pkg.wStartDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR pkg.wStartDt > @sLastBookingStartDate)
	--  旅遊套票（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(pkg.wStartDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingTravelPackage AS pkg
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = pkg.wBookingRid
	WHERE pkg.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(pkg.wStartDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR pkg.wStartDt < @sNextBookingStartDate)

	-- 簽證（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(visa.wApplyDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingVisa AS visa
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = visa.wBookingRid
	WHERE visa.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(visa.wApplyDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR visa.wApplyDt > @sLastBookingStartDate)
	-- 簽證（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(visa.wApplyDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingVisa AS visa
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = visa.wBookingRid
	WHERE visa.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(visa.wApplyDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR visa.wApplyDt < @sNextBookingStartDate)

	-- 門票（前一個預訂）
	SELECT @sLastBookingStartDate = ISNULL(MAX(show.wShowDt), @sLastBookingStartDate)
	FROM CRM.dbo.eBookingShow AS show
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = show.wBookingRid
	WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(show.wShowDt AS DATE) < @pDate AND (@sLastBookingStartDate IS NULL OR show.wShowDt > @sLastBookingStartDate)
	-- 門票（后一個預訂）
	SELECT @sNextBookingStartDate = ISNULL(MIN(show.wShowDt), @sNextBookingStartDate)
	FROM CRM.dbo.eBookingShow AS show
	INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = show.wBookingRid
	WHERE show.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND eb.wReqAgentCodeIn = @pAgentCodeIn AND CAST(show.wShowDt AS DATE) > @pDate AND (@sNextBookingStartDate IS NULL OR show.wShowDt < @sNextBookingStartDate)

	-- 投訴（前一個預訂）
	SELECT @sLastComplainStartDate = ISNULL(MAX(wTranDt), @sLastComplainStartDate)
	FROM CRM.dbo.eComplaint
	WHERE wComplaintStatus != 'CANCEL' AND wAgentCodeIn = @pAgentCodeIn AND CAST(wTranDt AS DATE) < @pDate AND (@sLastComplainStartDate IS NULL OR wTranDt > @sLastComplainStartDate)
	-- 投訴（后一個預訂）
	SELECT @sNextComplainStartDate = ISNULL(MIN(wTranDt), @sNextComplainStartDate)
	FROM CRM.dbo.eComplaint
	WHERE wComplaintStatus != 'CANCEL' AND wAgentCodeIn = @pAgentCodeIn AND CAST(wTranDt AS DATE) > @pDate AND (@sNextComplainStartDate IS NULL OR wTranDt < @sNextComplainStartDate)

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
