SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwAgentRelation]
AS
SELECT
    ear.RowID,
    ear.wCurDateTime,
    ear.wCompNo,
    ear.wCageCodeIn,
    ear.wAgentCodeIn,
    ear.wRelateAgentCodeIn,
    ear.wRelation,
    ear.wUpdBy,
    ear.wUpdDt,
    ear.wStatus
FROM [RollsMary].[dbo].eAgentRelation AS ear
WHERE 1 = 0;








GO
