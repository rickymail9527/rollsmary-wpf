-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date, ,>
-- Description:	<Description, ,>
-- =============================================
CREATE FUNCTION [dbo].[fnGetFinishedBookingCountByTravelPkgRid]
(
	-- Add the parameters for the function here
	@pTravelPkgRid BIGINT
)
RETURNS INT
AS
BEGIN
	-- Declare the return variable here
	DECLARE @finishedCount INT,
			@NoOfRecord INT;

	SET @finishedCount = 0;

	-- Additional Expense
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eAdditionalExpense ae ON ae.wBookingStatus = 'C'
												   AND ae.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Hotel
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingHotel ebh ON ebh.wBookingStatus = 'C'
											   AND ebh.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Room
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingRoom ebr ON ebr.wBookingStatus = 'C'
											  AND ebr.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Ferry
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingFerry ebf ON ebf.wBookingStatus = 'C'
											   AND ebf.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Air Ticket
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingAirTicket ebat ON ebat.wBookingStatus = 'C'
												    AND ebat.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Heli
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingHeli ebh ON ebh.wBookingStatus = 'C'
											  AND ebh.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Show Ticket
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingShow ebst ON ebst.wBookingStatus = 'C'
											   AND ebst.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Restaurant
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingRestaurant ebr ON ebr.wBookingStatus = 'C'
												    AND ebr.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Private Plane
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingPrivatePlane ebpp ON ebpp.wBookingStatus = 'C'
													   AND ebpp.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Check In Service
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingCheckInService ebcis ON ebcis.wBookingStatus = 'C'
														  AND ebcis.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Visa
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingVisa ebv ON ebv.wBookingStatus = 'C'
											  AND ebv.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Pick Up Service
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingPickUpService ebpus ON ebpus.wBookingStatus = 'C'
														 AND ebpus.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Leading
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingLeading ebl ON ebl.wBookingStatus = 'C'
												 AND ebl.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Tour
	SELECT @NoOfRecord = COUNT(1)
	  FROM dbo.ebooking eb
		   INNER JOIN dbo.eBookingTourGuide ebtg ON ebtg.wBookingStatus = 'C'
												    AND ebtg.wBookingRid = eb.RowID
	 WHERE eb.wTravePkgRid = @pTravelPkgRid

	 SET @finishedCount += @NoOfRecord;

	-- Return the result of the function
	RETURN @finishedCount;

END