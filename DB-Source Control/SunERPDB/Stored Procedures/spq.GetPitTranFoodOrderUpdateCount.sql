SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranFoodOrderUpdateCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	;WITH ctePitTranFoodOrder AS (
		SELECT ptfo.CompNo, ptfo.CageCodeIn, ptfo.RowID AS FoodOrderRID, ptfo.UpdDT FROM dbo.PitTranFoodOrder ptfo
		WHERE ptfo.UpdDT > @pLatestUpdateTime

		UNION ALL

		SELECT ptfo.CompNo, ptfo.CageCodeIn, ptfo.RowID AS FoodOrderRID, ptfod.UpdDT FROM dbo.PitTranFoodOrderDtl AS ptfod 
		INNER JOIN dbo.PitTranFoodOrder ptfo
			ON ptfo.RowID = ptfod.PitTranFoodOrderRID
		WHERE ptfod.UpdDT > @pLatestUpdateTime

	)
	SELECT 
		cptfo.CompNo,
        cptfo.CageCodeIn,
        COUNT(cptfo.FoodOrderRID) AS RecCount,
		'FOOD' AS RefreshType,
		MAX(cptfo.UpdDT) AS UpdDT
	FROM ctePitTranFoodOrder cptfo
	GROUP BY 
		cptfo.CompNo,
        cptfo.CageCodeIn

END;


GO
