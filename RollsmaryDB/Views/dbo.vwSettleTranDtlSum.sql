SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO




CREATE VIEW [dbo].[vwSettleTranDtlSum]
AS
WITH cteSettleTranDtlSum
AS (
	SELECT
		estds.wSettleTranNo,
		estds.wAgentCodeIn,
		estds.wTranType,
		estds.wSettleCompNo,
		estds.wRollType,
		estds.wPlayType,
		estds.wChipCode,
		estds.wCurrCode,
		estds.wShowType,
		estds.wRolling,
		estds.wComm,
		estds.wSettleCurrCode,
		estds.wFxRate,
		estds.wPoint,
		t.wSettleLineGrp,
		t.wYearMth,
		t.wLocationGrp,
		'' AS wTryRun
	FROM dbo.eSettleTranDtlSum estds
		INNER JOIN dbo.eSettleTran t ON t.wSettleTranNo=estds.wSettleTranNo AND t.wAgentCodeIn=estds.wAgentCodeIn AND t.wStatus !='X'
	WHERE wComm != 0 OR wPoint!= 0
	UNION ALL
	
	SELECT 
		estdstr.wSettleTranNo,
		estdstr.wAgentCodeIn,
		estdstr.wTranType,
		estdstr.wSettleCompNo,
		estdstr.wRollType,
		estdstr.wPlayType,
		estdstr.wChipCode,
		estdstr.wCurrCode,
		estdstr.wShowType,
		estdstr.wRolling,
		estdstr.wComm,
		estdstr.wSettleCurrCode,
		estdstr.wFxRate,
		estdstr.wPoint,
		t.wSettleLineGrp,
		t.wYearMth,
		t.wLocationGrp,
		'Y' AS wTryRun
	FROM dbo.eSettleTranDtlSum_TryRun estdstr
		INNER JOIN dbo.eSettleTran_TryRun t ON t.wSettleTranNo=estdstr.wSettleTranNo AND t.wAgentCodeIn=estdstr.wAgentCodeIn AND t.wStatus !='X'
	WHERE wComm != 0 OR wPoint!= 0
	)
SELECT 
	ISNULL(ROW_NUMBER() OVER (
		ORDER BY wAgentCodeIn
		),0) AS RowID,
	cstds.*
FROM cteSettleTranDtlSum cstds














GO
