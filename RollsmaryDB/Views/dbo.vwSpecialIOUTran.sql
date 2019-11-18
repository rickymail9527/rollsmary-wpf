SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwSpecialIOUTran]
AS
SELECT   iou.RowID, m.wCurrCode AS wCompCurrCode, m.wLocation AS wCompLocation, m.wLocationGrp AS wCompLocationGrp, 
                iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wLoanDateTime, iou.wCheckOutDateTime, iou.wCurDateTime, 
                iou.wInputDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, iou.wAgentCodeIn, iou.wAgentCodeInRoll, 
                iou.wCreditAgentCodeIn, iou.wAgentStaff, iou.wCustomerRid, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, 
                iou.wRefNo, iou.wCurrCode, iou.wFxRate, mcurr.wCName AS wCurrName, iou.wSettleCurrCode, iou.wAmount, 
                iou.wAmountHKD, iou.wAmountForeign, iou.wFxRateHKD, iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, 
                iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, ISNULL(iou.wTotSetAmt, 0) 
                AS wTotSetAmt, iou.wToken, ISNULL(iou.wTotSetAmtHKD, 0) AS wTotSetAmtHKD, iou.wReferRID, iou.wPeriodCodeIn, 
                iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, aR.wAgentCode AS wAgentCodeRoll, iou.wGroupTotal, 
                iou.wGroupAllTotal, iou.wSettleCompNo, aR.wAgentCode_Old AS wAgentCode_OldRoll, 
                aR.wAgentCode_Src AS wAgentCode_SrcRoll, aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, 
                m.wShortName AS wCompShortName, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO') 
                THEN (iou.wAmount - ISNULL(iou.wTotSetAmt, 0)) ELSE (iouCS.wAmount - ISNULL(iouCS.wTotSetAmt, 0)) 
                END AS wPendingAmount, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO', 'TSO', 'CWO') 
                THEN (iou.wAmountHKD - ISNULL(iou.wTotSetAmtHKD, 0)) ELSE (iouCS.wAmountHKD - ISNULL(iouCS.wTotSetAmtHKD, 
                0)) END AS wPendingAmountHKD, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, a.wCName AS wAgentCName, 
                a.wEName AS wAgentEName, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, 
                ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, 
                ag.wAgentCode_Src AS wGuarantorCode_Src, ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, 
                u.wCName AS wUserName, ISNULL(iou.wTotSetAmt, 0) * 0.0 AS wAgentSelfTotalAmount, 'N' AS wSMSSelected, 
                iou.wCustomerRid AS wCustomerRowID, iou.wType, uu.wCName AS wAuthCName, mc.wIDNo, ISNULL(iou.wTotSetAmt, 0) 
                * 0.0 AS wPenaltyAmount, ISNULL(iou.wTotSetAmtHKD, 0) * 0.0 AS wPenaltyAmountHKD, iou.wPenaltyRtnAmount, 
                iou.wPenaltyRtnRid, iou.wSite, iou.wBetLocation, ml.wTitle AS wSiteName, a.wAgentCode_Display, iou.wIsVoid, 
                iou.wVoidRid, CAST('' AS NVARCHAR(15)) AS wIOURefNo, (CASE WHEN (ISNULL(iou.wBadDebt, '') = '' OR
                iou.wBadDebt = 'N') THEN 'N' ELSE 'Y' END) AS wBadDebt, iou.wOperateRefNo, opt.wStatus AS wOperateStatus, 
                (CASE WHEN opt.wStatus = '1' THEN N'設定中' WHEN opt.wStatus = '2' THEN N'在場' WHEN opt.wStatus = '3' THEN N'離場'
                 WHEN opt.wStatus = '4' THEN N'結算' END) AS wOperateStatusDesc, iou.wForeignRefNo, iou.wForeignTourNo, 
                iou.wRateType, mcg.wCName AS wCageCName
FROM      dbo.eSpecialIOUTran AS iou LEFT OUTER JOIN
                dbo.eSpecialIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR', 'TSR', 'CWR') AND iouCS.wTranType IN ('SO', 'IO', 
                'CIO', 'TSO', 'CWO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
                dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
                dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
                dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
                dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
                dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID LEFT OUTER JOIN
                dbo.mLookUp AS ml ON iou.wSite = ml.wCode AND ml.wType = 'IOUSITE' LEFT OUTER JOIN
                dbo.mCurrency AS mcurr ON iou.wCurrCode = mcurr.wCurrCode LEFT OUTER JOIN
                dbo.eOperateTran AS opt ON opt.wRefNo = iou.wOperateRefNo LEFT OUTER JOIN
                dbo.mCage AS mcg ON mcg.wCageCodeIn = iou.wCageCodeIn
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
         Begin Table = "iou"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 145
               Right = 247
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "iouCS"
            Begin Extent = 
               Top = 150
               Left = 38
               Bottom = 289
               Right = 247
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "a"
            Begin Extent = 
               Top = 294
               Left = 38
               Bottom = 433
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ag"
            Begin Extent = 
               Top = 438
               Left = 38
               Bottom = 577
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "aR"
            Begin Extent = 
               Top = 582
               Left = 38
               Bottom = 721
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "u"
            Begin Extent = 
               Top = 726
               Left = 38
               Bottom = 865
               Right = 268
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "uu"
            Begin Extent = 
               Top = 870
               Left = 38
               Bottom = 1009
               Right = 268
            End
            DisplayFlags = 280
            TopColumn = 0
      ', 'SCHEMA', N'dbo', 'VIEW', N'vwSpecialIOUTran', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'   End
         Begin Table = "m"
            Begin Extent = 
               Top = 1014
               Left = 38
               Bottom = 1153
               Right = 245
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 1158
               Left = 38
               Bottom = 1297
               Right = 258
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ml"
            Begin Extent = 
               Top = 6
               Left = 285
               Bottom = 145
               Right = 459
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mcurr"
            Begin Extent = 
               Top = 150
               Left = 285
               Bottom = 289
               Right = 459
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "opt"
            Begin Extent = 
               Top = 1302
               Left = 38
               Bottom = 1441
               Right = 256
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mcg"
            Begin Extent = 
               Top = 6
               Left = 497
               Bottom = 145
               Right = 680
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
', 'SCHEMA', N'dbo', 'VIEW', N'vwSpecialIOUTran', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwSpecialIOUTran', NULL, NULL
GO
