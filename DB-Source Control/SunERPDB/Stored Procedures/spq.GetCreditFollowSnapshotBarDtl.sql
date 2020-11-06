SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCreditFollowSnapshotBarDtl]
/*
	Description:
	************
	信貸v4	跟進歷史記錄 bar Popup

	Remarks: 
	********
	
	Example Execution:
	******************
	exec [spq].[GetCreditFollowSnapshotBarDtl] 0 ,0

	*/
	@pTeamRID		BIGINT, -- 0 : 集團 
    @pUsrRID		BIGINT
AS
BEGIN
    SET NOCOUNT ON;
	 --/*



	DECLARE
    @sTeamRID		BIGINT = @pTeamRID, -- 0 : 集團 
    @sUsrRID		BIGINT = @pUsrRID

	DECLARE @CreditFollowSnapshotCount INT = 0

	CREATE TABLE #sCreditFollowSnapshot(
	RowID bigint ,
	RecType NVARCHAR(100),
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

	--CREATE TABLE #sResult 
	--(
	--	TeamRID				BIGINT, -- 0: 集團
	--	SolutionFailCount	INT, --方案不達標戶口
	--	RtnAmt				NUMERIC(22, 4), --當天回款金額
	--	RtnPenaltyAmt		NUMERIC(22, 4), --當天回息金額
	--	PropOfOweToReturn  NUMERIC(12,4), --欠款和回款比例
	--	PropOfFailSolution  NUMERIC(12,4), --方案不達標比例
	--	PropOfOverdue NUMERIC(12,4) --戶口之過期比例
	--)
	-- */


	INSERT INTO #sCreditFollowSnapshot
	(
	    RowID,
	    RecType,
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
		RowID,
	    CASE WHEN  @sUsrRID != 0 THEN N'個人' WHEN @sTeamRID != 0 THEN N'小組' END,
	    CreditTeamRID,
	    CreditFollowRID,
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
		FROM dbo.CreditFollowSnapshot
		WHERE DataType = 'LIVE'
		AND (CreditFollowRID = @sUsrRID OR @sUsrRID = 0)
		AND (CreditTeamRID = @sTeamRID OR @sTeamRID = 0)
		AND (@sTeamRID != 0 OR @sUsrRID != 0) --唔計集團

	INSERT INTO #sCreditFollowSnapshot
	(
	    RowID,
	    RecType,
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
		RowID,
	    N'集團',
	    CreditTeamRID,
	    CreditFollowRID,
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
		FROM dbo.CreditFollowSnapshot
		WHERE DataType = 'LIVE'
		AND (@sTeamRID = 0 AND @sUsrRID = 0) --只計集團
		AND CreditTeamRID <> 0


	SELECT @CreditFollowSnapshotCount = COUNT(1) FROM #sCreditFollowSnapshot

	IF @CreditFollowSnapshotCount > 0 BEGIN
	;WITH cteLoan AS (
	SELECT RecType,  SUM(AmtHKD) AS Amount , SUM(OverDueAmtHKD) AS OverDueAmt  FROM #sCreditFollowSnapshot
	WHERE TranType = 'O'
	GROUP BY RecType
	),
	cteRtn AS (
	SELECT RecType AS RecType,SUM(PenaltyRtnAmtHKD) AS PenaltyRtnAmt,SUM(AmtHKD) AS RtnAmt, SUM(OverdueAmtHKD) AS RtnOverDueAmt FROM #sCreditFollowSnapshot
	WHERE TranType = 'R'
	GROUP BY RecType
	),
	cteCreditFollowSnapshotByAgentCodeIn AS (
	SELECT DISTINCT
	RecType,
	AgentCodeIn,
	IsSolutionFail
	FROM #sCreditFollowSnapshot
	),
	cteHasFailSolution AS (
	SELECT 
	RecType,
	CAST(COUNT(1) AS DECIMAL)AS FailSolutionCount
	FROM cteCreditFollowSnapshotByAgentCodeIn
	WHERE IsSolutionFail = 'Y'
	GROUP BY RecType
	),
	ctePropOfOverdueAgent AS (
	SELECT DISTINCT
	RecType,
	AgentCodeIn
	FROM #sCreditFollowSnapshot
	WHERE OverdueAmtHKD > 0
	),
	ctePropOfOverdue AS (
	SELECT
	RecType,
	CAST(COUNT(1) AS DECIMAL) AS PropOfOverdue
	FROM ctePropOfOverdueAgent
	GROUP BY RecType
	),
	cteRecCount AS (
	SELECT
	RecType,
	COUNT(1) AS RecCount
	FROM cteCreditFollowSnapshotByAgentCodeIn
	GROUP BY RecType
	)
	
	SELECT 
	@sTeamRID AS TeamRID,
	ISNULL(chfs.FailSolutionCount, 0) AS SolutionFailCount,
	ISNULL(cr.RtnAmt, 0) + ISNULL(cr.RtnOverDueAmt, 0) AS RtnAmt,
	ISNULL(cr.PenaltyRtnAmt, 0) AS RtnPenaltyAmt,
	CASE WHEN (ISNULL(cl.Amount, 0)) != 0 THEN (ISNULL(cr.RtnAmt, 0) + ISNULL(cr.RtnOverDueAmt, 0))/ ISNULL(cl.Amount, 0) * 100 ELSE 0 END AS PropOfOweToReturn,
	(ISNULL(chfs.FailSolutionCount, 0) / crc.RecCount) * 100 AS PropOfFailSolution,
	(ISNULL(cpod.PropOfOverdue, 0) / crc.RecCount) * 100 AS PropOfOverdue
	FROM cteRecCount crc
	LEFT JOIN cteRtn cr ON cr.RecType = crc.RecType
	LEFT JOIN cteHasFailSolution chfs ON chfs.RecType = crc.RecType
	LEFT JOIN ctePropOfOverdue cpod ON cpod.RecType = crc.RecType
	LEFT JOIN cteLoan cl ON cl.RecType = crc.RecType
	END
	ELSE BEGIN

	SELECT @sTeamRID AS TeamRID,   
	    0 As SolutionFailCount,    
	    0 As RtnAmt,
	    0 As RtnPenaltyAmt, 
	    0 As PropOfOweToReturn, 
	    0 As PropOfFailSolution,
		0 AS PropOfOverdue
    
	END

	
	IF OBJECT_ID('tempdb..#sCreditFollowSnapshot') IS NOT NULL
	DROP TABLE #sCreditFollowSnapshot
	

END
GO
