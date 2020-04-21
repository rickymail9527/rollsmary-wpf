SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwPushData]
AS
SELECT
	  pd.RowID,
      pd.wTarget,
      pd.wKey,
      pd.wValue,
      pd.wType,
      pd.wDetails,
      pd.wStatusCode,
      pd.wUpdDt
FROM [RollsMary].[dbo].[ePushData] AS pd
WHERE 1 = 0;









GO
