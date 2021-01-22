CREATE PROCEDURE [spq].[GetUoCompanyByDrinkGrp]
(
	@pDrinkGrp	int
)
AS
BEGIN
	SELECT * FROM mCompany WHERE wDrinkGrp = @pDrinkGrp AND wStatus = 'A' AND wNotForRolling = 0
END
