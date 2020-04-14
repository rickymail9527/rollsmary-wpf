SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTelebetFundTran]
AS
SELECT
	  tft.RowID,
      tft.wType,
      tft.wActionType,
      tft.wCurDateTime,
      tft.wCustomerRid,
      tft.wCurrCode,
      tft.wAmount,
      tft.wTotSetAmt,
      tft.wCompanyCode,
      tft.wSessionID,
      tft.wTranNo,
      tft.wRemark,
      tft.wUpdDt,
      tft.wTelbBPlayRatio,
      tft.wRollingAmt
FROM [RollsMary].[dbo].[eTelebetFundTran] AS tft
WHERE 1 = 0;









GO
