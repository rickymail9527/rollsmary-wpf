SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwBPlayTranDtlInOut]
AS
SELECT
    ebptdio.RowID,
    ebptdio.wBPlayTranDtlRID,
    ebptdio.wCurDateTime,
    ebptdio.wInOutType,
    ebptdio.wAmount,
    ebptdio.wCustFxRate,
    ebptdio.wCustFxRateDiv,
    ebptdio.wCustToCompFxRate,
    ebptdio.wCustToCompFxRateDiv,
    ebptdio.wRemark,
    ebptdio.wUpdBy,
    ebptdio.wUpdDt,
    ebptdio.wCustomerRID,
    ebptdio.wCustExtID,
    ebptdio.wCustExtName,
    ebptdio.wRefNo,
    ebptdio.wCustName,
    ebptdio.wCustToBPlaySiteFxRate,
    ebptdio.wCustToBPlaySiteFxRateDiv,
    ebptdio.wExpType
FROM [RollsMary].[dbo].eBPlayTranDtlInOut AS ebptdio
WHERE 1 = 0;








GO
