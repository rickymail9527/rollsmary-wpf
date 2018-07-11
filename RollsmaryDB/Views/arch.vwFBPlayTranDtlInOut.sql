SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwFBPlayTranDtlInOut]
AS
SELECT
    efptdio.RowID,
    efptdio.wFBPlayTranDtlRID,
    efptdio.wCurDateTime,
    efptdio.wInOutType,
    efptdio.wAmount,
    efptdio.wCustFxRate,
    efptdio.wCustFxRateDiv,
    efptdio.wCustToCompFxRate,
    efptdio.wCustToCompFxRateDiv,
    efptdio.wRemark,
    efptdio.wUpdBy,
    efptdio.wUpdDt,
    efptdio.wCustomerRID,
    efptdio.wCustExtID,
    efptdio.wCustExtName,
    efptdio.wRefNo,
    efptdio.wCustName,
    efptdio.wCustToFBPlaySiteFxRate,
    efptdio.wCustToFBPlaySiteFxRateDiv,
    efptdio.wExpType
FROM [RollsMary].[dbo].eFBPlayTranDtlInOut AS efptdio
WHERE 1 = 0;








GO
