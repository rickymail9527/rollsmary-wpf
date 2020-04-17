SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwSCMv3_BPlayTranDtl]
AS
WITH cteSCMv3_BPlayTranSeqNo AS (SELECT        wBPlayTranRID, MAX(wSeqNo) AS wLastSeqNo, SUM(wRolling) AS wRolling, SUM(wWinLoss) AS wWinLoss
                                                                  FROM            dbo.eSCMv3_BPlayTranDtl
                                                                  WHERE        (wStatusBPlay <> '9')
                                                                  GROUP BY wBPlayTranRID), cteMainCompInvolve AS
    (SELECT DISTINCT wBPlayTranRID
      FROM            dbo.eSCMv3_BPlayTranAgent AS eft)
    SELECT        otd.RowID, otd.wBPlayTranRID, ot.wBPlayType, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, otd.wDate, otd.wShift, otd.wGunterID, 
                              otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, otd.wAgentCodeIn, otd.wRollTranNo, otd.wCommType, otd.wCommRate, otd.wTableName, otd.wPlayType, 
                              otd.wRemark, otd.wStatusPlace, otd.wStatusBPlay, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS, otd.wCapitalCurrCode, 
                              otd.wCapitalFxRate, otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otd.wSettleCurrCode, otd.wAmount, otd.wRolling, otd.wWinLoss, otd.wUpdBy, 
                              otd.wUpdDt, otd.wStartBy, otd.wEndBy, otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, otd.wMainDailySeqNo, otd.wGunterLogin, 
                              otd.wGunterPassword, otd.wExternalAgentCodeName, otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv, otd.wCapitalTempRemark, 
                              otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv, otd.wOnTableCapitalAmt, 
                              ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode, ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) 
                              AS wAgentCode_Display, ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName, p.wCName AS wUpdCName, p.wName AS wUpdEName, 
                              pS.wCName AS wStartByCName, pE.wCName AS wEndByCName, ot.wCurrCode, ot.wCountryCode, ot.wCustomerRID, ISNULL(c.wCustCName, ot.wCustCName) 
                              AS wCustCName, ot.wCustExtID, ot.wCustExtName, (CASE WHEN ISNULL(ot.wCustExtID, '') <> '' THEN ot.wCustExtName ELSE ISNULL(c.wCustCName, 
                              ot.wCustCName) END) AS wCustomerName_Mix, ISNULL(seq.wRolling, 0) AS wTotalCurRolling, ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss, 
                              otdLast.wCapital AS wLastSeqCapital, otdLast.wCustCurrCode AS wLastSeqCustCurrency, otdLast.wCapitalCurrCode AS wLastSeqCapitalCurrency, 
                              dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) AS wLastSeqCustFxRate, 
                              dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate, 
                              otdLast.wCommRate AS wLastSeqCommRate, curCust.wCName AS wLastSeqCustCurrencyCName, curCap.wCName AS wLastSeqCapitalCurrencyCName, 
                              ot.wRefNo, ot.wSPIOURefNo, ot.RowID AS wHRowID, ot.wCompCommRate, ot.wCompDrinkRate, ot.wCompDiscountRebateRate, ot.wEndDate, seq.wLastSeqNo, 
                              comp.wCName AS wGameSiteName, CAST('' AS NVARCHAR(50)) AS wNewGameSite, ISNULL((CASE WHEN cteInvolve.wBPlayTranRID IS NULL 
                              THEN CONVERT(SMALLINT, 0) ELSE comp.wHaveStaff END), 0) AS wHaveStaff, 'N' AS wIsAdminMode, otd.wDrinkRate, otd.wDiscountRebateRate, 
                              'N' AS wAddCustType, otd.wCapitalType, otd.wExpense, otd.wCashOut, otd.wCreditDay, otd.wAirTicketRebate, otd.wTableCheckOutAmt, otd.wCustType, 
                              ot.wCapLimit, ot.wGuarantor, ISNULL(ot.wExchangeStatus, 'N') AS wExchangeStatus, ISNULL(ot.wCapLimitAmt, 0) AS wCapLimitAmt, ot.wForeignType, 
                              ot.wForeignCommRate, ISNULL(ot.wIsSecretPlay, 'N') AS wIsSecretPlay, ISNULL(ot.wIsMaxIOU, 'N') AS wIsMaxIOU, ISNULL(ot.wStoreLocal, 0) AS wStoreLocal, 
                              ISNULL(ot.wLocalFxRate, 0) AS wLocalFxRate, ISNULL(ot.wMaxIOUHoldAmt, 0) AS wMaxIOUHoldAmt, ISNULL(ot.wIsStoreLocal, 'N') AS wIsStoreLocal, 
                              otdLast.RowID AS wLastBPlayTranDtlRID, ISNULL(otd.wAgentPaySettle, 'N') AS wAgentPaySettle, ISNULL(otd.wChipCode, '') AS wChipCode, ot.wTelbSessionID, 
                              otdLast.wAuthBy, ot.wExchangeCurrCode, ot.wIOURtnDigit, ot.wIsDiffRate, ot.wRateType, ot.wSourceCurrCode, ot.wRefBPlayNo
     FROM            dbo.eSCMv3_BPlayTran AS ot INNER JOIN
                              dbo.eSCMv3_BPlayTranDtl AS otd ON ot.RowID = otd.wBPlayTranRID LEFT OUTER JOIN
                              cteSCMv3_BPlayTranSeqNo AS seq ON ot.RowID = seq.wBPlayTranRID LEFT OUTER JOIN
                              dbo.eSCMv3_BPlayTranDtl AS otdLast ON ot.RowID = otdLast.wBPlayTranRID AND otdLast.wSeqNo = seq.wLastSeqNo LEFT OUTER JOIN
                              dbo.mAgent AS ma ON otd.wAgentCodeIn = ma.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mUsr AS p ON p.RowID = otd.wUpdBy LEFT OUTER JOIN
                              dbo.mUsr AS pS ON pS.RowID = otd.wStartBy LEFT OUTER JOIN
                              dbo.mUsr AS pE ON pE.RowID = otd.wEndBy LEFT OUTER JOIN
                              dbo.mCustomer AS c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A' LEFT OUTER JOIN
                              dbo.mCurrency AS curCust ON curCust.wCurrCode = otdLast.wCustCurrCode LEFT OUTER JOIN
                              dbo.mCurrency AS curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode LEFT OUTER JOIN
                              dbo.mCompany AS comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1 LEFT OUTER JOIN
                              cteMainCompInvolve AS cteInvolve ON cteInvolve.wBPlayTranRID = ot.RowID LEFT OUTER JOIN
                              dbo.mLookUp AS lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite

GO
