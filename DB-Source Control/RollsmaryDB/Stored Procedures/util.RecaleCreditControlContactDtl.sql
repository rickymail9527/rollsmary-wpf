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

	;WITH cteAllCreditControlContactDtl AS (
		 SELECT
			 wLabel, wRefNo
		 FROM dbo.eCreditControlContactDtl AS ecccd
		 UNION ALL
		 SELECT
			wLabel, wRefNo
		 FROM arch.vwCreditControlContactDtl AS vcccd
	)
	SELECT wRowNum = ROW_NUMBER() OVER (
			ORDER BY wLabel
			)
		,wLabel
		,wRefNo
	INTO #TmpLabelData
	FROM cteAllCreditControlContactDtl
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

		;WITH cteAllCreditControlContactDtl AS (
			 SELECT
				ecccd.wContactRID, ecccd.wSeqNo, ecccd.wLabel, ecccd.wRefNo, ecccd.wCount, ecccd.wContCount, ecccd.wUpdBy, ecccd.wUpdDt
			 FROM dbo.eCreditControlContactDtl AS ecccd
			 UNION ALL
			 SELECT
				vcccd.wContactRID, vcccd.wSeqNo, vcccd.wLabel, vcccd.wRefNo, vcccd.wCount, vcccd.wContCount, vcccd.wUpdBy, vcccd.wUpdDt
			 FROM arch.vwCreditControlContactDtl AS vcccd
		),
		cteAllCreditControlContact AS (
			 SELECT RowID, wCurDateTime FROM dbo.eCreditControlContact AS eccc
			 UNION ALL
			 SELECT RowID, wCurDateTime FROM arch.vwCreditControlContact AS vccc
		),
		cteCCCD
		AS (
			SELECT cccd.*
			FROM cteAllCreditControlContactDtl cccd
			INNER JOIN #TmpLabelData ld
				ON ld.wRowNum = @sRuningIndex
					AND cccd.wRefNo = ld.wRefNo
					AND cccd.wLabel = ld.wLabel
			)
		, cteCCCALL (wContactRID,wCount,wContCount,wLabel) AS (

			SELECT TOP 1000000
			ccc.RowID,cccd.wCount,cccd.wContCount,cccd.wLabel
			FROM cteAllCreditControlContact ccc
			LEFT JOIN cteCCCD cccd
			ON ccc.RowID = cccd.wContactRID
			ORDER BY ccc.wCurDateTime
	
		)
		
		INSERT INTO @tbData (wContactRID,wCount,wContCount,wLabel)
		SELECT cteCCCALL.wContactRID,cteCCCALL.wCount,cteCCCALL.wContCount,cteCCCALL.wLabel FROM cteCCCALL

		UPDATE @tbData SET 
		wNewCount = CASE WHEN wCount IS NULL THEN NULL ELSE @sCount END , 
		@sCount = CASE WHEN wCount IS NULL THEN @sCount ELSE @sCount + 1 END, 
		wNewContCount = CASE WHEN wContCount IS NULL THEN NULL ELSE @sContCount END,
		@sContCount = CASE WHEN wCount IS NULL THEN 0 ELSE @sContCount + 1 END 
	
		;WITH cteAllCreditControlContactDtl AS (
			 SELECT
				wCount, wContCount, wContactRID, wLabel
			 FROM dbo.eCreditControlContactDtl AS ecccd
			 UNION ALL
			 SELECT
				wCount, wContCount, wContactRID, wLabel
			 FROM arch.vwCreditControlContactDtl AS vcccd
		)
		UPDATE cccd SET cccd.wCount = tb.wNewCount, cccd.wContCount = tb.wNewContCount 
		FROM cteAllCreditControlContactDtl cccd 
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
