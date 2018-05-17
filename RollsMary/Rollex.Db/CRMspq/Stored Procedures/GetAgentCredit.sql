
CREATE PROCEDURE [CRMspq].[GetAgentCredit]
(
	@pAgentCodeIn varchar(14)
)
AS
BEGIN
	SET NOCOUNT ON
	/*
	DECLARE @sRtn TABLE(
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
	SELECT * FROM @sRtn sr RETURN
	*/

	--CREATE TABLE #sTmpLevelList (		
	--	wAgentCodeIn varchar(14),
	--	wLvlAgentCodeIn varchar(14),
	--	wShareLevel int,
	--	wLevel int
	--)

	--Insert into #sTmpLevelList
	--Select wAgentCodeIn, wLvlAgentCodeIn, 0 as wShareLevel, 0 as wLevel
	--From dbo.fnGetLevelListWithFilter(null, @pYaerMonth, 'N', 'N','',@pAgentCodeIn,'0','Y')
	--WHERE
	--	--wLvlAgentCodeIn = @pAgentCodeIn
	--	((@pShowSubLevel = 'N' And wAgentCodeIn = wLvlAgentCodeIn And wLvlAgentCodeIn = @pAgentCodeIn) Or
	--	(@pShowSubLevel In ('Y') And wLvlAgentCodeIn = @pAgentCodeIn))

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now())

	;WITH etcCreditTran AS (
		SELECT ect.wAgentCodeIn, ect.wCurrCode, ect.wCreditAmt, wCreditCapitalAmt, ect.wCapitalAmt, ect.wMthInterestAmt, 
			ect.wForeignCapitalAmt, ect.wMasterCasinoCreditAmt, ect.wCashLoanAmt, ect.wCreditAmtYellow, ect.wCreditAmtForeign
		FROM dbo.eCreditTran ect 
		WHERE ect.wAgentCodeIn = @pAgentCodeIn AND ect.wStatus = 'O'
	)
	SELECT ect.wAgentCodeIn, SUM(ect.wCreditAmt * scr.wFxRate) AS wCreditAmt, 
		SUM(wCreditCapitalAmt * scr.wFxRate) AS wCreditCapitalAmt, SUM(ect.wCapitalAmt * scr.wFxRate) AS wCapitalAmt, 
		SUM(ect.wMthInterestAmt * scr.wFxRate) AS wMthInterestAmt, SUM(ect.wForeignCapitalAmt * scr.wFxRate) AS wForeignCapitalAmt, 
		SUM(ect.wMasterCasinoCreditAmt * scr.wFxRate) AS wMasterCasinoCreditAmt, SUM(ect.wCashLoanAmt * scr.wFxRate) AS wCashLoanAmt, 
		SUM(ect.wCreditAmtYellow * scr.wFxRate) AS wCreditAmtYellow, SUM(ect.wCreditAmtForeign * scr.wFxRate) AS wCreditAmtForeign
	FROM etcCreditTran ect
	INNER JOIN #sCurrRate scr ON ect.wCurrCode = scr.wCurrCode
	GROUP BY ect.wAgentCodeIn

	--SELECT mai.wAgentCodeIn, mai.wCurrCode, mai.wOutstanding, mai.wFxRate, mai.wCurDateTime, mai.wCheckOutDateTime, 
	--	mai.wCreditDay, mai.wMType, mai.wTranType, mai.wOverdue, mai.wBadDebt, mai.wFreezeAmt, mai.wRateType
	--FROM dbo.mAgentIOU mai
	--WHERE ert.wAgentCodeIn = @pAgentCodeIn
		     --(@pAgentCodeIn = '' or mai.wAgentCodeIn in (SELECT wAgentCodeIn FROM #sTmpLevelList))

	IF OBJECT_ID('tempdb..#sCurrRate') IS NOT NULL
	DROP TABLE #sCurrRate

END