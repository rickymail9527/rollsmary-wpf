CREATE VIEW [dbo].[vwRemittanceTran]
AS
SELECT   remit.RowID, remit.wCompNo, c.wCName AS wCompCName, remit.wCageCodeIn, remit.wCurDateTime, remit.wDate, 
                remit.wShift, remit.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wEName AS wAgentEName, 
                a.wAgentCode_Display,remit.wTranType, remit.wFromCurrCode, 
                fmCurr.wCName AS wFromCurrCName, fmCurr.wEName AS wFromCurrEName, remit.wAmount, remit.wFromFxRate, 
                remit.wFromFxRateDiv, remit.wToCurrCode, toCurr.wCName AS wToCurrCName, toCurr.wEName AS wToCurrEName, 
                remit.wHandlingRate, remit.wHandlingAmt, remit.wTrasferredAmt, remit.wSysRemark, remit.wPeriodCodeIn, 
                remit.wUpdBy, remit.wUpdDt, remit.wInputDate, u.wCName AS wUpdByCName, ISNULL(store.wTitle, '') AS wStore, 
                ISNULL(loc.wTitle, '') AS wLocation, remit.wRemark
FROM      dbo.eRemittanceTran AS remit INNER JOIN
                dbo.mAgent AS a ON remit.wAgentCodeIn = a.wAgentCodeIn INNER JOIN
                dbo.mCompany AS c ON remit.wCompNo = c.wCompNo LEFT OUTER JOIN
                dbo.mUsr AS u ON remit.wUpdBy = u.RowID INNER JOIN
                dbo.mCurrency AS fmCurr ON remit.wFromCurrCode = fmCurr.wCurrCode INNER JOIN
                dbo.mCurrency AS toCurr ON remit.wToCurrCode = toCurr.wCurrCode LEFT OUTER JOIN
                dbo.mLookUp AS store ON store.wCode = remit.wStore AND store.wType = 'REMIT_STORE' LEFT OUTER JOIN
                dbo.mLookUp AS loc ON loc.wCode = remit.wLocation AND loc.wType = 'REMIT_LOC'
WHERE   (remit.wIsVoid = 'N')
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRemittanceTran';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'0
         End
         Begin Table = "loc"
            Begin Extent = 
               Top = 402
               Left = 246
               Bottom = 531
               Right = 416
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
', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRemittanceTran';




GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[44] 4[8] 2[42] 3) )"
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
         Begin Table = "remit"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 218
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
            TopColumn = 50
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 6
               Left = 256
               Bottom = 135
               Right = 453
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "u"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 248
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "fmCurr"
            Begin Extent = 
               Top = 138
               Left = 307
               Bottom = 267
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "toCurr"
            Begin Extent = 
               Top = 270
               Left = 286
               Bottom = 399
               Right = 456
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "store"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 531
               Right = 208
            End
            DisplayFlags = 280
            TopColumn = ', @level0type = N'SCHEMA', @level0name = N'dbo', @level1type = N'VIEW', @level1name = N'vwRemittanceTran';



