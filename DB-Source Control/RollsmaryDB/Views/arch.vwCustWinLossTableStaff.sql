SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCustWinLossTableStaff]
AS
SELECT
    ecwlts.RowID,
    ecwlts.wTableRID,
    ecwlts.wFollowBy,
    ecwlts.wStartDt,
    ecwlts.wEndDt,
    ecwlts.wStatus,
    ecwlts.wUpdDt,
    ecwlts.wAuthBy,
    ecwlts.wRemark
FROM [RollsMary].[dbo].eCustWinLossTableStaff AS ecwlts
WHERE 1 = 0;








GO
