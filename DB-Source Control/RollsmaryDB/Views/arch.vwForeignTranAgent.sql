SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranAgent]
AS
SELECT
    efta.RowID,
    efta.wForeignTranRID,
    efta.wAgentCodeIn,
    efta.wParticipantName,
    efta.wParticipantType,
    efta.wRatio,
    efta.wCommRate,
    efta.wUpdBy,
    efta.wUpdDt
FROM [RollsMary].[dbo].eForeignTranAgent AS efta
WHERE 1 = 0;








GO
