SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUPenaltySettle]
AS
SELECT
    eips.RowID,
    eips.wCompNo,
    eips.wCageCodeIn,
    eips.wPenaltyRID,
    eips.wSettleRID,
    eips.wCurrCode,
    eips.wFxRate,
    eips.wAmount,
    eips.wAmountHKD,
    eips.wType,
    eips.wUpdBy,
    eips.wUpdDt,
    eips.wSettleInstantTranNo,
    eips.wMType,
    eips.wAmountOrg
FROM [RollsMary].[dbo].eIOUPenaltySettle AS eips
WHERE 1 = 0;








GO
