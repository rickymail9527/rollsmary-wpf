SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUoCompanyByDrinkGrp]
(
	@pDrinkGrp	int
)
AS
BEGIN
	SELECT * FROM mCompany WHERE wDrinkGrp = @pDrinkGrp AND wStatus = 'A' AND wNotForRolling = 0
END
GO
