SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetTripPointSummary_Report] (
	@pAgentCodeIn VARCHAR(14),
	@pYear VARCHAR(4),
	@pMonth VARCHAR(2)
	/*

		exec [spq].[GetTripPointSummary_Report] '10000000015857', '2020', '09'
	*/
	)
AS
BEGIN
	SET NOCOUNT ON

	--dbml

	DECLARE @rtn TABLE (
		wAgentCodeIn	VARCHAR(14), 
		wYearMth VARCHAR(6),
		wExpirePeriod VARCHAR(6),
		wHKD_SharePoint NUMERIC(18,4),
		wCNY_SharePoint NUMERIC(18,4),
		wPHP_SharePoint NUMERIC(18,4),
		wAUD_SharePoint NUMERIC(18,4),
		wTWD_SharePoint NUMERIC(18,4),
		wUSD_SharePoint NUMERIC(18,4),
		wHKD_NonSharePoint NUMERIC(18,4),
		wCNY_NonSharePoint NUMERIC(18,4)
	);

	-- debug
	--INSERT INTO @rtn
	--(
	--    wAgentCodeIn,
	--    wYearMth,
	--    wExpirePeriod,
	--    wHKD_SharePoint,
	--    wCNY_SharePoint,
	--    wPHP_SharePoint,
	--    wAUD_SharePoint,
	--    wTWD_SharePoint,
	--    wUSD_SharePoint,
	--    wHKD_NonSharePoint,
	--    wCNY_NonSharePoint
	--)
	--VALUES
	--(   '435435',   -- wAgentCodeIn - varchar(14)
	--    '202024',   -- wYearMth - varchar(6)
	--    '333',   -- wExpirePeriod - varchar(6)
	--    1, -- wHKD_SharePoint - numeric(18, 4)
	--    2, -- wCNY_SharePoint - numeric(18, 4)
	--    3, -- wPHP_SharePoint - numeric(18, 4)
	--    4, -- wAUD_SharePoint - numeric(18, 4)
	--    5, -- wTWD_SharePoint - numeric(18, 4)
	--    6, -- wUSD_SharePoint - numeric(18, 4)
	--    7, -- wHKD_NonSharePoint - numeric(18, 4)
	--    8  -- wCNY_NonSharePoint - numeric(18, 4)
	--    ),(   '435435',   -- wAgentCodeIn - varchar(14)
	--    '202025',   -- wYearMth - varchar(6)
	--    '333',   -- wExpirePeriod - varchar(6)
	--    1, -- wHKD_SharePoint - numeric(18, 4)
	--    2, -- wCNY_SharePoint - numeric(18, 4)
	--    3, -- wPHP_SharePoint - numeric(18, 4)
	--    4, -- wAUD_SharePoint - numeric(18, 4)
	--    5, -- wTWD_SharePoint - numeric(18, 4)
	--    6, -- wUSD_SharePoint - numeric(18, 4)
	--    7, -- wHKD_NonSharePoint - numeric(18, 4)
	--    8  -- wCNY_NonSharePoint - numeric(18, 4)
	--    )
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
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wPHP_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wAUD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wTWD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wUSD_SharePoint,
			-- NonShare
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0) - ISNULL(csp.wTotSetAmt, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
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
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wHKD_SharePoint, --OP#25787,[尊華會]糧單layout修改
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCNY_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'PHP' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wPHP_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'AUD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wAUD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'TWD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wTWD_SharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'USD' AND ebt.wPointType NOT IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wUSD_SharePoint,
			-- NonShare
			SUM((CASE WHEN ebt.wCurrCode = 'HKD' AND ebt.wPointType IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wHKD_NonSharePoint,
			SUM((CASE WHEN ebt.wCurrCode = 'CNY' AND ebt.wPointType IN('TRIP_POINT') THEN (ISNULL(ebt.wInAmt, 0)) ELSE 0 END)) AS wCNY_NonSharePoint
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
GO
