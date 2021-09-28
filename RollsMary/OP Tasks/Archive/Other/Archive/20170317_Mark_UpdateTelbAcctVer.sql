
DECLARE @sContext_info VARBINARY(128)

SET @sContext_info = cast('skipTableLog' AS VARBINARY(128))
SET Context_info @sContext_info

SELECT COUNT(1)
--UPDATE mc SET mc.wTelbAcctVer = 1
FROM dbo.mCustomer mc
WHERE mc.wIsTelbet = 'Y'
 AND mc.wTelbAcctVer = 0
