SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBFTran]
AS
SELECT
    ebt.RowID,
    ebt.wCompNo,
    ebt.wCageCodeIn,
    ebt.wPeriodCodeIn,
    ebt.wDate,
    ebt.wShift,
    ebt.wCurDateTime,
    ebt.wTranNo,
    ebt.wAgentCodeIn,
    ebt.wFrAgentCodeIn,
    ebt.wCurrCode,
    ebt.wInAmt,
    ebt.wOutAmt,
    ebt.wExpirePeriod,
    ebt.wActionType,
    ebt.wItemGrp,
    ebt.wRemark,
    ebt.wTotSetAmt,
    ebt.wLastSettleDate,
    ebt.wStatus,
    ebt.wUpdBy,
    ebt.wUpdDt,
    ebt.wSettleTranNo,
    ebt.wPeriodCodeIn_Process,
    ebt.wBFRID,
    ebt.wSettleInstantTranNo,
    ebt.wFxRate,
    ebt.wInAmtHKD,
    ebt.wOutAmtHKD,
    ebt.wTotSetAmtHKD,
    ebt.wExpGroup,
    ebt.wGuid,
    ebt.wPointType,
    ebt.wMonthlyInterestRID,
    ebt.wIsTransfer
FROM [RollsMary].[dbo].eBFTran AS ebt
WHERE 1 = 0;








GO
