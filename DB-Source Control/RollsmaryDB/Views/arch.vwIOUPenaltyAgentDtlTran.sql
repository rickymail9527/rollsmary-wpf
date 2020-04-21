SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUPenaltyAgentDtlTran]
AS
SELECT
    eipadt.RowID,
    eipadt.wPenaltyRID,
    eipadt.wPenaltyDtlRID,
    eipadt.wPenaltySettleRID,
    eipadt.wAgentCodeIn,
    eipadt.wCurDateTime,
    eipadt.wFreezeRate,
    eipadt.wCurrCode,
    eipadt.wFxRate,
    eipadt.wAmount,
    eipadt.wAmountHKD,
    eipadt.wType,
    eipadt.wStatus,
    eipadt.wTotSettleAmt,
    eipadt.wTotSettleAmtHKD,
    eipadt.wUpdBy,
    eipadt.wUpdDt,
    eipadt.wFreezeDtlRID
FROM [RollsMary].[dbo].eIOUPenaltyAgentDtlTran AS eipadt
WHERE 1 = 0;








GO
