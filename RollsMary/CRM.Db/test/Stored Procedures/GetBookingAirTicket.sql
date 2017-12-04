CREATE PROC test.GetBookingAirTicket
(
	@pBookingRid BIGINT,
	@pRowId BIGINT
)
AS
BEGIN
	SELECT * FROM dbo.eBooking WHERE RowID = @pBookingRid;
	SELECT * from dbo.eBookingAirTicket WHERE RowID = @pRowId;
END;