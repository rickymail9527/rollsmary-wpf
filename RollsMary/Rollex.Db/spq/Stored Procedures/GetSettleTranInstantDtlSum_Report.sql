
CREATE PROCEDURE [spq].[GetSettleTranInstantDtlSum_Report] (
	/*	
		exec [spq].[GetSettleTranInstantDtlSum_Report] '201601', '1000010180'
		exec [spq].[GetSettleTranInstantDtlSum_Report] '201601', '3000013387'
		exec [spq].[GetSettleTranInstantDtlSum_Report] '201601', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14)
	)
AS
BEGIN
	SET NOCOUNT ON

	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12, 6),
		wFxRateDivide NUMERIC(12, 6),
		wFxRateDaily NUMERIC(12, 6),
		wFxRateDivideDaily NUMERIC(12, 6)
		)

	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wToCurrCode,
		emefr.wFxRate,
		emefr.wFxRateDivide,
		emefr.wFxRateDaily,
		emefr.wFxRateDivideDaily
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'INSTANT_SETTLE'

	INSERT INTO @sMthEndFxRate (
		wCurrCode,
		wToCurrCode,
		wFxRate,
		wFxRateDivide,
		wFxRateDaily,
		wFxRateDivideDaily
		)
	SELECT emefr.wCurrCode,
		emefr.wCurrCode,
		1,
		1,
		1,
		1
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'INSTANT_SETTLE'
	GROUP BY emefr.wCurrCode

	---------------
	SELECT estids.wAgentCodeIn,
		estids.wCurrCode,
		smefr.wFxRateDivide,
		estids.wSettleCompNo,
		mc.wCName AS wCompCName,
		SUM(CASE WHEN (estids.wRollType = 'C') THEN estids.wRolling ELSE 0 END) AS wAgentC_RollOrg,
		SUM(CASE WHEN (estids.wRollType = 'C') THEN (estids.wRolling / smefr.wFxRateDivide) ELSE 0 END) AS wAgentC_RollOrgHKD,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN estids.wRolling ELSE 0 END) AS wAgentMI_RollOrg,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN (estids.wRolling / smefr.wFxRateDivide) ELSE 0 END) AS wAgentMI_RollOrgHKD,
		SUM(estids.wRolling) AS wAllAgent_RollOrg,
		SUM((estids.wRolling / smefr.wFxRateDivide)) AS wAllAgent_RollOrgHKD,

		SUM(CASE WHEN (estids.wRollType = 'C') THEN (estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) ELSE 0 END) AS wAgentC_CommOrg,
		SUM(CASE WHEN (estids.wRollType = 'C') THEN ((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) / smefr.wFxRateDivide) ELSE 0 END) AS wAgentC_CommOrgHKD,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN (estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) ELSE 0 END) AS wAgentMI_CommOrg,
		SUM(CASE WHEN (estids.wRollType = 'MI') THEN ((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) / smefr.wFxRateDivide) ELSE 0 END) AS wAgentMI_CommOrgHKD,
		SUM((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct)) AS wAllAgent_CommOrg,
		SUM((estids.wComm + estids.wExpDeduct + estids.wBFExpDeduct) / smefr.wFxRateDivide) AS wAllAgent_CommOrgHKD
	FROM dbo.eSettleTranInstant esti
	INNER JOIN dbo.eSettleTranInstantDtlSum estids
		ON estids.wAgentCodeIn = esti.wAgentCodeIn
			AND estids.wSettleTranNo = esti.wSettleTranNo
	LEFT JOIN dbo.mCompany mc
		ON estids.wSettleCompNo = mc.wCompNo
	LEFT JOIN @sMthEndFxRate smefr
		ON estids.wCurrCode = smefr.wCurrCode
			AND smefr.wToCurrCode = 'HKD'
	WHERE esti.wType = 'NORMAL'
		AND estids.wTranType = 'D'
		AND esti.wYearMth = @pYearMth
		AND esti.wAgentCodeIn = @pAgentCodeIn
	GROUP BY estids.wAgentCodeIn,
		estids.wCurrCode,
		smefr.wFxRateDivide,
		estids.wSettleCompNo,
		mc.wCompNo,
		mc.wCName
	ORDER BY estids.wCurrCode,
		mc.wCompNo
END