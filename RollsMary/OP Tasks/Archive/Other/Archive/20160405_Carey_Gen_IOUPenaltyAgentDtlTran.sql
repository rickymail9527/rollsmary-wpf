CREATE TABLE #tmpYearMonth(
 wYearMth varchar(6)
)

INSERT INTO #tmpYearMonth
SELECT msp.wYear+ msp.wMonth FROM dbo.mSettlePeriod msp GROUP BY msp.wYear + msp.wMonth

--計算凍結agent 的凍結rate
CREATE TABLE #tmpAgentFreezeRate(
	wAgentCodeIn varchar(14),
	wPenaltyRID BIGINT,
	wDate DATETIME,
	wFreezeRate numeric(12,6)
)

CREATE TABLE #tmpIOUPenatlyDtl(
	RowID bigint,
	wPenaltyRID bigint,
	wDate date,
	wRemainAmt numeric(18,4),
	wIOURid bigint,
	wMType varchar(10),
	wYearMth varchar(6)
)

INSERT INTO #tmpIOUPenatlyDtl
SELECT RowID, wPenaltyRID, wDate, wRemainAmt, wIOURid, wMType, wYearMth
FROM dbo.eIOUPenaltyDtl eid
WHERE eid.wStatus = 'A' AND eid.wPenaltyDays > 0 AND eid.wRemainAmt > 0
GROUP BY wPenaltyRID, wDate, RowID, wRemainAmt, wIOURid, wMType, wYearMth
ORDER BY wDate,wPenaltyRID

--SELECT * FROM #tmpIOUPenatlyDtl

DECLARE @sRecordCount int
declare @sCTRowNo bigint = 0, @sNow datetime2(7) = GetDate()

DECLARE @wYearMth VARCHAR(6)

	DECLARE cuPenatly CURSOR FORWARD_ONLY
	FOR
	SELECT wYearMth FROM #tmpYearMonth

	OPEN cuPenatly

	FETCH NEXT
	FROM cuPenatly
	INTO @wYearMth

	WHILE (@@FETCH_STATUS = 0)
	BEGIN
		DELETE #tmpAgentFreezeRate

		INSERT INTO #tmpAgentFreezeRate
		SELECT ectfd.wAgentCodeIn, eid.wPenaltyRID, eid.wDate, ((ISNULL(ectfd.wFreezeAmt,0) - ISNULL(ectfd.wSettleAmt,0)) / (ISNULL(eid.wRemainAmt,1)))
		FROM #tmpIOUPenatlyDtl eid
		INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = eid.wIOURid AND ectfd.wIOUType = eid.wMType
		WHERE eid.wYearMth = @wYearMth --AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0
		and
		(eid.wDate > wStartDate AND (eid.wDate <= ectfd.wEndDate OR ectfd.wEndDate IS NULL) /*AND ectfd.wStartDate <> ectfd.wEndDate*/) AND ((ISNULL(ectfd.wFreezeAmt,0) - ISNULL(ectfd.wSettleAmt,0)) > 0) AND eid.wRemainAmt > 0

		--agent 凍結 後的餘數, 歸公司
		INSERT INTO #tmpAgentFreezeRate
		SELECT '1000000000', eid.wPenaltyRID, eid.wDate, 1 - ISNULL((SELECT SUM(tafr.wFreezeRate) FROM #tmpAgentFreezeRate tafr WHERE tafr.wPenaltyRID = eid.wPenaltyRID AND tafr.wDate = eid.wDate),0)
		FROM #tmpIOUPenatlyDtl eid 
		WHERE eid.wYearMth = @wYearMth --AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0
		
		SELECT @sRecordCount = count(*) FROM #tmpAgentFreezeRate af 
				INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate
				INNER JOIN dbo.eIOUPenaltyDtl eid
				ON eid.RowID = tmp.RowID
		exec [spa].[GetRowID_Mut] 95, 'eIOUPenaltyAgentDtlTran', @sRecordCount, @sCTRowNo output
		set @sCTRowNo -= @sRecordCount
		--SELECT @sRecordCount, @sCTRowNo
		--SELECT (row_number() over (order by af.wAgentCodeIn, af.wPenaltyRID, af.wDate)) + @sCTRowNo, eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
		--,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate, ISNULL(eid.wCurPenalty,0) * af.wFreezeRate AS wAmount, 
		--ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
		--FROM #tmpAgentFreezeRate af 
		--INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate
		--INNER JOIN dbo.eIOUPenaltyDtl eid
		--ON eid.RowID = tmp.RowID

		INSERT INTO dbo.eIOUPenaltyAgentDtlTran
		(
		    RowID,wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,wCurDateTime,
		    wFreezeRate,wCurrCode,wFxRate,wAmount,wAmountHKD,wType,wStatus,wTotSettleAmt,
		    wTotSettleAmtHKD,wUpdBy,wUpdDt
		)
		SELECT (row_number() over (order by af.wAgentCodeIn, af.wPenaltyRID, af.wDate)) + @sCTRowNo, eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
				,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate, ISNULL(eid.wCurPenalty,0) * af.wFreezeRate AS wAmount, 
				ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
				FROM #tmpAgentFreezeRate af 
				INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate
				INNER JOIN dbo.eIOUPenaltyDtl eid
				ON eid.RowID = tmp.RowID

		fetch next from cuPenatly into @wYearMth
	END
	CLOSE cuPenatly
	DEALLOCATE cuPenatly

	--SELECT tm.wPenaltyRID, tm.wDate,tm.wAgentCodeIn, COUNT(*) FROM #tmpAgentFreezeRate tm
	----LEFT JOIN dbo.eIOUPenaltyDtl eid ON eid.wPenaltyRID = tm.wPenaltyRID AND eid.wDate = tm.wDate
	----WHERE eid.wStatus = 'A' AND eid.wPenaltyDays > 0
	----and tm.wFreezeRate < 0
	--GROUP BY tm.wPenaltyRID, tm.wDate,tm.wAgentCodeIn HAVING COUNT(*) > 1
	--ORDER BY tm.wPenaltyRID,tm.wDate,tm.wAgentCodeIn

	--SELECT eid.wStatus, tm.* FROM #tmpAgentFreezeRate tm
	--LEFT JOIN dbo.eIOUPenaltyDtl eid ON eid.wPenaltyRID = tm.wPenaltyRID AND eid.wDate = tm.wDate
	--WHERE eid.wStatus = 'A' AND eid.wPenaltyDays > 0
	--and tm.wFreezeRate < 0
	--ORDER BY tm.wPenaltyRID,tm.wDate

		--SELECT (row_number() over (order by eid.wPenaltyRID,eid.RowID,wAgentCodeIn)) + @sCTRowNo, eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
		--		,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate,eid.wCurPenalty * af.wFreezeRate AS wAmount, 
		--		eid.wCurPenaltyHKD * af.wFreezeRate AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
		--		FROM #tmpAgentFreezeRate af 
		--		INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate
		--		INNER JOIN dbo.eIOUPenaltyDtl eid
		--		ON eid.RowID = tmp.RowID
--/*
IF OBJECT_ID('tempdb..#tmpAgentFreezeRate') IS NOT NULL
DROP TABLE #tmpAgentFreezeRate

IF OBJECT_ID('tempdb..#tmpYearMonth') IS NOT NULL
DROP TABLE #tmpYearMonth

IF OBJECT_ID('tempdb..#tmpIOUPenatlyDtl') IS NOT NULL
DROP TABLE #tmpIOUPenatlyDtl
--*/
--SELECT * FROM test.eIOUPenaltyAgentDtlTran eiadt
