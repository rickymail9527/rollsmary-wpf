SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO







CREATE VIEW [dbo].[vwCustomer]
AS
SELECT mc.RowID,
	mc.wCompNo,
	mc.wCageCodeIn,
	ma.wAgentCode,
	mc.wAgentCodeIn,
	ma.wCName AS wAgentCName,
	ma.wEName AS wAgentEName,
	mc.wCustCName,
	mc.wCustEName,
	mc.wIDNo,
	mc.wNickName,
	mc.wFeatureRemark,
	mc.wAddress,
	mc.wOccupation,
	mc.wPost,
	mc.wSex,
	mc.wBirthDate,
	mc.wBirthNationality,
	mc.wIDType,
	mc.wIDNationality,
	CASE WHEN (mcp.wIDCopy IS NULL OR  mcp.wIDCopy = '') THEN 'N' ELSE 'Y' END AS wHavephoto,
	mu.wCName,
	mc.wStatus,
	mc.wLikeRemark,
	mc.wUpdBy,
	mc.wUpdDt,
	ma.wLineGrp,
	ma.wViewGrp,
	ma.wAgentCode_Display,
	ma.wAgentCode_Old,
	ma.wAgentCode_Src,
	mcp.wIDCopy,
	mc.wGroup,
	mc.wImportRid,
	mc.wTelbCurrCode,
	wTelbWrittenLang,
	mc.wIsTelbet,
	mc.wTelbCustomerID,
	mc.wTelbPw,
	mc.wTelbSMS,
	mc.wTelbCreditType,
	mc.wTelbCredit,
	mc.wTelbExpireDate,
	'N' AS wIsSetCustomerID,
	'N' AS wIsSetPassword,
	'N' AS wIsSetShadowPw,
	a.wTelBChip,
	mc.wTelbBPlayRatio,
	mc.wTelbCustomerNumID,
	mc.wTelbShadowLoginID,
	mc.wTelbShadowLoginPw,
	mc.wTelbCreditType as wTelbCashType,
	mc.wTelbNotifyAgent,
	mc.wGameOpUserId,
	mc.wIsSysTelbPw
FROM dbo.mCustomer AS mc
LEFT JOIN (
	SELECT mcb.wCustomerRID,
		SUM(mcb.wTelBChip) AS wTelBChip
	FROM dbo.mCustomerBal mcb
	WHERE mcb.wCurrCode = 'CNY'
	GROUP BY mcb.wCustomerRID
	) a
	ON mc.RowID = a.wCustomerRID
LEFT OUTER JOIN dbo.mCustomerPhoto AS mcp
	ON mc.RowID = mcp.wRefRid
LEFT OUTER JOIN dbo.mAgent AS ma
	ON mc.wAgentCodeIn = ma.wAgentCodeIn
LEFT OUTER JOIN dbo.mUsr AS mu
	ON mc.wUpdBy = mu.RowID






GO
EXEC sp_addextendedproperty N'MS_DiagramPane1', N'[0E232FF0-B466-11cf-A24F-00AA00A3EFFF, 1.00]
Begin DesignProperties = 
   Begin PaneConfigurations = 
      Begin PaneConfiguration = 0
         NumPanes = 4
         Configuration = "(H (1[45] 4[15] 2[20] 3) )"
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
         Begin Table = "mc"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 114
               Right = 200
            End
            DisplayFlags = 280
            TopColumn = 22
         End
         Begin Table = "mcp"
            Begin Extent = 
               Top = 6
               Left = 238
               Bottom = 114
               Right = 389
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ma"
            Begin Extent = 
               Top = 114
               Left = 38
               Bottom = 222
               Right = 226
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mu"
            Begin Extent = 
               Top = 114
               Left = 264
               Bottom = 222
               Right = 431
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
      Begin ColumnWidths = 10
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
      End
   End
   Begin CriteriaPane = 
      Begin ColumnWidths = 11
         Column = 3615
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
      E', 'SCHEMA', N'dbo', 'VIEW', N'vwCustomer', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'nd
   End
End
', 'SCHEMA', N'dbo', 'VIEW', N'vwCustomer', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwCustomer', NULL, NULL
GO
