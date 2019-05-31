SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlAppointmentAnalysis]
(
	/*
		exec spq.GetCreditControlAppointmentAnalysis '1000010180'
	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
    DECLARE @sRtnLst TABLE
    (
		wSolutionCount INT,
		wFailSolution	INT,
		wLastAppointmentDate DATE
	);
	SELECT * FROM @sRtnLst
	*/
	
	;WITH cteAllCreditControlContact AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsSolution, wIsFailSolution, wAppointmentDate 
		FROM dbo.eCreditControlContact AS eccc WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wIsSolution, wIsFailSolution, wAppointmentDate  
		FROM arch.vwCreditControlContact AS vccc WITH (nolock)
	)
	SELECT * INTO #sAllCreditControlContact
	FROM cteAllCreditControlContact WITH (nolock)
	WHERE wAgentCodeIn = @pAgentCodeIn

	;WITH cteAllCreditControlContactDtl AS (
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount FROM dbo.eCreditControlContactDtl AS ecccd WITH (nolock)
		UNION ALL
		SELECT wContactRID, wSeqNo, wLabel, wRefNo, wCount FROM arch.vwCreditControlContactDtl AS vcccd WITH (nolock)
	)
	SELECT cd.* INTO #sAllCreditControlContactDtl
	FROM cteAllCreditControlContactDtl cd WITH (nolock)
	INNER JOIN #sAllCreditControlContact cc ON cd.wContactRID = cc.RowID
	WHERE wCount = 1 AND cd.wLabel in ('FAILSOLUTION','SOLUTION')

	DECLARE @wSolutionCount INT,
			@wFailSolution	INT,
			@wLastAppointmentDate DATE

	SELECT 
		@wSolutionCount = COUNT(*) 
	FROM 
		#sAllCreditControlContact
	WHERE 
		wCurDateTime >= 
		(SELECT 
			MAX(wCurDateTime) 
		FROM 
			#sAllCreditControlContact ecc 
		INNER JOIN #sAllCreditControlContactDtl ecd	ON ecc.RowID = ecd.wContactRID 

		WHERE 
			ecd.wLabel = 'FAILSOLUTION' 
		AND 
			wCount = 1
		AND 
			wAgentCodeIn = @pAgentCodeIn)

	AND 
		wAgentCodeIn = @pAgentCodeIn
	AND 
		wIsSolution = '1'


	SELECT 
		@wFailSolution = COUNT(*) 
	FROM 
		#sAllCreditControlContact
	WHERE 
		wCurDateTime >=
		(SELECT 
			MAX(wCurDateTime) 
		FROM 
			#sAllCreditControlContact ecc 
		INNER JOIN 
			#sAllCreditControlContactDtl ecd ON ecc.RowID = ecd.wContactRID 
		WHERE 
			ecd.wLabel = 'SOLUTION' 
		AND 
			wCount = 1
		AND 
			wAgentCodeIn = @pAgentCodeIn)

	AND 
		wAgentCodeIn = @pAgentCodeIn
	AND
		wIsFailSolution = '1'

	SELECT 
		@wLastAppointmentDate =	MAX(wAppointmentDate) 
	FROM 
		#sAllCreditControlContact
	WHERE 
		wAgentCodeIn = @pAgentCodeIn
		

	 SELECT @wSolutionCount AS wSolutionCount ,@wFailSolution	AS wFailSolution,@wLastAppointmentDate AS wLastAppointmentDate

	 IF OBJECT_ID('tempdb..#sAllCreditControlContact') IS NOT NULL
		DROP TABLE #sAllCreditControlContact;
	IF OBJECT_ID('tempdb..#sAllCreditControlContactDtl') IS NOT NULL
		DROP TABLE #sAllCreditControlContactDtl;
END




GO
