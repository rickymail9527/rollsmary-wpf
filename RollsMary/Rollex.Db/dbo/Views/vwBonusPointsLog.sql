CREATE VIEW dbo.vwBonusPointsLog
AS
SELECT        bpl.RowID, bpl.wBatchNo, bpl.wYearMth, bpl.wCurDateTime, bpl.wCompNo, bpl.wLineGrp, bpl.wAgentCodeIn, bpl.wLineRolling, bpl.wPoints, bpl.wReceive, 
                         bpl.wSubReceive, bpl.wExpired, DATEADD(DAY, - 1, DATEADD(MONTH, bpl.wExpired, CONVERT(date, bpl.wYearMth + '01', 102))) AS wExpireDate, bpl.wUpdBy, 
                         bpl.wUpdDt, bpl.wStatus, UpdUsr.wCName AS wUpdByCName, bpl.wApproveBy, bpl.wApproveDt, CASE WHEN bpl.wApproveBy IS NOT NULL 
                         THEN 'A' ELSE 'N' END AS wStatusA, AppUsr.wCName AS wAppByCName, bpl.wIsVoid, bpl.wRemark, ag.wAgentCode, ag.wCName, bpl.wSMSStatus, 
                         ag.wWrittenLang, ag.wTitle, ag.wAgentCode_Old, ISNULL(bpl.wRealReceive, bpl.wReceive) AS wRealReceive, ISNULL(bpl.wRolling, 0) AS wRolling, 
                         ag.wAccountType, ml.wTitle AS wAccountTypeTitle
FROM            dbo.eBonusPointsLog AS bpl INNER JOIN
                         dbo.mAgent AS ag ON ag.wAgentCodeIn = bpl.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mUsr AS UpdUsr ON bpl.wUpdBy = UpdUsr.RowID LEFT OUTER JOIN
                         dbo.mUsr AS AppUsr ON bpl.wApproveBy = AppUsr.RowID LEFT OUTER JOIN
                         dbo.mAgentLevel AS al ON al.wLvlAgentCodeIn = ag.wAgentCodeIn AND al.wAgentCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mLookUp AS ml ON ml.wType = 'AGENT_ACCT_TYPE' AND ag.wAccountType = ml.wCode
WHERE        (bpl.wIsVoid = 'N') AND (al.wAgentLevel >= 3) AND (ag.wIsShareGrp <> 'Y')
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'   Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
         Width = 1500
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
         Column = 1995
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwBonusPointsLog';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[25] 4[36] 2[20] 3) )"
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
         Begin Table = "bpl"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ag"
            Begin Extent = 
               Top = 6
               Left = 246
               Bottom = 135
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "UpdUsr"
            Begin Extent = 
               Top = 6
               Left = 515
               Bottom = 135
               Right = 702
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "AppUsr"
            Begin Extent = 
               Top = 6
               Left = 740
               Bottom = 135
               Right = 927
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "al"
            Begin Extent = 
               Top = 6
               Left = 965
               Bottom = 135
               Right = 1153
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ml"
            Begin Extent = 
               Top = 6
               Left = 1191
               Bottom = 135
               Right = 1361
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
      Begin ColumnWidths = 32
         Width = 284
         Width = 1500
         Width = 1500
         Width = 1500
      ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwBonusPointsLog';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwBonusPointsLog';

