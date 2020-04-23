SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwDocument]
AS
SELECT
    ed.RowID,
    ed.wCompNo,
    ed.wCageCodeIn,
    ed.wRefTable,
    ed.wRefRID,
    ed.wDocName,
    ed.wDocExt,
    ed.wType,
    ed.wCategory,
    ed.wDesc,
    ed.wStatus,
    ed.wUpdBy,
    ed.wUpdDt
FROM [RollsMary].[dbo].eDocument AS ed
WHERE 1 = 0;








GO
