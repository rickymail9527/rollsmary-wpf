SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCustWinLossStaff]
AS
SELECT
    ecwls.RowID,
    ecwls.wCustWinLossTranRID,
    ecwls.wOperateTranDtlRID,
    ecwls.wFollowBy,
    ecwls.wStartDt,
    ecwls.wEndDt,
    ecwls.wStatus,
    ecwls.wUpdDt,
    ecwls.wAuthBy,
    ecwls.wRemark
FROM [RollsMary].[dbo].eCustWinLossStaff AS ecwls
WHERE 1 = 0;








GO
