SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayTranDtlPhoto]
AS
SELECT
    ebptdp.RowID,
    ebptdp.wBPlayTranDtlRID,
    ebptdp.wSeqNo,
    ebptdp.wPhoto,
    ebptdp.wStatus,
    ebptdp.wUpdBy,
    ebptdp.wUpdDt
FROM [RollsMary].[dbo].eBPlayTranDtlPhoto AS ebptdp
WHERE 1 = 0;








GO
