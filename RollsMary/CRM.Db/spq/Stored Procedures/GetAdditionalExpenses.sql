CREATE PROCEDURE [spq].[GetAdditionalExpenses]
(
	@pBookingStatus VARCHAR(5),
	@pBookingRid BIGINT,
	@pPageSize INT,
	@pPageNum INT,
	@pLangCd VARCHAR(10)
)
AS
BEGIN
    -- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
		IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
        SET @pPageSize = ISNULL(@pPageSize, 999);
		SET @pBookingRid = ISNULL(@pBookingRid, 0);
		SET @pPageNum = ISNULL(@pPageNum, 1);
		SET @pLangCd = LOWER(ISNULL(@pLangCd, 'en-gb'));

        SET NOCOUNT ON;
	
    -- Insert statements for procedure here
	  WITH tResult AS (  
		SELECT
			--CASE WHEN b.wBookingType = 'HELI' THEN	'H' + CAST(h.wTicketId AS VARCHAR) WHEN b.wBookingType = 'AIRTICKET' THEN 'A' + CAST(a.wClientTicketId AS VARCHAR) WHEN b.wBookingType = 'ADDITIONALEXPENSES' THEN CAST(ae.RowID AS VARCHAR) END AS wBookingNo,
			CASE WHEN b.wBookingType = 'HELI' THEN	'H' + CAST(h.wTicketId AS VARCHAR) WHEN b.wBookingType = 'AIRTICKET' THEN 'A' + CAST(a.RowID AS VARCHAR) WHEN b.wBookingType = 'ADDITIONALEXPENSES' THEN CAST(ae.RowID AS VARCHAR) END AS wBookingNo,
			b.wDebitDt AS wDebitDate,
			sc.wName AS wDebitServiceCounter,
			b.wDebitCounterRid,
			daAgent.wAgentCode_Display,
			b.wDebitAgentCodeIn AS wDebitAccount,
			CASE WHEN @pLangCd = 'en-gb' THEN dcAgent.wEName ELSE dcAgent.wCName END AS wDebitClientName,
			b.wDebitCustomerRid AS wDebitClient,
			-- luphtc.wTitle AS PaymentMethodName,
			et.wName AS wExpenseTypeName,
			est.wName AS wExpenseSubtypeName,
			--luphts.wTitle AS wStatusName,
			CASE WHEN @pLangCd = 'en-gb' THEN usr.wName ELSE usr.wCName END AS wUpdByCName,
			CASE WHEN @pLangCd = 'en-gb' THEN crusr.wName ELSE crusr.wCName END AS wCreatedByCName,
			b.RowID As bookingRowID,
			b.wRefNo,
			eb.wRefNo AS 'wParentRefNo',
			eb.wBookingType AS 'wParentBookingType',
			b.wBookingType,			
			ae.*
		FROM dbo.eAdditionalExpense ae		
		INNER JOIN dbo.eBooking b ON b.RowID = ae.wBookingRefRid
		LEFT JOIN dbo.eBooking eb ON eb.RowID = ae.wBookingRid
		LEFT JOIN dbo.eBookingHeli h ON h.wBookingRid = b.RowID
		LEFT JOIN dbo.eBookingAirTicket a ON a.wBookingRid = b.RowID	
		LEFT JOIN dbo.eBookingRestaurant RST ON RST.wBookingRid = b.RowID		
		INNER JOIN  dbo.mServiceCounter sc ON sc.RowID = b.wDebitCounterRid
		LEFT JOIN [RollsMary].[dbo].[mAgent] daAgent ON daAgent.wAgentCodeIn = b.wDebitAgentCodeIn
		LEFT JOIN [RollsMary].[dbo].[mAgent] dcAgent ON dcAgent.wAgentCodeIn = b.wDebitCustomerRid
		INNER JOIN dbo.mExpenseType et ON et.RowID = ae.wExpenseType
		LEFT JOIN dbo.mExpenseSubtype est ON est.RowId = ae.wExpenseSubtype		
		INNER JOIN [RollsMary].[dbo].[mUsr] usr ON usr.RowID=ae.wUpdBy
		INNER JOIN [RollsMary].[dbo].[mUsr] crusr ON crusr.RowID=ae.wCrtBy
		WHERE   
		( @pBookingStatus = '' OR @pBookingStatus IS NULL OR @pBookingStatus = ae.wBookingStatus)
		AND
		(@pBookingRid = 0 OR @pBookingRid = b.RowID)
		),tCount AS (
		SELECT wRecordCount = COUNT(*) FROM tResult
	)
	SELECT tResult.*, wRecordCount
		FROM tResult,tCount
		  ORDER BY wUpdDt DESC
		  OFFSET @pPageSize * (@pPageNum - 1) ROWS
		  FETCH NEXT @pPageSize ROWS ONLY;
    END;