SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitTableShift]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pPitDate		DATE = NULL,
	@pTableRID		BIGINT = 0,
	@pIsShowEnd		CHAR(1) = 'N' -- N / Y

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
    @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
    @sPitDate DATE = @pPitDate,
	@sTableRID BIGINT = @pTableRID,
	@sIsShowEnd CHAR(1) = @pIsShowEnd;

	/*
	DECLARE @sResult TABLE (
		CompNo			INT, 
		CageCodeIn		VARCHAR(14), 
		CageName		NVARCHAR(30),
		PitDate			DATE, 
		TableRID		BIGINT, 
		PitYear			VARCHAR(4), 
		PitMonth		VARCHAR(2), 
		CrtTimestamp	DATETIME2(7), 
		StartDT			DATETIME2(7), 
		EndDT			DATETIME2(7),  
		UpdBy			BIGINT, 
		UpdDT			DATETIME2(7)
	)
	--*/

	SELECT 
        ps.CompNo,
        ps.CageCodeIn,
		mc.wCName AS CageName,
        ps.PitDate,
        ps.TableRID,
        ps.PitYear,
        ps.PitMonth,
        ps.CrtTimestamp,
        ps.StartDT,
        ps.EndDT,
        ps.UpdBy,
        ps.UpdDT
	FROM dbo.PitTableShift ps
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = ps.CompNo
		AND mc.wCageCodeIn = ps.CageCodeIn
	WHERE 
		(@sCompNo = 0 OR ps.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR ps.CageCodeIn = @sCageCodeIn)
		AND (@sPitDate IS NULL OR ps.PitDate = @sPitDate)
		AND (@sTableRID = 0 OR ps.TableRID = @sTableRID)
		AND (@sIsShowEnd = 'Y' OR (@sIsShowEnd = 'N' AND ps.EndDT = '2099-12-31 00:00:00'))
	
END

GO
