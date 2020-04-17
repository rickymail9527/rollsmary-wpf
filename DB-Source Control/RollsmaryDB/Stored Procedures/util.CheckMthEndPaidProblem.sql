SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[CheckMthEndPaidProblem]
/*
	1) 對比 存卡記錄 與 系統出糧管理應出佣金額
	2) 對比 現時大佣卡 與 應出佣金 兩者金額
	3) 對比 存卡記錄與系統出糧管理的GUID 找出存卡有但出糧管理沒有的記錄

	exec [util].[CheckMthEndPaidProblem] '16-01', '201601'
*/
	(
	@pCardName VARCHAR(14),
	@pYearMth VARCHAR(6)
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sAgentCodeIn VARCHAR(14),
		@sDiffCount INT

	SELECT @sAgentCodeIn = ma.wAgentCodeIn
	FROM dbo.mAgent ma
	WHERE ma.wAgentCode = @pCardName;

	WITH cteChipTran
	AS (
		SELECT ect.wCurrCode,
			SUM(ect.wCashChip) AS wChipTranCashChip
		FROM dbo.eChipTran ect
		WHERE ect.wAgentCodeIn = @sAgentCodeIn
			AND ect.wGuid LIKE '%STP'
			AND ect.wIsInternal = 'N'
		GROUP BY ect.wCurrCode
		),
	cteSettleTranHasGuid
	AS (
		SELECT estds.wSettleCurrCode AS wCurrCode,
			SUM(estds.wComm) AS wHasGuidComm
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
		WHERE est.wYearMth = @pYearMth
			AND est.wSettleLineGrp = ''
			AND estds.wTranType = 'H_Paid'
			AND ISNULL(est.wGuidSettle, '') <> ''
		--AND est.wStatus = 'C'
		GROUP BY estds.wSettleCurrCode
		),
	cteSettleTranNoGuid
	AS (
		SELECT estds.wSettleCurrCode AS wCurrCode,
			SUM(estds.wComm) AS wNoGuidComm
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
		WHERE est.wYearMth = @pYearMth
			AND est.wSettleLineGrp = ''
			AND estds.wTranType = 'H_Paid'
			AND ISNULL(est.wGuidSettle, '') = ''
		--AND est.wStatus = 'C'
		GROUP BY estds.wSettleCurrCode
		)
	SELECT 'System Transaction' AS RecTpye,
		@pYearMth AS wYearMth,
		cct.wCurrCode,
		cct.wChipTranCashChip,
		csthg.wCurrCode,
		csthg.wHasGuidComm,
		cstng.wCurrCode,
		cstng.wNoGuidComm,
		ISNULL(cct.wChipTranCashChip, 0) - ISNULL(csthg.wHasGuidComm, 0) AS wSysPaidDiff,
		ISNULL(cct.wChipTranCashChip, 0) - ISNULL(csthg.wHasGuidComm, 0) - ISNULL(cstng.wNoGuidComm, 0) AS wTotalDiff
	FROM cteChipTran cct
	LEFT JOIN cteSettleTranHasGuid csthg
		ON csthg.wCurrCode = cct.wCurrCode
	LEFT JOIN cteSettleTranNoGuid cstng
		ON cstng.wCurrCode = cct.wCurrCode
	---

	----
	;WITH cteAgentBal
	AS (
		SELECT mab.wCurrCode, SUM(mab.wStoreCashChip) AS wStoreCashChip
		FROM dbo.mAgentBal mab
		WHERE mab.wAgentCodeIn = @sAgentCodeIn
		GROUP BY mab.wCurrCode
		),
	cteOutStandingTran
	AS (
		SELECT estds.wSettleCurrCode AS wCurrCode,
			SUM(estds.wComm) AS wTotOutstandingComm
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
		WHERE est.wYearMth = @pYearMth
			AND est.wSettleLineGrp = ''
			AND estds.wTranType = 'H_Paid'
			AND est.wStatus = 'O'
			AND estds.wComm > 0
		GROUP BY estds.wSettleCurrCode
		)
	SELECT 'Outstanding store card' AS RecTpye,
		   cab.wCurrCode ,
           ISNULL(cab.wStoreCashChip,0) AS wStoreCashChip,
           cost.wCurrCode ,
           ISNULL(cost.wTotOutstandingComm,0) AS wTotOutstandingComm,
		   ISNULL(cab.wStoreCashChip ,0)- ISNULL(cost.wTotOutstandingComm ,0) AS wDiff
	FROM cteAgentBal cab
	LEFT JOIN cteOutStandingTran cost
		ON cost.wCurrCode = cab.wCurrCode
 
	----

	--Show system duplicate paid record
	;WITH cteSysPaidGUID
	AS (
		SELECT est.wGuidSettle
		FROM dbo.eSettleTran est
		INNER JOIN dbo.eSettleTranDtlSum estds
			ON estds.wAgentCodeIn = est.wAgentCodeIn
				AND estds.wSettleTranNo = est.wSettleTranNo
		WHERE est.wYearMth = @pYearMth
			AND est.wSettleLineGrp = ''
			AND estds.wTranType = 'H_Paid'
			AND ISNULL(est.wGuidSettle, '') <> ''
		--AND est.wStatus = 'C'
		GROUP BY est.wGuidSettle
		)
	SELECT @sDiffCount = COUNT(1)
	FROM dbo.eChipTran ect
	LEFT JOIN cteSysPaidGUID csp
		ON ect.wGuid = csp.wGuidSettle
	WHERE ect.wAgentCodeIn = @sAgentCodeIn
		AND ect.wGuid LIKE '%STP'
		AND ect.wIsInternal = 'N'
		AND csp.wGuidSettle IS NULL

	IF (@sDiffCount > 0)
	BEGIN
		;WITH cteSysPaidGUID
		AS (
			SELECT est.wGuidSettle
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wSettleTranNo = est.wSettleTranNo
			WHERE est.wYearMth = @pYearMth
				AND est.wSettleLineGrp = ''
				AND estds.wTranType = 'H_Paid'
				AND ISNULL(est.wGuidSettle, '') <> ''
			--AND est.wStatus = 'C'
			GROUP BY est.wGuidSettle
			)
		SELECT @pYearMth AS wYearMth,
			*
		FROM dbo.eChipTran ect
		LEFT JOIN cteSysPaidGUID csp
			ON ect.wGuid = csp.wGuidSettle
		WHERE ect.wAgentCodeIn = @sAgentCodeIn
			AND ect.wGuid LIKE '%STP'
			AND ect.wIsInternal = 'N'
			AND csp.wGuidSettle IS NULL
	END
	--Show system duplicate paid record
END
GO
