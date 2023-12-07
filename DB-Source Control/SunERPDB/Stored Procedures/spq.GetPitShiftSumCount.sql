SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitShiftSumCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	DECLARE @sEndShiftDT		DATETIME2(7) = dbo.fnShiftCurrEndDT()

	SELECT 
		ps.CompNo,
		ps.CageCodeIn,
		CASE WHEN ps.IsShiftSumPeriod = 'Y' THEN 'SHIFTSUM_ST' ELSE 'SHIFTSUM_ED' END AS RefreshType,
		ps.UpdDT
	FROM dbo.PitShift ps
	WHERE 
		ps.EndDT = @sEndShiftDT
		AND ps.UpdDT > @pLatestUpdateTime

END;


GO
