USE [CRM]
GO

/****** Object:  StoredProcedure [spq].[GetFerryDetailsByPackageId]    Script Date: 7/17/2017 11:20:49 AM ******/
SET ANSI_NULLS ON
GO

SET QUOTED_IDENTIFIER ON
GO


ALTER PROCEDURE [spq].[GetFerryDetailsByPackageId] 
(
	@pBookingStatus VARCHAR (5),
	@pPackageId BIGINT,
	@pTravelPackageStatus VARCHAR(3),
	@pPageSize INT = 999,
	@pPageNum INT = 1,
	@pLangCd Varchar(10) ='en-GB'
)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
    SET NOCOUNT ON;
	
    -- Insert statements for procedure here
	WITH tResult AS (
		SELECT 
			ebf.RowID,
			ebf.wBookingRid,
			ebf.wClassCd, 
			--lpfc.wTitle wClassCd,
			ebf.wTicketType,
			ebf.wPaymentMethod,
			--lpp.wTitle wPaymentMethod,
			ebf.wRouteRid,
			r.wRouteFrom + ' to ' + r.wRouteTo wRoute,
			ebf.wDepartDt,
			ebf.wCurrCode,
			--lpc.wTitle wCurrency,
			ebf.wExpAmt,
			ebf.wQuantity,
			ebf.wTotalAmt,
			ebf.wCost,
			ebf.wRemark,
			ebf.wCrtDt,
			ebf.wCrtBy,
			ebf.wUpdDt,
			ebf.wUpdBy,
			ebf.wOrderNo,
			ebf.wReceiptNo,
			ebf.wUnitAmt,
			ebf.wSeqNo,
			ebf.wUseBlackCard,
			'F' + CAST(ebf.wTicketId AS VARCHAR(20)) AS TicketId,
			ebf.wTicketId,
			ebf.wBookingStatus wStatusCode,
			--lps.wTitle AS wStatusName,
			eb.wDebitDt,
			eb.wRefNo,
			eb.wDebitCounterRid wDebitServiceCounter,
			SC.wName AS wDebitServiceCounterName,
			eb.wDebitAgentCodeIn wDebitAccount,
			CASE WHEN @pLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,
			eb.wDebitCustomerRid wDebitClient,
			CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,
			eb.wTravePkgRid,
			CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName,
			CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
		FROM eBookingFerry ebf
		INNER JOIN eBooking eb ON eb.RowID = ebf.wBookingRid
		INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
		INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
		inner join dbo.mRoute r ON r.RowID =  ebf.wRouteRid
		--inner join dbo.mLookUp lpp ON lpp.wCode = ebf.wPaymentMethod AND lpp.wLangCd= @pLangCd AND lpp.wType = 'PAYMENT_TYPE'
		--inner join dbo.mLookUp lpty ON lpty.wCode = ebf.wTicketType AND lpty.wLangCd= @pLangCd AND lpty.wType = 'FERRY_TICKET_TYPE'
		--inner join dbo.mLookUp lpc ON lpc.wCode = ebf.wCurrCode AND lpc.wLangCd= @pLangCd AND lpc.wType = 'CURRENCY'
		--inner join dbo.mLookUp lpfc ON lpfc.wCode = ebf.wClassCd AND lpfc.wLangCd= @pLangCd AND lpfc.wType = 'FERRY_CLASS'
		--inner join dbo.mLookUp lps ON lps.wCode = ebf.wBookingstatus AND lps.wLangCd= @pLangCd And lps.wType = 'FERRY_STATUS'
		inner join [RollsMary].[dbo].[mUsr]  usr ON usr.RowID=ebf.wUpdBy
		inner join [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID=ebf.wCrtBy
		LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
		LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
		WHERE
		 (	@pBookingStatus = ''
			OR @pBookingStatus IS NULL
			OR @pBookingStatus =  ebf.wBookingstatus
		 )
		 AND
		 (	@pPackageId = ''
			OR @pPackageId IS NULL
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
		    ORDER BY wUpdDt DESC
		   OFFSET @pPageSize * (@pPageNum - 1) ROWS
		   FETCH NEXT @pPageSize ROWS ONLY;
END



GO


