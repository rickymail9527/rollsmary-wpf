CREATE PROCEDURE [spq].[GetIOUTranForRollingUpdate]
	@pIOURefNo VARCHAR(14),
	@pAgentCodeIn varchar(14),
	@pCurrCode varchar(3)
AS
BEGIN
	SELECT TOP 1 iou.RowID, iou.wRefNo,iou.wCurDateTime,iou.wAmount,iou.wTotSetAmt,wBorrower = c.wCustCName,iou.wTranType ,iou.wRollSource
	FROM    dbo.eIOUTran iou
    LEFT JOIN
        dbo.mCustomer c ON iou.wCustomerRid = c.RowID
        WHERE iou.wRefNo = @pIOURefNo 
		AND iou.wAgentCodeIn = @pAgentCodeIn 
		--AND (@pCurrCode = '' OR iou.wCurrCode = @pCurrCode OR iou.wCompNo = 35) --Remark by mark OP#4638
		AND iou.wTranType IN ('SO','IO','CIO') 
END