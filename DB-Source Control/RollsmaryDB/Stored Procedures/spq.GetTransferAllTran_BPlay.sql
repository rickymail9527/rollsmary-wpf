SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wType, wAmount, wCurrCode, wRefNo,
		wRemark, wSysRemark, wIsInternal, wCompNo, wCustomerRid, wGuid
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wType, wAmount, wCurrCode, wRefNo,
		wRemark, wSysRemark, wIsInternal, wCompNo, wCustomerRid, wGuid 
		FROM arch.vwCapitalTran AS vct WITH (nolock) 
	),cteAllChipTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wType, wTranType, wCashChip, wCurrCode, wStoreType, wRefNo, wRemark, wSysRemark, wIsInternal,
		wCompNo, wCustomerRid, wGuid
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wType, wTranType, wCashChip, wCurrCode, wStoreType, wRefNo, wRemark, wSysRemark, wIsInternal,
		wCompNo, wCustomerRid, wGuid 
		FROM arch.vwChipTran AS vct WITH (nolock) 
	),cteAllIOUTran AS (
		  SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wCurrCode, wReturnType, wRefNo, wIOUType, wRemark, wSysRemark,
		  wCompNo, wCustomerRid, wGuid
		  FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wCurrCode, wReturnType, wRefNo, wIOUType, wRemark, wSysRemark,
		  wCompNo, wCustomerRid, wGuid 
		  FROM arch.vwIOUTran AS vit WITH (nolock)
	),cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wCurrCode, wReturnType, wRefNo, wIOUType, wRemark, wSysRemark,
		wCompNo, wCustomerRid, wGuid
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wCurDateTime, wTranType, wAmount, wCurrCode, wReturnType, wRefNo, wIOUType, wRemark, wSysRemark,
		wCompNo, wCustomerRid, wGuid 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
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

	FROM cteAllChipTran  ct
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

	FROM cteAllCapitalTran  ct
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

	FROM cteAllIOUTran iou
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

	FROM cteAllSpecialIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	WHERE iou.wGuid = @pGuid 


	ORDER BY wCurDateTime

END

GO
