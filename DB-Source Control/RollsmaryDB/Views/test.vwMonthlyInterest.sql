SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO



Create VIEW [test].[vwMonthlyInterest]
AS
SELECT 
RowID
,wCompNo
,wCageCodeIn
,wShift
,wAgentCodeIn
,wCapitalTranRid
,wCustomerRid
,wRefNo
,wDepositDateTime
,wInterestDate
,wCapitalAmount
,wRate
,wInterestAmount
,wTtlPenalty
,wChargePenalty
,wRealPenalty
,wRealInterestAmount
,wConfrimInterestAmount
,wConfrimPenalty
,wPeriodCodeIn
,wCurDateTime
,wRemark
,wStatus
,wCrtBy
,wUpdBy
,wUpdDt
,wPenaltyID
,wCurrCode
,wFxRate
,wTtlRolling
,wYearMth
,wTtlCapitalAmount
,wPoint
,wIsPartialPoint
,wPointID
,wOrgInterestAmount
,wConfrimPoint
,wOrgPoint
,wOrgChargePenalty
,wGuid
FROM eMonthlyInterest





GO
