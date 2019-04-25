SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwChipTranMapping]
AS
SELECT
    ectm.RowID,
    ectm.wChipTranRid,
    ectm.wType,
    ectm.wRefRid,
    ectm.wRefNo
FROM [RollsMary].[dbo].eChipTranMapping AS ectm
WHERE 1 = 0;








GO
