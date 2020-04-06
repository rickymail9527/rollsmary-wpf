SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE PROCEDURE [spq].[GetSpecialIOUTran_SameRefNo]
(
	@pRowId	bigint,
	@pRefNo varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pRowId = ISNULL(@pRowId, 0);
	;WITH cteAllSpecialIOUTran AS (
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken, wGuid  
		FROM dbo.eSpecialIOUTran AS esit WITH (nolock)
		UNION ALL
		SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken, wGuid  
		FROM arch.vwSpecialIOUTran AS vsit WITH (nolock)
	)
	SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken, wGuid 
	FROM cteAllSpecialIOUTran		
	WHERE (RowID <> @pRowId OR @pRowId = 0) AND wRefNo = @pRefNo;
END



GO
