SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwTableDtl]
AS
(SELECT        'BOOK' AS wType, t .wRoomCName, t .wTableCName, tt.RowID, tt.wCompNo, tt.wCustName, tt.wBookDateTime, tt.wTableCodeIn, tt.wStatus, tt.wRemark, tt.wCurrCode, 
                         tt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, tt.wCurDateTime, tt.wUpdBy, tt.wUpdDt, a.wLineGrp, a.wViewGrp
FROM            eTableTran tt LEFT JOIN
                         mTable t ON tt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
                         mAgent a ON tt.wAgentCodeIn = a.wAgentCodeIn
WHERE        tt.wStatus = 'O')
UNION
(SELECT        'WINLOSS' AS wType, t .wRoomCName, t .wTableCName, cwt.RowID, rt.wCompNo, ISNULL(mc.wCustCName, '') AS wCustName, cwt.wStartTime, cwt.wTableCodeIn, '', 
                          '', cwt.wCurrCode, cwt.wFxRate, a.wAgentCodeIn, a.wAgentCode, a.wCName AS wAgentCName, a.wAgentCode_Display, NULL, cwt.wUpdBy, cwt.wUpdDt, a.wLineGrp, a.wViewGrp
 FROM            eCustWinLossTran cwt LEFT JOIN
                          mTable t ON cwt.wTableCodeIn = t .wTableCodeIn LEFT JOIN
                          eRollTran rt ON cwt.wRollTranNo = rt.wTranNo LEFT JOIN
                          mAgent a ON rt.wAgentCodeIn = a.wAgentCodeIn LEFT JOIN
                          mCustomer mc ON cwt.wCustomerRid = mc.RowID
 WHERE        cwt.wTableCodeIn IS NOT NULL AND cwt.wStatus = 'O' AND ISNULL(rt.wShowType,'') IN ('','BX','E'))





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
', 'SCHEMA', N'dbo', 'VIEW', N'vwTableDtl', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=1
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwTableDtl', NULL, NULL
GO
