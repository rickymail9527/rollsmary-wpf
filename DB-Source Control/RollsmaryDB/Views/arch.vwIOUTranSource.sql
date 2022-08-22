SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwIOUTranSource]
AS
SELECT
    eits.RowID,
    eits.wCompNo,
    eits.wAgentCodeIn,
    eits.wCageCodeIn,
    eits.wCounter,
    eits.wOrgDate,
    eits.wDate,
    eits.wPeriodCodeIn,
    eits.wShift,
    eits.wCurDateTime,
    eits.wCheckOutDateTime,
    eits.wLastSettleDate,
    eits.wTranType,
    eits.wIOUType,
    eits.wReturnType,
    eits.wIOUSource,
    eits.wRefNo,
    eits.wRefRID,
    eits.wCurrCode,
    eits.wRateType,
    eits.wFxRate,
    eits.wAmount,
    eits.wAmountHKD,
    eits.wTotSetAmt,
    eits.wTotSetAmtHKD,
    eits.wMaxIOUHoldAmt,
    eits.wStatus,
    eits.wIsVoid,
    eits.wIOUContractNo,
    eits.wIOUContractNoAgentCodeIn,
    eits.wCreditAgentCodeIn,
    eits.wCashIOUContractNo,
    eits.wGuid,
    eits.wUpdBy,
    eits.wUpdDt,
    eits.wAuthBy
FROM [RollsMary].[dbo].eIOUTranSource AS eits
WHERE 1 = 0;








GO
