SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTripSMSTraceLog]
AS
SELECT
	  tstl.RowID,
      tstl.wTripRid,
      tstl.wTripDtlRid,
      tstl.wInfoType,
      tstl.wPriority,
      tstl.wIsNew,
      tstl.wMsg,
      tstl.wSMSRid
FROM [RollsMary].[dbo].[eTripSMSTraceLog] AS tstl
WHERE 1 = 0;









GO
