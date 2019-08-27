SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO










CREATE VIEW [arch].[vwTelRequest]
AS
SELECT
	  tr.RowID,
      tr.wKey,
      tr.wAgentCodeIn,
      tr.wType,
      tr.wTelExt_In,
      tr.wTelExt_Out,
      tr.wTelNo,
      tr.wHasIVR,
      tr.wDuration,
      tr.wStatus,
      tr.wCrtDt,
	  tr.wUpdBy,
      tr.wUpdDt
FROM [RollsMary].[dbo].[eTelRequest] AS tr
WHERE 1 = 0;










GO
