SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwApiReceiveTran]
AS
SELECT
    eart.RowID,
    eart.wCurDateTime,
    eart.wApiName,
    eart.wCheckKey,
    eart.wGuid
FROM [RollsMary].[dbo].eApiReceiveTran AS eart
WHERE 1 = 0;








GO
