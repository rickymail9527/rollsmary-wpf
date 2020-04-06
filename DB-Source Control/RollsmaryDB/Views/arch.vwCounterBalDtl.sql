SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwCounterBalDtl]
AS
SELECT
    ecbd.RowID,
    ecbd.wCompNo,
    ecbd.wCageCodeIn,
    ecbd.wTranNo,
    ecbd.wCurDateTime,
    ecbd.wItemCode,
    ecbd.wChipCode,
    ecbd.wAmount,
    ecbd.wUpdBy,
    ecbd.wUpdDt,
    ecbd.wPeriodCodeIn,
    ecbd.wRemark,
    ecbd.wCurrCode,
    ecbd.wFxRate
FROM [RollsMary].[dbo].eCounterBalDtl AS ecbd
WHERE 1 = 0;








GO
