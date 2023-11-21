SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlContactPastSolution]
/*
	Description:
	************
	This SP used to get the past solutions of CreditControlContact 
	過往方案 SP

	拎當日之前的方案記錄

	Remarks: 
	********
	
	Example Execution:
	******************
		exec [spq].[GetCreditControlContactPastSolution] '1000010317', 'N'
	*/
    @pAgentCodeIn VARCHAR(14),
	@pIsShowAll	  CHAR(1) = 'N'
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowNum				BIGINT,
		SolutionDate		DATE, -- 日期 SolutionExpDate
		Solution			NVARCHAR(1000), -- 方案內容
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- 方案回息金額
		OverdueAmt          NUMERIC(18, 4), -- 方案定立時總借貸
		RealRtnAmt			NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- 已回息金額
		StartDate			DATE,
		EndDate				DATE,
		Postpone			INT, -- 方案延期
		SolutionStatusTitle	NVARCHAR(20),
		ReturnType			varchar(15), --單次/分期
		TotalRtnAmt			NUMERIC(18, 4),
		CurrPeriod			INT, --總期數
		TotalPeriod			INT --期數
	)
	SELECT * FROM @sResult RETURN
	RETURN
	--*/


	DECLARE 
	@slatestSolutionRID BIGINT,
	@sAgentCodeIn  VARCHAR(14) = @pAgentCodeIn,
	@sIsShowAll		CHAR(1) = @pIsShowAll


	CREATE TABLE #sAllSolution (
		SolutionDate			DATE, -- 日期
		Solution				NVARCHAR(1000), -- 方案內容
		SolutionStatus			VARCHAR(15),
		TargetRtnAmt			NUMERIC(18, 4), -- 方案回本金額
		TargetPenaltyRtnAmt		NUMERIC(18, 4), -- 方案回息金額
		OverdueAmt				NUMERIC(18, 4), -- 方案定立時總借貸
		RealRtnAmt				NUMERIC(18, 4), -- 已回本金額
		RealPenaltyRtnAmt		NUMERIC(18, 4), -- 已回息金額
		CrtTimestamp			DATETIME2(7),
		StartDate				DATE,
		EndDate					DATE,
		Postpone				INT,
		SolutionStatusTitle		NVARCHAR(20),
		ReturnType				varchar(15), --單次/分期
		TotalRtnAmt				NUMERIC(18, 4),
		CurrPeriod				INT, --總期數
		TotalPeriod				INT --期數
	)

	-- get latest ContactDate
	SELECT 
	@slatestSolutionRID = ccs.RowID
	FROM dbo.CreditControlSolution ccs
	INNER JOIN dbo.CreditControlContact ccc
		ON ccc.AgentCodeIn = ccs.AgentCodeIn AND ccc.RecStatus = 'A'
	WHERE
	ccs.AgentCodeIn = @sAgentCodeIn
	AND 
	ccs.RecStatus = 'A'


	INSERT INTO #sAllSolution
	(
		SolutionDate,
	    Solution,
		SolutionStatus,
		TargetRtnAmt, -- 方案回本金額
		TargetPenaltyRtnAmt, -- 方案回息金額
		OverdueAmt, -- 方案定立時總借貸
		RealRtnAmt, -- 已回本金額
		RealPenaltyRtnAmt, -- 已回息金額
		CrtTimestamp,
		StartDate,
		EndDate,
		Postpone,
		SolutionStatusTitle	,
		ReturnType,
		TotalRtnAmt,
		CurrPeriod,
		TotalPeriod
	)
	SELECT
	ccs.SolutionExpDate AS SolutionDate,
	ccs.Solution,
	ccs.SolutionStatus,
	ccs.TargetRtnAmt, 
	ccs.TargetPenaltyRtnAmt, 
	ccs.OverdueAmt,
	ccs.RealRtnAmt,
	ccs.RealPenaltyRtnAmt, 
	ccs.CrtTimestamp,
	ccs.StartDate,
	ccs.EndDate,
	ccs.Postpone,
	lui.Title,
	ccs.ReturnType,
	ccs.TotalRtnAmt,
	ccs.CurrPeriod,
	ccs.TotalPeriod
	FROM dbo.CreditControlSolution ccs
	INNER JOIN dbo.LookUpItem lui 
	ON ccs.SolutionStatus = lui.RecCode
	--INNER JOIN dbo.CreditControlContact ccc
	--	ON ccc.AgentCodeIn = ccs.AgentCodeIn AND ccs.RowID = ccc.SolutionRID
	WHERE
		--ccs.RowID <> @slatestSolutionRID
		--AND 
		ccs.AgentCodeIn = @sAgentCodeIn
		AND lui.RecType = 'CREDIT_SOLUTION_STATUS' AND lui.RecStatus = 'A'



	IF @sIsShowAll = 'Y'
	BEGIN

		;WITH cteAllSolution AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY CrtTimestamp ) AS RowNum,
                sas.SolutionDate,
                sas.Solution,
				sas.SolutionStatus,
				sas.TargetRtnAmt, -- 方案回本金額
				sas.TargetPenaltyRtnAmt, -- 方案回息金額
				sas.OverdueAmt,
				sas.RealRtnAmt, -- 已回本金額
				sas.RealPenaltyRtnAmt, -- 已回息金額
                sas.CrtTimestamp,
				sas.StartDate,
				sas.EndDate,
				sas.Postpone,
				sas.SolutionStatusTitle,
				sas.ReturnType,
				sas.TotalRtnAmt,
				sas.CurrPeriod,
				sas.TotalPeriod
				FROM #sAllSolution sas
		)
		
		SELECT
		RowNum,
		SolutionDate,
		Solution,
		SolutionStatus,
		TargetRtnAmt,
		TargetPenaltyRtnAmt, 
		OverdueAmt,
		RealRtnAmt, 
		RealPenaltyRtnAmt,
		StartDate,
		EndDate,
		Postpone,
		SolutionStatusTitle,
		ReturnType,
		TotalRtnAmt,
		CurrPeriod,
		TotalPeriod
		FROM cteAllSolution cas
		ORDER BY cas.RowNum DESC

			
	END 
	ELSE 
	IF @sIsShowAll = 'N' BEGIN

		;WITH cteAllSolution AS (
				SELECT 
				ROW_NUMBER() OVER( ORDER BY CrtTimestamp ) AS RowNum,
                sas.SolutionDate,
                sas.Solution,
				sas.SolutionStatus,
				sas.TargetRtnAmt, -- 方案回本金額
				sas.TargetPenaltyRtnAmt, -- 方案回息金額
				sas.OverdueAmt,
				sas.RealRtnAmt, -- 已回本金額
				sas.RealPenaltyRtnAmt, -- 已回息金額
                sas.CrtTimestamp,
				sas.StartDate,
				sas.EndDate,
				sas.Postpone,
				sas.SolutionStatusTitle,
				sas.ReturnType,
				sas.TotalRtnAmt,
				sas.CurrPeriod,
				sas.TotalPeriod
				FROM #sAllSolution sas
		)
		SELECT TOP 6
		RowNum,
		SolutionDate,
		Solution,
		SolutionStatus,
		TargetRtnAmt,
		TargetPenaltyRtnAmt, 
		OverdueAmt,
		RealRtnAmt, 
		RealPenaltyRtnAmt,
		StartDate,
		EndDate,
		Postpone,
		SolutionStatusTitle,
		ReturnType,
		TotalRtnAmt,
		CurrPeriod,
		TotalPeriod
		FROM cteAllSolution cas
		ORDER BY cas.RowNum DESC

	END


	IF OBJECT_ID('tempdb..#sAllSolution') IS NOT NULL
		DROP TABLE #sAllSolution
	


END
GO
