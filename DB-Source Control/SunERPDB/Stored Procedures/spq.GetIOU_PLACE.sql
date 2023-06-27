SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE [spq].[GetIOU_PLACE] (
	@pCompNo INT,
	@pAgentCodeIn VARCHAR(14),
	@pRollTranNo VARCHAR(14),
	@pStartDateTime DATETIME2,
	@pCurrCode VARCHAR(3),
	@pCurrCodeAvailable VARCHAR(50)
	)
AS
BEGIN
	SET NOCOUNT ON;

	DECLARE @sAgentCodeIn VARCHAR(14)
	DECLARE @sCurrCode VARCHAR(3)

	;WITH cteAllRollTran AS
	(
		Select RowID, wTranNo, wAgentCodeIn, wCurrCode from RollsMary.arch.vwRollTran WITH (nolock)
		UNION ALL
		Select RowID, wTranNo, wAgentCodeIn, wCurrCode from RollsMary.dbo.eRollTran WITH (nolock)		
	)
	SELECT TOP 1 @sAgentCodeIn = wAgentCodeIn, @sCurrCode = wCurrCode
	FROM cteAllRollTran
	WHERE wTranNo = @pRollTranNo

	;WITH cteAllRollTranDtl AS
	(
		SELECT ertd.RowID, ertd.wTranNo,ertdi.wIOURefNo FROM RollsMary.arch.vwRollTranDtl ertd WITH (NOLOCK)
				LEFT JOIN RollsMary.dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
		UNION ALL
		SELECT ertd.RowID, ertd.wTranNo, ertdi.wIOURefNo FROM RollsMary.dbo.eRollTranDtl ertd WITH (NOLOCK)
		LEFT JOIN RollsMary.dbo.eRollTranDtlIOU ertdi ON ertdi.wReferRID=ertd.RowID
	), cteIOURefNoList
	AS (
		SELECT DISTINCT wIOURefNo
		FROM cteAllRollTranDtl ertd WITH (NOLOCK)
		WHERE ertd.wTranNo = @pRollTranNo
			AND ertd.wIOURefNo IS NOT NULL
		),
     cteAllIOUTran AS (
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn,
		  wAgentCodeInRoll, wAgentStaff, wRefNo, wCurrCode, wFxRate, wAmount, wAmountHKD, wOrgDate, wCreditDay, wPenaltyRate,
		  wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal,
		  wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD,
		  wBadDebt, wIOUContractNo, wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID,
		  wTelebetRid, wTelebetSessionID
		  FROM RollsMary.dbo.eIOUTran AS eit WITH (NOLOCK)
		  UNION ALL
		  SELECT RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn,
		  wAgentCodeInRoll, wAgentStaff, wRefNo, wCurrCode, wFxRate, wAmount, wAmountHKD, wOrgDate, wCreditDay, wPenaltyRate,
		  wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wReturnType, wTotSetAmt, wTotSetAmtHKD, wReferRID,
		  wPeriodCodeIn, wUpdBy, wUpdDt, wAuthBy, wConditionType, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal,
		  wSettleCompNo, wSPIOURefNo, wToken, wCheckOutDateTime, wCustomerRid, wPenaltyRtnAmount, wPenaltyRtnRid, wPenaltyRtnAmountHKD,
		  wBadDebt, wIOUContractNo, wIOUContractNoAgentCodeIn, wCashIOUContractNo, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID,
		  wTelebetRid, wTelebetSessionID 
		  FROM RollsMary.arch.vwIOUTran AS vit WITH (NOLOCK)
		),
	cteIOU
	AS (
		SELECT iou.RowID,
			m.wLocation AS wCompLocation,
			m.wLocationGrp AS wCompLocationGrp,
			iou.wCompNo,
			iou.wCageCodeIn,
			iou.wDate,
			iou.wCurDateTime,
			iou.wShift,
			iou.wCounter,
			iou.wTranType,
			iou.wIOUType,
			iou.wAgentCodeIn,
			iou.wAgentCodeInRoll,
			iou.wAgentStaff,
			ISNULL(mc.wCustCName, '') AS wBorrower,
			iou.wOrgDate,
			iou.wRefNo,
			iou.wCurrCode,
			iou.wFxRate,
			iou.wAmount,
			iou.wAmountHKD,
			iou.wCreditDay,
			iou.wPenaltyRate,
			iou.wRemark,
			iou.wGuarantorCodeIn,
			iou.wChqCodeIn,
			iou.wStatus,
			iou.wLastSettleDate,
			iou.wReturnType,
			iou.wTotSetAmt,
			iou.wTotSetAmtHKD,
			iou.wReferRID,
			iou.wPeriodCodeIn,
			iou.wUpdBy,
			iou.wUpdDt,
			iou.wAuthBy,
			iou.wConditionType,
			iou.wVoidRid,
			ISNULL(iou.wIsVoid, 'N') AS wIsVoid,
			iou.wCageTotal,
			iou.wGroupTotal,
			iou.wGroupAllTotal,
			iou.wSettleCompNo,
			iou.wSPIOURefNo,
			iou.wToken,
			iou.wCheckOutDateTime,
			aR.wAgentCode AS wAgentCodeRoll,
			aR.wAgentCode_Old AS wAgentCode_OldRoll,
			aR.wAgentCode_Src AS wAgentCode_SrcRoll,
			aR.wCName AS wAgentCNameRoll,
			m.wCName AS wCompCName,
			m.wShortName AS wCompShortName,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount,
			CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO') THEN (iou.wAmountHKD - iou.wTotSetAmtHKD) ELSE (iouCS.wAmountHKD - iouCS.wTotSetAmtHKD) END AS wPendingAmountHKD,
			a.wAgentCode,
			a.wAgentCode_Old,
			a.wAgentCode_Src,
			a.wCName AS wAgentCName,
			a.wEName AS wAgentEName,
			a.wAgentCode_Display,
			a.wUpLvlAgentCodeIn,
			a.wAllLevelAgentCodeIn,
			a.wLineGrp,
			a.wViewGrp,
			ag.wAgentCode AS wGuarantorCode,
			ag.wAgentCode_Old AS wGuarantorCode_Old,
			ag.wAgentCode_Src AS wGuarantorCode_Src,
			ag.wCName AS wGuarantorCName,
			ag.wEName AS wGuarantorEName,
			u.wCName AS wUserName,
			u.wUsrId AS wUsrID,
			iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount,
			iou.wTotSetAmtHKD * 0.0 AS wAgentSelfTotalAmountHKD,
			(CASE WHEN iou.wReturnType = 'M' THEN 'Y' ELSE 'N' END) AS wSMSSelected,
			iou.wCustomerRid AS wCustomerRowID,
			uu.wUsrId AS wAuthUsrID,
			uu.wCName AS wAuthCName,
			mc.wIDNo,
			iou.wTotSetAmt * 0.0 AS wPenaltyAmount,
			iou.wPenaltyRtnAmount,
			iou.wPenaltyRtnRid,
			iou.wTotSetAmtHKD * 0.0 AS wPenaltyAmountHKD,
			iou.wPenaltyRtnAmountHKD,
			(
				CASE WHEN (
							ISNULL(iou.wBadDebt, '') = ''
							OR iou.wBadDebt = 'N'
							) THEN 'N' ELSE 'Y' END
				) AS wBadDebt,
			iou.wIOUContractNo,
			iou.wIOUContractNoAgentCodeIn,
			iou.wCashIOUContractNo,
			iou.wBPlayRefNo,
			iou.wFBPlayRefNo,
			iou.wTelbSessionID,
			iou.wTelebetRid,
			iou.wTelebetSessionID
		FROM cteAllIOUTran AS iou
		LEFT OUTER JOIN cteAllIOUTran AS iouCS
			ON iou.wTranType IN ('SR', 'IR', 'CIR')
				AND iouCS.wTranType IN ('SO', 'IO', 'CIO')
				AND iou.wRefNo = iouCS.wRefNo
		INNER JOIN RollsMary.dbo.mAgent AS a WITH (NOLOCK)
			ON iou.wAgentCodeIn = a.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mAgent AS ag WITH (NOLOCK)
			ON iou.wGuarantorCodeIn = ag.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mAgent AS aR WITH (NOLOCK)
			ON iou.wAgentCodeInRoll = aR.wAgentCodeIn
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS u WITH (NOLOCK)
			ON iou.wUpdBy = u.RowID
		LEFT OUTER JOIN RollsMary.dbo.mUsr AS uu WITH (NOLOCK)
			ON iou.wAuthBy = uu.RowID
		LEFT OUTER JOIN RollsMary.dbo.mCompany AS m WITH (NOLOCK)
			ON m.wCompNo = iou.wCompNo
		LEFT OUTER JOIN RollsMary.dbo.mCustomer AS mc
			ON iou.wCustomerRid = mc.RowID
		)
	SELECT *
	FROM cteIOU iou
	WHERE (
			wRefNo IN (
				SELECT wIOURefNo
				FROM cteIOURefNoList
				)
			--OR (
			--	iou.wCompNo = @pCompNo
			--	AND iou.wCurDateTime >= @pStartDateTime
			--	)
			)
		AND (
			iou.wAgentCodeInRoll = @sAgentCodeIn
			OR (
				iou.wAgentCodeInRoll = ''
				AND iou.wAgentCodeIn = @sAgentCodeIn
				)
			)
		AND iou.wTranType IN ('SR', 'IR', 'CIR')
		AND iou.wIsVoid <> 'Y'
		AND (
			@pCurrCode = @pCurrCodeAvailable
			OR wCurrCode = @sCurrCode
			)

	IF OBJECT_ID('tempdb..#sAllRollTran') IS NOT NULL
		DROP TABLE #sAllRollTran
END






GO
