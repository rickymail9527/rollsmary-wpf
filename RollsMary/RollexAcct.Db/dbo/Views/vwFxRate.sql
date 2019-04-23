




CREATE View [dbo].[vwFxRate]
AS
SELECT fr.RowID, (fr.wYear + fr.wMonth) as wYearMth, fr.wCurrCode, m.wCurrDesc, fr.wCurrRate, fr.wCurrRateDivide, fr.wToCurrCode,
	   fr.wUpdBy, fr.wUpdDt
FROM FxRate AS fr 
	Inner Join FxMaster AS m ON fr.wCurrCode = m.wCurrCode