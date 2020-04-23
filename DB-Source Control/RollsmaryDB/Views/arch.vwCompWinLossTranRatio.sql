SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCompWinLossTranRatio]
AS
SELECT
    ecwltr.RowID,
    ecwltr.wType,
    ecwltr.wCode,
    ecwltr.wRatio,
    ecwltr.wYearMth,
    ecwltr.wStatus,
    ecwltr.wUpdBy,
    ecwltr.wUpdDt
FROM [RollsMary].[dbo].eCompWinLossTranRatio AS ecwltr
WHERE 1 = 0;








GO
