SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTranForRollingRef]
	@pCompNo int,
	@pAgentCodeIn varchar(14),
	@pCardCode nvarchar(5),
	@pCurrCode varchar(10)
AS
BEGIN
	DECLARE @dLocationGrp varchar(15)
	SELECT @dLocationGrp = wLocationGrp FROM mCompany WHERE wCompNo = @pCompNo
	IF(@dLocationGrp = 'mac01')
	BEGIN
		WITH cteAllIOUTran AS (
			 SELECT RowID, wRefNo, wCurDateTime, wAmount, wTotSetAmt, wTranType, wRollSource, wCustomerRid, wCompNo, wAgentCodeIn, wStatus, wCurrCode, wConditionType, wSourceCurrCode FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT RowID, wRefNo, wCurDateTime, wAmount, wTotSetAmt, wTranType, wRollSource, wCustomerRid, wCompNo, wAgentCodeIn, wStatus, wCurrCode, wConditionType, wSourceCurrCode FROM arch.vwIOUTran AS vit
		)
		SELECT TOP 30 iou.RowID, iou.wRefNo,iou.wCurDateTime,iou.wAmount,iou.wTotSetAmt,wBorrower = c.wCustCName,iou.wTranType ,iou.wRollSource, iou.wSourceCurrCode
		FROM    cteAllIOUTran iou
        LEFT JOIN
        	dbo.mCustomer c ON iou.wCustomerRid = c.RowID
        WHERE iou.wCompNo = @pCompNo 
			AND iou.wAgentCodeIn = @pAgentCodeIn 
			AND (@pCurrCode = '' OR @pCurrCode LIKE CONCAT('%',iou.wCurrCode,'%') )
			AND iou.wStatus = 'O' AND iou.wTranType IN ('SO','IO','CIO','PO') 
			AND ((@pCardCode LIKE '%Z%' AND iou.wConditionType<>'NORMAL') OR (@pCardCode NOT LIKE '%Z%' AND iou.wConditionType='NORMAL'))
		ORDER BY wCurDateTime DESC
	END
	ELSE
	BEGIN
		WITH cteAllIOUTran AS (
			 SELECT
				RowID, wRefNo, wCurDateTime, wAmount, wTotSetAmt, wTranType, wRollSource, wCustomerRid, wCompNo, wAgentCodeIn, wStatus, wCurrCode, wSourceCurrCode
			 FROM dbo.eIOUTran AS eit
			 UNION ALL
			 SELECT
				RowID, wRefNo, wCurDateTime, wAmount, wTotSetAmt, wTranType, wRollSource, wCustomerRid, wCompNo, wAgentCodeIn, wStatus, wCurrCode, wSourceCurrCode
			 FROM arch.vwIOUTran AS vit
		)
		SELECT TOP 30 iou.RowID, iou.wRefNo,iou.wCurDateTime,iou.wAmount,iou.wTotSetAmt,wBorrower = c.wCustCName,iou.wTranType ,iou.wRollSource, iou.wSourceCurrCode
		FROM    cteAllIOUTran iou
        LEFT JOIN
        	dbo.mCustomer c ON iou.wCustomerRid = c.RowID
        	WHERE iou.wCompNo = @pCompNo 
			AND iou.wAgentCodeIn = @pAgentCodeIn 
			AND (@pCurrCode = '' OR @pCurrCode LIKE CONCAT('%',iou.wCurrCode,'%'))
			AND iou.wStatus = 'O' AND iou.wTranType IN ('SO','IO','CIO','PO') 
		ORDER BY wCurDateTime DESC
	END
END

GO
