CREATE VIEW eli.vwAgentHasNoTranWithin45Days
AS
WITH cte45HasRolling AS (SELECT        rd.wAgentCodeIn, SUM(rd.wRolling) AS wROlling
                                                          FROM            dbo.eRollTranDtl AS rd INNER JOIN
                                                                                    dbo.eRollTran AS rt ON rt.wTranNo = rd.wTranNo
                                                          WHERE        (rd.wRollDateTime >= DATEADD(DAY, - 45, GETDATE())) AND (ISNULL(rt.wShowType, '') IN ('', 'BX'))
                                                          GROUP BY rd.wAgentCodeIn), cteNoChipTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eChipTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoCapitalTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eCapitalTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoExpTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eExpTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoIOUTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eIOUTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteNoSIOUTran AS
    (SELECT        wAgentCodeIn
      FROM            dbo.eSpecialIOUTran
      WHERE        (wCurDateTime >= DATEADD(DAY, - 45, GETDATE()))
      GROUP BY wAgentCodeIn), cteExcludeLineGrp AS
    (SELECT        wLineGrp
      FROM            dbo.mCompanyLineGrp AS clg
      WHERE        (wExpireYearMth = '') AND (wLineGrp <> ''))
    SELECT        a.wAgentCode_Display, a.wCName, a.wTel
     FROM            dbo.mAgent AS a LEFT OUTER JOIN
                              cte45HasRolling AS r ON a.wAgentCodeIn = r.wAgentCodeIn LEFT OUTER JOIN
                              cteNoChipTran AS ct ON a.wAgentCodeIn = ct.wAgentCodeIn LEFT OUTER JOIN
                              cteNoCapitalTran AS cap ON a.wAgentCodeIn = cap.wAgentCodeIn LEFT OUTER JOIN
                              cteNoExpTran AS exp ON a.wAgentCodeIn = exp.wAgentCodeIn LEFT OUTER JOIN
                              cteNoIOUTran AS iou ON a.wAgentCodeIn = iou.wAgentCodeIn LEFT OUTER JOIN
                              cteNoSIOUTran AS siou ON a.wAgentCodeIn = siou.wAgentCodeIn LEFT OUTER JOIN
                              cteExcludeLineGrp AS lg ON a.wLineGrp = lg.wLineGrp
     WHERE        (a.wType = 'AGENT') AND (a.wStatus = 'A') AND (a.wAgentLevel >= 3) AND (r.wAgentCodeIn IS NULL) AND (ct.wAgentCodeIn IS NULL) AND 
                              (cap.wAgentCodeIn IS NULL) AND (exp.wAgentCodeIn IS NULL) AND (iou.wAgentCodeIn IS NULL) AND (siou.wAgentCodeIn IS NULL) AND (lg.wLineGrp IS NULL)
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'eli', @level1type = N'VIEW', @level1name = N'vwAgentHasNoTranWithin45Days';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'     End
         Begin Table = "lg"
            Begin Extent = 
               Top = 6
               Left = 515
               Bottom = 84
               Right = 685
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
', @level0type = N'SCHEMA', @level0name = N'eli', @level1type = N'VIEW', @level1name = N'vwAgentHasNoTranWithin45Days';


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
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "r"
            Begin Extent = 
               Top = 6
               Left = 307
               Bottom = 101
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ct"
            Begin Extent = 
               Top = 102
               Left = 307
               Bottom = 180
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "cap"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 216
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "exp"
            Begin Extent = 
               Top = 180
               Left = 246
               Bottom = 258
               Right = 416
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "iou"
            Begin Extent = 
               Top = 216
               Left = 38
               Bottom = 294
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "siou"
            Begin Extent = 
               Top = 258
               Left = 246
               Bottom = 336
               Right = 416
            End
            DisplayFlags = 280
            TopColumn = 0
    ', @level0type = N'SCHEMA', @level0name = N'eli', @level1type = N'VIEW', @level1name = N'vwAgentHasNoTranWithin45Days';

