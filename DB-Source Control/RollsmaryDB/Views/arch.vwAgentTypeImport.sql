SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO









CREATE VIEW [arch].[vwAgentTypeImport]
AS
SELECT
    eati.RowID,
    eati.wAgentCodeIn,
    eati.wAgentCode_Old,
    eati.wCName,
    eati.wAgentType_Org,
    eati.wAgentType_New,
    eati.wUpdDt,
    eati.wUpdBy,
    eati.wBatchNo
FROM [RollsMary].[dbo].eAgentTypeImport AS eati
WHERE 1 = 0;









GO
