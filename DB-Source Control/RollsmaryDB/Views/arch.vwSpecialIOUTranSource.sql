SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSpecialIOUTranSource]
AS
SELECT
	  sits.RowID,
      sits.wCompNo,
      sits.wAgentCodeIn,
      sits.wCageCodeIn,
      sits.wCounter,
      sits.wOrgDate,
      sits.wDate,
      sits.wPeriodCodeIn,
      sits.wShift,
      sits.wCurDateTime,
      sits.wCheckOutDateTime,
      sits.wLastSettleDate,
      sits.wTranType,
      sits.wIOUType,
      sits.wReturnType,
      sits.wIOUSource,
      sits.wRefNo,
      sits.wRefRID,
      sits.wCurrCode,
      sits.wRateType,
      sits.wFxRate,
      sits.wAmount,
      sits.wAmountHKD,
      sits.wTotSetAmt,
      sits.wTotSetAmtHKD,
      sits.wMaxIOUHoldAmt,
      sits.wStatus,
      sits.wIsVoid,
      sits.wIOUContractNo,
      sits.wIOUContractNoAgentCodeIn,
      sits.wCreditAgentCodeIn,
      sits.wCashIOUContractNo,
      sits.wGuid,
      sits.wUpdBy,
      sits.wUpdDt,
      sits.wAuthBy
FROM [RollsMary].[dbo].[eSpecialIOUTranSource] AS sits
WHERE 1 = 0;









GO
