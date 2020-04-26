ALTER PROCEDURE [spq].[GetRoomExpensesByRoomBookingId]
 (   
  @pBookingRid BIGINT,  
  @pLangCd varchar(10) = 'en-gb',  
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
   '' as wDebitDate,  
   SC.wName AS wDebitServiceCounter,    
   CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccount,     
   CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClient,  
   luphtc.wTitle as PaymentMethodName,  
   ebr.wOrderNo as OrderNo,  
   et.wName as wExpenseTypeName,  
   est.wName as wExpenseSubtypeName,  
   luphts.wTitle as wStatusName,  
   ae.[RowID]  
    ,ae.[wOrderNo]  
    ,ae.[wBookingRid]  
    ,ae.[wRoomBookingRid]  
    ,ae.[wBookingRefRid]
    ,ebr.[wHotelBookingRid]
    ,ae.[wExpenseType]  
    ,ae.[wExpenseSubtype]  
    ,ae.[wPaymentMethod]  
    ,ae.[wRecieptNo]  
    ,ae.[wExpAmt]  
    ,ae.[wTotalAmt]  
    ,ae.[wCost]  
    ,ae.[wCurrcode]  
    ,ae.[wIsUseBlackCard]  
    ,ae.[wRemark]  
    ,ae.[wSeqNo]  
    ,ae.[wCrtDt]  
    ,ae.[wCrtBy]  
    ,ae.[wUpdDt]  
    ,ae.[wUpdBy]  
    ,ae.[wStatus]  
  FROM      
   dbo.eAdditionalExpenses ae  
   Inner Join eBookingRoom ebr on ebr.RowID = ae.wRoomBookingRid  
   Inner Join eBookingHotel ebh on ebh.RowID = ebr.wHotelBookingRid  
   Inner Join eBooking eb on eb.RowID = ebh.wBookingRid  
   INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid   
   LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn  
      LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid  
   inner join dbo.mExpenseType et on et.RowID = ae.wExpenseType  
   left join dbo.mExpenseSubtype est on est.RowId = ae.wExpenseSubtype  
   left join dbo.mLookUp luphtc on luphtc.wCode = ae.wPaymentMethod AND luphtc.wType = 'PAYMENT_TYPE' and luphtc.wLangCd=@pLangCd  
   left join dbo.mLookUp luphts on luphts.wCode = ae.wStatus AND luphts.wType = 'ADDITIONAL_EXPENSES_STATUS' and luphts.wLangCd = @pLangCd  
  WHERE ae.wRoomBookingRid = @pBookingRid   
  
  ),tCount AS (  
      SELECT wRecordCount = COUNT(*) FROM tResult  
           )  
        SELECT tResult.*, wRecordCount  
     FROM tResult,tCount  
     ORDER BY wUpdDt Desc
     OFFSET @pPageSize * (@pPageNum - 1) ROWS  
     FETCH NEXT @pPageSize ROWS ONLY;  
END;