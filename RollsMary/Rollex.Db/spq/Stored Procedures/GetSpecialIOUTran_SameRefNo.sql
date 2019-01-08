CREATE PROCEDURE [spq].[GetSpecialIOUTran_SameRefNo]
(
	@pRowId	bigint,
	@pRefNo varchar(15)
)
AS
BEGIN
	SET NOCOUNT ON;
	SET @pRowId = ISNULL(@pRowId, 0);
	SELECT RowID, wCompNo, wCageCodeIn, wDate, wLoanDateTime, wCurDateTime, wInputDateTime, wCheckOutDateTime, wShift, wCounter, wType, wTranType, wIOUType, wSite, wBetLocation
		,wAgentCodeIn, wAgentCodeInRoll, wAgentCodeInFroze, wAgentStaff, wGuarantorCodeIn, wCustomerRid, wOrgDate, wRefNo, wCurrCode, wFxRate, wAmountForeign, wAmount, wCreditDay
		,wPenaltyRate, wSysRemark, wRemark, wChqCodeIn, wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wLinkRefNo, wPeriodCodeIn, wReturnType, wConditionType, wIsMthInterestIOU
		,wPenaltyRtnAmount, wPenaltyRtnRid, wUpdBy, wUpdDt, wFrozeDt, wAuthBy, wGroupTotal, wGroupAllTotal, wIsVoid, wVoidRid, wSettleCompNo, wBadDebt, wOperateRefNo, wForeignRefNo
		,wForeignTourNo, wSettleCurrCode, wFxRateHKD, wAmountHKD, wTotSetAmtHKD, wToken, wGuid 
	FROM dbo.eSpecialIOUTran		
	WHERE (RowID <> @pRowId OR @pRowId = 0) AND wRefNo = @pRefNo;
END
