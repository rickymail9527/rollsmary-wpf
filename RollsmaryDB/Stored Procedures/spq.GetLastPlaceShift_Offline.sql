SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetLastPlaceShift_Offline] (
/*場面截更 PlaceShiftCutViewModel*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sShiftDate DATE

	IF ((SELECT COUNT(1) FROM RollsMary_Offline.dbo.ePlaceShift eps WHERE eps.wCompNo = @pCompNo AND eps.wCageCodeIn = @pCageCodeIn AND eps.wComplete = 0) > 0)
	BEGIN
		SELECT TOP 1 @sShiftDate = eps.wDate
		FROM RollsMary_Offline.dbo.ePlaceShift eps
		WHERE eps.wCompNo = @pCompNo
			AND eps.wCageCodeIn = @pCageCodeIn
			AND eps.wComplete = 0
		ORDER BY RowID DESC
    END
    ELSE
    BEGIN
		SELECT TOP 1 @sShiftDate = eps.wDate
		FROM RollsMary.dbo.ePlaceShift eps
		WHERE eps.wCompNo = @pCompNo
			AND eps.wCageCodeIn = @pCageCodeIn
			AND eps.wComplete = 0
		ORDER BY RowID DESC
    END   

	SELECT @sShiftDate
END

GO
