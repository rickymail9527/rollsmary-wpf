
CREATE PROCEDURE [spq].[GetSettleTranDtlCount_Report] (
	/*	
		exec [spq].[GetSettleTranDtlCount_Report] '201404', '1000010276'
		exec [spq].[GetSettleTranDtlCount_Report] '201601', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	IF (@pTryRunMode = 'Y')
	BEGIN
		;WITH cteRollCount AS (
			SELECT estd.wAgentCodeIn,
				estd.wDnAgentCodeIn
			FROM dbo.eSettleTran_TryRun est
			INNER JOIN dbo.eSettleTranDtl_TryRun estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND estd.wSettleTranNo = est.wSettleTranNo
			WHERE est.wAgentCodeIn = @pAgentCodeIn
				AND est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND estd.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
			GROUP BY estd.wAgentCodeIn,
				estd.wDnAgentCodeIn
		)
		SELECT COUNT(1) AS wRollCount FROM cteRollCount
	END
	ELSE
	BEGIN
		;WITH cteRollCount AS (
			SELECT estd.wAgentCodeIn,
				estd.wDnAgentCodeIn
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtl estd
				ON estd.wAgentCodeIn = est.wAgentCodeIn
					AND estd.wSettleTranNo = est.wSettleTranNo
			WHERE est.wAgentCodeIn = @pAgentCodeIn
				AND est.wYearMth = @pYearMth
				AND est.wStatus <> 'X'
				AND estd.wSettleLineGrp = ''
				AND estd.wTranType = 'D'
			GROUP BY estd.wAgentCodeIn,
				estd.wDnAgentCodeIn
		)
		SELECT COUNT(1) AS wRollCount FROM cteRollCount
	END
END