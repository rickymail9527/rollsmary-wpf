SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwExpTran]
AS
SELECT   e.RowID, c.wLocation AS wCompLocation, c.wLocationGrp AS wCompLocationGrp, e.wCompNo, e.wCageCodeIn, 
                e.wTranNo, e.wDate, e.wCurDateTime, e.wShift, e.wAgentCodeIn, e.wCardCodeIn, e.wCustName, e.wShopName, 
                e.wExpTypeCode, em4.wCName, e.wExpTargetCode, e.wExpCode, e.wExpSubCode1, e.wCurCode, e.wRoomNo, 
                e.wRoomCfmCode, e.wRoomBookDt, e.wForeignTranRefNo, e.wRoomCheckInDt, e.wRoomDeptDt, e.wNight, e.wUnit, 
                CONVERT(NUMERIC(18, 4), e.wPrice) AS wPrice, e.wRoomExpAmt, e.wAmount, 
                (CASE WHEN e.wAmount >= 0 THEN e.wAmount ELSE 0 END) AS wInAmt, 
                (CASE WHEN e.wAmount < 0 THEN e.wAmount * - 1 ELSE 0 END) AS wOutAmt, e.wExpLocation, e.wVoucherNo, 
                e.wVoucherDt, e.wRemark, e.wPeriodCodeIn, e.wExpType, e.wExpGroup, e.wDeductType, e.wPrtPage, e.wPrtRow, 
                e.wUpdBy, e.wUpdDt, e.wCurDateTime AS wFmDateTime, e.wCurDateTime AS wToDateTime, e.wDate AS wFmDate, 
                e.wDate AS wToDate, e.wTotSetAmt, (CASE WHEN e.wAmount > 0 THEN (e.wAmount - e.wTotSetAmt) ELSE 0 END) 
                AS wOutstandAmt, e.wExpSite, e.wIsAdj, ac.wCardNo AS wMemberCardNo, c.wCName AS wCompCName, 
                c.wEName AS wCompEName, c.wSortSeq AS wCompSeq, p.wCName AS wUpdCName, p.wName AS wUpdEName, 
                a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, 
                '|' + a.wAgentCode_Src + '|' + a.wAgentCode_Old + '|' AS wAgentCode_SrcStr, a.wCName AS wAgentCName, 
                a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, 
                em1.wCName AS wExpTargetCName, em1.wEName AS wExpTargetEName, em2.wCName AS wExpCName, 
                em2.wEName AS wExpEName, em3.wCName AS wExpSubCName, em3.wEName AS wExpSubEName, em1.wPrtGrp, 
                ISNULL(em1.wCName, N'') + (CASE WHEN ISNULL(em1.wCName, '') <> '' AND ISNULL(em2.wCName, '') 
                <> '' THEN ' - ' ELSE '' END) + (CASE WHEN em2.wCName IS NOT NULL THEN em2.wCName ELSE '' END) 
                + (CASE WHEN ISNULL(em2.wCName, '') <> '' AND ISNULL(em3.wCName, '') <> '' THEN ' - ' ELSE '' END) 
                + (CASE WHEN em3.wCName IS NOT NULL THEN em3.wCName ELSE '' END) AS wExpDesc, 
                sp.wYear + sp.wMonth AS wYearMth, 0 AS wUpdExpItem, a.wAgentCode_Display, e.wFxRateHKD, e.wFxRateRMB, 
                CONVERT(DATE, e.wVoucherDt) AS wFmVoucherDate, CONVERT(DATE, e.wVoucherDt) AS wToVoucherDate, 
                e.wAmountActual_CRM, e.wInvoiceDateTime_CRM, e.wExtUpdBy, e.wProductDetail, e.wProductCategory, 
                e.wExpCategory, mcg.wCName AS wCageCName
FROM      dbo.eExpTran AS e WITH (NOLOCK) LEFT OUTER JOIN
                dbo.mCompany AS c ON c.wCompNo = e.wCompNo LEFT OUTER JOIN
                dbo.mUsr AS p WITH (NOLOCK) ON p.RowID = e.wUpdBy LEFT OUTER JOIN
                dbo.mAgent AS a WITH (NOLOCK) ON a.wAgentCodeIn = e.wAgentCodeIn AND a.wType = 'AGENT' LEFT OUTER JOIN
                dbo.mSettlePeriod AS sp ON sp.wPeriodCodeIn = e.wPeriodCodeIn LEFT OUTER JOIN
                dbo.mAgentCard AS ac WITH (NOLOCK) ON ac.wAgentCodeIn = e.wAgentCodeIn AND 
                ac.wCardCodeIn = e.wCardCodeIn LEFT OUTER JOIN
                dbo.mExpense AS em1 WITH (NOLOCK) ON em1.wCompNo = e.wCompNo AND em1.wCageCodeIn = e.wCageCodeIn AND 
                em1.wExpCode = e.wExpTargetCode AND em1.wType = 'TARGET' LEFT OUTER JOIN
                dbo.mExpense AS em2 WITH (NOLOCK) ON em2.wCompNo = e.wCompNo AND em2.wCageCodeIn = e.wCageCodeIn AND 
                em2.wExpCode = e.wExpCode AND em2.wType = 'EXPITEM' LEFT OUTER JOIN
                dbo.mExpense AS em3 WITH (NOLOCK) ON em3.wCompNo = e.wCompNo AND em3.wCageCodeIn = e.wCageCodeIn AND 
                em3.wExpCode = e.wExpSubCode1 AND em3.wType = 'EXPITEM' LEFT OUTER JOIN
                dbo.mExpense AS em4 WITH (NOLOCK) ON em4.wCompNo = e.wCompNo AND em4.wCageCodeIn = e.wCageCodeIn AND 
                em4.wExpTypeCode = e.wExpTypeCode AND em4.wType = 'TYPE' LEFT OUTER JOIN
                dbo.mCage AS mcg ON mcg.wCageCodeIn = e.wCageCodeIn
GO
EXEC sp_addextendedproperty N'MS_DiagramPane1', N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[41] 4[20] 2[20] 3) )"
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
         Begin Table = "e"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 145
               Right = 265
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 150
               Left = 38
               Bottom = 289
               Right = 245
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "p"
            Begin Extent = 
               Top = 294
               Left = 38
               Bottom = 433
               Right = 268
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "a"
            Begin Extent = 
               Top = 438
               Left = 38
               Bottom = 577
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "sp"
            Begin Extent = 
               Top = 150
               Left = 283
               Bottom = 289
               Right = 463
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ac"
            Begin Extent = 
               Top = 582
               Left = 38
               Bottom = 721
               Right = 240
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "em1"
            Begin Extent = 
               Top = 582
               Left = 278
               Bottom = 721
               Right = 466
            End
            DisplayFlags = 280
            TopColumn = 0
         E', 'SCHEMA', N'dbo', 'VIEW', N'vwExpTran', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'nd
         Begin Table = "em2"
            Begin Extent = 
               Top = 726
               Left = 38
               Bottom = 865
               Right = 226
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "em3"
            Begin Extent = 
               Top = 726
               Left = 264
               Bottom = 865
               Right = 452
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "em4"
            Begin Extent = 
               Top = 870
               Left = 38
               Bottom = 1009
               Right = 226
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mcg"
            Begin Extent = 
               Top = 6
               Left = 303
               Bottom = 145
               Right = 486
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
', 'SCHEMA', N'dbo', 'VIEW', N'vwExpTran', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwExpTran', NULL, NULL
GO
