SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCompWinLossTranDtl]
AS
SELECT
    ecwltd.RowID,
    ecwltd.wCompWLTranRowID,
    ecwltd.wCompName,
    ecwltd.wCurDateTime,
    ecwltd.wChipType,
    ecwltd.wWinLossAmt,
    ecwltd.wBuyChipAmt,
    ecwltd.wRollingAmt,
    ecwltd.wCasinoWinLossAmt,
    ecwltd.wCurrCode,
    ecwltd.wUpdBy,
    ecwltd.wUpdDt
FROM [RollsMary].[dbo].eCompWinLossTranDtl AS ecwltd
WHERE 1 = 0;








GO
