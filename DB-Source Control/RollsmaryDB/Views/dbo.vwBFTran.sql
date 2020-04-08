SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
/*Left Join mSettlePeriod sp on sp.wPeriodCodeIn = b.wPeriodCodeIn
Left Join mSettlePeriod sp1 on sp1.wPeriodCodeIn = b.wPeriodCodeIn_Process*/
CREATE VIEW [dbo].[vwBFTran]
AS
SELECT   b.RowID, c.wLocation AS wCompLocation, c.wLocationGrp AS wCompLocationGrp, b.wCompNo, b.wCageCodeIn, 
                b.wPeriodCodeIn, b.wPeriodCodeIn_Process, b.wDate, b.wShift, b.wCurDateTime, b.wTranNo, b.wAgentCodeIn, 
                b.wFrAgentCodeIn, b.wCurrCode, b.wInAmt, b.wOutAmt, b.wExpirePeriod, b.wActionType, b.wItemGrp, b.wRemark, 
                b.wTotSetAmt, b.wLastSettleDate, b.wSettleTranNo, b.wStatus, b.wUpdBy, b.wUpdDt, 
                b.wInAmt - b.wTotSetAmt AS wOutstandAmt, b.wFxRate, b.wInAmtHKD, b.wOutAmtHKD, b.wTotSetAmtHKD, 
                b.wInAmtHKD - b.wTotSetAmtHKD AS wOutstandAmtHKD, c.wCName AS wCompCName, c.wEName AS wCompEName, 
                c.wSortSeq AS wCompSeq, p.wCName AS wUpdCName, p.wName AS wUpdEName, a.wAgentCode, 
                a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, a.wLineGrp, a.wViewGrp, 
                a1.wAgentCode AS wFrAgentCode, a1.wCName AS wFrAgentCName, a1.wEName AS wFrAgentEName, 
                a1.wLineGrp AS wFrLineGrp, SUBSTRING(b.wPeriodCodeIn, 4, 6) AS wYearMth, SUBSTRING(b.wPeriodCodeIn_Process, 
                4, 6) AS wYearMth_Process, 0 AS wUpdExpItem, b.wBFRID, b1.wInAmt AS wBF_Amt, 
                b1.wInAmt - b1.wTotSetAmt AS wBF_OutstandAmt, (CASE WHEN b.wBFRID IS NULL THEN NULL ELSE '*' END) 
                AS wBF_IndivdualSet, mcg.wCName AS wCageCName
FROM      dbo.eBFTran AS b LEFT OUTER JOIN
                dbo.eBFTran AS b1 ON b1.RowID = b.wBFRID LEFT OUTER JOIN
                dbo.eBFTranSettle AS s ON b.wActionType <> '' AND s.wSettleRID = b.RowID LEFT OUTER JOIN
                dbo.mCompany AS c ON c.wCompNo = b.wCompNo LEFT OUTER JOIN
                dbo.mUsr AS p ON p.RowID = b.wUpdBy LEFT OUTER JOIN
                dbo.mAgent AS a ON a.wAgentCodeIn = b.wAgentCodeIn AND UPPER(a.wType) = 'AGENT' LEFT OUTER JOIN
                dbo.mAgent AS a1 ON a1.wAgentCodeIn = b.wFrAgentCodeIn AND UPPER(a1.wType) = 'AGENT' LEFT OUTER JOIN
                dbo.mCage AS mcg ON mcg.wCageCodeIn = b.wCageCodeIn
GO
EXEC sp_addextendedproperty N'MS_DiagramPane1', N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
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
         Begin Table = "b"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 145
               Right = 266
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "b1"
            Begin Extent = 
               Top = 150
               Left = 38
               Bottom = 289
               Right = 266
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "s"
            Begin Extent = 
               Top = 294
               Left = 38
               Bottom = 433
               Right = 251
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 438
               Left = 38
               Bottom = 577
               Right = 245
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "p"
            Begin Extent = 
               Top = 582
               Left = 38
               Bottom = 721
               Right = 268
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "a"
            Begin Extent = 
               Top = 726
               Left = 38
               Bottom = 865
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "a1"
            Begin Extent = 
               Top = 870
               Left = 38
               Bottom = 1009
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End', 'SCHEMA', N'dbo', 'VIEW', N'vwBFTran', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'
         Begin Table = "mcg"
            Begin Extent = 
               Top = 6
               Left = 304
               Bottom = 145
               Right = 487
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
', 'SCHEMA', N'dbo', 'VIEW', N'vwBFTran', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwBFTran', NULL, NULL
GO
