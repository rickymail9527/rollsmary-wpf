SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranDtlRoll]
AS
SELECT
    eftdr.RowID,
    eftdr.wForeignTranDtlRID,
    eftdr.wCapitalType,
    eftdr.wCapital,
    eftdr.wRolling,
    eftdr.wCommRate,
    eftdr.wUpdBy,
    eftdr.wUpdDt
FROM [RollsMary].[dbo].eForeignTranDtlRoll AS eftdr
WHERE 1 = 0;








GO
