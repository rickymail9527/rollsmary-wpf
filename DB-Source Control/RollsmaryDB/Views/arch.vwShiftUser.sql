SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwShiftUser]
AS
SELECT
	  su.RowID,
      su.wCompNo,
      su.wDeptCode,
      su.wCageCodeIn,
      su.wLineGrp,
      su.wDutyCompNo,
      su.wDutyCageCodeIn,
      su.wDate,
      su.wShift,
      su.wUserRID,
      su.wStartDt,
      su.wEndDt,
      su.wUpdBy,
      su.wUpdDt,
      su.wGuid,
      su.wType,
      su.wOperateLocationGrp
FROM [RollsMary].[dbo].[eShiftUser] AS su
WHERE 1 = 0;









GO
