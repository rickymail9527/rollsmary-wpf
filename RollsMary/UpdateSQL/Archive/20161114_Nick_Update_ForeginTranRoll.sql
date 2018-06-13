--INSERT INTO dbo.eForeignTranDtlRoll (wForeignTranDtlRID, wCapitalType, wCapital, wRolling, wCommRate, wUpdBy, wUpdDt)
SELECT eftd.RowID, eftd.wCapitalType, eftd.wCapital, eftd.wRolling, eftd.wCommRate, 0, dbo.fnUTC8Now() FROM dbo.eForeignTranDtl eftd
LEFT JOIN dbo.eForeignTranDtlRoll eftdr
	ON eftdr.wForeignTranDtlRID = eftd.RowID
WHERE eftdr.RowID IS NULL