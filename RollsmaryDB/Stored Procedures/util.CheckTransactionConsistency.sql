SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[CheckTransactionConsistency]
AS
BEGIN

-- IOU and its Settlement match or not
WITH cteAllIOUTran AS (
    SELECT
	   eit.RowID, eit.wCompNo, eit.wCageCodeIn, eit.wDate, eit.wCurDateTime, eit.wShift, eit.wCounter, eit.wTranType, eit.wIOUType, eit.wAgentCodeIn,
	   eit.wAgentCodeInRoll, eit.wAgentStaff, eit.wBorrower, eit.wOrgDate, eit.wRefNo, eit.wCurrCode, eit.wAmount, eit.wAmount_ToNew, eit.wCreditDay,
	   eit.wPenaltyRate, eit.wRemark, eit.wGuarantorCodeIn, eit.wChqCodeIn, eit.wStatus, eit.wLastSettleDate, eit.wTotSetAmt, eit.wReferRID, eit.wLinkRefNo,
	   eit.wPeriodCodeIn, eit.wUpdBy, eit.wUpdDt, eit.wReturnType, eit.wAuthBy, eit.wConditionType, eit.wIsMthInterestIOU, eit.wAgentCodeInFroze, eit.wFrozeDt,
	   eit.wPenaltyRtnAmount, eit.wPenaltyRtnRid, eit.wCustomerRid, eit.wVoidRid, eit.wIsVoid, eit.wCageTotal, eit.wGroupTotal, eit.wGroupAllTotal,
	   eit.wEliteCodeIn, eit.wSettleCompNo, eit.wSPIOURefNo, eit.wBadDebt, eit.wFxRate, eit.wAmountHKD, eit.wAmount_ToNewHKD, eit.wTotSetAmtHKD,
	   eit.wPenaltyRtnAmountHKD, eit.wToken, eit.wIOUContractNo, eit.wIOUContractNoAgentCodeIn, eit.wCashIOUContractNo, eit.wSettleInstantTranNo,
	   eit.wCheckOutDateTime, eit.wBPlayRefNo, eit.wFBPlayRefNo, eit.wTelbSessionID, eit.wSysRemark, eit.wGuid, eit.wRollSource, eit.wRateType, eit.wTelebetRid,
	   eit.wTelebetSessionID, eit.wHoldStoreRate, eit.wMaxIOUHoldAmt, eit.wCreditAgentCodeIn
    FROM dbo.eIOUTran AS eit WITH (NOLOCK)
    UNION ALL
    SELECT
	   vit.RowID, vit.wCompNo, vit.wCageCodeIn, vit.wDate, vit.wCurDateTime, vit.wShift, vit.wCounter, vit.wTranType, vit.wIOUType, vit.wAgentCodeIn,
	   vit.wAgentCodeInRoll, vit.wAgentStaff, vit.wBorrower, vit.wOrgDate, vit.wRefNo, vit.wCurrCode, vit.wAmount, vit.wAmount_ToNew, vit.wCreditDay,
	   vit.wPenaltyRate, vit.wRemark, vit.wGuarantorCodeIn, vit.wChqCodeIn, vit.wStatus, vit.wLastSettleDate, vit.wTotSetAmt, vit.wReferRID, vit.wLinkRefNo,
	   vit.wPeriodCodeIn, vit.wUpdBy, vit.wUpdDt, vit.wReturnType, vit.wAuthBy, vit.wConditionType, vit.wIsMthInterestIOU, vit.wAgentCodeInFroze, vit.wFrozeDt,
	   vit.wPenaltyRtnAmount, vit.wPenaltyRtnRid, vit.wCustomerRid, vit.wVoidRid, vit.wIsVoid, vit.wCageTotal, vit.wGroupTotal, vit.wGroupAllTotal,
	   vit.wEliteCodeIn, vit.wSettleCompNo, vit.wSPIOURefNo, vit.wBadDebt, vit.wFxRate, vit.wAmountHKD, vit.wAmount_ToNewHKD, vit.wTotSetAmtHKD,
	   vit.wPenaltyRtnAmountHKD, vit.wToken, vit.wIOUContractNo, vit.wIOUContractNoAgentCodeIn, vit.wCashIOUContractNo, vit.wSettleInstantTranNo,
	   vit.wCheckOutDateTime, vit.wBPlayRefNo, vit.wFBPlayRefNo, vit.wTelbSessionID, vit.wSysRemark, vit.wGuid, vit.wRollSource, vit.wRateType, vit.wTelebetRid,
	   vit.wTelebetSessionID, vit.wHoldStoreRate, vit.wMaxIOUHoldAmt, vit.wCreditAgentCodeIn
    FROM arch.vwIOUTran AS vit WITH (NOLOCK)
),
cteIOUR AS (
	SELECT 
    	wAgentCodeIn, wCompNo, wRefNo, Sum(wAmount) AS wAmount 
    FROM 
    	cteAllIOUTran
    WHERE
    	wTranType IN ('SR','IR','CIR','PR')
    GROUP BY
    	wAgentCodeIn, wCompNo, wRefNo
)

SELECT
	*
FROM
	cteAllIOUTran iouO
LEFT JOIN
	cteIOUR iouR ON iouO.wRefNo = iouR.wRefNo AND iouO.wAgentCodeIn = iouR.wAgentCodeIn AND iouO.wCompNo = iouR.wCompNo
WHERE
	iouO.wTranType IN ('SO','IO','CIO','PO')
AND
	ISNULL(iouO.wTotSetAmt ,0) != ISNULL(iouR.wAmount,0)
    
-- RollTranDtl & RollTranDtlRatio
select
	*
from 
	dbo.vwRollTranDtl 
where 
	wRolling != wCashRatioAmt + wCapitalRatioAmt + wIOURatioAmt + wCIOURatioAmt

-- Shift 4 and normal ROlling
DECLARE @sCheckDate DATETIME2 = DATEADD(MONTH, -1, GETDATE())

;WITH cteRollTranDtl AS (
	SELECT 
    	rtd.wCompNo, rtd.wAgentCodeIn, rtd.wAgentCode, SUM(rtd.wRolling) AS wRolling, 
        SUM(rtd.wCIOURatioAmt) AS wCIOURatioAmt, SUM(rtd.wIOURatioAmt) AS wIOURatioAmt,
        SUM(rtd.wCapitalRatioAmt) AS wCapitalRatioAmt, SUM(rtd.wCashRatioAmt) AS wCashRatioAmt
    FROM  
    	dbo.vwRollTranDtl rtd WITH (NOLOCK)
    where 
    	rtd.wYear = YEAR(@sCheckDate) AND rtd.wMonth = MONTH(@sCheckDate) AND rtd.wShift!=4 
    GROUP BY 
    	rtd.wCompNo, rtd.wAgentCodeIn, rtd.wAgentCode
), cteRollTranDtlS4 AS (
	SELECT 
    	rtd.wCompNo, rtd.wAgentCodeIn, rtd.wAgentCode, SUM(rtd.wRolling) AS wRolling,
        SUM(rtd.wCIOURatioAmt) AS wCIOURatioAmt, SUM(rtd.wIOURatioAmt) AS wIOURatioAmt,
        SUM(rtd.wCapitalRatioAmt) AS wCapitalRatioAmt, SUM(rtd.wCashRatioAmt) AS wCashRatioAmt
    FROM 
    	dbo.vwRollTranDtl rtd WITH (NOLOCK)
    where 
    	rtd.wYear = YEAR(@sCheckDate) AND rtd.wMonth = MONTH(@sCheckDate) AND rtd.wShift=4 AND rtd.wRolling <= 0 AND rtd.wRemark != 'ADJUST TO C'
    GROUP BY 
    	rtd.wCompNo, rtd.wAgentCodeIn, rtd.wAgentCode
)

SELECT * FROM
	cteRollTranDtlS4 s4
INNER JOIN
	cteRollTranDtl b ON s4.wCompNo=b.wCompNo AND s4.wAgentCodeIn = b.wAgentCodeIn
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
;WITH cteAllChipTran AS (
    SELECT wAgentCodeIn, wCompNo, wCashChip, wTranType, wType FROM dbo.eChipTran AS ect
    UNION ALL
    SELECT wAgentCodeIn, wCompNo, wCashChip, wTranType, wType FROM arch.vwChipTran AS vct
),
cteLiveChip AS (
SELECT
	ct.wAgentCodeIn,
	ct.wCompNo,
    SUM(ISNULL(ct.wCashChip,0) * (CASE WHEN ct.wTranType = 'CS' THEN 1 ELSE -1 END)) as wAmount
FROM
	cteAllChipTran ct
INNER JOIN
	dbo.mAgent a ON ct.wAgentCodeIn=a.wAgentCodeIn
WHERE
	ct.wType='B'
GROUP BY
	ct.wAgentCodeIn, ct.wCompNo
)

SELECT
	*
FROM
	dbo.mAgentBal ab 
INNER JOIN 
	cteLiveChip ct ON ab.wAgentCodeIn = ct.wAgentCodeIn AND ab.wCompNo = ct.wCompNo
WHERE
	ct.wAmount != ab.wStoreCashChip
END


--OPerate, Header and Detail Capital Amount
;WITH cteAllOperateTranDtl AS (
    SELECT wSeqNo, wStatusOperate, wCapitalCurrCode, wCapital, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, wOperateTranRID FROM dbo.eOperateTranDtl AS eotd
    -- UNION ALL
    -- SELECT wSeqNo, wStatusOperate, wCapitalCurrCode, wCapital, wCapitalFxRate, wCapitalFxRateDiv, wCustFxRate, wCustFxRateDiv, wOperateTranRID FROM arch.vwOperateTranDtl AS votd
),
cteAllOperateTran AS (
    SELECT wRefNo, wCapitalHKD, RowID FROM dbo.eOperateTran AS eot
    -- UNION ALL
    -- SELECT wRefNo, wCapitalHKD, RowID FROM arch.vwOperateTran AS vot
)
select
	otd.wSeqNo, otd.wStatusOperate,
	ot.wRefNo, ot.wCapitalHKD, otd.wCapitalCurrCode, ROUND(otd.wCapital * otd.wCapitalFxRate / otd.wCapitalFxRateDiv * otd.wCustFxRate / otd.wCustFxRateDiv, 0), otd.wCapital, otd.wCapitalFxRate, otd.wCapitalFxRateDiv, otd.wCustFxRate, otd.wCustFxRateDiv
from 
	cteAllOperateTranDtl otd
INNER JOIN
	(select wOPerateTranRID, wMaxSeqNo = MAX(wSeqNo) FROM cteAllOperateTranDtl WHERE wStatusOperate != 9 GROUP BY wOperateTranRID) as fil ON otd.wOperateTranRID  = fil.wOperateTranRID and otd.wSeqNo = fil.wMaxSeqNo
inner join
	cteAllOperateTran ot ON otd.wOperateTranRID = ot.RowID
WHERE
	ot.wCapitalHKD != ROUND(otd.wCapital * otd.wCapitalFxRate / otd.wCapitalFxRateDiv * otd.wCustFxRate / otd.wCustFxRateDiv, 0)




GO
