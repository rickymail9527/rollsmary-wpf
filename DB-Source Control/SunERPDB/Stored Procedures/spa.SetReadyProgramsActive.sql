SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReadyProgramsActive]
(
	@pStartDate DATE = NULL
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()
	DECLARE @sStartDate DATE = ISNULL(@pStartDate, CAST(@sNow AS DATE))

	UPDATE 
		p
	SET 
		p.RecStatus = 'A',
		p.UpdDT = @sNow,
		p.UpdBy = 1000000000
	FROM 
		dbo.Program p
		INNER JOIN dbo.ProgramGroup pg ON p.ProgramGroupRID = pg.RowID
	WHERE 
		p.RecStatus = 'R'
	AND
		pg.StartDate = @sStartDate;
END
GO
