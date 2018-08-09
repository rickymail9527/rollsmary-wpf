USE [CRM]
GO

/****** Object:  StoredProcedure [spq].[GetBookingHeliLst]    Script Date: 7/19/2017 9:13:51 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO




CREATE PROCEDURE [spq].[GetBookingHeliLst]
    (
     @pBookingStatus  VARCHAR (5),
     @pLangCd VARCHAR(10),
	 @pPageSize INT = 999,
	 @pPageNum INT = 1	 
    )
AS
    BEGIN
        SET NOCOUNT ON;
	
 IF @@trancount = 0
            SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        

        SET @pLangCd = LOWER(ISNULL(@pLangCd, 'zh-tw'));
        SET @pBookingStatus = ISNULL(@pBookingStatus, '');       

	WITH tResult AS (
		SELECT DISTINCT
		        ebh.RowID, 
				ebh.wBookingRid,
				ebh.wTicketId,
				ebh.wBookingStatus,
				eb.wDebitDt,
				eb.wRefNo as wTicketNo,
				ebh.wPaymentMethod,
				ebh.wCurrCode,
				ebh.wTotalAmt,
				ebh.wOrderNo,
				ebh.wBookingLocation,
				r.wRouteFrom + ' to ' + r.wRouteTo wRoute,
			    sc.wName AS wDebitServiceCounterName,					
				ebh.wDepartDt,
				ebh.wQuantity,
				ebh.wIsCharteredFlight,
				ebh.wUpdDt,
				eb.wDebitCounterRid,
				eb.wDebitAgentCodeIn wDebitAccount				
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
		( @pBookingStatus = ''
            OR @pBookingStatus IS NULL
            OR @pBookingStatus = ebh.wBookingStatus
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




GO


