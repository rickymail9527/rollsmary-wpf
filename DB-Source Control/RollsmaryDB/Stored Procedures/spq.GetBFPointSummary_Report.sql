SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetBFPointSummary_Report] (
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pMonth VARCHAR(2)
	/*
		exec [spq].[GetBFPointSummary_Report] '9000029569', '2018', '08'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	--dbml

	--DECLARE @rtn TABLE (
	--	wAgentCodeIn	VARCHAR(14), 
	--	wYearMth VARCHAR(6),
	--	wExpirePeriod VARCHAR(6),
	--	wHKD_SharePoint NUMERIC(18,4),
	--	wCNY_SharePoint NUMERIC(18,4),
	--	wPHP_SharePoint NUMERIC(18,4),
	--	wAUD_SharePoint NUMERIC(18,4),
	--	wTWD_SharePoint NUMERIC(18,4),
	--	wUSD_SharePoint NUMERIC(18,4),
	--	wHKD_NonSharePoint NUMERIC(18,4),
	--	wCNY_NonSharePoint NUMERIC(18,4)
	--);
	--SELECT * FROM @rtn;
	--RETURN;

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

	DECLARE @sHasMthEndCount INT 

	;WITH cteAllSettleTran AS (
	   SELECT wYearMth, wSettleLineGrp FROM dbo.eSettleTran AS est
	   UNION ALL
	   SELECT wYearMth, wSettleLineGrp FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y'
     )
	SELECT TOP 1 @sHasMthEndCount = COUNT(1)
	FROM cteAllSettleTran est
	WHERE est.wYearMth = @pYear + @pMonth
		AND est.wSettleLineGrp = ''

	IF (@sHasMthEndCount > 0)
	BEGIN 
		-- BF Settle
		;WITH cteAllBFTran AS (
			 SELECT
				RowID,
				wCompNo,
				wAgentCodeIn,
				wCageCodeIn,
				wPeriodCodeIn,
				wPeriodCodeIn_Process,
				wActionType,
				wItemGrp,
				wExpirePeriod,
				wStatus,
				wLastSettleDate,
				wCurrCode,
				wSettleTranNo,
				wInAmt,
				wPointType
			 FROM dbo.eBFTran AS ebt
			 UNION ALL
			 SELECT
				RowID,
				wCompNo,
				wAgentCodeIn,
				wCageCodeIn,
				wPeriodCodeIn,
				wPeriodCodeIn_Process,
				wActionType,
				wItemGrp,
				wExpirePeriod,
				wStatus,
				wLastSettleDate,
				wCurrCode,
				wSettleTranNo,
				wInAmt,
				wPointType
			 FROM arch.vwBFTran AS vbt
		),
		cteAllBFTranSettle AS (
			 SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM dbo.eBFTranSettle AS ebts
			 UNION ALL
			 SELECT wBFRID, wAmount, wSettleRID, wSettleInstantTranNo FROM arch.vwBFTranSettle AS vbts
		),
		cteAllSettleTran AS (
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM dbo.eSettleTran AS est WHERE est.wStatus != 'X'
			UNION ALL
			SELECT wSettleTranNo, wAgentCodeIn, wYearMth FROM arch.vwSettleTran AS vst WHERE @sUseArcheSettleTran = 'Y' AND vst.wStatus != 'X'
		)
		, cteBFPointSettle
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
			-- Share
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPHP_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wAUD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wTWD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wUSD_SharePoint,
			-- NonShare
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
		FROM cteAllBFTran ebt
		--INNER JOIN dbo.mCompany mc
		--		ON mc.wCompNo = ebt.wCompNo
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
				ebt.wExpirePeriod

		UNION ALL 
		-- Current month point
		SELECT ebt.wAgentCodeIn,
			(msp.wYear + msp.wMonth) AS wYearMth,
			ebt.wExpirePeriod,
			-- Share
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCNY_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wPHP_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wAUD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wTWD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wPointType NOT IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wUSD_SharePoint,
			-- NonShare
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType IN('WYNN_NONSHARE_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
		FROM cteAllBFTran ebt
		--INNER JOIN dbo.mCompany mc
		--		ON mc.wCompNo = ebt.wCompNo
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
				ebt.wExpirePeriod

		ORDER BY (msp.wYear + msp.wMonth)
	END
    ELSE
	BEGIN
		;WITH cteAllSettleTranPointSum_TryRun AS (
			SELECT RowID, wAgentCodeIn, wYearMth, wExpirePeriod, wCurrCode, wDrinkShare, wDrinkNonShare, wDrinkShareSettle,
			wDrinkNonShareSettle, wCompNo, wSettleYearMth, wDrinkGrp 
			FROM dbo.eSettleTranPointSum_TryRun AS estpt WITH (nolock)
			UNION ALL
			SELECT RowID, wAgentCodeIn, wYearMth, wExpirePeriod, wCurrCode, wDrinkShare, wDrinkNonShare, wDrinkShareSettle,
			wDrinkNonShareSettle, wCompNo, wSettleYearMth, wDrinkGrp  
			FROM arch.vwSettleTranPointSum_TryRun AS vstpt WITH (nolock) WHERE @sUseArcheSettleTranPointSum_TryRun = 'Y'
		)
		SELECT ebt.wAgentCodeIn,
			ISNULL(wYearMth, @pYear + @pMonth) AS wYearMth,
			ebt.wExpirePeriod,
			-- Share
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wDrinkGrp = 0 THEN (ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wDrinkGrp = 0 THEN (ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) ELSE 0 END)) AS wCNY_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wDrinkGrp = 0 THEN (ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) ELSE 0 END)) AS wPHP_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wDrinkGrp = 0 THEN (ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) ELSE 0 END)) AS wAUD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wDrinkGrp = 0 THEN (ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) ELSE 0 END)) AS wTWD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wDrinkGrp = 0 THEN (ISNULL(ebt.wDrinkShare, 0) - ISNULL(ebt.wDrinkShareSettle, 0)) ELSE 0 END)) AS wUSD_SharePoint,
			-- NonShare
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wDrinkGrp = 1 THEN (ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wDrinkGrp = 1 THEN (ISNULL(ebt.wDrinkNonShare, 0) - ISNULL(ebt.wDrinkNonShareSettle, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
		FROM cteAllSettleTranPointSum_TryRun ebt
		--INNER JOIN dbo.mCompany mc
		--	ON mc.wCompNo = ebt.wCompNo
		--INNER JOIN dbo.mCage cg
		--	ON cg.wCageCodeIn = mc.w
		WHERE ebt.wSettleYearMth = @pYear + @pMonth
			AND ebt.wAgentCodeIn = @pAgentCodeIn
			AND ebt.wExpirePeriod > @pYear + @pMonth
			AND (ebt.wDrinkShare + ebt.wDrinkNonShare - ebt.wDrinkShareSettle - ebt.wDrinkNonShareSettle) <> 0
		GROUP BY ebt.wAgentCodeIn,
			ISNULL(wYearMth, @pYear + @pMonth),
			ebt.wExpirePeriod
		ORDER BY ISNULL(wYearMth, @pYear + @pMonth)

	END
    
	

END
GO
