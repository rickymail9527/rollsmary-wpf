SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBFTranSettle]
AS
SELECT
    ebts.RowID,
    ebts.wCompNo,
    ebts.wCageCodeIn,
    ebts.wBFRID,
    ebts.wSettleRID,
    ebts.wAmount,
    ebts.wUpdBy,
    ebts.wUpdDt,
    ebts.wSettleInstantTranNo,
    ebts.wCurrCode,
    ebts.wFxRate,
    ebts.wAmountHKD,
    ebts.wGuid
FROM [RollsMary].[dbo].eBFTranSettle AS ebts
WHERE 1 = 0;








GO
