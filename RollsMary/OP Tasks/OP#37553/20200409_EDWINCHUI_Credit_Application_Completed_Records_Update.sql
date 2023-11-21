UPDATE
	SUNERP.dbo.CreditApplication
SET
	RecStatus = 'M'
WHERE
	RecStatus = 'A'
AND
	CreditTranRID IS NOT NULL