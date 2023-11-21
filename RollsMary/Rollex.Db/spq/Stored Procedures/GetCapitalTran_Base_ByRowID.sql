CREATE PROCEDURE [spq].[GetCapitalTran_Base_ByRowID] (
	/*
		exec spq.GetCapitalTran_Base_ByRowID
	*/
	@pRowID Bigint
	)
AS
BEGIN
SELECT  ect.RowID, ect.wCompNo, ect.wCageCodeIn, ect.wDate, ect.wCurDateTime,
        ect.wShift, ect.wOrgDate, ect.wTranType, ect.wAgentCodeIn,
        ect.wDepositor, ect.wRefNo, ect.wChipCode, ect.wAmount,
        ect.wAmount_ToNew, ect.wDayIssueInterest, ect.wType, ect.wSysRemark,
        ect.wRemark, ect.wStatus, ect.wLastSettleDate, ect.wTotSetAmt,
        ect.wGrpTotAmt, ect.wPeriodCodeIn, ect.wPrtPage, ect.wPrtRow,
        ect.wLinkRefNo, ect.wGuid, ect.wUpdBy, ect.wUpdDt, ect.wIsInternal,
        ect.wIsInterest, ect.wInterestYearMth, ect.wAuthBy, ect.wCustomerRid,
        ect.wRate, ect.wIsIncludeCredit, ect.wVoidRid, ect.wIsVoid,
        ect.wIOURid, ect.wIOUType, ect.wIOURefNo, ect.wFreezeType,
        ect.wOperateRefNo, ect.wForeignRefNo, ect.wForeignTourNo,
        ect.wCurrCode, ect.wFxRate, ect.wAmountHKD, ect.wAmount_ToNewHKD,
        ect.wTotSetAmtHKD, ect.wGrpTotAmtHKD, ect.wToken, ect.wMType,
        ect.wBPlayRefNo, ect.wFBPlayRefNo, ect.wTelbSessionID, ect.wLineGrp,
        ect.wTelebetRid, ect.wTelebetSessionID, a.wCName AS wAgentCName,
        a.wAgentCode, cu.wCName AS wCurrCName, mc.wIDNo
	 FROM dbo.eCapitalTran ect LEFT JOIN mAgent AS a ON ect.wAgentCodeIn = a.wAgentCodeIn
	 LEFT OUTER JOIN dbo.mCurrency AS cu ON ect.wCurrCode = cu.wCurrCode 
	 LEFT OUTER JOIN dbo.mCustomer AS mc ON ect.wCustomerRid = mc.RowID
	WHERE ect.RowID = @pRowID;
END