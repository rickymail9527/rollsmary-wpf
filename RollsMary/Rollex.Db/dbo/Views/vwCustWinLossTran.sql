/*WHERE a.RowID IN (SELECT MAX(RowID) FROM eCustWinLossTran GROUP BY wRollTranNo,wCustName)*/
CREATE VIEW dbo.vwCustWinLossTran
AS
WITH WLSum AS (SELECT        MAX(RowID) AS RowId
                                        FROM            dbo.eCustWinLossTran
                                        GROUP BY wRollTranNo, wCustName)
    SELECT        a.RowID, b.wCompNo AS rCompNo, e.wCName + e.wEName AS rCompName, f.wCName + f.wEName AS rCageName, 
                              d.wTableCName + d.wTableEName AS rTableName, a.wDate AS rDate, ISNULL(mc.wCustCName, '') AS rCustName, a.wCapitalRemark AS rCapitalRemark, 
                              a.wLeaveRemark AS rLeaveRemark, a.wLikeRemark AS rLikeRemark, a.wStartTime AS rStartTime, a.wRealStartTime AS rRealStartTime, 
                              a.wRealEndTime AS rRealEndTime, ISNULL(a.wEndTime, GETDATE()) AS rEndTime, a.wPlayType, c.wAgentCode AS rAgentCode, b.wAgentCodeIn AS rAgentCodeIn, 
                              c.wCName + c.wEName AS rName, a.wWinLoss AS rWinLoss, a.wStatus AS rStatus, a.wRemark AS rRemark, DATEDIFF(HOUR, ISNULL(a.wRealStartTime, 
                              a.wStartTime), ISNULL(a.wEndTime, GETDATE())) AS rGamePlayed, c.wLineGrp AS rLineGrp, mc.wEliteCodeIn
     FROM            dbo.eCustWinLossTran AS a INNER JOIN
                              WLSum AS ws ON a.RowID = ws.RowId LEFT OUTER JOIN
                              dbo.eRollTran AS b ON a.wRollTranNo = b.wTranNo AND ISNULL(b.wShowType, N'') IN ('', 'BX') LEFT OUTER JOIN
                              dbo.mAgent AS c ON b.wAgentCodeIn = c.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mTable AS d ON a.wTableCodeIn = d.wTableCodeIn LEFT OUTER JOIN
                              dbo.mCompany AS e ON b.wCompNo = e.wCompNo LEFT OUTER JOIN
                              dbo.mCage AS f ON b.wCageCodeIn = f.wCageCodeIn LEFT OUTER JOIN
                              dbo.mCustomer AS mc ON a.wCustomerRid = mc.RowID
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwCustWinLossTran';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'        Begin Table = "mc"
            Begin Extent = 
               Top = 480
               Left = 38
               Bottom = 609
               Right = 219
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwCustWinLossTran';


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
         Begin Table = "a"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 217
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ws"
            Begin Extent = 
               Top = 6
               Left = 255
               Bottom = 84
               Right = 425
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "b"
            Begin Extent = 
               Top = 84
               Left = 255
               Bottom = 213
               Right = 463
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 216
               Left = 38
               Bottom = 345
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "d"
            Begin Extent = 
               Top = 216
               Left = 307
               Bottom = 345
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "e"
            Begin Extent = 
               Top = 348
               Left = 38
               Bottom = 477
               Right = 235
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "f"
            Begin Extent = 
               Top = 348
               Left = 273
               Bottom = 477
               Right = 449
            End
            DisplayFlags = 280
            TopColumn = 0
         End
 ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwCustWinLossTran';

