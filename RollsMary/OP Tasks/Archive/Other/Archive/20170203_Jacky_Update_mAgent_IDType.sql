declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

SELECT * 
--UPDATE ma SET ma.wIDType = 'PERMIT'
FROM dbo.mAgent ma WHERE ma.wIDType = 'VISA'