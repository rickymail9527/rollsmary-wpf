SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTran_ByRefNoType]
	/*
		版面：月結-->罰息調整管理（營運/海外）-->Dtl的單號碼
		Remark:這個sp有涉及到eOperateTran表分Operate db

		exec [spq].[GetSpecialIOUTran_ByRefNoType] 'FS000474','F','Q'
	*/
	@pRefNo varchar(15),
	@pType VARCHAR(50),
	@pLineGrp  NVARCHAR(10) --2017-05-03  R#31024 加上wLineGrp處理
AS
BEGIN
	SET NOCOUNT ON;
	DECLARE @sOpNewDbFlow  VARCHAR(1);
	SET @sOpNewDbFlow =  dbo.fnGetIsOpNewDbFlow();

	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot WITH (nolock)
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken		
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT iou.RowID, m.wCurrCode AS wCompCurrCode,m.wLocation AS wCompLocation,m.wLocationGrp AS wCompLocationGrp,iou.wCompNo, iou.wCageCodeIn, iou.wDate,iou.wLoanDateTime
			,iou.wCheckOutDateTime, iou.wCurDateTime,iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff
			,iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wFxRate,mcurr.wCName AS wCurrName,iou.wSettleCurrCode
			,iou.wAmount AS wAmount, iou.wAmountHKD,iou.wAmountForeign, iou.wFxRateHKD,	iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus
			,iou.wLastSettleDate, iou.wReturnType, isnull(iou.wTotSetAmt,0) as wTotSetAmt, iou.wToken, ISNULL(iou.wTotSetAmtHKD,0) AS wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn
			,iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, aR.wAgentCode AS wAgentCodeRoll, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo
			,aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, m.wShortName AS wCompShortName
			,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmount - isnull(iou.wTotSetAmt,0)) ELSE (iouCS.wAmount - isnull(iouCS.wTotSetAmt,0)) END AS wPendingAmount
			,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmountHKD - isnull(iou.wTotSetAmtHKD,0)) ELSE (iouCS.wAmountHKD - isnull(iouCS.wTotSetAmtHKD,0))	END AS wPendingAmountHKD,
			a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp
			,ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName
			,u.wCName AS wUserName, isnull(iou.wTotSetAmt,0) * 0.0 AS wAgentSelfTotalAmount, 'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName
			,mc.wIDNo, isnull(iou.wTotSetAmt,0) * 0.0 AS wPenaltyAmount, isnull(iou.wTotSetAmtHKD,0) * 0.0 AS wPenaltyAmountHKD, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid
			,iou.wSite,iou.wBetLocation,ml.wTitle as wSiteName, a.wAgentCode_Display as wAgentCode_Display,iou.wIsVoid,iou.wVoidRid, CAST('' AS NVARCHAR(15)) AS wIOURefNo
			,(CASE WHEN (isnull(iou.wBadDebt,'') = '' or iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END ) as wBadDebt, iou.wOperateRefNo 
			,(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS CHAR(1)) ELSE opt.wStatus END) AS wOperateStatus
			,(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NVARCHAR(3)) ELSE (CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場' WHEN opt.wStatus = '4' THEN N'結算' END) END) as wOperateStatusDesc
			,iou.wForeignRefNo, iou.wForeignTourNo 
		FROM cteAllSpecialIOUTran AS iou LEFT OUTER JOIN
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
	WHERE iou.wRefNo = @pRefNo AND iou.wType = @pType AND iou.wTranType LIKE '%O%' AND
		  (@pLineGrp = '' OR @pLineGrp IN (a.wLineGrp,a.wViewGrp)) --2017-05-03  R#31024 加上wLineGrp處理
	ORDER BY wCheckOutDateTime DESC;
END

GO
