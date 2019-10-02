-- Skip all trigger
declare @sContext_info	varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

----------------------------------
--select 
SELECT ebpt.wTelbSessionID,
	ebpt.wTelebetRid,
	ebpt.wTelebetSessionID,
	CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
		ORDER BY fs.RowId DESC
		) AS BIGINT),
	CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(REPLACE(ebpt.wTelbSessionID, 'T', '-'), '_') fs
		ORDER BY fs.RowId
		) AS BIGINT)
FROM dbo.eBPlayTran ebpt
WHERE ISNULL(ebpt.wTelbSessionID, '') <> ''
ORDER BY ebpt.wCurDateTime DESC
------------------------------------
--UPDATE
UPDATE ebpt
SET ebpt.wTelebetRid = CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
		ORDER BY fs.RowId DESC
		) AS BIGINT),
	ebpt.wTelebetSessionID = CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(REPLACE(ebpt.wTelbSessionID, 'T', '-'), '_') fs
		ORDER BY fs.RowId
		) AS BIGINT)
FROM dbo.eBPlayTran ebpt
WHERE ISNULL(ebpt.wTelbSessionID, '') <> ''
--------------------------------

----------------------------------
--select 
SELECT ebpt.wTelbSessionID,
	ebpt.wTelebetRid,
	ebpt.wTelebetSessionID,
	CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
		ORDER BY fs.RowId DESC
		) AS BIGINT),
	CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(REPLACE(ebpt.wTelbSessionID, 'T', '-'), '_') fs
		ORDER BY fs.RowId
		) AS BIGINT)
FROM dbo.eIOUTran ebpt
WHERE ISNULL(ebpt.wTelbSessionID, '') <> ''
ORDER BY ebpt.wCurDateTime DESC
------------------------------------
--UPDATE
UPDATE ebpt
SET ebpt.wTelebetRid = CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
		ORDER BY fs.RowId DESC
		) AS BIGINT),
	ebpt.wTelebetSessionID = CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(REPLACE(ebpt.wTelbSessionID, 'T', '-'), '_') fs
		ORDER BY fs.RowId
		) AS BIGINT)
FROM dbo.eIOUTran ebpt
WHERE ISNULL(ebpt.wTelbSessionID, '') <> ''
------------------------------------

----------------------------------
--select 
SELECT ebpt.wTelbSessionID,
	ebpt.wTelebetRid,
	ebpt.wTelebetSessionID,
	CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
		ORDER BY fs.RowId DESC
		) AS BIGINT),
	CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(REPLACE(ebpt.wTelbSessionID, 'T', '-'), '_') fs
		ORDER BY fs.RowId
		) AS BIGINT)
FROM dbo.eCapitalTran ebpt
WHERE ISNULL(ebpt.wTelbSessionID, '') <> ''
ORDER BY ebpt.wCurDateTime DESC
------------------------------------
--UPDATE
UPDATE ebpt
SET ebpt.wTelebetRid = CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(ebpt.wTelbSessionID, '_') fs
		ORDER BY fs.RowId DESC
		) AS BIGINT),
	ebpt.wTelebetSessionID = CAST((
		SELECT TOP 1 item
		FROM dbo.fnSplit(REPLACE(ebpt.wTelbSessionID, 'T', '-'), '_') fs
		ORDER BY fs.RowId
		) AS BIGINT)
FROM dbo.eCapitalTran ebpt
WHERE ISNULL(ebpt.wTelbSessionID, '') <> ''
------------------------------------


