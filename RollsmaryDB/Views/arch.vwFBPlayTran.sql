SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwFBPlayTran]
AS
SELECT
    efpt.RowID,
    efpt.wCompNo,
    efpt.wCageCodeIn,
    efpt.wCurDateTime,
    efpt.wDate,
    efpt.wShift,
    efpt.wPeriodCodeIn,
    efpt.wRefNo,
    efpt.wSPIOURefNo,
    efpt.wAgentCodeIn,
    efpt.wCustomerRID,
    efpt.wCustCName,
    efpt.wFBPlayType,
    efpt.wStatus,
    efpt.wStatusSMS,
    efpt.wCurrCode,
    efpt.wCapital,
    efpt.wRolling,
    efpt.wWinLoss,
    efpt.wStartDate,
    efpt.wEndDate,
    efpt.wLastSeqNo,
    efpt.wUpdBy,
    efpt.wUpdDt,
    efpt.wCountryCode,
    efpt.wCustExtID,
    efpt.wCustExtName,
    efpt.wCompCommRate,
    efpt.wCompDrinkRate,
    efpt.wCompDiscountRebateRate,
    efpt.wCapLimit,
    efpt.wGuarantor,
    efpt.wExchangeStatus,
    efpt.wCapLimitAmt
FROM [RollsMary].[dbo].eFBPlayTran AS efpt
WHERE 1 = 0;








GO
