SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetReadyProgramsGroupActive]
(@pStartDate DATE = NULL)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @sNow DATETIME2 = dbo.fnUTC8Now()
	DECLARE @sStartDate DATE = ISNULL(@pStartDate, CAST(@sNow AS DATE))

    UPDATE pg
    SET pg.RecStatus = 'A',
		pg.UpdDT = @sNow,
		pg.UpdBy = 1000000000
    FROM dbo.ProgramGroup AS pg
    WHERE pg.RecStatus = 'R'
          AND pg.StartDate = @sStartDate;
END;
GO
