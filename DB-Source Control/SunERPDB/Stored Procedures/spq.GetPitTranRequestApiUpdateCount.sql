SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranRequestApiUpdateCount]
(
	@pLatestUpdateTime DATETIME2(7)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	DECLARE @sNow		DATETIME2(7) = dbo.fnUTC8Now()

	SELECT 
		ptra.CompNo,
        ptra.CageCodeIn,
        COUNT(ptra.RowID) AS RecCount,
		'RequestApi' AS RefreshType,
		MAX(ptra.UpdDT) AS UpdDT
	FROM dbo.PitTranRequest_Api ptra
	WHERE 
		ptra.UpdDT > @pLatestUpdateTime
		AND DATEADD(HOUR, -1, @sNow) < ptra.AppointmentDT
		AND ptra.RecStatus IN ('P', 'A')
	GROUP BY 
		ptra.CompNo,
        ptra.CageCodeIn

END;


GO
