SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetCashLoanByRefNo]
(
	/*
		現金借貸 -- 個人借貸單概況
		exec [spq].[GetCashLoanByRefNo] 'A29984'
		
	*/
	
	@pRefNo			VARCHAR(15) 

)
AS
BEGIN 
	SET NOCOUNT ON;

declare
	@sRefNo			VARCHAR(15) = @pRefNo,
	@sCurrDate		DATE = dbo.fnUTC8Now()


	/*
		DECLARE @RtnResult TABLE  (
			AgentCodeIn				VARCHAR(14),
			AgentCodeDisplay		NVARCHAR(30),
			AgentName				NVARCHAR(100),
			RefNo					VARCHAR(15),
			Recstatus				VARCHAR(15),
			FollowStatus			CHAR(1),
			AmountHKD				NUMERIC(18,4),--金額
			PenaltyOutStandingHKD	NUMERIC(18,4), --罰息
			OutstandingHKD			NUMERIC(18,4), --尚欠
			PenaltyRate				NUMERIC(18,4),-- 息率
			LastSettleDate			DATE, --最後回款日期
			PenaltyDueDate			DATE, --利息到期日
			LastPenaltySettleDate	DATE, --最後收息日
			TotSettlePenaltyAmtHKD	NUMERIC(18,4) --回息總數
			DueDate					DATE, --借款到期日
			FreezeAmtHKD			NUMERIC(18,4) 
		)
	*/



	CREATE TABLE #sTmpIOUList (
		AgentCodeIn			VARCHAR(14),
        RefNo				VARCHAR(15),
        CurrCode			VARCHAR(3),
        Amount				NUMERIC(18,4),
		TotSetAmt			NUMERIC(18,4),
		Outstanding			NUMERIC(18,4),
		AmountHKD			NUMERIC(18,4),
		TotSetAmtHKD		NUMERIC(18,4),
		OutstandingHKD		NUMERIC(18,4),
        PenaltyRate			NUMERIC(18,4),
		FreezeAmt			NUMERIC(18,4),
		FreezeAmtHKD		NUMERIC(18,4),
        LastSettleDate		DATE,
		PenaltyDueDate		DATE
	)

	CREATE TABLE #sTmpRtnList (
		AgentCodeIn			VARCHAR(14),
        RefNo				VARCHAR(15),
        CurrCode			VARCHAR(3),
        Amount				NUMERIC(18,4),
		TotSetAmt			NUMERIC(18,4),
		Outstanding			NUMERIC(18,4),
		AmountHKD			NUMERIC(18,4),
		TotSetAmtHKD		NUMERIC(18,4),
		OutstandingHKD		NUMERIC(18,4),
        PenaltyRate			NUMERIC(18,4),
        LastSettleDate		DATE,
		PenaltyDueDate		DATE,
		NextFollowDate		DATE,
		SolutionStatus		VARCHAR(15),
		SolutionExpDate		DATE,
		Postpone			INT,
		DueDate				DATE,
		FreezeAmtHKD		NUMERIC(18,4)
	)

	CREATE TABLE #sPenaltyList (
		RefNo					VARCHAR(15),
		PenaltyOutStandingHKD		NUMERIC(18,4),		
		LastPenaltySettleDate		DATE,
		TotSettlePenaltyAmtHKD		NUMERIC(18,4)
	)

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
	FROM RollsMary.dbo.fnGetCurrListByDate('HKD', '', @sCurrDate)

	
	------------------------------------------------------------
		INSERT INTO #sTmpIOUList
		(
			AgentCodeIn,
			RefNo,
			CurrCode,
			Amount,
			TotSetAmt,
			Outstanding,
			AmountHKD,
			TotSetAmtHKD,
			OutstandingHKD,
			PenaltyRate,
			FreezeAmt,
			FreezeAmtHKD,
			LastSettleDate,
			PenaltyDueDate
		)
		SELECT
			eit.wAgentCodeIn AS AgentCodeIn,
			eit.wRefNo AS RefNo,
			eit.wCurrCode AS CurrCode,
			eit.wAmount AS Amount,
			eit.wTotSetAmt AS TotSetAmt,
			(eit.wAmount - eit.wTotSetAmt) AS Outstanding,
			eit.wAmount * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS AmountHKD,
			eit.wTotSetAmt * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS TotSetAmtHKD,
			(eit.wAmount - eit.wTotSetAmt) * ISNULL(CASE WHEN eit.wRateType = 'D' THEN scr.FxRate ELSE eit.wFxRate END, 1) AS OutstandingHKD,
			eit.wPenaltyRate AS PenaltyRate,  
			0,0,
			--ISNULL(mai.wFreezeAmt, 0) AS FreezeAmt,
			--ISNULL(mai.wFreezeAmtHKD, 0) AS FreezeAmtHKD,
			eit.wLastSettleDate AS LastSettleDate,
			DATEADD(DAY, 1 + eit.wCreditDay, DATEADD(MONTH, 1, eit.wCheckOutDateTime)) AS PenaltyDueDate
		FROM RollsMary.dbo.eIOUTran eit WITH (NOLOCK)
		--LEFT JOIN RollsMary.dbo.mAgentIOU mai
		--	ON mai.wRefNo = eit.wRefNo
		LEFT JOIN #sCurrRate_IOU scr 
			ON eit.wCurrCode = scr.CurrCode
		LEFT JOIN dbo.CashLoanExcludeLst clel
			ON eit.wRefNo = clel.RefNo
		WHERE 
			eit.wRefNo = @sRefNo 
			AND eit.wIOUType = 'CH'
			AND RIGHT(eit.wTranType, 1) = 'O'
			AND clel.RowID IS NULL	
	
	;WITH cteTmpPenaltyList AS (
		SELECT 
			eip.RowID,
			eip.wRefNo,		
			eip.wCurPenalty * ISNULL(scr.FxRate, 1) AS CurPenaltyHKD
		FROM RollsMary.dbo.eIOUPenalty eip WITH (NOLOCK)
		INNER JOIN #sTmpIOUList stil
			ON eip.wRefNo = stil.RefNo
		LEFT JOIN #sCurrRate_IOU scr 
			ON eip.wCurrCode = scr.CurrCode
		WHERE 
			eip.wActionType = '' 
			AND eip.wDisable_Current != 1 
			AND eip.wDisable_Permanent != 1
	)
	,ctePenaltyRtnList AS (
		SELECT 
			eips.wPenaltyRID,
			SUM(eips.wAmount * ISNULL(scr.FxRate, 1)) AS wTotSettleAmtHKD,
			MAX(eip.wDate) AS wLastSettleDate
		FROM RollsMary.dbo.eIOUPenaltySettle eips WITH (NOLOCK)
		INNER JOIN cteTmpPenaltyList ctpl
			ON ctpl.RowID = eips.wPenaltyRID
		INNER JOIN RollsMary.dbo.eIOUPenalty eip WITH (NOLOCK)
			ON eips.wSettleRID = eip.RowID
		LEFT JOIN #sCurrRate_IOU scr 
			ON eips.wCurrCode = scr.CurrCode
		GROUP BY
			eips.wPenaltyRID
	)
	INSERT INTO #sPenaltyList
	(
	    RefNo,
	    PenaltyOutStandingHKD,
	    LastPenaltySettleDate,
	    TotSettlePenaltyAmtHKD
	)
	SELECT 		
        ctpl.wRefNo AS RefNo,
        SUM(ctpl.CurPenaltyHKD - cprl.wTotSettleAmtHKD) AS PenaltyOutStandingHKD,
        MAX(cprl.wLastSettleDate) AS LastPenaltySettleDate,
        SUM(cprl.wTotSettleAmtHKD) AS TotSettlePenaltyAmtHKD
	FROM cteTmpPenaltyList ctpl
	LEFT JOIN ctePenaltyRtnList cprl
		ON ctpl.RowID = cprl.wPenaltyRID
	GROUP BY
		ctpl.wRefNo

	-- Get相關Data	
	INSERT INTO #sTmpRtnList
	(
	    AgentCodeIn,
	    RefNo,
	    CurrCode,
	    Amount,
	    TotSetAmt,
	    Outstanding,
	    AmountHKD,
	    TotSetAmtHKD,
	    OutstandingHKD,
	    PenaltyRate,
	    LastSettleDate,
		PenaltyDueDate,
	    NextFollowDate,
	    SolutionStatus,
	    SolutionExpDate,
	    Postpone,
		DueDate,
		FreezeAmtHKD
	)
	SELECT 
		stil.AgentCodeIn,
        stil.RefNo,
        stil.CurrCode,
        stil.Amount,
        stil.TotSetAmt,
        stil.Outstanding,
        stil.AmountHKD,
        stil.TotSetAmtHKD,
        stil.OutstandingHKD,
        stil.PenaltyRate,
        stil.LastSettleDate,
		stil.PenaltyDueDate,
		clc.NextFollowDate,
		cls.SolutionStatus,
		cls.SolutionExpDate,
		cls.Postpone,
		clcc.DueDate,
		stil.FreezeAmtHKD
	FROM #sTmpIOUList stil
	LEFT JOIN dbo.CashLoanControl clcc
		ON clcc.RefNo = stil.RefNo
		AND clcc.RecStatus = 'A'
	LEFT JOIN dbo.CashLoanContact clc
		ON clc.RefNo = stil.RefNo
		AND clc.RecStatus = 'A'
	LEFT JOIN dbo.CashLoanSolution cls
		ON cls.RefNo = stil.RefNo
		AND cls.RecStatus = 'A'

		SELECT 
		strl.AgentCodeIn,
		ma.wAgentCode_Display AS AgentCodeDisplay,
		ma.wCName + CASE WHEN ISNULL(ma.wNickName, '') = '' THEN '' ELSE ' (' + ISNULL(ma.wNickName, '') + ')' END AS AgentName,			
		CASE WHEN strl.SolutionStatus IS NULL THEN 'NOSOLUTION' ELSE
			CASE WHEN strl.SolutionStatus = 'FOLLOWUP' AND ISNULL(strl.Postpone, 0) > 0 THEN 
				'DELAY'
			ELSE
				strl.SolutionStatus
			END
		END AS Recstatus,
		CASE WHEN NextFollowDate IS NULL THEN 'N' ELSE
			CASE WHEN ISNULL(NextFollowDate, @sCurrDate) <= @sCurrDate THEN 
				'W' 
			ELSE 
				'T' 
			END
		END AS FollowStatus,
		strl.RefNo,
		strl.AmountHKD,
		ISNULL(spl.PenaltyOutStandingHKD, 0) AS PenaltyOutStandingHKD,
		strl.OutstandingHKD,
		strl.PenaltyRate,
		strl.LastSettleDate,
		strl.PenaltyDueDate,
		spl.LastPenaltySettleDate,
		ISNULL(spl.TotSettlePenaltyAmtHKD, 0) AS TotSettlePenaltyAmtHKD,
		strl.DueDate,
		strl.FreezeAmtHKD
	FROM #sTmpRtnList strl
	INNER JOIN RollsMary.dbo.mAgent ma
		ON ma.wAgentCodeIn = strl.AgentCodeIn
	LEFT JOIN #sPenaltyList spl
		ON spl.RefNo = strl.RefNo
	

	IF OBJECT_ID('tempdb..#sTmpIOUList') IS NOT NULL
		DROP TABLE #sTmpIOUList	
	IF OBJECT_ID('tempdb..#sTmpRtnList') IS NOT NULL
		DROP TABLE #sTmpRtnList
	IF OBJECT_ID('tempdb..#sPenaltyList') IS NOT NULL
		DROP TABLE #sPenaltyList
	IF OBJECT_ID('tempdb..#sCurrRate_IOU') IS NOT NULL
		DROP TABLE #sCurrRate_IOU


END
GO
