SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetCompSet_Rolling] (
/*
exec [spq].[GetTelebetCompSet_Rolling] 30,'3000000001',''
*/
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pZoneCD VARCHAR(5)
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT 
		mtcs.ZoneCD,
		mtcs.CompNo,
		mtcs.CageCodeIn
	FROM dbo.TelebetCompSet mtcs
	WHERE (
			mtcs.CompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (
			mtcs.CageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			)
		AND (
			mtcs.ZoneCD = @pZoneCD
			OR @pZoneCD = ''
			)
END
GO
