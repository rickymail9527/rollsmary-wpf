SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCounterBal]
AS
SELECT
    ecb.RowID,
    ecb.wCompNo,
    ecb.wCageCodeIn,
    ecb.wTranNo,
    ecb.wDate,
    ecb.wCurDateTime,
    ecb.wShift,
    ecb.wCounter,
    ecb.wCompCapital,
    ecb.wCompCapital_Lend,
    ecb.wNNChip_Cur,
    ecb.wNNChip_Safes,
    ecb.wNNChip_BF,
    ecb.wNNChip_Buy,
    ecb.wCChip_Cur,
    ecb.wCChip_Safes,
    ecb.wCChip_BF,
    ecb.wCash,
    ecb.wCheque,
    ecb.wRolling_Cur,
    ecb.wIOU,
    ecb.wStoreChip_CC,
    ecb.wStoreChip_NN,
    ecb.wStoreChip_Lend,
    ecb.wRollingBalAmt,
    ecb.wCounterBalAmt,
    ecb.wLineGrp,
    ecb.wLastUpdateTime,
    ecb.wUpdBy,
    ecb.wUpdDt,
    ecb.wPeriodCodeIn,
    ecb.wCurrCode,
    ecb.wFxRate,
    ecb.wShowType,
    ecb.wChipCode,
    ecb.wCounterChipCode
FROM [RollsMary].[dbo].eCounterBal AS ecb
WHERE 1 = 0;








GO
