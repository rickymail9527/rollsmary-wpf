SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE PROCEDURE [spq].[GetLastPlaceShift] (
/*場面截更 PlaceShiftCutViewModel*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON;

/*	SELECT TOP 1 eps.wDate
	FROM rollsmary.dbo.ePlaceShift eps
	WHERE eps.wCompNo = @pCompNo
		AND eps.wCageCodeIn = @pCageCodeIn
		AND eps.wComplete = 0
	ORDER BY RowID DESC
	*/
	SELECT TOP 1 pts.StartDT
	FROM PitShift pts
	WHERE pts.CompNo = @pCompNo
		AND pts.CageCodeIn = @pCageCodeIn AND pts.EndDT = dbo.fnShiftCurrEndDT()	
	ORDER BY pts.EndDT DESC
END
GO
