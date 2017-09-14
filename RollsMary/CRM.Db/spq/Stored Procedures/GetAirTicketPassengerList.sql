CREATE PROCEDURE [spq].[GetAirTicketPassengerList] 
@pStatus VARCHAR(3),
@pBookingRid BIGINT=NULL,
@pLangCd VARCHAR(10) = 'en-gb', 
@pPageSize INT = 999,
@pPageNum INT = 1  
AS 
BEGIN 

	-- SET NOCOUNT ON added to prevent extra result sets from 
	SET NOCOUNT ON;
	WITH tResult AS (
	SELECT  
			   ISNULL(PSD.wIsValidDateLessThanSixMnth,'') As wIsLessThanHalfYear,  			  
			   [dbo].[fnGetDocDetailsByPassengerDetailRid](PSD.RowId,'ID_NO',@pLangCd) AS wPersonTravelDocNo,  
			   ISNULL(EBAT.wOrderNo,'') AS wOrderNo,
			   PSD.RowId,
			   PSD.wBookingRid,
			   PSD.wCheckInServiceBookingRid,
			   PSD.wAirTicketGroupBookingRid,
			   PSD.wAirTicketBookingRid,
			   PSD.wClientTicketNo,
			   PSD.wAirlineId,
			   PSD.wDepartFlightNo,
			   PSD.wTakeOffDt,
			   PSD.wDestination,
			   PSD.wPrivatePlaneBookingId,
			   PSD.wClientBookingId,
			   PSD.wRequesterAcc,
			   MA.wAgentCode_Display,
			   PSD.wPersonRid,
			   PSD.wPersonTravelDocRid,
			   PSD.wRemark,
			   PSD.wStatus,
			   PSD.wCrtBy,
			   PSD.wCrtDt,
			   PSD.wUpdDt,
			   PSD.wUpdBy,
			   PSD.wType,
			   PSD.wIsValidDateLessThanSixMnth,
			   PSD.wRefRid,
			   PSD.wApplicationType,
			   PSD.wApplicationStatus,
			   PSD.wSeqNo,
			   PSD.wAmount,
			   PSD.wCost,
			   PSD.wIsWaiting,
			   ISNULL(PS.wStatus,'') As wPersonStatus,
			   ISNULL(LUPPR.wTitle,'') AS wPersonRole,
			   eb.wRefNo + '-' + RIGHT('000'+CAST((PSD.wSeqNo) AS VARCHAR(3)),3) AS wBookingRefNo,
			   ISNULL(PS.wNickname,'')As wNickname,
			   ISNULL(PS.wEName,'') AS wEName,
			   PS.wAgentCodeIn wAccountNo,
			   CASE WHEN @pLangCd = 'en-gb' THEN MA.wEName ELSE MA.wCName END AS wAccountName,
			   PS.wCName, 
			   PS.wGender,
			   [dbo].[fnGetDocDetailsByPassengerDetailRid](PSD.RowId,'ID_TYPE',@pLangCd) wPersonTravelDocTypeName,
			   PSD.wCasinoCardRid,
			   PSD.wRoomBookingRid,
			   PSD.wCancelBy,
			   PSD.wCancelDebitDt,
			   PSD.wCancelDt,
			   LKPCANRES.wTitle AS wCancelReason,
			   PSD.wCancelReasonCd,
			   PSD.wPassengerBookingStatus,
			   PSD.wChangeOrderCount,
			   CASE WHEN @pLangCd = 'en-gb' THEN mUpdUsr.wName
				ELSE mUpdUsr.wCName
				END AS wUpdByName,
			   CASE WHEN @pLangCd = 'en-gb' THEN USRCRT.wName
				ELSE USRCRT.wCName
				END AS wCrtByName,
			   EBAT.wFlightType AS wBookingFlightTypeName,
			   PSD.wExpiryDt AS wBookingExpiryDate ,
			   EBAT.wCurrCode AS wBookingCurrencyCode,
			   LKPCUR.wTitle AS wBookingCurrencyName,
			   EBAT.wBookingStatus,
			   EB.wExpDt AS wBookingExpDt,
			   EB.wDebitDt AS wBookingCancelDebitDt,
			   (CASE WHEN PSDRT.wType = 'PASSENGER' THEN COALESCE((PDPPRT.wCode +', '+PDPPRT.wName + ', '+PLCTDR.wTitle),'') 			   
			   ELSE  COALESCE((ADPPRT.wCode+', '+ADPPRT.wName + ', '+ALCTDR.wTitle),' ') END) AS DepartureAirport,  -- departure airport
			   
			   (CASE WHEN PSDRT.wType = 'PASSENGER' THEN COALESCE(PARRT.wCode+',' +PARRT.wName + ', '+PLCTAR.wTitle,'') ELSE 
			   COALESCE(AARRT.wCode+', '+AARRT.wName + ', '+ALCTAR.wTitle,'') END ) AS ArrivalAirport,  -- ArrivalAirport airport
			   
			   (CASE WHEN PSDRT.wType = 'PASSENGER' THEN COALESCE(PLKCS.wTitle,'') 
			   ELSE COALESCE(AIRLKCS.wTitle,'') END) AS AirportTravelClass, -- travel class
			   
			   (CASE WHEN PSDRT.wType = 'PASSENGER' THEN PSDRT.wTakeOffDateTime
			   ELSE ARTRT.wTakeOffDateTime END) AS DepartureTime,  -- departure time

			   CASE WHEN PSDRT.wType = 'PASSENGER' THEN PSDRT.wArrivalDateTime
			   ELSE ARTRT.wArrivalDateTime END AS ArrivalTime,  -- Arrival time
			   PSDRRT.wTakeOffDateTime AS ReturnDepartureTime  -- return Departure time

		FROM  (SELECT * FROM dbo.ePassengerDetails (NOLOCK) WHERE wStatus='A' AND (@pStatus IS NULL OR @pStatus=' ' OR @pStatus='' OR wPassengerBookingStatus=@pStatus)
		) PSD
		INNER JOIN dbo.eBooking (NOLOCK) EB on eb.RowID = PSD.wBookingRid 
		INNER JOIN dbo.eBookingAirTicket (NOLOCK) EBAT ON EBAT.wBookingRid = eb.RowID  		
		LEFT JOIN RollsMary.dbo.mAgent (NOLOCK) MA on MA.wAgentCodeIn = PSD.wRequesterAcc
		LEFT JOIN dbo.mPerson (NOLOCK) PS ON PS.RowID = PSD.wPersonRid
		LEFT JOIN dbo.mLookUp (NOLOCK) LUPPR ON LUPPR.wCode = PS.wRole AND LUPPR.wType ='PERSON_ROLE' AND LUPPR.wLangCd=@pLangCd
		LEFT JOIN dbo.mLookUp (NOLOCK) LKPCANRES ON LKPCANRES.wCode = PSD.wCancelReasonCd AND LKPCANRES.wType ='CANCEL_REASON' AND LKPCANRES.wLangCd=@pLangCd
		LEFT JOIN dbo.mLookUp (NOLOCK) LKPCUR ON LKPCUR.wCode = EBAT.wCurrCode AND LKPCUR.wType ='CURRENCY' AND LKPCUR.wLangCd=@pLangCd
		LEFT JOIN RollsMary.dbo.[mUsr] (NOLOCK) USRCRT ON USRCRT.RowId = PSD.wCrtBy
		INNER JOIN RollsMary.dbo.[mUsr] (NOLOCK) mUpdUsr ON [mUpdUsr].RowId = PSD.wUpdBy
		
		--- for default routes
		INNER JOIN (SELECT * FROM dbo.eAirTicketRouteDtl (NOLOCK) WHERE wType='AIRTICKET' AND wLine=1 AND wStatus='A') ARTRT ON ARTRT.wTypeRid=EBAT.RowID
		LEFT JOIN (SELECT * FROM dbo.mLookUp (NOLOCK) WHERE wType='AIR_CLASS' AND wStatus='A' AND wLangCd=@pLangCd) AIRLKCS ON AIRLKCS.wCode= ARTRT.wClassCd
		LEFT JOIN (SELECT * FROM dbo.mAirport (NOLOCK)) AARRT ON AARRT.RowID=ARTRT.wArrivalAirportRid
		LEFT JOIN (SELECT * FROM dbo.mAirport (NOLOCK)) ADPPRT ON ADPPRT.RowID=ARTRT.wDepartureAirportRid
		LEFT JOIN (SELECT * FROM dbo.mLookUp (NOLOCK) WHERE wType='CITY' AND wStatus='A' AND wLangCd=@pLangCd) ALCTAR ON ALCTAR.wCode=AARRT.wCity
		LEFT JOIN (SELECT * FROM dbo.mLookUp (NOLOCK) WHERE wType='CITY' AND wStatus='A' AND wLangCd=@pLangCd) ALCTDR ON ALCTDR.wCode=ADPPRT.wCity

		-- for passenger routes
		LEFT JOIN (SELECT * FROM dbo.eAirTicketRouteDtl (NOLOCK) WHERE wType='PASSENGER' AND wLine=1 AND wStatus='A') PSDRT ON PSDRT.wTypeRid=PSD.RowID
		LEFT JOIN (SELECT * FROM dbo.mLookUp (NOLOCK) WHERE wType='AIR_CLASS' AND wStatus='A' AND wLangCd=@pLangCd) PLKCS ON PLKCS.wCode= PSDRT.wClassCd
		LEFT JOIN (SELECT * FROM dbo.mAirport (NOLOCK)) PARRT ON PARRT.RowID=PSDRT.wArrivalAirportRid
		LEFT JOIN (SELECT * FROM dbo.mAirport (NOLOCK)) PDPPRT ON PDPPRT.RowID=PSDRT.wDepartureAirportRid
		LEFT JOIN (SELECT * FROM dbo.mLookUp (NOLOCK) WHERE wType='CITY' AND wStatus='A' AND wLangCd=@pLangCd) PLCTAR ON PLCTAR.wCode=PARRT.wCity
		LEFT JOIN (SELECT * FROM dbo.mLookUp (NOLOCK) WHERE wType='CITY' AND wStatus='A' AND wLangCd=@pLangCd) PLCTDR ON PLCTDR.wCode=PDPPRT.wCity
		
		-- Return passenger routs
		LEFT JOIN (SELECT *,ROW_NUMBER() OVER(PARTITION BY wTypeRid ORDER BY wLine DESC) AS ReturnFistRt 
				FROM dbo.eAirTicketRouteDtl (NOLOCK) WHERE wType='PASSENGER' AND wStatus='A' AND wIsReturn='Y')
		PSDRRT ON PSDRRT.wTypeRid=PSD.RowID AND PSDRRT.ReturnFistRt=1

	  ),tCount AS (
		SELECT wRecordCount = COUNT(1) FROM tResult  
	)  
	SELECT tResult.*, wRecordCount  
	FROM tResult,tCount  
	ORDER BY wUpdDt DESC
	OFFSET @pPageSize * (@pPageNum - 1) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY;  
END;