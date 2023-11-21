SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [arch].[vwSettleTranInstantDtlSum]
AS
SELECT RowID, wSettleTranNo, wAgentCodeIn, wTranType, wSettleCompNo, wRollType, wTableType, wPlayType, wChipCode, wCurrCode, wCardCode, wShowType, wRolling, wComm, wCommCutOff, wCommDiff, wExpDeduct, wBFExpDeduct, wReferRID, wType, wIsMthInterestRoll, wIsLocalCapital, wFxRate, wRefNoBPlay, wGuid, wItemCode, wRpt_Macau_Share_HKD, wRpt_Macau_Share_CNY, wRpt_Macau_NonShare_HKD, 
  wRpt_Macau_NonShare_CNY, wRpt_Philip_HKD, wRpt_Philip_CNY, wRpt_Philip_PHP, wRpt_Philip_TWD, wRpt_Aust_AUD, wRpt_Aust_HKD, wRpt_Aust_CNY, wRpt_Korea_KRW, wRpt_Korea_CNY, wPt_LocationGrp, wPt_CurrCode, wPt_ShareAmount, wPt_NonShareAmount, wPt_SettleLocationGrp, wPt_FxRateDaily, wPt_DeductRatio, wPt_SettleCurrCode, wPt_ShareSettleAmount, wPt_NonShareSettleAmount, wPt_IsWynnShare, 
  wCC_ToAgentCodeIn, wCC_ToSettleCompNo, wCC_ToCurrCode, wCC_ToAmount, wCommOrg, wCommRate, wDrinkRate, wRpt_Viet_HKD, wRpt_Viet_CNY, wTelbSessionID, wFxRateChip, wSettleCageCodeIn, wCC_ToSettleCageCodeIn, wDrink, wDrinkCutOff, wDrinkDiff, wRpt_Camb_HKD, wRpt_Camb_CNY, wRpt_Camb_USD, wRpt_Macau_WynnShare_HKD, wRpt_Macau_WynnShare_CNY, wRpt_Viet_VND, wRpt_Viet_USD
FROM dbo.eSettleTranInstantDtlSum AS stids
WHERE (1 = 0)
GO
EXEC sp_addextendedproperty N'MS_DiagramPane1', N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[30] 4[31] 2[20] 3) )"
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
         Begin Table = "stids"
            Begin Extent = 
               Top = 9
               Left = 57
               Bottom = 226
               Right = 521
            End
            DisplayFlags = 280
            TopColumn = 57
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
         Column = 4050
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
', 'SCHEMA', N'arch', 'VIEW', N'vwSettleTranInstantDtlSum', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=1
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'arch', 'VIEW', N'vwSettleTranInstantDtlSum', NULL, NULL
GO
