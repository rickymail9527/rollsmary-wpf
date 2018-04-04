CREATE PROCEDURE [spq].[GetBookingHotel]
(
    @pBookingHotelRid BIGINT = 0 ,
    @pLangCd VARCHAR(20) = 'en-gb'
)
AS
    BEGIN
        SET NOCOUNT ON;  

        SET @pBookingHotelRid = IIF(@pBookingHotelRid <= 0, NULL, @pBookingHotelRid);

        SELECT
            bh.RowID, 
            bh.wBookingRid, 
            bh.wRequestRid, 
            bh.wUseTravelAgency, 
            bh.wTravelAgencyRid, 
            bh.wRoomInProgress, 
            bh.wRoomCompleted, 
            bh.wRoomNotArrange, 
            bh.wRoomCancelled, 
            bh.wRoomUnQualified, 
            bh.wQuantity, 
            bh.wRegion, 
            bh.wIsAgentHotel, 
            bh.wStartDate, 
            bh.wEndDate, 
            bh.wDayOfStay, 
            bh.wBedType, 
            bh.wPaymentMethod, 
            bh.wReceiptNo, 
            bh.wRemark, 
            bh.wSeqNo, 
            bh.wCrtDt, 
            bh.wCrtBy, 
            bh.wUpdDt, 
            bh.wUpdBy, 
            bh.wBookingStatus, 
            bh.wCounterRid, 
            bh.wStatus
        FROM dbo.eBookingHotel AS bh
        WHERE @pBookingHotelRid = bh.RowID
    END;