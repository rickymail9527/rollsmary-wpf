SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO












CREATE VIEW [arch].[vwIOUTran]
AS
SELECT
    eit.RowID,
    eit.wCompNo,
    eit.wCageCodeIn,
    eit.wDate,
    eit.wCurDateTime,
    eit.wShift,
    eit.wCounter,
    eit.wTranType,
    eit.wIOUType,
    eit.wAgentCodeIn,
    eit.wAgentCodeInRoll,
    eit.wAgentStaff,
    eit.wBorrower,
    eit.wOrgDate,
    eit.wRefNo,
    eit.wCurrCode,
    eit.wAmount,
    eit.wAmount_ToNew,
    eit.wCreditDay,
    eit.wPenaltyRate,
    eit.wRemark,
    eit.wGuarantorCodeIn,
    eit.wChqCodeIn,
    eit.wStatus,
    eit.wLastSettleDate,
    eit.wTotSetAmt,
    eit.wReferRID,
    eit.wLinkRefNo,
    eit.wPeriodCodeIn,
    eit.wUpdBy,
    eit.wUpdDt,
    eit.wReturnType,
    eit.wAuthBy,
    eit.wConditionType,
    eit.wIsMthInterestIOU,
    eit.wAgentCodeInFroze,
    eit.wFrozeDt,
    eit.wPenaltyRtnAmount,
    eit.wPenaltyRtnRid,
    eit.wCustomerRid,
    eit.wVoidRid,
    eit.wIsVoid,
    eit.wCageTotal,
    eit.wGroupTotal,
    eit.wGroupAllTotal,
    eit.wEliteCodeIn,
    eit.wSettleCompNo,
    eit.wSPIOURefNo,
    eit.wBadDebt,
    eit.wFxRate,
    eit.wAmountHKD,
    eit.wAmount_ToNewHKD,
    eit.wTotSetAmtHKD,
    eit.wPenaltyRtnAmountHKD,
    eit.wToken,
    eit.wIOUContractNo,
    eit.wIOUContractNoAgentCodeIn,
    eit.wCashIOUContractNo,
    eit.wSettleInstantTranNo,
    eit.wCheckOutDateTime,
    eit.wBPlayRefNo,
    eit.wFBPlayRefNo,
    eit.wTelbSessionID,
    eit.wSysRemark,
    eit.wGuid,
    eit.wRollSource,
    eit.wRateType,
    eit.wTelebetRid,
    eit.wTelebetSessionID,
    eit.wHoldStoreRate,
    eit.wMaxIOUHoldAmt,
    eit.wCreditAgentCodeIn,
	eit.wRoveRefNo,
	eit.wRoveUpdBy,
	eit.wRoveUpdDt,
	eit.wSourceCurrCode,
	eit.wSourceFxRate,
	eit.wHoldYearMth
FROM [RollsMary].[dbo].eIOUTran AS eit
WHERE 1 = 0;













GO
