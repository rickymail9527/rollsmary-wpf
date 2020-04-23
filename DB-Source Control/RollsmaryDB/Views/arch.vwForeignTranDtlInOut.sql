SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO








CREATE VIEW [arch].[vwForeignTranDtlInOut]
AS
SELECT
    eftdio.RowID,
    eftdio.wForeignTranDtlRID,
    eftdio.wCurDateTime,
    eftdio.wInOutType,
    eftdio.wAmount,
    eftdio.wCustFxRate,
    eftdio.wCustFxRateDiv,
    eftdio.wCustToCompFxRate,
    eftdio.wCustToCompFxRateDiv,
    eftdio.wRemark,
    eftdio.wUpdBy,
    eftdio.wUpdDt,
    eftdio.wCustomerRID,
    eftdio.wCustExtID,
    eftdio.wCustExtName,
    eftdio.wForeignTourNo,
    eftdio.wCustName,
    eftdio.wCustToForeignSiteFxRate,
    eftdio.wCustToForeignSiteFxRateDiv,
    eftdio.wExpType
FROM [RollsMary].[dbo].eForeignTranDtlInOut AS eftdio
WHERE 1 = 0;








GO
