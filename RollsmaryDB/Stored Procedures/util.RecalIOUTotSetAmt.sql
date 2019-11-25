SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[RecalIOUTotSetAmt]
AS
BEGIN

WITH cteAllIOUTran AS (
    SELECT wTotSetAmtHKD, wTotSetAmt, wRefNo, wAmount, wAmountHKD, wTranType FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT wTotSetAmtHKD, wTotSetAmt, wRefNo, wAmount, wAmountHKD, wTranType FROM arch.vwIOUTran AS vit
)
UPDATE
	iou
SET
	iou.wTotSetAmtHKD = cr.wAmountHKD, 
    iou.wTotSetAmt = cr.wAmount
FROM
	cteAllIOUTran iou
LEFT JOIN
	(SELECT wRefNo, wAmount = SUM(wAmount), wAmountHKD = SUM(wAmountHKD) FROM cteAllIOUTran WHERE RIGHT(wTranType, 1) = 'R' GROUP BY wRefNo) as cr ON iou.wRefNo = cr.wRefNo
where
	RIGHT(iou.wTranType, 1) = 'O'
AND
	(iou.wTotSetAmt != ISNULL(cr.wAmount, 0) OR iou.wTotSetAmtHKD != ISNULL(cr.wAmountHKD, 0))


;WITH cteAllSpecialIOUTran AS (
    SELECT wTotSetAmtHKD, wTotSetAmt, wRefNo, wAmount, wAmountHKD, wTranType FROM dbo.eSpecialIOUTran AS esit
    UNION ALL
    SELECT wTotSetAmtHKD, wTotSetAmt, wRefNo, wAmount, wAmountHKD, wTranType FROM arch.vwSpecialIOUTran AS vsit
)
UPDATE
	siou
SET
	siou.wTotSetAmtHKD = cr.wAmountHKD, 
    siou.wTotSetAmt = cr.wAmount
FROM
	cteAllSpecialIOUTran siou
LEFT JOIN
	(SELECT wRefNo, wAmount = SUM(wAmount), wAmountHKD = SUM(wAmountHKD) FROM cteAllSpecialIOUTran WHERE RIGHT(wTranType, 1) = 'R' GROUP BY wRefNo) as cr ON siou.wRefNo = cr.wRefNo
where
	RIGHT(siou.wTranType, 1) = 'O'
AND
	(siou.wTotSetAmt != ISNULL(cr.wAmount, 0) OR siou.wTotSetAmtHKD != ISNULL(cr.wAmountHKD, 0))
    
END




GO
