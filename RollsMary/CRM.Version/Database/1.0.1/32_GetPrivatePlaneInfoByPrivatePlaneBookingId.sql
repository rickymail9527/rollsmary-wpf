ALTER PROCEDURE [spq].[GetPrivatePlaneInfoByPrivatePlaneBookingId]                 
    (                            
     @pBookingRId  BIGINT,                        
     @pwLangCd VARCHAR(10) = 'en-gb',                            
     @pPageSize INT = 999,                            
     @pPageNum INT = 1                             
     )                            
AS                            
    BEGIN                            
        SET NOCOUNT ON;                            
                             
 WITH tResult AS (                            
    SELECT DISTINCT                         
          ebpp.wExpenseAmt,                      
          ebpp.wRecieptNo,                       
          lupc.wTitle wCurrency,                       
          ebpp.wExtraFee,                       
          ebpp.wRemark,                        
          ebpp.RowID,                             
          ebpp.wBookingRid,                            
          eb.wDebitAgentCodeIn AS wDebitAccount,                            
          eb.wDebitDt,                           
          eb.wDebitCounterRid AS wDebitServiceCounter,                         
	      SC.wName AS wDebitServiceCounterName,                       
          CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,             
          CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,              
       ebpp.wOrderNo,                            
       wTotalAmt,                             
       eb.wReqDepartment AS wReqDepartment,                          
       eb.wReqCounterRid AS wServiceCounter,                            
       ebpp.wCrtDt,                            
       ebpp.wCrtBy,                            
       ebpp.wUpdDt,                            
       ebpp.wUpdBy ,                    
       luphts.wTitle wStatus,                    
          luphts.wCode wStatusCode,                   
       luppt.wTitle wPaymentMethod,          
    CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  ,                          
    CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName                           
   FROM  [CRM].[dbo].eBookingPrivatePlane  ebpp                              
         INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID=ebpp.wUpdBy                             
         LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID=ebpp.wCrtBy                            
         INNER JOIN dbo.eBooking eb ON eb.RowID = ebpp.wBookingRid                   
		 INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid                 
         INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid               
         INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn              
         INNER JOIN dbo.mLookUp luphts ON luphts.wCode = ebpp.wStatus AND luphts.wType = 'PRIVATE_PLANE_CHECKIN_STATUS' AND luphts.wLangCd = @pwLangCd              
         INNER JOIN dbo.mLookUp luppt ON luppt.wCode = ebpp.wPaymentMethod AND luppt.wType = 'PAYMENT_TYPE' AND luppt.wLangCd = @pwLangCd            
         INNER JOIN dbo.mLookUp lupc ON lupc.wCode = ebpp.wCurrency AND lupc.wLangCd= @pwLangCd AND lupc.wType = 'CURRENCY'             
  WHERE                               
        ( ebpp.wBookingRid = @pBookingRId                      
        )                            
        ),tCount AS (                            
         SELECT wRecordCount = COUNT(*) FROM tResult    )                 
        SELECT tResult.*, wRecordCount                            
        FROM tResult,tCount                            
        ORDER BY wUpdDt Desc                       
        OFFSET @pPageSize * (@pPageNum - 1) ROWS                            
       FETCH NEXT @pPageSize ROWS ONLY;                            
 END;
