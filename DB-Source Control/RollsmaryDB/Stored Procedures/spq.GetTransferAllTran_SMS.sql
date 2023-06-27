SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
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

	;WITH cteAllCapitalTran AS (
		SELECT ect.RowID, ect.wAgentCodeIn, ect.wCurDateTime, ect.wTranType, ect.wType, ect.wAmount, ect.wCurrCode, ect.wRefNo,
		ect.wRemark, ect.wSysRemark, ect.wIsInternal, ect.wCompNo, ect.wCustomerRid, ect.wGuid, ect.wPrtPage
		FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wAgentCodeIn, vct.wCurDateTime, vct.wTranType, vct.wType, vct.wAmount, vct.wCurrCode, vct.wRefNo,
		vct.wRemark, vct.wSysRemark, vct.wIsInternal, vct.wCompNo, vct.wCustomerRid, vct.wGuid, vct.wPrtPage
		FROM arch.vwCapitalTran AS vct WITH (nolock) 
	), cteAllChipTran AS (
		SELECT ect.RowID, ect.wAgentCodeIn, ect.wCurDateTime, ect.wType, ect.wTranType, ect.wCashChip, ect.wCurrCode, ect.wStoreType, ect.wRefNo, ect.wRemark, ect.wSysRemark, ect.wIsInternal,
		ect.wCompNo, ect.wCustomerRid, ect.wGuid, ect.wPrtPage
		FROM dbo.eChipTran AS ect WITH (nolock)
		UNION ALL
		SELECT vct.RowID, vct.wAgentCodeIn, vct.wCurDateTime, vct.wType, vct.wTranType, vct.wCashChip, vct.wCurrCode, vct.wStoreType, vct.wRefNo, vct.wRemark, vct.wSysRemark, vct.wIsInternal,
		vct.wCompNo, vct.wCustomerRid, vct.wGuid, vct.wPrtPage
		FROM arch.vwChipTran AS vct WITH (nolock) 
	), cteAllIOUTran AS (
		  SELECT RowID, wCurDateTime, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo, wIOUType, wRemark, wSysRemark,
		  wCompNo, wAgentCodeIn, wCustomerRid, wGuid  
		  FROM dbo.eIOUTran AS eit WITH (nolock)
		  UNION ALL
		  SELECT RowID, wCurDateTime, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo, wIOUType, wRemark, wSysRemark,
		  wCompNo, wAgentCodeIn, wCustomerRid, wGuid   
		  FROM arch.vwIOUTran AS vit WITH (nolock)
	), cteAllTransferCentre AS (
		SELECT etc.wGuid, etc.wRollBackGuid, etc.wCanVoid, etc.wUpdDt, etc.wRollBackUpdDt, etc.wRollBackRemark, etc.wCompNo, etc.wShiftDate, etc.wShift, etc.wUpdBy,
		etc.wAuthBy, etc.wRollBackUpdBy, etc.wRollBackAuthBy
		FROM dbo.eTransferCentre AS etc WITH (nolock)
		-- UNION ALL
		-- SELECT vtc.wGuid, vtc.wRollBackGuid, vtc.wCanVoid, vtc.wUpdDt, vtc.wRollBackUpdDt, vtc.wRollBackRemark, vtc.wCompNo, vtc.wShiftDate, vtc.wShift, vtc.wUpdBy,
		-- vtc.wAuthBy, vtc.wRollBackUpdBy, vtc.wRollBackAuthBy 
		-- FROM arch.vwTransferCentre AS vtc WITH (nolock)
	), cteAllRemittanceTran AS (
	   SELECT ert.RowID, ert.wGuid FROM dbo.eRemittanceTran AS ert WITH (nolock)
	   UNION ALL
	   SELECT vrt.RowID, vrt.wGuid FROM arch.vwRemittanceTran AS vrt WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wGuid, wCurDateTime, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo, wIOUType,
		wRemark, wSysRemark, wCompNo, wAgentCodeIn, wCustomerRid
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wGuid, wCurDateTime, wTranType, wAmount, wPenaltyRtnAmount, wCurrCode, wReturnType, wRefNo, wIOUType,
		wRemark, wSysRemark, wCompNo, wAgentCodeIn, wCustomerRid 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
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
	,wCurrCode = (CASE WHEN ct.wCurrCode = 'VND' THEN 'DONG' ELSE ct.wCurrCode END)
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
	FROM cteAllChipTran  ct
	INNER JOIN dbo.mCompany mc 
	ON ct.wCompNo = mc.wCompNo
	INNER JOIN dbo.mAgent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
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
	LEFT JOIN cteAllRemittanceTran ert
	ON ert.wGuid = ct.wGuid
	WHERE ct.wGuid = @pGuid  AND ct.wAgentCodeIn = @pAgentCodeIn AND ct.wIsInternal <> 'Y'
	AND ((RIGHT(@pGuid,3) = 'DTC' AND ct.wStoreType = 'CHIP_DIS') OR RIGHT(@pGuid,3) != 'DTC') -- 交易碼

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
	,wCurrCode = (CASE WHEN ct.wCurrCode = 'VND' THEN 'DONG' ELSE ct.wCurrCode END)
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
	FROM cteAllCapitalTran  ct
	INNER JOIN dbo.mCompany mc 
	ON ct.wCompNo = mc.wCompNo
	INNER JOIN dbo.mAgent ag
	ON ct.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mCustomer cust
	ON ct.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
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
	,wCurrCode = (CASE WHEN iou.wCurrCode = 'VND' THEN 'DONG' ELSE iou.wCurrCode END)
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
	FROM cteAllIOUTran iou
	INNER JOIN dbo.mCompany mc 
	ON iou.wCompNo = mc.wCompNo
	INNER JOIN dbo.mAgent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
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
	,wCurrCode = (CASE WHEN iou.wCurrCode = 'VND' THEN 'DONG' ELSE iou.wCurrCode END)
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
	FROM cteAllSpecialIOUTran iou
	INNER JOIN dbo.mCompany mc 
	ON iou.wCompNo = mc.wCompNo
	INNER JOIN dbo.mAgent ag
	ON iou.wAgentCodeIn = ag.wAgentCodeIn
	LEFT JOIN dbo.mCustomer cust
	ON iou.wCustomerRid = cust.RowID
	LEFT JOIN cteAllTransferCentre etc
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


	ORDER BY ct.wCurDateTime

END

GO
