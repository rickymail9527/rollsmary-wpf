SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetProgramGroup]
	@pRowID	        BIGINT = 0,
	@pCompNo		INT = 0, 
	@pCageCodeIn    VARCHAR(14) = '', 
	@pRecStatus     CHAR(1) = 'N', -- N - All / A - Active / T - Terminate
	@pStartDate		DATE = null,
	@pEndDate       DATE = null
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
DECLARE @sRowID        BIGINT      = @pRowID,
        @sCompNo       INT = @pCompNo,
		@sCageCodeIn   VARCHAR(14)     = @pCageCodeIn,
		@sRecStatus    CHAR(1) = @pRecStatus,
		@sStartDate    DATE =	@pStartDate,
		@sEndDate      DATE =	@pEndDate
		;

	/*
	DECLARE @sResult TABLE (
		RowID               BIGINT,   
		CompNo              INT,
		CageCodeIn          VARCHAR(14),
		CrtTimestamp        DATETIME2(7),
		GroupName           NVARCHAR(200),
		StartDate           DATE,
		EndDate             DATE,
		RecStatus           CHAR(1),
		UpdBy               BIGINT,
		UpdDT               DATETIME2(7)
	)
	--*/

    SELECT pg.RowID,   
		   pg.CompNo,
		   pg.CageCodeIn,
		   pg.CrtTimestamp,
		   pg.GroupName,
		   pg.StartDate,
		   pg.EndDate,
		   pg.RecStatus,
		   pg.UpdBy,
		   pg.UpdDT
	FROM dbo.ProgramGroup pg
	WHERE 
		(@sRowID = 0 OR pg.RowID = @sRowID)
		AND (@sCompNo = 0 OR pg.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR pg.CageCodeIn = @sCageCodeIn)
		AND (@sRecStatus = 'N' OR pg.RecStatus = @sRecStatus)
	    AND ((pg.StartDate >= @sStartDate AND pg.EndDate <= @sEndDate) or
	   (pg.StartDate >= @sStartDate AND @sEndDate IS NULL) or
	   (@sStartDate IS NULL AND pg.EndDate <= @sEndDate) OR
       (@sStartDate IS NULL AND @sEndDate IS NULL)
	   )
	   
END


GO
