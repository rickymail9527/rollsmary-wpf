SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditControlSolution_ByAgentCodeIn]
/*
	Description:
	************
	聯絡紀錄 - 方案LIST
	This SP that's records from dbo.CreditControlSolution


	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCreditControlSolution_ByAgentCodeIn] '1000010317', 1, 10

	*/
    @pAgentCodeIn VARCHAR(14),
	@pPageNum				INT,
    @pPageSize				INT
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RowID				BIGINT, 
		CompNo				INT,
		CageCodeIn			VARCHAR(14),
		CrtTimestamp		DATETIME2(7),
		AgentCodeIn			VARCHAR(14),
		StartDate			DATE, -- added on 18/03/2020
		EndDate				DATE, -- added on 18/03/2020
		Solution			NVARCHAR(1000),
		Postpone			INT, -- added on 18/03/2020
		SolutionExpDate		DATE,
		SolutionStatus		VARCHAR(15),
		TargetRtnAmt		NUMERIC(18, 4), -- added on 18/03/2020
		TargetPenaltyRtnAmt NUMERIC(18, 4), -- added on 18/03/2020
		RealRtnAmt			NUMERIC(18, 4), -- added on 18/03/2020
		RealPenaltyRtnAmt	NUMERIC(18, 4), -- added on 18/03/2020
		RecStatus			CHAR(1),
		UpdBy				BIGINT,
		UpdByCName			NVARCHAR(30),
	    UpdDT				DATETIME2(7)
	)
	*/

	DECLARE 
	@sAgentCodeIn VARCHAR(14) = @pAgentCodeIn,
	@sPageSize int = CASE WHEN ISNULL(@pPageSize, 0) <= 0 THEN 10 ELSE @pPageSize END,
	@sPageNum INT = CASE WHEN ISNULL(@pPageNum , 0) <= 0 THEN 1 ELSE @pPageNum END;

	;WITH cteCreditControlSolution AS (
		SELECT 
		ccs.RowID,
		ccs.CompNo,
		ccs.CageCodeIn,
		ccs.CrtTimestamp,
		ccs.AgentCodeIn,
		ccs.StartDate,
		ccs.EndDate,
		ccs.Solution,
		ccs.Postpone,
		ccs.SolutionExpDate,
		ccs.SolutionStatus,
		ccs.TargetRtnAmt,
		ccs.TargetPenaltyRtnAmt,
		ccs.RealRtnAmt,
		ccs.RealPenaltyRtnAmt,
		ccs.RecStatus,
		ccs.UpdBy,
		ISNULL(mu.wCName, N'') AS UpdByCName,
		ccs.UpdDT
		FROM dbo.CreditControlSolution ccs
		LEFT JOIN RollsMary.dbo.mUsr mu
			ON ccs.UpdBy = mu.RowID
		WHERE ccs.AgentCodeIn = @sAgentCodeIn
	),
	tCount AS (
		SELECT COUNT(*) AS RecordCount FROM cteCreditControlSolution
	)
	SELECT
		cccs.RowID,
		cccs.CompNo,
		cccs.CageCodeIn,
		cccs.CrtTimestamp,
		cccs.AgentCodeIn,
		cccs.StartDate,
		cccs.EndDate,
		cccs.Solution,
		cccs.Postpone,
		cccs.SolutionExpDate,
		cccs.SolutionStatus,
		cccs.TargetRtnAmt,
		cccs.TargetPenaltyRtnAmt,
		cccs.RealRtnAmt,
		cccs.RealPenaltyRtnAmt,
		cccs.RecStatus,
		cccs.UpdBy,
		cccs.UpdByCName,
		cccs.UpdDT,
		cnt.RecordCount
	FROM cteCreditControlSolution cccs, tCount cnt
	ORDER BY cccs.CrtTimestamp DESC
	OFFSET @sPageSize * ( @sPageNum - 1 ) ROWS
		   FETCH NEXT @sPageSize ROWS ONLY;
END
GO
