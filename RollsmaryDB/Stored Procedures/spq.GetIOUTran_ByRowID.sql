SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_ByRowID]
/*貸款管理--記錄--byRowID
  EXEC [spq].[GetIOUTran_ByRowID] 1000000001, ''
*/
	@pRowID	 BIGINT,
	@pRefNo	 VARCHAR(15) = ''
AS
BEGIN
	SET @pRowID = ISNULL(@pRowID,0);
	SET @pRefNo = ISNULL(@pRefNo,'');

	DECLARE @HasIOUBonus char(1) = 'N' -- Y = 月結M凍結 | N = NO | A = 贖 
	,@HoldStoreAmount NUMERIC(18,4) = 0 -- HOLD 卡出M
	,@HoldStoreCurrCode VARCHAR(3) = ''

	;With cteAllRollTran AS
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
	     SELECT
		    eib.RowID, eib.wRollTranNo, eib.wDiffAmt, eib.wHoldAgentCodeIn, eib.wHoldDatetime, eib.wCompleteDatetime, eib.wCompleteYear, eib.wCompleteMonth,
		    eib.wStatus, eib.wPartialPercentage, eib.wShareRolling, eib.wIOURolling, eib.wCIOURolling, eib.wUpdBy, eib.wUpdDt, eib.wCurrCode, eib.wFxRate,
		    eib.wMIOURolling
	     FROM dbo.eIOUBonus AS eib
	     UNION ALL
	     SELECT
		    vib.RowID, vib.wRollTranNo, vib.wDiffAmt, vib.wHoldAgentCodeIn, vib.wHoldDatetime, vib.wCompleteDatetime, vib.wCompleteYear, vib.wCompleteMonth,
		    vib.wStatus, vib.wPartialPercentage, vib.wShareRolling, vib.wIOURolling, vib.wCIOURolling, vib.wUpdBy, vib.wUpdDt, vib.wCurrCode, vib.wFxRate,
		    vib.wMIOURolling
	     FROM arch.vwIOUBonus AS vib
	), cteAllIOUTran AS (
		  SELECT wAgentCodeIn, wRefNo, RowID, wTranType FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wAgentCodeIn, wRefNo, RowID, wTranType FROM arch.vwIOUTran AS vit
	), cteIOUBonus AS (
		SELECT iouB.* , iou.wAgentCodeIn 
		FROM cteAllIOUTran AS iou 
		INNER JOIN
    		cteAllRollTranDtl rtd WITH (NOLOCK) ON iou.wRefNo = rtd.wIOURefNo
		INNER JOIN
    		cteAllIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
		INNER JOIN
			cteAllRollTran rt ON rt.wTranNo = rtd.wTranNo
		WHERE 
		((iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> ''))
		AND iou.wTranType IN ('SO', 'IO', 'CIO')
		AND iouB.wStatus IN ('H','I','C')
		AND ISNULL(rt.wShowType,'') in ('','BX','E')
	)

	SELECT @HasIOUBonus = 
	CASE WHEN COUNT(*) > 0 AND (SELECT COUNT(*) FROM cteIOUBonus WHERE cteIOUBonus.wHoldAgentCodeIn = cteIOUBonus.wAgentCodeIn) > 0 THEN 'A' 
	WHEN COUNT(*) > 0 THEN 'Y' 
	ELSE 'N' END FROM cteIOUBonus

	;WITH cteAllCapitalTran AS (
		SELECT RowID,wAmount,wCurrCode,wIOURid,wIOURefNo FROM dbo.eCapitalTran AS ect WITH (nolock)
		UNION ALL
		SELECT RowID,wAmount,wCurrCode,wIOURid,wIOURefNo FROM arch.vwCapitalTran AS vct WITH (nolock)
	),
	cteAllIOUTran AS (
		  SELECT wRefNo, wTranType, RowID FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT wRefNo, wTranType, RowID FROM arch.vwIOUTran AS vit
	)
	SELECT @HoldStoreAmount = cap.wAmount 
	,@HoldStoreCurrCode = cap.wCurrCode
	FROM cteAllIOUTran iou
	INNER JOIN cteAllIOUTran iouCS
	ON iou.wRefNo = iouCS.wRefNo
	AND iouCS.wTranType IN ('SO', 'IO', 'CIO')
	INNER JOIN cteAllCapitalTran cap
	ON cap.wIOURid = iouCS.RowID
	AND cap.wIOURefNo = iouCS.wRefNo
	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

	WITH cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo, wCurrCode,
		  wFxRate, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wTranType, wAmount, wAmountHKD, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wGuid, wSysRemark,
		  wIOUContractNoAgentCodeIn, wIOUContractNo, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID,
		  wRollSource, wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn, eit.wSourceCurrCode, eit.wSourceFxRate
		  FROM dbo.eIOUTran AS eit
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wOrgDate, wRefNo, wCurrCode,
		  wFxRate, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wSettleCompNo, wSPIOURefNo, wToken,
		  wCheckOutDateTime, wTranType, wAmount, wAmountHKD, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD, wBadDebt, wGuid, wSysRemark,
		  wIOUContractNoAgentCodeIn, wIOUContractNo, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wTelebetRid, wTelebetSessionID,
		  wRollSource, wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn, vit.wSourceCurrCode, vit.wSourceFxRate
		  FROM arch.vwIOUTran AS vit
	)
	SELECT iou.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wShift, 
			iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, 
			iou.wRefNo, iou.wCurrCode, iou.wFxRate, iou.wAmount, iou.wAmountHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, 
			iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, iou.wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, 
			iou.wConditionType, iou.wVoidRid, ISNULL(iou.wIsVoid, 'N') AS wIsVoid, iou.wCageTotal, iou.wGroupTotal, iou.wGroupAllTotal, iou.wSettleCompNo, iou.wSPIOURefNo, 
			iou.wToken, iou.wCheckOutDateTime, aR.wAgentCode AS wAgentCodeRoll, aR.wAgentCode_Old AS wAgentCode_OldRoll, 
			aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, mc2.wShortName AS wCompShortName, 
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount, 
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE (iouCS.wAmountHKD - iouCS.wTotSetAmtHKD) 
			END AS wPendingAmountHKD, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
			a.wAgentCode_Display, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, ag.wAgentCode AS wGuarantorCode, 
			ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, 
			u.wCName AS wUserName, u.wUsrId AS wUsrID, iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount, iou.wTotSetAmtHKD * 0.0 AS wAgentSelfTotalAmountHKD, 
			'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, uu.wUsrId AS wAuthUsrID, uu.wCName AS wAuthCName, mc.wIDNo, 
			iou.wTotSetAmt * 0.0 AS wPenaltyAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid, iou.wTotSetAmtHKD * 0.0 AS wPenaltyAmountHKD, 
			iou.wPenaltyRtnAmountHKD, (CASE WHEN (isnull(iou.wBadDebt, '') = '' OR
			iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END) AS wBadDebt, iou.wIOUContractNo, iou.wIOUContractNoAgentCodeIn, iou.wCashIOUContractNo, iou.wBPlayRefNo, 
			iou.wFBPlayRefNo
			,iou.wTelbSessionID,iou.wGuid,iou.wRollSource,iou.wRateType, iou.wTelebetRid, iou.wTelebetSessionID
			,iou.wHoldStoreRate,iou.wMaxIOUHoldAmt,iou.wCreditAgentCodeIn,aC.wAgentCode_Display AS wCreditAgentCode_Display, @HasIOUBonus AS wHasIOUBonus			
			,agiou.wFreezeAmt AS wRemainFreezeAmount, @HoldStoreAmount AS wHoldStoreAmount, @HoldStoreCurrCode AS wHoldStoreCurrCode, mc2.wCName AS wCageCName,
			oa.wOARefNo, iou.wSourceCurrCode, iou.wSourceFxRate
	FROM	cteAllIOUTran AS iou LEFT OUTER JOIN
			cteAllIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN 
			dbo.mAgent AS aC WITH (NOLOCK) ON iou.wCreditAgentCodeIn = aC.wAgentCodeIn LEFT JOIN 
			dbo.mAgentIOU AS agiou ON iou.RowID = agiou.wRefRID AND iou.wRefNo = agiou.wRefNo LEFT OUTER JOIN
			dbo.mCage AS mc2 WITH (NOLOCK) ON mc2.wCageCodeIn = iou.wCageCodeIn LEFT JOIN
			dbo.eIOUTranOA oa WITH (NOLOCK) ON iou.RowID = oa.wIOURID


	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

END


GO
