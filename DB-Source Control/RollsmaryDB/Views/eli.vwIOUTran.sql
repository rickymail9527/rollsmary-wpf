SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [eli].[vwIOUTran]
AS
WITH cteIOUBonusHold AS (SELECT        ertdi.wIOURefNo, 'Y' AS wHasIOUBonusHold
                                                             FROM            dbo.eRollTranDtl AS rtd WITH (NOLOCK)  LEFT JOIN 
																			 dbo.eRollTranDtlIOU AS ertdi ON ertdi.wReferRID=rtd.RowID	INNER JOIN
                                                                                      dbo.eIOUBonus AS iouB ON iouB.wRollTranNo = rtd.wTranNo INNER JOIN
                                                                                      dbo.eRollTran AS rt ON rt.wTranNo = rtd.wTranNo
                                                             WHERE        (iouB.wStatus = 'H') AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E'))
                                                             GROUP BY ertdi.wIOURefNo)
    SELECT        iou.RowID, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wCheckOutDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, 
                              iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wAmount, 
                              iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, 
                              iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, iou.wVoidRid, iou.wIsVoid, iou.wEliteCodeIn, 
                              aR.wAgentCode AS wAgentCodeRoll, aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, 
                              aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, m.wShortName AS wCompShortName, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') 
                              THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, 
                              a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, 
                              ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, 
                              ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, u.wCName AS wUserName, iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount, 
                              'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, uu.wCName AS wAuthCName, ISNULL(iouBH.wHasIOUBonusHold, '') AS wHasIOUBonusHold, 
                              mc.wIDNo, iou.wTotSetAmt * 0.0 AS wPenaltyAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid
     FROM            dbo.eIOUTran AS iou LEFT OUTER JOIN
                              dbo.eIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
                              dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
                              dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
                              dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
                              cteIOUBonusHold AS iouBH ON iouBH.wIOURefNo = iou.wRefNo LEFT OUTER JOIN
                              dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID






GO
