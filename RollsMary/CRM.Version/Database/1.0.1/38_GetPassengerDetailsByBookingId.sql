ALTER PROCEDURE [spq].[GetPassengerDetailsByBookingId] --19000000012531,'FERRY'
@pBookingRid BIGINT,
@pwType VARCHAR(10),
@pwLangCd VARCHAR(10) = 'en-gb', 
@pPageSize INT = 999,
@pPageNum INT = 1  
AS 
BEGIN 
-- SET NOCOUNT ON added to prevent extra result sets from 
SET NOCOUNT ON;

IF @pwType ='CS' OR @pwType ='AIRTICKET' OR @pwType ='HELI' OR @pwType ='FERRY'
BEGIN
	WITH tResult AS (
	SELECT DISTINCT 
			   1 AS wSeqNo,  
			   ecippi.wSeqNo AS wPassengerSeqNo,
			   ISNULL(ecippi.wCost,0)AS wCost, 
			   ISNULL(wIsValidDateLessThanSixMnth,'') As wIsLessThanHalfYear,  
			   p.wAgentCodeIn wAccount, 
			   -- CASE WHEN @pwLangCd = 'en-gb' THEN ma.wEName ELSE ma.wCName END AS wAccountName,
			   daAgent.wAgentCode_Display AS wAccountName,	
			   p.wCName, 
			   p.wGender,
			   [dbo].[fnGetDocDetailsByPassengerDetailRid](ecippi.RowId,'ID_NO',@pwLangCd) wPersonTravelDocNo,  
			   ISNULL(ebat.WOrderNo,'') as WOrderNo,  
			   ecippi.RowId,
			   ecippi.wBookingRid,
			   ecippi.wCheckInServiceBookingRid,
			   ecippi.wAirTicketGroupBookingRid,
			   ecippi.wAirTicketBookingRid,
			   ecippi.wContactNo1,
			   ecippi.wContactNo2,
			   ecippi.wContactNo3,
			   ecippi.wClientTicketNo,
			   ecippi.wAirlineId,
			   ecippi.wDepartFlightNo,
			   ecippi.wTakeOffDt,
			   ecippi.wDestination,
			   ecippi.wBaggageWeight,
			   ecippi.wPrivatePlaneBookingId,
			   ecippi.wClientBookingId,
			   ecippi.wRequesterAcc,
			   ecippi.wPersonRid,
			   ecippi.wPersonTravelDocRid,
			   ecippi.wRemark,
			   ecippi.wStatus,
			   ecippi.wCrtBy,
			   ecippi.wCrtDt,
			   ecippi.wUpdDt,
			   ecippi.wUpdBy,
			   ecippi.wType,
			   ecippi.wIsValidDateLessThanSixMnth,
			   ecippi.wRefRid,
			   ecippi.wApplicationType,
			   ecippi.wApplicationStatus,
			   ecippi.wAmount,
			   ISNULL(eb.wCancelReasonCd,'') AS wChangeOrderStatus,
			   ISNULL(p.wStatus,'') As wPersonStatus,
			   ISNULL(mluppr.wTitle,'') AS wPersonRole,
			   ISNULL(eb.wRefNo,'')As wRefNo,
			   ISNULL(p.wNickname,'')As wNickname,
			   ISNULL(p.wEName,'') AS wEName,
			   [dbo].[fnGetDocDetailsByPassengerDetailRid](ecippi.RowId,'ID_TYPE',@pwLangCd) wPersonTravelDocTypeName,
			   ecippi.wCasinoCardRid,
			   ecippi.wRoomBookingRid,
			   ecippi.wCancelBy,
			   ecippi.wCancelDebitDt,
			   ecippi.wCancelDt,
			   ecippi.wCancelReasonCd,
			   ecippi.wPassengerBookingStatus,
			   ecippi.wChangeOrderCount
		FROM  dbo.ePassengerDetails ecippi 
		INNER JOIN dbo.eBooking eb on eb.RowID = ecippi.wBookingRid 
		LEFT JOIN dbo.eBookingAirTicket ebat on ebat.wBookingRid = ecippi.wAirTicketGroupBookingRid  		
		LEFT JOIN dbo.mPerson p on p.RowID = ecippi.wPersonRid 
		LEFT JOIN RollsMary.dbo.mAgent ma on ma.wAgentCodeIn = ecippi.wRequesterAcc
		LEFT JOIN RollsMary.dbo.mAgent daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
		LEFT JOIN dbo.mLookUp mluppr on mluppr.wCode = p.wRole AND mluppr.wLangCd = @pwLangCd AND mluppr.wType =  'PERSON_ROLE'
		
	  WHERE (ecippi.wBookingRid = @pBookingRid  AND ecippi.wType = @pwType)	
	  ),tCount AS (
		SELECT wRecordCount = COUNT(1) FROM tResult  
	)  

	SELECT tResult.*, wRecordCount  
	FROM tResult,tCount  
	ORDER BY wCrtDt, wSeqNo  
	OFFSET @pPageSize * (@pPageNum - 1) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY;  

END
ELSE IF @pwType ='HOTEL'
BEGIN
	-- this section is only for RoomBooking client info
	WITH tResult AS (
	SELECT DISTINCT  
			   CAST(ROW_NUMBER() OVER(ORDER BY ecippi.wUpdDt DESC) AS INT) AS wSeqNo,  
			   ecippi.wSeqNo AS wPassengerSeqNo, 
			   CAST(0 AS DECIMAL(18,4)) AS wCost,  
			   CAST('N' AS CHAR(1)) As wIsLessThanHalfYear,   
			   p.wAgentCodeIn wAccount,  
			   wCName,  
			   p.wGender,
			   ptd.wIDNo wPersonTravelDocNo,  
			   CAST('-1' AS VARCHAR(20))  AS WOrderNo,   
			   ecippi.RowId, 
			   ecippi.wBookingRid, 
			   ecippi.wCheckInServiceBookingRid, 
			   ecippi.wAirTicketGroupBookingRid, 
  			   ecippi.wAirTicketBookingRid, 
			   ecippi.wContactNo1, 
			   ecippi.wContactNo2, 
			 ecippi.wContactNo3, 
			   ecippi.wClientTicketNo, 
			   ecippi.wAirlineId, 
			   ecippi.wDepartFlightNo, 
			   ecippi.wTakeOffDt, 
			  ecippi.wDestination, 
			   ecippi.wBaggageWeight, 
			   ecippi.wPrivatePlaneBookingId, 
			   ecippi.wClientBookingId, 
			   ecippi.wRequesterAcc, 
			   ecippi.wPersonRid, 
			   ecippi.wRemark, 
			   ecippi.wStatus, 
			   ecippi.wCrtBy, 
			   ecippi.wCrtDt,
			   ecippi.wUpdDt, 
			   ecippi.wUpdBy,
			   ecippi.wType,
			   ecippi.wIsValidDateLessThanSixMnth,
			   ecippi.wRefRid,
			   ecippi.wApplicationType,
			   ecippi.wApplicationStatus,
			   ecippi.wAmount,
			   ISNULL(eb.wCancelReasonCd,'') AS wChangeOrderStatus,
			   ISNULL(p.wStatus,'') As wPersonStatus,
			   ISNULL(mluppr.wTitle,'') AS wPersonRole,
			   ISNULL(eb.wRefNo,'') As wRefNo,
			   ISNULL(p.wNickname,'')As wNickname,
			   ISNULL(p.wEName,'') AS wEName,
			   lupit.wTitle wPersonTravelDocTypeName,
			   ecippi.wCasinoCardRid,
			   ecippi.wRoomBookingRid,
			   ecippi.wCancelBy,
			   ecippi.wCancelDebitDt,
			   ecippi.wCancelDt,
			   ecippi.wCancelReasonCd,
			   ecippi.wPassengerBookingStatus,
			   ecippi.wChangeOrderCount
	FROM (SELECT * FROM dbo.ePassengerDetails (NOLOCK) WHERE wRoomBookingRid=@pBookingRid AND wType = @pwType) ecippi
	INNER JOIN dbo.eBooking (NOLOCK) eb ON eb.RowID = ecippi.wBookingRid			    
	LEFT JOIN dbo.mPerson p (NOLOCK) ON p.RowID = ecippi.wPersonRid 
	LEFT JOIN dbo.mPersonTravelDoc (NOLOCK) ptd ON ptd.RowID = ecippi.wPersonTravelDocRid 
	LEFT JOIN dbo.mLookUp (NOLOCK) mluppr ON mluppr.wCode = p.wRole AND mluppr.wLangCd = @pwLangCd AND mluppr.wType =  'PERSON_ROLE'
	LEFT join dbo.mLookUp (NOLOCK) lupit ON lupit.wCode = ptd.wIDType AND lupit.wType = 'ID_TYPE' and lupit.wLangCd=@pwLangCd  
	),tCount AS (  
	SELECT wRecordCount = COUNT(1) FROM tResult  
	)  

	SELECT tResult.*, wRecordCount  
	FROM tResult,tCount  
	ORDER BY wUpdDt Desc
	OFFSET @pPageSize * (@pPageNum - 1) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY;  
END
ELSE 
BEGIN
WITH tResult AS (
	SELECT DISTINCT  
			   1 AS wSeqNo,  
			   ecippi.wSeqNo AS wPassengerSeqNo, 
			   ISNULL(ecippi.wCost,0)AS wCost, 
			   ISNULL(wIsValidDateLessThanSixMnth,'') As wIsLessThanHalfYear,  
			   p.wAgentCodeIn wAccount,  
			   CASE WHEN @pwLangCd = 'en-gb' THEN ma.wEName ELSE ma.wCName END AS wAccountName,
			   p.wCName, 
			   p.wGender,
			   ptd.wIDNo wPersonTravelDocNo,  
			   ISNULL(ebat.WOrderNo,'') as WOrderNo,  
			   ecippi.RowId, 
			   ecippi.wBookingRid, 
			   ecippi.wCheckInServiceBookingRid, 
			   ecippi.wAirTicketGroupBookingRid, 
  			   ecippi.wAirTicketBookingRid, 
			   ecippi.wContactNo1, 
			   ecippi.wContactNo2, 
			   ecippi.wContactNo3, 
			   ecippi.wClientTicketNo, 
			   ecippi.wAirlineId, 
			   ecippi.wDepartFlightNo, 
			   ecippi.wTakeOffDt, 
			   ecippi.wDestination, 
			   ecippi.wBaggageWeight, 
			   ecippi.wPrivatePlaneBookingId, 
			   ecippi.wClientBookingId, 
			   ecippi.wRequesterAcc, 
			   ecippi.wPersonRid, 
			   ecippi.wPersonTravelDocRid,
			   ecippi.wRemark, 
			   ecippi.wStatus, 
			   ecippi.wCrtBy, 
			   ecippi.wCrtDt,
			   ecippi.wUpdDt, 
			   ecippi.wUpdBy,
			   ecippi.wType,
			   ecippi.wIsValidDateLessThanSixMnth,
			   ecippi.wRefRid,
			   ecippi.wApplicationType,
			   ecippi.wApplicationStatus,
			   ecippi.wAmount,
			   ISNULL(eb.wCancelReasonCd,'') AS wChangeOrderStatus,
			   ISNULL(p.wStatus,'') As wPersonStatus,
			   ISNULL(mluppr.wTitle,'') AS wPersonRole,
			   ISNULL(eb.wRefNo,'') As wRefNo,
			   ISNULL(p.wNickname,'')As wNickname,
			   ISNULL(p.wEName,'') AS wEName,
			   lupit.wTitle wPersonTravelDocTypeName,
			   ecippi.wCasinoCardRid,
			   ecippi.wRoomBookingRid,
			   ecippi.wCancelBy,
			   ecippi.wCancelDebitDt,
			   ecippi.wCancelDt,
			   ecippi.wCancelReasonCd,
			   ecippi.wPassengerBookingStatus,
			   ecippi.wChangeOrderCount
		FROM  dbo.ePassengerDetails ecippi 
	INNER JOIN dbo.eBooking (NOLOCK) eb ON eb.RowID = ecippi.wBookingRid			    
	LEFT JOIN dbo.mPerson p (NOLOCK) ON p.RowID = ecippi.wPersonRid 
	LEFT JOIN dbo.eBookingAirTicket ebat on ebat.wBookingRid = ecippi.wAirTicketGroupBookingRid 
	LEFT JOIN RollsMary.dbo.mAgent ma on ma.wAgentCodeIn = ecippi.wRequesterAcc
	LEFT JOIN dbo.mPersonTravelDoc (NOLOCK) ptd ON ptd.RowID = ecippi.wPersonTravelDocRid 
	LEFT JOIN dbo.mLookUp (NOLOCK) mluppr ON mluppr.wCode = p.wRole AND mluppr.wLangCd = @pwLangCd AND mluppr.wType =  'PERSON_ROLE'
	LEFT join dbo.mLookUp (NOLOCK) lupit ON lupit.wCode = ptd.wIDType AND lupit.wType = 'ID_TYPE' and lupit.wLangCd=@pwLangCd  
 WHERE (ecippi.wBookingRid = @pBookingRid  AND ecippi.wType = @pwType)	
	),tCount AS (  
	SELECT wRecordCount = COUNT(1) FROM tResult  
	)  

	SELECT tResult.*, wRecordCount  
	FROM tResult,tCount  
	ORDER BY wUpdDt Desc
	OFFSET @pPageSize * (@pPageNum - 1) ROWS  
	FETCH NEXT @pPageSize ROWS ONLY;  
END
END;