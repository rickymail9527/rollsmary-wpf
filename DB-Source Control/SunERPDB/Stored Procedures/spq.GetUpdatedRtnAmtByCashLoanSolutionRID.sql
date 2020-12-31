SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetUpdatedRtnAmtByCashLoanSolutionRID]
/*
	Description:
	************

	Remarks: 
	********
	現金借貸 -> 聯絡紀錄更新  -- 更新回本回息金額
	Example Execution:
	******************
	EXEC [spq].[GetUpdatedRtnAmtByCashLoanSolutionRID] 10000000010000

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
	--@pSolutionRID BIGINT = 10000000010000;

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


	;WITH cteMarkerAmt AS (
		SELECT 
			-- 'IOU',
			--SUM(eit.wAmount) AS Amt,
			--SUM(eit.wPenaltyRtnAmount) AS PenaltyRtnAmount,
			-- @sSolutionRID AS SolutionRID,
			SUM(eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)) AS RealRtnAmtHKD,
			SUM(eit.wPenaltyRtnAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1)) AS PenaltyRtnAmountHKD
		FROM RollsMary.dbo.eIOUTran eit
		INNER JOIN dbo.CashLoanSolution AS cls
			ON cls.RefNo = eit.wRefNo	
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		WHERE 
			cls.RowID = @sSolutionRID
			AND eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'R'	
			AND eit.wDate BETWEEN cls.StartDate AND cls.SolutionExpDate
	)
	SELECT 
	@sSolutionRID AS SolutionRID,
	ISNULL(cma.RealRtnAmtHKD, 0) AS RealRtnAmtHKD,
	ISNULL(cma.PenaltyRtnAmountHKD,0) AS PenaltyRtnAmountHKD
	FROM cteMarkerAmt AS cma


	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU


	

END
GO
