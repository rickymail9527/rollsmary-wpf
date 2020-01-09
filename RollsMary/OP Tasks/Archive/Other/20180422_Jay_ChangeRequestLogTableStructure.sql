DECLARE @sql nvarchar(max);
set @sql = CONCAT(
'USE WCFLOG;',
'ALTER TABLE ', format(GETDATE(), '\e\R\e\q\u\e\s\t\L\o\gyyyyMMdd'),
' ADD wTraceID VARCHAR(50) NOT NULL DEFAULT ''''; ',
'ALTER TABLE ', format(GETDATE(), '\e\R\e\q\u\e\s\t\L\o\gyyyyMMdd'),
' ADD wIP VARCHAR(50) NOT NULL DEFAULT ''''; ',
'ALTER TABLE ', format(GETDATE(), '\e\R\e\q\u\e\s\t\L\o\gyyyyMMdd'),
' ADD wClientRtDt DATETIME2 NULL;')

exec @sql;