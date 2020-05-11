SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spa].[SetPitAutoShiftCut]
	@pLocationGrp	VARCHAR(15) = '',
	@pTestMode		INT = 0,	-- 0: Normal(Non-Test), 1: UnitTest, 2: Scenario Test
	@pErrCode		INT = 0 OUTPUT,
    @pErrMsg		NVARCHAR(200) OUTPUT
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	DECLARE @sCurrDate			DATE,
			@sCurrTime			DATETIME2(7),
			@sLoopStart			INT = 1,
			@sCompNo			INT,
			@sCageCodeIn		VARCHAR(14),
			@sLocationGrp		VARCHAR(15)


	SET @sCurrTime = dbo.fnUTC8Now()
	SET @sCurrDate = @sCurrTime
	SET @sLocationGrp = ISNULL(@pLocationGrp, '')


	CREATE TABLE #sCompList(
		wRowNum             BIGINT IDENTITY(1, 1) PRIMARY KEY,        
		CompNo				INT,
		CageCodeIn			VARCHAR(14)
    );

	INSERT INTO #sCompList
	(
	    CompNo,
	    CageCodeIn
	)
	SELECT 
		ps.CompNo, ps.CageCodeIn 
	FROM dbo.PitShift ps	
	WHERE 
		ps.EndDT = dbo.fnShiftCurrEndDT() 
		AND ps.PitDate < @sCurrDate
		AND ps.CageCodeIn IN ('3400000001', '3400000002', '3600000002', '4100000001', '4300000001', '3500000001','4200000001', '5100000001', '5200000001', '5400000001')


	SET @sLoopStart = 1
	WHILE (@sLoopStart <= (SELECT COUNT(*) FROM #sCompList))
	BEGIN
		SELECT @sCompNo = scl.CompNo, @sCageCodeIn = scl.CageCodeIn FROM #sCompList scl WHERE scl.wRowNum = @sLoopStart

		EXEC spa.SetPitShiftCut
			@pCompNo = @sCompNo,                    -- int
			@pCageCodeIn = @sCageCodeIn,               -- varchar(14)
			@pPitDate = @sCurrDate,        -- date
			@pUpdBy = 1000000000,                     -- bigint
			@pEndDT = @sCurrTime, -- datetime2(7)
			@pTestMode = @pTestMode,                  -- int
			@pErrCode = @pErrCode OUTPUT,    -- int
			@pErrMsg = @pErrMsg OUTPUT       -- nvarchar(200)

		IF @pErrCode > 0 BEGIN
			SET @pErrCode = 1;
			RAISERROR (@pErrMsg, 16, 1);
		END

		SET @sLoopStart = @sLoopStart + 1
	END


	IF OBJECT_ID('tempdb..#sCompList') IS NOT NULL 
		DROP TABLE #sCompList

		
END
GO
