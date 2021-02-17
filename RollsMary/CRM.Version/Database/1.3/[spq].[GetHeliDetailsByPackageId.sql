USE [CRM]
GO

/****** Object:  StoredProcedure [spq].[GetHeliDetailsByPackageId]    Script Date: 7/18/2017 4:36:04 PM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO

ALTER PROCEDURE [spq].[GetHeliDetailsByPackageId]
(
	@pBookingStatus  VARCHAR (5),
	@pPackageId BIGINT,
	@pTravelPackageStatus VARCHAR(3),
    @pLangCd varchar(10) = 'en-gb',
	@pPageSize INT = 999,
	@pPageNum INT = 1
)
AS
BEGIN
	
    SET NOCOUNT ON;
	
    -- Insert statements for procedure here
	WITH tResult AS (
		SELECT
			ebh.RowID, 
			ebh.wBookingRid,
			ebh.wTicketId,
			'H' + CAST(ebh.wTicketId as Varchar(20)) as wTicketNo,
			ebh.wOrderNo,
			ebh.wBookingLocation wBookingLocationCode,
			ebh.wBookingLocation,			
			ebh.wUseBlackCardFlag,			
			ebh.wPaymentMethod,
			ebh.wReceiptNo,
			ebh.wRouteRid,
			r.wRouteFrom + ' to ' + r.wRouteTo wRoute,
			ebh.wDepartDt,
			ebh.wUnitAmt,
			ebh.wQuantity,
			ebh.wExpAmt,
			ebh.wTotalAmt,
			ebh.wCost,
			ebh.wCurrCode,			
			ebh.wAdditionalExp,
			ebh.wRemark,
			ebh.wSeqNo,
			ebh.wCrtDt,
			ebh.wCrtBy,
			ebh.wUpdDt,
			ebh.wUpdBy,			
			ebh.wBookingStatus,
			ebh.wHandlingFee,
			eb.wRefNo,
			eb.wDebitDt,
			eb.wDebitAgentCodeIn wDebitAccount,
			CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,
			eb.wDebitCustomerRid wDebitClient,
			CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,
			eb.wDebitCounterRid,
			SC.wName AS wDebitServiceCounterName,
			eb.wTravePkgRid,
			CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName,
			CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM  [CRM].[dbo].eBookingHeli ebh
		INNER JOIN dbo.eBooking eb on eb.RowID = ebh.wBookingRid
		INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid		
		INNER JOIN dbo.mRoute r on r.RowID =  ebh.wRouteRid		
		INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
		INNER JOIN [RollsMary].[dbo].[mUsr] usr on usr.RowID=ebh.wUpdBy 
		INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=ebh.wCrtBy
		LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
		LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
		WHERE   
		(	@pBookingStatus  = ''
            OR @pBookingStatus  IS NULL
            OR @pBookingStatus  = ebh.wBookingStatus
        )
		AND
		 (	@pPackageId <=0
			OR @pPackageId IS NULL			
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
END

GO


