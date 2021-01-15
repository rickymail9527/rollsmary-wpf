ALTER PROCEDURE [spq].[GetPrivateBookingCheckinService]  
    (  
     @pwStatus  VARCHAR (20),  
     @pwLangCd varchar(10) = 'en-gb',  
	 @pPageSize INT = 999,  
     @pPageNum INT = 1   
     )  
AS  
    BEGIN  
        SET NOCOUNT ON;  
   
 WITH tResult AS (  
    SELECT DISTINCT  
     ecis.RowID,   
     ecis.wBookingRid,  
     eb.wDebitAgentCodeIn AS wDebitAccount,  
     eb.wDebitDt, 
     eb.wDebitCounterRid,  
     SC.wName AS wDebitServiceCounterName, 
     CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName, 
     CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName, 
     ecis.wOrderNo,  
     etc.wTicCollPoint,
     etc.wIsCollected,     
     wTotalAmt,   
     eb.wReqDepartment AS wReqDepartment,
     eb.wReqCounterRid AS wServiceCounter,  
     ecis.wStatus,
     ecis.wCrtDt,  
     ecis.wCrtBy,  
     ecis.wUpdDt,  
     ecis.wUpdBy  
     ,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  
     ,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName 
   FROM  [CRM].[dbo].eCheckInService  ecis    
   INNER JOIN [RollsMary].[dbo].[mUsr] usr on usr.RowID=ecis.wUpdBy   
   LEFT JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=ecis.wCrtBy  
   INNER JOIN dbo.eBooking eb on eb.RowID = ecis.wBookingRid  
   INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid  
   INNER JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn  
   INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid     
   INNER JOIN dbo.mLookUp luppt on luppt.wCode = ecis.wPaymentMethod AND luppt.wType = 'PAYMENT_TYPE' AND luppt.wLangCd = @pwLangCd  
   INNER JOIN dbo.mLookUp lupc on lupc.wCode = ecis.wCurrency AND lupc.wType = 'CURRENCY' AND lupc.wLangCd = @pwLangCd  
   INNER JOIN dbo.mLookUp luphts on luphts.wCode = ecis.wStatus AND luphts.wType = 'PRIVATE_PLANE_BOOKING_STATUS' AND luphts.wLangCd = @pwLangCd  
   INNER JOIN [dbo].[eTicketCollection] etc  on etc.wBookingRid = ecis.wBookingRid
  WHERE     
  ( @pwStatus = ''  
            OR @pwStatus IS NULL  
            OR @pwStatus = ecis.wStatus  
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
