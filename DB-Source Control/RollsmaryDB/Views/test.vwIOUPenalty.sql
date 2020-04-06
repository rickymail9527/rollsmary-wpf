SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [test].[vwIOUPenalty]
AS
SELECT 
RowID
,wCompNo
,wCageCodeIn
,wDate
,wShift
,wCurDateTime
,wPeriodCodeIn
,wTranNo
,wAgentCodeIn
,wInAmt
,wOutAmt
,wSettleTranNo
,wTotSettleAmt
,wItemType
,wRemark
,wUpdBy
,wUpdDt
,wRefNo
,wIOURid
,wCreateDate
,wAmount
,wCreditDays
,wPenaltyStartDate
,wBFRemain
,wRtnAmt
,wRtnDate
,wPenaltyDays
,wPenaltyRate
,wCurPenalty
,wRemainAmt
,wDisable_Permanent
,wDisable_Current
,wStatus
,wActionType
,wLastSettleDate
,wPenaltyRID
,wSystem
,wYearMth
,wLastGenDate
,wSettleInstantTranNo
,wMType
,wSettleType
,wCurrCode
,wFxRate
,wInAmtHKD
,wOutAmtHKD
,wTotSettleAmtHKD
,wAmountHKD
,wBFRemainHKD
,wRtnAmtHKD
,wCurPenaltyHKD
,wRemainAmtHKD
,wGuid
,wDisable_Penalty
FROM eIOUPenalty





GO
