SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUBonus]
AS
SELECT
    eib.RowID,
    eib.wRollTranNo,
    eib.wDiffAmt,
    eib.wHoldAgentCodeIn,
    eib.wHoldDatetime,
    eib.wCompleteDatetime,
    eib.wCompleteYear,
    eib.wCompleteMonth,
    eib.wStatus,
    eib.wPartialPercentage,
    eib.wShareRolling,
    eib.wIOURolling,
    eib.wCIOURolling,
    eib.wUpdBy,
    eib.wUpdDt,
    eib.wCurrCode,
    eib.wFxRate,
    eib.wMIOURolling
FROM [RollsMary].[dbo].eIOUBonus AS eib
WHERE 1 = 0;








GO
