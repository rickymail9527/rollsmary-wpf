SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO
CREATE VIEW
[scvvip].[vwCurrencyPeriod]
AS 
SELECT
RowID, wCompNo, wCurrCode, wFxRate, wFxRateDivide, wToCurrCode, wYearMth, wType, wDate
FROM
mCurrencyPeriod with (nolock)
GO
