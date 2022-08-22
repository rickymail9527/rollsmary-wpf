SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwDeptNotification]
AS
SELECT
    edn.RowID,
    edn.wFunctionCd,
    edn.wCompNo,
    edn.wToCompNo,
    edn.wAgentCodeIn,
    edn.wCageCodeIn,
    edn.wCounter,
    edn.wRefNo,
    edn.wRefRid,
    edn.wRefTable,
    edn.wFmDeptRid,
    edn.wToDeptRid,
    edn.wStatus,
    edn.wData,
    edn.wCurDateTime,
    edn.wUpdDt,
    edn.wUpdBy,
    edn.wCreateBy
FROM [RollsMary].[dbo].eDeptNotification AS edn
WHERE 1 = 0;








GO
