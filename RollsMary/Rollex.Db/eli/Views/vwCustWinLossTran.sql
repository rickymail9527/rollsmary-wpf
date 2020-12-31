/*WHERE a.RowID IN (SELECT MAX(RowID) FROM eCustWinLossTran GROUP BY wRollTranNo,wCustName)
WITH WLSum AS (SELECT        MAX(RowID) AS RowId
                                        FROM            dbo.eCustWinLossTran*/
CREATE VIEW eli.vwCustWinLossTran
AS
SELECT        a.RowID, b.wCompNo, e.wCName + e.wEName AS wCompName, d.wTableCName + d.wTableEName AS wTableName, a.wDate, ISNULL(mc.wCustCName, '') 
                         AS wCustName, a.wCapitalRemark, a.wLeaveRemark, a.wLikeRemark, a.wStartTime, a.wRealStartTime AS wCheckInTime, a.wRealEndTime AS wCheckOutTime, 
                         ISNULL(a.wEndTime, GETDATE()) AS wEndTime, c.wAgentCode, b.wAgentCodeIn, c.wCName + c.wEName AS wName, a.wWinLoss, a.wStatus, a.wRemark, 
                         DATEDIFF(HOUR, ISNULL(a.wRealStartTime, a.wStartTime), ISNULL(a.wEndTime, GETDATE())) AS wGamePlayed, c.wLineGrp, c.wCName AS wAgentName, 
                         c.wEName AS wAgentEName, a.wRollingAmt, a.wCapitalAmt, mc.wEliteCodeIn, a.wCustomerRid
FROM            dbo.eCustWinLossTran AS a INNER JOIN
                         dbo.eRollTran AS b ON a.wRollTranNo = b.wTranNo AND ISNULL(b.wShowType, N'') IN ('', 'BX') LEFT OUTER JOIN
                         dbo.mAgent AS c ON b.wAgentCodeIn = c.wAgentCodeIn LEFT OUTER JOIN
                         dbo.mTable AS d ON a.wTableCodeIn = d.wTableCodeIn LEFT OUTER JOIN
                         dbo.mCompany AS e ON b.wCompNo = e.wCompNo LEFT OUTER JOIN
                         dbo.mCustomer AS mc ON a.wCustomerRid = mc.RowID
GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPaneCount', @value = 2, @level0type = N'SCHEMA', @level0name = N'eli', @level1type = N'VIEW', @level1name = N'vwCustWinLossTran';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane2', @value = N'        Output = 720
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
', @level0type = N'SCHEMA', @level0name = N'eli', @level1type = N'VIEW', @level1name = N'vwCustWinLossTran';


GO
EXECUTE sp_addextendedproperty @name = N'MS_DiagramPane1', @value = N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[21] 4[29] 2[37] 3) )"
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
               Right = 213
            End
            DisplayFlags = 280
            TopColumn = 18
         End
         Begin Table = "b"
            Begin Extent = 
               Top = 84
               Left = 251
               Bottom = 213
               Right = 437
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 267
               Right = 247
            End
            DisplayFlags = 280
            TopColumn = 10
         End
         Begin Table = "d"
            Begin Extent = 
               Top = 216
               Left = 285
               Bottom = 345
               Right = 455
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "e"
            Begin Extent = 
               Top = 270
               Left = 38
               Bottom = 399
               Right = 222
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 531
               Right = 215
            End
            DisplayFlags = 280
            TopColumn = 12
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
         Column = 3120
         Alias = 2175
         Table = 1170
 ', @level0type = N'SCHEMA', @level0name = N'eli', @level1type = N'VIEW', @level1name = N'vwCustWinLossTran';

