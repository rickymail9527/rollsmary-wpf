-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetTransferAllTran_BPlay] 
	@pGuid AS VARCHAR(30)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	SELECT 'CHIP' AS wTransferType
	,ct.RowID
	,ct.wAgentCodeIn
	,ct.wCurDateTime
	,mc.wCName AS wCompCName
	,ag.wAgentCode_Display
	,ag.wCName AS wAgentCName
	,cust.wCustCName AS wCustName
	,CASE WHEN ct.wType = 'I' THEN CONCAT ('I',ct.wTranType) ELSE ct.wTranType END AS wTranType
	,ct.wCashChip AS wAmount
	,ct.wCurrCode
	,ct.wStoreType AS wSubType
	,ct.wRefNo
	,ct.wType
	,ct.wRemark
	,ct.wSysRemark
	,ct.wIsInternal

	FROM echiptran  ct
	INNER JOIN mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	WHERE ct.wGuid = @pGuid  

	UNION

	SELECT 'CAPITAL' AS wTransferType
	,ct.RowID
	,ct.wAgentCodeIn
	,ct.wCurDateTime
	,mc.wCName AS wCompCName
	,ag.wAgentCode_Display
	,ag.wCName AS wAgentCName
	,cust.wCustCName AS wCustName
	,CONCAT(ct.wType,ct.wTranType) AS wTranType
	,ct.wAmount AS wAmount
	,ct.wCurrCode
	,'' AS wSubType
	,ct.wRefNo
	,ct.wType
	,ct.wRemark
	,ct.wSysRemark
	,ct.wIsInternal

	FROM dbo.eCapitalTran  ct
	INNER JOIN mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	WHERE ct.wGuid = @pGuid  

	UNION

	SELECT 'IOU' AS wTransferType
	,iou.RowID
	,iou.wAgentCodeIn
	,iou.wCurDateTime
	,mc.wCName AS wCompCName
	,ag.wAgentCode_Display
	,ag.wCName AS wAgentCName
	,cust.wCustCName AS wCustName
	,iou.wTranType
	,iou.wAmount AS wAmount
	,iou.wCurrCode
	,iou.wReturnType AS wSubType
	,iou.wRefNo
	,iou.wIOUType AS wType
	,iou.wRemark
	,iou.wSysRemark
	,'N' AS wIsInternal

	FROM dbo.eIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	WHERE iou.wGuid = @pGuid 

	UNION

	SELECT 'SPIOU' AS wTransferType
	,iou.RowID
	,iou.wAgentCodeIn
	,iou.wCurDateTime
	,mc.wCName AS wCompCName
	,ag.wAgentCode_Display
	,ag.wCName AS wAgentCName
	,cust.wCustCName AS wCustName
	,iou.wTranType
	,iou.wAmount AS wAmount
	,iou.wCurrCode
	,iou.wReturnType AS wSubType
	,iou.wRefNo
	,iou.wIOUType AS wType
	,iou.wRemark
	,iou.wSysRemark
	,'N' AS wIsInternal

	FROM dbo.eSpecialIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	WHERE iou.wGuid = @pGuid 


	ORDER BY wCurDateTime

END