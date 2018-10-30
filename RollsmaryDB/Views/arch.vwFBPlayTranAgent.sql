SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwFBPlayTranAgent]
AS
SELECT
    efpta.RowID,
    efpta.wFBPlayTranRID,
    efpta.wAgentCodeIn,
    efpta.wParticipantName,
    efpta.wParticipantType,
    efpta.wRatio,
    efpta.wCommRate,
    efpta.wUpdBy,
    efpta.wUpdDt,
    efpta.wShareRatio
FROM [RollsMary].[dbo].eFBPlayTranAgent AS efpta
WHERE 1 = 0;








GO
