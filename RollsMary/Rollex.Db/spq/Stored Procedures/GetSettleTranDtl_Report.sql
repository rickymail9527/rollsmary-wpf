
CREATE PROCEDURE [spq].[GetSettleTranDtl_Report] (
	/*	
		exec [spq].[GetSettleTranDtl_Report] '201601', '1000010180'
		exec [spq].[GetSettleTranDtl_Report] '201601', '3000013387'
		exec [spq].[GetSettleTranDtl_Report] '201601', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	---------------
	DECLARE @sCurrCodeDefault TABLE (
		wCurrCode VARCHAR(3)
	)
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'HKD' )
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'CNY' )
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'PHP' )
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'AUD' )
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'KRW' )
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateDivide NUMERIC(12,6),
		wFxRateDaily NUMERIC(12,6),
		wFxRateDivideDaily NUMERIC(12,6)
	)
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,
	       emefr.wToCurrCode ,
	       emefr.wFxRate ,
	       emefr.wFxRateDivide ,
	       emefr.wFxRateDaily ,
	       emefr.wFxRateDivideDaily
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
		
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,emefr.wCurrCode ,1,1,1,1
	FROM dbo.eMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
	GROUP BY emefr.wCurrCode

	---------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		SELECT (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END) AS wDataSource,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END) AS wLocationType,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END) AS wLocationTypeEName,
			sccd.wCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCompNo,
			mc.wCName AS wCompCName,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg ELSE 0 END) AS wAgentC_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_RollOrg ELSE 0 END) AS wAgentS_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_RollOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_RollOrg,0) ELSE 0 END) AS wAgentMI_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_RollOrg,0) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_RollOrg + estdtr.wCI_RollOrg ELSE 0 END) AS wAgentTotIOU_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_RollOrg + estdtr.wCI_RollOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0) ELSE 0 END) AS wAgentAll_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0) ELSE 0 END) AS wDnAgentAll_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_RollOrgHKD,
			SUM(estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) AS wAllAgent_RollOrg,
			SUM((estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_RollOrgHKD,

			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg ELSE 0 END) AS wAgentC_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommOrg ELSE 0 END) AS wAgentS_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommOrg,0) ELSE 0 END) AS wAgentMI_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommOrg,0) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_CommOrg + estdtr.wCI_CommOrg ELSE 0 END) AS wAgentTotIOU_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrg + estdtr.wCI_CommOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0) ELSE 0 END) AS wAgentAll_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0) ELSE 0 END) AS wDnAgentAll_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_CommOrgHKD,
			SUM(estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) AS wAllAgent_CommOrg,
			SUM((estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_CommOrgHKD
		FROM @sCurrCodeDefault sccd 
		LEFT JOIN dbo.eSettleTranDtl_TryRun estdtr
			ON sccd.wCurrCode = estdtr.wCurrCode
		LEFT JOIN dbo.mCompany mc
			ON estdtr.wSettleCompNo = mc.wCompNo
		LEFT JOIN @sMthEndFxRate smefr
			ON sccd.wCurrCode = smefr.wCurrCode AND smefr.wToCurrCode = 'HKD'
		WHERE estdtr.wYearMth = @pYearMth
			AND estdtr.wSettleLineGrp = ''
			AND estdtr.wAgentCodeIn = @pAgentCodeIn
			AND estdtr.wTranType = 'D'
		GROUP BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCName,
			mc.wCompNo
		ORDER BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			mc.wLocationGrp,
			mc.wCName
	END
	ELSE
	BEGIN
		SELECT (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END) AS wDataSource,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END) AS wLocationType,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END) AS wLocationTypeEName,
			sccd.wCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCompNo,
			mc.wCName AS wCompCName,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg ELSE 0 END) AS wAgentC_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_RollOrg ELSE 0 END) AS wAgentS_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_RollOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_RollOrg,0) ELSE 0 END) AS wAgentMI_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_RollOrg,0) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_RollOrg + estdtr.wCI_RollOrg ELSE 0 END) AS wAgentTotIOU_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_RollOrg + estdtr.wCI_RollOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0) ELSE 0 END) AS wAgentAll_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_RollOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0) ELSE 0 END) AS wDnAgentAll_RollOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_RollOrgHKD,
			SUM(estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) AS wAllAgent_RollOrg,
			SUM((estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + ISNULL(estdtr.wMI_RollOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_RollOrgHKD,

			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg ELSE 0 END) AS wAgentC_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommOrg ELSE 0 END) AS wAgentS_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommOrg,0) ELSE 0 END) AS wAgentMI_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommOrg,0) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_CommOrg + estdtr.wCI_CommOrg ELSE 0 END) AS wAgentTotIOU_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrg + estdtr.wCI_CommOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0) ELSE 0 END) AS wAgentAll_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_CommOrgHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0) ELSE 0 END) AS wDnAgentAll_CommOrg,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_CommOrgHKD,
			SUM(estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) AS wAllAgent_CommOrg,
			SUM((estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / smefr.wFxRateDivide) AS wAllAgent_CommOrgHKD
		FROM @sCurrCodeDefault sccd 
		LEFT JOIN dbo.eSettleTranDtl estdtr
			ON sccd.wCurrCode = estdtr.wCurrCode
		LEFT JOIN dbo.mCompany mc
			ON estdtr.wSettleCompNo = mc.wCompNo
		LEFT JOIN @sMthEndFxRate smefr
			ON sccd.wCurrCode = smefr.wCurrCode AND smefr.wToCurrCode = 'HKD'
		WHERE estdtr.wYearMth = @pYearMth
			AND estdtr.wSettleLineGrp = ''
			AND estdtr.wAgentCodeIn = @pAgentCodeIn
			AND estdtr.wTranType = 'D'
		GROUP BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCName,
			mc.wCompNo
		ORDER BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			mc.wLocationGrp,
			mc.wCName
	END

END