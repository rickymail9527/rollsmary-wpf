USE [CRM]
GO

/****** Object:  StoredProcedure [spq].[GetBookingHeli]    Script Date: 7/19/2017 9:13:42 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




ALTER PROCEDURE [spq].[GetBookingHeli]
    (    
	 @pBookingRefRid BIGINT = 0,
     @pLangCd varchar(10)	
    )
AS
    BEGIN
        SET NOCOUNT ON;
	
 IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));        
        SET @pBookingRefRid = ISNULL(@pBookingRefRid, 0);	
		SELECT
			ebh.RowID, 
			ebh.wBookingRid,
			ebh.wTicketId,
			eb.wRefNo as wTicketNo,
			ebh.wOrderNo,
			eb.wDebitDt,			
			ebh.wBookingLocation,
			ebh.wUseBlackCardFlag,			
			wPaymentMethod,
			wReceiptNo,
			ebh.wRouteRid,
			r.wRouteFrom + ' to ' + r.wRouteTo wRoute,
			eb.wDebitAgentCodeIn wDebitAccount,			
			daAgent.wAgentCode_Display,			
			eb.wDebitCustomerRid wDebitClient,			
			CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,			
			eb.wDebitCounterRid,			
			SC.wName AS wDebitServiceCounterName,
			wDepartDt,
			wUnitAmt,
			wQuantity,
			wExpAmt,
			wTotalAmt,
			wCost,
			ebh.wHandlingFee,					
			ebh.wCurrCode,
			ebh.wStatus,			
			ebh.wBookingStatus,			
			ebh.wAdditionalExp,
			ebh.wRemark,
			ebh.wSeqNo,
			ebh.wIsCharteredFlight,
			ebh.wCrtDt,
			ebh.wCrtBy,
			ebh.wUpdDt,
			ebh.wUpdBy
			,CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName
			,CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
			,ebh.wChangeOrderCount
        FROM [dbo].eBookingHeli  ebh  
			INNER JOIN [RollsMary].[dbo].[mUsr] usr on usr.RowID=ebh.wUpdBy 
			INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=ebh.wCrtBy
			INNER JOIN dbo.eBooking eb on eb.RowID = ebh.wBookingRid			
			INNER JOIN  dbo.mServiceCounter sc on sc.RowID = eb.wDebitCounterRid					
			INNER JOIN dbo.mRoute r on r.RowID =  ebh.wRouteRid						
			LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
			LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid		            
		WHERE   		
		 @pBookingRefRid <= 0 OR @pBookingRefRid = ebh.wBookingRid        

END

GO


