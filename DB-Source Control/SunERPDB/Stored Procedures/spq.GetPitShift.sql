SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetPitShift]
	@pCompNo		INT = 0,
	@pCageCodeIn	VARCHAR(14) = '',
	@pPitDate		DATE = NULL,
	@pIsShowEnd		CHAR(1) = 'N' -- N / Y

AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCompNo INT = @pCompNo,
        @sCageCodeIn VARCHAR(14) = @pCageCodeIn,
        @sPitDate DATE = @pPitDate,
		@sIsShowEnd CHAR(1) = @pIsShowEnd
	/*
	DECLARE @sResult TABLE (
		CompNo				INT, 
		CageCodeIn			VARCHAR(14), 
		CageName			NVARCHAR(30),
		PitDate				DATE, 
		PitYear				VARCHAR(4), 
		PitMonth			VARCHAR(2), 
		CrtTimestamp		DATETIME2(7), 
		StartDT				DATETIME2(7), 
		EndDT				DATETIME2(7),  
		UpdBy				BIGINT, 
		UpdDT				DATETIME2(7),
		IsShiftSumPeriod	CHAR(1)
	)
	--*/

	IF (@sPitDate IS NULL) BEGIN
		SET @sPitDate = '0001-01-01'
	END

	DECLARE @sEndShiftDT		DATETIME2(7) = dbo.fnShiftCurrEndDT()

	SELECT 
        ps.CompNo,
        ps.CageCodeIn,
		mc.wCName AS CageName,
        ps.PitDate,
        ps.PitYear,
        ps.PitMonth,
        ps.CrtTimestamp,
        ps.StartDT,
        ps.EndDT,
        ps.UpdBy,
        ps.UpdDT,
		ps.IsShiftSumPeriod
	FROM dbo.PitShift ps
	INNER JOIN RollsMary.dbo.mCage mc
		ON mc.wCompNo = ps.CompNo
		AND mc.wCageCodeIn = ps.CageCodeIn
	WHERE 
		(@sCompNo = 0 OR ps.CompNo = @sCompNo)
		AND (@sCageCodeIn = '' OR ps.CageCodeIn = @sCageCodeIn)
		AND (@sPitDate = '0001-01-01' OR ps.PitDate = @sPitDate)
		AND (@sIsShowEnd = 'Y' OR (@sIsShowEnd = 'N' AND ps.EndDT = @sEndShiftDT))
	
END



GO
