CREATE VIEW dbo.vwAgentLock
AS
SELECT        al.wCompNo, mc.wCName AS wCompCName, al.wActionCode, lu.wTitle, al.wUpdDt, al.wAgentCodeIn, ag1.wAgentCode, ag1.wCName, al.wUpdBy, 
                         usr1.wCName AS wUpdByCName, al.wAuthID, usr2.wCName AS wAuthCName, ISNULL(al.wRemark, '') AS wRemark, al.wHasIVR
FROM            dbo.eAgentLock AS al LEFT OUTER JOIN
                         dbo.mLookUp AS lu ON lu.wType = 'AgentLockType' AND lu.wCode = al.wActionCode LEFT OUTER JOIN
                         dbo.mAgent AS ag1 ON al.wAgentCodeIn = ag1.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS usr1 ON al.wUpdBy = usr1.RowID LEFT OUTER JOIN
                         dbo.mUsr AS usr2 ON al.wAuthID = usr2.RowID LEFT OUTER JOIN
                         dbo.mCompany AS mc ON al.wCompNo = mc.wCompNo
WHERE        (al.wAuthID IS NOT NULL)
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwAgentLock';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'Width = 1500
         Width = 1500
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwAgentLock';




GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[28] 4[33] 2[20] 3) )"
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
         Begin Table = "al"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 211
               Right = 245
            End
            DisplayFlags = 280
            TopColumn = 12
         End
         Begin Table = "lu"
            Begin Extent = 
               Top = 6
               Left = 261
               Bottom = 135
               Right = 431
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ag1"
            Begin Extent = 
               Top = 6
               Left = 469
               Bottom = 135
               Right = 700
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "usr1"
            Begin Extent = 
               Top = 6
               Left = 738
               Bottom = 135
               Right = 925
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "usr2"
            Begin Extent = 
               Top = 6
               Left = 963
               Bottom = 135
               Right = 1150
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 6
               Left = 1188
               Bottom = 135
               Right = 1372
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
      Begin ColumnWidths = 14
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
         ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwAgentLock';



