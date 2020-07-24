SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTran]
AS
SELECT
    eft.RowID,
    eft.wCompNo,
    eft.wCageCodeIn,
    eft.wCurDateTime,
    eft.wDate,
    eft.wShift,
    eft.wPeriodCodeIn,
    eft.wForeignTourNo,
    eft.wRefNo,
    eft.wSPIOURefNo,
    eft.wAgentCodeIn,
    eft.wCustomerRID,
    eft.wCustCName,
    eft.wForeignType,
    eft.wStatus,
    eft.wStatusSMS,
    eft.wCurrCode,
    eft.wCapital,
    eft.wRolling,
    eft.wWinLoss,
    eft.wStartDate,
    eft.wEndDate,
    eft.wLastSeqNo,
    eft.wUpdBy,
    eft.wUpdDt,
    eft.wGameSiteCode,
    eft.wCountryCode,
    eft.wCustExtID,
    eft.wCustExtName,
    eft.wCompCommRate,
    eft.wCompDrinkRate,
    eft.wCompDiscountRebateRate
FROM [RollsMary].[dbo].eForeignTran AS eft
WHERE 1 = 0;








GO
