SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTran_View_ByRowID_Queue]
(
	/*Get 所有Field,   vwSpecialIOUTran
	   For sync to cali 
	*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*舊代碼  
	vwSpecialIOUTran _specIOUTran = pDb.vwSpecialIOUTrans.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
	*/
	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot WITH (nolock)
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot WITH (nolock)
	),
	cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate,wLoanDateTime,wCheckOutDateTime, wCurDateTime, wInputDateTime, wShift, 
		wCounter, wTranType, wIOUType, wAgentCodeIn , wAgentCodeInRoll, wAgentStaff, wCustomerRid, wOrgDate, wRefNo, wCurrCode,
		wFxRate, wSettleCurrCode, wAmount, wAmountHKD, wAmountForeign, wFxRateHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wToken, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy,
		wUpdDt, wAuthBy, wConditionType, wGroupTotal, wGroupAllTotal, wSettleCompNo, wPenaltyRtnAmount, wPenaltyRtnRid, wType,
		wIsVoid, wVoidRid, wSite, wBetLocation, wBadDebt, wOperateRefNo, wForeignRefNo, wForeignTourNo, wGuid, wSysRemark
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate,wLoanDateTime,wCheckOutDateTime, wCurDateTime, wInputDateTime, wShift, 
		wCounter, wTranType, wIOUType, wAgentCodeIn , wAgentCodeInRoll, wAgentStaff, wCustomerRid, wOrgDate, wRefNo, wCurrCode,
		wFxRate, wSettleCurrCode, wAmount, wAmountHKD, wAmountForeign, wFxRateHKD, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn,
		wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wToken, wTotSetAmtHKD, wReferRID, wPeriodCodeIn, wUpdBy,
		wUpdDt, wAuthBy, wConditionType, wGroupTotal, wGroupAllTotal, wSettleCompNo, wPenaltyRtnAmount, wPenaltyRtnRid, wType,
		wIsVoid, wVoidRid, wSite, wBetLocation, wBadDebt, wOperateRefNo, wForeignRefNo, wForeignTourNo, wGuid, wSysRemark 
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	),
	cteViewSpIOUTran AS(
	SELECT   iou.RowID, m.wCurrCode AS wCompCurrCode,m.wLocation AS wCompLocation,m.wLocationGrp AS wCompLocationGrp,iou.wCompNo, iou.wCageCodeIn, iou.wDate,iou.wLoanDateTime,iou.wCheckOutDateTime, iou.wCurDateTime,iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, 
            iou.wAgentCodeInRoll, iou.wAgentStaff, iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wFxRate,mcurr.wCName AS wCurrName,iou.wSettleCurrCode,iou.wAmount AS wAmount, iou.wAmountHKD,iou.wAmountForeign, 
			iou.wFxRateHKD,
            iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, ISNULL(iou.wTotSetAmt,0) AS wTotSetAmt, 
            iou.wToken,
			ISNULL(iou.wTotSetAmtHKD,0) AS wTotSetAmtHKD, 
            iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, aR.wAgentCode AS wAgentCodeRoll, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, 
            aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, 
            m.wShortName AS wCompShortName,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmount - ISNULL(iou.wTotSetAmt,0)) ELSE (iouCS.wAmount - ISNULL(iouCS.wTotSetAmt,0))
            END AS wPendingAmount,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD,0)) ELSE (iouCS.wAmountHKD - ISNULL(iouCS.wTotSetAmtHKD,0))
            END AS wPendingAmountHKD,
			a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, 
            a.wAllLevelAgentCodeIn, a.wLineGrp, ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, 
            ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, u.wCName AS wUserName, ISNULL(iou.wTotSetAmt,0) * 0.0 AS wAgentSelfTotalAmount, 
            'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName, mc.wIDNo, ISNULL(iou.wTotSetAmt,0) * 0.0 AS wPenaltyAmount, ISNULL(iou.wTotSetAmtHKD,0) * 0.0 AS wPenaltyAmountHKD, 
            iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid, iou.wSite,iou.wBetLocation,ml.wTitle AS wSiteName, a.wAgentCode_Display AS wAgentCode_Display,iou.wIsVoid,iou.wVoidRid,
            wIOURefNo = CAST('' AS NVARCHAR(15)),(CASE WHEN (ISNULL(iou.wBadDebt,'') = '' OR iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END ) AS wBadDebt,
			iou.wOperateRefNo, opt.wStatus AS wOperateStatus, 
			(CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場' WHEN opt.wStatus = '4' THEN N'結算' END) as wOperateStatusDesc,
			iou.wForeignRefNo, iou.wForeignTourNo 
	FROM   cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
			cteAllSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','TSR','CWR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID Left JOin
			dbo.mLookUp as ml on iou.wSite=ml.wCode and ml.wType IN ('IOUSITE','F_GAMESITE') LEFT JOIN
			dbo.mCurrency as mcurr on iou.wCurrCode=mcurr.wCurrCode LEFT JOIN
			cteAllOperateTran opt on opt.wRefNo = iou.wOperateRefNo
	)
	SELECT * 
		FROM cteViewSpIOUTran
		WHERE RowID = @pRowID;
	
END

GO
