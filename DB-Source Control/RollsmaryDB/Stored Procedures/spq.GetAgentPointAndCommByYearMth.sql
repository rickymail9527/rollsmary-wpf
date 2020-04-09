SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pYearMth + '01')
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchSettleTran_TryRun VARCHAR(1),
				@sUseArchAgentCommDrinkDtl VARCHAR(1),
				@sUseArchRollTran VARCHAR(1);

		SET @sTable = 'eSettleTran_TryRun';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchSettleTran_TryRun OUTPUT;	--varchar(1)

		SET @sTable = 'eAgentCommDrinkDtl';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                    @pDateTime = @sDateTime,	 -- varchar(20)
							@pUseArch = @sUseArchAgentCommDrinkDtl OUTPUT;	--varchar(1)

		SET @sTable = 'eRollTran';
		SET @sDateTime = @pYearMth + '01';
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchRollTran OUTPUT;	--varchar(1)

	;With cteAllRollTran AS
	(
		Select RowID, wCurrCode, wTranNo from arch.vwRollTran WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wCurrCode, wTranNo from dbo.eRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wYear, wMonth from arch.vwRollTranDtl WHERE @sUseArchRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo, wYear, wMonth from dbo.eRollTranDtl
	),
	cteAllSettleTranDtlSum_TryRun AS
	(
		SELECT RowID, wAgentCodeIn, wSettleCurrCode, wComm, wSettleTranNo, wGuid, wTranType 
		FROM dbo.eSettleTranDtlSum_TryRun AS estds WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wSettleCurrCode, wComm, wSettleTranNo, wGuid, wTranType 
		FROM arch.vwSettleTranDtlSum_TryRun AS vstds WITH (nolock) WHERE @sUseArchSettleTran_TryRun = 'Y'
	),
	cteAvailableCurrency
	AS (
		SELECT DISTINCT ert.wCurrCode
		FROM cteAllRollTran ert
		INNER JOIN cteAllRollTranDtl ertd
			ON ertd.wTranNo = ert.wTranNo
		WHERE ertd.wYear + ertd.wMonth = @pYearMth
		),
	cteAllAgentCommDrinkDtl AS (
	   SELECT 
		  eacdd.wCurr,
		  eacdd.wCommSettleCurrCode,
		  eacdd.wCommOrg,
		  eacdd.wCommSettle,
		  eacdd.wDrinkShareOrg,
		  eacdd.wDrinkNonShareOrg,
		  eacdd.wYearMth,
		  eacdd.wAgentCodeIn
	   FROM dbo.eAgentCommDrinkDtl AS eacdd
	   WHERE eacdd.wYearMth = @pYearMth
			AND eacdd.wAgentCodeIn = @pAgentCodeIn
	   UNION ALL
	   SELECT  
		  vacdd.wCurr,
		  vacdd.wCommSettleCurrCode,
		  vacdd.wCommOrg,
		  vacdd.wCommSettle,
		  vacdd.wDrinkShareOrg,
		  vacdd.wDrinkNonShareOrg,
		  vacdd.wYearMth,
		  vacdd.wAgentCodeIn
	   FROM arch.vwAgentCommDrinkDtl AS vacdd
	   WHERE @sUseArchAgentCommDrinkDtl = 'Y'
	   		AND vacdd.wYearMth = @pYearMth
			AND vacdd.wAgentCodeIn = @pAgentCodeIn
	),
	cteAgentCommDrinkDtl
	AS (
		SELECT eacdd.wCommSettleCurrCode AS wCurr,
			SUM(ISNULL(eacdd.wCommSettle, 0)) AS wTotCommOrg,
			SUM(ISNULL(eacdd.wDrinkShareOrg, 0)) AS wTotDrinkShareOrg,
			SUM(ISNULL(eacdd.wDrinkNonShareOrg, 0)) AS wTotDrinkNonShareOrg
		FROM cteAllAgentCommDrinkDtl eacdd
		--WHERE eacdd.wYearMth = @pYearMth
		--	AND eacdd.wAgentCodeIn = @pAgentCodeIn
		GROUP BY eacdd.wCommSettleCurrCode
		),
     cteAllSettleTran_TryRun AS (
	   SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM dbo.eSettleTran_TryRun AS esttr
	   UNION ALL
	   SELECT wAgentCodeIn, wSettleTranNo, wGuid, wYearMth, wStatus FROM arch.vwSettleTran_TryRun AS vsttr WHERE @sUseArchSettleTran_TryRun = 'Y'
	),
	cteAgentSalaryPaid 
	AS (
		SELECT estdstr.wAgentCodeIn,
			estdstr.wSettleCurrCode AS wCurrCode,
			SUM(estdstr.wComm) as wPaidComm
		FROM cteAllSettleTran_TryRun esttr
		INNER JOIN cteAllSettleTranDtlSum_TryRun estdstr
		ON estdstr.wAgentCodeIn = esttr.wAgentCodeIn 
			AND estdstr.wSettleTranNo = esttr.wSettleTranNo
			AND estdstr.wGuid = esttr.wGuid
		WHERE esttr.wYearMth = @pYearMth
			AND estdstr.wAgentCodeIn = @pAgentCodeIn
			AND esttr.wStatus <> 'X'
			AND estdstr.wTranType = 'H_Paid'
		GROUP BY 
			estdstr.wAgentCodeIn,
			estdstr.wSettleCurrCode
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


GO
