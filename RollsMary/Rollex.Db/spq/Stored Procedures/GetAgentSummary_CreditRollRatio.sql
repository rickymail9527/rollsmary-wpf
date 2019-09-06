
CREATE PROCEDURE [spq].[GetAgentSummary_CreditRollRatio]
(
	@pAgentCodeIn varchar(14),
	@pYear varchar(4),
	@pMonth varchar(2)
)
AS
BEGIN
	SET NOCOUNT ON

	/*
	DECLARE @sRtn TABLE(
		wAgentCodeIn varchar(14),
		wTotalCredit numeric(22,4),
		wTotalRolling numeric(22,4),
		wCreditRatio int
	)
	SELECT * FROM @sRtn RETURN 
	*/

	CREATE TABLE #sTmpLevelList (		
		wAgentCodeIn varchar(14),
		wLvlAgentCodeIn varchar(14),
		wShareLevel int,
		wLevel int
	)

	CREATE TABLE #tmpCreditTran(
		wAgentCodeIn varchar(14),
		wCreditAmt numeric(18,4), 
		wCreditCapitalAmt numeric(18,4), 
		wCapitalAmt numeric(18,4), 
		wMthInterestAmt numeric(18,4), 
		wForeignCapitalAmt numeric(18,4), 
		wMasterCasinoCreditAmt numeric(18,4), 
		wCashLoanAmt numeric(18,4), 
		wCreditAmtYellow numeric(18,4), 
		wCreditAmtForeign numeric(18,4)
	)

	Insert into #sTmpLevelList
	Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	From dbo.fnGetLevelListWithFilter(null, @pYear + @pMonth, 'N', 'Y','',@pAgentCodeIn,'0','Y')
	WHERE
		wLvlAgentCodeIn = @pAgentCodeIn

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH etcCreditTran AS (
		SELECT ect.wAgentCodeIn, ect.wCurrCode, ect.wCreditAmt, wCreditCapitalAmt, ect.wCapitalAmt, ect.wMthInterestAmt, 
			ect.wForeignCapitalAmt, ect.wMasterCasinoCreditAmt, ect.wCashLoanAmt, ect.wCreditAmtYellow, ect.wCreditAmtForeign
		FROM dbo.eCreditTran ect 
		WHERE ect.wAgentCodeIn = @pAgentCodeIn AND ect.wStatus = 'O'
	)
	INSERT INTO #tmpCreditTran
	(wAgentCodeIn, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMthInterestAmt, wForeignCapitalAmt, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign)
	SELECT ect.wAgentCodeIn, SUM(ect.wCreditAmt * scr.wFxRate) AS wCreditAmt, 
		SUM(wCreditCapitalAmt * scr.wFxRate) AS wCreditCapitalAmt, SUM(ect.wCapitalAmt * scr.wFxRate) AS wCapitalAmt, 
		SUM(ect.wMthInterestAmt * scr.wFxRate) AS wMthInterestAmt, SUM(ect.wForeignCapitalAmt * scr.wFxRate) AS wForeignCapitalAmt, 
		SUM(ect.wMasterCasinoCreditAmt * scr.wFxRate) AS wMasterCasinoCreditAmt, SUM(ect.wCashLoanAmt * scr.wFxRate) AS wCashLoanAmt, 
		SUM(ect.wCreditAmtYellow * scr.wFxRate) AS wCreditAmtYellow, SUM(ect.wCreditAmtForeign * scr.wFxRate) AS wCreditAmtForeign
	FROM etcCreditTran ect
	INNER JOIN #sCurrRate scr ON ect.wCurrCode = scr.wCurrCode
	GROUP BY ect.wAgentCodeIn

	--ect.wCreditAmt,ect.wCreditCapitalAmt,ect.wCreditAmtYellow, ect.wCreditAmtForeign

	DECLARE @sTotalRollingHKD numeric(22,4)
	DECLARE @sTotalCredit numeric(18,4)
	DECLARE @sCreditRatio int

	SELECT @sTotalCredit = wCreditAmt + wCreditCapitalAmt + wCreditAmtYellow + wCreditAmtForeign FROM #tmpCreditTran

	;WITH etcRollTran as (
		SELECT 
			ert.wAgentCodeIn, SUM(ertdr.wRollRatio) AS wRolling, ert.wCurrCode, msp.wYear, msp.wMonth
		FROM dbo.mSettlePeriod msp
		LEFT JOIN eRollTran ert ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
		LEFT JOIN dbo.eRollTranDtl ertd ON ertd.wTranNo = ert.wTranNo
		LEFT JOIN dbo.eRollTranDtlRatio ertdr ON ertdr.wReferRID = ertd.RowID
		WHERE --ert.wAgentCodeIn = @pAgentCodeIn
		     (/*@pAgentCodeIn = '' or */ert.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))
			 AND msp.wYear = @pYear AND msp.wMonth = @pMonth
			 AND ertdr.wRollTypeCode IN ('I','CI')
		GROUP BY ert.wAgentCodeIn, ert.wCurrCode, msp.wYear, msp.wMonth
	)
	SELECT @sTotalRollingHKD = ISNULL(SUM(wRolling * scr.wFxRate),0)
	FROM etcRollTran ert
	LEFT JOIN #sCurrRate scr ON ert.wCurrCode = scr.wCurrCode
	WHERE --ert.wAgentCodeIn = @pAgentCodeIn
		     (/*@pAgentCodeIn = '' or */ert.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList) OR ert.wAgentCodeIn IS NULL)
	AND ert.wYear = @pYear AND ert.wMonth = @pMonth
	
	IF ISNULL(@sTotalCredit, 0) = 0 BEGIN
		SET @sCreditRatio = 0
	END
	ELSE BEGIN
		SET @sCreditRatio = cast((@sTotalRollingHKD / @sTotalCredit) * 100 AS int)
	END	
		
	SELECT @pAgentCodeIn AS wAgentCodeIn, @sTotalCredit AS wTotalCredit, @sTotalRollingHKD AS wTotalRolling, @sCreditRatio AS wCreditRatio

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate
END