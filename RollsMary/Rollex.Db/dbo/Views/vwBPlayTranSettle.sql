CREATE VIEW dbo.vwBPlayTranSettle
AS
SELECT        fts.RowID, fts.wRefNo, fts.wBPlayTranRID, fts.wTranDate, fts.wCompNo, fts.wCurDateTime, fts.wDate, fts.wShift, fts.wAgentCodeIn, fts.wCommRate, fts.wDrinkRate, 
                         fts.wDiscountRebateRate, fts.wAirTicketRebate, fts.wRatio, fts.wCapitalCurrCode, fts.wCapitalCommission, fts.wCapitalDrink, fts.wCapitalExpense, 
                         fts.wCapitalCashOut, fts.wCapitalDiscountRebate, fts.wCapitalAirTicketRebate, fts.wCapitalRealWinLoss, fts.wCustCurrCode, fts.wCustCommission, fts.wCustDrink, 
                         fts.wCustDiscountRebate, fts.wCustAirTicketRebate, fts.wCustRealWinLoss, fts.wSettleCurrCode, fts.wSettleCommission, fts.wSettleDrink, fts.wSettleExpense, 
                         fts.wSettleCashOut, fts.wSettleDiscountRebate, fts.wSettleAirTicketRebate, fts.wSettleRealWinLoss, fts.wSettleRealWinLossDiff, fts.wSettleCommissionDiff, 
                         fts.wSettleDrinkDiff, fts.wSettleExchangeDiff, fts.wCommissionHKD, fts.wDrinkHKD, fts.wRealWinLossHKD, fts.wRealWinLossDiffHKD, fts.wCommissionDiffHKD, 
                         fts.wDrinkDiffHKD, fts.wExchangeDiffHKD, fts.wSettleDateTime, fts.wType, fts.wUpdBy, fts.wUpdDt, m.wAgentCode, m.wAgentCode_Display, 
                         m.wCName AS wAgentCName, m1.wAgentCode AS wBPlayAgentCode, (CASE WHEN m1.RowID IS NULL 
                         THEN fts.wParticipantName ELSE m1.wAgentCode_Display END) AS wBPlayAgentCode_Display, (CASE WHEN isnull(fts.wBPlayAgentCodeIn, '') 
                         = '' THEN fts.wParticipantName ELSE m1.wCName END) AS wBPlayAgentCName, ftd.wCapital, ftd.wWinLoss, ftd.wRolling, fts.wCapitalExpense AS wExpense, 
                         fts.wCapitalCashOut AS wCashOut, fts.wTableCheckOutAmt
FROM            dbo.eBPlayTranSettle AS fts LEFT OUTER JOIN
                         dbo.mAgent AS m ON fts.wAgentCodeIn = m.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mAgent AS m1 ON fts.wBPlayAgentCodeIn = m1.wAgentCodeIn LEFT OUTER JOIN
                             (SELECT        wBPlayTranRID, MAX(wCapital) AS wCapital, SUM(wWinLoss) AS wWinLoss, SUM(wRolling) AS wRolling
                               FROM            dbo.eBPlayTranDtl
                               WHERE        (wStatusBPlay = '11')
                               GROUP BY wBPlayTranRID) AS ftd ON ftd.wBPlayTranRID = fts.wBPlayTranRID
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 1, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwBPlayTranSettle';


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
         Begin Table = "fts"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 256
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "m"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 267
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "m1"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ftd"
            Begin Extent = 
               Top = 6
               Left = 294
               Bottom = 135
               Right = 464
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
      Begin ColumnWidths = 9
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwBPlayTranSettle';

