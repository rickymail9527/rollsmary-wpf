SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwRemittanceTran]
AS
SELECT
	  rt.RowID,
      rt.wRefNo,
      rt.wCompNo,
      rt.wCageCodeIn,
      rt.wCurDateTime,
      rt.wDate,
      rt.wShift,
      rt.wAgentCodeIn,
      rt.wTranType,
      rt.wFromCurrCode,
      rt.wAmount,
      rt.wFromFxRate,
      rt.wFromFxRateDiv,
      rt.wToCurrCode,
      rt.wHandlingRate,
      rt.wHandlingAmt,
      rt.wTrasferredAmt,
      rt.wSysRemark,
      rt.wPeriodCodeIn,
      rt.wUpdBy,
      rt.wUpdDt,
      rt.wInputDate,
      rt.wLocation,
      rt.wStore,
      rt.wRemark,
      rt.wIsVoid,
      rt.wExchangeStatus,
      rt.wAuthBy,
      rt.wGuid,
	  rt.wMoneyChanger
FROM [RollsMary].[dbo].[eRemittanceTran] AS rt
WHERE 1 = 0;









GO
