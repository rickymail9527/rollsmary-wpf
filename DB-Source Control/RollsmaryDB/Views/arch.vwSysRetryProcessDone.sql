SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwSysRetryProcessDone]
AS
SELECT
	  srpd.wCurDateTime,
      srpd.wType,
      srpd.wProcessName,
      srpd.wState,
      srpd.wTranNo,
      srpd.wRefNo,
      srpd.wQueryStr,
      srpd.wPostData,
      srpd.wResponse,
      srpd.wFailCnt,
      srpd.wStatus,
      srpd.wUpdDt
FROM [RollsMary].[dbo].[eSysRetryProcessDone] AS srpd
WHERE 1 = 0;









GO
