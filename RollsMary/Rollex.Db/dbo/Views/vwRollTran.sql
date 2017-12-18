
CREATE VIEW [dbo].[vwRollTran]
AS
WITH cteCustWinLossTran AS (SELECT        wRollTranNo, COUNT(*) AS wPlaceCount, SUM(wWinLoss) AS wPlaceWinLoss
                                                                    FROM            dbo.eCustWinLossTran
                                                                    GROUP BY wRollTranNo), cteHasOperate AS
    (SELECT        wTranNo, COUNT(*) AS wOpCnt
      FROM            dbo.eRollTranDtlOperate
      GROUP BY wTranNo)
    SELECT        rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                              rt.wCurrCode, rt.wFxRate, rt.wCardCode, rt.wRolling, rt.wRollingKey, rt.wCustWinLoss, rt.wStatus, ISNULL(rt.wStatus_Place, N'O') AS wStatus_Place, 
                              rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wAgentStaffName, rt.wIsOperateTran, a.wAgentCode, a.wAgentCode_Old, a.wCName, a.wLineGrp, a.wType AS wAgentType, 
                              a.wSort1, a.wSort2, a.wSort3, rt.wRollingKey AS wCapital, rt.wIsCageFirst, rt.wIsGrpFirst, rt.wRefNoOperate, rt.wRefNoForeign, rt.wRefNoBPlay, cwt.wPlaceCount, 
                              cwt.wPlaceWinLoss, a.wAgentCode_Display, otd.RowID AS wOperateTranDtlRID, otd.wStatusOperate AS wOpStatusOperate, otd.wStatusPlace AS wOpStatusPlace, 
                              otd.wAmount AS wOpAmount, otd.wRolling AS wOpRolling, otd.wWinLoss AS wOpWinLoss, otd.wCapitalTemp AS wOpCapitalTemp, hasOp.wOpCnt, 
                              mc.wCName AS wCageName, rt.wTelbSessionID AS wTelbSessionID, rt.wPlayType, rt.wShowType
     FROM            dbo.eRollTran AS rt LEFT OUTER JOIN
                              dbo.mAgent AS a WITH (NOLOCK) ON rt.wAgentCodeIn = a.wAgentCodeIn AND a.wStatus = 'A' LEFT OUTER JOIN
                              cteCustWinLossTran AS cwt ON cwt.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
                              dbo.eOperateTranDtl AS otd ON otd.wRollTranNo = rt.wTranNo LEFT OUTER JOIN
                              cteHasOperate AS hasOp ON hasOp.wTranNo = rt.wTranNo LEFT OUTER JOIN
                              dbo.mCage AS mc ON mc.wCageCodeIn = rt.wCageCodeIn AND mc.wStatus = 'A'
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTran';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTran';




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
         Begin Table = "rt"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 246
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "a"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 267
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "cwt"
            Begin Extent = 
               Top = 6
               Left = 284
               Bottom = 118
               Right = 454
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "otd"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 271
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "hasOp"
            Begin Extent = 
               Top = 6
               Left = 492
               Bottom = 101
               Right = 662
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 531
               Right = 214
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTran';



