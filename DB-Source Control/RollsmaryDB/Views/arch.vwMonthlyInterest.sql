SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO












CREATE VIEW [arch].[vwMonthlyInterest]
AS
SELECT
	  emi.RowID,
      emi.wCompNo,
      emi.wCageCodeIn,
      emi.wShift,
      emi.wAgentCodeIn,
      emi.wCapitalTranRid,
      emi.wCustomerRid,
      emi.wRefNo,
      emi.wDepositDateTime,
      emi.wInterestDate,
      emi.wCapitalAmount,
      emi.wRate,
      emi.wInterestAmount,
      emi.wTtlPenalty,
      emi.wChargePenalty,
      emi.wRealPenalty,
      emi.wRealInterestAmount,
      emi.wConfrimInterestAmount,
      emi.wConfrimPenalty,
      emi.wPeriodCodeIn,
      emi.wCurDateTime,
      emi.wRemark,
      emi.wStatus,
      emi.wCrtBy,
      emi.wUpdBy,
      emi.wUpdDt,
      emi.wPenaltyID,
      emi.wCurrCode,
      emi.wFxRate,
      emi.wTtlRolling,
      emi.wYearMth,
      emi.wTtlCapitalAmount,
      emi.wPoint,
      emi.wIsPartialPoint,
      emi.wPointID,
      emi.wOrgInterestAmount,
      emi.wConfrimPoint,
      emi.wOrgPoint,
      emi.wOrgChargePenalty,
      emi.wGuid,
	  emi.wBFExpAmount,
	  emi.wRealBFExpAmount,
	  emi.wChargeBFExpAmount,
	  emi.wConfrimBFExpAmount,	  
	  emi.wBFExpCardAmount,
	  emi.wRealBFExpCardAmount,
	  emi.wChargeBFExpCardAmount,
	  emi.wConfrimBFExpCardAmount
FROM [RollsMary].[dbo].[eMonthlyInterest] AS emi
WHERE 1 = 0;












GO
