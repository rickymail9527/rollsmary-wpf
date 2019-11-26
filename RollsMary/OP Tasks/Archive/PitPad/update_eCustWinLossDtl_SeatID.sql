IF (SELECT COUNT(*) FROM dbo.eCustWinLossDtl ecwld
WHERE ecwld.wSeatID >= 4) > 0
BEGIN
	UPDATE ecwld SET ecwld.wSeatID = ecwld.wSeatID+1
	FROM dbo.eCustWinLossDtl ecwld
	WHERE ecwld.wSeatID >= 4
END