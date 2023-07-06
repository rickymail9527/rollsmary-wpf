SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRequestUpdateCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	;WITH ctePit AS (
		SELECT ptr.CompNo, ptr.CageCodeIn, ptr.RowID AS PitTranRID, ptr.UpdDT FROM dbo.PitTranRequest ptr
		WHERE 
			ptr.TranType IN ('CHECKIN', 'ADDCAPITAL')
			AND ptr.UpdDT > @pLatestUpdateTime
	)
	SELECT 
		cp.CompNo,
        cp.CageCodeIn,
        COUNT(cp.PitTranRID) AS RecCount,
		'PIT' AS RefreshType,
		MAX(cp.UpdDT) AS UpdDT
	FROM ctePit cp
	GROUP BY 
		cp.CompNo,
        cp.CageCodeIn

END;


GO
