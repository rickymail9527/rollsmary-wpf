SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
----------------------------------------------------------------------------------------
CREATE PROCEDURE [spq].[GetSMS10MLossPlayerBooking]
(
    @pAgentCodeIn AS VARCHAR(14),
	@pStartDateTime DATETIME2,
	@pEndDateTime DATETIME2
)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @sRtn TABLE(
		Section VARCHAR(20),
		SubSection NVARCHAR(20),
		StartDateTime DATETIME2,
		EndDateTime DATETIME2,
		UpdDT	DATETIME2,
		Content NVARCHAR(4000),
		Quantity INT,
		TotalAmt NUMERIC(32, 4),
		IsFuture BIT
	)
	--SELECT * FROM @sRtn; RETURN;
    SELECT fgcla.wCurrCode,
           fgcla.wCName,
           fgcla.wEName,
           fgcla.wFxRate,
           fgcla.wFxRateDivide,
           fgcla.wFxRate_Mth,
           fgcla.wFxRateDivide_Mth,
           fgcla.wToCurrCode,
           fgcla.wCurrCodeAvailable
    INTO #sAllCurrList
    FROM Rollsmary.dbo.fnGetCurrList_All('', 'HKD', '', '') AS fgcla;
	--LIMO
	
	;WITH cteRemark AS (	
			SELECT elo.RowID,     
					--IIF(ISNULL(t.zhTw,'') = '',elod.wCheckpointTitle,t.zhTw)  AS wCheckpointTitle,--elod.wCheckpointTitle,
					elod.wCheckpointTitle,
					elod.wArrivedSeqNo
			FROM  RollsMary.dbo.eLimoOrder elo
			INNER JOIN RollsMary.dbo.eLimoOrderDtl elod ON elod.wLimoOrderRid = elo.RowID
			--LEFT JOIN limoDb.limo.[Checkpoint] AS c ON c.checkpointTitle = elod.wCheckpointTitle
			--LEFT JOIN limoDb.limo.Translation AS t ON t.translateId = c.translateNameId
			WHERE 
				elo.wAgentCodeIn = @pAgentCodeIn
			AND (
					((elo.wStartDate >= @pStartDateTime) AND (elo.wStartDate <= @pEndDateTime))
				OR
					((((elo.wEndDate IS NULL 
						OR elo.wStartDate <= @pEndDateTime) AND (
						(elo.wEndDate IS NULL AND elo.wStartDate BETWEEN @pStartDateTime AND @pEndDateTime AND (elo.wStatus NOT IN ('NEW','SCHEDULED', 'PROCESSING','STARTED')))))
					OR elo.wStartDate > @pEndDateTime))
				OR
					elo.wStatus IN ('NEW','SCHEDULED', 'PROCESSING','STARTED')
			)
	),cteLimoRoute AS (	
			SELECT e.RowID, e.wArrivedSeqNo,wCheckpointTitle, CONVERT(NVARCHAR(500), e.wCheckpointTitle) AS wRoute
			FROM cteRemark AS e
			WHERE e.wArrivedSeqNo=1
			UNION ALL
			---- Recursive member definition
			SELECT e.RowID, e.wArrivedSeqNo, lr.wCheckpointTitle, CONVERT(NVARCHAR(500),CONCAT(lr.wRoute,' > ',e.wCheckpointTitle)) AS wRoute
			FROM cteRemark AS e
			INNER JOIN cteLimoRoute AS lr ON e.RowID=lr.RowID AND e.wArrivedSeqNo=lr.wArrivedSeqNo + 1
	),cteLimoRouteUpdate as (
			SELECT rn.wRowID AS RowID, 1 as wArrivedSeqNo,rn.wCheckpointTitle, rn.wRoute 
			FROM
				(SELECT (ROW_NUMBER() OVER (PARTITION BY e.RowID ORDER BY e.wArrivedSeqNo DESC)) AS wRowNum, e.ROWID as wRowID,e.wCheckpointTitle,e.wRoute
					from cteLimoRoute e) AS rn
			WHERE rn.wRowNum=1
	)
	INSERT INTO
		@sRtn
	SELECT		
		'TRANSPORT' AS Section,
		'LIMO' AS SubSection,
		elo.wServiceTime AS StartDateTime,
		NULL AS EndDateTime,
		elo.wUpdDt,
		elru.wRoute AS Content,
		NULL AS Quantity,
		od.actualPaidTotal * currList.wFxRate AS TotalAmt,
		CASE WHEN elo.wStatus IN ('NEW','SCHEDULED', 'PROCESSING','STARTED') THEN 1 ELSE 0 END AS IsFuture
	FROM 
		RollsMary.dbo.eLimoOrder elo
	LEFT JOIN 
		cteLimoRouteUpdate elru ON elru.RowID=elo.RowID
	INNER JOIN 
		LSLimo.limoDb.limo.[Order] AS od ON elo.wOrderID=od.orderId
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		od.fxCd = currList.wCurrCode
	WHERE 
		elo.wAgentCodeIn = @pAgentCodeIn
	AND (
			((elo.wStartDate >= @pStartDateTime) AND (elo.wStartDate <= @pEndDateTime))
		OR
			((((elo.wEndDate IS NULL 
				OR elo.wStartDate <= @pEndDateTime) AND (
				(elo.wEndDate IS NULL AND elo.wStartDate BETWEEN @pStartDateTime AND @pEndDateTime AND (elo.wStatus NOT IN ('NEW','SCHEDULED', 'PROCESSING','STARTED')))))
			OR elo.wStartDate > @pEndDateTime))
		OR
			elo.wStatus IN ('NEW','SCHEDULED', 'PROCESSING','STARTED')
	)

	--Hotel
	;WITH cteHotelResult AS (
		SELECT
			BookingRoomRID = br.RowID,
			wStartDateTime = br.wStartDate, -- 開始日期
			wEndDateTime = br.wEndtDate -- 結束日期
		FROM CRM.dbo.eBookingRoom AS br
		INNER JOIN CRM.dbo.eBooking AS eb ON eb.RowID = br.wBookingRid AND br.wStatus = 'A'
		WHERE --br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND 
			br.wEndtDate != '0001-01-01'
		AND 
			eb.wReqAgentCodeIn = @pAgentCodeIn
		AND (
					((br.wStartDate >= @pStartDateTime OR (br.wEndtDate >= @pStartDateTime)) AND (@pEndDateTime IS NULL OR br.wStartDate <= @pEndDateTime))
				OR
					((((br.wEndtDate IS NULL
						OR (br.wEndtDate < @pEndDateTime) 
						OR br.wStartDate <= @pEndDateTime) AND (@pStartDateTime IS NULL OR (br.wEndtDate >= @pStartDateTime) 
						OR (br.wEndtDate IS NULL AND br.wStartDate BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW','TP', 'P')))))
					OR br.wStartDate > @pEndDateTime))
				OR
					eb.wBookingStatus IN ('NEW','TP', 'P')
			)
	), cteCustomerName AS (
					SELECT rhr.BookingRoomRID ,	   
							CAST(DATEDIFF(DAY, wStartDateTime, wEndDateTime) AS VARCHAR(10))+ N'晚' AS dateRemark
					FROM cteHotelResult AS rhr
	)
	INSERT INTO
		@sRtn
	SELECT    
		'HOTEL' AS Section,
		 '' AS SubSection,
		MIN(br.wStartDate) AS StartDateTime,
		MAX(br.wEndtDate) AS EndDateTime,
		MAX(br.wUpdDt),
		CONCAT(ctecn.dateRemark, ' ', mh.wName) AS Content,	
		MAX(ebh.wQuantity) AS Quantity,
		SUM(br.wTotalAmount * currList.wFxRate) AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW','TP', 'P') THEN 1 ELSE 0 END AS IsFuture			
	FROM CRM.dbo.eBookingRoom  br
	INNER JOIN CRM.dbo.eBookingHotel ebh ON ebh.RowID = br.wHotelBookingRid
	LEFT JOIN CRM.dbo.eBooking eb ON eb.RowID = ebh.wBookingRid
	LEFT JOIN CRM.dbo.mHotel mh ON mh.RowID = br.wHotelRid
	LEFT JOIN cteCustomerName ctecn ON ctecn.BookingRoomRID=br.RowID
	INNER JOIN 
			#sAllCurrList currList 
		ON 
			br.wCurrCode = currList.wCurrCode
	WHERE --br.wBookingStatus NOT IN ('CL', 'UQ', 'RF') AND 
		br.wEndtDate != '0001-01-01'
	AND 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((br.wStartDate >= @pStartDateTime OR (br.wEndtDate >= @pStartDateTime)) AND (@pEndDateTime IS NULL OR br.wStartDate <= @pEndDateTime))
		OR
			((((br.wEndtDate IS NULL
				OR (br.wEndtDate < @pEndDateTime) 
				OR br.wStartDate <= @pEndDateTime) AND (@pStartDateTime IS NULL OR (br.wEndtDate >= @pStartDateTime) 
				OR (br.wEndtDate IS NULL AND br.wStartDate BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW','TP', 'P')))))
			OR br.wStartDate > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW','TP', 'P')
	)
	GROUP BY
		eb.RowID,
		eb.wBookingStatus,
		ctecn.dateRemark, 
		mh.wName

	--Ticket
	INSERT INTO
		@sRtn
	SELECT		
		'TICKET' AS Section,
		 '' AS SubSection,
		ebs.wShowDt AS StartDateTime,
		NULL AS EndDateTime,
		ebs.wUpdDt,
		ms.wName AS Content,	
		ebs.wTotalQuantity AS Quantity,
		ebs.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW','TP', 'P') THEN 1 ELSE 0 END AS IsFuture	
	FROM 
		crm.dbo.eBookingShow ebs
	INNER JOIN 
		crm.dbo.eBooking eb ON eb.RowID=ebs.wBookingRid
	LEFT JOIN 
		crm.dbo.mShow ms ON ebs.wShowRid=ms.RowID
	INNER JOIN 
			#sAllCurrList currList 
		ON 
			ebs.wCurrCode = currList.wCurrCode
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebs.wShowDt >= @pStartDateTime) AND (ebs.wShowDt <= @pEndDateTime))
		OR
			ebs.wShowDt > @pEndDateTime
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P')
	)

	--Restaurant
	INSERT INTO
		@sRtn
	SELECT 
		'RESTAURANT' AS Section,
		 '' AS SubSection,
		br.wBookingDt AS StartDateTime,
		NULL AS EndDateTime,
		br.wUpdDt,
		mr.wName AS Content,	
		br.wNoOfPpl AS Quantity,
		0 AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW','TP', 'P') THEN 1 ELSE 0 END AS IsFuture	
	FROM 
		crm.dbo.eBookingRestaurant br
	INNER JOIN 
		crm.dbo.eBooking eb ON eb.RowID=br.wBookingRid
	LEFT JOIN 
		crm.dbo.mRestaurant mr ON br.wRestaurantRid=mr.RowID
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((br.wBookingDt >= @pStartDateTime) AND (br.wBookingDt <= @pEndDateTime))
		OR
			br.wBookingDt > @pEndDateTime
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P')
	)

	--HELICOPTER
	;WITH cteRouteLst AS(
		SELECT   mr.RowID ,
                CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle
                        ELSE lpFrom.wTitle + '->' + lpTo.wTitle
                END AS wRouteTitle                                   
        FROM     [CRM].[dbo].mRoute mr
        INNER JOIN crm.dbo.mLookUp lpTo ON lpTo.wCode = mr.wRouteTo
                                    AND lpTo.wLangCd = 'zh-TW'
                                    AND ( ( mr.wVehicle = 'FERRY'
                                            AND lpTo.wType = 'FERRY_ROUTE_LOCATION'
                                            )
                                            OR ( mr.wVehicle = 'HELI'
                                                AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'
                                            )
                                            OR ( mr.wVehicle = 'PLANE'
                                                AND lpTo.wType = ''
                                            )
                                        )
        INNER JOIN crm.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom
                                        AND lpFrom.wLangCd = 'zh-TW'
                                        AND ( ( mr.wVehicle = 'FERRY'
                                                AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
                                            )
                                            OR ( mr.wVehicle = 'HELI'
                                                AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                )
                                            OR ( mr.wVehicle = 'PLANE'
                                                AND lpFrom.wType = ''
                                                )
                                            )
	)
	INSERT INTO
		@sRtn
	SELECT    
		'TRANSPORT' AS Section,
		'HELICOPTER' AS SubSection,
		ebhi.wDepartDt AS StartDateTime,
		NULL AS EndDateTime,
		ebhi.wUpdDt,
		cteRouteLst.wRouteTitle AS Content,	
		NULL AS Quantity,
		ebhi.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture	
	FROM 
		crm.dbo.eBookingHeli ebhi
	INNER JOIN 
		crm.dbo.eBooking eb ON eb.RowID=ebhi.wBookingRid
	LEFT JOIN 
		crm.dbo.mRoute mr ON mr.RowID=ebhi.wRouteRid
	LEFT JOIN 
		cteRouteLst ON cteRouteLst.RowID = mr.RowID
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebhi.wCurrCode = currList.wCurrCode
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebhi.wDepartDt >= @pStartDateTime) AND (ebhi.wDepartDt <= @pEndDateTime))
		OR
			((((eb.wExpDt IS NULL 
				OR ebhi.wDepartDt <= @pEndDateTime) AND (
				(eb.wExpDt IS NULL AND ebhi.wDepartDt BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW', 'TP', 'P', 'OC')))))
			OR ebhi.wDepartDt > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--Plane
	INSERT INTO
		@sRtn
	 SELECT  
	 	'PLANE' AS Section,
		'' AS SubSection,
		eatr.wTakeOffDt AS StartDateTime,
		eatr.wArrivalDt AS EndDateTime,
		eatr.wUpdDt,
		CONCAT(ma.wCName, ' > ', map.wCName, CASE eatr.wDepartFlightNo WHEN '' THEN '' ELSE CONCAT('(', eatr.wDepartFlightNo, ')') END) AS Content,	
		NULL AS Quantity,
		bat.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM CRM.dbo.eBookingAirTicket  bat
	INNER JOIN CRM.dbo.eBooking eb ON eb.RowID=bat.wBookingRid
	LEFT JOIN CRM.dbo.eAirTicketRouteDtl eatr ON eatr.wTypeRid=bat.RowID AND eatr.wType='AIRTICKET' 
	LEFT JOIN CRM.dbo.mAirport ma ON ma.RowID=eatr.wDepartureAirportRid 
	LEFT JOIN CRM.dbo.mAirport map ON map.RowID=eatr.wArrivalAirportRid
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		bat.wCurrCode = currList.wCurrCode
	WHERE
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND 
		eatr.wStatus='A'
	AND (
			((eatr.wTakeOffDt >= @pStartDateTime) AND (eatr.wTakeOffDt <= @pEndDateTime))
		OR
			((((eatr.wArrivalDt IS NULL 
				OR eatr.wTakeOffDt <= @pEndDateTime) AND (
				(eatr.wArrivalDt IS NULL AND eatr.wTakeOffDt BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW', 'TP', 'P', 'OC')))))
			OR eatr.wTakeOffDt > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--Ferry
	;WITH cteRouteLst AS(
			SELECT   mr.RowID ,
                    CASE WHEN wIsTwoWay = 'Y' THEN lpFrom.wTitle + '<->' + lpTo.wTitle
                            ELSE lpFrom.wTitle + '->' + lpTo.wTitle
                    END AS wRouteTitle                          
            FROM     [CRM].[dbo].mRoute mr
                    INNER JOIN crm.dbo.mLookUp lpTo ON lpTo.wCode = mr.wRouteTo
                                                AND lpTo.wLangCd = 'zh-TW'
                                                AND ( ( mr.wVehicle = 'FERRY'
                                                        AND lpTo.wType = 'FERRY_ROUTE_LOCATION'
                                                        )
                                                        OR ( mr.wVehicle = 'HELI'
                                                            AND lpTo.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                        )
                                                        OR ( mr.wVehicle = 'PLANE'
                                                            AND lpTo.wType = ''
                                                        )
                                                    )
                    INNER JOIN crm.dbo.mLookUp lpFrom ON lpFrom.wCode = mr.wRouteFrom
                                                    AND lpFrom.wLangCd = 'zh-TW'
                                                    AND ( ( mr.wVehicle = 'FERRY'
                                                            AND lpFrom.wType = 'FERRY_ROUTE_LOCATION'
                                                        )
                                                        OR ( mr.wVehicle = 'HELI'
                                                            AND lpFrom.wType = 'HELICOPTER_ROUTE_LOCATION'
                                                            )
                                                        OR ( mr.wVehicle = 'PLANE'
                                                            AND lpFrom.wType = ''
                                                            )
                                                        )
				)
	INSERT INTO
		@sRtn
	SELECT
		'TRANSPORT' AS Section,
		'FERRY' AS SubSection,
		ebf.wDepartDt AS StartDateTime,
		NULL AS EndDateTime,
		ebf.wUpdDt,
		cteRouteLst.wRouteTitle AS Content,	
		NULL AS Quantity,
		ebf.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM CRM.dbo.eBookingFerry ebf
	INNER JOIN  CRM.dbo.eBooking eb ON eb.RowID=ebf.wBookingRid
	LEFT JOIN crm.dbo.mRoute mr ON mr.RowID=ebf.wRouteRid	
	LEFT JOIN cteRouteLst ON cteRouteLst.RowID = MR.RowID
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebf.wCurrCode = currList.wCurrCode
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebf.wDepartDt >= @pStartDateTime) AND (ebf.wDepartDt <= @pEndDateTime))
		OR
			((((eb.wExpDt IS NULL 
				OR ebf.wDepartDt <= @pEndDateTime) AND (
				(eb.wExpDt IS NULL AND ebf.wDepartDt BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW', 'TP', 'P', 'OC')))))
			OR ebf.wDepartDt > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--PRIVATEPLANE
	INSERT INTO
		@sRtn
	SELECT 
		'TRANSPORT' AS Section,
		'PRIVATEPLANE' AS SubSection,
		eppr.wTakeOffDt AS StartDateTime,
		NULL AS EndDateTime,
		eppr.wUpdDt,
		CONCAT(ma.wCName, ' > ', mat.wCName) AS Content,	
		NULL AS Quantity,
		ebpp.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM 
		CRM.dbo.eBookingPrivatePlane ebpp
	INNER JOIN  
		CRM.dbo.eBooking eb ON eb.RowID=ebpp.wBookingRid				
	LEFT JOIN  
		CRM.dbo.ePrivatePlaneRouteDtl eppr ON ebpp.RowID=eppr.wBookingPrivatePlaneRid AND eppr.wStatus='A'
	LEFT JOIN  
		CRM.dbo.mAirport ma ON ma.RowID=eppr.wDepartureAirportRid
	LEFT JOIN  
		CRM.dbo.mAirport mat ON mat.RowID=eppr.wArrivalAirportRid
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebpp.wCurrCode = currList.wCurrCode
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((eppr.wTakeOffDt >= @pStartDateTime) AND (eppr.wTakeOffDt <= @pEndDateTime))
		OR
			((((eppr.wArrivalDt IS NULL 
				OR eppr.wTakeOffDt <= @pEndDateTime) AND (
				(eppr.wArrivalDt IS NULL AND eppr.wTakeOffDt BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW', 'TP', 'P', 'OC')))))
			OR eppr.wTakeOffDt > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--LEADINGSERVICE
	INSERT INTO
		@sRtn
	SELECT 
		'LEADINGSERVICE' AS Section,
		ISNULL(ISNULL(mlurg.wTitle, ebl.wRegion), '') AS SubSection,
		ebl.wStartDt AS StartDateTime,
		NULL AS EndDateTime,
		ebl.wUpdDt,
		NULL AS Content,	
		NULL AS Quantity,
		ebl.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM 
		crm.dbo.eBookingLeading ebl
	INNER JOIN 
		crm.dbo.eBooking eb ON eb .RowID=ebl.wBookingRid
	LEFT JOIN 
		crm.dbo.mLookUp AS mlurg ON mlurg.wType = 'CITY' AND mlurg.wCode = ebl.wRegion AND mlurg.wLangCd = 'zh-TW'
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebl.wCurrCode = currList.wCurrCode
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebl.wStartDt >= @pStartDateTime) AND (ebl.wStartDt <= @pEndDateTime))
		OR
			ebl.wStartDt > @pEndDateTime
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--CHECKINSERVICE
	INSERT INTO
		@sRtn
	SELECT	
		'TRANSPORT' AS Section,
		'CHECKINSERVICE' AS SubSection,
		ebcs.wDepartDt AS StartDateTime,
		NULL AS EndDateTime,
		ebcs.wUpdDt,
		CONCAT(ml.wTitle, ' > ', mat.wCName) AS Content,	
		NULL AS Quantity,
		ebcs.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM 
		crm.dbo.eBookingCheckInService ebcs
	INNER JOIN 
		crm.dbo.eBooking eb ON eb .RowID=ebcs.wBookingRid
	INNER JOIN 
		crm.dbo.mAirport ma ON ma.RowID=ebcs.wDepartAirport
	LEFT JOIN  
		CRM.dbo.mLookUp ml ON ml.wCode = ma.wCode AND ml.wLangCd ='zh-TW'
	LEFT JOIN 
		crm.dbo.mAirport mat ON mat.RowID=ebcs.wDestination	
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebcs.wCurrCode = currList.wCurrCode	
	WHERE
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebcs.wDepartDt >= @pStartDateTime) AND (ebcs.wDepartDt <= @pEndDateTime))
		OR
			((((ebcs.wArrivalDt IS NULL 
				OR ebcs.wDepartDt <= @pEndDateTime) AND (
				(ebcs.wArrivalDt IS NULL AND ebcs.wDepartDt BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW', 'TP', 'P', 'OC')))))
			OR ebcs.wDepartDt > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--PICKUPSERVICE
	INSERT INTO
		@sRtn
	SELECT 
		'PICKUPSERVICE' AS Section,
		ISNULL(ISNULL(ml.wTitle, ma.wCode), '') AS SubSection,
		ebps.wDepartDt AS StartDateTime,
		NULL AS EndDateTime,
		ebps.wUpdDt,
		NULL AS Content,	
		NULL AS Quantity,
		ebps.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM 
		crm.dbo.eBookingPickUpService ebps
	INNER JOIN 
		crm.dbo.eBooking eb ON eb .RowID=ebps.wBookingRid
	LEFT JOIN 
		crm.dbo.mAirport ma ON ma.RowID=ebps.wDepartAirport				
	LEFT JOIN  
		CRM.dbo.mLookUp ml ON ml.wCode = ma.wCode AND ml.wLangCd ='zh-TW'
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebps.wCurrCode = currList.wCurrCode
	WHERE
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebps.wDepartDt >= @pStartDateTime) AND (ebps.wDepartDt <= @pEndDateTime))
		OR
			((((ebps.wArrivalDt IS NULL 
				OR ebps.wDepartDt <= @pEndDateTime) AND (
				(ebps.wArrivalDt IS NULL AND ebps.wDepartDt BETWEEN @pStartDateTime AND @pEndDateTime AND (eb.wBookingStatus NOT IN ('NEW', 'TP', 'P', 'OC')))))
			OR ebps.wDepartDt > @pEndDateTime))
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	--TOURGUIDE
	INSERT INTO
		@sRtn
	SELECT
		'TOURGUIDE' AS Section,
		ISNULL(ISNULL(mlurg.wTitle, ebtg.wRegion), '') AS SubSection,
		ebtg.wStartDt AS StartDateTime,
		NULL AS EndDateTime,
		ebtg.wUpdDt,
		NULL AS Content,	
		NULL AS Quantity,
		ebtg.wTotalAmt * currList.wFxRate AS TotalAmt,
		CASE WHEN eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC') THEN 1 ELSE 0 END AS IsFuture
	FROM 
		crm.dbo.eBookingTourGuide ebtg
	INNER JOIN 
		crm.dbo.eBooking eb ON eb.RowID=ebtg.wBookingRid
	LEFT JOIN 
		crm.dbo.mLookUp AS mlurg ON mlurg.wType = 'CITY' AND mlurg.wCode = ebtg.wRegion AND mlurg.wLangCd = 'zh-TW'
	INNER JOIN 
		#sAllCurrList currList 
	ON 
		ebtg.wCurrCode = currList.wCurrCode
	WHERE 
		eb.wReqAgentCodeIn = @pAgentCodeIn
	AND (
			((ebtg.wStartDt >= @pStartDateTime) AND (ebtg.wStartDt <= @pEndDateTime))
		OR
			ebtg.wStartDt > @pEndDateTime
		OR
			eb.wBookingStatus IN ('NEW', 'TP', 'P', 'OC')
	)

	SELECT
		*
	FROM
		@sRtn

	IF OBJECT_ID('tempdb..#sAllCurrList') IS NOT NULL
        DROP TABLE #sAllCurrList;
END;























GO
