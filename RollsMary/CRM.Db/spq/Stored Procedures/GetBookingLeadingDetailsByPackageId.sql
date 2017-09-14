CREATE PROCEDURE [spq].[GetBookingLeadingDetailsByPackageId]  
(   
   @pPackageId BIGINT,
   @pTravelPackageStatus VARCHAR(3),
   @pBookingStatus  varchar (5)= null,  
   @pLangCd Varchar(10) ='en-GB',  
   @pPageSize INT = 999,  
   @pPageNum INT = 1   
)  
AS  
    BEGIN  
 -- SET NOCOUNT ON added to prevent extra result sets from  
 -- interfering with SELECT statements.  
        SET NOCOUNT ON;  
   
    -- Insert statements for procedure here  
 WITH tResult AS (  
       SELECT  
        ROW_NUMBER() OVER ( ORDER BY  bt.RowID)  AS wSeqNo  
		,bt.[RowID]  
		,bt.[wBookingRid]  
		,eb.[wRefNo]
		,eb.[wTravePkgRid]
		,bt.[wRegion]  
		,bt.[wTravelAgencyRid]
		,mta.wName AS wAgencyName
		,bt.[wOrderNo]  
		,bt.[wNoofPolice]  
		,eb.[wDebitDt]  			 
		,bt.[wStartDt] 
		,bt.[wPaymentMethod] 
		,bt.[wReceiptNo]  	 		
		,bt.[wExpenseAmt]  
		,bt.[wTotalAmt]  	
		,bt.[wTotalCost]  				
		,bt.[wCurrCode]  
		,bt.[wRemark]  
		,bt.[wStatus]  
		,bt.[wBookingStatus]  
		,bt.[wCrtBy]  
		,bt.[wCrtDt]  
		,bt.[wUpdBy]  
		,bt.[wUpdDt]  			
		,eb.wReqDepartment
		,eb.wReqCounterRid AS requestedServiceCounterid  
		,eb.wDebitAgentCodeIn
		,scr.wName AS wRequestedServiceCounter  
		,CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName  
		,CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName  
		,sc.wName AS wDebitServiceCounterName  
		,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  
		,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName         
      FROM    
		  dbo.eBookingLeading bt  	  
		  INNER JOIN dbo.eBooking eb on eb.RowID = bt.wBookingRid
		  INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid 
		  INNER JOIN  [RollsMary].[dbo].[mUsr] usr on   usr.RowID=bt.wUpdBy  
		  INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=bt.wCrtBy  	  
		  INNER JOIN  dbo.mServiceCounter sc on sc.RowID = eb.wDebitCounterRid	  
		  INNER JOIN  dbo.mServiceCounter scr on scr.RowID = eb.wReqCounterRid
		  LEFT JOIN dbo.mTravelAgency  mta on mta.RowID=bt.wTravelAgencyRid
		  LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn  
		  LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
	  WHERE     
		( @pBookingStatus = ''  
            OR @pBookingStatus IS NULL  
            OR @pBookingStatus = bt.wBookingStatus  
		)		
		AND
		(
			@pPackageId IS NULL
			OR @pPackageId = 0
			OR @pPackageId = eb.wTravePkgRid
		)
		AND
		(	@pTravelPackageStatus = ''
			OR @pTravelPackageStatus IS NULL
			OR @pTravelPackageStatus =  ebtp.wTravelPackageStatus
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