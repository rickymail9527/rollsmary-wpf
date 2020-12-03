SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranDtlPhoto]
AS
SELECT
    eftdp.RowID,
    eftdp.wForeignTranDtlRID,
    eftdp.wSeqNo,
    eftdp.wPhoto,
    eftdp.wStatus,
    eftdp.wUpdBy,
    eftdp.wUpdDt
FROM [RollsMary].[dbo].eForeignTranDtlPhoto AS eftdp
WHERE 1 = 0;








GO
