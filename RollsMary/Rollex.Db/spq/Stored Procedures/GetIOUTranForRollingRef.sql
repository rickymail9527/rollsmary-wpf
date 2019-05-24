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
		SELECT TOP 30 iou.RowID, iou.wRefNo,iou.wCurDateTime,iou.wAmount,iou.wTotSetAmt,wBorrower = c.wCustCName,iou.wTranType ,iou.wRollSource
		FROM    dbo.eIOUTran iou
        LEFT JOIN
        	dbo.mCustomer c ON iou.wCustomerRid = c.RowID
        WHERE iou.wCompNo = @pCompNo 
			AND iou.wAgentCodeIn = @pAgentCodeIn 
			AND (@pCurrCode = '' OR @pCurrCode LIKE CONCAT('%',iou.wCurrCode,'%') )
			AND iou.wStatus = 'O' AND iou.wTranType IN ('SO','IO','CIO') 
			AND ((@pCardCode LIKE '%Z%' AND iou.wConditionType<>'NORMAL') OR (@pCardCode NOT LIKE '%Z%' AND iou.wConditionType='NORMAL'))
		ORDER BY wCurDateTime DESC
	END
	ELSE
	BEGIN
		SELECT TOP 30 iou.RowID, iou.wRefNo,iou.wCurDateTime,iou.wAmount,iou.wTotSetAmt,wBorrower = c.wCustCName,iou.wTranType ,iou.wRollSource
		FROM    dbo.eIOUTran iou
        LEFT JOIN
        	dbo.mCustomer c ON iou.wCustomerRid = c.RowID
        	WHERE iou.wCompNo = @pCompNo 
			AND iou.wAgentCodeIn = @pAgentCodeIn 
			AND (@pCurrCode = '' OR @pCurrCode LIKE CONCAT('%',iou.wCurrCode,'%'))
			AND iou.wStatus = 'O' AND iou.wTranType IN ('SO','IO','CIO') 
		ORDER BY wCurDateTime DESC
	END
END