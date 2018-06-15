SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwRollTranGunnerDtl]
AS
SELECT
	  rtgd.RowID,
      rtgd.wTranNo,
      rtgd.wGunnerID,
      rtgd.wRolling,
      rtgd.wUpdBy,
      rtgd.wUpdDt,
      rtgd.wStatus
FROM [RollsMary].[dbo].[eRollTranGunnerDtl] AS rtgd
WHERE 1 = 0;









GO
