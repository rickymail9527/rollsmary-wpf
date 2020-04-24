SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSysRetryProcess]
AS
SELECT
	  srp.RowID,
      srp.wCurDateTime,
      srp.wType,
      srp.wProcessName,
      srp.wState,
      srp.wTranNo,
      srp.wRefNo,
      srp.wQueryStr,
      srp.wPostData,
      srp.wResponse,
      srp.wFailCnt,
      srp.wStatus,
      srp.wUpdDt
FROM [RollsMary].[dbo].[eSysRetryProcess] AS srp
WHERE 1 = 0;









GO
