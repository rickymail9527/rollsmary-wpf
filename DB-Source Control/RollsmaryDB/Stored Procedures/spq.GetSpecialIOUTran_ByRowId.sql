SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE PROCEDURE [spq].[GetSpecialIOUTran_ByRowId]
(
/*
	Date : 2016-07-15
	Page : MarkerDtlV2
	版面: 綜合借貸Popup, 貸款管理, B數管理, 海外貸款管理, 營運貸款管理 ,電投, 個人借貸管理, 查數易, 搜尋借貸
*/
	@pRowId	bigint,
	@pRefNo	 VARCHAR(15) = ''
)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @HasIOUBonus char(1) = 'N' -- Y = 月結M凍結 | N = NO | A = 贖
	,@HoldStoreAmount NUMERIC(18,4) = 0 -- HOLD 卡出M
	,@HoldStoreCurrCode VARCHAR(3) = ''
	,@sOpNewDbFlow  VARCHAR(1);

	SET @sOpNewDbFlow =  [dbo].[fnGetIsOpNewDbFlow]();
	SET @pRefNo = ISNULL(@pRefNo,'')

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wShowType from arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wShowType from dbo.eRollTran WITH (nolock)
	), cteAllRollTranDtl AS
	(
		Select RowID, wTranNo, wIOURefNo from arch.vwRollTranDtl WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wIOURefNo from dbo.eRollTranDtl WITH (nolock)
	), cteAllIOUBonus AS (
	     SELECT RowID, wRollTranNo, wStatus, wHoldAgentCodeIn FROM dbo.eIOUBonus AS eib WITH (nolock)
	     UNION ALL
	     SELECT RowID, wRollTranNo, wStatus, wHoldAgentCodeIn FROM arch.vwIOUBonus AS vib WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wAgentCodeIn, wRefNo, wTranType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wAgentCodeIn, wRefNo, wTranType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	), cteIOUBonus AS (
		SELECT iouB.* , iou.wAgentCodeIn
		FROM cteAllSpecialIOUTran AS iou 
		INNER JOIN
    		cteAllRollTranDtl rtd WITH (NOLOCK) ON iou.wRefNo = rtd.wIOURefNo
		INNER JOIN
    		cteAllIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
		INNER JOIN
			cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
		WHERE 
		((iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> ''))
		AND iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO')
		AND iouB.wStatus IN ('H','I','C')
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
	)

	SELECT @HasIOUBonus = 
	CASE WHEN COUNT(*) > 0 AND (SELECT COUNT(*) FROM cteIOUBonus WHERE cteIOUBonus.wHoldAgentCodeIn = cteIOUBonus.wAgentCodeIn) > 0 THEN 'A' 
	WHEN COUNT(*) > 0 THEN 'Y' 
	ELSE 'N' END FROM cteIOUBonus

	;WITH cteAllCapitalTran AS (
		SELECT RowID, wAmount, wCurrCode, wIOURid, wIOURefNo FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID, wAmount, wCurrCode, wIOURid, wIOURefNo FROM arch.vwCapitalTran AS vct WITH (nolock) 
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wRefNo, wTranType FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wRefNo, wTranType FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT @HoldStoreAmount = cap.wAmount 
	,@HoldStoreCurrCode = cap.wCurrCode
	FROM cteAllSpecialIOUTran iou
	INNER JOIN cteAllSpecialIOUTran iouCS
	ON iou.wRefNo = iouCS.wRefNo
	AND iouCS.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO')
	INNER JOIN cteAllCapitalTran cap
	ON cap.wIOURid = iouCS.RowID
	AND cap.wIOURefNo = iouCS.wRefNo
	--AND cap.wStatus = 'O' --from v2db
	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO'));

	--columns are used to transfer data to spa.SetXXXXXX
	WITH cteAllOperateTran AS (
		  SELECT eot.wRefNo, eot.wStatus FROM dbo.eOperateTran AS eot WITH (nolock)
		--   UNION ALL
		--   SELECT vot.wRefNo, vot.wStatus FROM arch.vwOperateTran AS vot WITH (nolock)
	), cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken, wGuid, wRollSource, wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn 
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken, wGuid, wRollSource, wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn  
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT iou.RowID, m.wCurrCode AS wCompCurrCode,m.wLocation AS wCompLocation,m.wLocationGrp AS wCompLocationGrp,iou.wCompNo, iou.wCageCodeIn, iou.wDate,iou.wLoanDateTime
			,iou.wCheckOutDateTime, iou.wCurDateTime,iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff
			,iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wFxRate,mcurr.wCName AS wCurrName,iou.wSettleCurrCode
			,iou.wAmount AS wAmount, iou.wAmountHKD,iou.wAmountForeign, iou.wFxRateHKD,	iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus
			,iou.wLastSettleDate, iou.wReturnType, isnull(iou.wTotSetAmt,0) as wTotSetAmt, iou.wToken, ISNULL(iou.wTotSetAmtHKD,0) AS wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn
			,iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, aR.wAgentCode AS wAgentCodeRoll, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo
			,aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, mc2.wShortName AS wCompShortName
			,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmount - isnull(iou.wTotSetAmt,0)) ELSE (iouCS.wAmount - isnull(iouCS.wTotSetAmt,0)) END AS wPendingAmount
			,CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO') THEN (iou.wAmountHKD - isnull(iou.wTotSetAmtHKD,0)) ELSE (iouCS.wAmountHKD - isnull(iouCS.wTotSetAmtHKD,0))	END AS wPendingAmountHKD,
			a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp
			,ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName
			,u.wCName AS wUserName, isnull(iou.wTotSetAmt,0) * 0.0 AS wAgentSelfTotalAmount, 'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName
			,mc.wIDNo, isnull(iou.wTotSetAmt,0) * 0.0 AS wPenaltyAmount, isnull(iou.wTotSetAmtHKD,0) * 0.0 AS wPenaltyAmountHKD, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid
			,iou.wSite,iou.wBetLocation,ml.wTitle as wSiteName, a.wAgentCode_Display as wAgentCode_Display,iou.wIsVoid,iou.wVoidRid, CAST('' AS NVARCHAR(15)) AS wIOURefNo
			,(CASE WHEN (isnull(iou.wBadDebt,'') = '' or iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END ) as wBadDebt, iou.wOperateRefNo
			,(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS CHAR(1)) ELSE opt.wStatus END) AS wOperateStatus
			,(CASE WHEN @sOpNewDbFlow = 'Y' THEN CAST(NULL AS NVARCHAR(3)) ELSE (CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場' WHEN opt.wStatus = '4' THEN N'結算' END) END) AS wOperateStatusDesc
			,iou.wForeignRefNo, iou.wForeignTourNo ,iou.wRollSource, iou.wRateType,iou.wHoldStoreRate,iou.wMaxIOUHoldAmt,iou.wCreditAgentCodeIn,aC.wAgentCode_Display AS wCreditAgentCode_Display, @HasIOUBonus AS wHasIOUBonus
			,agiou.wFreezeAmt AS wRemainFreezeAmount, @HoldStoreAmount AS wHoldStoreAmount, @HoldStoreCurrCode AS wHoldStoreCurrCode, iou.wGuid, mc2.wCName AS wCageCName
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
			cteAllOperateTran opt on opt.wRefNo = iou.wOperateRefNo LEFT JOIN 
			dbo.mAgent AS aC WITH (NOLOCK) ON iou.wCreditAgentCodeIn = aC.wAgentCodeIn LEFT JOIN 
			dbo.mAgentIOU AS agiou ON iou.RowID = agiou.wRefRID AND iou.wRefNo = agiou.wRefNo LEFT OUTER JOIN
			dbo.mCage AS mc2 WITH (NOLOCK) ON mc2.wCageCodeIn = iou.wCageCodeIn

	WHERE iou.RowID = @pRowId OR (@pRowID = 0 AND (iou.wRefNo = @pRefNo AND iou.wTranType IN ('SO', 'IO', 'CIO','TSO','CWO')));
END


GO
