CREATE PROCEDURE [spq].[GetAgentPointAndCommByYearMth]
(
	/*
		exec [spq].[GetAgentPointAndCommByYearMth] '1000031235', '201410'
	*/
	@pAgentCodeIn AS VARCHAR(14),
	@pYearMth AS VARCHAR(6) =''
)
AS
BEGIN
	SET NOCOUNT ON
	
	;WITH cteAvailableCurrency
	AS (
		SELECT DISTINCT ert.wCurrCode
		FROM dbo.eRollTran ert
		INNER JOIN dbo.eRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
		),
	cteAgentCommDrinkDtl
	AS (
		SELECT eacdd.wCurr,
			SUM(ISNULL(eacdd.wCommOrg, 0)) AS wTotCommOrg,
			SUM(ISNULL(eacdd.wDrinkShareOrg, 0)) AS wTotDrinkShareOrg,
			SUM(ISNULL(eacdd.wDrinkNonShareOrg, 0)) AS wTotDrinkNonShareOrg
		FROM dbo.eAgentCommDrinkDtl eacdd
		WHERE eacdd.wYearMth = @pYearMth
			AND eacdd.wAgentCodeIn = @pAgentCodeIn
		GROUP BY eacdd.wCurr
		),
	cteAgentSalaryPaid 
	AS (
		SELECT estdstr.wAgentCodeIn,
			estdstr.wCurrCode,
			SUM(estdstr.wComm) as wPaidComm
		FROM dbo.eSettleTran_TryRun esttr
		INNER JOIN dbo.eSettleTranDtlSum_TryRun estdstr
		ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn 
			AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			AND estdstr.wGuid = esttr.wGuid
		WHERE esttr.wYearMth = @pYearMth
			AND estdstr.wAgentCodeIn = @pAgentCodeIn
			AND esttr.wStatus <> 'X'
			AND estdstr.wTranType = 'H_Paid'
		GROUP BY 
			estdstr.wAgentCodeIn,
			estdstr.wCurrCode
		)
	SELECT 
		mc.wCName AS wCurrCodeCName,
		cac.wCurrCode,
		ISNULL(cacdd.wTotCommOrg, 0) AS wTotCommOrg,
		ISNULL(cacdd.wTotDrinkShareOrg, 0) AS wTotDrinkShareOrg,
		ISNULL(cacdd.wTotDrinkNonShareOrg, 0) AS wTotDrinkNonShareOrg,
		ISNULL(casp.wPaidComm, 0) AS wPaidComm
	FROM cteAvailableCurrency cac
	LEFT JOIN cteAgentCommDrinkDtl cacdd
		ON cac.wCurrCode = cacdd.wCurr
	LEFT JOIN cteAgentSalaryPaid casp
		ON casp.wCurrCode = cac.wCurrCode
	LEFT JOIN dbo.mCurrency mc
		ON mc.wCurrCode = cac.wCurrCode

	
END