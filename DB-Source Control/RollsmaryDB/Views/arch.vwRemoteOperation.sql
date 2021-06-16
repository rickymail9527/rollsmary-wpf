SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRemoteOperation]
AS
SELECT
	  ro.RowID,
      ro.wRequestID,
      ro.wType,
      ro.wAgentCodeIn,
      ro.wCompNo,
      ro.wData,
      ro.wStatus,
      ro.wRequestUpdBy,
      ro.wRequestDt,
      ro.wUpdBy,
      ro.wUpdDt,
      ro.wRefRID
FROM [RollsMary].[dbo].[eRemoteOperation] AS ro
WHERE 1 = 0;









GO
