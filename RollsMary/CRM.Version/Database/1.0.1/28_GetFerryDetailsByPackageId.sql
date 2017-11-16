ALTER PROCEDURE [spq].[GetFerryDetailsByPackageId] 
(
	@pwFerryStatus VARCHAR (3),
	@pwPackageId BIGINT,
	@pwTravelPackageStatus VARCHAR(3),
	@pPageSize INT = 999,
	@pPageNum INT = 1,
	@pwLangCd Varchar(10) ='en-GB'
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
			ebf.wClassCd  wClassCdcode,
			lpfc.wTitle wClassCd,
			ebf.wTicketType,
			ebf.wPaymentMethod wPaymentMethodcode,
			lpp.wTitle wPaymentMethod,
			ebf.wRouteRid,
			r.wRouteFrom + ' to ' + r.wRouteTo wRoute,
			ebf.wDepartDt,
			ebf.wCurrCode wCurrCode,
			lpc.wTitle wCurrency,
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
			ebf.WRecieptNo,
			ebf.wUnitAmt,
			ebf.wSeqNo,
			'F' + CAST(ebf.wTicketId as Varchar(20)) as TicketId,
			ebf.wTicketId,
			ebf.wStatus wStatusCode,
			lps.wTitle AS wStatusName,
			eb.wDebitDt,
			eb.wRefNo,
			eb.wDebitCounterRid wDebitServiceCounter,
			SC.wName AS wDebitServiceCounterName,
			eb.wDebitAgentCodeIn wDebitAccount,
			CASE WHEN @pwLangCd = 'en-gb' THEN daAgent.wEName ELSE daAgent.wCName END AS wDebitAccountName,
			eb.wDebitCustomerRid wDebitClient,
			CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,
			eb.wTravePkgRid,
			CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName,
			CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName
		FROM eBookingFerry ebf
		INNER JOIN eBooking eb ON eb.RowID = ebf.wBookingRid
		INNER JOIN eBookingTravelPackage ebtp ON ebtp.RowID = eb.wTravePkgRid
		INNER JOIN dbo.mServiceCounter SC on SC.RowID = eb.wDebitCounterRid
		inner join dbo.mRoute r on r.RowID =  ebf.wRouteRid
		inner join dbo.mLookUp lpp on lpp.wCode = ebf.wPaymentMethod AND lpp.wLangCd= @pwLangCd AND lpp.wType = 'PAYMENT_TYPE'
		inner join dbo.mLookUp lpty on lpty.wCode = ebf.wTicketType AND lpty.wLangCd= @pwLangCd AND lpty.wType = 'FERRY_TICKET_TYPE'
		inner join dbo.mLookUp lpc on lpc.wCode = ebf.wCurrCode AND lpc.wLangCd= @pwLangCd AND lpc.wType = 'CURRENCY'
		inner join dbo.mLookUp lpfc on lpfc.wCode = ebf.wClassCd AND lpfc.wLangCd= @pwLangCd AND lpfc.wType = 'FERRY_CLASS'
		inner join dbo.mLookUp lps on lps.wCode = ebf.wStatus AND lps.wLangCd= @pwLangCd And lps.wType = 'FERRY_STATUS'
		inner join [RollsMary].[dbo].[mUsr]  usr on usr.RowID=ebf.wUpdBy
		inner join [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=ebf.wCrtBy
		LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = eb.wDebitAgentCodeIn
		LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = eb.wDebitCustomerRid
		WHERE
		 (	@pwFerryStatus = ''
			OR @pwFerryStatus IS NULL
			OR @pwFerryStatus =  ebf.wStatus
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