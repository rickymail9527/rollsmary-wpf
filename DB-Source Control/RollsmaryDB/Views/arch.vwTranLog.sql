SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTranLog]
AS
SELECT
	  tl.RowID,
      tl.wCurDateTime,
      tl.wCompNo,
      tl.wCageCodeIn,
      tl.wAgentCodeIn,
      tl.wRecRid,
      tl.wDataCode,
      tl.wLogDesc,
      tl.wOperation,
      tl.wStatus,
      tl.wRemark,
      tl.wUpdBy,
      tl.wUpdDt,
      tl.wAuthBy
FROM [RollsMary].[dbo].[eTranLog] AS tl
WHERE 1 = 0;









GO
