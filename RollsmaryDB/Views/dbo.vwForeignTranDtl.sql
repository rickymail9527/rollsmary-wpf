SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwForeignTranDtl]
AS
WITH cteForeignTranSeqNo AS (SELECT        wForeignTranRID, MAX(wSeqNo) AS wLastSeqNo, SUM(wRolling) AS wRolling, SUM(wWinLoss) AS wWinLoss
                                                                     FROM            dbo.eForeignTranDtl
                                                                     WHERE        (wStatusForeign <> '9')
                                                                     GROUP BY wForeignTranRID), cteMainCompInvolve AS
    (SELECT DISTINCT wForeignTranRID
      FROM            dbo.eForeignTranAgent AS eft), cteCashInOutByForeignTranRID AS
    (SELECT        dtl.wForeignTranRID, d.RowID, d.wForeignTourNo, d.wRefNo, SUM(inout.wAmount) AS totalCash
      FROM            dbo.eForeignTranDtlInOut AS inout INNER JOIN
                                dbo.eForeignTranDtl AS dtl ON inout.wForeignTranDtlRID = dtl.RowID INNER JOIN
                                dbo.eForeignTran AS d ON dtl.wForeignTranRID = d.RowID
      WHERE        (inout.wInOutType IN ('CASH', 'TIPS'))
      GROUP BY d.wRefNo, d.wForeignTourNo, dtl.wForeignTranRID, d.RowID), cteExpInoutByForeignTranRID AS
    (SELECT        d.wForeignTourNo, SUM(inout.wAmount) AS wTotalTourExp
      FROM            dbo.eForeignTranDtlInOut AS inout INNER JOIN
                                dbo.eForeignTranDtl AS dtl ON inout.wForeignTranDtlRID = dtl.RowID INNER JOIN
                                dbo.eForeignTran AS d ON dtl.wForeignTranRID = d.RowID
      WHERE        (inout.wInOutType = 'EXP')
      GROUP BY d.wForeignTourNo)
    SELECT        otd.RowID, otd.wForeignTranRID, ISNULL(cashInout.totalCash, 0) AS wTotalCash, ot.wForeignType, ot.wForeignTourNo, ISNULL(expInout.wTotalTourExp, 0) 
                              AS wTotalTourExp, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, otd.wDate, otd.wShift, otd.wGunterID, otd.wPeriodCodeIn, otd.wGameSite, 
                              otd.wGameSiteTax, otd.wAgentCodeIn, otd.wRollTranNo, otd.wCommType, otd.wCommRate, otd.wTableName, otd.wPlayType, otd.wRemark, otd.wStatusPlace, 
                              otd.wStatusForeign, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS, otd.wCapitalCurrCode, otd.wCapitalFxRate, otd.wCustAmount, 
                              otd.wCustCurrCode, otd.wCustFxRate, otd.wSettleCurrCode, otd.wAmount, otd.wRolling, otd.wWinLoss, otd.wUpdBy, otd.wUpdDt, otd.wStartBy, otd.wEndBy, 
                              otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, otd.wMainDailySeqNo, otd.wGunterLogin, otd.wGunterPassword, 
                              otd.wExternalAgentCodeName, otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv, otd.wCapitalTempRemark, otd.wCustToCompFxRate, 
                              otd.wCustToCompFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv, otd.wOnTableCapitalAmt, ISNULL(ma.wAgentCode, 
                              otd.wExternalAgentCodeName) AS wAgentCode, ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) AS wAgentCode_Display, ISNULL(ma.wCName, 
                              otd.wExternalAgentCodeName) AS wAgentCName, p.wCName AS wUpdCName, p.wName AS wUpdEName, pS.wCName AS wStartByCName, 
                              pE.wCName AS wEndByCName, lu.wParentCode AS wLocation, ot.wCurrCode, ot.wGameSiteCode, ot.wCountryCode, ot.wCustomerRID, ISNULL(c.wCustCName, 
                              ot.wCustCName) AS wCustCName, ot.wCustExtID, ot.wCustExtName, (CASE WHEN ISNULL(ot.wCustExtID, '') 
                              <> '' THEN ot.wCustExtName ELSE ISNULL(c.wCustCName, ot.wCustCName) END) AS wCustomerName_Mix, ISNULL(seq.wRolling, 0) AS wTotalCurRolling, 
                              ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss, otdLast.wCapital AS wLastSeqCapital, otdLast.wCustCurrCode AS wLastSeqCustCurrency, 
                              otdLast.wCapitalCurrCode AS wLastSeqCapitalCurrency, dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) 
                              AS wLastSeqCustFxRate, dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) 
                              AS wLastSeqCapitalFxRate, otdLast.wCommRate AS wLastSeqCommRate, curCust.wCName AS wLastSeqCustCurrencyCName, 
                              curCap.wCName AS wLastSeqCapitalCurrencyCName, ot.wRefNo, ot.wSPIOURefNo, ot.RowID AS wHRowID, ot.wCompCommRate, ot.wCompDrinkRate, 
                              ot.wCompDiscountRebateRate, ot.wEndDate, seq.wLastSeqNo, lu.wTitle AS wGameSiteName, CAST('' AS NVARCHAR(50)) AS wNewGameSite, 
                              ISNULL((CASE WHEN cteInvolve.wForeignTranRID IS NULL THEN CONVERT(SMALLINT, 0) ELSE comp.wHaveStaff END), 0) AS wHaveStaff, 'N' AS wIsAdminMode, 
                              otd.wDrinkRate, otd.wDiscountRebateRate, 'N' AS wAddCustType, otd.wCapitalType, otd.wExpense, otd.wCashOut, otd.wCreditDay, otd.wAirTicketRebate, 
                              otd.wInDateTime, otd.wOutDateTime, otd.wAuthBy,otd.wPoint
     FROM            dbo.eForeignTran AS ot INNER JOIN
                              dbo.eForeignTranDtl AS otd ON ot.RowID = otd.wForeignTranRID LEFT OUTER JOIN
                              cteCashInOutByForeignTranRID AS cashInout ON cashInout.wForeignTranRID = otd.wForeignTranRID LEFT OUTER JOIN
                              cteExpInoutByForeignTranRID AS expInout ON expInout.wForeignTourNo = ot.wForeignTourNo LEFT OUTER JOIN
                              cteForeignTranSeqNo AS seq ON ot.RowID = seq.wForeignTranRID LEFT OUTER JOIN
                              dbo.eForeignTranDtl AS otdLast ON ot.RowID = otdLast.wForeignTranRID AND otdLast.wSeqNo = seq.wLastSeqNo LEFT OUTER JOIN
                              dbo.mAgent AS ma ON otd.wAgentCodeIn = ma.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mUsr AS p ON p.RowID = otd.wUpdBy LEFT OUTER JOIN
                              dbo.mUsr AS pS ON pS.RowID = otd.wStartBy LEFT OUTER JOIN
                              dbo.mUsr AS pE ON pE.RowID = otd.wEndBy LEFT OUTER JOIN
                              dbo.mCustomer AS c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A' LEFT OUTER JOIN
                              dbo.mLookUp AS lu ON lu.wType = 'F_GAMESITE' AND lu.wCode = ot.wGameSiteCode LEFT OUTER JOIN
                              dbo.mCurrency AS curCust ON curCust.wCurrCode = otdLast.wCustCurrCode LEFT OUTER JOIN
                              dbo.mCurrency AS curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode LEFT OUTER JOIN
                              dbo.mCompany AS comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1 LEFT OUTER JOIN
                              cteMainCompInvolve AS cteInvolve ON cteInvolve.wForeignTranRID = ot.RowID





GO
