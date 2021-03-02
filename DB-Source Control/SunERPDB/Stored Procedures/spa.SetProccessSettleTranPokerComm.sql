SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spa].[SetProccessSettleTranPokerComm]
   (
		@pMainCompNo			INT,
		@pYearMth VARCHAR(6) = '201907',
		@pAgentCodeIn VARCHAR(14),
		@pReturnResultSet CHAR(1),-- Y/N
		@pIsTryRun CHAR(1), -- Y/N
		@pErrCode				INT = 0 OUTPUT,
		@pErrMsg				NVARCHAR(200) OUTPUT
		--@pShowSubLevel      AS VARCHAR(1)  -- N = 單一 / Y = 包括下線 (顯示下線名) / G = 包括下線 (不顯示下線名)

		--EXEC spa.SetProccessSettleTranPokerComm 99, '201909', '', 'Y', 'Y',0,''
    )
AS
--DECLARE
--		@pMainCompNo			INT = 99,
--		@pYearMth VARCHAR(6) = '201808',
--		@pAgentCodeIn VARCHAR(14) = '4000029614',
--		@pReturnResultSet CHAR(1) = 'Y',
--		@pIsTryRun CHAR(1) = 'Y',
--		@pErrCode				INT = 0,
--		@pErrMsg				NVARCHAR(200)
 
BEGIN
	
	DECLARE @sCashCommRate NUMERIC(12,6), @sIOUCommRate NUMERIC(12,6)

	DECLARE @sBeginTranCount		INT = 0,
			@sNow					DATETIME2 = dbo.fnUTC8Now()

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

	CREATE TABLE #tmpPokerSettleItemSet (
		CompNo INT NOT NULL,
		AgentCodeIn VARCHAR(14) NULL,
		CompCodeIn VARCHAR(10) NULL,
		AgentCodeIn01 VARCHAR(14) NULL,
		AgentCodeIn02 VARCHAR(14) NULL,
		AgentCodeIn03 VARCHAR(14) NULL,
		AgentCodeIn04 VARCHAR(14) NULL,
		AgentCodeIn05 VARCHAR(14) NULL,
		AgentCodeIn06 VARCHAR(14) NULL,
		AgentCodeIn07 VARCHAR(14) NULL,
		AgentCodeIn08 VARCHAR(14) NULL,
		AgentCodeIn09 VARCHAR(14) NULL,
		AgentCodeIn10 VARCHAR(14) NULL,
		IntroducerCodeIn01 VARCHAR(14) NULL,
		IntroducerCodeIn02 VARCHAR(14) NULL,
		IntroducerCodeIn03 VARCHAR(14) NULL,
		IntroducerCodeIn04 VARCHAR(14) NULL,
		IntroducerCodeIn05 VARCHAR(14) NULL,
		RollTypeCode VARCHAR(5) NULL,
		CompCommRate NUMERIC(18, 4) NULL,
		CommRate01 NUMERIC(18, 4) NULL,
		CommRate02 NUMERIC(18, 4) NULL,
		CommRate03 NUMERIC(18, 4) NULL,
		CommRate04 NUMERIC(18, 4) NULL,
		CommRate05 NUMERIC(18, 4) NULL,
		CommRate06 NUMERIC(18, 4) NULL,
		CommRate07 NUMERIC(18, 4) NULL,
		CommRate08 NUMERIC(18, 4) NULL,
		CommRate09 NUMERIC(18, 4) NULL,
		CommRate10 NUMERIC(18, 4) NULL,
		IntroCommRate01 NUMERIC(18, 4) NULL,
		IntroCommRate02 NUMERIC(18, 4) NULL,
		IntroCommRate03 NUMERIC(18, 4) NULL,
		IntroCommRate04 NUMERIC(18, 4) NULL,
		IntroCommRate05 NUMERIC(18, 4) NULL,
		CurrCode VARCHAR(3),
		CageCodeIn VARCHAR(14),
		FxRate NUMERIC(12, 6)
	)

	CREATE TABLE #tmpAgentGroup (
		AgentCodeIn VARCHAR(14),
		CompNo int
	)
	
	SELECT @sCashCommRate = CAST(wValue AS NUMERIC(12,6)) FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'POKER_CASH_COMMRATE'
	SELECT @sIOUCommRate = CAST(wValue AS NUMERIC(12,6)) FROM Rollsmary.dbo.mSysTable WHERE wItemCode = 'POKER_IOU_COMMRATE'
	
	SELECT pc.RowID,pc.CurrCode, pc.PokerAgentRollRID, pc.AgentCodeIn, pc.CompNo, pc.CageCodeIn, pc.CageDate, pc.CageShift, pc.Amount, pc.ChipAmt
	INTO #tmpPokerFundIn
	FROM dbo.PokerCentre pc 
	INNER JOIN Rollsmary.dbo.mSettlePeriod sp ON sp.wCompNo = pc.CompNo AND sp.wCageCodeIn = pc.CageCodeIn AND sp.wYear + sp.wMonth = @pYearMth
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

	INSERT INTO #tmpAgentGroup
	(
	    AgentCodeIn,
		CompNo
	)
	SELECT pf.AgentCodeIn, pf.CompNo FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	GROUP BY pf.AgentCodeIn,pf.CompNo

	INSERT INTO #tmpPokerSettleItemSet
	(
	    CompNo,AgentCodeIn,CompCodeIn,AgentCodeIn01,AgentCodeIn02,AgentCodeIn03,AgentCodeIn04,AgentCodeIn05,AgentCodeIn06,AgentCodeIn07,AgentCodeIn08,AgentCodeIn09,AgentCodeIn10,
		IntroducerCodeIn01,IntroducerCodeIn02,IntroducerCodeIn03,IntroducerCodeIn04,IntroducerCodeIn05,RollTypeCode,CompCommRate,CommRate01,CommRate02,CommRate03,CommRate04,
		CommRate05,CommRate06,CommRate07,CommRate08,CommRate09,CommRate10,IntroCommRate01,IntroCommRate02,IntroCommRate03,IntroCommRate04,IntroCommRate05,CurrCode,CageCodeIn,FxRate
	)SELECT tag.CompNo,tag.AgentCodeIn,CompCodeIn,AgentCodeIn01,AgentCodeIn02,AgentCodeIn03,AgentCodeIn04,AgentCodeIn05,AgentCodeIn06,AgentCodeIn07,AgentCodeIn08,AgentCodeIn09,AgentCodeIn10,
		IntroducerCodeIn01,IntroducerCodeIn02,IntroducerCodeIn03,IntroducerCodeIn04,IntroducerCodeIn05,RollTypeCode,CompCommRate,CommRate01,CommRate02,CommRate03,CommRate04,
		CommRate05,CommRate06,CommRate07,CommRate08,CommRate09,CommRate10,IntroCommRate01,IntroCommRate02,IntroCommRate03,IntroCommRate04,IntroCommRate05,CurrCode,CageCodeIn,FxRate
	FROM #tmpAgentGroup tag 
	INNER JOIN dbo.PokerSettleItemSet psc ON psc.AgentCodeIn = tag.AgentCodeIn AND psc.Status IN ('C') AND psc.EffectYearMth <= @pYearMth 
		AND (psc.ExpireYearMth = '' OR psc.ExpireYearMth >= @pYearMth) AND psc.RollTypeCode = 'C' AND psc.CompNo = tag.CompNo

	INSERT INTO #tmpPokerSettleItemSet
	(
	    CompNo,AgentCodeIn,CompCodeIn,AgentCodeIn01,AgentCodeIn02,AgentCodeIn03,AgentCodeIn04,AgentCodeIn05,AgentCodeIn06,AgentCodeIn07,AgentCodeIn08,AgentCodeIn09,AgentCodeIn10,
		IntroducerCodeIn01,IntroducerCodeIn02,IntroducerCodeIn03,IntroducerCodeIn04,IntroducerCodeIn05,RollTypeCode,CompCommRate,CommRate01,CommRate02,CommRate03,CommRate04,
		CommRate05,CommRate06,CommRate07,CommRate08,CommRate09,CommRate10,IntroCommRate01,IntroCommRate02,IntroCommRate03,IntroCommRate04,IntroCommRate05,CurrCode,CageCodeIn,FxRate
	)SELECT tag.CompNo,tag.AgentCodeIn,CompCodeIn,AgentCodeIn01,AgentCodeIn02,AgentCodeIn03,AgentCodeIn04,AgentCodeIn05,AgentCodeIn06,AgentCodeIn07,AgentCodeIn08,AgentCodeIn09,AgentCodeIn10,
		IntroducerCodeIn01,IntroducerCodeIn02,IntroducerCodeIn03,IntroducerCodeIn04,IntroducerCodeIn05,RollTypeCode,CompCommRate,CommRate01,CommRate02,CommRate03,CommRate04,
		CommRate05,CommRate06,CommRate07,CommRate08,CommRate09,CommRate10,IntroCommRate01,IntroCommRate02,IntroCommRate03,IntroCommRate04,IntroCommRate05,CurrCode,CageCodeIn,FxRate
	FROM #tmpAgentGroup tag 
	INNER JOIN dbo.PokerSettleItemSet psi ON psi.AgentCodeIn = tag.AgentCodeIn AND psi.Status IN ('C') AND psi.EffectYearMth <= @pYearMth 
		AND (psi.ExpireYearMth = '' OR psi.ExpireYearMth >= @pYearMth) AND psi.RollTypeCode = 'I' AND psi.CompNo = tag.CompNo

	--SELECT * FROM #tmpPokerSettleItemSet WHERE AgentCodeIn = @pAgentCodeIn

	--******CompCodeIn******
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.CompCodeIn, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CompCommRate,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CompCommRate,0)/100), 
	ISNULL(psc.CompCommRate,0), ISNULL(psi.CompCommRate,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
	WHERE (psc.CompCodeIn <> '' OR psi.CompCodeIn <> '')
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.CompCodeIn, psc.CompCommRate, psi.CompCommRate, ISNULL(pcc.IOURefNo,0)

	--******Agent01******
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn01, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate01,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate01,0)/100), 
	ISNULL(psc.CommRate01,0), ISNULL(psi.CommRate01,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
	WHERE (psc.AgentCodeIn01 <> '' OR psi.AgentCodeIn01 <> '')
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn01, psc.CommRate01, psi.CommRate01, ISNULL(pcc.IOURefNo,0)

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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn02, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate02,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate02,0)/100), 
	ISNULL(psc.CommRate02,0), ISNULL(psi.CommRate02,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
	WHERE (psc.AgentCodeIn02 <> '' OR psi.AgentCodeIn02 <> '')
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn03, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate03,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate03,0)/100), 
	ISNULL(psc.CommRate03,0), ISNULL(psi.CommRate03,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn04, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate04,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate04,0)/100), 
	ISNULL(psc.CommRate04,0), ISNULL(psi.CommRate04,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
		LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn05, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate05,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate05,0)/100), 
	ISNULL(psc.CommRate05,0), ISNULL(psi.CommRate05,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn06, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate06,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate06,0)/100), 
	ISNULL(psc.CommRate06,0), ISNULL(psi.CommRate06,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn07, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate07,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate07,0)/100), 
	ISNULL(psc.CommRate07,0), ISNULL(psi.CommRate07,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn08, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate08,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate08,0)/100), 
	ISNULL(psc.CommRate08,0), ISNULL(psi.CommRate08,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn09, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate09,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate09,0)/100), 
	ISNULL(psc.CommRate09,0), ISNULL(psi.CommRate09,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.AgentCodeIn10, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.CommRate10,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.CommRate10,0)/100), 
	ISNULL(psc.CommRate10,0), ISNULL(psi.CommRate10,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn01, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.IntroCommRate01,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.IntroCommRate01,0)/100), 
	ISNULL(psc.IntroCommRate01,0), ISNULL(psi.IntroCommRate01,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn02, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.IntroCommRate02,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.IntroCommRate02,0)/100), 
	ISNULL(psc.IntroCommRate02,0), ISNULL(psi.IntroCommRate02,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn03, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.IntroCommRate03,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.IntroCommRate03,0)/100), 
	ISNULL(psc.IntroCommRate03,0), ISNULL(psi.IntroCommRate03,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn04, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.IntroCommRate04,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.IntroCommRate04,0)/100), 
	ISNULL(psc.IntroCommRate04,0), ISNULL(psi.IntroCommRate04,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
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
	SELECT pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn05, SUM(pcc.CashAmt), SUM(pcc.IOUAmt), SUM(pcc.CashAmt * ISNULL(psc.IntroCommRate05,0) / 100),SUM( pcc.IOUAmt * ISNULL(psi.IntroCommRate05,0)/100), 
	ISNULL(psc.IntroCommRate05,0), ISNULL(psi.IntroCommRate05,0), ISNULL(pcc.IOURefNo,0)
	FROM #tmpPokerCentreComm pcc 
	INNER JOIN #tmpPokerFundIn pf ON pcc.RowID = pf.RowID
	LEFT JOIN #tmpPokerSettleItemSet psc ON psc.AgentCodeIn = pf.AgentCodeIn AND psc.RollTypeCode = 'C' AND psc.CompNo = pf.CompNo AND psc.CageCodeIn = pf.CageCodeIn
	LEFT JOIN #tmpPokerSettleItemSet psi ON psi.AgentCodeIn = pf.AgentCodeIn AND psi.RollTypeCode = 'I' AND psi.CompNo = pf.CompNo AND psi.CageCodeIn = pf.CageCodeIn
	WHERE psc.IntroducerCodeIn05 <> '' OR psi.IntroducerCodeIn05 <> ''
	GROUP BY pf.CompNo, pf.CageDate, pf.CurrCode, pf.AgentCodeIn, psc.IntroducerCodeIn05, psc.IntroCommRate05, psi.IntroCommRate05, ISNULL(pcc.IOURefNo,0)
	
	--SELECT * FROM #tmpPokerAgentCommDtl WHERE AgentCodeIn = @pAgentCodeIn

	BEGIN TRY
	
		IF @sBeginTranCount = 0 BEGIN
			BEGIN TRAN
		END

		DECLARE @sSettleTranPokerCommXML XML

		SELECT @sSettleTranPokerCommXML = (
    		SELECT 
				0 AS RowID,
				CompNo AS wCompNo,
				PokerDate AS wPokerDate,
				@pYearMth AS wYearMth,
				CurrCode AS wCurrCode,
				AgentCodeIn AS wAgentCodeIn,
				ISNULL(UpLvlAgentCodeIn,AgentCodeIn) AS wUpLvlAgentCodeIn,
				ISNULL(TotalCashAmt,0) AS wTotalCashAmt,
				ISNULL(TotalIOUAmt,0) AS wTotalIOUAmt,
				ISNULL(TotalCashCommAmt,0) AS wTotalCashCommAmt,
				ISNULL(TotalIOUCommAmt,0) AS wTotalIOUCommAmt,
				ISNULL(CashCommRate,0) AS wCashCommRate,
				ISNULL(IOUCommRate,0) AS wIOUCommRate,
				IOURefNo AS wIOURefNo,
				@sNow AS wCurDateTime,
				0 AS wUpdBy,
				@sNow AS wUpdDt,
				'I' AS RecordState
			FROM 
        		#tmpPokerAgentCommDtl pacd 
			WHERE (pacd.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') 	
			FOR XML RAW('Record'), ROOT('DataSet'))
		
		IF @pIsTryRun = 'Y' BEGIN
			
			DELETE stpc 
			FROM RollsMary.dbo.eSettleTranPokerComm_TryRun AS stpc
			WHERE wYearMth = @pYearMth AND (@pAgentCodeIn = wAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')

			EXEC RollsMary.spa.SetSettleTranPokerComm_TryRun
						@pXML = @sSettleTranPokerCommXML,
						@pMainCompNo = @pMainCompNo,
						@pNonceToken = '', 
						@pErrCode = @pErrCode OUTPUT,	
						@pErrMsg = @pErrMsg OUTPUT

						--SELECT @pErrMsg

		END
		ELSE IF @pIsTryRun = 'N' BEGIN 
			EXEC RollsMary.spa.SetSettleTranPokerComm
						@pXML = @sSettleTranPokerCommXML,
						@pMainCompNo = @pMainCompNo,
						@pNonceToken = '', 
						@pErrCode = @pErrCode OUTPUT,	
						@pErrMsg = @pErrMsg OUTPUT
		END 

		IF @pReturnResultSet = 'Y' BEGIN
			SELECT CompNo AS wCompNo,
				PokerDate AS wPokerDate,
				CurrCode AS wCurrCode,
				AgentCodeIn AS wAgentCodeIn,
				UpLvlAgentCodeIn AS wUpLvlAgentCodeIn,
				TotalCashAmt AS wTotalCashAmt,
				TotalIOUAmt AS wTotalIOUAmt,
				TotalCashCommAmt AS wTotalCashCommAmt,
				TotalIOUCommAmt AS wTotalIOUCommAmt,
				CashCommRate AS wCashCommRate,
				IOUCommRate AS wIOUCommRate,
				IOURefNo AS wIOURefNo
			FROM #tmpPokerAgentCommDtl tpac	
			WHERE (tpac.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')     
			ORDER BY tpac.PokerDate, tpac.IOURefNo, tpac.AgentCodeIn, tpac.UpLvlAgentCodeIn

		END

		--SELECT pacd.CompNo,
		--	mc.wCName AS CompCName,
		--    MAX(pacd.PokerDate) AS PokerDate,
		--	pacd.CurrCode,
		--    pacd.AgentCodeIn,
		--	ma.wAgentCode_Display AS AgentCode_Display,
		--	ma.wCName AS AgentCName,
		--    ISNULL(pacd.UpLvlAgentCodeIn,pacd.AgentCodeIn) AS UpLvlAgentCodeIn,
		--	upma.wAgentCode_Display AS UpAgentCode_Display,
		--	upma.wCName AS UpAgentCName,
		--    SUM(ISNULL(pacd.TotalCashAmt,0)) AS TotalCashAmt,
		--    SUM(ISNULL(pacd.TotalIOUAmt,0)) AS TotalIOUAmt,
		--    SUM(ISNULL(pacd.TotalCashCommAmt,0)) AS TotalCashCommAmt,
		--    SUM(ISNULL(pacd.TotalIOUCommAmt,0)) AS TotalIOUCommAmt,
		--    ISNULL(pacd.CashCommRate,0) AS CashCommRate,
		--    ISNULL(pacd.IOUCommRate,0) AS IOUCommRate,
		--    pacd.IOURefNo,
		--	ISNULL(eit.wBorrower,'') AS Borrower
		--FROM #tmpPokerAgentCommDtl pacd
		--INNER JOIN RollsMary.dbo.mCompany AS mc ON mc.wCompNo = pacd.CompNo
		--INNER JOIN RollsMary.dbo.mAgent AS ma ON ma.wAgentCodeIn = pacd.AgentCodeIn
		--LEFT JOIN RollsMary.dbo.mAgent AS upma ON upma.wAgentCodeIn = ISNULL(pacd.UpLvlAgentCodeIn, pacd.AgentCodeIn)
		--LEFT JOIN RollsMary.dbo.eIOUTran AS eit ON eit.wTranType = 'PO' AND eit.wRefNo = pacd.IOURefNo
		--WHERE (pacd.AgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '') 
		--GROUP BY pacd.CompNo, mc.wCName,
		--	pacd.CurrCode,
		--    pacd.AgentCodeIn,
		--	ma.wAgentCode_Display,
		--	ma.wCName,
		--    pacd.UpLvlAgentCodeIn,
		--	upma.wAgentCode_Display,
		--	upma.wCName,
		--    pacd.CashCommRate,
		--    pacd.IOUCommRate,
		--    pacd.IOURefNo,
		--	eit.wBorrower
		--ORDER BY MAX(pacd.PokerDate)

		IF @sBeginTranCount = 0 AND @@trancount > 0 BEGIN
    		COMMIT
		END

    END TRY
	BEGIN CATCH
		DECLARE 
        	@sErrorNum INT, 
            @sCatchErrorMessage NVARCHAR(4000), 
            @xstate INT,
            @sProcedureName VARCHAR(100),
            @sRtnCodeLog INT,
            @sErrMessageLog NVARCHAR(4000)
        
		SELECT 
        	@sErrorNum = ERROR_NUMBER(), 
            @sCatchErrorMessage = ERROR_MESSAGE(), 
            @xstate = XACT_STATE(), 
            @sProcedureName = OBJECT_NAME(@@PROCID)
		
        IF ISNULL(@pErrCode, 0) = 0 BEGIN
        	SET @pErrCode = 999;
        END
        SET @pErrMsg = CONCAT(@pErrMsg, CHAR(10), '(', @sErrorNum, ') ', @sCatchErrorMessage);
		
        IF @sBeginTranCount = 0 AND (@xstate = 1 OR @xstate = -1) BEGIN
			-- transaction created within this sp
            ROLLBACK;
		END
        
        -- Write Log
  		EXEC spa.WriteErrorLog @pMainCompNo, @pMainCompNo, @sProcedureName, @pErrMsg, @sRtnCodeLog OUTPUT, @sErrMessageLog OUTPUT
    END CATCH

	 IF OBJECT_ID('tempdb..#tmpPokerFundIn') IS NOT NULL
	 DROP TABLE #tmpPokerFundIn

	 IF OBJECT_ID('tempdb..#tmpPokerCentreComm') IS NOT NULL
	 DROP TABLE #tmpPokerCentreComm

	 IF OBJECT_ID('tempdb..#tmpPokerAgentCommDtl') IS NOT NULL
	 DROP TABLE #tmpPokerAgentCommDtl

	 IF OBJECT_ID('tempdb..#tmpPokerSettleItemSet') IS NOT NULL
	 DROP TABLE #tmpPokerSettleItemSet 

	 IF OBJECT_ID('tempdb..#tmpAgentGroup') IS NOT NULL
	 DROP TABLE #tmpAgentGroup 
END;
				






GO
