CREATE VIEW dbo.vwFBPlayTranDtl
AS
WITH cteFBPlayTranSeqNo AS (SELECT        wFBPlayTranRID, MAX(wSeqNo) AS wLastSeqNo, SUM(wRolling) AS wRolling, SUM(wWinLoss) AS wWinLoss
                                                                     FROM            dbo.eFBPlayTranDtl
                                                                     WHERE        (wStatusFBPlay <> '9')
                                                                     GROUP BY wFBPlayTranRID), cteMainCompInvolve AS
    (SELECT DISTINCT wFBPlayTranRID
      FROM            dbo.eFBPlayTranAgent AS eft)
    SELECT        otd.RowID, otd.wFBPlayTranRID, ot.wFBPlayType, otd.wSeqNo, otd.wCompNo, otd.wCageCodeIn, otd.wCurDateTime, otd.wDate, otd.wShift, otd.wGunterID, 
                              otd.wPeriodCodeIn, otd.wGameSite, otd.wGameSiteTax, otd.wAgentCodeIn, otd.wRollTranNo, otd.wCommType, otd.wCommRate, otd.wTableName, otd.wPlayType, 
                              otd.wRemark, otd.wStatusPlace, otd.wStatusFBPlay, otd.wStatusSMS, otd.wCapital, otd.wCapitalTemp, otd.wCapitalTempSMS, otd.wCapitalCurrCode, 
                              otd.wCapitalFxRate, otd.wCustAmount, otd.wCustCurrCode, otd.wCustFxRate, otd.wSettleCurrCode, otd.wAmount, otd.wRolling, otd.wWinLoss, otd.wUpdBy, 
                              otd.wUpdDt, otd.wStartBy, otd.wEndBy, otd.wSendAgentSMS, otd.wOpenBalance, otd.wOpenBalanceRemark, otd.wMainDailySeqNo, otd.wGunterLogin, 
                              otd.wGunterPassword, otd.wExternalAgentCodeName, otd.wFollowStaff, otd.wCapitalFxRateDiv, otd.wCustFxRateDiv, otd.wCapitalTempRemark, 
                              otd.wCustToCompFxRate, otd.wCustToCompFxRateDiv, otd.wCapitalToCompFxRate, otd.wCapitalToCompFxRateDiv, otd.wOnTableCapitalAmt, 
                              ISNULL(ma.wAgentCode, otd.wExternalAgentCodeName) AS wAgentCode, ISNULL(ma.wAgentCode_Display, otd.wExternalAgentCodeName) 
                              AS wAgentCode_Display, ISNULL(ma.wCName, otd.wExternalAgentCodeName) AS wAgentCName, p.wCName AS wUpdCName, p.wName AS wUpdEName, 
                              pS.wCName AS wStartByCName, pE.wCName AS wEndByCName, ot.wCurrCode, ot.wCountryCode, ot.wCustomerRID, ISNULL(c.wCustCName, ot.wCustCName) 
                              AS wCustCName, ot.wCustExtID, ot.wCustExtName, (CASE WHEN isnull(ot.wCustExtID, '') <> '' THEN ot.wCustExtName ELSE ISNULL(c.wCustCName, 
                              ot.wCustCName) END) AS wCustomerName_Mix, ISNULL(seq.wRolling, 0) AS wTotalCurRolling, ISNULL(seq.wWinLoss, 0) AS wTotalCurWinLoss, 
                              otdLast.wCapital AS wLastSeqCapital, otdLast.wCustCurrCode AS wLastSeqCustCurrency, otdLast.wCapitalCurrCode AS wLastSeqCapitalCurrency, 
                              dbo.fnZeroThanOneElseValue(otdLast.wCustFxRate) / dbo.fnZeroThanOneElseValue(otd.wCustFxRateDiv) AS wLastSeqCustFxRate, 
                              dbo.fnZeroThanOneElseValue(otdLast.wCapitalFxRate) / dbo.fnZeroThanOneElseValue(otd.wCapitalFxRateDiv) AS wLastSeqCapitalFxRate, 
                              otdLast.wCommRate AS wLastSeqCommRate, curCust.wCName AS wLastSeqCustCurrencyCName, curCap.wCName AS wLastSeqCapitalCurrencyCName, 
                              ot.wRefNo, ot.wSPIOURefNo, ot.RowID AS wHRowID, ot.wCompCommRate, ot.wCompDrinkRate, ot.wCompDiscountRebateRate, ot.wEndDate, seq.wLastSeqNo, 
                              comp.wCName AS wGameSiteName, CAST('' AS NVARCHAR(50)) AS wNewGameSite, ISNULL((CASE WHEN cteInvolve.wFBPlayTranRID IS NULL 
                              THEN CONVERT(smallint, 0) ELSE comp.wHaveStaff END), 0) AS wHaveStaff, 'N' AS wIsAdminMode, otd.wDrinkRate, otd.wDiscountRebateRate, 
                              'N' AS wAddCustType, otd.wCapitalType, otd.wExpense, otd.wCashOut, otd.wCreditDay, otd.wAirTicketRebate, otd.wTableCheckOutAmt, otd.wCustType, 
                              ot.wCapLimit, ot.wGuarantor, ISNULL(ot.wExchangeStatus, 'N') AS wExchangeStatus, ISNULL(ot.wCapLimitAmt, 0) AS wCapLimitAmt
     FROM            dbo.eFBPlayTran AS ot INNER JOIN
                              dbo.eFBPlayTranDtl AS otd ON ot.RowID = otd.wFBPlayTranRID LEFT OUTER JOIN
                              cteFBPlayTranSeqNo AS seq ON ot.RowID = seq.wFBPlayTranRID LEFT OUTER JOIN
                              dbo.eFBPlayTranDtl AS otdLast ON ot.RowID = otdLast.wFBPlayTranRID AND otdLast.wSeqNo = seq.wLastSeqNo LEFT OUTER JOIN
                              dbo.mAgent AS ma ON otd.wAgentCodeIn = ma.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mUsr AS p ON p.RowID = otd.wUpdBy LEFT OUTER JOIN
                              dbo.mUsr AS pS ON pS.RowID = otd.wStartBy LEFT OUTER JOIN
                              dbo.mUsr AS pE ON pE.RowID = otd.wEndBy LEFT OUTER JOIN
                              dbo.mCustomer AS c ON c.RowID = ot.wCustomerRID AND ot.wAgentCodeIn = c.wAgentCodeIn AND c.wStatus = 'A' LEFT OUTER JOIN
                              dbo.mCurrency AS curCust ON curCust.wCurrCode = otdLast.wCustCurrCode LEFT OUTER JOIN
                              dbo.mCurrency AS curCap ON curCap.wCurrCode = otdLast.wCapitalCurrCode LEFT OUTER JOIN
                              dbo.mCompany AS comp ON otd.wGameSite = comp.wCompNo AND comp.wStatus = 'A' AND comp.wHaveStaff = 1 LEFT OUTER JOIN
                              cteMainCompInvolve AS cteInvolve ON cteInvolve.wFBPlayTranRID = ot.RowID LEFT OUTER JOIN
                              dbo.mLookUp AS lu ON lu.wType = 'OPERATESITE' AND lu.wCode = otd.wGameSite
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwFBPlayTranDtl';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'      End
         Begin Table = "pE"
            Begin Extent = 
               Top = 138
               Left = 488
               Bottom = 267
               Right = 675
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 138
               Left = 713
               Bottom = 267
               Right = 894
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "curCust"
            Begin Extent = 
               Top = 138
               Left = 932
               Bottom = 267
               Right = 1102
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "curCap"
            Begin Extent = 
               Top = 138
               Left = 1140
               Bottom = 267
               Right = 1310
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "comp"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 222
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "cteInvolve"
            Begin Extent = 
               Top = 270
               Left = 260
               Bottom = 348
               Right = 435
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "lu"
            Begin Extent = 
               Top = 270
               Left = 473
               Bottom = 399
               Right = 643
            End
            DisplayFlags = 280
            TopColumn = 0
         End
      End
   End
   Begin SQLPane = 
   End
   Begin DataPane = 
      Begin ParameterDefaults = ""
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 1440
         Alias = 900
         Table = 1170
         Output = 720
         Append = 1400
         NewValue = 1170
         SortType = 1350
         SortOrder = 1410
         GroupBy = 1350
         Filter = 1350
         Or = 1350
         Or = 1350
         Or = 1350
      End
   End
End
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwFBPlayTranDtl';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[40] 4[20] 2[20] 3) )"
      End
      Begin PaneConfiguration = 1
         NumPanes = 3
         Configuration = "(H (1 [50] 4 [25] 3))"
      End
      Begin PaneConfiguration = 2
         NumPanes = 3
         Configuration = "(H (1 [50] 2 [25] 3))"
      End
      Begin PaneConfiguration = 3
         NumPanes = 3
         Configuration = "(H (4 [30] 2 [40] 3))"
      End
      Begin PaneConfiguration = 4
         NumPanes = 2
         Configuration = "(H (1 [56] 3))"
      End
      Begin PaneConfiguration = 5
         NumPanes = 2
         Configuration = "(H (2 [66] 3))"
      End
      Begin PaneConfiguration = 6
         NumPanes = 2
         Configuration = "(H (4 [50] 3))"
      End
      Begin PaneConfiguration = 7
         NumPanes = 1
         Configuration = "(V (3))"
      End
      Begin PaneConfiguration = 8
         NumPanes = 3
         Configuration = "(H (1[56] 4[18] 2) )"
      End
      Begin PaneConfiguration = 9
         NumPanes = 2
         Configuration = "(H (1 [75] 4))"
      End
      Begin PaneConfiguration = 10
         NumPanes = 2
         Configuration = "(H (1[66] 2) )"
      End
      Begin PaneConfiguration = 11
         NumPanes = 2
         Configuration = "(H (4 [60] 2))"
      End
      Begin PaneConfiguration = 12
         NumPanes = 1
         Configuration = "(H (1) )"
      End
      Begin PaneConfiguration = 13
         NumPanes = 1
         Configuration = "(V (4))"
      End
      Begin PaneConfiguration = 14
         NumPanes = 1
         Configuration = "(V (2))"
      End
      ActivePaneConfig = 0
   End
   Begin DiagramPane = 
      Begin Origin = 
         Top = 0
         Left = 0
      End
      Begin Tables = 
         Begin Table = "ot"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 275
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "otd"
            Begin Extent = 
               Top = 6
               Left = 313
               Bottom = 135
               Right = 546
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "seq"
            Begin Extent = 
               Top = 6
               Left = 584
               Bottom = 135
               Right = 759
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "otdLast"
            Begin Extent = 
               Top = 6
               Left = 797
               Bottom = 135
               Right = 1030
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ma"
            Begin Extent = 
               Top = 6
               Left = 1068
               Bottom = 135
               Right = 1299
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "p"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 267
               Right = 225
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "pS"
            Begin Extent = 
               Top = 138
               Left = 263
               Bottom = 267
               Right = 450
            End
            DisplayFlags = 280
            TopColumn = 0
   ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwFBPlayTranDtl';

