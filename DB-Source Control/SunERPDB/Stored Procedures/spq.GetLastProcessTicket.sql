SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetLastProcessTicket]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14)

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
	@sCageCodeIn VARCHAR(14) = @pCageCodeIn

	/*
	DECLARE @sResult TABLE (
		TicketNumber		VARCHAR(10)
	)
	--*/

	DECLARE @TicketNumber VARCHAR(10) = ''

	SELECT 
		@TicketNumber = MAX(ptr.TicketNumber) 
	FROM dbo.PitTranRequest ptr
	WHERE 
		ptr.RecStatus = 'I'
		AND ptr.CompNo = @sCompNo
		AND ptr.CageCodeIn = @sCageCodeIn
	
	IF (@TicketNumber IS NULL) BEGIN
		SELECT 
			@TicketNumber = MIN(ptr.TicketNumber) 
		FROM dbo.PitTranRequest ptr
		WHERE 
			ptr.CompNo = @sCompNo
			AND ptr.CageCodeIn = @sCageCodeIn
	END

	SELECT ISNULL(@TicketNumber,'') AS TicketNumber
END

GO
