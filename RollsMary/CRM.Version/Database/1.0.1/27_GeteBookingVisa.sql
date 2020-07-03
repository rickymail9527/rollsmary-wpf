ALTER PROCEDURE [spq].[GeteBookingVisa]             
    (                        
		 @pwStatus  VARCHAR (20),                        
		 @pwLangCd VARCHAR(10) = 'en-gb',                        
		 @pPageSize INT = 999,                        
		 @pPageNum INT = 1                         
     )                        
AS                        
    BEGIN                        
        SET NOCOUNT ON;       
        WITH tResult AS (                        
        SELECT DISTINCT   
				ebv.RowId,
				ebv.wBookingRid,
				ebv.wOrderNo,
				ebv.wApplyDt,
				ebv.wPlaceOfIssue,
				ebv.wCurrency,
				ebv.wPaymentMethod AS wPaymentMethodCode,
				ebv.wExpenseAmt,
				ebv.wTotalAmt,
				ebv.wStatus AS wStatusCode,
				ebv.wCrtBy,
				ebv.wCrtDt,
				ebv.wUpdBy,
				ebv.wUpdDt,                   
                lupc.wTitle wCurrencyName,                                 
                eb.wDebitAgentCodeIn AS wDebitAccount,                        
				eb.wDebitDt,                       
				eb.wDebitCounterRid AS wDebitServiceCounter,                     
				SC.wName AS wDebitServiceCounterName,                   
				CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,         
			    CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,          
				eb.wReqDepartment AS wReqDepartment,                      
				eb.wReqCounterRid AS wServiceCounter,                         
				luphts.wTitle wStatus,                 
                luppt.wTitle wPaymentMethod,      
				CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  ,                      
				CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName                       
     FROM  [CRM].[dbo].eBookingVisa  ebv                          
			INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebv.wUpdBy                         
			LEFT JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebv.wCrtBy                        
			INNER JOIN dbo.eBooking eb ON eb.RowID = ebv.wBookingRid               
			INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid             
			INNER JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid           
			INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn          
			INNER JOIN dbo.mLookUp luphts ON luphts.wCode = ebv.wStatus AND luphts.wType = 'PRIVATE_PLANE_CHECKIN_STATUS' AND luphts.wLangCd = @pwLangCd          
			INNER JOIN dbo.mLookUp luppt ON luppt.wCode = ebv.wPaymentMethod AND luppt.wType = 'PAYMENT_TYPE' AND luppt.wLangCd = @pwLangCd        
			INNER JOIN dbo.mLookUp lupc ON lupc.wCode = ebv.wCurrency AND lupc.wLangCd= @pwLangCd AND lupc.wType = 'CURRENCY'         
			    
  WHERE                           
			(@pwStatus = ''                        
			OR @pwStatus IS NULL                        
			OR @pwStatus = ebv.wStatus                        
			)                        
			),tCount AS (                        
			SELECT wRecordCount = COUNT(*) FROM tResult    )             
			SELECT tResult.*, wRecordCount                        
			FROM tResult,tCount                        
			 ORDER BY wUpdDt Desc                 
			OFFSET @pPageSize * (@pPageNum - 1) ROWS                        
			FETCH NEXT @pPageSize ROWS ONLY;                        
 END;