SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTelebetTran]
AS
SELECT
	  tt.RowID,
      tt.wCompNo,
      tt.wCageCodeIn,
      tt.wDate,
      tt.wShift,
      tt.wCurDateTime,
      tt.wAgentCodeIn,
      tt.wCustomerRid,
      tt.wTelbTranVer,
      tt.wSessionID,
      tt.wRollTranRid,
      tt.wCurrCode,
      tt.wChipCode,
      tt.wTotRollingAmt,
      tt.wTotWinLoss,
      tt.wStatus,
      tt.wSysStage,
      tt.wUpdBy,
      tt.wUpdDt,
      tt.wRatio
FROM [RollsMary].[dbo].[eTelebetTran] AS tt
WHERE 1 = 0;









GO
