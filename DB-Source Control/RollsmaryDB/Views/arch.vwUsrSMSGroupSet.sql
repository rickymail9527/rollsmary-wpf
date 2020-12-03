SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO











CREATE VIEW [arch].[vwUsrSMSGroupSet]
AS
SELECT
	  usgs.RowID,
      usgs.wSMSGrp,
      usgs.wAgentCodeIn,
      usgs.wCustomerRid,
      usgs.wOutputType,
      usgs.wStatus,
	  usgs.wUpdBy,
	  usgs.wUpdDt
FROM [RollsMary].[dbo].[eUsrSMSGroupSet] AS usgs
WHERE 1 = 0;










GO
