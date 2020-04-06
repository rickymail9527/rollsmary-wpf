SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [testvipRpt].[vwHotelChange]
AS
SELECT e.wBookingRid,
       e.wCurrCode,
       e.wTotalAmount,
       e.wPaymentMethod,
	   e.wRoomBookingRid
FROM dbo.eHotelChange AS e;




GO
