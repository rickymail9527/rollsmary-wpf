SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [test].[vwSpecialIOUTran]
AS
SELECT 
RowID
,wCompNo
,wCageCodeIn
,wDate
,wLoanDateTime
,wCurDateTime
,wInputDateTime
,wCheckOutDateTime
,wShift
,wCounter
,wType
,wTranType
,wIOUType
,wSite
,wBetLocation
,wAgentCodeIn
,wAgentCodeInRoll
,wAgentCodeInFroze
,wAgentStaff
,wGuarantorCodeIn
,wCustomerRid
,wOrgDate
,wRefNo
,wCurrCode
,wFxRate
,wAmountForeign
,wAmount
,wCreditDay
,wPenaltyRate
,wSysRemark
,wRemark
,wChqCodeIn
,wStatus
,wLastSettleDate
,wTotSetAmt
,wReferRID
,wLinkRefNo
,wPeriodCodeIn
,wReturnType
,wConditionType
,wIsMthInterestIOU
,wPenaltyRtnAmount
,wPenaltyRtnRid
,wUpdBy
,wUpdDt
,wFrozeDt
,wAuthBy
,wGroupTotal
,wGroupAllTotal
,wIsVoid
,wVoidRid
,wSettleCompNo
,wBadDebt
,wOperateRefNo
,wForeignRefNo
,wForeignTourNo
,wSettleCurrCode
,wFxRateHKD
,wAmountHKD
,wTotSetAmtHKD
,wToken
,wGuid
,wRollSource
,wRateType
,wHoldStoreRate
,wMaxIOUHoldAmt
,wCreditAgentCodeIn
FROM eSpecialIOUTran





GO
