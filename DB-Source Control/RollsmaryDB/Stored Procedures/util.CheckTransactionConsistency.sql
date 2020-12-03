SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CheckTransactionConsistency]
AS
BEGIN

-- IOU and its Settlement match or not
WITH cteIOUR AS (
	SELECT 
    	wAgentCodeIn, wCompNo, wRefNo, Sum(wAmount) AS wAmount 
    FROM 
    	eiouTran WITH (NOLOCK)
    WHERE
    	wTranType IN ('SR','IR','CIR')
    GROUP BY
    	wAgentCodeIn, wCompNo, wRefNo
)

SELECT
	*
FROM
	eIOUTran iouO WITH (NOLOCK)
LEFT JOIN
	cteIOUR iouR ON iouO.wRefNo = iouR.wRefNo AND iouO.wAgentCodeIn = iouR.wAgentCodeIn AND iouO.wCompNo = iouR.wCompNo
WHERE
	iouO.wTranType IN ('SO','IO','CIO')
AND
	ISNULL(iouO.wTotSetAmt ,0) != ISNULL(iouR.wAmount,0)
    
-- RollTranDtl & RollTranDtlRatio
select
	*
from 
	vwRollTranDtl 
where 
	wRolling != wCashRatioAmt + wCapitalRatioAmt + wIOURatioAmt + wCIOURatioAmt

-- Shift 4 and normal ROlling
DECLARE @sCheckDate DATETIME2 = DATEADD(MONTH, -1, GETDATE())

;WITH cteRollTranDtl AS (
	SELECT 
    	wCompNo, wAgentCodeIn, wAgentCode, SUM(wRolling) AS wRolling, 
        SUM(rtd.wCIOURatioAmt) AS wCIOURatioAmt, SUM(rtd.wIOURatioAmt) AS wIOURatioAmt,
        SUM(rtd.wCapitalRatioAmt) AS wCapitalRatioAmt, SUM(rtd.wCashRatioAmt) AS wCashRatioAmt
    FROM  
    	vwROllTranDtl rtd WITH (NOLOCK)
    where 
    	wYear = YEAR(@sCheckDate) AND wMonth = MONTH(@sCheckDate) AND wShift!=4 
    GROUP BY 
    	wCompNo, wAgentCodeIn, wAgentCode
), cteRollTranDtlS4 AS (
	SELECT 
    	wCompNo, wAgentCodeIn, wAgentCode, SUM(wRolling) AS wRolling,
        SUM(rtd.wCIOURatioAmt) AS wCIOURatioAmt, SUM(rtd.wIOURatioAmt) AS wIOURatioAmt,
        SUM(rtd.wCapitalRatioAmt) AS wCapitalRatioAmt, SUM(rtd.wCashRatioAmt) AS wCashRatioAmt
    FROM 
    	vwROllTranDtl rtd WITH (NOLOCK)
    where 
    	wYear = YEAR(@sCheckDate) AND wMonth = MONTH(@sCheckDate) AND wShift=4 AND wRolling <= 0 AND wRemark != 'ADJUST TO C'
    GROUP BY 
    	wCompNo, wAgentCodeIn, wAgentCode
)

SELECT * FROM
	cteRollTranDtlS4 s4
INNER JOIN
	cteRollTranDtl b ON s4.wCompNo=b.wCompNo AND s4.wAgentCOdeIn = b.wAgentCOdeIn
WHERE
	s4.wCIOURatioAmt != -1 * b.wCIOURatioAmt
OR
	s4.wIOURatioAmt != -1 * b.wIOURatioAmt
OR
	s4.wCashRatioAmt != -1 * b.wCashRatioAmt
OR
	s4.wCapitalRatioAmt != -1 * b.wCapitalRatioAmt
    
RETURN
-- ChipTran & AgentBal
;WITH cteLiveChip AS (
SELECT
	ct.wAgentCodeIn,
	ct.wCOmpNo,
    SUM(ISNULL(ct.wCashChip,0) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)) as wAmount
FROM
	eChipTran ct
INNER JOIN
	mAgent a ON ct.wAgentCodeIn=a.wAgentCodeIn
WHERE
	ct.wType='B'
GROUP BY
	ct.wAgentCodeIn, ct.wCOmpNo
)

SELECT
	*
FROM
	mAgentBal ab 
INNER JOIN 
	cteLiveChip ct ON ab.wAgentCodeIn = ct.wAGentCodeIn AND ab.wcompNO = ct.wCOmpNo
WHERE
	ct.wAmount != ab.wStoreCashChip
END


--OPerate, Header and Detail Capital Amount
select
	otd.wSeqNo, otd.wStatusOperate,
	ot.wRefNo, ot.wCapitalHKD, otd.wCapitalCurrCode, ROUND(otd.wCapital * otd.wCapitalFxRate / otd.wCapitalFxRateDiv * wCustFxRate / wCustFxRateDiv, 0), otd.wCapital, otd.wCapitalFxRate, otd.wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv
from 
	eOperateTranDtl otd
INNER JOIN
	(select wOPerateTranRID, wMaxSeqNo = MAX(wSeqNo) FROM eOperateTranDtl WHERE wStatusOperate != 9 GROUP BY wOperateTranRID) as fil ON otd.wOperateTranRID  = fil.wOperateTranRID and otd.wSeqNo = fil.wMaxSeqNo
inner join
	eOperateTran ot ON otd.wOperateTranRID = ot.RowID
WHERE
	ot.wCapitalHKD != ROUND(otd.wCapital * otd.wCapitalFxRate / otd.wCapitalFxRateDiv * wCustFxRate / wCustFxRateDiv, 0)

GO
