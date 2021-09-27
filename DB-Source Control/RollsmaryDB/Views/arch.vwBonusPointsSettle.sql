SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBonusPointsSettle]
AS
SELECT
    ebps.RowID,
    ebps.wCompNo,
    ebps.wCageCodeIn,
    ebps.wBonusRID,
    ebps.wAmount,
    ebps.wSettleTranNo,
    ebps.wSettleInstantTranNo,
    ebps.wUpdBy,
    ebps.wUpdDt
FROM [RollsMary].[dbo].eBonusPointsSettle AS ebps
WHERE 1 = 0;








GO
