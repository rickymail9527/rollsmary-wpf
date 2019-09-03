SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwCapitalTran]
AS
SELECT   ct.RowID, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, ct.wCompNo, ct.wCageCodeIn, 
                ct.wDate, ct.wCurDateTime, ct.wShift, ct.wOrgDate, ct.wTranType, ct.wAgentCodeIn, ISNULL(mc.wCustCName, '') 
                AS wDepositor, ct.wRefNo, ct.wChipCode, ct.wCurrCode, cu.wCName AS wCurrCName, ct.wFxRate, ct.wAmount, 
                ct.wAmount_ToNew, ct.wTotSetAmt, ct.wAmount AS wCashPendingAmount, ct.wAmountHKD, ct.wAmount_ToNewHKD, 
                ct.wTotSetAmtHKD, ct.wAmount AS wCashPendingAmountHKD, ct.wType, ct.wMType, ct.wRemark, ct.wStatus, 
                ct.wLastSettleDate, ct.wGrpTotAmt, ct.wPeriodCodeIn, ct.wPrtPage, ct.wPrtRow, ct.wLinkRefNo, ct.wGuid, ct.wUpdBy, 
                ct.wUpdDt, ct.wIsInternal, ct.wInterestYearMth, ct.wIsInterest, ct.wAuthBy, ct.wIOURid, ct.wIOUType, ct.wIOURefNo, 
                m.wCName AS wCompCName, a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
                a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, a.wViewGrp, a.wTel, a.wAgentCode_Old, a.wAgentCode_Src, 
                ct.wIsIncludeCredit, ct.wRate, ct.wIsVoid, ct.wVoidRid, ct.wOperateRefNo, ct.wForeignTourNo, ct.wBPlayRefNo, ct.wToken, 
                u.wCName AS wUserName, ct.wDayIssueInterest, a.wAgentCode_Display, 
                (CASE WHEN ct.wType = 'M' THEN CAST(ctAmt.wMthInterestAmt AS NUMERIC(18, 4)) ELSE 0 END) AS wMthInterestAmt, 
                (CASE WHEN ct.wType = 'M' THEN CAST(ctAmtGroup.wMthInterestAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) 
                AS wMthInterestAmtGroup, (CASE WHEN ct.wType = 'S' THEN CAST(ctAmt.wCapitalAmt AS NUMERIC(18, 4)) ELSE 0 END) 
                AS wCapitalAmt, (CASE WHEN ct.wType = 'S' THEN CAST(ctAmtGroup.wCapitalAmtGroup AS NUMERIC(18, 4)) 
                ELSE 0 END) AS wCapitalAmtGroup, (CASE WHEN ct.wType = 'C' THEN CAST(ctAmt.wForeignCapitalAmt AS NUMERIC(18, 
                4)) ELSE 0 END) AS wForeignCapitalAmt, 
                (CASE WHEN ct.wType = 'C' THEN CAST(ctAmtGroup.wForeignCapitalAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) 
                AS wForeignCapitalAmtGroup, (CASE WHEN ct.wType = 'F' THEN CAST(ctAmt.wFreezeAmt AS NUMERIC(18, 4)) 
                ELSE 0 END) AS wFreezeAmt, (CASE WHEN ct.wType = 'F' THEN CAST(ctAmtGroup.wFreezeAmtGroup AS NUMERIC(18, 
                4)) ELSE 0 END) AS wFreezeAmtGroup, (CASE WHEN ct.wType = 'Y' THEN CAST(ctAmt.wYellowAmt AS NUMERIC(18, 4)) 
                ELSE 0 END) AS wYellowAmt, (CASE WHEN ct.wType = 'Y' THEN CAST(ctAmtGroup.wYellowAmtGroup AS NUMERIC(18, 
                4)) ELSE 0 END) AS wYellowAmtGroup, (CASE WHEN ct.wType = 'H' THEN CAST(ctAmt.wHoldChipAmt AS NUMERIC(18, 
                4)) ELSE 0 END) AS wHoldChipAmt, 
                (CASE WHEN ct.wType = 'H' THEN CAST(ctAmtGroup.wHoldChipAmtGroup AS NUMERIC(18, 4)) ELSE 0 END) 
                AS wHoldChipAmtGroup, (CASE WHEN ct.wType = 'O' THEN CAST(ctAmt.wOperateAmt AS NUMERIC(18, 4)) ELSE 0 END) 
                AS wOperateAmt, (CASE WHEN ct.wType = 'O' THEN CAST(ctAmtGroup.wOperateAmtGroup AS NUMERIC(18, 4)) 
                ELSE 0 END) AS wOperateAmtGroup, CASE WHEN (ct.wType = 'M' OR
                ct.wType = 'H') AND ct.wTranType = 'CR' THEN 0 ELSE (ct.wAmount - ct.wAmount_ToNew - ct.wTotSetAmt) 
                END AS wTotalPendingAmount, CAST(NULL AS VARCHAR(10)) AS wNewRefNo, uu.wCName AS wAuthCName, 
                ct.wCustomerRid AS wCustomerRowID, ct.wFBPlayRefNo, ct.wTelbSessionID, mcg.wCName AS wCageCName
FROM      dbo.eCapitalTran AS ct WITH (NOLOCK) LEFT OUTER JOIN
                dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = ct.wCompNo LEFT OUTER JOIN
                dbo.mCage AS mcg WITH (NOLOCK) ON mcg.wCageCodeIn = ct.wCageCodeIn LEFT OUTER JOIN
                dbo.mAgent AS a WITH (NOLOCK) ON ct.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS u WITH (NOLOCK) ON ct.wUpdBy = u.RowID LEFT OUTER JOIN
                dbo.mUsr AS uu WITH (NOLOCK) ON ct.wAuthBy = uu.RowID LEFT OUTER JOIN
                    (SELECT   wAgentCodeIn, wCompNo, wCurrCode, SUM(wMthInterestAmt) AS wMthInterestAmt, SUM(wCapitalAmt) 
                                     AS wCapitalAmt, SUM(wForeignCapitalAmt) AS wForeignCapitalAmt, SUM(wFreezeAmt) AS wFreezeAmt, 
                                     SUM(wYellowAmt) AS wYellowAmt, SUM(wHoldChipAmt) AS wHoldChipAmt, SUM(wOperateAmt) 
                                     AS wOperateAmt
                     FROM      dbo.mAgentBal
                     GROUP BY wAgentCodeIn, wCompNo, wCurrCode) AS ctAmt ON ctAmt.wAgentCodeIn = ct.wAgentCodeIn AND 
                ct.wCompNo = ctAmt.wCompNo AND ct.wCurrCode = ctAmt.wCurrCode LEFT OUTER JOIN
                    (SELECT   mAgentBal_1.wAgentCodeIn, mc.wLocationGrp, SUM(mAgentBal_1.wMthInterestAmt) 
                                     AS wMthInterestAmtGroup, SUM(mAgentBal_1.wCapitalAmt) AS wCapitalAmtGroup, 
                                     SUM(mAgentBal_1.wForeignCapitalAmt) AS wForeignCapitalAmtGroup, SUM(mAgentBal_1.wFreezeAmt) 
                                     AS wFreezeAmtGroup, SUM(mAgentBal_1.wYellowAmt) AS wYellowAmtGroup, 
                                     SUM(mAgentBal_1.wHoldChipAmt) AS wHoldChipAmtGroup, SUM(mAgentBal_1.wOperateAmt) 
                                     AS wOperateAmtGroup
                     FROM      dbo.mAgentBal AS mAgentBal_1 INNER JOIN
                                     dbo.mCompany AS mc ON mAgentBal_1.wCompNo = mc.wCompNo
                     GROUP BY mAgentBal_1.wAgentCodeIn, mc.wLocationGrp) AS ctAmtGroup ON 
                ctAmtGroup.wAgentCodeIn = ct.wAgentCodeIn AND ctAmtGroup.wLocationGrp = m.wLocationGrp LEFT OUTER JOIN
                dbo.mUsr AS uA WITH (NOLOCK) ON uA.RowID = ct.wAuthBy LEFT OUTER JOIN
                dbo.mCustomer AS mc ON ct.wCustomerRid = mc.RowID LEFT OUTER JOIN
                dbo.mCurrency AS cu ON ct.wCurrCode = cu.wCurrCode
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
         Begin Table = "ct"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 247
            End
            DisplayFlags = 280
            TopColumn = 50
         End
         Begin Table = "m"
            Begin Extent = 
               Top = 6
               Left = 285
               Bottom = 135
               Right = 469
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
         Begin Table = "u"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 225
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "uu"
            Begin Extent = 
               Top = 270
               Left = 263
               Bottom = 399
               Right = 450
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ctAmt"
            Begin Extent = 
               Top = 6
               Left = 507
               Bottom = 135
               Right = 689
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ctAmtGroup"
            Begin Extent = 
               Top = 6
               Left = 727
               Bottom = 135
               Right = 942
            End
            DisplayFlags = 280
            TopColumn = 0
  ', 'SCHEMA', N'dbo', 'VIEW', N'vwCapitalTran', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'       End
         Begin Table = "uA"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 663
               Right = 225
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 534
               Left = 263
               Bottom = 663
               Right = 444
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "cu"
            Begin Extent = 
               Top = 666
               Left = 38
               Bottom = 805
               Right = 212
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mcg"
            Begin Extent = 
               Top = 138
               Left = 488
               Bottom = 277
               Right = 671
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
', 'SCHEMA', N'dbo', 'VIEW', N'vwCapitalTran', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwCapitalTran', NULL, NULL
GO
