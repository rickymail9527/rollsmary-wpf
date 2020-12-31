CREATE VIEW dbo.vwVouDtl
AS
SELECT        vd.RowID, vd.wVouId, vd.wCompNo, vd.wDeptCode, vd.wAcctCode, vd.wShare, vd.wRefNo, vd.wVouDesc, vd.wBalType, vd.wVouAmt, vd.wCurrCode, vd.wCurrRate, vd.wVouAmtMain, vd.wUpdBy, vd.wUpdDt, 
                         vd.wIsAutoGen, c.wAcctName, d.wDeptName, (CASE WHEN vd.wCompNo = 0 THEN N'集團' ELSE rc.wCName END) AS wCompName, vd.wVouDtlId, v.wVouYearMth, vd.wEventCode, rc.wLocationGrp
FROM            dbo.GlVouDtl AS vd LEFT OUTER JOIN
                         dbo.GlVou AS v ON vd.wVouId = v.wVouId LEFT OUTER JOIN
                         dbo.GlCoa AS c ON vd.wAcctCode = c.wAcctCode LEFT OUTER JOIN
                         dbo.GlDept AS d ON vd.wDeptCode = d.wDeptCode LEFT OUTER JOIN
                         dbo.RollsMary_Company AS rc ON vd.wCompNo = rc.wCompNo
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 1, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwVouDtl';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[41] 4[21] 2[27] 3) )"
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
         Begin Table = "vd"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "v"
            Begin Extent = 
               Top = 6
               Left = 898
               Bottom = 135
               Right = 1068
            End
            DisplayFlags = 280
            TopColumn = 3
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 6
               Left = 246
               Bottom = 135
               Right = 430
            End
            DisplayFlags = 280
            TopColumn = 6
         End
         Begin Table = "d"
            Begin Extent = 
               Top = 6
               Left = 468
               Bottom = 135
               Right = 638
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rc"
            Begin Extent = 
               Top = 6
               Left = 676
               Bottom = 136
               Right = 873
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwVouDtl';



