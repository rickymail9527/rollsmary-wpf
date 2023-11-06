SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetReferrerExChangeList]
(
	/*
		exec [spq].[GetReferrerExChangeList]
		@pFilterJson = N'
		{
			"ReferrerName": ""
		}'
	*/
	@pFilterJson					NVARCHAR(MAX)	= ''					-- 普通Filter Json
)
AS
BEGIN 
	SET NOCOUNT ON;
	/*
		DECLARE @RtnResult TABLE  (
			RowID				BIGINT,
			ReferrerName		NVARCHAR(50),
			InProgressCount		INT,
			AvaExChangeCount	INT,
			ExChangedCount		INT
		)
	--*/

	CREATE TABLE #sTempReferrer (
		RowID				BIGINT,
		ReferrerName		NVARCHAR(50)
	)

	CREATE TABLE #sStatusCount (
		ReferrerRowID BIGINT,
		RecStatus CHAR(1), --  'I', 'S', 'C'
		RecCount INT
	)

	CREATE TABLE #sTempProgramCentre (
		RowID	BIGINT,
		ReferrerRID	BIGINT,
		ReferrerRecStatus CHAR(1)

	)

	DECLARE
		@sFilterJson					NVARCHAR(MAX)	= ISNULL(@pFilterJson, ''),		-- Filter
		
		-- Filter
		@sReferrerName					NVARCHAR(50) = ''		-- 推薦人


	IF (@sFilterJson <> '') BEGIN
		SELECT
			@sReferrerName = ISNULL(ReferrerName, '')
		FROM OPENJSON(@sFilterJson) 
		WITH (
			ReferrerName				NVARCHAR(50)		'$.ReferrerName'
		);
	END


	INSERT INTO #sTempReferrer
	(
	    RowID,
	    ReferrerName
	)
	SELECT
	RowID,
	ReferrerName
	FROM dbo.Referrer r
	WHERE 
	r.RecStatus = 'A'
	AND (r.ReferrerName = @sReferrerName OR @sReferrerName = '')


	INSERT INTO #sTempProgramCentre
	(
	    RowID,
	    ReferrerRID,
	    ReferrerRecStatus
	)
	SELECT
	pc.RowID,
	pc.ReferrerRID,
	pc.ReferrerRecStatus
	FROM dbo.ProgramCentre AS pc
	INNER JOIN #sTempReferrer strr
		ON strr.RowID = pc.ReferrerRID
	WHERE pc.RecStatus IN ('A', 'S', 'C')


	-- ref: [spq].[GetCreditFollowSnapshotBar]
	--  #sStatusCount
	INSERT INTO #sStatusCount
	(
	    ReferrerRowID,
	    RecStatus,
	    RecCount
	)
	SELECT
	strr.RowID AS ReferrerRowID,
	'I' AS RecStatus,  -- InProgress
	COUNT(pc.ReferrerRecStatus) AS RecCount
	FROM #sTempReferrer strr
	INNER JOIN #sTempProgramCentre AS pc
		ON pc.ReferrerRID = strr.RowID
	WHERE pc.ReferrerRecStatus = ''
	GROUP BY strr.RowID

	UNION ALL

	SELECT
		strr.RowID AS ReferrerRowID,
		'S' AS RecStatus,  -- AvaExChange
		COUNT(pc.ReferrerRecStatus) AS RecCount
	FROM #sTempReferrer strr
	INNER JOIN #sTempProgramCentre AS pc
		ON pc.ReferrerRID = strr.RowID
	INNER JOIN dbo.ProgramCentreSettle pcs
		ON pcs.ProgramCentreRID = pc.RowID
		AND pcs.ReferrerCommAmt > 0
	WHERE pc.ReferrerRecStatus = 'S' AND pcs.RecStatus = 'A'
	GROUP BY strr.RowID

	UNION ALL

	SELECT
	strr.RowID AS ReferrerRowID,
	'C' AS RecStatus,  -- ExChanged
	COUNT(pc.ReferrerRecStatus) AS RecCount
	FROM #sTempReferrer strr
	INNER JOIN #sTempProgramCentre AS pc
		ON pc.ReferrerRID = strr.RowID
	WHERE pc.ReferrerRecStatus = 'C'
	GROUP BY strr.RowID

	--SELECT * FROM #sStatusCount

	;WITH cteGroupStatusCount AS (
		SELECT 
		pt.ReferrerRowID,
        pt.I,
		pt.S,
		pt.C
		FROM 
		(
			SELECT ReferrerRowID,
				   RecStatus,
				   RecCount
				   FROM #sStatusCount
			) AS SourceTable PIVOT(MAX(RecCount) FOR RecStatus IN(I,S,C)
		) AS pt
	)
	SELECT
    strr.RowID,
	strr.ReferrerName,
	ISNULL(cgsc.I,0) AS InProgressCount,
	ISNULL(cgsc.S,0) AS AvaExChangeCount,
	ISNULL(cgsc.C,0) AS ExChangedCount
	FROM #sTempReferrer strr
	LEFT JOIN cteGroupStatusCount cgsc
		ON cgsc.ReferrerRowID = strr.RowID



	
	IF OBJECT_ID('tempdb..#sTempReferrer') IS NOT NULL
		DROP TABLE #sTempReferrer
	IF OBJECT_ID('tempdb..#sStatusCount') IS NOT NULL
		DROP TABLE #sStatusCount
	IF OBJECT_ID('tempdb..#sTempProgramCentre') IS NOT NULL
		DROP TABLE #sTempProgramCentre
END
GO
