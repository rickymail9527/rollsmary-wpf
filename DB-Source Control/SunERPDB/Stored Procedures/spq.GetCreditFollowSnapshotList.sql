SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditFollowSnapshotList]
/*
	Description:
	************
	信貸v4	跟進歷史記錄 List 

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCreditFollowSnapshotList] '2020-02-01', '2020-03-04'
	*/
	
	@pRecDateFm			DATE,
	@pRecDateTo			DATE
    
AS
BEGIN
    SET NOCOUNT ON;
	/*
	DECLARE @sResult TABLE
	(
		RecDate				DATE,
		TeamRID				BIGINT, -- 0: 集團
		TeamName			NVARCHAR(100), 
		FollowedCount		INT, -- 已跟進 Count
		WaitingCount		INT, -- 待審批 Count
		NotFollowedCount	INT, -- 待跟進 Count
		SolutionFailCount	INT, --方案不達標戶口
		RtnAmt				NUMERIC(22, 4), --當天回款金額
		RtnPenaltyAmt		NUMERIC(22, 4), --當天回息金額
		PropOfOweToReturn	NUMERIC(12,4), --欠款和回款比例
		PropOfFailSolution  NUMERIC(12,4), --方案不達標比例
		PropOfOverdue		NUMERIC(12,4), --戶口之過期比例
		Progress			NUMERIC(12,4) -- 完成度
	)
	*/
	-- SELECT * FROM  @sResult

	DECLARE 
	@sRecDateFm DATE = @pRecDateFm,
	@sRecDateTo DATE = @pRecDateTo


	CREATE TABLE #sResult(
		RecDate				DATE,
		TeamRID				BIGINT, -- 0: 集團
		TeamName			NVARCHAR(100), 
		FollowedCount		INT, -- 已跟進 Count
		WaitingCount		INT, -- 待審批 Count
		NotFollowedCount	INT, -- 待跟進 Count
		SolutionFailCount	INT, --方案不達標戶口
		RtnAmt				NUMERIC(22, 4), --當天回款金額
		RtnPenaltyAmt		NUMERIC(22, 4), --當天回息金額
		PropOfOweToReturn	NUMERIC(12,4), --欠款和回款比例
		PropOfFailSolution  NUMERIC(12,4), --方案不達標比例
		PropOfOverdue		NUMERIC(12,4), --戶口之過期比例
		Progress			NUMERIC(12,4) -- 完成度
	)

	CREATE TABLE #sCreditFollowSnapshot(
		RowID bigint ,
		TeamRID BIGINT,
		UsrRID BIGINT,
		RecDate date ,
		AgentCodeIn varchar(14) ,
		CreditTeamRID bigint ,
		CreditFollowRID bigint ,
		RecStatus char(1) ,
		IsSolutionFail char(1) ,
		TranType char(1) ,
		AmtHKD numeric(22, 4) ,
		OverdueAmtHKD numeric(22, 4) ,
		FreezeAmtHKD numeric(22, 4) ,
		PenaltyRtnAmtHKD numeric(22, 4) ,
		DataType varchar(5) 
	)

	CREATE TABLE #sStatusCount (
		RecDate DATE,
		TeamRID	BIGINT, 
		RecStatus CHAR(1),
		RecCount INT
	)

	CREATE TABLE #sCreditFollowSnapshotByAgentCodeIn ( --對應同一個AGENT, 以下FIELD是相同
	AgentCodeIn VARCHAR(14),
	RecDate DATE,
	RecStatus CHAR(1),
	TeamRID  BIGINT,
	IsSolutionFail char(1)
	)

	-- insert into 
	INSERT INTO #sCreditFollowSnapshot
	(
	    RowID,
		TeamRID,
		UsrRID,
	    RecDate,
	    AgentCodeIn,
	    CreditTeamRID,
	    CreditFollowRID,
	    RecStatus,
	    IsSolutionFail,
	    TranType,
	    AmtHKD,
	    OverdueAmtHKD,
	    FreezeAmtHKD,
	    PenaltyRtnAmtHKD,
	    DataType
	)
	SELECT	
	cfs.RowID,
	cfs.CreditTeamRID AS TeamRID,
	0,
    cfs.RecDate,
    cfs.AgentCodeIn,
    cfs.CreditTeamRID,
    cfs.CreditFollowRID,
    cfs.RecStatus,
    cfs.IsSolutionFail,
    cfs.TranType,      
    cfs.AmtHKD,
    cfs.OverdueAmtHKD,
    cfs.FreezeAmtHKD,
    cfs.PenaltyRtnAmtHKD,
    cfs.DataType 
	FROM dbo.CreditFollowSnapshot cfs
	WHERE 
	RecDate >= @sRecDateFm AND RecDate <= @sRecDateTo
	AND
	cfs.CreditTeamRID <> 0 
	AND
    DataType = 'DATE'



 	INSERT INTO #sCreditFollowSnapshotByAgentCodeIn 
	(	AgentCodeIn,
	    RecDate,
	    RecStatus,
	    TeamRID,
		IsSolutionFail
	)
	SELECT DISTINCT AgentCodeIn, RecDate, RecStatus, TeamRID, IsSolutionFail FROM #sCreditFollowSnapshot


	INSERT INTO #sStatusCount
	(
	    RecDate,
	    TeamRID,
	    RecStatus,
	    RecCount
	)
	SELECT
	RecDate,
	TeamRID, 
	RecStatus, 
	COUNT(RecStatus) 
	FROM #sCreditFollowSnapshotByAgentCodeIn
	GROUP BY RecStatus, RecDate, TeamRID

	;WITH cteGroupStatusCount AS (
	SELECT 
	PivotTable.RecDate,
    PivotTable.TeamRID,
    ISNULL(PivotTable.N, 0 ) AS N,
    ISNULL(PivotTable.W, 0 ) AS W,
    ISNULL(PivotTable.F, 0 ) AS F,
	CAST( ISNULL(PivotTable.F, 0 ) AS DECIMAL) * 100 / ( CAST(ISNULL(PivotTable.F, 0 ) AS DECIMAL) + CAST( ISNULL(PivotTable.W, 0 ) AS DECIMAL) + CAST( ISNULL(PivotTable.N, 0 ) AS DECIMAL) )  AS Progress
	FROM (
		SELECT 
		RecDate,
		TeamRID,
		RecStatus,
		RecCount FROM #sStatusCount
		) AS SourceTable PIVOT(MAX(RecCount) FOR RecStatus IN(F,W,N)) AS PivotTable
	),
	cteLoan AS (
		SELECT 
			RecDate,
			TeamRID,
			SUM(AmtHKD) AS Amount
		FROM #sCreditFollowSnapshot
		WHERE TranType = 'O'
		GROUP BY RecDate, TeamRID
	),
	cteRtn AS (
		SELECT 
			RecDate,
			TeamRID,
			SUM(PenaltyRtnAmtHKD) AS PenaltyRtnAmt,
			SUM(OverdueAmtHKD) AS OverdueAmt,
			SUM(AmtHKD) AS RtnAmt 
		FROM #sCreditFollowSnapshot
		WHERE TranType = 'R'
		GROUP BY RecDate, TeamRID

	),
	cteHasFailSolution AS (
		SELECT 
			RecDate,
			TeamRID,
			CAST(COUNT(1) AS DECIMAL)AS FailSolutionCount
		FROM #sCreditFollowSnapshotByAgentCodeIn
		WHERE IsSolutionFail = 'Y'
		GROUP BY RecDate, TeamRID
	),
	ctePropOfOverdueAgent AS (
	SELECT DISTINCT
		RecDate,
		AgentCodeIn,
		TeamRID
	FROM #sCreditFollowSnapshot
	WHERE OverdueAmtHKD > 0
	),
	ctePropOfOverdue AS (
		SELECT
			RecDate,
			TeamRID,
			CAST(COUNT(1) AS DECIMAL) AS PropOfOverdue
			FROM ctePropOfOverdueAgent
		GROUP BY RecDate, TeamRID
	),
	cteRecCount AS (
	SELECT
		RecDate,
		TeamRID,
		COUNT(1) AS RecCount
	FROM #sCreditFollowSnapshot
	GROUP BY RecDate, TeamRID
	)

	INSERT INTO #sResult
	(
	    RecDate,
	    TeamRID,
	    TeamName,
	    FollowedCount,
	    WaitingCount,
	    NotFollowedCount,
	    SolutionFailCount,
	    RtnAmt,
	    RtnPenaltyAmt,
	    PropOfOweToReturn,
	    PropOfFailSolution,
	    PropOfOverdue,
	    Progress
	)
	SELECT
	cgsc.RecDate,
	cgsc.TeamRID AS TeamRID,
	ISNULL(ct.TeamName, N'') AS TeamName,
	cgsc.F AS FollowedCount,
	cgsc.W AS WaitingCount,
	cgsc.N AS NotFollowedCount,
	ISNULL(chfs.FailSolutionCount, 0) AS SolutionFailCount,
	ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverdueAmt, 0) AS RtnAmt,
	ISNULL(cr.PenaltyRtnAmt, 0) AS RtnPenaltyAmt,
	CASE WHEN (ISNULL(cl.Amount, 0)) != 0 THEN CAST(ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverdueAmt, 0) AS DECIMAL)  * 100 / CAST(ISNULL(cl.Amount, 0) AS DECIMAL)  ELSE 0 END AS PropOfOweToReturn,
	(ISNULL(chfs.FailSolutionCount, 0) *100 / crc.RecCount)  AS PropOfFailSolution,
	(ISNULL(cpod.PropOfOverdue, 0)  *100 / crc.RecCount) AS PropOfOverdue,
	cgsc.Progress
	FROM cteGroupStatusCount cgsc
	INNER JOIN cteRecCount crc 
		ON crc.RecDate = cgsc.RecDate AND crc.TeamRID = cgsc.TeamRID
	LEFT JOIN dbo.CreditTeam ct 
		ON cgsc.TeamRID = ct.RowID
	LEFT JOIN cteRtn cr 
		ON  cr.RecDate = cgsc.RecDate AND cr.TeamRID = cgsc.TeamRID
	LEFT JOIN cteHasFailSolution chfs 
		ON  chfs.RecDate = cgsc.RecDate AND  chfs.TeamRID = cgsc.TeamRID
	LEFT JOIN ctePropOfOverdue cpod 
		ON cpod.RecDate = cgsc.RecDate AND  cpod.TeamRID = cgsc.TeamRID
	LEFT JOIN cteLoan cl 
		ON cl.RecDate = cgsc.RecDate AND cl.TeamRID = cgsc.TeamRID
	WHERE cgsc.TeamRID <> 0 
	UNION ALL 
	SELECT
	cgsc.RecDate,
	0 AS TeamRID,
	N'集團' AS TeamName,
	SUM(cgsc.F) AS FollowedCount,
	SUM(cgsc.W) AS WaitingCount,
	SUM(cgsc.N) AS NotFollowedCount,
	SUM(ISNULL(chfs.FailSolutionCount, 0)) AS SolutionFailCount,
	SUM(ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverdueAmt, 0)) AS RtnAmt,
	SUM(ISNULL(cr.PenaltyRtnAmt, 0)) AS RtnPenaltyAmt,
	CASE WHEN (SUM(ISNULL(cl.Amount, 0))) != 0 THEN SUM(CAST( ISNULL(cr.RtnAmt, 0) + ISNULL(cr.OverdueAmt, 0) AS DECIMAL))  * 100/ SUM(CAST( ISNULL(cl.Amount, 0) AS DECIMAL)) ELSE 0 END AS PropOfOweToReturn,
	(SUM(ISNULL(chfs.FailSolutionCount, 0))  * 100 / SUM(crc.RecCount)) AS PropOfFailSolution,
	(SUM(ISNULL(cpod.PropOfOverdue, 0))  * 100 / SUM(crc.RecCount)) AS PropOfOverdue,
	 SUM(CAST(cgsc.F AS DECIMAL)) * 100 / (SUM( CAST(cgsc.F  AS DECIMAL)) + SUM(CAST( cgsc.W AS DECIMAL)) + SUM(CAST( cgsc.N AS DECIMAL)))  AS Progress
	FROM cteGroupStatusCount cgsc
	INNER JOIN cteRecCount crc 
		ON crc.RecDate = cgsc.RecDate AND crc.TeamRID = cgsc.TeamRID
	LEFT JOIN cteRtn cr 
		ON  cr.RecDate = cgsc.RecDate AND cr.TeamRID = cgsc.TeamRID
	LEFT JOIN cteHasFailSolution chfs 
		ON  chfs.RecDate = cgsc.RecDate AND chfs.TeamRID = cgsc.TeamRID
	LEFT JOIN ctePropOfOverdue cpod 
		ON cpod.RecDate = cgsc.RecDate AND cpod.TeamRID = cgsc.TeamRID
	LEFT JOIN cteLoan cl 
		ON cl.RecDate = cgsc.RecDate AND cl.TeamRID = cgsc.TeamRID
	GROUP BY cgsc.RecDate 	


	SELECT
	sr.RecDate,
    sr.TeamRID,
    sr.TeamName,
    sr.FollowedCount,
    sr.WaitingCount,
    sr.NotFollowedCount,
    sr.SolutionFailCount,
    sr.RtnAmt,
    sr.RtnPenaltyAmt,
    sr.PropOfOweToReturn,
    sr.PropOfFailSolution,
    sr.PropOfOverdue,
    sr.Progress
	FROM #sResult sr 
	ORDER BY sr.RecDate DESC, sr.TeamRID 


	IF OBJECT_ID('tempdb..#sResult') IS NOT NULL
		DROP TABLE #sResult

	IF OBJECT_ID('tempdb..#sCreditFollowSnapshot') IS NOT NULL
		DROP TABLE #sCreditFollowSnapshot

	IF OBJECT_ID('tempdb..#sStatusCount') IS NOT NULL
		DROP TABLE #sStatusCount

	IF OBJECT_ID('tempdb..#sCreditFollowSnapshotByAgentCodeIn') IS NOT NULL
		DROP TABLE #sCreditFollowSnapshotByAgentCodeIn


END
GO
