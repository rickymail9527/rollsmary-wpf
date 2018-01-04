CREATE PROC [test].[GetBookingAirTicket]
(
    @pBookingRid BIGINT,
    @pRowId BIGINT,
    @pResult NVARCHAR(MAX) OUTPUT
)
AS
BEGIN
    DECLARE @sBookingXML NVARCHAR(MAX), @sAirTicketXML NVARCHAR(MAX);

    SET @sBookingXML = (SELECT TOP 10 * FROM dbo.eBooking FOR XML RAW('Booking'), ROOT('Bookings'))

    SET @sAirTicketXML = (SELECT TOP 10 * FROM dbo.eBookingAirTicket FOR XML RAW('AirTicket'), ROOT('AirTickets'))

    SET @pResult = CONCAT('<Record>', @sBookingXML, @sAirTicketXML, '</Record>');

    SELECT
        RowID,
        wBookingType
    FROM dbo.eBooking
END;