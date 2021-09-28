SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlAssess]
AS
SELECT
    ecca.RowID,
    ecca.wCompNo,
    ecca.wCageCodeIn,
    ecca.wCurDateTime,
    ecca.wDate,
    ecca.wDept,
    ecca.wAgentCodeIn,
    ecca.wRefNo,
    ecca.wRemark,
    ecca.wUpdBy,
    ecca.wUpdDt,
    ecca.wStatus,
    ecca.wAssessors,
    ecca.wLocation
FROM [RollsMary].[dbo].eCreditControlAssess AS ecca
WHERE 1 = 0;








GO
