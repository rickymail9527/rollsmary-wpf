SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [util].[spzCheckProblemIOUTotSetAmt]
AS
BEGIN
  WITH cteAllIOUTran AS (
    SELECT RowID, wAgentCodeIn, wRefNo, wAmount, wTotSetAmt, wTranType FROM dbo.eIOUTran AS eit
    UNION ALL
    SELECT RowID, wAgentCodeIn, wRefNo, wAmount, wTotSetAmt, wTranType FROM arch.vwIOUTran AS vit
  )
  SELECT 
      iou.RowID, iou.wAgentCodeIn, iou.wRefNo, iou.wAmount, iou.wTotSetAmt, iouR.wRAmount
  FROM
      cteAllIOUTran iou
  LEFT JOIN
      (SELECT wAgentCodeIn, wRefNo, SUM(wAmount) AS wRAmount
      FROM cteAllIOUTran WHERE wTranType IN ('SR','IR','CIR','PR') GROUP BY wAgentCodeIn, wRefNo 
      ) AS iouR ON iou.wAgentCodeIn = iouR.wAgentCodeIn AND iou.wRefNo = iouR.wRefNo
  WHERE
      iou.wTranType IN ('SO','IO','CIO','PO')
  AND iou.wTotSetAmt != ISNULL(iouR.wRAmount,0)
END



GO
