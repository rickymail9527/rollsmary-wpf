SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwPropsChipTran]
AS
SELECT
	  pct.RowID,
      pct.wCompNo,
      pct.wCageCodeIn,
      pct.wType,
      pct.wDate,
      pct.wCurDateTime,
      pct.wShift,
      pct.wTranType,
      pct.wChipCode,
      pct.wCurrCode,
      pct.wAmount,
      pct.wRemark,
      pct.wChipTranRid,
      pct.wRollTranRid,
      pct.wResponseStatus,
      pct.wUpdBy,
      pct.wUpdDt
FROM [RollsMary].[dbo].[ePropsChipTran] AS pct
WHERE 1 = 0;









GO
