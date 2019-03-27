SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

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
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'USD' )
	INSERT INTO @sCurrCodeDefault ( wCurrCode ) VALUES  ( 'TWD' )
	---------------
	DECLARE @sMthEndFxRate TABLE (
		wCurrCode VARCHAR(3),
		wToCurrCode VARCHAR(3),
		wFxRate NUMERIC(12,6),
		wFxRateDivide NUMERIC(12,6),
		wFxRateDaily NUMERIC(12,6),
		wFxRateDivideDaily NUMERIC(12,6)
	);

	WITH cteAllMthEndFxRate AS (
	   SELECT
		  emefr.wCurrCode,
		  emefr.wToCurrCode,
		  emefr.wFxRate,
		  emefr.wFxRateDivide,
		  emefr.wFxRateDaily,
		  emefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp,
		  wType
	   FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT
		  vmefr.wCurrCode,
		  vmefr.wToCurrCode,
		  vmefr.wFxRate,
		  vmefr.wFxRateDivide,
		  vmefr.wFxRateDaily,
		  vmefr.wFxRateDivideDaily,
		  wYearMth,
		  wLineGrp,
		  wType
	   FROM arch.vwMthEndFxRate AS vmefr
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
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE';
		
     WITH cteAllMthEndFxRate AS (
	   SELECT wCurrCode, wYearMth, wLineGrp, wType FROM dbo.eMthEndFxRate AS emefr
	   UNION ALL
	   SELECT wCurrCode, wYearMth, wLineGrp, wType FROM arch.vwMthEndFxRate AS vmefr
     )
	INSERT INTO @sMthEndFxRate
	        ( wCurrCode ,
	          wToCurrCode ,
	          wFxRate ,
	          wFxRateDivide ,
	          wFxRateDaily ,
	          wFxRateDivideDaily
	        )
	SELECT emefr.wCurrCode ,emefr.wCurrCode ,1,1,1,1
	FROM cteAllMthEndFxRate emefr
	WHERE emefr.wYearMth = @pYearMth
		AND emefr.wLineGrp = ''
		AND emefr.wType = 'MTH_END_SETTLE'
	GROUP BY emefr.wCurrCode

	---------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		;WITH cteAllSettleTranDtl_TryRun AS (
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wS_RollOrg, wCI_RollOrg, wMI_RollOrg, wI_RollOrg,
			wC_CommOrg, wS_CommOrg, wMI_CommOrg, wI_CommOrg, wCI_CommOrg, wIsLocalCapital, wCurrCode, wSettleCompNo,
			wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, estd.wIsRewards, estd.wCommSettleCurrCode, estd.wC_CommSettle, estd.wS_CommSettle, estd.wI_CommSettle, estd.wCI_CommSettle, estd.wMI_CommSettle
			FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wS_RollOrg, wCI_RollOrg, wMI_RollOrg, wI_RollOrg,
			wC_CommOrg, wS_CommOrg, wMI_CommOrg, wI_CommOrg, wCI_CommOrg, wIsLocalCapital, wCurrCode, wSettleCompNo,
			wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, vstd.wIsRewards, vstd.wCommSettleCurrCode, vstd.wC_CommSettle, vstd.wS_CommSettle, vstd.wI_CommSettle, vstd.wCI_CommSettle, vstd.wMI_CommSettle
			FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
		)
		SELECT (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END) AS wDataSource,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END) AS wLocationType,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END) AS wLocationTypeEName,
			sccd.wCurrCode,
			estdtr.wCommSettleCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCompNo,
			mc.wCName AS wCompCName,
			cg.wCageCodeIn,
			cg.wCName AS wCageCName,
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
			SUM((estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_CommOrgHKD,


			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle ELSE 0 END) AS wAgentC_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommSettle ELSE 0 END) AS wAgentS_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommSettle,0) ELSE 0 END) AS wAgentMI_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommSettle,0) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_CommSettle + estdtr.wCI_CommSettle ELSE 0 END) AS wAgentTotIOU_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommSettle + estdtr.wCI_CommSettle) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0) ELSE 0 END) AS wAgentAll_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0) ELSE 0 END) AS wDnAgentAll_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_CommSettleHKD,
			SUM(estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) AS wAllAgent_CommSettle,
			SUM((estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_CommSettleHKD
		FROM @sCurrCodeDefault sccd 
		LEFT JOIN cteAllSettleTranDtl_TryRun estdtr
			ON sccd.wCurrCode = estdtr.wCurrCode
		LEFT JOIN dbo.mCompany mc
			ON estdtr.wSettleCompNo = mc.wCompNo
		LEFT JOIN dbo.mCage cg
			ON estdtr.wSettleCageCodeIn = cg.wCageCodeIn
		LEFT JOIN @sMthEndFxRate smefr
			ON sccd.wCurrCode = smefr.wCurrCode AND smefr.wToCurrCode = 'HKD'
		WHERE estdtr.wYearMth = @pYearMth
			AND estdtr.wSettleLineGrp = ''
			AND estdtr.wAgentCodeIn = @pAgentCodeIn
			AND estdtr.wTranType = 'D'
			AND estdtr.wIsRewards = 'N'
		GROUP BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			estdtr.wCommSettleCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCName,
			mc.wCompNo,
			cg.wCName,
			cg.wCageCodeIn
		ORDER BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			mc.wLocationGrp,
			mc.wCName,
			cg.wCName
	END
	ELSE
	BEGIN
		;WITH cteAllSettleTranDtl AS (
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wS_RollOrg, wCI_RollOrg, wMI_RollOrg, wI_RollOrg,
			wC_CommOrg, wS_CommOrg, wMI_CommOrg, wI_CommOrg, wCI_CommOrg, wIsLocalCapital, wCurrCode, wSettleCompNo,
			wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, estd.wIsRewards, estd.wCommSettleCurrCode, estd.wC_CommSettle, estd.wS_CommSettle, estd.wI_CommSettle, estd.wCI_CommSettle, estd.wMI_CommSettle
			FROM dbo.eSettleTranDtl AS estd WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wDnAgentCodeIn, wC_RollOrg, wS_RollOrg, wCI_RollOrg, wMI_RollOrg, wI_RollOrg,
			wC_CommOrg, wS_CommOrg, wMI_CommOrg, wI_CommOrg, wCI_CommOrg, wIsLocalCapital, wCurrCode, wSettleCompNo,
			wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, wIsRewards, vstd.wCommSettleCurrCode, vstd.wC_CommSettle, vstd.wS_CommSettle, vstd.wI_CommSettle, vstd.wCI_CommSettle, vstd.wMI_CommSettle
			FROM arch.vwSettleTranDtl AS vstd WITH (nolock)
		)
		SELECT (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END) AS wDataSource,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END) AS wLocationType,
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END) AS wLocationTypeEName,
			sccd.wCurrCode,
			estdtr.wCommSettleCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCompNo,
			mc.wCName AS wCompCName,
			cg.wCageCodeIn,
			cg.wCName AS wCageCName,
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
			SUM((estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + ISNULL(estdtr.wMI_CommOrg,0)) / smefr.wFxRateDivide) AS wAllAgent_CommOrgHKD,


			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle ELSE 0 END) AS wAgentC_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommSettle ELSE 0 END) AS wAgentS_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommSettle,0) ELSE 0 END) AS wAgentMI_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ISNULL(estdtr.wMI_CommSettle,0) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_CommSettle + estdtr.wCI_CommSettle ELSE 0 END) AS wAgentTotIOU_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommSettle + estdtr.wCI_CommSettle) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0) ELSE 0 END) AS wAgentAll_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_CommSettleHKD,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0) ELSE 0 END) AS wDnAgentAll_CommSettle,
			SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_CommSettleHKD,
			SUM(estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) AS wAllAgent_CommSettle,
			SUM((estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + ISNULL(estdtr.wMI_CommSettle,0)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_CommSettleHKD
		FROM @sCurrCodeDefault sccd 
		LEFT JOIN cteAllSettleTranDtl estdtr
			ON sccd.wCurrCode = estdtr.wCurrCode
		LEFT JOIN dbo.mCompany mc
			ON estdtr.wSettleCompNo = mc.wCompNo
		LEFT JOIN dbo.mCage cg
			ON estdtr.wSettleCageCodeIn = cg.wCageCodeIn
		LEFT JOIN @sMthEndFxRate smefr
			ON sccd.wCurrCode = smefr.wCurrCode AND smefr.wToCurrCode = 'HKD'
		WHERE estdtr.wYearMth = @pYearMth
			AND estdtr.wSettleLineGrp = ''
			AND estdtr.wAgentCodeIn = @pAgentCodeIn
			AND estdtr.wTranType = 'D'
			AND estdtr.wIsRewards = 'N'
		GROUP BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			estdtr.wCommSettleCurrCode,
			smefr.wFxRateDivide,
			mc.wLocationGrp,
			mc.wCName,
			mc.wCompNo,
			cg.wCageCodeIn,
			cg.wCName
		ORDER BY (CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'澳門' ELSE N'海外' END),
			(CASE WHEN mc.wLocationGrp = 'mac01' THEN N'Macau' ELSE N'Overseas' END),
			sccd.wCurrCode,
			mc.wLocationGrp,
			mc.wCName,
			cg.wCName
	END

END
GO
