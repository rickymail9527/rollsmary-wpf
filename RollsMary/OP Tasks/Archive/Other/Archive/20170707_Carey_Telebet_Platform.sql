SELECT mc.wIsTelbet,* 
--UPDATE mc SET wPlatform = 'SCM'
FROM dbo.mCustomer mc 
WHERE mc.wIsTelbet = 'Y'