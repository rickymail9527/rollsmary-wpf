SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwUsrChipTran]
AS
SELECT
	  uct.RowID,
      uct.wCompNo,
      uct.wCageCodeIn,
      uct.wDate,
      uct.wCurDateTime,
      uct.wShift,
      uct.wOrgDate,
      uct.wCounter,
      uct.wTranType,
      uct.wUsrRid,
      uct.wAgentCodeIn,
      uct.wDepositor,
      uct.wCashChip,
      uct.wType,
      uct.wSysRemark,
      uct.wRemark,
      uct.wStatus,
      uct.wTotSetAmt_Cash,
      uct.wPeriodCodeIn,
      uct.wGuid,
      uct.wUpdBy,
      uct.wUpdDt,
      uct.wGrpTotAmt_Cash,
      uct.wAuthBy,
      uct.wCurrCode,
      uct.wFxRate,
      uct.wLocGrpTotAmt_Cash,
      uct.wLineGrp,
      uct.wActualAmount
FROM [RollsMary].[dbo].[eUsrChipTran] AS uct
WHERE 1 = 0;









GO
