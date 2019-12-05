SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetAgentSummary_CreditRollRatio_Offline]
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
	From RollsMary.dbo.fnGetLevelListWithFilter(null, @pYear + @pMonth, 'N', 'Y','',@pAgentCodeIn,'0','Y')
	WHERE
		wLvlAgentCodeIn = @pAgentCodeIn

	SELECT wCurr AS wCurrCode, wToCurr AS wToCurrCode, wFxRate, 'D' AS wRateType INTO #sCurrRate FROM RollsMary.dbo.fnGetCurrListByDate('','HKD', dbo.fnUTC8Now());

	--Get SettlePeriod
	WITH cteAllWriteSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary_Offline.dbo.mSettlePeriod msp
	), cteAllReadSettlePeriod AS (
		SELECT msp.RowID, msp.wCompNo, msp.wCageCodeIn, msp.wPeriodCodeIn, msp.wYear, msp.wMonth, msp.wPeriod, msp.wStartDate, msp.wEndDate, msp.wStartDateTime, msp.wEndDateTime, msp.wUpdBy, msp.wUpdDt
		FROM RollsMary.dbo.mSettlePeriod msp
		LEFT JOIN cteAllWriteSettlePeriod wsp
		ON wsp.wCompNo = msp.wCompNo
		AND wsp.wCageCodeIn = msp.wCageCodeIn
		AND wsp.wPeriodCodeIn = msp.wPeriodCodeIn
		WHERE wsp.wCompNo IS NULL
		AND wsp.wCageCodeIn IS NULL
		AND wsp.wperiodCodeIn IS NULL
	), cteAllSettlePeriod AS (
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllWriteSettlePeriod
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wPeriodCodeIn, wYear, wMonth, wPeriod, wStartDate, wEndDate, wStartDateTime, wEndDateTime, wUpdBy, wUpdDt FROM cteAllReadSettlePeriod
	)
	SELECT * INTO #sAllSettlePeriod FROM cteAllSettlePeriod;

	;WITH cteAllCreditTran AS (
		SELECT RowID, wAgentCodeIn, wCurrCode, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMthInterestAmt, 
		wForeignCapitalAmt, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wStatus
		FROM RollsMary.dbo.eCreditTran AS ect WITH (nolock)
		-- UNION ALL
		-- SELECT RowID, wAgentCodeIn, wCurrCode, wCreditAmt, wCreditCapitalAmt, wCapitalAmt, wMthInterestAmt, 
		-- wForeignCapitalAmt, wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign, wStatus 
		-- FROM arch.vwCreditTran AS vct WITH (nolock)
	), etcCreditTran AS (
		SELECT ect.wAgentCodeIn, ect.wCurrCode, ect.wCreditAmt, wCreditCapitalAmt, ect.wCapitalAmt, ect.wMthInterestAmt, 
			ect.wForeignCapitalAmt, ect.wMasterCasinoCreditAmt, ect.wCashLoanAmt, ect.wCreditAmtYellow, ect.wCreditAmtForeign
		FROM cteAllCreditTran ect 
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

	--DECLARE @sUseArch VARCHAR(1)
	--SELECT @sUseArch = RollsMary.dbo.fnGetUseArch(CONCAT(@pYear, @pMonth, '01'))
	DECLARE @sTable VARCHAR(50),
			@sDateTime VARCHAR(20),
			@sUseArcheRollTran VARCHAR(1);

	SET @sTable = 'eRollTran';
	SET @sDateTime = CONCAT(@pYear, @pMonth, '01');
	EXEC spq.GetUseArch @pTable = @sTable,       -- varchar(50)
						@pDateTime = @sDateTime,  -- varchar(20)
						@pUseArch =  @sUseArcheRollTran OUTPUT;

	;With cteAllWriteRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wCurrCode from RollsMary_Offline.arch.vwRollTran WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wCurrCode from RollsMary_Offline.dbo.eRollTran WITH (nolock)
	), cteAllReadRollTran AS
	(
		Select vrt.RowID, vrt.wAgentCodeIn, vrt.wTranNo, vrt.wPeriodCodeIn, vrt.wCurrCode from RollsMary.arch.vwRollTran vrt WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = vrt.wTranNo
    WHERE wrt.wTranNo IS NULL
    AND @sUseArcheRollTran = 'Y'
		UNION ALL
		Select ert.RowID, ert.wAgentCodeIn, ert.wTranNo, ert.wPeriodCodeIn, ert.wCurrCode from RollsMary.dbo.eRollTran ert WITH (nolock)
    LEFT JOIN cteAllWriteRollTran wrt ON wrt.wTranNo = ert.wTranNo
    WHERE wrt.wTranNo IS NULL    
	), cteAllRollTran AS
	(
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wCurrCode from cteAllWriteRollTran
		UNION ALL
		Select RowID, wAgentCodeIn, wTranNo, wPeriodCodeIn, wCurrCode from cteAllReadRollTran
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo from RollsMary.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo  from RollsMary.dbo.eRollTranDtl WITH (nolock)		
    UNION ALL
    Select RowID, wTranNo from RollsMary_Offline.arch.vwRollTranDtl WITH (nolock) WHERE @sUseArcheRollTran = 'Y'
		UNION ALL
		Select RowID, wTranNo  from RollsMary_Offline.dbo.eRollTranDtl WITH (nolock)
	), cteAllRollTranDtlRatio AS (
		 SELECT wRollTypeCode, wRollRatio, wReferRID FROM RollsMary.dbo.eRollTranDtlRatio AS ertdr
		 UNION ALL
		 SELECT wRollTypeCode, wRollRatio, wReferRID FROM RollsMary.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'		 
     UNION ALL
     SELECT wRollTypeCode, wRollRatio, wReferRID FROM RollsMary_Offline.dbo.eRollTranDtlRatio AS ertdr
		 UNION ALL
		 SELECT wRollTypeCode, wRollRatio, wReferRID FROM RollsMary_Offline.arch.vwRollTranDtlRatio AS vrtdr WHERE @sUseArcheRollTran = 'Y'
	), etcRollTran as (
    	SELECT 
    		ert.wAgentCodeIn, SUM(ertdr.wRollRatio) AS wRolling, ert.wCurrCode, msp.wYear, msp.wMonth
    	FROM #sAllSettlePeriod msp
    	LEFT JOIN cteAllRollTran ert WITH (nolock) ON msp.wPeriodCodeIn = ert.wPeriodCodeIn
    	LEFT JOIN cteAllRollTranDtl ertd WITH (nolock) ON ertd.wTranNo = ert.wTranNo
    	LEFT JOIN cteAllRollTranDtlRatio ertdr ON ertdr.wReferRID = ertd.RowID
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
	IF OBJECT_ID('tempdb..#sAllSettlePeriod') IS NOT NULL
		DROP TABLE #sAllSettlePeriod
END
GO
