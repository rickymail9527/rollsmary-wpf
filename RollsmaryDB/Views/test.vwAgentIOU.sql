SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [test].[vwAgentIOU]
AS
SELECT 
wAgentCodeIn
,wRefNo
,wCompNo
,wCageCodeIn
,wCurDateTime
,wCheckOutDateTime
,wCurrCode
,wFxRate
,wAmount
,wAmountHKD
,wTotSetAmt
,wTotSetAmtHKD
,wOutstanding
,wOutstandingHKD
,wMType
,wTranType
,wOverdue
,wBadDebt
,wRefRID
,wLastSettleDt
,wCreditDay
,wPenaltyRate
,wFreezeAmt
,wFreezeAmtHKD
,wRollSource
,wRateType
,wMaxIOUHoldAmt
FROM mAgentIOU





GO
