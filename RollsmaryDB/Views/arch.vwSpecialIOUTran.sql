SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwSpecialIOUTran]
AS
SELECT
	  sit.RowID,
      sit.wCompNo,
      sit.wCageCodeIn,
      sit.wDate,
      sit.wLoanDateTime,
      sit.wCurDateTime,
      sit.wInputDateTime,
      sit.wCheckOutDateTime,
      sit.wShift,
      sit.wCounter,
      sit.wType,
      sit.wTranType,
      sit.wIOUType,
      sit.wSite,
      sit.wBetLocation,
      sit.wAgentCodeIn,
      sit.wAgentCodeInRoll,
      sit.wAgentCodeInFroze,
      sit.wAgentStaff,
      sit.wGuarantorCodeIn,
      sit.wCustomerRid,
      sit.wOrgDate,
      sit.wRefNo,
      sit.wCurrCode,
      sit.wFxRate,
      sit.wAmountForeign,
      sit.wAmount,
      sit.wCreditDay,
      sit.wPenaltyRate,
      sit.wSysRemark,
      sit.wRemark,
      sit.wChqCodeIn,
      sit.wStatus,
      sit.wLastSettleDate,
      sit.wTotSetAmt,
      sit.wReferRID,
      sit.wLinkRefNo,
      sit.wPeriodCodeIn,
      sit.wReturnType,
      sit.wConditionType,
      sit.wIsMthInterestIOU,
      sit.wPenaltyRtnAmount,
      sit.wPenaltyRtnRid,
      sit.wUpdBy,
      sit.wUpdDt,
      sit.wFrozeDt,
      sit.wAuthBy,
      sit.wGroupTotal,
      sit.wGroupAllTotal,
      sit.wIsVoid,
      sit.wVoidRid,
      sit.wSettleCompNo,
      sit.wBadDebt,
      sit.wOperateRefNo,
      sit.wForeignRefNo,
      sit.wForeignTourNo,
      sit.wSettleCurrCode,
      sit.wFxRateHKD,
      sit.wAmountHKD,
      sit.wTotSetAmtHKD,
      sit.wToken,
      sit.wGuid,
      sit.wRollSource,
      sit.wRateType,
      sit.wHoldStoreRate,
      sit.wMaxIOUHoldAmt,
      sit.wCreditAgentCodeIn,
	  sit.wSourceCurrCode,
	  sit.wSourceFxRate
FROM [RollsMary].[dbo].[eSpecialIOUTran] AS sit
WHERE 1 = 0;










GO
