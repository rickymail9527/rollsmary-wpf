SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [util].[ReGenIOUPenaltyAgentDtlTran_ByDtlRID] (
	@pPenaltyDtlRID bigint = 0,
	@pPreview char(1) = 'Y'
	--exec [util].[ReGenIOUPenaltyAgentDtlTran] '2016-04-08', '201604','N'
	)
AS
BEGIN
	SET NOCOUNT ON;
	
	--計算凍結agent 的凍結rate
	CREATE TABLE #tmpAgentFreezeRate(
		wAgentCodeIn varchar(14),
		wPenaltyDtlRID bigint,
		wPenaltyRID BIGINT,
		wDate DATETIME,
		wFreezeRate numeric(12,6),
		wFreezeDtlRID bigint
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

	IF (@pPenaltyDtlRID  = 0) BEGIN
		RAISERROR ('Parameter missing', 11, 1)
		GOTO ExitSp
	END
	
	;WITH cteAllIOUPenaltyDtl AS (
	   SELECT RowID, wPenaltyRID, wDate, wRemainAmt, wIOURid, wMType, wYearMth, wStatus, wPenaltyDays, wCurPenalty FROM dbo.eIOUPenaltyDtl AS eipd
	   UNION ALL
	   SELECT RowID, wPenaltyRID, wDate, wRemainAmt, wIOURid, wMType, wYearMth, wStatus, wPenaltyDays, wCurPenalty FROM arch.vwIOUPenaltyDtl AS vipd
	)
	INSERT INTO #tmpIOUPenatlyDtl
	SELECT eid.RowID, eid.wPenaltyRID, eid.wDate, eid.wRemainAmt, eid.wIOURid, eid.wMType, eid.wYearMth
	FROM cteAllIOUPenaltyDtl eid
	WHERE eid.wStatus = 'A' AND eid.wPenaltyDays > 0 AND eid.wCurPenalty > 0
	AND eid.RowID = @pPenaltyDtlRID
	GROUP BY eid.wPenaltyRID, eid.wDate, eid.RowID, eid.wRemainAmt, eid.wIOURid, eid.wMType, eid.wYearMth
	ORDER BY eid.wDate,eid.wPenaltyRID
	
	--SELECT * FROM #tmpIOUPenatlyDtl
	
	DECLARE @sRecordCount int
	declare @sCTRowNo bigint = 0, @sNow datetime2(7) = GetDate()
	
	
	    --INSERT INTO #tmpAgentFreezeRate
	    --SELECT ectfd.wAgentCodeIn, eid.RowID, eid.wPenaltyRID, eid.wDate, (ISNULL(ectfd.wFreezeAmt,0) / ISNULL(eid.wRemainAmt,1))
	    --FROM #tmpIOUPenatlyDtl eid
	    --INNER JOIN dbo.eCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = eid.wIOURid AND ectfd.wIOUType = eid.wMType
	    --WHERE
	    --(eid.wDate >= wStartDate AND ((eid.wDate < ectfd.wEndDate AND ectfd.wEndDate <> ectfd.wStartDate) OR ectfd.wEndDate IS NULL) /*AND ectfd.wStartDate <> ectfd.wEndDate*/) AND (ISNULL(ectfd.wFreezeAmt,0) > 0) AND eid.wRemainAmt > 0
	    
	    ----agent 凍結 後的餘數, 歸公司
	    --INSERT INTO #tmpAgentFreezeRate
	    --SELECT '1000000000', eid.RowID, eid.wPenaltyRID, eid.wDate, 1 - ISNULL((SELECT SUM(tafr.wFreezeRate) FROM #tmpAgentFreezeRate tafr WHERE tafr.wPenaltyRID = eid.wPenaltyRID AND tafr.wDate = eid.wDate),0)
	    --FROM #tmpIOUPenatlyDtl eid 
		--WHERE 
		--	eid.wStatus = 'A' AND eid.wPenaltyDays > 0  AND eid.wCurPenalty > 0 
		;WITH cteAllCapitalTranFreezeDtl AS (
				SELECT RowID, wAgentCodeIn, wFreezeAmt, wIOURid, wIOUType, wStartDate, wEndDate FROM dbo.eCapitalTranFreezeDtl AS ectfd
				UNION ALL
				SELECT RowID, wAgentCodeIn, wFreezeAmt, wIOURid, wIOUType, wStartDate, wEndDate FROM arch.vwCapitalTranFreezeDtl AS vctfd
			)
		INSERT INTO #tmpAgentFreezeRate
            SELECT ectfd.wAgentCodeIn, eid.RowID, eid.wPenaltyRID, eid.wDate, ROUND((ISNULL(ectfd.wFreezeAmt,0) / (ISNULL(eid.wRemainAmt,1))),6,1), ectfd.RowID
	    FROM #tmpIOUPenatlyDtl eid
	    INNER JOIN cteAllCapitalTranFreezeDtl ectfd ON ectfd.wIOURid = eid.wIOURid AND ectfd.wIOUType = eid.wMType
	    WHERE
		(eid.wDate >= ectfd.wStartDate AND ((eid.wDate < ISNULL(ectfd.wEndDate,'2099-12-31') AND ISNULL(ectfd.wEndDate,'2099-12-31') <> ectfd.wStartDate) OR ectfd.wEndDate IS NULL)) AND eid.wRemainAmt > 0
	    
	    --agent 凍結 後的餘數, 歸公司
	    INSERT INTO #tmpAgentFreezeRate
				SELECT '1000000000', eid.RowID, eid.wPenaltyRID, eid.wDate, 1 - ISNULL((SELECT SUM(tafr.wFreezeRate) FROM #tmpAgentFreezeRate tafr WHERE tafr.wPenaltyRID = eid.wPenaltyRID AND tafr.wDate = eid.wDate),0),0
	    FROM #tmpIOUPenatlyDtl eid 
	    
	    ;WITH cteAlleIOUPenaltyDtl AS (
			SELECT RowID FROM dbo.eIOUPenaltyDtl AS eipd
			UNION ALL
			SELECT RowID FROM arch.vwIOUPenaltyDtl AS vipd
	    )
	    SELECT @sRecordCount = count(*) FROM #tmpAgentFreezeRate af 
	    		INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
	    		INNER JOIN cteAlleIOUPenaltyDtl eid
	    		ON eid.RowID = tmp.RowID
	    
	    CREATE TABLE #tmpIOUPenaltyAgentDtlTran(
					RowID bigint,
					wPenaltyRID bigint,
					wPenaltyDtlRID bigint,
					wPenaltySettleRID bigint,
					wAgentCodeIn varchar(14) ,
					wCurDateTime datetime2(7) ,
					wFreezeRate numeric(12, 6) ,
					wCurrCode varchar(3) ,
					wFxRate numeric(12, 6) ,
					wAmount numeric(18, 4) ,
					wAmountHKD numeric(18, 4) ,
					wType varchar(3) ,
					wStatus char(1),
					wTotSettleAmt numeric(18, 4),
					wTotSettleAmtHKD numeric(18, 4) ,
					wUpdBy bigint ,
					wUpdDt datetime2(7),
					wFreezeDtlRID bigint
				)

				;WITH cteAlleIOUPenaltyDtl AS (
				    SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM dbo.eIOUPenaltyDtl AS eipd
				    UNION ALL
				    SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM arch.vwIOUPenaltyDtl AS vipd
			     )
				INSERT INTO #tmpIOUPenaltyAgentDtlTran
					(RowID,wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,wCurDateTime,wFreezeRate,wCurrCode,wFxRate,wAmount,
					    wAmountHKD,wType,wStatus,wTotSettleAmt,wTotSettleAmtHKD,wUpdBy,wUpdDt, wFreezeDtlRID)
	    			SELECT -1, eid.wPenaltyRID, eid.RowID , NULL ,af.wAgentCodeIn 
	    					,@sNow ,af.wFreezeRate ,eid.wCurrCode ,eid.wFxRate , round(ISNULL(eid.wCurPenalty,0) * af.wFreezeRate, 0,1) , 
	    					ROUND(ISNULL(eid.wCurPenaltyHKD,0) * af.wFreezeRate,2) , '' , 'O' , 0 , 0 , eid.wUpdBy , eid.wUpdDt, af.wFreezeDtlRID
	    					FROM #tmpAgentFreezeRate af  
	    					INNER JOIN #tmpIOUPenatlyDtl tmp ON tmp.wPenaltyRID = af.wPenaltyRID AND tmp.wDate = af.wDate AND af.wPenaltyDtlRID = tmp.RowID
	    					INNER JOIN cteAlleIOUPenaltyDtl eid ON eid.RowID = tmp.RowID
	    					WHERE af.wFreezeRate > 0

					CREATE TABLE #tmpReCalCompPen(
						wPenaltyDtlRID bigint,
						wTotAmount numeric(18,4),
						wCurPenalty numeric(18,4),
						wAgentTotAmt numeric(18,4),
						wCompAmt numeric(18,4),
						wAgentTotAmtHKD numeric(18,4),
						wCompAmtHKD numeric(18,4)
					)
					
					;WITH cteAlleIOUPenaltyDtl AS (
					   SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM dbo.eIOUPenaltyDtl AS eipd
					   UNION ALL
					   SELECT RowID, wPenaltyRID, wCurrCode, wFxRate, wCurPenalty, wCurPenaltyHKD, wUpdBy, wUpdDt FROM arch.vwIOUPenaltyDtl AS vipd
				     )
					INSERT INTO #tmpReCalCompPen
					SELECT ea.wPenaltyDtlRID, SUM(ea.wAmount),eid.wCurPenalty, SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmount END), 
						eid.wCurPenalty - SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmount END),
						SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmountHKD END), 
						eid.wCurPenaltyHKD - SUM(CASE WHEN ea.wAgentCodeIn = '1000000000' THEN 0 ELSE ea.wAmountHKD END)
					FROM #tmpIOUPenaltyAgentDtlTran ea 
					INNER JOIN cteAlleIOUPenaltyDtl eid ON eid.RowID = ea.wPenaltyDtlRID
					WHERE 
					--ea.wPenaltyRID = '10000000049045' AND 
					ea.wType != 'ADJ'
					GROUP BY ea.wPenaltyDtlRID,eid.wCurPenalty,eid.wCurPenaltyHKD HAVING SUM(ea.wAmount) <> (SELECT eid.wCurPenalty FROM cteAlleIOUPenaltyDtl eid2 WHERE eid2.RowID = ea.wPenaltyDtlRID)

					UPDATE eiadt SET eiadt.wAmount = t.wCompAmt, eiadt.wAmountHKD = t.wCompAmtHKD
					FROM #tmpIOUPenaltyAgentDtlTran eiadt
					INNER JOIN #tmpReCalCompPen t ON eiadt.wPenaltyDtlRID = t.wPenaltyDtlRID
					WHERE eiadt.wAgentCodeIn = '1000000000' AND eiadt.wType != 'ADJ'
		
		IF @pPreview != 'Y' BEGIN
	    	exec spa.GetRowID_Mut 95, 'eIOUPenaltyAgentDtlTran', @sRecordCount, @sCTRowNo output
	    	set @sCTRowNo -= @sRecordCount
	    
			DELETE eiadt
			FROM dbo.eIOUPenaltyAgentDtlTran eiadt
			WHERE eiadt.wPenaltyDtlRID = @pPenaltyDtlRID

	    	INSERT INTO dbo.eIOUPenaltyAgentDtlTran
	    	(
	    	    RowID,wPenaltyRID,wPenaltyDtlRID,wPenaltySettleRID,wAgentCodeIn,wCurDateTime,
	    	    wFreezeRate,wCurrCode,wFxRate,wAmount,wAmountHKD,wType,wStatus,wTotSettleAmt,
	    	    wTotSettleAmtHKD,wUpdBy,wUpdDt, wFreezeDtlRID
	    	)
	    	SELECT (row_number() over (order by t.wAgentCodeIn)) + @sCTRowNo, t.wPenaltyRID AS wPenaltyRID, t.wPenaltyDtlRID AS wPenaltyDtlRID, t.wPenaltySettleRID AS wPenaltySettleRID, t.wAgentCodeIn AS wAgentCodeIn
					,t.wCurDateTime AS wCurDateTime, t.wFreezeRate AS wFreezeRate, t.wCurrCode AS wCurrCode, t.wFxRate AS wFxRate, t.wAmount AS wAmount, 
					t.wAmountHKD AS wAmountHKD, t.wType AS wType, t.wStatus AS wStatus, t.wTotSettleAmt AS wTotSettleAmt, t.wTotSettleAmtHKD AS wTotSettleAmtHKD, 
					t.wUpdBy AS wUpdBy, t.wUpdDt AS wUpdDt , t.wFreezeDtlRID AS wFreezeDtlRID
	    			FROM #tmpIOUPenaltyAgentDtlTran t
					WHERE t.wAmount > 0
	    END
	
		IF @pPreview = 'Y' BEGIN
	    	SELECT (row_number() over (order by t.wAgentCodeIn)) + @sCTRowNo, t.wPenaltyRID AS wPenaltyRID, t.wPenaltyDtlRID AS wPenaltyDtlRID, t.wPenaltySettleRID AS wPenaltySettleRID, t.wAgentCodeIn AS wAgentCodeIn
					,t.wCurDateTime AS wCurDateTime, t.wFreezeRate AS wFreezeRate, t.wCurrCode AS wCurrCode, t.wFxRate AS wFxRate, t.wAmount AS wAmount, 
					t.wAmountHKD AS wAmountHKD, t.wType AS wType, t.wStatus AS wStatus, t.wTotSettleAmt AS wTotSettleAmt, t.wTotSettleAmtHKD AS wTotSettleAmtHKD, 
					t.wUpdBy AS wUpdBy, t.wUpdDt AS wUpdDt , t.wFreezeDtlRID AS wFreezeDtlRID
	    			FROM #tmpIOUPenaltyAgentDtlTran t
					WHERE t.wAmount > 0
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
	
	IF OBJECT_ID('tempdb..#tmpIOUPenatlyDtl') IS NOT NULL
	DROP TABLE #tmpIOUPenatlyDtl

	IF OBJECT_ID('tempdb..#tmpIOUPenaltyAgentDtlTran') IS NOT NULL
	DROP TABLE #tmpIOUPenaltyAgentDtlTran

	IF OBJECT_ID('tempdb..#tmpReCalCompPen') IS NOT NULL
	DROP TABLE #tmpReCalCompPen
	--*/
	--SELECT * FROM test.eIOUPenaltyAgentDtlTran eiadt

END

GO
