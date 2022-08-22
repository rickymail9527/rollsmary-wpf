SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSMSMessage]
AS
SELECT
	  sm.RowID,
      sm.wRefRowID,
      sm.wLang,
      sm.wMessage
FROM [RollsMary].[dbo].[eSMSMessage] AS sm
WHERE 1 = 0;









GO
