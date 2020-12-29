SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwGroupMarkerSettle]
AS
SELECT
    egms.RowID,
    egms.wCurDateTime,
    egms.wYearMth,
    egms.wLocationGrp,
    egms.wAgentCodeIn,
    egms.wCurrCode,
    egms.wRolling,
    egms.wWinLoss,
    egms.wTips,
    egms.wSettleAmount,
    egms.wCompSettleAmt,
    egms.wGrpSettleAmt,
    egms.wStatus,
    egms.wGuid,
    egms.wRollBackGuid,
    egms.wUpdBy,
    egms.wUpdDt,
    egms.wAuthBy
FROM [RollsMary].[dbo].eGroupMarkerSettle AS egms
WHERE 1 = 0;








GO
