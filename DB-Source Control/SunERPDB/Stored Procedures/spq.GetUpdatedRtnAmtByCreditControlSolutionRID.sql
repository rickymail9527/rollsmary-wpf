SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUpdatedRtnAmtByCreditControlSolutionRID]
/*
	Description:
	************

	Remarks: 
	********
	信貸聯絡紀錄更新  -- 更新回本回息金額
	OP#38842 修改欠M標籤回款計算方式 (拎走贏錢還M)
	Example Execution:
	******************
	EXEC [spq].[GetUpdatedRtnAmtByCreditControlSolutionRID] 95000000010256

	*/
     @pSolutionRID BIGINT
AS
BEGIN
	SET NOCOUNT ON;
    /*
	DECLARE @sResult TABLE
	(
		SolutionRID		BIGINT,
		RealRtnAmt		NUMERIC(18, 4),
		RealPenaltyRtnAmt NUMERIC(18, 4)
	)
	*/
	--DECLARE 		
	--@pSolutionRID BIGINT = 10000000010011;

	DECLARE 		
		@sSolutionRID	BIGINT = @pSolutionRID,
		@sToday			DATE = dbo.fnUTC8Now()


	
	CREATE TABLE #sCurrRate_IOU (
		CurrCode	VARCHAR(3),
		ToCurrCode	VARCHAR(3),
		FxRate		NUMERIC(12,6),
		RateType	CHAR(1)
	)

	--IOU相關用既CurrList
	INSERT INTO #sCurrRate_IOU
	(
	    CurrCode,
	    ToCurrCode,
	    FxRate,
	    RateType
	)	
	SELECT 
		wToCurr AS wCurrCode,
		wCurr AS wToCurrCode,
		1 / ISNULL(wFxRate,1) AS wFxRate,
		'D' AS wRateType
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD','', @sToday)

	CREATE TABLE #sMarkerAmt (
		RecType				VARCHAR(15),
		RealRtnAmt			NUMERIC(18, 4),
		RealPenaltyRtnAmt	NUMERIC(18, 4),
		RealRtnAmtHKD		NUMERIC(18, 4),
		RealPenaltyRtnAmtHKD NUMERIC(18, 4)
	)


	INSERT INTO #sMarkerAmt
	(
	    RecType,
	    RealRtnAmt,
	    RealPenaltyRtnAmt,
	    RealRtnAmtHKD,
	    RealPenaltyRtnAmtHKD
	)
	SELECT 
		'IOU',
		SUM(eit.wAmount) AS Amt,
		SUM(eit.wPenaltyRtnAmount) AS PenaltyRtnAmount,
		SUM(eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)) AS AmtHKD,
		SUM(eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)) AS PenaltyRtnAmountHKD
	FROM dbo.CreditControlSolutionRefIOU ccsri
	INNER JOIN RollsMary.dbo.eIOUTran eit
		ON ccsri.IOURefNo = eit.wRefNo
	INNER JOIN dbo.CreditControlSolution ccs
		ON ccs.RowID = ccsri.SolutionRID		
	LEFT JOIN #sCurrRate_IOU scr 
		ON eit.wCurrCode = scr.CurrCode
	WHERE 
		ccsri.SolutionRID = @sSolutionRID
		AND eit.wIOUType <> 'CH'
		AND RIGHT(eit.wTranType, 1) = 'R'	
		AND eit.wReturnType IN ('C', 'S', 'T')
		AND eit.wDate BETWEEN ccs.StartDate AND ccs.SolutionExpDate

	INSERT INTO #sMarkerAmt
	(
	    RecType,
	    RealRtnAmt,
	    RealPenaltyRtnAmt,
	    RealRtnAmtHKD,
	    RealPenaltyRtnAmtHKD
	)
	SELECT 
		'SPECIALIOU',
		SUM(esit.wAmount) AS Amt,
		SUM(esit.wPenaltyRtnAmount) AS PenaltyRtnAmount,
		SUM(esit.wAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1)) AS AmtHKD,
		SUM(esit.wPenaltyRtnAmount * ISNULL(CASE WHEN esit.wRateType = 'D' THEN scr.FxRate ELSE esit.wFxRate END, 1)) AS PenaltyRtnAmountHKD
	FROM dbo.CreditControlSolutionRefIOU ccsri
	INNER JOIN RollsMary.dbo.eSpecialIOUTran esit
		ON ccsri.IOURefNo = esit.wRefNo
	INNER JOIN dbo.CreditControlSolution ccs
		ON ccs.RowID = ccsri.SolutionRID
	LEFT JOIN #sCurrRate_IOU scr 
		ON esit.wCurrCode = scr.CurrCode
	WHERE 
		ccsri.SolutionRID = @sSolutionRID
		AND esit.wIOUType <> 'CH'
		AND RIGHT(esit.wTranType, 1) = 'R'	
		AND esit.wReturnType IN ('C', 'S', 'T')
		AND esit.wDate BETWEEN ccs.StartDate AND ccs.SolutionExpDate


	SELECT 
		@sSolutionRID AS SolutionRID, 
		ISNULL(SUM(RealRtnAmtHKD), 0) AS RealRtnAmt, 
		ISNULL(SUM(RealPenaltyRtnAmtHKD), 0) AS RealPenaltyRtnAmt
	FROM #sMarkerAmt

	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU

	IF OBJECT_ID('tempdb..#sMarkerAmt') IS NOT NULL
		DROP TABLE #sMarkerAmt
	

END
GO
