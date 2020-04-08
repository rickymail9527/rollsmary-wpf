SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [test].[GetCreditFollowSnapshotList]
/*
	Description:
	************
	信貸v4	跟進歷史記錄 List 

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [test].[GetCreditFollowSnapshotList] '2020-02-01', '2020-02-29'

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



	-- insert into 
	INSERT INTO #sCreditFollowSnapshot
	(
	    RowID,
	    -- RecType,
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
	--SELECT 
	--cfs.RowID,
	--0,
	--0,
 --   cfs.RecDate,
 --   cfs.AgentCodeIn,
 --   cfs.CreditTeamRID,
 --   cfs.CreditFollowRID,
 --   cfs.RecStatus,
 --   cfs.IsSolutionFail,
 --   cfs.TranType,      
 --   cfs.AmtHKD,
 --   cfs.OverdueAmtHKD,
 --   cfs.FreezeAmtHKD,
 --   cfs.PenaltyRtnAmtHKD,
 --   cfs.DataType 
	--FROM dbo.CreditFollowSnapshot cfs
	--WHERE 
	--RecDate >= @sRecDateFm AND RecDate <= @pRecDateTo
	--AND
 --   DataType = 'DATE'
	--UNION ALL 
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
	--INNER JOIN dbo.CreditTeam ct
	--	ON ct.RowID = cfs.CreditTeamRID
	WHERE 
	RecDate >= @sRecDateFm AND RecDate <= @pRecDateTo
	AND
    DataType = 'DATE'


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
	FROM #sCreditFollowSnapshot
	GROUP BY RecStatus, RecDate, TeamRID
	UNION ALL 
	-- 集團
	SELECT
	RecDate,
	0 AS TeamRID, 
	RecStatus, 
	COUNT(RecStatus) 
	FROM #sCreditFollowSnapshot
	GROUP BY RecStatus, RecDate

	;WITH cteGroupStatusCount AS (
	SELECT 
	PivotTable.RecDate,
    PivotTable.TeamRID,
    ISNULL(PivotTable.N, 0 ) AS N,
    ISNULL(PivotTable.W, 0 ) AS W,
    ISNULL(PivotTable.F, 0 ) AS F,
	CAST(ISNULL(PivotTable.F, 0 ) * 100 / (ISNULL(PivotTable.F, 0 ) + ISNULL(PivotTable.W, 0 ) + ISNULL(PivotTable.N, 0 )) AS NUMERIC(18,4) )  AS Progress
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
		UNION ALL 
		-- 集團
		SELECT 
			RecDate,
			0 AS TeamRID,
			SUM(AmtHKD) AS Amount
		FROM #sCreditFollowSnapshot
		WHERE TranType = 'O'
		GROUP BY RecDate
	),
	cteRtn AS (
		SELECT 
			RecDate,
			TeamRID,
			SUM(PenaltyRtnAmtHKD) AS PenaltyRtnAmt,
			SUM(AmtHKD) AS RtnAmt 
		FROM #sCreditFollowSnapshot
		WHERE TranType = 'R'
		GROUP BY RecDate, TeamRID
		UNION ALL
		-- 集團
		SELECT 
			RecDate,
			0 AS TeamRID,
			SUM(PenaltyRtnAmtHKD) AS PenaltyRtnAmt,
			SUM(AmtHKD) AS RtnAmt 
		FROM #sCreditFollowSnapshot
		WHERE TranType = 'R'
		GROUP BY RecDate

	),
	cteHasFailSolution AS (
		SELECT 
			RecDate,
			TeamRID,
			CAST(COUNT(1) AS DECIMAL)AS FailSolutionCount
		FROM #sCreditFollowSnapshot
		WHERE IsSolutionFail = 'Y'
		GROUP BY RecDate, TeamRID
		UNION ALL
		-- 集團
		SELECT 
			RecDate,
			0 AS TeamRID,
			CAST(COUNT(1) AS DECIMAL)AS FailSolutionCount
			FROM #sCreditFollowSnapshot
		WHERE IsSolutionFail = 'Y'
		GROUP BY RecDate
	),
	ctePropOfOverdue AS (
		SELECT
			RecDate,
			TeamRID,
			CAST(COUNT(1) AS DECIMAL) AS PropOfOverdue
			FROM #sCreditFollowSnapshot
		WHERE OverdueAmtHKD > 0
		GROUP BY RecDate, TeamRID
		UNION ALL
		-- 集團
		SELECT
			RecDate,
			0 AS TeamRID,
			CAST(COUNT(1) AS DECIMAL) AS PropOfOverdue
		FROM #sCreditFollowSnapshot
		WHERE OverdueAmtHKD > 0
		GROUP BY RecDate
	),
	cteRecCount AS (
	SELECT
		RecDate,
		TeamRID,
		COUNT(1) AS RecCount
	FROM #sCreditFollowSnapshot
	GROUP BY RecDate, TeamRID
	UNION ALL 
	-- 集團
	SELECT
		RecDate,
		0 AS TeamRID,
		COUNT(1) AS RecCount
	FROM #sCreditFollowSnapshot
	GROUP BY RecDate
	)
	SELECT
	cgsc.RecDate,
	cgsc.TeamRID AS TeamRID,
	CASE WHEN cgsc.TeamRID = 0 THEN N'集團' ELSE ISNULL(ct.TeamName, N'') END AS TeamName,
	cgsc.F AS FollowedCount,
	cgsc.N AS WaitingCount,
	cgsc.W AS NotFollowedCount,
	ISNULL(chfs.FailSolutionCount, 0) AS SolutionFailCount,
	ISNULL(cr.RtnAmt, 0) AS RtnAmt,
	ISNULL(cr.PenaltyRtnAmt, 0) AS RtnPenaltyAmt,
	CASE WHEN (ISNULL(cl.Amount, 0)) != 0 THEN ISNULL(cr.RtnAmt, 0)/ ISNULL(cl.Amount, 0) * 100 ELSE 0 END AS PropOfOweToReturn,
	(ISNULL(chfs.FailSolutionCount, 0) / crc.RecCount) *100 AS PropOfFailSolution,
	(ISNULL(cpod.PropOfOverdue, 0) / crc.RecCount) *100 AS PropOfOverdue,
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

	ORDER BY cgsc.RecDate DESC , cgsc.TeamRID  	

END
GO
