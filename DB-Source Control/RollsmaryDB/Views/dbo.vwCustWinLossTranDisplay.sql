SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO

CREATE VIEW [dbo].[vwCustWinLossTranDisplay]
AS
WITH cteAgentBal
AS (
   SELECT mab.wAgentCodeIn,
          mab.wCurrCode,
          SUM(mab.wStoreCashChip) AS wStoreCashChip,
          SUM(mab.wMthInterestAmt) AS wMthInterestAmt
   FROM dbo.mAgentBal AS mab
       INNER JOIN dbo.mCompany AS mc
           ON mab.wCompNo = mc.wCompNo
   GROUP BY mab.wAgentCodeIn,
            mab.wCurrCode)
SELECT cwt.RowID,
       c.wLocation AS wCompLocation,
       c.wLocationGrp AS wCompLocationGrp,
       cwt.wCompNo,
       cwt.wCageCodeIn,
       cwt.wRollTranNo,
       cwt.wDate,
       ISNULL(mc.wCustCName, N'') AS wCustName,
       cwt.wCapitalAmt,
       cwt.wCapitalRemark,
       cwt.wLeaveRemark,
       cwt.wCustRemark,
       cwt.wLikeRemark,
       cwt.wStartTime,
       cwt.wEndTime,
       cwt.wWinLoss,
       cwt.wWinLoss * ISNULL(cwt.wFxRate, 1) AS wWinLossHKD,
       cwt.wTableCodeIn,
       cwt.wRealStartTime,
       cwt.wCurrCode,
       cwt.wFxRate,
       cwt.wOperateType,
       cwt.wPlayType,
       cwt.wRealEndTime,
       cwt.wStatus,
       cwt.wRemark,
       cwt.wUpdBy,
       cwt.wUpdDt,
       a.wAgentCodeIn,
       a.wAgentCode,
       a.wAgentCode_Old,
       rt.wCardCode,
       a.wLineGrp,
       a.wViewGrp,
       a.wCName AS wAgentCName,
       a.wEName AS wAgentEName,
       a.wCreateDate,
       a.wAccountType,
       a.wSort1,
       a.wSort2,
       a.wSort3,
       ISNULL(ab.wMthInterestAmt, 0) AS wMthInterestAmt,
       ISNULL(ct.wCapitalAmt, 0) AS wShareAmt,
       ISNULL(ab.wStoreCashChip, 0) AS wStoreCashChip,
       cwt.wCustomerRid,
       rt.wAgentStaffName,
       u.wCName AS wUpdByCName,
       c.wCName AS wCompCName,
       cwt.wRollingAmt,
       cwt.wBatchNo,
       a.wAgentCode_Display,
       d.wTableCName AS wTableName,
       d.wRoomCName,
       mc.wEliteCodeIn,
       rt.wIsOperateTran,
       otd.RowID AS wOperateTranDtlRID,
       otd.wStatusOperate AS wOpStatusOperate,
       otd.wStatusPlace AS wOpStatusPlace,
       otd.wAmount AS wOpAmount,
       otd.wRolling AS wOpRolling,
       otd.wWinLoss AS wOpWinLoss,
       cwt.wRouteUsrID,
       CASE
           WHEN ISNULL(rt.wTelbSessionID, -1) != -1 THEN
               CAST(rt.wTelbSessionID AS VARCHAR(35))
           ELSE
               cwt.wRouteSessionID
       END AS wRouteSessionID,
       rt.wRefNoBPlay,
       bpd.wSeqNo AS wBPlaySeqNo,
       bpa.wRatio AS wBPlayRatio,
       bp.wCapLimitAmt AS wBPlayCapLimitAmt,
       cwt.wAgentType,
       rt.wChipCode,
       cwt.wIsShareGame,
       cwt.wIsGambleTableUp,
       cwt.wGambleTableUpAmt,
       cwt.wPotentialSMS,
       cwt.wSMSRemark,
       cwt.wShowSMSRemark,
       mcg.wCName AS wCageCName
FROM dbo.eCustWinLossTran AS cwt
    LEFT OUTER JOIN dbo.eRollTran AS rt
        ON cwt.wRollTranNo = rt.wTranNo
    LEFT OUTER JOIN dbo.mAgent AS a
        ON rt.wAgentCodeIn = a.wAgentCodeIn
    LEFT OUTER JOIN
    (
        SELECT wAgentCodeIn,
               SUM(   CASE
                          WHEN wCurrCode = 'HKD' THEN
                              wCapitalAmt
                          ELSE
                              0
                      END
                  ) + SUM(   CASE
                                 WHEN wCurrCode <> 'HKD' THEN
                                     wForeignCapitalAmt * wFxRate
                                 ELSE
                                     0
                             END
                         ) AS wCapitalAmt
        FROM dbo.eCreditTran WITH (NOLOCK)
        WHERE (wStatus = 'O')
        GROUP BY wAgentCodeIn
    ) AS ct
        ON rt.wAgentCodeIn = ct.wAgentCodeIn
    LEFT OUTER JOIN dbo.mUsr AS u WITH (NOLOCK)
        ON u.RowID = cwt.wUpdBy
    LEFT OUTER JOIN dbo.mCompany AS c WITH (NOLOCK)
        ON c.wCompNo = cwt.wCompNo
    LEFT OUTER JOIN dbo.mCustomer AS mc
        ON cwt.wCustomerRid = mc.RowID
    LEFT OUTER JOIN dbo.mTable AS d WITH (NOLOCK)
        ON d.wTableCodeIn = cwt.wTableCodeIn
    LEFT OUTER JOIN cteAgentBal AS ab
        ON rt.wAgentCodeIn = ab.wAgentCodeIn
           AND rt.wCurrCode = ab.wCurrCode
    LEFT OUTER JOIN dbo.eOperateTranDtl AS otd
        ON otd.wRollTranNo = rt.wTranNo
    LEFT OUTER JOIN dbo.eRollTranDtlBPlay AS rbp
        ON rbp.wTranNo = rt.wTranNo
    LEFT OUTER JOIN dbo.eBPlayTranDtl AS bpd
        ON bpd.RowID = rbp.wBPlayTranDtlRID
    LEFT OUTER JOIN dbo.eBPlayTran AS bp
        ON bp.wRefNo = rt.wRefNoBPlay
    LEFT OUTER JOIN dbo.eBPlayTranAgent AS bpa
        ON bpa.wBPlayTranRID = bp.RowID
           AND bpa.wAgentCodeIn = bp.wAgentCodeIn
    LEFT OUTER JOIN dbo.mCage AS mcg WITH (NOLOCK)
        ON mcg.wCageCodeIn = cwt.wCageCodeIn;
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
         Begin Table = "cwt"
            Begin Extent = 
               Top = 6
               Left = 38
               Bottom = 135
               Right = 217
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rt"
            Begin Extent = 
               Top = 6
               Left = 255
               Bottom = 135
               Right = 463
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
               Top = 402
               Left = 38
               Bottom = 531
               Right = 225
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "c"
            Begin Extent = 
               Top = 402
               Left = 263
               Bottom = 531
               Right = 460
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mc"
            Begin Extent = 
               Top = 534
               Left = 38
               Bottom = 663
               Right = 219
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "d"
            Begin Extent = 
               Top = 138
               Left = 307
               Bottom = 267
               Right = 477
            End
            DisplayFlags = 280
            TopColumn = 0
         En', 'SCHEMA', N'dbo', 'VIEW', N'vwCustWinLossTranDisplay', NULL, NULL
GO
EXEC sp_addextendedproperty N'MS_DiagramPane2', N'd
         Begin Table = "ab"
            Begin Extent = 
               Top = 534
               Left = 257
               Bottom = 663
               Right = 439
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "otd"
            Begin Extent = 
               Top = 666
               Left = 38
               Bottom = 795
               Right = 271
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "rbp"
            Begin Extent = 
               Top = 798
               Left = 38
               Bottom = 937
               Right = 230
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "bpd"
            Begin Extent = 
               Top = 942
               Left = 38
               Bottom = 1081
               Right = 282
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "bp"
            Begin Extent = 
               Top = 1086
               Left = 38
               Bottom = 1225
               Right = 288
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "bpa"
            Begin Extent = 
               Top = 798
               Left = 268
               Bottom = 937
               Right = 462
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "ct"
            Begin Extent = 
               Top = 6
               Left = 501
               Bottom = 107
               Right = 675
            End
            DisplayFlags = 280
            TopColumn = 0
         End
         Begin Table = "mcg"
            Begin Extent = 
               Top = 6
               Left = 713
               Bottom = 145
               Right = 896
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
', 'SCHEMA', N'dbo', 'VIEW', N'vwCustWinLossTranDisplay', NULL, NULL
GO
DECLARE @xp int
SELECT @xp=2
EXEC sp_addextendedproperty N'MS_DiagramPaneCount', @xp, 'SCHEMA', N'dbo', 'VIEW', N'vwCustWinLossTranDisplay', NULL, NULL
GO
