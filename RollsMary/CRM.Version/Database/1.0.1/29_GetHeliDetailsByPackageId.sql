ALTER PROCEDURE [spq].[GetHeliDetailsByPackageId]
(
	@pwHeliStatus  VARCHAR (20),
	@pwPackageId BIGINT,
	@pwTravelPackageStatus VARCHAR(3),
    @pwLangCd varchar(10) = 'en-gb',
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
			ebh.RowID, 
			ebh.wBookingRid,
			ebh.wTicketId,
			'H' + CAST(ebh.wTicketId as Varchar(20)) as wTicketNo,
			ebh.wOrderNo,
			ebh.wBookingLocation wBookingLocationCode,
			luphbl.wTitle wBookingLocation,
			ebh.wUseBlackCardFlag,
			luppt.wTitle wPaymentMethod,
			ebh.wPaymentMethod wPaymentMethodCode,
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
			lupc.wTitle wCurrency,
			ebh.wAdditionalExp,
			ebh.wRemark,
			ebh.wSeqNo,
			ebh.wCrtDt,
			ebh.wCrtBy,
			ebh.wUpdDt,
			ebh.wUpdBy,
			luphts.wCode wStatusCode,
			luphts.wTitle wStatus,
			ebh.wHandlingFee,
			eb.wRefNo,
			eb.wDebitDt,
			eb.wDebitAgentCodeIn wDebitAccount,
			CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,
			eb.wDebitCustomerRid wDebitClient,
			CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,
			eb.wDebitCounterRid,
			SC.wName AS wDebitServiceCounterName,
			eb.wTravePkgRid,
			CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName,
			CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
        FROM  [CRM].[dbo].eBookingHeli ebh
		INNER JOIN dbo.eBooking eb on eb.RowID = ebh.wBookingRid
		INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
		LEFT JOIN dbo.eHeliPassengerInfo ehpi on ehpi.wBookingRid = ebh.wBookingRid
		INNER JOIN dbo.mRoute r on r.RowID =  ebh.wRouteRid
		INNER JOIN dbo.mLookUp luphbl on luphbl.wCode = ebh.wBookingLocation AND luphbl.wType = 'HELICOPTER_BOOKING_LOCATION' AND luphbl.wLangCd= @pwLangCd
		INNER JOIN dbo.mLookUp luppt on luppt.wCode = ebh.wPaymentMethod AND luppt.wType = 'PAYMENT_TYPE' AND luppt.wLangCd = @pwLangCd
		INNER JOIN dbo.mLookUp lupc on lupc.wCode = ebh.wCurrCode AND lupc.wType = 'CURRENCY' AND lupc.wLangCd = @pwLangCd
		INNER JOIN dbo.mLookUp luphts on luphts.wCode = ebh.wBookingStatus AND luphts.wType = 'HELICOPTER_BOOKING_STATUS' AND luphts.wLangCd = @pwLangCd
		INNER JOIN dbo.mServiceCounter SC ON SC.RowID = eb.wDebitCounterRid
		INNER JOIN [RollsMary].[dbo].[mUsr] usr on usr.RowID=ebh.wUpdBy 
		INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=ebh.wCrtBy
		LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
		LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
		WHERE   
		(	@pwHeliStatus  = ''
            OR @pwHeliStatus  IS NULL
            OR @pwHeliStatus  = ebh.wBookingStatus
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
END
