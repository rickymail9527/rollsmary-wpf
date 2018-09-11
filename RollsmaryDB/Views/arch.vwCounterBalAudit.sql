SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCounterBalAudit]
AS
SELECT
    ecba.RowID,
    ecba.wCompNo,
    ecba.wCageCodeIn,
    ecba.wDate,
    ecba.wShift,
    ecba.wLineGrp,
    ecba.wCashAmt,
    ecba.wCashChipAmt,
    ecba.wNNChipAmt,
    ecba.wNNChipForeignAmt,
    ecba.wPromissoryNoteAmt,
    ecba.wBalToBeSettledAmt,
    ecba.wUpdBy,
    ecba.wUpdDt,
    ecba.wType,
    ecba.wCurrCode,
    ecba.wFxRate
FROM [RollsMary].[dbo].eCounterBalAudit AS ecba
WHERE 1 = 0;








GO
