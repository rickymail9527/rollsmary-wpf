SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwTripSMSTrace]
AS
SELECT
	  tst.RowID,
      tst.wTripRid,
      tst.wTripDtlRid,
      tst.wInfoType,
      tst.wPriority,
      tst.wIsNew,
      tst.wMsg,
      tst.wUpdDt,
      tst.wUpdBy
FROM [RollsMary].[dbo].[eTripSMSTrace] AS tst
WHERE 1 = 0;









GO
