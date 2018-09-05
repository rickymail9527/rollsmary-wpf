SELECT mc.wCurrCodeAvailable, *
--UPDATE mc SET mc.wCurrCodeAvailable = 'HKD,CNY,PHP'
FROM dbo.mCompany mc
WHERE mc.wCompNo = 95
