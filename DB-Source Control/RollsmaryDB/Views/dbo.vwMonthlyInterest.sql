SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO













CREATE VIEW [dbo].[vwMonthlyInterest]
AS
SELECT      emi.RowID, emi.wCompNo, emi.wCageCodeIn, emi.wShift, emi.wAgentCodeIn, ma.wAgentCode_Display, ma.wCName AS wAgentCName, emi.wCapitalTranRid, emi.wCurrCode,emi.wFxRate,
			
                         emi.wCustomerRid, emi.wRefNo, emi.wDepositDateTime,
						 emi.wTtlRolling,emi.wTtlCapitalAmount,emi.wYearMth,emi.wPoint,ISNULL(emi.wOrgInterestAmount, 0.000) AS wOrgInterestAmount,ISNULL(emi.wConfrimPoint, 0.000) AS wConfrimPoint,emi.wIsPartialPoint,
						  emi.wInterestDate, emi.wCapitalAmount, emi.wRate, emi.wInterestAmount, emi.wTtlPenalty, 
                         emi.wChargePenalty, emi.wRealPenalty, emi.wRealInterestAmount, emi.wConfrimInterestAmount, emi.wConfrimPenalty, emi.wPeriodCodeIn, emi.wCurDateTime, 
                         emi.wPenaltyID, emi.wGuid,emi.wRemark, emi.wStatus, emi.wCrtBy, emi.wUpdBy, emi.wUpdDt,wOrgPoint,wOrgChargePenalty
FROM            dbo.eMonthlyInterest AS emi LEFT OUTER JOIN
                         dbo.mAgent AS ma ON emi.wAgentCodeIn = ma.wAgentCodeIn

















GO
