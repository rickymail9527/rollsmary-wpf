SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetIOUTran_ByRowID_Queue]
(
	/*Get 所有Field,   eIOUTran 
	 For sync cali data
	*/
	@pRowID bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	/*
	
	eIOUTran _iouTran = pDb.eIOUTrans.Where(c => c.RowID == _apiLog.wReferRID).FirstOrDefault();
	
	*/
	WITH cteAllIOUTran AS (
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wBorrower, wOrgDate,
		  wRefNo, wCurrCode, wAmount, wAmount_ToNew, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt,
		  wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wReturnType, wAuthBy, wConditionType, wIsMthInterestIOU, wAgentCodeInFroze, wFrozeDt,
		  wPenaltyRtnAmount, wPenaltyRtnRid, wCustomerRid, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wEliteCodeIn, wSettleCompNo, wSPIOURefNo,
		  wBadDebt, wFxRate, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wPenaltyRtnAmountHKD, wToken, wIOUContractNo, wIOUContractNoAgentCodeIn,
		  wCashIOUContractNo, wSettleInstantTranNo, wCheckOutDateTime, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wSysRemark, wGuid
	   FROM dbo.eIOUTran AS eit
	   UNION ALL
	   SELECT
		  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter, wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wBorrower, wOrgDate,
		  wRefNo, wCurrCode, wAmount, wAmount_ToNew, wCreditDay, wPenaltyRate, wRemark, wGuarantorCodeIn, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt,
		  wReferRID, wLinkRefNo, wPeriodCodeIn, wUpdBy, wUpdDt, wReturnType, wAuthBy, wConditionType, wIsMthInterestIOU, wAgentCodeInFroze, wFrozeDt,
		  wPenaltyRtnAmount, wPenaltyRtnRid, wCustomerRid, wVoidRid, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wEliteCodeIn, wSettleCompNo, wSPIOURefNo,
		  wBadDebt, wFxRate, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wPenaltyRtnAmountHKD, wToken, wIOUContractNo, wIOUContractNoAgentCodeIn,
		  wCashIOUContractNo, wSettleInstantTranNo, wCheckOutDateTime, wBPlayRefNo, wFBPlayRefNo, wTelbSessionID, wSysRemark, wGuid
	   FROM arch.vwIOUTran AS vit
	)
	SELECT RowID
		  ,wCompNo
		  ,wCageCodeIn
		  ,wDate
		  ,wCurDateTime
		  ,wShift
		  ,wCounter
		  ,wTranType
		  ,wIOUType
		  ,wAgentCodeIn
		  ,wAgentCodeInRoll
		  ,wAgentStaff
		  ,wBorrower
		  ,wOrgDate
		  ,wRefNo
		  ,wCurrCode
		  ,wAmount
		  ,wAmount_ToNew
		  ,wCreditDay
		  ,wPenaltyRate
		  ,wRemark
		  ,wGuarantorCodeIn
		  ,wChqCodeIn
		  ,wStatus
		  ,wLastSettleDate
		  ,wTotSetAmt
		  ,wReferRID
		  ,wLinkRefNo
		  ,wPeriodCodeIn
		  ,wUpdBy
		  ,wUpdDt
		  ,wReturnType
		  ,wAuthBy
		  ,wConditionType
		  ,wIsMthInterestIOU
		  ,wAgentCodeInFroze
		  ,wFrozeDt
		  ,wPenaltyRtnAmount
		  ,wPenaltyRtnRid
		  ,wCustomerRid
		  ,wVoidRid
		  ,wIsVoid
		  ,wCageTotal
		  ,wGroupTotal
		  ,wGroupAllTotal
		  ,wEliteCodeIn
		  ,wSettleCompNo
		  ,wSPIOURefNo
		  ,wBadDebt
		  ,wFxRate
		  ,wAmountHKD
		  ,wAmount_ToNewHKD
		  ,wTotSetAmtHKD
		  ,wPenaltyRtnAmountHKD
		  ,wToken
		  ,wIOUContractNo
		  ,wIOUContractNoAgentCodeIn
		  ,wCashIOUContractNo
		  ,wSettleInstantTranNo
		  ,wCheckOutDateTime
		  ,wBPlayRefNo
		  ,wFBPlayRefNo
		  ,wTelbSessionID
		  ,wSysRemark
		  ,wGuid
	FROM cteAllIOUTran
	WHERE RowID = @pRowID;
END
GO
