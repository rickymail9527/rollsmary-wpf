SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetPokerSettleComm]
   (
		@pYearMth VARCHAR(6) = '201907',
		@pAgentCodeIn VARCHAR(14)
		--@pShowSubLevel      AS VARCHAR(1)  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
    )
AS 

	--DECLARE 
	--@pYearMth VARCHAR(6) = '201907',
	--	@pAgentCodeIn VARCHAR(14),
	--	@pShowSubLevel      AS VARCHAR(1),  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)
	--	@pFromDate   AS DATETIME = NULL,
	--	@pToDate   AS DATETIME = NULL
BEGIN

	DECLARE @sCashCommRate NUMERIC(12,6), @sIOUCommRate NUMERIC(12,6)

	--DECLARE @sResult TABLE (
		--CompNo INT,
		--PokerDate DATE,
		--CurrCode VARCHAR(3),
		--AgentCodeIn VARCHAR(14),
		--UpLvlAgentCodeIn VARCHAR(14),
		--TotalCashAmt NUMERIC(18,4),
		--TotalIOUAmt NUMERIC(18,4),
		--TotalCashCommAmt NUMERIC(18,4),
		--TotalIOUCommAmt NUMERIC(18,4),
		--CashCommRate NUMERIC(12,6),
		--IOUCommRate NUMERIC(12,6),
		--IOURefNo VARCHAR(15)
	--)

	--SELECT * FROM @sResult
	--RETURN

	CREATE TABLE #tmpPokerAgentCommDtl(
		CompNo INT,
		PokerDate DATE,
		CurrCode VARCHAR(3),
		AgentCodeIn VARCHAR(14),
		UpLvlAgentCodeIn VARCHAR(14),
		TotalCashAmt NUMERIC(18,4),
		TotalIOUAmt NUMERIC(18,4),
		TotalCashCommAmt NUMERIC(18,4),
		TotalIOUCommAmt NUMERIC(18,4),
		CashCommRate NUMERIC(12,6),
		IOUCommRate NUMERIC(12,6),
		IOURefNo VARCHAR(15)
	)


	CREATE TABLE #tmpPokerCentreComm(
		RowID BIGINT,
		CashAmt NUMERIC(18,4),
		IOUAmt NUMERIC(18,4),
		CashCommAmt NUMERIC(18,4),
		IOUCommAmt NUMERIC(18,4),
		IOURefNo VARCHAR(15)
	)
	
	SELECT @sCashCommRate = CAST(wValue AS NUMERIC(12,6)) FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'POKER_CASH_COMMRATE'
	SELECT @sIOUCommRate = CAST(wValue AS NUMERIC(12,6)) FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'POKER_IOU_COMMRATE'
	
	SELECT pc.RowID,pc.CurrCode, pc.PokerAgentRollRID, pc.AgentCodeIn, pc.CompNo, pc.CageCodeIn, pc.CageDate, pc.CageShift, pc.Amount, pc.ChipAmt
	INTO #tmpPokerFundIn
	FROM dbo.PokerCentre pc 
	INNER JOIN Rollsmary.dbo.mSettlePeriod sp ON sp.wCompNo = pc.CompNo AND sp.wYear + sp.wMonth = @pYearMth
	WHERE pc.RecType = 'FUND_IN' AND pc.TranType <> 'DENY' AND pc.CageDate BETWEEN sp.wStartDate AND sp.wEndDate
	
	INSERT INTO #tmpPokerCentreComm
	(
	    RowID,
		CashAmt,
		IOUAmt,
	    CashCommAmt,
	    IOUCommAmt,
		IOURefNo
	)
	SELECT tpf.RowID, SUM(CASE WHEN RecType IN ('ECHIP_B','CASH') THEN pc.Amount ELSE 0 END) AS CashAmt,
		SUM(CASE WHEN RecType IN ('EIOU') THEN pc.Amount ELSE 0 END) AS IOUAmt,
		SUM(CASE WHEN RecType IN ('ECHIP_B','CASH') THEN pc.Amount * @sCashCommRate/100 ELSE 0 END) AS CashCommAmt,  
		SUM(CASE WHEN RecType IN ('EIOU') THEN pc.Amount * @sIOUCommRate/100 ELSE 0 END) AS IOUCommAmt , pc.TranRefNo
	FROM #tmpPokerFundIn tpf
	INNER JOIN dbo.PokerCentre pc ON pc.PokerCentreRID = tpf.RowID AND pc.AgentCodeIn = tpf.AgentCodeIn AND RecType IN ('ECHIP_B','CASH','EIOU')
	GROUP BY tpf.RowID, tpf.Amount, tpf.ChipAmt, pc.TranRefNo

	--******Agent02******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn02, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate02 / 100),SUM( pcc.IOUAmt * psi.CommRate02/100), 
	psc.CommRate02, psi.CommRate02, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	--WHERE (psc.AgentCodeIn02 <> '' OR psi.AgentCodeIn02 <> '')
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn02, psc.CommRate02, psi.CommRate02, ISNULL(pcc.IOURefNo,0)

	--******Agent03******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn03, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate03 / 100),SUM( pcc.IOUAmt * psi.CommRate03/100), 
	psc.CommRate03, psi.CommRate03, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE (psc.AgentCodeIn03 <> '' OR psi.AgentCodeIn03 <> '')
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn03, psc.CommRate03, psi.CommRate03, ISNULL(pcc.IOURefNo,0)

	--******Agent04******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn04, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate04 / 100),SUM( pcc.IOUAmt * psi.CommRate04/100), 
	psc.CommRate04, psi.CommRate04, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE (psc.AgentCodeIn04 <> '' OR psi.AgentCodeIn04 <> '')
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn04, psc.CommRate04, psi.CommRate04, ISNULL(pcc.IOURefNo,0)

	--******Agent05******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn05, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate05 / 100),SUM( pcc.IOUAmt * psi.CommRate05/100), 
	psc.CommRate05, psi.CommRate05, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.AgentCodeIn05 <> '' OR psi.AgentCodeIn05 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn05, psc.CommRate05, psi.CommRate05, ISNULL(pcc.IOURefNo,0)

	--******Agent06******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn06, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate06 / 100),SUM( pcc.IOUAmt * psi.CommRate06/100), 
	psc.CommRate06, psi.CommRate06, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.AgentCodeIn06 <> '' OR psi.AgentCodeIn06 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn06, psc.CommRate06, psi.CommRate06, ISNULL(pcc.IOURefNo,0)

	--******Agent07******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn07, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate07 / 100),SUM( pcc.IOUAmt * psi.CommRate07/100), 
	psc.CommRate07, psi.CommRate07, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.AgentCodeIn07 <> '' OR psi.AgentCodeIn07 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn07, psc.CommRate07, psi.CommRate07, ISNULL(pcc.IOURefNo,0)

	--******Agent08******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn08, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate08 / 100),SUM( pcc.IOUAmt * psi.CommRate08/100), 
	psc.CommRate08, psi.CommRate08, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.AgentCodeIn08 <> '' OR psi.AgentCodeIn08 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn08, psc.CommRate08, psi.CommRate08, ISNULL(pcc.IOURefNo,0)

	--******Agent09******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn09, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate09 / 100),SUM( pcc.IOUAmt * psi.CommRate09/100), 
	psc.CommRate09, psi.CommRate09, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.AgentCodeIn09 <> '' OR psi.AgentCodeIn09 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn09, psc.CommRate09, psi.CommRate09, ISNULL(pcc.IOURefNo,0)

	--******Agent10******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn10, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.CommRate10 / 100),SUM( pcc.IOUAmt * psi.CommRate10/100), 
	psc.CommRate10, psi.CommRate10, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.AgentCodeIn10 <> '' OR psi.AgentCodeIn10 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn10, psc.CommRate10, psi.CommRate10, ISNULL(pcc.IOURefNo,0)

	--******AgentIntreducer01******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn01, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.IntroCommRate01 / 100),SUM( pcc.IOUAmt * psi.IntroCommRate01/100), 
	psc.IntroCommRate01, psi.IntroCommRate01, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.IntroducerCodeIn01 <> '' OR psi.IntroducerCodeIn01 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn01, psc.IntroCommRate01, psi.IntroCommRate01, ISNULL(pcc.IOURefNo,0)

	--******AgentIntreducer02******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn02, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.IntroCommRate02 / 100),SUM( pcc.IOUAmt * psi.IntroCommRate02/100), 
	psc.IntroCommRate02, psi.IntroCommRate02, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.IntroducerCodeIn02 <> '' OR psi.IntroducerCodeIn02 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn02, psc.IntroCommRate02, psi.IntroCommRate02, ISNULL(pcc.IOURefNo,0)

	--******AgentIntreducer03******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn03, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.IntroCommRate03 / 100),SUM( pcc.IOUAmt * psi.IntroCommRate03/100), 
	psc.IntroCommRate03, psi.IntroCommRate03, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.IntroducerCodeIn03 <> '' OR psi.IntroducerCodeIn03 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn03, psc.IntroCommRate03, psi.IntroCommRate03, ISNULL(pcc.IOURefNo,0)

	--******AgentIntreducer04******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn04, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.IntroCommRate04 / 100),SUM( pcc.IOUAmt * psi.IntroCommRate04/100), 
	psc.IntroCommRate04, psi.IntroCommRate04, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.IntroducerCodeIn04 <> '' OR psi.IntroducerCodeIn04 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn04, psc.IntroCommRate04, psi.IntroCommRate04, ISNULL(pcc.IOURefNo,0)

	--******AgentIntreducer05******
	INSERT INTO #tmpPokerAgentCommDtl
	(
	    CompNo,
	    PokerDate,
		CurrCode,
	    AgentCodeIn,
	    UpLvlAgentCodeIn,
	    TotalCashAmt,
	    TotalIOUAmt,
	    TotalCashCommAmt,
	    TotalIOUCommAmt,
	    CashCommRate,
	    IOUCommRate,
	    IOURefNo
	)
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn05, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * psc.IntroCommRate05 / 100),SUM( pcc.IOUAmt * psi.IntroCommRate05/100), 
	psc.IntroCommRate05, psi.IntroCommRate05, ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.Status = 'O' AND psc.EffectYearMth < @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth > @pYearMth) AND psc.RollTypeCode = 'C'
	LEFT JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.Status = 'O' AND psi.EffectYearMth < @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth > @pYearMth) AND psi.RollTypeCode = 'C'
	WHERE psc.IntroducerCodeIn05 <> '' OR psi.IntroducerCodeIn05 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn05, psc.IntroCommRate05, psi.IntroCommRate05, ISNULL(pcc.IOURefNo,0)
	
	--SELECT * FROM #tmpPokerAgentCommDtl

	SELECT pacd.CompNo,
		mc.wCName AS CompCName,
	    MAX(pacd.PokerDate) AS PokerDate,
		pacd.CurrCode,
	    pacd.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCode_Display,
		ma.wCName AS AgentCName,
	    ISNULL(pacd.UpLvlAgentCodeIn,pacd.AgentCodeIn) AS UpLvlAgentCodeIn,
		upma.wAgentCode_Display AS UpAgentCode_Display,
		upma.wCName AS UpAgentCName,
	    SUM(ISNULL(pacd.TotalCashAmt,0)) AS TotalCashAmt,
	    SUM(ISNULL(pacd.TotalIOUAmt,0)) AS TotalIOUAmt,
	    SUM(ISNULL(pacd.TotalCashCommAmt,0)) AS TotalCashCommAmt,
	    SUM(ISNULL(pacd.TotalIOUCommAmt,0)) AS TotalIOUCommAmt,
	    ISNULL(pacd.CashCommRate,0) AS CashCommRate,
	    ISNULL(pacd.IOUCommRate,0) AS IOUCommRate,
	    pacd.IOURefNo,
		ISNULL(eit.wBorrower,'') AS Borrower
	FROM #tmpPokerAgentCommDtl pacd
	INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pacd.CompNo
	INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = pacd.AgentCodeIn
	LEFT JOIN RollsMary.dbo.mAgent AS upma ON upma.wAgentCodeIn = ISNULL(pacd.UpLvlAgentCodeIn, pacd.AgentCodeIn)
	LEFT JOIN RollsMary.dbo.eIOUTran AS eit ON eit.wTranType = 'PO' AND eit.wRefNo = pacd.IOURefNo
	WHERE (pacd.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') 
	GROUP BY pacd.CompNo, mc.wCName,
		pacd.CurrCode,
	    pacd.AgentCodeIn,
		ma.wAgentCode_Display,
		ma.wCName,
	    pacd.UpLvlAgentCodeIn,
		upma.wAgentCode_Display,
		upma.wCName,
	    pacd.CashCommRate,
	    pacd.IOUCommRate,
	    pacd.IOURefNo,
		eit.wBorrower
	ORDER BY MAX(pacd.PokerDate)
	
	 IF OBJECT_ID('tempdb..#tmpPokerFundIn') IS NOT NULL
	 DROP TABLE #tmpPokerFundIn

	 IF OBJECT_ID('tempdb..#tmpPokerCentreComm') IS NOT NULL
	 DROP TABLE #tmpPokerCentreComm

	 IF OBJECT_ID('tempdb..#tmpPokerAgentCommDtl') IS NOT NULL
	 DROP TABLE #tmpPokerAgentCommDtl
END;
				





GO
