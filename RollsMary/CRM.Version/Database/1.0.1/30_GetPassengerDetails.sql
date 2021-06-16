ALTER PROCEDURE [spq].[GetPassengerDetails]
    (          
      @pwStatus  VARCHAR (10),          
      @pwLangCd VARCHAR(10) = 'en-gb',          
      @pPageSize INT = 999,          
      @pPageNum INT = 1           
    )          
AS          
    BEGIN          
        SET NOCOUNT ON;           
 WITH tResult AS (          
  SELECT       
  ROW_NUMBER() OVER ( ORDER BY ecippi.RowID)  AS wSeqNo, 
  ecippi.wSeqNo AS wPassengerSeqNo, 
     wCost,          
  wIsLessThanHalfYear,           
  p.wAgentCodeIn wAccount,          
    p.wCName,          
     p.wGender,          
  ptd.wIDNo wPersonTravelDocNo,          
  ebat.WOrderNo,         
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
	 ecippi.wApplicationType,         
     ecippi.wApplicationStatus,         
     ecippi.wAmount,         
     ecippi.wBaggageWeight,         
     ecippi.wPrivatePlaneBookingId,         
     ecippi.wClientBookingId,         
     ecippi.wRequesterAcc,         
     ecippi.wPersonRid,         
     ecippi.wPersonTravelDocRid,         
     ecippi.wRemark,         
      luphts.wTitle wStatus,         
     ecippi.wCrtBy,         
     ecippi.wCrtDt,         
     ecippi.wUpdDt,         
     ecippi.wUpdBy,
	 ecippi.wType,
	 ecippi.wIsValidDateLessThanSixMnth,
	 ecippi.wRefRid,       
     eb.wCancelReasonCd wChangeOrderStatus             
     ,p.wNationality      
     ,ptd.wIDType  ,
       etc.wTicCollPoint,                      
       etc.wIsCollected,  
      eb.wReqDepartment AS wReqDepartment,                      
       eb.wReqCounterRid AS wServiceCounter,   
          ecis.wTicketCollectionRid,                   
         ecis.wBookingDateRid,                   
          ecis.wServiceCounterRid,   
      eb.wDebitAgentCodeIn AS wDebitAccount,                        
          eb.wDebitDt,                       
          eb.wDebitCounterRid AS wDebitServiceCounter,                     
		SC.wName AS wDebitServiceCounterName,                   
          CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,         
          CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,      
      ptd.wIDNo    
        
 FROM              
     dbo.ePassengerDetails ecippi           
     INNER JOIN dbo.eBooking eb ON eb.RowID = ecippi.wBookingRid   
     LEFT JOIN dbo.eCheckinService ecis ON  ecippi.wCheckInServiceBookingRid = ecis.rowid 
     INNER JOIN dbo.eBookingAirTicket ebat ON ebat.wBookingRid = ecippi.wAirTicketGroupBookingRid          
     INNER JOIN dbo.eAirTicketPassengerInfo etpi ON etpi.RowId = ecippi.wAirTicketBookingRid          
     INNER JOIN dbo.mPerson p ON p.RowID = ecippi.wPersonRid         
     INNER JOIN dbo.mPersonTravelDoc ptd ON ptd.RowID = ecippi.wPersonTravelDocRid         
     INNER JOIN dbo.mLookUp luphts ON luphts.wCode = ecippi.wStatus AND luphts.wType = 'PRIVATE_PLANE_CHECKIN_STATUS' AND luphts.wLangCd = @pwLangCd          
--     INNER JOIN [RollsMary].dbo.mCompany mc ON mc.RowID = eb.wDebitCounterRid             
	 INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
     INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid           
     INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn          
     LEFT JOIN dbo.eTicketCollection etc ON etc.wbookingRid = ecippi.wbookingRid   
   
  WHERE             
        (   @pwStatus = ''          
            OR @pwStatus IS NULL          
            OR @pwStatus = ecippi.wStatus          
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
	