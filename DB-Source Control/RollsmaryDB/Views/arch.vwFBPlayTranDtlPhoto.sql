SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwFBPlayTranDtlPhoto]
AS
SELECT
    efptdp.RowID,
    efptdp.wFBPlayTranDtlRID,
    efptdp.wSeqNo,
    efptdp.wPhoto,
    efptdp.wStatus,
    efptdp.wUpdBy,
    efptdp.wUpdDt
FROM [RollsMary].[dbo].eFBPlayTranDtlPhoto AS efptdp
WHERE 1 = 0;








GO
