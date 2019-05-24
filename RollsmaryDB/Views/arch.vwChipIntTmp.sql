SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwChipIntTmp]
AS
SELECT
    ecit.RowID,
    ecit.wYear,
    ecit.wMonth,
    ecit.wUpdateDate,
    ecit.wAgentCodeIn,
    ecit.wInterest,
    ecit.wNormInterst,
    ecit.wCurrCode,
    ecit.wFxRate,
    ecit.wUserLineGrp,
    ecit.wIsDividend,
    ecit.wLocationGrp,
    ecit.wBatch
FROM [RollsMary].[dbo].eChipIntTmp AS ecit
WHERE 1 = 0;








GO
