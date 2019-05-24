SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUPenaltyDtl]
AS
SELECT
    eipd.RowID,
    eipd.wPenaltyRID,
    eipd.wYearMth,
    eipd.wDate,
    eipd.wIOURid,
    eipd.wBFRemain,
    eipd.wRtnAmt,
    eipd.wRtnDate,
    eipd.wPenaltyDays,
    eipd.wPenaltyRate,
    eipd.wCurPenalty,
    eipd.wRemainAmt,
    eipd.wStatus,
    eipd.wUpdBy,
    eipd.wUpdDt,
    eipd.wType,
    eipd.wMType,
    eipd.wCurrCode,
    eipd.wFxRate,
    eipd.wBFRemainHKD,
    eipd.wRtnAmtHKD,
    eipd.wCurPenaltyHKD,
    eipd.wRemainAmtHKD,
    eipd.wCurPenaltyRtn
FROM [RollsMary].[dbo].eIOUPenaltyDtl AS eipd
WHERE 1 = 0;








GO
