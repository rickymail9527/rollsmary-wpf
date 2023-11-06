SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [apiGet].[Supreme_GetAgentGiftList]



--DECLARE

	@pAgentCodeIn		VARCHAR(14),
	@pType				VARCHAR(20),  --RECORD/LIST
	@pCurDateTime		DATETIME2(7) 


As
	BEGIN
	SET NOCOUNT ON;
	---------------------------------------------------------------------------------------------------
	DECLARE
		@sAgentCodeIn			VARCHAR(14) = @pAgentCodeIn,
		@sType					VARCHAR(20) = @pType,
		@sCurDateTime			DATETIME2(7) = @pCurDateTime,
		@sTotalCount			INT = 0

 

	CREATE TABLE #sRtnLst
	( 
		RowNum			INT	IDENTITY(1, 1),
		BookingRid		BIGINT,
		BookingType		VARCHAR(30),
		RecTitle		NVARCHAR(2000),
		RecDateTime		DATETIME2(7)
	);

	--船票
	BEGIN	
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'渡輪服務' AS RecTitle,
				ebf.wDepartDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingFerry ebf ON eb.RowID = ebf.wbookingRid 
			AND ebf.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'FERRY'
				AND eb.wBookingStatus = 'C'
				AND	(@sType = 'RECORD' AND   (ebf.wDepartDt <  @sCurDateTime OR ebf.wDepartDt IS NULL)
					OR  (@sType = 'LIST' AND  ebf.wDepartDt >=  @sCurDateTime)
					)
	END

	-- 流動登機
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'流動登機' AS RecTitle,
				eci.wArrivalTimeToG15nG16
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingCheckInService eci ON eb.RowID = eci.wBookingRid
				AND eci.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'CHK_IN_SVC'
				AND eb.wBookingStatus = 'C'
			AND ((@sType = 'RECORD' AND   (eci.wArrivalTimeToG15nG16 <  @sCurDateTime OR eci.wArrivalTimeToG15nG16 IS NULL))
				OR  (@sType = 'LIST' AND eci.wArrivalTimeToG15nG16 >=  @sCurDateTime)
				)
	END

	--機場貴賓服務

	Begin
		INSERT INTO #sRtnLst
		(
			BookingRid,
			BookingType,
			RecTitle,
			RecDateTime
		)
		SELECT 
			eb.RowID,
			eb.wBookingType,
			N'機場貴賓服務' AS RecTitle,
			epu.wApplyDt
		FROM CRM.dbo.eBooking eb
		JOIN CRM.dbo.eBookingPickUpService epu ON eb.RowID = epu.wBookingRid
			AND epu.wStatus = 'A'
		JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
		WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
			AND eb.wBookingType = 'PickUp_SERVICE'
			AND eb.wBookingStatus = 'C'
		AND ((@sType = 'RECORD' AND   (epu.wApplyDt <  @sCurDateTime OR epu.wApplyDt IS NULL))
			OR (@sType = 'LIST' AND  epu.wApplyDt >=  @sCurDateTime)
			)
	
	END

	--警察開路
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'警察開路' AS RecTitle,
				el.wStartDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingLeading el ON eb.RowID = el.wBookingRid
			AND el.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'LEADING_SERVICE'
				AND eb.wBookingStatus = 'C'
			AND ((@sType = 'RECORD' AND   (el.wStartDt <  @sCurDateTime OR el.wStartDt IS NULL))
				OR   (@sType = 'LIST' AND  el.wStartDt >=  @sCurDateTime)
				)
	End

	--導遊服務

	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'導遊服務' AS RecTitle,
				etg.wEndtDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingTourGuide etg ON eb.RowID = etg.wBookingRid
			AND etg.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'TOUR'
				AND eb.wBookingStatus = 'C'
			AND ((@sType = 'RECORD' AND   (etg.wEndtDt <  @sCurDateTime OR etg.wEndtDt IS NULL))
				OR  (@sType = 'LIST' AND  etg.wEndtDt >=  @sCurDateTime)
				)
	End
	--簽證服務

	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'簽證服務' AS RecTitle,
				ev.wApplyDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingVisa ev ON eb.RowID = ev.wBookingRid
			AND ev.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'Visa'
				AND eb.wBookingStatus = 'C'
				AND ((@sType = 'RECORD' AND   (ev.wApplyDt <  @sCurDateTime OR ev.wApplyDt IS NULL))
					OR  (@sType = 'LIST' AND  ev.wApplyDt >=  @sCurDateTime)
					)
	End

	--表演門演
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'表演門演' AS RecTitle,
				eshow.wShowDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingShow eshow ON eb.RowID = eshow.wBookingRid
			AND eshow.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'SHOWTICKET'
				AND eb.wBookingStatus = 'C'
				AND ((@sType = 'RECORD' AND   (eshow.wShowDt <  @sCurDateTime OR eshow.wShowDt IS NULL))
					OR(@sType = 'LIST' AND  eshow.wShowDt >=  @sCurDateTime)
					)
	END

	--Limo
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				limo.wOrderID,
				'Limo',
				N'轎車接送' AS RecTitle,
				limo.wServiceTime
			FROM RollsMary.dbo.eLimoOrder limo
			WHERE limo.wAgentCodeIn = @sAgentCodeIn 
			AND limo.wStatus NOT IN ('CANCELLED','FAILED')
				AND ((@sType = 'RECORD' AND   (limo.wStartDate <  @sCurDateTime OR limo.wStartDate IS NULL))
					OR(@sType = 'LIST' AND  limo.wStartDate >=  @sCurDateTime)
					)
	END


	
	--直升機
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'直昇機服務' AS RecTitle,
				eheli.wDepartDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingHeli eheli ON eb.RowID = eheli.wBookingRid
			AND eheli.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'HELI'
				AND eb.wBookingStatus = 'C'
				AND ((@sType = 'RECORD' AND (eheli.wDepartDt <  @sCurDateTime))
					OR  (@sType = 'LIST' and eheli.wDepartDt >=  @sCurDateTime)
					)
	END

	--酒店房間
	
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'豪華客房' AS RecTitle,
				eroom.wEndtDate
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingRoom eroom ON eb.RowID = eroom.wBookingRid
			AND eroom.wStatus = 'A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'ROOM'
				AND eb.wBookingStatus IN ('C' , 'CI' , 'CO')
				AND ((@sType = 'RECORD' AND  (eroom.wEndtDate <  @sCurDateTime))
					OR  (@sType = 'LIST' AND  eroom.wEndtDate >=  @sCurDateTime)
					)
	End

	--機票

	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'機票' AS RecTitle,
				rout.wArrivalDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingAirTicket eair ON eb.RowID = eair.wBookingRid
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			JOIN CRM.dbo.ePassengerDetails pd ON pd.wBookingRid = eair.wBookingRid AND pd.wtype ='AIRTICKET' AND pd.wPassengerBookingStatus = 'C'
			JOIN CRM.dbo.eAirTicketRouteDtl rout ON rout.wTypeRid = pd.RowID AND rout.wType = 'PASSENGER' AND rout.wStatus = 'A' 
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'AIRTICKET'
				AND eb.wBookingStatus IN ('C')
				AND ((@sType = 'RECORD' and  (rout.wArrivalDt <  @sCurDateTime))
					OR (@sType = 'LIST' and rout.wArrivalDt >=  @sCurDateTime)
					)
				AND rout.wline = (SELECT max (line.wline) FROM CRM.dbo.eAirTicketRouteDtl AS line WHERE line.wTypeRid = pd.RowID AND line.wType = 'PASSENGER' AND line.wStatus = 'A')
	End

	--私人飛機
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'私人飛機' AS RecTitle,
				prout.wArrivalDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eBookingPrivatePlane epp ON eb.RowID = epp.wBookingRid
			JOIN CRM.dbo.ePrivatePlaneRouteDtl prout ON prout.wBookingPrivatePlaneRid = epp.RowID AND epp.wStatus ='A'
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'PP'
				AND eb.wBookingStatus IN ('C')
				AND ((@sType = 'RECORD' and  (prout.wArrivalDt <  @sCurDateTime))
					OR (@sType = 'LIST' and prout.wArrivalDt >=  @sCurDateTime)
					)
			AND prout.wline = (SELECT MAX (line.wline) FROM CRM.dbo.ePrivatePlaneRouteDtl line WHERE line.wBookingPrivatePlaneRid = epp.RowID GROUP BY line.wBookingPrivatePlaneRid )

	END
	--其他消費
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				eb.RowID,
				eb.wBookingType,
				N'禮遇' AS RecTitle,
				eb.wCrtDt
			FROM CRM.dbo.eBooking eb
			JOIN CRM.dbo.eAdditionalExpense eae ON eb.RowID = eae.wBookingRid
			JOIN CRM.dbo.eGift eg ON eg.wReftableRid = eb.RowID
			AND eae.wStatus = 'A' 
			WHERE eb.wReqAgentCodeIn = @sAgentCodeIn 
				AND eb.wBookingType = 'ADDITIONALEXPENSES'
				AND eb.wBookingStatus = 'C'
	END

	--庫存的銷售單
	
	BEGIN
		INSERT INTO #sRtnLst
			(
				BookingRid,
				BookingType,
				RecTitle,
				RecDateTime
			)
			SELECT 
				ess.RowID,
				'STOCKSALES' AS BookingType,
				N'禮遇' AS RecTitle,
				ess.wSalesDt
			FROM CRM.dbo.eStockSales ess JOIN crm.dbo.eGift eg ON eg.wRefTableRid = ess.RowID  
			AND eg.wRefTableName = 'eStockSales' AND ess.wStatus ='A' AND ess.wGiftReasonCd  NOT IN  ('05' , '08')
			WHERE eg.wReqAgentCodeIn = @sAgentCodeIn 
	End




	SELECT @sTotalCount = MAX(srl.RowNum) FROM #sRtnLst srl
	
	SELECT 
		ROW_NUMBER() OVER (ORDER BY srl.RecDateTime ) AS RowNum,
		srl.BookingRid,
        srl.BookingType,
        srl.RecTitle,
        srl.RecDateTime,
		@sTotalCount AS TotalCount
	FROM #sRtnLst srl
	ORDER BY srl.RecDateTime
	

	IF OBJECT_ID('tempdb..#sRtnLst') IS NOT NULL
		DROP TABLE #sRtnLst
END

GO
