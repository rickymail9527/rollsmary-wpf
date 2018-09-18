SELECT  eips.wAmountOrg, eip.wOutAmt, *
--UPDATE eips SET eips.wAmountOrg = eip.wOutAmt
FROM dbo.eIOUPenaltySettle eips 
INNER JOIN dbo.eIOUPenalty eip 
ON eips.wSettleRID = eip.RowID
WHERE eips.wAmountOrg != eip.wOutAmt