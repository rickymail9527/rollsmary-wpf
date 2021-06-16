SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitLocation]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pRecStatus		CHAR(1) = 'N' -- N - All / A - Active / T - Terminate

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
        @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
        @sRecStatus CHAR(1) = @pRecStatus

	/*
	DECLARE @sResult TABLE (
		RowID			BIGINT, 
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CageName		NVARCHAR(30),
		LocationName	NVARCHAR(200), 
		RecStatus		CHAR(1), 
		CrtTimestamp	DATETIME2(7), 
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)
	--*/

	SELECT 
		pl.RowID,
        pl.CompNo,
        pl.CageCodeIn,
		mc.wCName AS CageName,
        pl.LocationName,
        pl.RecStatus,
        pl.CrtTimestamp,
        pl.UpdBy,
        pl.UpdDT
	FROM dbo.PitLocation pl
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = pl.CompNo
		AND mc.wCageCodeIn = pl.CageCodeIn
	WHERE 
		(@sCompNo = 0 OR pl.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR pl.CageCodeIn = @sCageCodeIn)
		AND (@sRecStatus = 'N' OR pl.RecStatus = @sRecStatus )
	
END

GO
