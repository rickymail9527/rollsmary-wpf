SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTelebetCompSet_Telebet] (
	@pCompNo INT,
	@pCageCodeIn VARCHAR(14),
	@pZoneCD VARCHAR(5)
	)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	SELECT mtcs.RowID,
		mtcs.wCompNo,
		mtcs.wCageCodeIn,
		mtcs.wCName,
		mtcs.wZoneCD,
		mtcs.wExtNo,
		mtcs.wExtNoMappingURL
	FROM dbo.mTelebetCompSet mtcs
	WHERE (
			mtcs.wCompNo = @pCompNo
			OR @pCompNo = 0
			)
		AND (
			mtcs.wCageCodeIn = @pCageCodeIn
			OR @pCageCodeIn = ''
			)
		AND (
			mtcs.wZoneCD = @pZoneCD
			OR @pZoneCD = ''
			)
END
GO
