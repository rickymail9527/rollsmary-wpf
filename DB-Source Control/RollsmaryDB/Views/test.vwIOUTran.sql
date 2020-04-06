SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



CREATE VIEW [test].[vwIOUTran]
AS
SELECT 
RowID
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
,wRollSource
,wRateType
,wTelebetRid
,wTelebetSessionID
,wHoldStoreRate
,wMaxIOUHoldAmt
,wCreditAgentCodeIn
FROM eIOUTran





GO
