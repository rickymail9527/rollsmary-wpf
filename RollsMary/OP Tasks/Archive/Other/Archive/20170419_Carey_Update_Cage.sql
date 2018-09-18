SELECT mc.*, mc2.wShortName
--UPDATE mc SET wShortName = mc2.wShortName
FROM dbo.mCage mc
LEFT JOIN dbo.mCompany mc2 ON mc2.wCompNo = mc.wCompNo

/*
SELECT * 
--UPDATE mc SET wShortName = 'COD1'
FROM dbo.mCage mc
WHERE mc.wCompNo = 36 AND mc.wCageCode = 001

SELECT * 
--UPDATE mc SET wShortName = 'COD2'
FROM dbo.mCage mc
WHERE mc.wCompNo = 36 AND mc.wCageCode = 002
*/