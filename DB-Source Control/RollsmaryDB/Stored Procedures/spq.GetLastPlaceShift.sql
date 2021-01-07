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

	SELECT TOP 1 eps.wDate
	FROM dbo.ePlaceShift eps
	WHERE eps.wCompNo = @pCompNo
		AND eps.wCageCodeIn = @pCageCodeIn
		AND eps.wComplete = 0
	ORDER BY RowID DESC
END
GO
