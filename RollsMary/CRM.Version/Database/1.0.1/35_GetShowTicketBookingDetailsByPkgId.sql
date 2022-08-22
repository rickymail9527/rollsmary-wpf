ALTER PROCEDURE [spq].[GetShowTicketBookingDetailsByPkgId]  
    (     
   @pBookingShowStatus  varchar (3),
   @pwPackageId BIGINT,
   @pwTravelPackageStatus VARCHAR(3),
   @pwLangCd Varchar(10) ='en-GB',  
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
         ROW_NUMBER() OVER ( ORDER BY  stb.RowID)  AS wSeqNo  
	   ,stb.[RowID]  
	   ,stb.[wBookingRid]  
	   ,eb.[wRefNo]
	   ,eb.wTravePkgRid
	   ,stb.[wShowRid]  
	   ,stb.[wOrderNo]  
	   ,eb.[wDebitDt]  
	   ,stb.[wTravelAgencyRid]  
	   ,stb.[wSupplier]  
	   ,stb.[wShowDt]  
	   ,stb.[wCurrCode]	  
	   ,stb.[wTotalQuantity]  
	   ,stb.[wTotalAmt]  
	   ,stb.[wExpenseAmt]  
	   ,stb.[wTotalCost]  
	   ,stb.[wPaymentMethod]  
	   ,stb.[wRecieptNo]  
	   ,stb.[wUseBlackCard]  
	   ,stb.[wRemark]  
	   ,stb.[wStatus]  
	   ,lups.wTitle wBookingShowStatusTitle  
	   ,stb.[wBookingShowStatus]  
	   ,stb.[wCrtBy]  
	   ,stb.[wCrtDt]  
	   ,stb.[wUpdBy]  
	   ,stb.[wUpdDt]  
	   ,ms.wName as showName  
	   ,ms.wIsFullDay AS wIsShowFullDay  
	   ,ms.wPerformanceDt as showPerformaceDate
	   ,eb.wDebitAgentCodeIn wDebitAccount
	   ,lupd.wTitle AS requestedDepartment
	   ,eb.wReqCounterRid AS requestedServiceCounterid  
	   ,MSC.wName AS requestedServiceCounter  
	   ,CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName  
	   ,CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName  
	   ,SC.wName AS wDebitServiceCounterName  
	   ,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  
	   ,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName  
      FROM  dbo.eBookingShow stb  
	  INNER JOIN dbo.mShow ms on ms.RowID = stb.wShowRid  
	  INNER JOIN dbo.eBooking eb on eb.RowID = stb.wBookingRid
	  INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid	  

	  INNER JOIN  [RollsMary].[dbo].[mUsr] usr on   usr.RowID=stb.wUpdBy
	  INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=stb.wCrtBy
	  INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid  
	  LEFT JOIN dbo.mServiceCounter MSC ON MSC.RowID = eb.wReqCounterRid
	  inner join dbo.mLookUp lups on lups.wCode = stb.wBookingShowStatus  AND lups.wLangCd= @pwLangCd AND lups.wType = 'PERFORMANCE_TICKET_STATUS'  
	  inner join dbo.mLookUp lupd on lupd.wCode = eb.wReqDepartment  AND lupd.wLangCd= @pwLangCd AND lupd.wType = 'DEPARTMENT'  
	  LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn  
	  LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
	  
	  WHERE     
	  ( @pBookingShowStatus = ''  
		OR @pBookingShowStatus IS NULL  
		OR @pBookingShowStatus = stb.wBookingShowStatus  
	  )
	  AND
	  (	@pwPackageId = ''
		OR @pwPackageId IS NULL
		OR @pwPackageId = 0
		OR @pwPackageId = eb.wTravePkgRid
	  )
	  AND
	  (	@pwTravelPackageStatus = ''
		OR @pwTravelPackageStatus IS NULL
		OR @pwTravelPackageStatus =  ebtp.wTravelPackageStatus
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
