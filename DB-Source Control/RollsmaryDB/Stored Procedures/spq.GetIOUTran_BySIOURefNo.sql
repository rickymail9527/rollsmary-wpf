SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_BySIOURefNo]
(
	@pSPIOURefNo	VARCHAR(15),
	@pLineGrp		NVARCHAR(10)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pLineGrp = ISNULL(@pLineGrp, '');

	WITH cteAllIOUTran AS (
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo, wCurrCode,
		  wFxRate, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wTranType, wAmount, wAmountHKD, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt,
		  wIOUContractNoAgentCodeIn, wIOUContractNo, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID
	   FROM dbo.eIOUTran AS eit
	   UNION ALL
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo, wCurrCode,
		  wFxRate, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wTranType, wAmount, wAmountHKD, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt,
		  wIOUContractNoAgentCodeIn, wIOUContractNo, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID
	   FROM arch.vwIOUTran AS vit
	)
	SELECT iou.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, iou.wCounter, iou.wTranType
		,iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wFxRate, iou.wAmount
		,iou.wAmountHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt
		,iou.wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, iou.wVoidRid, ISNULL(iou.wIsVoid, 'N') AS wIsVoid, iou.wCageTotal
		,iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, iou.wSPIOURefNo, iou.wToken, iou.wCheckOutDateTime, m.wCName AS wCompCName, m.wShortName AS wCompShortName
		,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount
		,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE (iouCS.wAmountHKD - iouCS.wTotSetAmtHKD) END AS wPendingAmountHKD
		,a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp
		,a.wViewGrp, iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount, iou.wTotSetAmtHKD * 0.0 AS wAgentSelfTotalAmountHKD, 'N' AS wSMSSelected
		,iou.wCustomerRid AS wCustomerRowID, mc.wIDNo, iou.wTotSetAmt * 0.0 AS wPenaltyAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid, iou.wTotSetAmtHKD * 0.0 AS wPenaltyAmountHKD
		,iou.wPenaltyRtnAmountHKD, (CASE WHEN (isnull(iou.wBadDebt, '') = '' OR iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END) AS wBadDebt, iou.wIOUContractNo, iou.wIOUContractNoAgentCodeIn
		,iou.wCashIOUContractNo, iou.wBPlayRefNo, iou.wFBPlayRefNo, iou.wTelbSessionID, iou.wTelebetRid, iou.wTelebetSessionID
	FROM cteAllIOUTran AS iou LEFT OUTER JOIN
         cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
         dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN              
         dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
         dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID
	WHERE iou.wSPIOURefNo = @pSPIOURefNo
		  AND (a.wLineGrp = @pLineGrp OR @pLineGrp = '')
END


GO
