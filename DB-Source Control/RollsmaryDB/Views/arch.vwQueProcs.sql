SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwQueProcs]
AS
SELECT
	  qp.RowID,
      qp.wCompNo,
      qp.wProcsType,
      qp.wSpName,
      qp.wSpParam,
      qp.wStatus,
      qp.wCrtDt,
      qp.wCrtBy,
      qp.wUpdDt,
      qp.wUpdBy,
      qp.wResponse,
      qp.wPriority
FROM [RollsMary].[dbo].[eQueProcs] AS qp
WHERE 1 = 0;









GO
