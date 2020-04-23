SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwLevListSummary]
AS
SELECT
		ells.RowID,
		ells.wAgentCodeIn,
		ells.wLvlAgentCodeIn,
		ells.wType,
		ells.wLevel,
		ells.wIsShare,
		ells.wShareLevel,
		ells.wShareLevel_Grp,
		ells.wLvlShareLevel,
		ells.wGroupHasCapital,
		ells.wSHRGroup,
		ells.wAgentCodeIn_Grp,
		ells.wEffectYearMth,
		ells.wCrtBy,
		ells.wCrtDt,
		ells.wUpdBy,
		ells.wUpdDt
FROM [RollsMary].[dbo].eLevListSummary AS ells
WHERE 1 = 0;









GO
