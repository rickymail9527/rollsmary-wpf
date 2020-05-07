SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTelebetPropsChipTran]
AS
SELECT
	  tpct.RowID,
      tpct.wCompNo,
      tpct.wCageCodeIn,
      tpct.wType,
      tpct.wDate,
      tpct.wCurDateTime,
      tpct.wShift,
      tpct.wChipCode,
      tpct.wCurrCode,
      tpct.wAmount,
      tpct.wRemark,
      tpct.wUpdBy,
      tpct.wUpdDt
FROM [RollsMary].[dbo].[eTelebetPropsChipTran] AS tpct
WHERE 1 = 0;









GO
