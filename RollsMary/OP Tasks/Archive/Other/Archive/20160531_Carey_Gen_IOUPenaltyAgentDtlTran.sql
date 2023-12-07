CREATE TABLE #tmpYearMonth(
 wYearMth varchar(6)
)

INSERT INTO #tmpYearMonth
SELECT msp.wYear+ msp.wMonth FROM dbo.mSettlePeriod msp GROUP BY msp.wYear + msp.wMonth

--計算凍結agent 的凍結rate
CREATE TABLE #tmpAgentFreezeRate(
	wAgentCodeIn varchar(14),
	wPenaltyDtlRID bigint,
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
WHERE (eid.wPenaltyDays = 0 OR eid.wPenaltyDays IS NULL) AND eid.wStatus = 'A' AND eid.wCurPenalty > 0
GROUP BY wPenaltyRID, wDate, RowID, wRemainAmt, wIOURid, wMType, wYearMth
ORDER BY wDate,wPenaltyRID

--SELECT * FROM #tmpIOUPenatlyDtl

DECLARE @sRecordCount int
declare @sCTRowNo bigint = 0, @sNow datetime2(7) = GetDate()
/*
CREATE TABLE #eIOUPenaltyAgentDtlTran(
	[wPenaltyRID] [bigint] NOT NULL,
	[wPenaltyDtlRID] [bigint] NOT NULL,
	[wPenaltySettleRID] [bigint] NULL,
	[wAgentCodeIn] [varchar](14) NOT NULL,
	[wCurDateTime] [datetime2](7) NOT NULL,
	[wFreezeRate] [numeric](12, 6) NOT NULL,
	[wCurrCode] [varchar](3) NOT NULL,
	[wFxRate] [numeric](12, 6) NOT NULL,
	[wAmount] [numeric](18, 4) NOT NULL,
	[wAmountHKD] [numeric](18, 4) NOT NULL,
	[wType] [varchar](3) NOT NULL,
	[wStatus] [char](1) NOT NULL,
	[wTotSettleAmt] [numeric](18, 4) NOT NULL,
	[wTotSettleAmtHKD] [numeric](18, 4) NOT NULL,
	[wUpdBy] [bigint] NOT NULL,
	[wUpdDt] [datetime2](7) NOT NULL)
	*/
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
		SELECT ectfd.wAgentCodeIn, eid.RowID, eid.wPenaltyRID, eid.wDate, (ISNULL(ectfd.wFreezeAmt,0) / ISNULL(eid.wRemainAmt,1))
		FROM #tmpIOUPenatlyDtl eid
		INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = eid.wIOURid AND ectfd.wIOUType = eid.wMType
		WHERE eid.wYearMth = @wYearMth --AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0
		AND
		(eid.wDate >= wStartDate AND ((eid.wDate < ectfd.wEndDate AND ectfd.wEndDate <> ectfd.wStartDate) OR ectfd.wEndDate IS NULL))
		AND (ISNULL(ectfd.wFreezeAmt,0) > 0) AND eid.wRemainAmt > 0

		--agent 凍結 後的餘數, 歸公司
		INSERT INTO #tmpAgentFreezeRate
		SELECT '1000000000', eid.RowID, eid.wPenaltyRID, eid.wDate, 1 - ISNULL((SELECT SUM(tafr.wFreezeRate) FROM #tmpAgentFreezeRate tafr WHERE tafr.wPenaltyRID = eid.wPenaltyRID AND tafr.wDate = eid.wDate),0)
		FROM #tmpIOUPenatlyDtl eid 
		WHERE eid.wYearMth = @wYearMth --AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0
		
		SELECT @sRecordCount = count(*) FROM #tmpAgentFreezeRate af 
				INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
				INNER JOIN dbo.eIOUPenaltyDtl eid
				ON eid.RowID = tmp.RowID
		--/*
		--SELECT @sRecordCount, @sCTRowNo
		--*/

		exec [spa].[GetRowID_Mut] 95, 'eIOUPenaltyAgentDtlTran', @sRecordCount, @sCTRowNo output
		set @sCTRowNo -= @sRecordCount

		INSERT INTO eIOUPenaltyAgentDtlTran
		(
		    RowID,
			wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,wCurDateTime,
		    wFreezeRate,wCurrCode,wFxRate,wAmount,wAmountHKD,wType,wStatus,wTotSettleAmt,
		    wTotSettleAmtHKD,wUpdBy,wUpdDt
		)
		SELECT 
				(row_number() over (order by af.wAgentCodeIn, af.wPenaltyRID, af.wDate)) + @sCTRowNo, 
				eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
				,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate, ROUND(ISNULL(eid.wCurPenalty,0) * af.wFreezeRate, 2) AS wAmount, 
				ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
				FROM #tmpAgentFreezeRate af 
				INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
				INNER JOIN dbo.eIOUPenaltyDtl eid
				ON eid.RowID = tmp.RowID
				WHERE af.wFreezeRate > 0

		fetch next from cuPenatly into @wYearMth
	END
	CLOSE cuPenatly
	DEALLOCATE cuPenatly

	--SELECT eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
	--	,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate, ISNULL(eid.wCurPenalty,0) * af.wFreezeRate AS wAmount, 
	--	ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
	--INTO #tmpIOUPenaltyAgentDtlTran
	--FROM #tmpAgentFreezeRate af 
	--INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
	--INNER JOIN dbo.eIOUPenaltyDtl eid
	--ON eid.RowID = tmp.RowID
	--WHERE af.wFreezeRate > 0

	--SELECT * FROM #tmpIOUPenaltyAgentDtlTran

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


IF OBJECT_ID('tempdb..#tmpAgentFreezeRate') IS NOT NULL
DROP TABLE #tmpAgentFreezeRate

IF OBJECT_ID('tempdb..#tmpYearMonth') IS NOT NULL
DROP TABLE #tmpYearMonth

IF OBJECT_ID('tempdb..#tmpIOUPenatlyDtl') IS NOT NULL
DROP TABLE #tmpIOUPenatlyDtl

IF OBJECT_ID('tempdb..#eIOUPenaltyAgentDtlTran') IS NOT NULL
DROP TABLE #eIOUPenaltyAgentDtlTran

/*
SELECT count(1) FROM #eIOUPenaltyAgentDtlTran eiadt

SELECT count(1) FROM #eIOUPenaltyAgentDtlTran eiadt
INNER JOIN dbo.eIOUPenaltyDtl eid ON eiadt.wPenaltyDtlRID = eid.RowID
WHERE eid.wDate < '2016-05-20'

SELECT count(1) FROM dbo.eIOUPenaltyDtl eid WHERE eid.wDate >= '2016-05-20' AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0 AND eid.wCurPenalty > 0

SELECT wPenaltyDtlRID, count(1) FROM #eIOUPenaltyAgentDtlTran eiadt
INNER JOIN dbo.eIOUPenaltyDtl eid ON eiadt.wPenaltyDtlRID = eid.RowID
WHERE eid.wDate >= '2016-05-20'
GROUP BY eiadt.wPenaltyDtlRID

SELECT eiadt.wPenaltyDtlRID, sum(eiadt.wAmount), 
(SELECT SUM(eid2.wCurPenalty) FROM dbo.eIOUPenaltyDtl eid2 WHERE eid2.RowID = eiadt.wPenaltyDtlRID) FROM #eIOUPenaltyAgentDtlTran eiadt
INNER JOIN dbo.eIOUPenaltyDtl eid ON eiadt.wPenaltyDtlRID = eid.RowID
WHERE eid.wDate >= '2016-05-20'
GROUP BY eiadt.wPenaltyDtlRID
HAVING sum(eiadt.wAmount) <>
(SELECT SUM(eid2.wCurPenalty) FROM dbo.eIOUPenaltyDtl eid2 WHERE eid2.RowID = eiadt.wPenaltyDtlRID)

SELECT * FROM dbo.eIOUPenaltyDtl eid WHERE eid.wDate = '2016-05-21'
*/