SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwPushMessage]
AS
SELECT
	  pm.RowID,
      pm.wMessageType,
      pm.wMessage,
      pm.wMessageParam,
      pm.wUpdDt
FROM [RollsMary].[dbo].[ePushMessage] AS pm
WHERE 1 = 0;









GO
