
CREATE VIEW [dbo].[vwRollTranDtl]
AS
SELECT
	rtd.RowID, rtd.wCompNo, rtd.wCageCodeIn, rtd.wTranNo, rtd.wSeqNo, 
    rtd.wDate, rtd.wShift, rtd.wPeriodCodeIn, rtd.wRollDateTime, rtd.wCashType, 
    rtd.wRolling, rtd.wDailyBal, rtd.wMthBal, rtd.wRemark, rtd.wSetType, 
    rtd.wUpdBy, rtd.wUpdDt, rtd.wPrtPage, rtd.wPrtRow, wRollTranRolling = rtd.wRollTranBal, 
    rtd.wIOURefNo, rtd.wSettleInstantTranNo, rtd.wYear, rtd.wMonth, rtd.wAgentCodeIn, 
    rtd.wCageDailyBal, rtd.wCageMthBal, rtd.wCurrCode, rtd.wFxRate, wIsMthInterestRoll = ISNULL(rtd.wIsMthInterestRoll, 'N'), 
    wIsLocalCapital = ISNULL(rtd.wIsLocalCapital, 'N'), ISNULL(rt.wCustType, 'N') AS wCustType, rt.wPlayType AS wPlayType, rtd.wAuthBy, rtd.wFxRateChip, rtd.wRollingHKD,
    
	rt.wCounter, rt.wAgentStaffName, rt.wIsGrpFirst, rt.wIsCageFirst, rt.wInDateTime, 
    rt.wOutDateTime, rt.wCustWinLoss, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay,
	rt.wChipCode, rt.wCardCode,
	rtd.wTelbSessionID, rt.wShowType,
	a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName, a.wAgentCode_Display, 
    a.wLineGrp, a.wSort1, a.wSort2, a.wSort3, 

    wCageCName = c.wCName, 

	rtdrCAS.wRollInput AS wCashAmt, rtdrCAP.wRollInput AS wCapitalAmt, rtdrIOU.wRollInput AS wIOUAmt, rtdrCIO.wRollInput AS wCIOUAmt, 
	rtdrCAS.wRollRatio AS wCashRatioAmt, rtdrCAP.wRollRatio AS wCapitalRatioAmt, rtdrIOU.wRollRatio AS wIOURatioAmt, rtdrCIO.wRollRatio AS wCIOURatioAmt,
	rtdrCAS.wRatio AS wCashRatio, rtdrCAP.wRatio AS wCapitalRatio, rtdrIOU.wRatio AS wIOURatio, rtdrCIO.wRatio AS wCIOURatio, u.wCName AS wUpdCName
FROM            dbo.eRollTranDtl AS rtd LEFT OUTER JOIN
                         dbo.mCage AS c ON rtd.wCageCodeIn = c.wCageCodeIn LEFT OUTER JOIN
                         dbo.eRollTran AS rt ON rtd.wTranNo = rt.wTranNo LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAS ON rtdrCAS.wReferRID = rtd.RowID AND rtdrCAS.wRollTypeCode = 'C' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCAP ON rtdrCAP.wReferRID = rtd.RowID AND rtdrCAP.wRollTypeCode = 'S' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrIOU ON rtdrIOU.wReferRID = rtd.RowID AND rtdrIOU.wRollTypeCode = 'I' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrCIO ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'CI' LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdrMI ON rtdrCIO.wReferRID = rtd.RowID AND rtdrCIO.wRollTypeCode = 'MI' LEFT OUTER JOIN
                         dbo.mAgent AS a ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON u.RowID = rtd.wUpdBy
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTranDtl';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'pColumn = 0
         End
         Begin Table = "a"
            Begin Extent = 
               Top = 438
               Left = 38
               Bottom = 546
               Right = 226
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "u"
            Begin Extent = 
               Top = 6
               Left = 470
               Bottom = 114
               Right = 648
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTranDtl';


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
         Begin Table = "rtd"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 114
               Right = 216
            End
            DisplayFlags = 280
            TopColumn = 29
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 6
               Left = 254
               Bottom = 114
               Right = 432
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rt"
            Begin Extent = 
               Top = 114
               Left = 38
               Bottom = 222
               Right = 216
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rtdrCAS"
            Begin Extent = 
               Top = 222
               Left = 38
               Bottom = 330
               Right = 216
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rtdrCAP"
            Begin Extent = 
               Top = 222
               Left = 254
               Bottom = 330
               Right = 432
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rtdrIOU"
            Begin Extent = 
               Top = 330
               Left = 38
               Bottom = 438
               Right = 216
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rtdrCIO"
            Begin Extent = 
               Top = 330
               Left = 254
               Bottom = 438
               Right = 432
            End
            DisplayFlags = 280
            To', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTranDtl';

