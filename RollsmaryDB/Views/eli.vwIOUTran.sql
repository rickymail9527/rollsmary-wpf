SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [eli].[vwIOUTran]
AS
WITH cteIOUBonusHold AS (SELECT        ertdi.wIOURefNo, 'Y' AS wHasIOUBonusHold
                                                             FROM            dbo.eRollTranDtl AS rtd WITH (NOLOCK)  LEFT JOIN 
																			 dbo.eRollTranDtlIOU AS ertdi ON ertdi.wReferRID=rtd.RowID	INNER JOIN
                                                                                      dbo.eIOUBonus AS iouB ON iouB.wRollTranNo = rtd.wTranNo INNER JOIN
                                                                                      dbo.eRollTran AS rt ON rt.wTranNo = rtd.wTranNo
                                                             WHERE        (iouB.wStatus = 'H') AND (ISNULL(rt.wShowType, '') IN ('', 'BX','E'))
                                                             GROUP BY ertdi.wIOURefNo)
    SELECT        iou.RowID, iou.wCompNo, iou.wCageCodeIn, iou.wDate, iou.wCurDateTime, iou.wCheckOutDateTime, iou.wShift, iou.wCounter, iou.wTranType, iou.wIOUType, 
                              iou.wAgentCodeIn, iou.wAgentCodeInRoll, iou.wAgentStaff, ISNULL(mc.wCustCName, '') AS wBorrower, iou.wOrgDate, iou.wRefNo, iou.wCurrCode, iou.wAmount, 
                              iou.wCreditDay, iou.wPenaltyRate, iou.wRemark, iou.wGuarantorCodeIn, iou.wChqCodeIn, iou.wStatus, iou.wLastSettleDate, iou.wReturnType, iou.wTotSetAmt, 
                              iou.wReferRID, iou.wPeriodCodeIn, iou.wUpdBy, iou.wUpdDt, iou.wAuthBy, iou.wConditionType, iou.wVoidRid, iou.wIsVoid, iou.wEliteCodeIn, 
                              aR.wAgentCode AS wAgentCodeRoll, aR.wAgentCode_Old AS wAgentCode_OldRoll, aR.wAgentCode_Src AS wAgentCode_SrcRoll, 
                              aR.wCName AS wAgentCNameRoll, m.wCName AS wCompCName, m.wShortName AS wCompShortName, CASE WHEN iou.wTranType IN ('SO', 'IO', 'CIO','PO') 
                              THEN (iou.wAmount - iou.wTotSetAmt) ELSE (iouCS.wAmount - iouCS.wTotSetAmt) END AS wPendingAmount, a.wAgentCode, a.wAgentCode_Old, a.wAgentCode_Src, 
                              a.wCName AS wAgentCName, a.wEName AS wAgentEName, a.wAgentCode_Display, a.wUpLvlAgentCodeIn, a.wAllLevelAgentCodeIn, a.wLineGrp, 
                              ag.wAgentCode AS wGuarantorCode, ag.wAgentCode_Old AS wGuarantorCode_Old, ag.wAgentCode_Src AS wGuarantorCode_Src, 
                              ag.wCName AS wGuarantorCName, ag.wEName AS wGuarantorEName, u.wCName AS wUserName, iou.wTotSetAmt * 0.0 AS wAgentSelfTotalAmount, 
                              'N' AS wSMSSelected, iou.wCustomerRid AS wCustomerRowID, uu.wCName AS wAuthCName, ISNULL(iouBH.wHasIOUBonusHold, '') AS wHasIOUBonusHold, 
                              mc.wIDNo, iou.wTotSetAmt * 0.0 AS wPenaltyAmount, iou.wPenaltyRtnAmount, iou.wPenaltyRtnRid
     FROM            dbo.eIOUTran AS iou LEFT OUTER JOIN
                              dbo.eIOUTran AS iouCS ON iou.wTranType IN ('SR', 'IR', 'CIR','PR') AND iouCS.wTranType IN ('SO', 'IO', 'CIO','PO') AND iou.wRefNo = iouCS.wRefNo INNER JOIN
                              dbo.mAgent AS a WITH (NOLOCK) ON iou.wAgentCodeIn = a.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mAgent AS ag WITH (NOLOCK) ON iou.wGuarantorCodeIn = ag.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mAgent AS aR WITH (NOLOCK) ON iou.wAgentCodeInRoll = aR.wAgentCodeIn LEFT OUTER JOIN
                              dbo.mUsr AS u WITH (NOLOCK) ON iou.wUpdBy = u.RowID LEFT OUTER JOIN
                              dbo.mUsr AS uu WITH (NOLOCK) ON iou.wAuthBy = uu.RowID LEFT OUTER JOIN
                              dbo.mCompany AS m WITH (NOLOCK) ON m.wCompNo = iou.wCompNo LEFT OUTER JOIN
                              cteIOUBonusHold AS iouBH ON iouBH.wIOURefNo = iou.wRefNo LEFT OUTER JOIN
                              dbo.mCustomer AS mc ON iou.wCustomerRid = mc.RowID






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
               Bottom = 135
               Right = 288
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "iouCS"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 267
               Right = 288
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "a"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ag"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 531
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "aR"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 663
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "u"
            Begin Extent = 
               Top = 666
               Left = 38
               Bottom = 795
               Right = 225
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "uu"
            Begin Extent = 
               Top = 666
               Left = 263
               Bottom = 795
               Right = 450
            End
            DisplayFlags = 280
            TopColumn = 0
      ', 'SCHEMA', N'eli', 'VIEW', N'vwIOUTran', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'   End
         Begin Table = "m"
            Begin Extent = 
               Top = 798
               Left = 38
               Bottom = 927
               Right = 235
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 894
               Left = 273
               Bottom = 1023
               Right = 454
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "iouBH"
            Begin Extent = 
               Top = 6
               Left = 326
               Bottom = 101
               Right = 523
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
      Begin ColumnWidths = 68
         Width = 284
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
', 'SCHEMA', N'eli', 'VIEW', N'vwIOUTran', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'eli', 'VIEW', N'vwIOUTran', NULL, NULL
GO
