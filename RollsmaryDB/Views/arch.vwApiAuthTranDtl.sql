SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwApiAuthTranDtl]
AS
SELECT
    eaatd.RowID,
    eaatd.wRefRowID,
    eaatd.wProcessID,
    eaatd.wStartDateTime,
    eaatd.wQueryStr
FROM [RollsMary].[dbo].eApiAuthTranDtl AS eaatd
WHERE 1 = 0;








GO
