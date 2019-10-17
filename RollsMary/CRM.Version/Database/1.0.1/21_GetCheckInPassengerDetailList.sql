ALTER PROCEDURE [spq].[GetCheckInPassengerDetailList]
(          
	  @pwType VARCHAR(10),
      @pwStatus VARCHAR(10),          
      @pwLangCd VARCHAR(10) = 'en-gb',          
      @pPageSize INT = 999,          
      @pPageNum INT = 1           
 )          
AS          
    BEGIN          
        SET NOCOUNT ON;           
 WITH tResult AS (          
  SELECT       
		ROW_NUMBER() OVER (ORDER BY pd.RowID)  AS wSeqNo,
		eb.wRefNo + '-' + RIGHT('000'+CAST((pd.wSeqNo) AS VARCHAR(3)),3) AS wBookingRefNo, 
		pd.wSeqNo AS wPassengerSeqNo,
		ISNULL(wCost, 0) AS wCost,
		eb.wRefNo wRefNo,
		eb.wApprovalAgentCodeIn,
		eb.wDebitAgentCodeIn,
		eb.wReqCustomerRid,          
		p.wAgentCodeIn wAccount,          
		p.wCName,          
		p.wGender,          
		[dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,'ID_NO',@pwLangCd) wPersonTravelDocNo,          
		ISNULL(ebat.WOrderNo, '') AS WOrderNo,         
		pd.RowID,         
		pd.wBookingRid,         
		pd.wCheckInServiceBookingRid,         
		pd.wAirTicketGroupBookingRid,         
		pd.wAirTicketBookingRid,         
		pd.wContactNo1,         
		pd.wContactNo2,         
		pd.wContactNo3,         
		pd.wClientTicketNo,         
		pd.wAirlineId,         
		pd.wDepartFlightNo,         
		pd.wTakeOffDt,         
		pd.wDestination,         
		pd.wBaggageWeight,         
		pd.wPrivatePlaneBookingId,         
		pd.wClientBookingId,         
		pd.wRequesterAcc,         
		pd.wPersonRid,         
		pd.wPersonTravelDocRid,         
		pd.wRemark,         
		pd.wPassengerBookingStatus AS wStatus,         
		pd.wCrtBy,         
		pd.wCrtDt,         
		pd.wUpdDt,         
		pd.wUpdBy, 
		pd.wType,
		pd.wRefRid,
		pd.wIsValidDateLessThanSixMnth,
		eb.wCancelReasonCd wChangeOrderStatus             
		,eb.wReqAgentCodeIn
		,p.wNationality      
		,[dbo].[fnGetDocDetailsByPassengerDetailRid](pd.RowID,'ID_TYPE',@pwLangCd) wIDType,
		etc.wTicCollPoint,                      
		etc.wIsCollected,  
		eb.wReqDepartment AS wReqDepartment,                      
		eb.wReqCounterRid AS wServiceCounter,   
		ecis.wTicketCollectionRid,                   
		ecis.wBookingDateRid,                   
		ecis.wServiceCounterRid,                          
		eb.wDebitDt,
		eb.wExpDt,
		eb.wCancelDt,
		eb.wCancelDebitDt,
		eb.wCancelReasonCd,		                       
		eb.wDebitCounterRid AS wDebitServiceCounter,
		SC.wName AS wDebitServiceCounterName,                   
		CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,         
		CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName
 FROM              
     dbo.ePassengerDetails pd           
     INNER JOIN dbo.eBooking eb ON eb.RowID = pd.wBookingRid   
     INNER JOIN dbo.eCheckinService ecis ON  ecis.wBookingRid = pd.wBookingRid
     INNER JOIN dbo.eBookingAirTicket ebat ON ebat.wBookingRid = pd.wAirTicketGroupBookingRid          
     LEFT JOIN dbo.mPerson p ON p.RowID = pd.wPersonRid         
     INNER JOIN dbo.mLookUp luphts ON luphts.wCode = pd.wStatus AND luphts.wType = 'COMMON_STATUS' AND luphts.wLangCd = @pwLangCd          
	 INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
     INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid           
     INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn          
     LEFT JOIN dbo.eTicketCollection etc ON etc.wbookingRid = pd.wbookingRid               
  WHERE   
	pd.wType = @pwType AND
	pd.wType != '' AND   
        ( @pwStatus = ''          
            OR @pwStatus IS NULL          
            OR @pwStatus = pd.wStatus          
        )          
  ),tCount AS (          
      SELECT wRecordCount = COUNT(*) FROM tResult          
)          
        SELECT tResult.*, wRecordCount          
     FROM tResult,tCount          
     ORDER BY wUpdDt Desc 
     OFFSET @pPageSize * (@pPageNum - 1) ROWS          
     FETCH NEXT @pPageSize ROWS ONLY;          
    END;