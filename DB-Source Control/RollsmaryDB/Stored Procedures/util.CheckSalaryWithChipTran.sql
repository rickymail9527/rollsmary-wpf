SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[CheckSalaryWithChipTran] (
	/*
		EXEC util.checkSalaryWithChipTran 'SYS', '201511', '5000032659'
		EXEC util.checkSalaryWithChipTran 'HUMEN', '201511', '5000032659'
	*/
	@pType varchar(20), -- SYS, HUMEN
	@pYearMth varchar(6),
	@pAgentCodeIn varchar(14) --大佣卡AgentCodeIn
	)
AS
BEGIN
	SET NOCOUNT ON;
	SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED

	IF (@pType = 'SYS')
	BEGIN
		;WITH cteSettleTranDtlSumComm
		AS (
			SELECT est.wGuidSettle,
				est.wAgentCodeIn,
				SUM(CASE WHEN (estds.wSettleCurrCode = 'HKD') THEN estds.wComm ELSE 0 END) AS wCommHKD,
				SUM(CASE WHEN (estds.wSettleCurrCode = 'CNY') THEN estds.wComm ELSE 0 END) AS wCommCNY,
				SUM(CASE WHEN (estds.wSettleCurrCode = 'AUD') THEN estds.wComm ELSE 0 END) AS wCommAUD,
				SUM(CASE WHEN (estds.wSettleCurrCode = 'PHP') THEN estds.wComm ELSE 0 END) AS wCommPHP
			FROM dbo.eSettleTran est
			INNER JOIN dbo.eSettleTranDtlSum estds
				ON estds.wAgentCodeIn = est.wAgentCodeIn
					AND estds.wGuid = est.wGuid
					AND estds.wSettleTranNo = est.wSettleTranNo
			WHERE --est.wGuidSettle = '20151204225330440'
				est.wYearMth = @pYearMth
				AND est.wGuidSettle IS NOT NULL
				AND estds.wTranType = 'H_Paid'
				AND est.wSettleLineGrp = ''
				AND est.wStatus = 'C'
			GROUP BY est.wGuidSettle,
				est.wAgentCodeIn
			),
		cteChipTranOutComm
		AS (
			SELECT ect.wGuid,
				ect.wAgentCodeIn,
				SUM(CASE WHEN (ect.wCurrCode = 'HKD') THEN (CASE WHEN (ect.wTranType = 'CR') THEN ect.wCashChip ELSE ect.wCashChip * -1 END) ELSE 0 END) AS wOutCommHKD,
				SUM(CASE WHEN (ect.wCurrCode = 'CNY') THEN (CASE WHEN (ect.wTranType = 'CR') THEN ect.wCashChip ELSE ect.wCashChip * -1 END) ELSE 0 END) AS wOutCommCNY,
				SUM(CASE WHEN (ect.wCurrCode = 'AUD') THEN (CASE WHEN (ect.wTranType = 'CR') THEN ect.wCashChip ELSE ect.wCashChip * -1 END) ELSE 0 END) AS wOutCommAUD,
				SUM(CASE WHEN (ect.wCurrCode = 'PHP') THEN (CASE WHEN (ect.wTranType = 'CR') THEN ect.wCashChip ELSE ect.wCashChip * -1 END) ELSE 0 END) AS wOutCommPHP
			FROM dbo.eChipTran ect
			WHERE ect.wAgentCodeIn = @pAgentCodeIn
				AND ect.wGuid IS NOT NULL
			GROUP BY ect.wGuid,
				ect.wAgentCodeIn
			)
		SELECT *
		FROM cteSettleTranDtlSumComm cstdsc
		LEFT JOIN cteChipTranOutComm cctoc
			ON cstdsc.wGuidSettle = cctoc.wGuid
		WHERE --cstdsc.wGuidSettle = '20151204231822610'
		cstdsc.wCommHKD <> wOutCommHKD
		or cstdsc.wCommCNY <> wOutCommCNY
		or cstdsc.wCommPHP <> wOutCommPHP
		or cstdsc.wCommAUD <> wOutCommAUD
	END
	ELSE
	BEGIN
		;WITH cteChipTranGUidList
		AS (
			SELECT ect.wGuid
			FROM dbo.eChipTran ect
			WHERE ect.wAgentCodeIn = @pAgentCodeIn
				AND ect.wGuid IS NOT NULL
			GROUP BY ect.wGuid
			),
		cteSettletranGuidlist
		AS (
			SELECT est.wGuidSettle
			FROM dbo.eSettleTran est
			WHERE est.wYearMth = @pYearMth
				AND est.wGuidSettle IS NOT NULL
				AND est.wSettleLineGrp = ''
			GROUP BY est.wGuidSettle
			),
		cteHumenActionList 
		AS (
		SELECT *
		FROM cteChipTranGUidList cctgl
		LEFT JOIN cteSettletranGuidlist csg
			ON cctgl.wGuid = csg.wGuidSettle
		--LEFT JOIN dbo.eChipTran ect ON cctgl.wGuid = cctgl.wGuid
		WHERE csg.wGuidSettle IS NULL
		)
		SELECT ma.wCName,
			ect.wGuid,
			ect.wDate,
			ect.wShift,
			ect.wCurDateTime,
			ect.wStoreType,
			ect.wTranType,
			CASE WHEN (ect.wTranType = 'CR') THEN N'提出' ELSE N'存入' END AS wTranTypeStr,
			ect.wCurrCode,
			ect.wCashChip,
			ect.wSysRemark,
			ect.wRemark
		FROM dbo.eChipTran ect
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ect.wAgentCodeIn
		WHERE ect.wGuid IN (SELECT cctgl.wGuid FROM cteHumenActionList cctgl) 
			AND ect.wAgentCodeIn = @pAgentCodeIn
		UNION ALL
		SELECT ma.wCName,
			ect.wGuid,
			ect.wDate,
			ect.wShift,
			ect.wCurDateTime,
			ect.wStoreType,
			ect.wTranType,
			CASE WHEN (ect.wTranType = 'CR') THEN N'提出' ELSE N'存入' END AS wTranTypeStr,
			ect.wCurrCode,
			ect.wCashChip,
			ect.wSysRemark,
			ect.wRemark
		FROM dbo.eChipTran ect
		LEFT JOIN dbo.mAgent ma ON ma.wAgentCodeIn = ect.wAgentCodeIn
		WHERE ect.wAgentCodeIn = @pAgentCodeIn
			AND ISNULL(ect.wGuid, '') = ''
		ORDER BY ect.wCurDateTime DESC 
	END
END


GO
