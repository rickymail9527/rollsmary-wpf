SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTranForRollingUpdate]
	@pIOURefNo VARCHAR(14),
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)
AS
BEGIN
	WITH cteAllIOUTran AS (
		  SELECT RowID, wRefNo, wCurDateTime, wAmount, wTotSetAmt, wTranType, wRollSource, wCustomerRid, wAgentCodeIn FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wRefNo, wCurDateTime, wAmount, wTotSetAmt, wTranType, wRollSource, wCustomerRid, wAgentCodeIn FROM arch.vwIOUTran AS vit
	)
	SELECT TOP 1 iou.RowID, iou.wRefNo,iou.wCurDateTime,iou.wAmount,iou.wTotSetAmt,wBorrower = c.wCustCName,iou.wTranType ,iou.wRollSource
	FROM    cteAllIOUTran iou
    LEFT JOIN
        dbo.mCustomer c ON iou.wCustomerRid = c.RowID
        WHERE iou.wRefNo = @pIOURefNo 
		AND iou.wAgentCodeIn = @pAgentCodeIn 
		--AND (@pCurrCode = '' OR iou.wCurrCode = @pCurrCode OR iou.wCompNo = 35) --Remark by mark OP#4638
		AND iou.wTranType IN ('SO','IO','CIO','PO') 
END

GO
