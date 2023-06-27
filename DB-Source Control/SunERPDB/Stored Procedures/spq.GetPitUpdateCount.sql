SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitUpdateCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	;WITH ctePit AS (
		SELECT pt.CompNo, pt.CageCodeIn, pt.RowID AS PitTranRID, pt.UpdDT FROM dbo.PitTran pt
		WHERE pt.UpdDT > @pLatestUpdateTime

		UNION ALL

		SELECT pt.CompNo, pt.CageCodeIn, pts.PitTranRID, pts.UpdDT FROM dbo.PitTranSMS pts
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = pts.PitTranRID
		WHERE pts.UpdDT > @pLatestUpdateTime

		UNION ALL

		SELECT pt.CompNo, pt.CageCodeIn, pts.PitTranRID, pts.UpdDT FROM dbo.PitTranSeat pts
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = pts.PitTranRID
		WHERE pts.UpdDT > @pLatestUpdateTime

		UNION ALL

		SELECT pt.CompNo, pt.CageCodeIn, ptr.PitTranRID, ptr.UpdDT FROM dbo.PitTranRoll ptr
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = ptr.PitTranRID
		WHERE ptr.UpdDT > @pLatestUpdateTime
			AND ptr.IsShiftSum = 'N'

		UNION ALL

		SELECT pt.CompNo, pt.CageCodeIn, ptc.PitTranRID, ptc.UpdDT FROM dbo.PitTranCapital ptc
		INNER JOIN dbo.PitTran pt
			ON pt.RowID = ptc.PitTranRID
		WHERE ptc.UpdDT > @pLatestUpdateTime
	)
	SELECT 
		cp.CompNo,
        cp.CageCodeIn,
		MAX(cp.UpdDT) AS UpdDT,
        COUNT(cp.PitTranRID) AS RecCount,
		'PIT' AS RefreshType
	FROM ctePit cp
	GROUP BY 
		cp.CompNo,
        cp.CageCodeIn

END;


GO
