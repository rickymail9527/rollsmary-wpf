SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwDeptCommunication]
AS
SELECT
    edc.RowID,
    edc.wFunctionCd,
    edc.wCompNo,
    edc.wAgentCodeIn,
    edc.wRefNo,
    edc.wRefRid,
    edc.wRefTable,
    edc.wFmDeptRid,
    edc.wToDeptRid,
    edc.wStatus,
    edc.wData,
    edc.wCurDateTime,
    edc.wUpdDt,
    edc.wUpdBy,
    edc.wCreateBy
FROM [RollsMary].[dbo].eDeptCommunication AS edc
WHERE 1 = 0;








GO
