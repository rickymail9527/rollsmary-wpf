
CREATE PROCEDURE [spq].[GetBookingCheckInService]
	@pRowID BIGINT
AS
BEGIN
    SET NOCOUNT ON;	  	
				
    IF @@trancount = 0
        SET TRANSACTION ISOLATION LEVEL SNAPSHOT;        
	
    SELECT 
		bcis_t.RowId, 
		bcis_t.wBookingRid,
		bcis_t.wBookDt, 
		bcis_t.wExpAmt, 
		bcis_t.wTotalAmt, 
		bcis_t.wPaymentMethod, 
		bcis_t.wReceiptNo, 
		bcis_t.wCurrCode, 
		bcis_t.wExtraFee, 
		bcis_t.wRemark, 
		bcis_t.wCrtBy, 
		bcis_t.wCrtDt, 
		bcis_t.wTicketCollectionRid, 
		bcis_t.wBookingDateRid, 
		bcis_t.wServiceCounterRid, 
		bcis_t.wOrderNo, 
		bcis_t.wUpdBy, 
		bcis_t.wUpdDt, 
		bcis_t.wSupplier, 
		bcis_t.wRelatedOrderNo, 
		bcis_t.wArrivalTimeToG15nG16, 
		bcis_t.wNoOfBaggage, 
		bcis_t.wPassengerName, 
		bcis_t.wPassengerPhoneTel, 
		bcis_t.wVIPRoom, 
		bcis_t.wVIPRoomPrice, 
		bcis_t.wUnitPrice, 
		bcis_t.wQuantity, 
		bcis_t.wCost, 
		bcis_t.wSeatRequest, 
		bcis_t.wAdditionalFee, 
		bcis_t.wCheckInRemarks, 
		bcis_t.wFlightNo, 
		bcis_t.wDepartAirport, 
		bcis_t.wDestination, 
		bcis_t.wDepartDt, 
		bcis_t.wArrivalDt, 
		bcis_t.wUnqualifiedRid, 
		bcis_t.wBookingStatus, 
		bcis_t.wStatus
	FROM dbo.eBookingCheckInService bcis_t
	WHERE @pRowID = bcis_t.RowID                                                 
END;