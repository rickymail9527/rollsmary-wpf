CREATE PROCEDURE [util].[RecalIOUTotSetAmt]
AS
BEGIN

UPDATE
	iou
SET
	wTotSetAmtHKD = cr.wAmountHKD, 
    wTotSetAmt = cr.wAmount
FROM
	eIOUTran iou
LEFT JOIN
	(SELECT wRefNo, wAmount = SUM(wAmount), wAmountHKD = SUM(wAmountHKD) FROM eIOUTran WHERE RIGHT(wTranType, 1) = 'R' GROUP BY wRefNo) as cr ON iou.wRefNo = cr.wRefNo
where
	RIGHT(iou.wTranType, 1) = 'O'
AND
	(iou.wTotSetAmt != ISNULL(cr.wamount, 0) OR iou.wTotSetAmtHKD != ISNULL(cr.wamountHKD, 0))



UPDATE
	siou
SET
	wTotSetAmtHKD = cr.wAmountHKD, 
    wTotSetAmt = cr.wAmount
FROM
	eSpecialIOUTran siou
LEFT JOIN
	(SELECT wRefNo, wAmount = SUM(wAmount), wAmountHKD = SUM(wAmountHKD) FROM eSpecialIOUTran WHERE RIGHT(wTranType, 1) = 'R' GROUP BY wRefNo) as cr ON siou.wRefNo = cr.wRefNo
where
	RIGHT(siou.wTranType, 1) = 'O'
AND
	(siou.wTotSetAmt != ISNULL(cr.wamount, 0) OR siou.wTotSetAmtHKD != ISNULL(cr.wamountHKD, 0))
    
END