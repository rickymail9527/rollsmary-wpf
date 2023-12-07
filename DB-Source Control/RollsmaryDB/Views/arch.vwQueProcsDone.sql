SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwQueProcsDone]
AS
SELECT
	  qpd.RowID,
      qpd.wCompNo,
      qpd.wProcsType,
      qpd.wSpName,
      qpd.wSpParam,
      qpd.wStatus,
      qpd.wCrtDt,
      qpd.wCrtBy,
      qpd.wUpdDt,
      qpd.wUpdBy,
      qpd.wOrigRowID,
      qpd.wResponse,
      qpd.wPriority
FROM [RollsMary].[dbo].[eQueProcsDone] AS qpd
WHERE 1 = 0;









GO
