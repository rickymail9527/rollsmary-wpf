SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW [dbo].[vwAgent]
AS
SELECT        a.RowID, a.wCompNo, a.wCageCodeIn, a.wGroupNo, a.wAgentNo, a.wAgentCode_Old, a.wAgentCode_Src, 
                         '|' + a.wAgentCode_Src + '|' + a.wAgentCode_Old + '|' AS wAgentCode_SrcStr, a.wAgentCode_Display, a.wAgentCode, a.wSubCode, a.wAgentCodeIn, a.wCName, 
                         a.wEName, a.wNickName, a.wSex, a.wBirthDate, a.wAddress, a.wTel, a.wTelSMS, a.wTelSMS_Roll, a.wTelSMS_IOU, a.wIDType, a.wIDNo, a.wNationality, 
                         a.wProvince, a.wLang1, a.wLang2, a.wEmail, a.wRemark, a.wGroupRemark, a.wWebPassword, a.wAgentLevel, a.wUpLvlAgentCodeIn, a.wIntroducerCodeIn, 
                         a.wIntroducerCodeIn2, a.wIntroducerRemark, a.wAllLevelAgentCodeIn, a.wMemberCardNo, a.wAuComm, a.wAuStore, a.wAuIOU, a.wAuRoom, a.wAuTicket, a.wAuExp, 
                         a.wAuStoreBook, a.wAuOther, a.wAuOtherRemark, a.wRelateAgentCodeIn, a.wAccountType, a.wAccountType1, a.wCreateDate, a.wTerminateDate, a.wStatus, 
                         a.wCurAgentCodeIn, a.wCurAgentCode, a.wType, a.wLineGrp, a.wUpdBy, a.wUpdDt, a.wStoreLock, a.wStoreNegative, a.wSort1, a.wSort2, a.wSort3, a.wShareJoinDate, 
                         a.wIsShareGrp, a.wShareLevel, a.wTelSMS_Exp, a.wSmsSingleRoom, a.wTelOther, a.wIntroducerStaff, a.wCity, a.wAuthIdentity, a.wShareGrp, a.wCanBeElite, 
                         a.wIsInterestedInGoft, a.wIsBindingMobileSunApps, a.wIsNameCardProvided, a.wOverseasVIPExp, a.wOverseasVIPExpDtl, a.wSpokenLang, a.wSpokenOther, 
                         a.wWrittenLang, a.wContactMethod, a.wAgentType, a.wLevelType, a.wHoldStoreCashChip, a.wIVRPwd, a.wIsDirectCreditAcc, 
                         (CASE WHEN ISNULL(a.wAgentLevel - ISNULL(v.wAgentLevel, 2) + 2, 7) > 3 THEN 7 ELSE ISNULL(a.wAgentLevel - ISNULL(v.wAgentLevel, 2) + 2, 7) END) 
                         AS wSearchAgentLevel, ca.wCName AS wCageCName, co.wCName AS wCompCName, u.wCName AS wUpdByCName, u.wUsrId AS wUpdByUsrID, 
                         ca.wEName AS wCageEName, co.wEName AS wCompEName, uu.wCName AS wAuthByCName, uu.wUsrId AS wAuthByUsrId, mg.wCName AS wIntroducerCName, 
                         a.wIOUContractNo, a.wCashIOUContractNo, a.wAgentCreateAmt, a.wImportRid, a.wViewGrp, a.wExpireDatetime
FROM            dbo.mAgent AS a LEFT OUTER JOIN
                             (SELECT DISTINCT wAgentCodeIn, wAgentLevel, wShareLevel
                               FROM            dbo.mAgentLevel
                               WHERE        (wIsShareGrp = 'Y') AND (wExpireYearMth = '')) AS v ON v.wAgentCodeIn = a.wAgentCodeIn AND v.wShareLevel = a.wShareLevel LEFT OUTER JOIN
                         dbo.mCage AS ca WITH (NOLOCK) ON a.wCageCodeIn = ca.wCageCodeIn LEFT OUTER JOIN
                         dbo.mCompany AS co WITH (NOLOCK) ON a.wCompNo = co.wCompNo LEFT OUTER JOIN
                         dbo.mUsr AS u WITH (NOLOCK) ON a.wUpdBy = u.RowID LEFT OUTER JOIN
                         dbo.mUsr AS uu WITH (NOLOCK) ON a.wAuthBy = uu.RowID LEFT OUTER JOIN
                         dbo.mAgent AS mg WITH (NOLOCK) ON a.wIntroducerCodeIn = mg.wAgentCodeIn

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
         Begin Table = "a"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 152
         End
         Begin Table = "ca"
            Begin Extent = 
               Top = 138
               Left = 38
               Bottom = 267
               Right = 214
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "co"
            Begin Extent = 
               Top = 138
               Left = 252
               Bottom = 267
               Right = 449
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
         Begin Table = "mg"
            Begin Extent = 
               Top = 402
               Left = 38
               Bottom = 531
               Right = 269
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "v"
            Begin Extent = 
               Top = 6
               Left = 307
               Bottom = 118
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         ', 'SCHEMA', N'dbo', 'VIEW', N'vwAgent', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'End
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
', 'SCHEMA', N'dbo', 'VIEW', N'vwAgent', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwAgent', NULL, NULL
GO
