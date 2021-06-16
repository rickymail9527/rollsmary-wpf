SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetCreditControlAppointmentAnalysis]
(
	/*	
		版面: 信貸- 數據分析 - 約見分析
		exec spq.GetCreditControlAppointmentAnalysis '1000010317'

	*/
	
	@pAgentCodeIn	    varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON	
	/*
    DECLARE @sRtnLst TABLE
    (
		SolutionCount INT,
		FailSolution	INT
	);
	SELECT * FROM @sRtnLst
	*/
	DECLARE @sAgentCodeIn varchar(14) = @pAgentCodeIn
	DECLARE @wSolutionCount INT,
			@wFailSolution	INT
	
	CREATE TABLE #sCreditControlContactSolution (
	RowID			BIGINT,
	SolutionStatus	varchar(15),
	CrtTimestamp	datetime2(7)
	)

	CREATE TABLE #sCreditControlContactLabel (
	ContactRID		BIGINT,
	LabelCode		varchar(20)
	)

	INSERT INTO #sCreditControlContactSolution 
	( RowID ,
	  SolutionStatus ,
	  CrtTimestamp )
	SELECT RowID, SolutionStatus, CrtTimestamp 
	FROM dbo.CreditControlSolution
	WHERE AgentCodeIn = @sAgentCodeIn

	SELECT @wSolutionCount = COUNT(SolutionStatus) 
	FROM #sCreditControlContactSolution 
	WHERE SolutionStatus != ''

	SELECT @wFailSolution = COUNT(SolutionStatus) 
	FROM #sCreditControlContactSolution 
	WHERE SolutionStatus = 'FAIL'

	
	SELECT @wSolutionCount AS SolutionCount, @wFailSolution AS FailSolution


	 IF OBJECT_ID('tempdb..#sCreditControlContactSolution') IS NOT NULL
		DROP TABLE #sCreditControlContactSolution;
	IF OBJECT_ID('tempdb..#sCreditControlContactLabel') IS NOT NULL
		DROP TABLE #sCreditControlContactLabel;
END





GO
