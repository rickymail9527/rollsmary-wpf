SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCreditControlPenaltyProblem]
AS
SELECT
    eccpp.RowID,
    eccpp.wCompNo,
    eccpp.wCageCodeIn,
    eccpp.wCurDateTime,
    eccpp.wDate,
    eccpp.wShift,
    eccpp.wPeriodCodeIn,
    eccpp.wAgentCodeIn,
    eccpp.wInputDate,
    eccpp.wPenaltyProblem,
    eccpp.wRemark,
    eccpp.wUpdBy,
    eccpp.wUpdDt
FROM [RollsMary].[dbo].eCreditControlPenaltyProblem AS eccpp
WHERE 1 = 0;








GO
