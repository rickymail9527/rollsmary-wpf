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

	;WITH cteIOUBonus AS (
		SELECT iouB.* , iou.wAgentCodeIn 
		FROM dbo.eIOUTran AS iou 
		INNER JOIN
    		eROllTranDtl rtd WITH (NOLOCK) ON iou.wRefNo = rtd.wIOURefNo
		INNER JOIN
    		eIOUBonus iouB ON rtd.wTranNo = ioub.wRollTranNo
		INNER JOIN
			eRollTran rt ON rt.wTranNo = rtd.wTranNo
		WHERE 
		((iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> ''))
		AND iou.wTranType IN ('SO', 'IO', 'CIO')
		AND iouB.wStatus IN ('H','I','C')
		AND ISNULL(rt.wShowType,'') in ('','BX')
	)

	SELECT @HasIOUBonus = 
	CASE WHEN COUNT(*) > 0 AND (SELECT COUNT(*) FROM cteIOUBonus WHERE cteIOUBonus.wHoldAgentCodeIn = cteIOUBonus.wAgentCodeIn) > 0 THEN 'A' 
	WHEN COUNT(*) > 0 THEN 'Y' 
	ELSE 'N' END FROM cteIOUBonus

	SELECT @HoldStoreAmount = cap.wAmount 
	,@HoldStoreCurrCode = cap.wCurrCode
	FROM eIOUTran iou
	INNER JOIN dbo.eIOUTran iouCS
	ON iou.wRefNo = iouCS.wRefNo
	AND iouCS.wTranType IN ('SO', 'IO', 'CIO')
	INNER JOIN dbo.eCapitalTran cap
	ON cap.wIOURid = iouCS.RowID
	AND cap.wIOURefNo = iouCS.wRefNo
	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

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
			,agiou.wFreezeAmt AS wRemainFreezeAmount, @HoldStoreAmount AS wHoldStoreAmount, @HoldStoreCurrCode AS wHoldStoreCurrCode, mc2.wCName AS wCageCName
	FROM	dbo.eIOUTran AS iou LEFT OUTER JOIN
			dbo.eIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
			dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
			dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
			dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
			dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
			dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
			dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN 
			dbo.mAgent AS aC WITH (NOLOCK) ON iou.wCreditAgentCodeIn = aC.wAgentCodeIn LEFT JOIN 
			dbo.mAgentIOU AS agiou ON iou.RowID = agiou.wRefRID AND iou.wRefNo = agiou.wRefNo LEFT OUTER JOIN
			dbo.mCage AS mc2 WITH (NOLOCK) ON mc2.wCageCodeIn = iou.wCageCodeIn

	WHERE (iou.RowID = @pRowID  AND @pRefNo = '') OR (@pRowID = 0 AND iou.wRefNo = @pRefNo AND @pRefNo <> '' AND iou.wTranType IN ('SO', 'IO', 'CIO'));

END
