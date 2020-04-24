SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwExpTranSettle]
AS
SELECT
    eets.RowID,
    eets.wCompNo,
    eets.wCageCodeIn,
    eets.wExpRID,
    eets.wSettleRID,
    eets.wAmount,
    eets.wType,
    eets.wUpdBy,
    eets.wUpdDt
FROM [RollsMary].[dbo].eExpTranSettle AS eets
WHERE 1 = 0;








GO
