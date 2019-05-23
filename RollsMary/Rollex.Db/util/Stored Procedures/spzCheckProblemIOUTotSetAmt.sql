CREATE PROCEDURE [util].[spzCheckProblemIOUTotSetAmt]
AS
BEGIN
  SELECT 
      iou.RowId, iou.wAgentCodeIn, iou.wRefNo, iou.wAmount, iou.wTotSetAmt, wRAmount
  FROM
      eIOUTran iou
  LEFT JOIN
      (SELECT wAgentCodeIn, wRefNo, SUM(wAmount) AS wRAmount
      FROM eIOUTran WHERE wTranType IN ('SR','IR','CIR') GROUP BY wAgentCodeIn, wRefNo 
      ) AS iouR ON iou.wAgentCodeIn = iouR.wAgentCodeIn AND iou.wRefNo = iouR.wRefNo
  WHERE
      iou.wTranType IN ('SO','IO','CIO')
  AND iou.wTotSetAmt != ISNULL(wRAmount,0)
END