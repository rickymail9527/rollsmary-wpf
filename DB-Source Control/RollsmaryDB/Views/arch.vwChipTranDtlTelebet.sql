SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwChipTranDtlTelebet]
AS
SELECT
    ectdt.RowID,
    ectdt.wChipTranRid,
    ectdt.wTelebetTranRid,
    ectdt.wTelebetSessionID,
    ectdt.wTelbTranVer
FROM [RollsMary].[dbo].eChipTranDtlTelebet AS ectdt
WHERE 1 = 0;








GO
