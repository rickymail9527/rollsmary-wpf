SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCustWinLossDtl]
AS
SELECT
    ecwld.RowID,
    ecwld.wCustWinLossTranRID,
    ecwld.wTableCodeIn,
    ecwld.wSeatID,
    ecwld.wCapital,
    ecwld.wWinLoss,
    ecwld.wRolling,
    ecwld.wUpdBy,
    ecwld.wUpdDt
FROM [RollsMary].[dbo].eCustWinLossDtl AS ecwld
WHERE 1 = 0;








GO
