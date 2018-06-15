CREATE PROCEDURE [spq].[GetCapitalTran_ByRowID_Queue]
(
/* 等於 Select * FROM GetCapitalTran WHERE RowID= @pRowID */
	@pRowID Bigint
)
AS
BEGIN
	SET NOCOUNT ON;
	SELECT  RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew,
			 wDayIssueInterest, wType, wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt, wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy,
			 wUpdDt, wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wCustomerRid, wRate, wIsIncludeCredit, wVoidRid, wIsVoid, wIOURid, wIOUType, wIOURefNo, wFreezeType,
			 wOperateRefNo, wForeignRefNo, wForeignTourNo, wCurrCode, wFxRate, wAmountHKD, wAmount_ToNewHKD, wTotSetAmtHKD, wGrpTotAmtHKD, wToken, wMType, wBPlayRefNo,
			 wFBPlayRefNo, wTelbSessionID
		FROM  [dbo]. [eCapitalTran]
		WHERE RowID = @pRowID;
END
