SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwOperateCompCredit]
AS
SELECT
	  occ.RowID,
      occ.wOperateCompRID,
      occ.wPeriodCodeIn,
      occ.wDate,
      occ.wCurDateTime,
      occ.wCredit,
      occ.wCreditBal,
      occ.wStatus,
      occ.wCurrCode,
      occ.wFxRate,
      occ.wCreditHKD,
      occ.wCreditBalHKD,
      occ.wUpdBy,
      occ.wUpdDt,
      occ.wRemark,
      occ.wOperateTranRID
FROM [RollsMary].[dbo].[eOperateCompCredit] AS occ
WHERE 1 = 0;









GO
