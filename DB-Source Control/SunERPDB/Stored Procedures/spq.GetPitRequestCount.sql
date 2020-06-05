SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitRequestCount]

/*
	exec [spq].[GetPitRequestCount] 70, '7000000001'
	*/

	@pCompNo		INT,
	@pCageCodeIn	varchar(14)
AS
BEGIN

	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE 	
	@sCompNo		INT = @pCompNo,
	@sCageCodeIn	varchar(14) = @pCageCodeIn

	/*
	DECLARE @sResult TABLE
	(
		RequestCount INT
	)
	--*/

	;WITH cteRequest AS
    (
		SELECT COUNT(TicketNumber) AS RequestCount
		FROM dbo.PitTranRequest
		WHERE RecStatus IN ('W', 'I') AND CompNo = @sCompNo AND CageCodeIn = @sCageCodeIn
		GROUP BY TicketNumber
	)
	SELECT COUNT(*) AS RequestCount FROM cteRequest


END



GO
