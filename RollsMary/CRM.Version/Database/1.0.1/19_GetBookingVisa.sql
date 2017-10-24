ALTER PROCEDURE [spq].[GetBookingVisa] 
    (                        
		 @pwStatus  VARCHAR (20),                        
		 @pwLangCd VARCHAR(10) = 'en-gb',                        
		 @pPageSize INT = 999,                        
		 @pPageNum INT = 1,
		 @pwTravelPackageRid BIGINT = 0,
		 @pwTravelPackageStatus VARCHAR(3) = ''
     )                        
AS                        
    BEGIN                        
        SET NOCOUNT ON;       
        WITH tResult AS (                        
        SELECT DISTINCT   
				ebv.RowId,
				eb.wRefNo,
				eb.wTravePkgRid,
				ebv.wBookingRid,
				ebv.wOrderNo,
				ebv.wApplyDt,
				ebv.wPlaceOfIssue,
				lupi.wTitle As wPlaceOfIssueText,
				ebv.wCurrency,
				ebv.wPaymentMethod AS wPaymentMethodCode,
				ebv.wExpenseAmt,
				ebv.wTotalAmt,
				ebv.wStatus AS wStatusCode,
				ebv.wCrtBy,
				ebv.wCrtDt,
				ebv.wUpdBy,
				ebv.wUpdDt,
				ebv.wRecieptNo,                     
                lupc.wTitle wCurrencyName,                                 
                eb.wDebitAgentCodeIn AS wDebitAccount,                        
				eb.wDebitDt,                       
				eb.wDebitCounterRid AS wDebitServiceCounter,                     
				SC.wName AS wDebitServiceCounterName,                   
				--CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,         
				daAgent.wAgentCode_Display,
			   CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,          
				lupd.wTitle AS wReqDepartment,                    
				eb.wReqCounterRid AS wServiceCounter ,                       
				luphts.wTitle wStatus,                 
				luppt.wTitle wPaymentMethod,      
				CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  ,                      
				CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName                       
     FROM  [CRM].[dbo].eBookingVisa  ebv                          
			INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID = ebv.wUpdBy                         
			INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID = ebv.wCrtBy                        
			INNER JOIN dbo.eBooking eb ON eb.RowID = ebv.wBookingRid
			LEFT JOIN dbo.eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid			
			INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
			LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid           
			INNER JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn          
			INNER JOIN dbo.mLookUp luphts ON luphts.wCode = ebv.wStatus AND luphts.wType = 'ROOM_BOOKING_STATUS' AND luphts.wLangCd = @pwLangCd          
			INNER JOIN dbo.mLookUp luppt ON luppt.wCode = ebv.wPaymentMethod AND luppt.wType = 'PAYMENT_TYPE' AND luppt.wLangCd = @pwLangCd        
			INNER JOIN dbo.mLookUp lupc ON lupc.wCode = ebv.wCurrency AND lupc.wLangCd= @pwLangCd AND lupc.wType = 'CURRENCY' 
			INNER JOIN dbo.mLookUp lupd on lupd.wCode = eb.wReqDepartment  AND lupd.wLangCd= @pwLangCd AND lupd.wType = 'DEPARTMENT'
			INNER JOIN dbo.mLookUp lupi ON lupi.wCode = ebv.wPlaceOfIssue AND lupi.wLangCd= @pwLangCd AND lupi.wType = 'ID_ISSUE_PLACE'        
			    
  WHERE                           
	(
	@pwStatus = ''
	OR @pwStatus IS NULL
	OR @pwStatus = ebv.wStatus
	)
	AND
    (
	@pwTravelPackageRid = ''
	OR @pwTravelPackageRid IS NULL
	OR @pwTravelPackageRid = 0
	OR @pwTravelPackageRid = ebtp.RowID
    )
    AND
    (		
	@pwTravelPackageStatus = ''
	OR @pwTravelPackageStatus IS NULL
	OR @pwTravelPackageStatus =  ebtp.wTravelPackageStatus
    )
	),tCount AS (                        
	SELECT wRecordCount = COUNT(*) FROM tResult    )             
	SELECT tResult.*, wRecordCount           
	FROM tResult,tCount                    
	ORDER BY wUpdDt Desc                    
	OFFSET @pPageSize * (@pPageNum - 1) ROWS                        
	FETCH NEXT @pPageSize ROWS ONLY;                        
 END; 
 