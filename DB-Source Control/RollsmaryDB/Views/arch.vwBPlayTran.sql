SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwBPlayTran]
AS
SELECT        RowID, wCompNo, wCageCodeIn, wCurDateTime, wDate, wShift, wPeriodCodeIn, wRefNo, wSPIOURefNo, wAgentCodeIn, wCustomerRID, wCustCName, wBPlayType, wStatus, wStatusSMS, wCurrCode, wCapital, wRolling, 
                         wWinLoss, wStartDate, wEndDate, wLastSeqNo, wUpdBy, wUpdDt, wCountryCode, wCustExtID, wCustExtName, wCompCommRate, wCompDrinkRate, wCompDiscountRebateRate, wCapLimit, wGuarantor, wExchangeStatus, 
                         wCapLimitAmt, wForeignType, wForeignCommRate, wIsSecretPlay, wIsMaxIOU, wStoreLocal, wLocalFxRate, wLocalFxRateDiff, wMaxIOUHoldAmt, wIsStoreLocal, wTelbSessionID, wTelebetRid, wTelebetSessionID, 
                         wExchangeCurrCode, wIOURtnDigit, wRollSource, wIsDiffRate, wRateType, wSourceCurrCode, wRewardCommRate
FROM            dbo.eBPlayTran AS ebpt
WHERE        (1 = 0)
GO
