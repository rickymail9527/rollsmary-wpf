SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE VIEW [dbo].[vwCurrencyRate]
AS
SELECT cp.RowID, cp.wCompNo, cp.wCageCodeIn, cp.wCurrCode, c.wCName, c.wEName, cp.wPeriodCodeIn AS wPeriodCodeIn, cp.wYearMth, 
	cp.wFxRate, cp.wFxRateDivide, cp.wToCurrCode, cp.wUpdBy, cp.wUpdDt, cp.wDate, cp.wType, mu.wCName AS wUpdByCName
FROM dbo.mCurrencyPeriod AS cp
INNER JOIN dbo.mCurrency AS c
	ON cp.wCurrCode = c.wCurrCode
LEFT JOIN mUsr AS mu 
	ON mu.RowID = cp.wUpdBy
		--inner Join mCompany p on p.wCompNo=c.wCompNo and p.wMain =1



GO
