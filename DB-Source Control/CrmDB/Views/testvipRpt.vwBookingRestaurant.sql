SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [testvipRpt].[vwBookingRestaurant]
AS
SELECT e.wBookingRid,
       e.wCurrCode,
	   e.wRestaurantRid
FROM dbo.eBookingRestaurant AS e;



GO
