CREATE PROCEDURE [spq].[GetRoomPricingDetailsByRoomIdAllotmentId]
@pwRoomId BIGINT,
@pwAllotmentGroupId BIGINT,
@pwStartDate DATE,
@pwEndDate DATE
AS
BEGIN

SET NOCOUNT ON;

SELECT wRoomRid
	,wAllotmentGroupRid
	,wDate
	,wAllotmentQty
	,wExtraQty
	,wBookedQty
	,wRoomPrice
	,wBreakfastPrice
	,wRoomCost
FROM dbo.eAllotmentHotelDaily (NOLOCK)
WHERE wRoomRid = @pwRoomId
	AND wAllotmentGroupRid = @pwAllotmentGroupId
	AND wDate >= @pwStartDate AND wDate <= @pwEndDate
	AND wStatus='A'

END