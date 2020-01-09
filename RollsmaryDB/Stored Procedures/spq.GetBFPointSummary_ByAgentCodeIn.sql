SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBFPointSummary_ByAgentCodeIn] (
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pMonth VARCHAR(2)
	/*
		exec [spq].[GetBFPointSummary_ByAgentCodeIn] '1000010378', '2015', '10'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	DECLARE @sHasMthEndCount INT

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheSettleTran VARCHAR(1),
			@sUseArcheSettleTranPointSum_TryRun VARCHAR(1);

	SET @sTable = 'eSettleTran';
	SET @sDateTime = CONCAT(@pYear, @pMonth, '01') ;
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTran OUTPUT; 	

	SET @sTable = 'eSettleTranPointSum_TryRun';	
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheSettleTranPointSum_TryRun OUTPUT; 


	;WITH cteAllSettleTran AS (
	   SELECT wYearMth, wSettleLineGrp, wStatus FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT wYearMth, wSettleLineGrp, wStatus FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
     )
	SELECT TOP 1 @sHasMthEndCount = COUNT(1)
	FROM cteAllSettleTran est
	WHERE est.wYearMth = @pYear + @pMonth
		AND est.wSettleLineGrp = ''
		AND est.wStatus <> 'X'

	IF (@sHasMthEndCount > 0)
	BEGIN 
		-- BF Settle
		;WITH cteAllBFTran AS
	     (
		  SELECT RowID, wPeriodCodeIn_Process, wActionType, wItemGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wExpirePeriod, wStatus,
		  wLastSettleDate, wCurrCode, wInAmt, wPointType, wPeriodCodeIn, wSettleTranNo
		  FROM dbo.eBFTran AS ebt WITH (nolock)
		  UNION ALL
		  SELECT RowID, wPeriodCodeIn_Process, wActionType, wItemGrp, wCompNo, wCageCodeIn, wAgentCodeIn, wExpirePeriod, wStatus,
		  wLastSettleDate, wCurrCode, wInAmt, wPointType, wPeriodCodeIn, wSettleTranNo 
		  FROM arch.vwBFTran AS vbt WITH (nolock)
	     ),
		cteAllBFTranSettle AS (
		  SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM dbo.eBFTranSettle AS ebts WITH (nolock)
		  UNION ALL
		  SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM arch.vwBFTranSettle AS vbts WITH (nolock)
		),
		cteAllSettleTran AS (
		  SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM dbo.eSettleTran AS est WITH (nolock)
		  UNION ALL
		  SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM arch.vwSettleTran AS vst WITH (nolock) WHERE @sUseArcheSettleTran = 'Y'
	     ),
		cteBFPointSettle
		AS (
			SELECT ebts.wBFRID,
				SUM(ebts.wAmount) AS wTotSetAmt
			FROM cteAllBFTranSettle ebts
			INNER JOIN cteAllBFTran ebt
				ON ebt.RowID = ebts.wSettleRID
			INNER JOIN mSettlePeriod p
				ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
			WHERE ebt.wActionType = 'ADJ'
				AND ebt.wItemGrp = 'DRINK'
				AND p.wYear + p.wMonth <= @pYear + @pMonth
				AND ebts.wBFRID IN (
					SELECT ebt.RowID
					FROM cteAllBFTran ebt
					INNER JOIN mSettlePeriod p
						ON p.wPeriodCodeIn = ebt.wPeriodCodeIn_Process
					INNER JOIN dbo.mSettlePeriod msp3
						ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn
							AND msp3.wYear + msp3.wMonth = @pYear + @pMonth
					WHERE ebt.wItemGrp = 'DRINK'
						AND ebt.wActionType = ''
						AND ebt.wAgentCodeIn = @pAgentCodeIn
						AND ebt.wExpirePeriod >= @pYear + @pMonth
						AND p.wYear + p.wMonth <= @pYear + @pMonth
						AND (
							ebt.wStatus = 'O'
							OR ebt.wLastSettleDate IS NULL
							OR (
								ebt.wStatus = 'C'
								AND ebt.wLastSettleDate > msp3.wEndDate
								)
							)
					)
			GROUP BY ebts.wBFRID
			)
		-- BF Point get
		SELECT ebt.wAgentCodeIn,
			(msp.wYear + msp.wMonth) AS wYearMth,
			ebt.wExpirePeriod,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01', 'camb01') AND ebt.wCurrCode = 'HKD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01', 'camb01') AND ebt.wCurrCode = 'CNY' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01') AND ebt.wCurrCode = 'PHP' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPHP_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01') AND ebt.wCurrCode = 'TWD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wTWD_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'AUD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wAUD_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'HKD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'CNY' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'KRW' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wKRW_KorPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'CNY' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_KorPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'USD' THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wUSD_CambPoint,
			ISNULL(ebt.wPointType, 'NORMAL') AS wPointType,
			mc.wDrinkGrp
		FROM cteAllBFTran ebt
		INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = ebt.wCompNo
		--INNER JOIN dbo.mCage cg
		--		ON cg.wCageCodeIn = ebt.wCageCodeIn	
		INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
		INNER JOIN dbo.mSettlePeriod msp2
			ON ebt.wPeriodCodeIn_Process = msp2.wPeriodCodeIn
		INNER JOIN dbo.mSettlePeriod msp3
			ON msp3.wCompNo = ebt.wCompNo AND msp3.wCageCodeIn = ebt.wCageCodeIn
				AND msp3.wYear + msp3.wMonth = @pYear + @pMonth
		LEFT JOIN cteBFPointSettle csp
			ON csp.wBFRID = ebt.RowID
		WHERE ebt.wItemGrp = 'DRINK'
			AND ebt.wActionType = ''
			AND ebt.wAgentCodeIn = @pAgentCodeIn
			AND ebt.wExpirePeriod >= @pYear + @pMonth
			AND msp2.wYear + msp2.wMonth <= @pYear + @pMonth
			AND ebt.wExpirePeriod > @pYear + @pMonth
			AND (
				ebt.wStatus = 'O'
				OR ebt.wLastSettleDate IS NULL
				OR (
					ebt.wStatus = 'C'
					AND ebt.wLastSettleDate > msp3.wEndDate
					)
				)
		GROUP BY ebt.wAgentCodeIn,
				(msp.wYear + msp.wMonth),
				ebt.wExpirePeriod,
				ebt.wPointType,
				mc.wDrinkGrp

		UNION ALL 
		-- Current month point
		SELECT ebt.wAgentCodeIn,
			(msp.wYear + msp.wMonth) AS wYearMth,
			ebt.wExpirePeriod,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01', 'camb01') AND ebt.wCurrCode = 'HKD' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wHKD_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01', 'camb01') AND ebt.wCurrCode = 'CNY' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wCNY_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01') AND ebt.wCurrCode = 'PHP' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wPHP_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01') AND ebt.wCurrCode = 'TWD' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wTWD_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'AUD' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wAUD_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'HKD' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wHKD_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'CNY' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wCNY_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'KRW' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wKRW_KorPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'CNY' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wCNY_KorPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'USD' THEN ISNULL(ebt.wInAmt, 0) ELSE 0 END)) AS wUSD_CambPoint,
			ebt.wPointType,
			mc.wDrinkGrp
		FROM cteAllBFTran ebt
		INNER JOIN dbo.mCompany mc
				ON mc.wCompNo = ebt.wCompNo
		--INNER JOIN dbo.mCage cg
		--		ON cg.wCageCode = ebt.wCageCodeIn
		INNER JOIN dbo.mSettlePeriod msp
				ON msp.wPeriodCodeIn = ebt.wPeriodCodeIn
		INNER JOIN cteAllSettleTran est
			ON est.wSettleTranNo = ebt.wSettleTranNo
				AND est.wAgentCodeIn = ebt.wAgentCodeIn
		WHERE ebt.wItemGrp = 'DRINK'
			AND ebt.wActionType = ''
			AND ebt.wAgentCodeIn = @pAgentCodeIn
			AND est.wYearMth = @pYear + @pMonth
			AND ebt.wExpirePeriod > @pYear + @pMonth
		GROUP BY ebt.wAgentCodeIn,
				(msp.wYear + msp.wMonth),
				ebt.wExpirePeriod,
				ebt.wPointType,
				mc.wDrinkGrp

		ORDER BY (msp.wYear + msp.wMonth)
	END
    ELSE
	BEGIN
		;WITH cteAllSettleTranPointSum_TryRun AS (
			SELECT RowID, wAgentCodeIn, wYearMth, wExpirePeriod, wCurrCode, wDrinkGrp, wDrinkShare, wDrinkNonShare, wDrinkShareSettle,
			wDrinkNonShareSettle, wCompNo, wSettleYearMth, wType
			FROM dbo.eSettleTranPointSum_TryRun AS estpt WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wYearMth, wExpirePeriod, wCurrCode, wDrinkGrp, wDrinkShare, wDrinkNonShare, wDrinkShareSettle,
			wDrinkNonShareSettle, wCompNo, wSettleYearMth, wType
			FROM arch.vwSettleTranPointSum_TryRun AS vstpt WITH (nolock) WHERE @sUseArcheSettleTranPointSum_TryRun = 'Y'
		)
		SELECT ebt.wAgentCodeIn,
			ISNULL(wYearMth, @pYear + @pMonth) AS wYearMth,
			ebt.wExpirePeriod,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01', 'camb01') AND ebt.wCurrCode = 'HKD' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wHKD_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01', 'camb01') AND ebt.wCurrCode = 'CNY' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END 
				ELSE 0 END)) AS wCNY_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01') AND ebt.wCurrCode = 'PHP' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wPHP_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('mac01', 'philip01', 'philip02', 'viet01') AND ebt.wCurrCode = 'TWD' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wTWD_Point,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'AUD' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wAUD_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'HKD' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wHKD_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('aust01') AND ebt.wCurrCode = 'CNY' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END 
				ELSE 0 END)) AS wCNY_AustPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'KRW' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wKRW_KorPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('kor01') AND ebt.wCurrCode = 'CNY' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wCNY_KorPoint,
			SUM((CASE WHEN mc.wLocationGrp IN ('camb01') AND ebt.wCurrCode = 'USD' THEN 
				CASE WHEN ebt.wDrinkGrp = 0 THEN
					(ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) 
				ELSE
					(ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) 
				END
				ELSE 0 END)) AS wUSD_CambPoint,
			CASE WHEN ebt.wType = 'CUR_TELB_POINT' THEN 'TELEBET_POINT' ELSE ebt.wType END AS wPointType,
			ebt.wDrinkGrp
		FROM cteAllSettleTranPointSum_TryRun ebt
		INNER JOIN dbo.mCompany mc
			ON mc.wCompNo = ebt.wCompNo
		--INNER JOIN dbo.mCage cg
			--ON cg.wCageCodeIn = ebt.wc
		WHERE ebt.wSettleYearMth = @pYear + @pMonth
			AND ebt.wAgentCodeIn = @pAgentCodeIn
			AND ebt.wExpirePeriod >= @pYear + @pMonth
		GROUP BY ebt.wAgentCodeIn,
			ISNULL(wYearMth, @pYear + @pMonth),
			ebt.wExpirePeriod,
			ebt.wType,
			ebt.wDrinkGrp
		ORDER BY ISNULL(wYearMth, @pYear + @pMonth)

	END
    
	

END
GO
