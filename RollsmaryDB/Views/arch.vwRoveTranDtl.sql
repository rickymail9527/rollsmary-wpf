SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRoveTranDtl]
AS
SELECT
	  rtd.RowID,
      rtd.wCompNo,
      rtd.wDate,
      rtd.wAgentCodeIn,
      rtd.wTranNo,
      rtd.wTranType,
      rtd.wTenderType,
      rtd.wAmountHKD,
      rtd.wCurrCode,
      rtd.wFxRate,
      rtd.wAmount,
      rtd.wCountry,
      rtd.wBankConc,
      rtd.wTicketRefNo,
      rtd.wRelName,
      rtd.wXBR,
      rtd.wRefTable,
      rtd.wRefRIDs,
      rtd.wCurDateTime,
      rtd.wUpdBy,
      rtd.wUpdDt,
      rtd.wAuthBy,
      rtd.wIsVoid,
      rtd.wRemark
FROM [RollsMary].[dbo].[eRoveTranDtl] AS rtd
WHERE 1 = 0;









GO
