SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecaleCreditControlContactDtl] (
	@pRefNo		VARCHAR(15) = ''
    -- EXEC util.RecaleCreditControlContactDtl '100000010044'
)
AS
BEGIN
	SET NOCOUNT ON;
    
    DECLARE @sRecCount	INT = 0
	,@sRuningIndex	INT = 1
	,@sCount		INT = 0
	,@sContCount	INT = 0

	DECLARE @tbData table(
	wContactRID		BIGINT,
	wCount			INT,
	wContCount		INT,
	wLabel			VARCHAR(20),
	wNewCount		INT,
	wNewContCount	INT
	)

	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wLabel
			)
		,wLabel
		,wRefNo
	INTO #TmpLabelData
	FROM eCreditControlContactDtl
	WHERE wRefNo = @pRefNo 
	GROUP BY wLabel
		,wRefNo

	SELECT @sRecCount = COUNT(*)
	FROM #TmpLabelData

	WHILE @sRuningIndex <= @sRecCount
	BEGIN
		SET @sCount = 0
		Set @sContCount = 0
		DELETE FROM @tbData

		;WITH cteCCCD
		AS (
			SELECT cccd.*
			FROM eCreditControlContactDtl cccd
			INNER JOIN #TmpLabelData ld
				ON ld.wRowNum = @sRuningIndex
					AND cccd.wRefNo = ld.wRefNo
					AND cccd.wLabel = ld.wLabel
			)
		, cteCCCALL (wContactRID,wCount,wContCount,wLabel) AS (

			SELECT TOP 1000000
			ccc.RowID,cccd.wCount,cccd.wContCount,cccd.wLabel
			FROM eCreditControlContact ccc
			LEFT JOIN cteCCCD cccd
			ON ccc.RowID = cccd.wContactRID
			ORDER BY ccc.wCurDateTime
	
		)
		
		INSERT INTO @tbData (wContactRID,wCount,wContCount,wLabel)
		SELECT wContactRID,wCount,wContCount,wLabel FROM cteCCCALL

		UPDATE @tbData SET 
		wNewCount = CASE WHEN wCount IS NULL THEN NULL ELSE @sCount END , 
		@sCount = CASE WHEN wCount IS NULL THEN @sCount ELSE @sCount + 1 END, 
		wNewContCount = CASE WHEN wContCount IS NULL THEN NULL ELSE @sContCount END,
		@sContCount = CASE WHEN wCount IS NULL THEN 0 ELSE @sContCount + 1 END 
	
		UPDATE cccd SET wCount = tb.wNewCount, wContCount = tb.wNewContCount 
		FROM eCreditControlContactDtl cccd 
		INNER JOIN @tbData tb 
		ON 
			cccd.wContactRID = tb.wContactRID 
		and 
			cccd.wLabel = tb.wLabel
	

		SET @sRuningIndex = @sRuningIndex + 1
	END
	
	IF OBJECT_ID('tempdb..#TmpLabelData') IS NOT NULL
	DROP TABLE #TmpLabelData
    	
END
GO
