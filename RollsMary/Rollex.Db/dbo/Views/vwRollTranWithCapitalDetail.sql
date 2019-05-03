

CREATE VIEW [dbo].[vwRollTranWithCapitalDetail]
AS
SELECT        rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt, rt.wTelbSessionID,
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'C' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCash, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'S' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalShare, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'I' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalIOU, 
                         SUM(CASE WHEN rtdr.wRollTypeCode = 'CI' THEN rtdr.wRollInput ELSE 0 END) AS wCapitalCIOU
FROM            dbo.eRollTran AS rt LEFT OUTER JOIN
                         dbo.eRollTranDtl AS rtd ON rt.wTranNo = rtd.wTranNo LEFT OUTER JOIN
                         dbo.eRollTranDtlRatio AS rtdr ON rtd.RowID = rtdr.wReferRID
WHERE        (rtd.wSetType = 'KEY' OR
                         rtd.wSetType IS NULL)   OR
                         (rt.wRollCount = 0) 
GROUP BY rt.RowID, rt.wCompNo, rt.wCageCodeIn, rt.wTranNo, rt.wDate, rt.wShift, rt.wInDateTime, rt.wOutDateTime, rt.wCounter, rt.wRollCount, rt.wChipCode, rt.wAgentCodeIn, 
                         rt.wCurrCode, rt.wCardCode, rt.wRolling, rt.wCustWinLoss, rt.wStatus, rt.wStatus_Place, rt.wStatus_SMS, rt.wPeriodCodeIn, rt.wUpdBy, rt.wUpdDt,rt.wTelbSessionID
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 1, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTranWithCapitalDetail';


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
         Begin Table = "rt"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 262
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rtd"
            Begin Extent = 
               Top = 10
               Left = 367
               Bottom = 139
               Right = 586
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rtdr"
            Begin Extent = 
               Top = 151
               Left = 31
               Bottom = 280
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
      Begin ColumnWidths = 12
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRollTranWithCapitalDetail';

