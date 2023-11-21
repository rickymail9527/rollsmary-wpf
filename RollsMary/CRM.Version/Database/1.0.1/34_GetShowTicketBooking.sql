ALTER PROCEDURE [spq].[GetShowTicketBooking]  
    (  
   @pwStatus  CHAR (1),  
   @pBookingShowStatus  varchar (3),  
   @pwLangCd Varchar(10) ='en-GB',  
   @pPageSize INT = 999,  
   @pPageNum INT = 1,
   @pwBookingRefRid BIGINT = 0  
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
   ,lupd.wTitle AS requestedDepartment  
   ,eb.wReqAgentCodeIn
   ,eb.wReqCounterRid AS requestedServiceCounterid  
   ,eb.wDebitAgentCodeIn 
   ,MSC.wName AS requestedServiceCounter  
   ,daAgent.wAgentCode_Display
   ,CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName  
   ,SC.wName AS wDebitServiceCounterName  
  ,CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName  
  ,CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName  
	FROM    dbo.eBookingShow stb  
  INNER JOIN dbo.mShow ms on ms.RowID = stb.wShowRid  
  INNER JOIN dbo.eBooking eb on eb.RowID = stb.wBookingRid  
  INNER JOIN  [RollsMary].[dbo].[mUsr] usr on   usr.RowID=stb.wUpdBy  
  INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=stb.wCrtBy  
  INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid  
  LEFT JOIN dbo.mServiceCounter MSC ON MSC.RowID = eb.wReqCounterRid  
  INNER JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn  
  LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid  
  inner join dbo.mLookUp lups on lups.wCode = stb.wBookingShowStatus  AND lups.wLangCd= @pwLangCd AND lups.wType = 'PERFORMANCE_TICKET_STATUS'  
  inner join dbo.mLookUp lupd on lupd.wCode = eb.wReqDepartment  AND lupd.wLangCd= @pwLangCd AND lupd.wType = 'DEPARTMENT'  
    WHERE     
  ( @pBookingShowStatus = ''  
            OR @pBookingShowStatus IS NULL  
            OR @pBookingShowStatus = stb.wBookingShowStatus  
  )
  AND ( @pwBookingRefRid = ''
            OR @pwBookingRefRid IS NULL
            OR @pwBookingRefRid = stb.wBookingRid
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