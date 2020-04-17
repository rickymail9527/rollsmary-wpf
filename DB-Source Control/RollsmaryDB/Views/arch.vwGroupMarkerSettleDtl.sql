SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwGroupMarkerSettleDtl]
AS
SELECT
    egmsd.RowID,
    egmsd.wRefRID,
    egmsd.wCompNo,
    egmsd.wCageCodeIn,
    egmsd.wCurrCode,
    egmsd.wRolling,
    egmsd.wWinLoss,
    egmsd.wTips,
    egmsd.wSettleAmount,
    egmsd.wCompSettleAmt,
    egmsd.wGrpSettleAmt,
    egmsd.wExtGrpProfitRate
FROM [RollsMary].[dbo].eGroupMarkerSettleDtl AS egmsd
WHERE 1 = 0;








GO
