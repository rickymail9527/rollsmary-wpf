SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSettleTranDtl_Report] (
	/*
	版面: 糧單	
		exec [spq].[GetSettleTranDtl_Report] '201808', '1000010180','Y'
		exec [spq].[GetSettleTranDtl_Report] '201807', '3000013387'
		exec [spq].[GetSettleTranDtl_Report] '201601', '1000010180'
	*/
	@pYearMth VARCHAR(6),
	@pAgentCodeIn VARCHAR(14),
	@pTryRunMode VARCHAR(1) = 'N' --'Y' is use eSettleTranDtl_TryRun
	)
AS
BEGIN
	SET NOCOUNT ON

	/*
	DECLARE @sResult TABLE (
		wDataSource					VARCHAR(20),
		wLocationType				NVARCHAR(30),
		wLocationTypeEName			VARCHAR(30),
		wCurrCode					VARCHAR(3),
		wCommSettleCurrCode			VARCHAR(3),
		wFxRateDivide				NUMERIC(12,6),
		wLocationGrp				VARCHAR(15),
		wCompNo						INT,
		wCompCName					NVARCHAR(30),
		wCageCodeIn					VARCHAR(14),
		wCageCName					NVARCHAR(30),
		wAgentC_RollOrg				NUMERIC(18,4),
		wAgentC_RollOrgHKD			NUMERIC(18,4),
		wAgentS_RollOrg				NUMERIC(18,4),
		wAgentS_RollOrgHKD			NUMERIC(18,4),
		wAgentMI_RollOrg			NUMERIC(18,4),
		wAgentMI_RollOrgHKD			NUMERIC(18,4),
		wAgentTotIOU_RollOrg		NUMERIC(18,4),
		wAgentTotIOU_RollOrgHKD		NUMERIC(18,4),
		wAgentAll_RollOrg			NUMERIC(18,4),
		wAgentAll_RollOrgHKD		NUMERIC(18,4),
		wDnAgentAll_RollOrg			NUMERIC(18,4),
		wDnAgentAll_RollOrgHKD		NUMERIC(18,4),
		wAllAgent_RollOrg			NUMERIC(18,4),
		wAllAgent_RollOrgHKD		NUMERIC(18,4),

		wAgentC_CommOrg				NUMERIC(18,4),
		wAgentC_CommOrgHKD			NUMERIC(18,4),
		wAgentS_CommOrg				NUMERIC(18,4),
		wAgentS_CommOrgHKD			NUMERIC(18,4),
		wAgentMI_CommOrg			NUMERIC(18,4),
		wAgentMI_CommOrgHKD			NUMERIC(18,4),

		wAgentTotIOU_CommOrg		NUMERIC(18,4),
		wAgentTotIOU_CommOrgHKD		NUMERIC(18,4),

		wAgent_ExtraComm			NUMERIC(18,4),
		wAgent_ExtraCommHKD			NUMERIC(18,4),
		wAgent_HoldComm				NUMERIC(18,4),
		wAgent_HoldCommHKD			NUMERIC(18,4),

		wAgentAll_CommOrg			NUMERIC(18,4),
		wAgentAll_CommOrgHKD		NUMERIC(18,4),
		wDnAgentAll_CommOrg			NUMERIC(18,4),
		wDnAgentAll_CommOrgHKD		NUMERIC(18,4),
		wAllAgent_CommOrg			NUMERIC(18,4),
		wAllAgent_CommOrgHKD		NUMERIC(18,4),

		wAgentC_CommSettle			NUMERIC(18,4),
		wAgentC_CommSettleHKD		NUMERIC(18,4),
		wAgentS_CommSettle			NUMERIC(18,4),
		wAgentS_CommSettleHKD		NUMERIC(18,4),
		wAgentMI_CommSettle			NUMERIC(18,4),
		wAgentMI_CommSettleHKD		NUMERIC(18,4),
		wAgentTotIOU_CommSettle		NUMERIC(18,4),
		wAgentTotIOU_CommSettleHKD	NUMERIC(18,4),
		wAgentAll_CommSettle		NUMERIC(18,4),
		wAgentAll_CommSettleHKD		NUMERIC(18,4),

		wAgentAll_ExtraComm			NUMERIC(18,4),
		wAgentAll_ExtraCommHKD		NUMERIC(18,4),
		wAgentAll_ExtraCommBF		NUMERIC(18,4),
		wAgentAll_ExtraCommBFHKD	NUMERIC(18,4),
		wAgentAll_ExtraComm_CurHold			NUMERIC(18,4),
		wAgentAll_ExtraComm_CurHoldHKD		NUMERIC(18,4),
		wAgentAll_ExtraComm_CurExpire		NUMERIC(18,4),
		wAgentAll_ExtraComm_CurExpireHKD	NUMERIC(18,4),

		wDnAgentAll_CommSettle		NUMERIC(18,4),
		wDnAgentAll_CommSettleHKD	NUMERIC(18,4),
		wAllAgent_CommSettle		NUMERIC(18,4),
		wAllAgent_CommSettleHKD		NUMERIC(18,4)
	)
	SELECT * FROM @sResult sr RETURN;
	*/

	CREATE TABLE #sSettleTranDtl (
		RowID							BIGINT, 
		wAgentCodeIn					VARCHAR(14), 
		wDnAgentCodeIn					VARCHAR(14), 
		wCurrCode						VARCHAR(3), 
		wSettleCompNo					INT,
		wSettleCageCodeIn				VARCHAR(14), 
		wYearMth						VARCHAR(6), 
		wSettleLineGrp					NVARCHAR(10), 
		wTranType						CHAR(1), 
		wIsLocalCapital					VARCHAR(1), 
		wC_RollOrg						NUMERIC(18,4), 
		wS_RollOrg						NUMERIC(18,4), 
		wI_RollOrg						NUMERIC(18,4),
		wCI_RollOrg						NUMERIC(18,4), 
		wMI_RollOrg						NUMERIC(18,4), 
		
		wC_CommOrg						NUMERIC(18,4), 
		wS_CommOrg						NUMERIC(18,4), 
		wI_CommOrg						NUMERIC(18,4),
		wCI_CommOrg						NUMERIC(18,4),
		wMI_CommOrg						NUMERIC(18,4), 
		
		wS_CommOrgIOUSpecial			NUMERIC(18,4),  
		wI_CommOrgIOUSpecial			NUMERIC(18,4), 
		wCI_CommOrgIOUSpecial			NUMERIC(18,4), 
		
		wS_CommOrgHoldIOUSpecial		NUMERIC(18,4), 
		wI_CommOrgHoldIOUSpecial		NUMERIC(18,4), 
		wCI_CommOrgHoldIOUSpecial		NUMERIC(18,4),

		wS_CommOrgBFIOUSpecial			NUMERIC(18,4),
		wI_CommOrgBFIOUSpecial			NUMERIC(18,4),
		wCI_CommOrgBFIOUSpecial			NUMERIC(18,4),

		wS_CommOrgExpireIOUSpecial		NUMERIC(18,4),
		wI_CommOrgExpireIOUSpecial		NUMERIC(18,4),
		wCI_CommOrgExpireIOUSpecial		NUMERIC(18,4),
				
		wCommSettleCurrCode				VARCHAR(3), 
		wC_CommSettle					NUMERIC(18,4), 
		wS_CommSettle					NUMERIC(18,4), 
		wI_CommSettle					NUMERIC(18,4), 
		wCI_CommSettle					NUMERIC(18,4), 
		wMI_CommSettle					NUMERIC(18,4),
		wIsRewards						VARCHAR(1)	
	)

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
		AND NOT EXISTS (SELECT 1 FROM dbo.eMthEndFxRate AS m WHERE m.wCurrCode = emefr.wCurrCode AND wFxRateDaily = 1 AND wFxRateDivideDaily = 1) -- 5-6-2023 David
	GROUP BY emefr.wCurrCode

	---------------
	IF (@pTryRunMode = 'Y')
	BEGIN
		INSERT INTO #sSettleTranDtl
		(
		    RowID,
		    wAgentCodeIn,
		    wDnAgentCodeIn,
		    wCurrCode,
		    wSettleCompNo,
		    wSettleCageCodeIn,
		    wYearMth,
		    wSettleLineGrp,
		    wTranType,
		    wIsLocalCapital,
		    wC_RollOrg,
		    wS_RollOrg,
		    wI_RollOrg,
		    wCI_RollOrg,
		    wMI_RollOrg,
		    wC_CommOrg,
		    wS_CommOrg,
		    wI_CommOrg,
		    wCI_CommOrg,
		    wMI_CommOrg,
		    wS_CommOrgIOUSpecial,
		    wI_CommOrgIOUSpecial,
		    wCI_CommOrgIOUSpecial,
		    wS_CommOrgHoldIOUSpecial,
		    wI_CommOrgHoldIOUSpecial,
		    wCI_CommOrgHoldIOUSpecial,
			wS_CommOrgBFIOUSpecial,
			wI_CommOrgBFIOUSpecial,
			wCI_CommOrgBFIOUSpecial,
			wS_CommOrgExpireIOUSpecial,
			wI_CommOrgExpireIOUSpecial,
			wCI_CommOrgExpireIOUSpecial,
		    wCommSettleCurrCode,
		    wC_CommSettle,
		    wS_CommSettle,
		    wI_CommSettle,
		    wCI_CommSettle,
		    wMI_CommSettle,
		    wIsRewards
		)
		SELECT 
			RowID, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wSettleCompNo, wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, wIsLocalCapital,
			wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wMI_RollOrg,
			wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wMI_CommOrg, 
			wS_CommOrgIOUSpecial, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, 
			wS_CommOrgHoldIOUSpecial, wI_CommOrgHoldIOUSpecial, wCI_CommOrgHoldIOUSpecial, 
			wS_CommOrgBFIOUSpecial,
			wI_CommOrgBFIOUSpecial,
			wCI_CommOrgBFIOUSpecial,
			wS_CommOrgExpireIOUSpecial,
			wI_CommOrgExpireIOUSpecial,
			wCI_CommOrgExpireIOUSpecial,
			wCommSettleCurrCode, wC_CommSettle, wS_CommSettle, wI_CommSettle, wCI_CommSettle, wMI_CommSettle, wIsRewards
		FROM dbo.eSettleTranDtl_TryRun AS estd WITH (nolock)
		WHERE estd.wYearMth = @pYearMth
			AND estd.wSettleLineGrp = ''
			AND estd.wAgentCodeIn = @pAgentCodeIn
			AND estd.wTranType = 'D'
			AND estd.wIsRewards = 'N'

		UNION ALL

		SELECT 
			RowID, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wSettleCompNo, wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, wIsLocalCapital,
			wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wMI_RollOrg,
			wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wMI_CommOrg, 
			wS_CommOrgIOUSpecial, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, 
			wS_CommOrgHoldIOUSpecial, wI_CommOrgHoldIOUSpecial, wCI_CommOrgHoldIOUSpecial, 
			wS_CommOrgBFIOUSpecial,
			wI_CommOrgBFIOUSpecial,
			wCI_CommOrgBFIOUSpecial,
			wS_CommOrgExpireIOUSpecial,
			wI_CommOrgExpireIOUSpecial,
			wCI_CommOrgExpireIOUSpecial,
			wCommSettleCurrCode, wC_CommSettle, wS_CommSettle, wI_CommSettle, wCI_CommSettle, wMI_CommSettle, wIsRewards
		FROM arch.vwSettleTranDtl_TryRun AS vstd WITH (nolock)
		WHERE vstd.wYearMth = @pYearMth
			AND vstd.wSettleLineGrp = ''
			AND vstd.wAgentCodeIn = @pAgentCodeIn
			AND vstd.wTranType = 'D'
			AND vstd.wIsRewards = 'N'
		
	END
	ELSE
	BEGIN
		INSERT INTO #sSettleTranDtl
		(
		    RowID,
		    wAgentCodeIn,
		    wDnAgentCodeIn,
		    wCurrCode,
		    wSettleCompNo,
		    wSettleCageCodeIn,
		    wYearMth,
		    wSettleLineGrp,
		    wTranType,
		    wIsLocalCapital,
		    wC_RollOrg,
		    wS_RollOrg,
		    wI_RollOrg,
		    wCI_RollOrg,
		    wMI_RollOrg,
		    wC_CommOrg,
		    wS_CommOrg,
		    wI_CommOrg,
		    wCI_CommOrg,
		    wMI_CommOrg,
		    wS_CommOrgIOUSpecial,
		    wI_CommOrgIOUSpecial,
		    wCI_CommOrgIOUSpecial,
		    wS_CommOrgHoldIOUSpecial,
		    wI_CommOrgHoldIOUSpecial,
		    wCI_CommOrgHoldIOUSpecial,
			wS_CommOrgBFIOUSpecial,
			wI_CommOrgBFIOUSpecial,
			wCI_CommOrgBFIOUSpecial,
			wS_CommOrgExpireIOUSpecial,
			wI_CommOrgExpireIOUSpecial,
			wCI_CommOrgExpireIOUSpecial,
		    wCommSettleCurrCode,
		    wC_CommSettle,
		    wS_CommSettle,
		    wI_CommSettle,
		    wCI_CommSettle,
		    wMI_CommSettle,
		    wIsRewards
		)
		SELECT 
			RowID, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wSettleCompNo, wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, wIsLocalCapital,
			wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wMI_RollOrg,
			wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wMI_CommOrg, 
			wS_CommOrgIOUSpecial, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, 
			wS_CommOrgHoldIOUSpecial, wI_CommOrgHoldIOUSpecial, wCI_CommOrgHoldIOUSpecial, 
			wS_CommOrgBFIOUSpecial,
			wI_CommOrgBFIOUSpecial,
			wCI_CommOrgBFIOUSpecial,
			wS_CommOrgExpireIOUSpecial,
			wI_CommOrgExpireIOUSpecial,
			wCI_CommOrgExpireIOUSpecial,
			wCommSettleCurrCode, wC_CommSettle, wS_CommSettle, wI_CommSettle, wCI_CommSettle, wMI_CommSettle, wIsRewards
		FROM dbo.eSettleTranDtl AS estd WITH (nolock)
		WHERE estd.wYearMth = @pYearMth
			AND estd.wSettleLineGrp = ''
			AND estd.wAgentCodeIn = @pAgentCodeIn
			AND estd.wTranType = 'D'
			AND estd.wIsRewards = 'N'

		UNION ALL
		SELECT 
			RowID, wAgentCodeIn, wDnAgentCodeIn, wCurrCode, wSettleCompNo, wSettleCageCodeIn, wYearMth, wSettleLineGrp, wTranType, wIsLocalCapital,
			wC_RollOrg, wS_RollOrg, wI_RollOrg, wCI_RollOrg, wMI_RollOrg,
			wC_CommOrg, wS_CommOrg, wI_CommOrg, wCI_CommOrg, wMI_CommOrg, 
			wS_CommOrgIOUSpecial, wI_CommOrgIOUSpecial, wCI_CommOrgIOUSpecial, 
			wS_CommOrgHoldIOUSpecial, wI_CommOrgHoldIOUSpecial, wCI_CommOrgHoldIOUSpecial, 
		   	wS_CommOrgBFIOUSpecial,
			wI_CommOrgBFIOUSpecial,
			wCI_CommOrgBFIOUSpecial,
			wS_CommOrgExpireIOUSpecial,
			wI_CommOrgExpireIOUSpecial,
			wCI_CommOrgExpireIOUSpecial,
			wCommSettleCurrCode, wC_CommSettle, wS_CommSettle, wI_CommSettle, wCI_CommSettle, wMI_CommSettle, wIsRewards
		FROM arch.vwSettleTranDtl AS vstd WITH (nolock)
		WHERE vstd.wYearMth = @pYearMth
			AND vstd.wSettleLineGrp = ''
			AND vstd.wAgentCodeIn = @pAgentCodeIn
			AND vstd.wTranType = 'D'
			AND vstd.wIsRewards = 'N'
		
		
	END

	SELECT 
		(CASE WHEN mc.wLocationGrp = 'mac01' THEN 'LOCAL' ELSE 'FOREIGN' END) AS wDataSource,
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
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wMI_RollOrg ELSE 0 END) AS wAgentMI_RollOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wMI_RollOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_RollOrgHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_RollOrg + estdtr.wCI_RollOrg ELSE 0 END) AS wAgentTotIOU_RollOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_RollOrg + estdtr.wCI_RollOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_RollOrgHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + estdtr.wMI_RollOrg ELSE 0 END) AS wAgentAll_RollOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + estdtr.wMI_RollOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_RollOrgHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + estdtr.wMI_RollOrg ELSE 0 END) AS wDnAgentAll_RollOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + estdtr.wMI_RollOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_RollOrgHKD,
		SUM(estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + estdtr.wMI_RollOrg) AS wAllAgent_RollOrg,
		SUM((estdtr.wC_RollOrg + estdtr.wS_RollOrg + estdtr.wI_RollOrg + estdtr.wCI_RollOrg + estdtr.wMI_RollOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_RollOrgHKD,

		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg ELSE 0 END) AS wAgentC_CommOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentC_CommOrgHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wS_CommOrg - wS_CommOrgIOUSpecial - wS_CommOrgHoldIOUSpecial) ELSE 0 END) AS wAgentS_CommOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wS_CommOrg - wS_CommOrgIOUSpecial - wS_CommOrgHoldIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentS_CommOrgHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wMI_CommOrg ELSE 0 END) AS wAgentMI_CommOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wMI_CommOrg / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentMI_CommOrgHKD,			
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrg - estdtr.wI_CommOrgIOUSpecial - estdtr.wI_CommOrgHoldIOUSpecial) + (estdtr.wCI_CommOrg - estdtr.wCI_CommOrgIOUSpecial - estdtr.wCI_CommOrgHoldIOUSpecial) ELSE 0 END) AS wAgentTotIOU_CommOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN ((estdtr.wI_CommOrg - estdtr.wI_CommOrgIOUSpecial - estdtr.wI_CommOrgHoldIOUSpecial ) + (estdtr.wCI_CommOrg - estdtr.wCI_CommOrgIOUSpecial - estdtr.wCI_CommOrgHoldIOUSpecial)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_CommOrgHKD,
			
		-- 特批佣金差額 Part 3, 4 ------------------------------------------------------------------------------------------------------		
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrgIOUSpecial + estdtr.wCI_CommOrgIOUSpecial + estdtr.wS_CommOrgIOUSpecial) ELSE 0 END) AS wAgent_ExtraComm,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrgIOUSpecial + estdtr.wCI_CommOrgIOUSpecial + estdtr.wS_CommOrgIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgent_ExtraCommHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrgHoldIOUSpecial + estdtr.wCI_CommOrgHoldIOUSpecial + wS_CommOrgHoldIOUSpecial) ELSE 0 END) AS wAgent_HoldComm,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommOrgHoldIOUSpecial + estdtr.wCI_CommOrgHoldIOUSpecial + wS_CommOrgHoldIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgent_HoldCommHKD,
		---------------------------------------------------------------------------------------------------------------------------

		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + estdtr.wMI_CommOrg ELSE 0 END) AS wAgentAll_CommOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + estdtr.wMI_CommOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wAgentAll_CommOrgHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + estdtr.wMI_CommOrg ELSE 0 END) AS wDnAgentAll_CommOrg,
		SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommOrg + estdtr.wS_CommOrg + estdtr.wI_CommOrg + estdtr.wCI_CommOrg + estdtr.wMI_CommOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_CommOrgHKD,
		SUM(estdtr.wC_CommOrg + (estdtr.wS_CommOrg - wS_CommOrgHoldIOUSpecial) + (estdtr.wI_CommOrg - estdtr.wI_CommOrgHoldIOUSpecial) + (estdtr.wCI_CommOrg - estdtr.wCI_CommOrgHoldIOUSpecial) + estdtr.wMI_CommOrg) AS wAllAgent_CommOrg,
		SUM((estdtr.wC_CommOrg + (estdtr.wS_CommOrg - wS_CommOrgHoldIOUSpecial) + (estdtr.wI_CommOrg - estdtr.wI_CommOrgHoldIOUSpecial) + (estdtr.wCI_CommOrg - estdtr.wCI_CommOrgHoldIOUSpecial) + estdtr.wMI_CommOrg) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAllAgent_CommOrgHKD,


		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle ELSE 0 END) AS wAgentC_CommSettle,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END) ELSE 0 END) AS wAgentC_CommSettleHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommSettle ELSE 0 END) AS wAgentS_CommSettle,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wS_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END) ELSE 0 END) AS wAgentS_CommSettleHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wMI_CommSettle ELSE 0 END) AS wAgentMI_CommSettle,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wMI_CommSettle / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END) ELSE 0 END) AS wAgentMI_CommSettleHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wI_CommSettle + estdtr.wCI_CommSettle ELSE 0 END) AS wAgentTotIOU_CommSettle,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wI_CommSettle + estdtr.wCI_CommSettle) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END) ELSE 0 END) AS wAgentTotIOU_CommSettleHKD,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + estdtr.wMI_CommSettle - (estdtr.wS_CommOrgIOUSpecial + estdtr.wI_CommOrgIOUSpecial + estdtr.wCI_CommOrgIOUSpecial) ELSE 0 END) AS wAgentAll_CommSettle,
		SUM(CASE WHEN estdtr.wAgentCodeIn = estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + estdtr.wMI_CommSettle - (estdtr.wS_CommOrgIOUSpecial + estdtr.wI_CommOrgIOUSpecial + estdtr.wCI_CommOrgIOUSpecial)) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END) ELSE 0 END) AS wAgentAll_CommSettleHKD,
	
		-- 特批佣金差額 Part 2 ------------------------------------------------------------------------------------------------------			
		SUM((estdtr.wI_CommOrgIOUSpecial + estdtr.wCI_CommOrgIOUSpecial + estdtr.wS_CommOrgIOUSpecial)) AS wAgentAll_ExtraComm, -- 本月應得
		SUM((estdtr.wI_CommOrgIOUSpecial + estdtr.wCI_CommOrgIOUSpecial + estdtr.wS_CommOrgIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END)) AS wAgentAll_ExtraCommHKD,
		--2018-10-23 OP#22639 Feature 優化糧單特批佣金顯示
		--"保留特批佣金差額" 分拆為"本月保留" & "本月扣減" 
		--2018-10-25 OP#22639 加上"上月所得" [w?_CommOrgBFIOUSpecial] 
		SUM((estdtr.wI_CommOrgBFIOUSpecial + estdtr.wCI_CommOrgBFIOUSpecial + estdtr.wS_CommOrgBFIOUSpecial)) AS wAgentAll_ExtraCommBF, -- 上月所得
		SUM((estdtr.wI_CommOrgBFIOUSpecial + estdtr.wCI_CommOrgBFIOUSpecial + estdtr.wS_CommOrgBFIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END)) AS wAgentAll_ExtraCommBFHKD,

		SUM((estdtr.wI_CommOrgHoldIOUSpecial + estdtr.wCI_CommOrgHoldIOUSpecial + wS_CommOrgHoldIOUSpecial)) AS wAgentAll_ExtraComm_CurHold,--本月保留
		SUM((estdtr.wI_CommOrgHoldIOUSpecial + estdtr.wCI_CommOrgHoldIOUSpecial + wS_CommOrgHoldIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAgentAll_ExtraComm_CurHoldHKD,
		SUM((estdtr.wI_CommOrgExpireIOUSpecial + estdtr.wCI_CommOrgExpireIOUSpecial + wS_CommOrgExpireIOUSpecial))  AS wAgentAll_ExtraComm_CurExpire, --本月扣減
		SUM((estdtr.wI_CommOrgExpireIOUSpecial + estdtr.wCI_CommOrgExpireIOUSpecial + wS_CommOrgExpireIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAgentAll_ExtraComm_CurExpireHKD,

		--以下兩Rows為未修改之前的
		--SUM((estdtr.wI_CommOrgHoldIOUSpecial + estdtr.wCI_CommOrgHoldIOUSpecial + wS_CommOrgHoldIOUSpecial)) AS wAgentAll_HoldComm,
		--SUM((estdtr.wI_CommOrgHoldIOUSpecial + estdtr.wCI_CommOrgHoldIOUSpecial + wS_CommOrgHoldIOUSpecial) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr.wFxRateDivideDaily ELSE smefr.wFxRateDivide END)) AS wAgentAll_HoldCommHKD,
		
		-------------------------------------------------------------------------------------------------------------------------------------


		SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + estdtr.wMI_CommSettle ELSE 0 END) AS wDnAgentAll_CommSettle,
		SUM(CASE WHEN estdtr.wAgentCodeIn <> estdtr.wDnAgentCodeIn THEN (estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + estdtr.wMI_CommSettle) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END) ELSE 0 END) AS wDnAgentAll_CommSettleHKD,
		SUM(estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + estdtr.wMI_CommSettle) AS wAllAgent_CommSettle,
		SUM((estdtr.wC_CommSettle + estdtr.wS_CommSettle + estdtr.wI_CommSettle + estdtr.wCI_CommSettle + estdtr.wMI_CommSettle) / (CASE WHEN ((mc.wLocationGrp = 'aust01'OR mc.wLocationGrp = 'kor01') AND estdtr.wIsLocalCapital = 'Y') THEN smefr2.wFxRateDivideDaily ELSE smefr2.wFxRateDivide END)) AS wAllAgent_CommSettleHKD
	FROM @sCurrCodeDefault sccd 
	LEFT JOIN #sSettleTranDtl estdtr
		ON sccd.wCurrCode = estdtr.wCurrCode
	LEFT JOIN dbo.mCompany mc
		ON estdtr.wSettleCompNo = mc.wCompNo
	LEFT JOIN dbo.mCage cg
		ON estdtr.wSettleCageCodeIn = cg.wCageCodeIn
	LEFT JOIN @sMthEndFxRate smefr
		ON sccd.wCurrCode = smefr.wCurrCode AND smefr.wToCurrCode = 'HKD'
	LEFT JOIN @sMthEndFxRate smefr2
		ON estdtr.wCommSettleCurrCode = smefr2.wCurrCode AND smefr2.wToCurrCode = 'HKD'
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

	IF OBJECT_ID('tempdb..#sSettleTranDtl') IS NOT NULL
		DROP TABLE #sSettleTranDtl
END
GO
