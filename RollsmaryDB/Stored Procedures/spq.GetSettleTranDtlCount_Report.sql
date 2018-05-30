SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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

	DECLARE @sUseArch VARCHAR(1)
	SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYearMth, '01'))

	IF (@pTryRunMode = 'Y')
	BEGIN
		;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wSettleTranNo, wSettleLineGrp, wTranType FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wSettleTranNo, wSettleLineGrp, wTranType FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock) WHERE @sUseArch = 'Y'
		), cteAllSettleTran_TryRun AS (
			 SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
			 UNION ALL
			 SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArch = 'Y'
	     ), cteRollCount AS (
			SELECT estd.wAgentCodeIn,
				estd.wDnAgentCodeIn
			FROM cteAllSettleTran_TryRun est
			INNER JOIN cteAllSettleTranDtl_TryRun estd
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
		;WITH cteAllSettleTran AS (
			SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus FROM dbo.eSettleTran AS est
			UNION ALL
			SELECT wAgentCodeIn, wSettleTranNo, wYearMth, wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArch = 'Y'
		), cteAllSettleTranDtl AS (
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wSettleTranNo, wSettleLineGrp, wTranType 
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wSettleTranNo, wSettleLineGrp, wTranType 
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock) WHERE @sUseArch = 'Y'
		),
		cteRollCount AS (
			SELECT estd.wAgentCodeIn,
				estd.wDnAgentCodeIn
			FROM cteAllSettleTran est
			INNER JOIN cteAllSettleTranDtl estd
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
GO
