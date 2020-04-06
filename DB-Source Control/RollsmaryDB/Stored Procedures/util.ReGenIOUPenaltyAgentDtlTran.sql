SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[ReGenIOUPenaltyAgentDtlTran] (
	@pDate date = null,
	@pYearMth varchar(6) = '',
	@pPreview char(1) = 'Y'
	--exec [util].[ReGenIOUPenaltyAgentDtlTran] '2016-04-08', '201604','N'
	)
AS
BEGIN
	SET NOCOUNT ON;

	CREATE TABLE #tmpYearMonth(
	 wYearMth varchar(6)
	)
	
	IF (@pDate IS NULL OR @pYearMth = '') BEGIN
		RAISERROR ('Parameter missing', 11, 1)
		GOTO ExitSp
	END

	INSERT INTO #tmpYearMonth
	SELECT msp.wYear+ msp.wMonth FROM dbo.mSettlePeriod msp 
	WHERE msp.wYear+msp.wMonth = @pYearMth
	GROUP BY msp.wYear + msp.wMonth
	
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
	);

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = dbo.fnGetUseArch(@pDate)
	
		DECLARE @sTable VARCHAR(50),
				@sDateTime VARCHAR(20),
				@sUseArchIOUPenalty VARCHAR(1);

		SET @sTable = 'eIOUPenalty';
		SET @sDateTime = @pDate;
		EXEC spq.GetUseArch @pTable = @sTable,   -- varchar(50)
		                            @pDateTime = @sDateTime, -- varchar(20)
									@pUseArch = @sUseArchIOUPenalty OUTPUT;	--varchar(1)
	
	;WITH cteAllIOUPenaltyDtl AS (
	   SELECT RowID, wPenaltyRID, wDate, wRemainAmt, wIOURid, wMType, wYearMth, wStatus, wPenaltyDays, wCurPenalty FROM dbo.eIOUPenaltyDtl AS eipd
	   UNION ALL
	   SELECT RowID, wPenaltyRID, wDate, wRemainAmt, wIOURid, wMType, wYearMth, wStatus, wPenaltyDays, wCurPenalty FROM arch.vwIOUPenaltyDtl AS vipd WHERE @sUseArchIOUPenalty = 'Y'
	)
	INSERT INTO #tmpIOUPenatlyDtl
	SELECT eid.RowID, eid.wPenaltyRID, eid.wDate, eid.wRemainAmt, eid.wIOURid, eid.wMType, eid.wYearMth
	FROM cteAllIOUPenaltyDtl eid
	WHERE eid.wStatus = 'A' AND eid.wPenaltyDays > 0  AND eid.wCurPenalty > 0
	AND (eid.wDate = @pDate OR @pDate = null)
	GROUP BY eid.wPenaltyRID, eid.wDate, eid.RowID, eid.wRemainAmt, eid.wIOURid, eid.wMType, eid.wYearMth
	ORDER BY eid.wDate,eid.wPenaltyRID
	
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
			IF @pPreview != 'Y' BEGIN
				DELETE #tmpAgentFreezeRate
			END

			;WITH cteAllCapitalTranFreezeDtl AS (
				SELECT wAgentCodeIn, wFreezeAmt, wIOURid, wIOUType, wStartDate, wEndDate FROM dbo.eCapitalTranFreezeDtl AS ectfd
				UNION ALL
				SELECT wAgentCodeIn, wFreezeAmt, wIOURid, wIOUType, wStartDate, wEndDate FROM arch.vwCapitalTranFreezeDtl AS vctfd
			)
			INSERT INTO #tmpAgentFreezeRate
			SELECT ectfd.wAgentCodeIn, eid.RowID, eid.wPenaltyRID, eid.wDate, (ISNULL(ectfd.wFreezeAmt,0) / (ISNULL(eid.wRemainAmt,1)))
			FROM #tmpIOUPenatlyDtl eid
			INNER JOIN cteAllCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = eid.wIOURid AND ectfd.wIOUType = eid.wMType
			WHERE eid.wYearMth = @wYearMth --AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0
			and
			(eid.wDate >= ectfd.wStartDate AND ((eid.wDate < ectfd.wEndDate AND ectfd.wEndDate <> ectfd.wStartDate) OR ectfd.wEndDate IS NULL) /*AND ectfd.wStartDate <> ectfd.wEndDate*/) AND (ISNULL(ectfd.wFreezeAmt,0) > 0) AND eid.wRemainAmt > 0
	
			--agent 凍結 後的餘數, 歸公司
			INSERT INTO #tmpAgentFreezeRate
			SELECT '1000000000', eid.RowID, eid.wPenaltyRID, eid.wDate, 1 - ISNULL((SELECT SUM(tafr.wFreezeRate) FROM #tmpAgentFreezeRate tafr WHERE tafr.wPenaltyRID = eid.wPenaltyRID AND tafr.wDate = eid.wDate),0)
			FROM #tmpIOUPenatlyDtl eid 
			WHERE eid.wYearMth = @wYearMth --AND eid.wStatus = 'A' AND eid.wPenaltyDays > 0 AND eid.wCurPenalty > 0
			
			;WITH cteAlleIOUPenaltyDtl AS (
				SELECT RowID FROM dbo.eIOUPenaltyDtl AS eipd
				UNION ALL
				SELECT RowID FROM arch.vwIOUPenaltyDtl AS vipd
			)
			SELECT @sRecordCount = count(*) FROM #tmpAgentFreezeRate af 
					INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
					INNER JOIN cteAlleIOUPenaltyDtl eid
					ON eid.RowID = tmp.RowID

			IF @pPreview != 'Y' BEGIN
				exec spa.GetRowID_Mut 95, 'eIOUPenaltyAgentDtlTran', @sRecordCount, @sCTRowNo output
				set @sCTRowNo -= @sRecordCount
	
				;WITH cteAlleIOUPenaltyDtl AS (
				    SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM dbo.eIOUPenaltyDtl AS eipd
				    UNION ALL
				    SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM arch.vwIOUPenaltyDtl AS vipd
			     )
				INSERT INTO dbo.eIOUPenaltyAgentDtlTran
				(
				    RowID,wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,wCurDateTime,
				    wFreezeRate,wCurrCode,wFxRate,wAmount,wAmountHKD,wType,wStatus,wTotSettleAmt,
				    wTotSettleAmtHKD,wUpdBy,wUpdDt
				)
				SELECT (row_number() over (order by af.wAgentCodeIn, af.wPenaltyRID, af.wDate)) + @sCTRowNo, eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
						,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate, round(ISNULL(eid.wCurPenalty,0) * af.wFreezeRate, 2) AS wAmount, 
						ROUND(ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate,2) AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
						FROM #tmpAgentFreezeRate af  
						INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
						INNER JOIN cteAlleIOUPenaltyDtl eid ON eid.RowID = tmp.RowID
						WHERE af.wFreezeRate > 0
			END
	
			fetch next from cuPenatly into @wYearMth
		END
		CLOSE cuPenatly
		DEALLOCATE cuPenatly
		IF @pPreview = 'Y' BEGIN
			;WITH cteAlleIOUPenaltyDtl AS (
				SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM dbo.eIOUPenaltyDtl AS eipd
				UNION ALL
				SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM arch.vwIOUPenaltyDtl AS vipd
			)
			SELECT (row_number() over (order by af.wAgentCodeIn, af.wPenaltyRID, af.wDate)) + @sCTRowNo, eid.wPenaltyRID AS wPenaltyRID, eid.RowID AS wPenaltyDtlRID, NULL AS wPenaltySettleRID,af.wAgentCodeIn AS wAgentCodeIn
			,@sNow AS wCurDateTime,af.wFreezeRate AS wFreezeRate,eid.wCurrCode AS wCurrCode,eid.wFxRate AS wFxRate, ROUND(ISNULL(eid.wCurPenalty,0) * af.wFreezeRate, 2) AS wAmount, 
			ROUND(ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate,2) AS wAmountHKD, '' AS wType, 'O' AS wStatus, 0 AS wTotSettleAmt, 0 AS wTotSettleAmtHKD, eid.wUpdBy AS wUpdBy, eid.wUpdDt AS wUpdDt
			FROM  #tmpAgentFreezeRate af 
			INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
			INNER JOIN cteAlleIOUPenaltyDtl eid
			ON eid.RowID = tmp.RowID
		END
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
ExitSp:
	IF OBJECT_ID('tempdb..#tmpAgentFreezeRate') IS NOT NULL
	DROP TABLE #tmpAgentFreezeRate
	
	IF OBJECT_ID('tempdb..#tmpYearMonth') IS NOT NULL
	DROP TABLE #tmpYearMonth
	
	IF OBJECT_ID('tempdb..#tmpIOUPenatlyDtl') IS NOT NULL
	DROP TABLE #tmpIOUPenatlyDtl
	--*/
	--SELECT * FROM test.eIOUPenaltyAgentDtlTran eiadt

END

GO
