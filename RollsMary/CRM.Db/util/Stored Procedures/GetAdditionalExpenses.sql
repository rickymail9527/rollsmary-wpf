CREATE PROCEDURE [util].[GetAdditionalExpenses]
(
	@pBookingStatus char(2),
	@pBookingRid BIGINT = 0,
	@pPageSize INT = 999,
	@pPageNum INT = 1,
	@pwLangCd varchar(10) = 'en-gb'
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
	  WITH tResult AS (  
		SELECT
			--CASE WHEN b.wBookingType = 'HELI' THEN	'H' + CAST(h.wTicketId AS VARCHAR) WHEN b.wBookingType = 'AIRTICKET' THEN 'A' + CAST(a.wClientTicketId AS VARCHAR) WHEN b.wBookingType = 'ADDITIONALEXPENSES' THEN CAST(ae.RowID AS VARCHAR) END AS wBookingNo,
			CASE WHEN b.wBookingType = 'HELI' THEN	'H' + CAST(h.wTicketId AS VARCHAR) WHEN b.wBookingType = 'AIRTICKET' THEN 'A' + CAST(a.RowID AS VARCHAR) WHEN b.wBookingType = 'ADDITIONALEXPENSES' THEN CAST(ae.RowID AS VARCHAR) END AS wBookingNo,
			b.wDebitDt as wDebitDate,
			sc.wName AS wDebitServiceCounter,
			b.wDebitCounterRid,
			daAgent.wAgentCode_Display,
			b.wDebitAgentCodeIn as wDebitAccount,
			CASE WHEN @pwLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,
			b.wDebitCustomerRid as wDebitClient,
			luphtc.wTitle as PaymentMethodName,
			et.wName as wExpenseTypeName,
			est.wName as wExpenseSubtypeName,
			luphts.wTitle as wStatusName,
			CASE WHEN @pwLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName,
			CASE WHEN @pwLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName,
			b.RowID As bookingRowID,
			b.wRefNo,
			eb.wRefNo AS 'wParentRefNo',
			eb.wBookingType AS 'wParentBookingType',
			b.wBookingType,
			ae.*
		FROM dbo.eAdditionalExpense ae		
		INNER JOIN dbo.eBooking b on b.RowID = ae.wBookingRefRid
		LEFT JOIN dbo.eBooking eb on eb.RowID = ae.wBookingRid
		LEFT JOIN dbo.eBookingHeli h on h.wBookingRid = b.RowID
		LEFT JOIN dbo.eBookingAirTicket a on a.wBookingRid = b.RowID	
		LEFT JOIN dbo.eBookingRestaurant RST on RST.wBookingRid = b.RowID		
		INNER JOIN  dbo.mServiceCounter sc on sc.RowID = b.wDebitCounterRid
		LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent on daAgent.wAgentCodeIn = b.wDebitAgentCodeIn
		LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent on dcAgent.wAgentCodeIn = b.wDebitCustomerRid
		INNER JOIN dbo.mExpenseType et on et.RowID = ae.wExpenseType
		LEFT JOIN dbo.mExpenseSubtype est on est.RowId = ae.wExpenseSubtype
		INNER JOIN dbo.mLookUp lupc on lupc.wCode = ae.wCurrCode AND lupc.wLangCd= @pwLangCd AND lupc.wType = 'CURRENCY'
		LEFT JOIN dbo.mLookUp luphtc on luphtc.wCode = ae.wPaymentMethod AND luphtc.wType = 'PAYMENT_TYPE' AND luphtc.wLangCd=@pwLangCd
		INNER JOIN dbo.mLookUp luphts on luphts.wCode = ae.wBookingStatus AND luphts.wType = 'ADDITIONAL_EXPENSES_STATUS' AND luphts.wLangCd = @pwLangCd
		INNER JOIN [RollsMary].[dbo].[mUsr] usr on usr.RowID=ae.wUpdBy
		INNER JOIN [RollsMary].[dbo].[mUsr] crusr on crusr.RowID=ae.wCrtBy
		WHERE   
		( @pBookingStatus = '' OR @pBookingStatus IS NULL OR @pBookingStatus = ae.wBookingStatus)
		AND
		(@pBookingRid = 0 OR @pBookingRid IS NULL OR @pBookingRid = b.RowID)
		),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wUpdDt desc
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;