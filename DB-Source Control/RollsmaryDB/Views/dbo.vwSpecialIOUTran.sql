SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwSpecialIOUTran]
AS
SELECT   iou.RowID, m.wCurrCode AS wCompCurrCode, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, 
                iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wLoanDateTime, iou.wCheckOutDateTime, iou.wCurDateTime, 
                iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
                iou.wCreditAgentCodeIn, iou.wAgentStaff, iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, 
                iou.wRefNo, iou.wCurrCode, iou.wFxRate, mcurr.wCName AS wCurrName, iou.wSettleCurrCode, iou.wAmount, 
                iou.wAmountHKD, iou.wAmountForeign, iou.wFxRateHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, 
                iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, ISNULL(iou.wTotSetAmt, 0) 
                AS wTotSetAmt, iou.wToken, ISNULL(iou.wTotSetAmtHKD, 0) AS wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, 
                iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, aR.wAgentCode AS wAgentCodeRoll, iou.wGroupTotal, 
                iou.wGroupAllTotal, iou.wSettleCompNo, aR.wAgentCode_Old AS wAgentCode_OldRoll, 
                aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, 
                m.wShortName AS wCompShortName, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO') 
                THEN (iou.wAmount - ISNULL(iou.wTotSetAmt, 0)) ELSE (iouCS.wAmount - ISNULL(iouCS.wTotSetAmt, 0)) 
                END AS wPendingAmount, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO') 
                THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE (iouCS.wAmountHKD - ISNULL(iouCS.wTotSetAmtHKD, 
                0)) END AS wPendingAmountHKD, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, 
                a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, 
                ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, 
                ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, 
                u.wCName AS wUserName, ISNULL(iou.wTotSetAmt, 0) * 0.0 AS wAgentSelfTotalAmount, 'N' AS wSMSSelected, 
                iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName, mc.wIDNo, ISNULL(iou.wTotSetAmt, 0) 
                * 0.0 AS wPenaltyAmount, ISNULL(iou.wTotSetAmtHKD, 0) * 0.0 AS wPenaltyAmountHKD, iou.wPenaltyRtnAmount, 
                iou.wPenaltyRtnRid, iou.wSite, iou.wBetLocation, ml.wTitle AS wSiteName, a.wAgentCode_Display, iou.wIsVoid, 
                iou.wVoidRid, CAST('' AS NVARCHAR(15)) AS wIOURefNo, (CASE WHEN (ISNULL(iou.wBadDebt, '') = '' OR
                iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END) AS wBadDebt, iou.wOperateRefNo, opt.wStatus AS wOperateStatus, 
                (CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場'
                 WHEN opt.wStatus = '4' THEN N'結算' END) AS wOperateStatusDesc, iou.wForeignRefNo, iou.wForeignTourNo, 
                iou.wRateType, mcg.wCName AS wCageCName
FROM      dbo.eSpecialIOUTran AS iou LEFT OUTER JOIN
                dbo.eSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR') AND iouCS.wTranType IN ('SO', 'IO', 
                'CIO', 'TSO', 'CWO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
                dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
                dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
                dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
                dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN
                dbo.mLookUp AS ml ON iou.wSite = ml.wCode AND ml.wType = 'IOUSITE' LEFT OUTER JOIN
                dbo.mCurrency AS mcurr ON iou.wCurrCode = mcurr.wCurrCode LEFT OUTER JOIN
                dbo.eOperateTran AS opt ON opt.wRefNo = iou.wOperateRefNo LEFT OUTER JOIN
                dbo.mCage AS mcg ON mcg.wCageCodeIn = iou.wCageCodeIn
GO
