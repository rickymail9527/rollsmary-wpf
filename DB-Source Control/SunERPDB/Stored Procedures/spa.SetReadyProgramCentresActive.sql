SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReadyProgramCentresActive]
(
	@pStartDate DATE = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()
	DECLARE @sStartDate DATE = ISNULL(@pStartDate, CAST(@sNow AS DATE))

	UPDATE
		dbo.ProgramCentre
	SET
		RecStatus = 'A',
		UpdDT = @sNow,
		UpdBy = 1000000000
	WHERE
		RecStatus = 'R'
	AND
		StartDate = @sStartDate
		
END
GO
