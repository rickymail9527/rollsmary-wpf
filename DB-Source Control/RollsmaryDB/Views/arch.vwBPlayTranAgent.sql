SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayTranAgent]
AS
SELECT
    ebpta.RowID,
    ebpta.wBPlayTranRID,
    ebpta.wAgentCodeIn,
    ebpta.wParticipantName,
    ebpta.wParticipantType,
    ebpta.wRatio,
    ebpta.wCommRate,
    ebpta.wUpdBy,
    ebpta.wUpdDt,
    ebpta.wShareRatio
FROM [RollsMary].[dbo].eBPlayTranAgent AS ebpta
WHERE 1 = 0;








GO
