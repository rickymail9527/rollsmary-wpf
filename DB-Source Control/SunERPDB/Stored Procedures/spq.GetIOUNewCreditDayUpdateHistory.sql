SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

/*
	直接授信MARKER天期
*/
CREATE PROCEDURE [spq].[GetIOUNewCreditDayUpdateHistory]
(
	/*		
		版面: 直接授信MARKER天期報表

		exec spq.[GetIOUNewCreditDayUpdateHistory] '1000010180','20140526'

	*/
	
	@pAgentCodeIn	    VARCHAR(14) = NULL,
	@pFDate		    DATETIME2,
	@pTDate		    DATETIME2,
	@pDirectCreditAcc  VARCHAR(1),  --Y = 只顯示公司授信戶口
	@pChangedPromoDay  VARCHAR(1)
	
)
AS
BEGIN
	SET NOCOUNT ON	

	SET @pDirectCreditAcc = ISNULL(@pDirectCreditAcc, '');
	SET @pChangedPromoDay = ISNULL(@pChangedPromoDay, '');

	--for dbml
	
	--select a.wAgentCode_Display, a.wCName AS wAgentCName, ich.wCustomerCName, ich.wCustomerIDType,
	--ich.wCustomerIDNo,  ich.wCageCodeIn, ich.wOutDateTime, c.wCName AS wCompCName, wIOURefNo, cy.wCName AS wCurrCName,
	--CASE WHEN ich.wIOURefTable = 'eIOUTran' THEN it.wAmount ELSE sit.wAmount END AS wAmount,
	--ich.wPendingAmount, ich.wOrgCreditDay, ich.wNewCreditDay, ich.wIsUpdate, ich.wIsCertification,
	--ecwlt.wWinLoss AS wWinLossAmtHKD,
	--ecwlt.wWinLoss AS wWinLossAmt,
	--ebt.wRefNo AS wBPlayRefNo,
	--ebta.wRatio AS wBPlayRatio
	--FROM eIOUNewCreditDayUpdateHistory ich
	--INNER JOIN eRollTran et
	--ON ich.wRollTranNo = et.wTranNo
	--LEFT JOIN dbo.eCustWinLossTran ecwlt 
	--ON ecwlt.wRollTranNo = et.wTranNo
	--LEFT JOIN dbo.eBPlayTran ebt ON et.wRefNoBPlay = ebt.wRefNo AND ebt.wAgentCodeIn = et.wAgentCodeIn
	--LEFT JOIN dbo.eBPlayTranAgent ebta ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = et.wAgentCodeIn
	--INNER JOIN mAgent a
	--ON a.wAgentCodeIn = et.wAgentCodeIn
	--INNER JOIN mCompany c
	--ON c.wCompNo = ich.wCompNo
	--LEFT JOIN mCurrency cy
	--ON cy.wCurrCode = et.wCurrCode
	--LEFT JOIN eIOUTran it
	--ON it.RowID = ich.wIOURefRid AND ich.wIOURefTable = 'eIOUTran'
	--LEFT JOIN eSpecialIOUTran sit
	--ON sit.RowID = ich.wIOURefRid AND ich.wIOURefTable = 'eSpecialIOUTran'
	--WHERE 1 = 0
	--return
	--
	


	SELECT * INTO #sCurrList FROM RollsMary.dbo.fnGetCurrListByDate('', 'HKD', @pFDate) AS fgclbd;
	;WITH cteBplayRatio as (
		SELECT SUM(wRatio) AS wRatio, ebta.wBPlayTranRID
		FROM RollsMary.dbo.eBPlayTranAgent ebta
		WHERE ISNULL(ebta.wAgentCodeIn,'') <> ''
		GROUP BY ebta.wBPlayTranRID--,ebta.wAgentCodeIn
	),ctePitTranCapitalAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS CapitalAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='CAPITAL'AND ptc.RecStatus='A' 
			GROUP BY ptc.PitTranRID
		),ctePitTranCapitalLeaveAmt AS (
			SELECT ptc.PitTranRID,SUM(ptc.amt) AS LeaveAmt   
			FROM  dbo.PitTranCapital  ptc 
			WHERE ptc.RecType='LEAVE' AND ptc.RecStatus='A' 
			GROUP BY ptc.PitTranRID
		),
		ctePitTranSummary AS (
			SELECT pt.RowID,(ISNULL(ptcla.LeaveAmt,0) - ISNULL(ptcca.CapitalAmt,0)) AS  WinLoss, ptr.Rolling,ptcca.CapitalAmt AS CapitalAmt
			FROM dbo.PitTran pt WITH (NOLOCK)
			LEFT JOIN  dbo.PitTranRoll ptr ON ptr.PitTranRID = pt.RowID AND ptr.RecStatus = 'A' AND ptr.IsShiftSum = 'N'
			LEFT JOIN  ctePitTranCapitalAmt ptcca  ON ptcca.PitTranRID = pt.RowID
			LEFT JOIN  ctePitTranCapitalLeaveAmt ptcla  ON ptcla.PitTranRID = pt.RowID
			WHERE pt.RecStatus <>'D'
		)
	SELECT ich.RowID,pt.RollTranNo AS wRollTranNo, (((ISNULL(ctepts.WinLoss, 0) * cl.wFxRate)) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) AS wWinLossAmtHKD,
	((ISNULL(ctepts.WinLoss, 0)) * ((100.0 - ISNULL(ebta.wRatio,0)) / 100.0)) AS wWinLossAmt,
	ebta.wRatio AS wRatio
	INTO #sWinLossTran
	FROM RollsMary.dbo.eIOUNewCreditDayUpdateHistory ich
	INNER JOIN RollsMary.dbo.eRollTran et
	ON ich.wRollTranNo = et.wTranNo
	LEFT JOIN dbo.PitTran pt ON pt.RollTranNo = et.wTranNo
	LEFT JOIN ctePitTranSummary ctepts ON ctepts.RowID = pt.RowID
	LEFT JOIN #sCurrList AS cl ON cl.wCurr = pt.CurrCode
	LEFT JOIN RollsMary.dbo.eBPlayTran ebt ON et.wRefNoBPlay = ebt.wRefNo AND ebt.wAgentCodeIn = et.wAgentCodeIn
	LEFT JOIN cteBplayRatio ebta ON ebta.wBPlayTranRID = ebt.RowID
	WHERE  (et.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ich.wDate BETWEEN @pFDate AND @pTDate
	AND ich.wIsCertification = 'Y'
	AND pt.RecStatus <>'D'
	GROUP BY ich.RowID,pt.RollTranNo, ebta.wRatio


	SELECT a.wAgentCode_Display, a.wCName AS wAgentCName, ich.wCustomerCName, ich.wCustomerIDType,
	ich.wCustomerIDNo,  ich.wCageCodeIn, ich.wOutDateTime, c.wCName AS wCompCName, wIOURefNo, cy.wCName AS wCurrCName,
	CASE WHEN ich.wIOURefTable = 'eIOUTran' THEN it.wAmount ELSE sit.wAmount END AS wAmount,
	ich.wPendingAmount, ich.wOrgCreditDay, ich.wNewCreditDay, ich.wIsUpdate, ich.wIsCertification,
	swlt.wWinLossAmtHKD,
	swlt.wWinLossAmt,
	ebt.wRefNo AS wBPlayRefNo,
	swlt.wRatio * 10000 AS wBPlayRatio
	FROM RollsMary.dbo.eIOUNewCreditDayUpdateHistory ich
	INNER JOIN RollsMary.dbo.eRollTran et
	ON ich.wRollTranNo = et.wTranNo
	LEFT JOIN #sWinLossTran swlt
	ON et.wTranNo = swlt.wRollTranNo AND ich.RowID = swlt.RowID
	LEFT JOIN RollsMary.dbo.eBPlayTran ebt 
	ON et.wRefNoBPlay = ebt.wRefNo AND ebt.wAgentCodeIn = et.wAgentCodeIn
	--LEFT JOIN dbo.eBPlayTranAgent ebta 
	--ON ebta.wBPlayTranRID = ebt.RowID AND ebta.wAgentCodeIn = et.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mAgent a
	ON a.wAgentCodeIn = et.wAgentCodeIn
	INNER JOIN RollsMary.dbo.mCompany c
	ON c.wCompNo = ich.wCompNo
	LEFT JOIN RollsMary.dbo.mCurrency cy
	ON cy.wCurrCode = et.wCurrCode
	LEFT JOIN RollsMary.dbo.eIOUTran it
	ON it.RowID = ich.wIOURefRid AND ich.wIOURefTable = 'eIOUTran'
	LEFT JOIN RollsMary.dbo.eSpecialIOUTran sit
	ON sit.RowID = ich.wIOURefRid AND ich.wIOURefTable = 'eSpecialIOUTran'
	WHERE  (et.wAgentCodeIn = @pAgentCodeIn OR ISNULL(@pAgentCodeIn,'') = '')
	AND ich.wDate BETWEEN @pFDate AND @pTDate
	AND ich.wIsCertification = 'Y'
	AND ( @pDirectCreditAcc = 'N'
	   OR a.wIsDirectCreditAcc = @pDirectCreditAcc )
	AND ( @pChangedPromoDay = ''
	   OR ich.wIsUpdate = @pChangedPromoDay )

	IF OBJECT_ID('tempdb..#sCurrList') IS NOT NULL
		DROP TABLE #sCurrList
	IF OBJECT_ID('tempdb..#sWinLossTran') IS NOT NULL
		DROP TABLE #sWinLossTran
	


END














GO
