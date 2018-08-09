SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwShiftAuth]
AS
SELECT
	  sa.RowID,
      sa.wCompNo,
      sa.wCageCodeIn,
      sa.wLineGrp,
      sa.wAuthCompNo,
      sa.wAuthCageCodeIn,
      sa.wDate,
      sa.wShift,
      sa.wUserRID,
      sa.wUpdBy,
      sa.wUpdDt
FROM [RollsMary].[dbo].[eShiftAuth] AS sa
WHERE 1 = 0;









GO
