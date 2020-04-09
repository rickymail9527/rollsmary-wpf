SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetRoomPricingDetailsByRoomIdAllotmentId]
    @pRoomID            BIGINT ,
    @pAllotmentGroupId  BIGINT ,
    @pStartDate         DATE ,
    @pEndDate           DATE
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT  ahd.wRoomRid ,
                ahd.wAllotmentGroupRid ,
                ahd.wDate ,
                ahd.wAllotmentQty ,
                ahd.wExtraQty ,
                ahd.wOnHoldQty,
                ahd.wBookedQty ,
                wRoomLeftQty = ahd.wAllotmentQty + ahd.wExtraQty - ahd.wOnHoldQty - ahd.wBookedQty,
                ahd.wRoomPrice ,
                ahd.wBreakfastPrice ,
                ahd.wRoomCost,
                ahd.wExtraBedPrice
        FROM dbo.eAllotmentHotelDaily ahd WITH(NOLOCK)
        INNER JOIN dbo.mAllotmentGroup ag WITH(NOLOCK) ON ag.RowID = ahd.wAllotmentGroupRid AND ag.wStatus = 'A'
        WHERE ahd.wStatus = 'A'
            AND ahd.wDate >= @pStartDate
            AND ahd.wDate <= @pEndDate
            AND ahd.wRoomRid = @pRoomId
            AND ahd.wAllotmentGroupRid = @pAllotmentGroupId;
    END;
GO
