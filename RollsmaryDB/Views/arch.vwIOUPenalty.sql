SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUPenalty]
AS
SELECT
    eip.RowID,
    eip.wCompNo,
    eip.wCageCodeIn,
    eip.wDate,
    eip.wShift,
    eip.wCurDateTime,
    eip.wPeriodCodeIn,
    eip.wTranNo,
    eip.wAgentCodeIn,
    eip.wInAmt,
    eip.wOutAmt,
    eip.wSettleTranNo,
    eip.wTotSettleAmt,
    eip.wItemType,
    eip.wRemark,
    eip.wUpdBy,
    eip.wUpdDt,
    eip.wRefNo,
    eip.wIOURid,
    eip.wCreateDate,
    eip.wAmount,
    eip.wCreditDays,
    eip.wPenaltyStartDate,
    eip.wBFRemain,
    eip.wRtnAmt,
    eip.wRtnDate,
    eip.wPenaltyDays,
    eip.wPenaltyRate,
    eip.wCurPenalty,
    eip.wRemainAmt,
    eip.wDisable_Permanent,
    eip.wDisable_Current,
    eip.wStatus,
    eip.wActionType,
    eip.wLastSettleDate,
    eip.wPenaltyRID,
    eip.wSystem,
    eip.wYearMth,
    eip.wLastGenDate,
    eip.wSettleInstantTranNo,
    eip.wMType,
    eip.wSettleType,
    eip.wCurrCode,
    eip.wFxRate,
    eip.wInAmtHKD,
    eip.wOutAmtHKD,
    eip.wTotSettleAmtHKD,
    eip.wAmountHKD,
    eip.wBFRemainHKD,
    eip.wRtnAmtHKD,
    eip.wCurPenaltyHKD,
    eip.wRemainAmtHKD,
    eip.wGuid,
    eip.wDisable_Penalty
FROM [RollsMary].[dbo].eIOUPenalty AS eip
WHERE 1 = 0;








GO
