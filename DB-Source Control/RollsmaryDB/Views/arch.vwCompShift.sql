SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCompShift]
AS
SELECT
    ecs.RowID,
    ecs.wCompNo,
    ecs.wCageCodeIn,
    ecs.wDate,
    ecs.wShift,
    ecs.wStartDateTime,
    ecs.wEndDateTime,
    ecs.wComplete,
    ecs.wUpdBy,
    ecs.wUpdDt,
    ecs.wLineGrp
FROM [RollsMary].[dbo].eCompShift AS ecs
WHERE 1 = 0;








GO
