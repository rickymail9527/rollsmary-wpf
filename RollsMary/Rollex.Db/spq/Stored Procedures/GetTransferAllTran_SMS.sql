-- =============================================
-- Author:		<Author,,Name>
-- Create date: <Create Date,,>
-- Description:	<Description,,>
-- =============================================
CREATE PROCEDURE [spq].[GetTransferAllTran_SMS] 
	@pGuid AS VARCHAR(30),
	@pAgentCodeIn AS VARCHAR(14)
AS
BEGIN
	-- SET NOCOUNT ON added to prevent extra result sets from
	-- interfering with SELECT statements.
	SET NOCOUNT ON;

	
	SELECT 
	wTransferType = 'CHIP'
	,ct.RowID
	,ct.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,ag.wAgentCode_Display
	,wAgentCName = ag.wCName
	,wCustName = cust.wCustCName 
	,wTranType = ct.wTranType
	,wAmount = ct.wCashChip
	,wPenalty = 0 
	,ct.wCurrCode
	,wSubType = ct.wStoreType
	,ct.wRefNo
	,ct.wType
	,ct.wRemark
	,ct.wSysRemark
	,ct.wIsInternal
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift
	,ct.wPrtPage
	,ISNULL(ert.RowID,0) AS wRemittanceRID
	FROM echiptran  ct
	INNER JOIN mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON ct.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	LEFT JOIN dbo.eRemittanceTran ert
	ON ert.wGuid = ct.wGuid
	WHERE ct.wGuid = @pGuid  AND ct.wAgentCodeIn = @pAgentCodeIn AND ct.wIsInternal <> 'Y'

	UNION

	SELECT 
	wTransferType = 'CAPITAL'
	,ct.RowID
	,ct.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,ag.wAgentCode_Display
	,wAgentCName = ag.wCName
	,wCustName = cust.wCustCName
	,wTranType = ct.wTranType
	,wAmount = ct.wAmount
	,wPenalty = 0
	,ct.wCurrCode
	,wSubType = ''
	,ct.wRefNo
	,ct.wType
	,ct.wRemark
	,ct.wSysRemark
	,ct.wIsInternal
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift
	,ct.wPrtPage
	,0 AS wRemittanceRID
	FROM dbo.eCapitalTran  ct
	INNER JOIN mcompany mc 
	ON ct.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON ct.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE ct.wGuid = @pGuid  AND ct.wAgentCodeIn = @pAgentCodeIn AND ct.wIsInternal <> 'Y'

	UNION

	SELECT 
	wTransferType = 'IOU'
	,iou.RowID
	,iou.wCurDateTime
	,mc.wCompNo
	,mc.wCName AS wCompCName
	,ag.wAgentCode_Display
	,ag.wCName AS wAgentCName
	,cust.wCustCName AS wCustName
	,iou.wTranType
	,iou.wAmount AS wAmount
	,iou.wPenaltyRtnAmount AS wPenalty
	,iou.wCurrCode
	,iou.wReturnType AS wSubType
	,iou.wRefNo
	,iou.wIOUType AS wType
	,iou.wRemark
	,iou.wSysRemark
	,wIsInternal = 'N'
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift
	,1 AS wPrtPage
	,0 AS wRemittanceRID
	FROM dbo.eIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON iou.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE iou.wGuid = @pGuid AND iou.wAgentCodeIn = @pAgentCodeIn

	UNION

	SELECT 
	wTransferType = 'SPIOU'
	,iou.RowID
	,iou.wCurDateTime
	,mc.wCompNo
	,wCompCName = mc.wCName
	,ag.wAgentCode_Display
	,wAgentCName = ag.wCName
	,wCustName = cust.wCustCName
	,iou.wTranType
	,wAmount = iou.wAmount
	,wPenalty = iou.wPenaltyRtnAmount
	,iou.wCurrCode
	,wSubType = iou.wReturnType
	,iou.wRefNo
	,wType = iou.wIOUType
	,iou.wRemark
	,iou.wSysRemark
	,wIsInternal = 'N'
	,wIsVoid = CASE WHEN ISNULL(wRollBackGuid,'') = '' THEN 'N' ELSE 'Y' END
	,wCanVoid = ISNULL(etc.wCanVoid,'N')
	,wUpdByCName = usr1.wCName 
	,wAuthByCName = usr2.wCName
	,etc.wUpdDt
	,wRollBackUpdByCName = usr3.wCName 
	,wRollBackAuthByCName = usr4.wCName
	,etc.wRollBackUpdDt
	,etc.wRollBackRemark
	,wMainCompNo = etc.wCompNo
	,wMainCompNoCName = mc1.wCName
	,etc.wShiftDate
	,etc.wShift
	,1 AS wPrtPage
	,0 AS wRemittanceRID
	FROM dbo.eSpecialIOUTran iou
	INNER JOIN mcompany mc 
	ON iou.wcompno = mc.wcompNo
	INNER JOIN magent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN eTransferCentre etc
	ON iou.wGuid = etc.wGuid

	LEFT JOIN dbo.mCompany mc1
	ON etc.wCompNo = mc1.wCompNo

	LEFT JOIN dbo.mUsr usr1
	ON etc.wUpdBy = usr1.RowID
	LEFT JOIN dbo.mUsr usr2
	ON etc.wAuthBy = usr2.RowID

	LEFT JOIN dbo.mUsr usr3
	ON etc.wRollBackUpdBy = usr3.RowID
	LEFT JOIN dbo.mUsr usr4
	ON etc.wRollBackAuthBy = usr4.RowID
	WHERE iou.wGuid = @pGuid AND iou.wAgentCodeIn = @pAgentCodeIn


	ORDER BY wCurDateTime

END