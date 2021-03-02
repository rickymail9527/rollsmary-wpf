SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetTravelAgencyList_Share]
AS
    BEGIN
        SET NOCOUNT ON;

        SELECT RowID,
               wCode,
               wName,
               wIsHotel,
               wIsAirTic,
               wIsShowTic,
               wIsTourGuide,
               wIsLeading,
               wIsPickup,
               wIsHelicopter,
               wIsPrivatePlane,
               wIsRestaurant,
               wIsCheckIn,
               wIsVisa,
               wIsShip,
               wIsTravelPac,
               wIsOtherExp,
               wSeqNo,
               wStatus
        FROM dbo.mTravelAgency WITH(NOLOCK);
    END
GO
