SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwPlaceNotifyTran]
AS
SELECT
	  pnt.RowID,
      pnt.wRollTranRID,
      pnt.wCompNo,
      pnt.wType,
      pnt.wAgentCodeIn,
      pnt.wDescrption,
      pnt.wAmount,
      pnt.wCurDateTime,
      pnt.wCreateBy,
      pnt.wUpdDt,
      pnt.wConfirmBy,
      pnt.wConfirmDt
FROM [RollsMary].[dbo].[ePlaceNotifyTran] AS pnt
WHERE 1 = 0;









GO
