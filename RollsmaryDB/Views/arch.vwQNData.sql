SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwQNData]
AS
SELECT
	  qnd.RowID,
      qnd.wCompNo,
      qnd.wUsrId,
      qnd.wMachineName,
      qnd.wPushData,
      qnd.wUpdDt
FROM [RollsMary].[dbo].[eQNData] AS qnd
WHERE 1 = 0;









GO
