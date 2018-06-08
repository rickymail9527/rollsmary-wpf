
CREATE PROCEDURE [spq].[GetCreditControlAppointmentAnalysis]
(
	/*
		exec spq.GetCreditControlRollingChart '1000010180','mac01','201506',''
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
	

	
	DECLARE @wSolutionCount INT,
			@wFailSolution	INT,
			@wLastAppointmentDate DATE

	SELECT 
		@wSolutionCount = COUNT(*) 
	FROM 
		dbo.eCreditControlContact
	WHERE 
		wCurDateTime >= 
		(SELECT 
			MAX(wCurDateTime) 
		FROM 
			dbo.eCreditControlContact ecc 
		INNER JOIN dbo.eCreditControlContactDtl ecd	ON ecc.RowID = ecd.wContactRID 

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
		dbo.eCreditControlContact
	WHERE 
		wCurDateTime >=
		(SELECT 
			MAX(wCurDateTime) 
		FROM 
			dbo.eCreditControlContact ecc 
		INNER JOIN 
			dbo.eCreditControlContactDtl ecd ON ecc.RowID = ecd.wContactRID 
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
		dbo.eCreditControlContact 
	WHERE 
		wAgentCodeIn = @pAgentCodeIn
		

	 SELECT @wSolutionCount AS wSolutionCount ,@wFailSolution	AS wFailSolution,@wLastAppointmentDate AS wLastAppointmentDate
END