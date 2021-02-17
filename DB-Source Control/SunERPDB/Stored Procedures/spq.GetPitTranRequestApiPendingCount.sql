SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTranRequestApiPendingCount]
(
	@pCompNo			INT,
	@pCageCodeIn		VARCHAR(14)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET XACT_ABORT ON;

	DECLARE 
		@sNow			DATETIME2(7) = dbo.fnUTC8Now(),
		@sCompNo		INT = @pCompNo,
		@sCageCodeIn	VARCHAR(14) = @pCageCodeIn

	SELECT 
		ptra.CompNo,
        ptra.CageCodeIn,
        COUNT(ptra.RowID) AS RecCount
	FROM dbo.PitTranRequest_Api ptra
	WHERE 
		DATEADD(HOUR, -1, @sNow) < ptra.AppointmentDT
		AND ptra.RecStatus IN ('P', 'A')
		AND ptra.CompNo = @sCompNo
		AND ptra.CageCodeIn = @sCageCodeIn
	GROUP BY 
		ptra.CompNo,
        ptra.CageCodeIn

END;

GO
