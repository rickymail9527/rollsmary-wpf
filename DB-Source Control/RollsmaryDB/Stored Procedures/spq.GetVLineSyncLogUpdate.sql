SET QUOTED_IDENTIFIER ON
GO
SET ANSI_NULLS ON
GO


CREATE PROCEDURE  [spq].[GetVLineSyncLogUpdate]
(
	@pRowIDs		AS NVARCHAR(MAX),
	@pStatus	AS VARCHAR(1)
)
AS
BEGIN
	SET NOCOUNT ON;
	--for dbml
	-- DECLARE @syncLogUpdateTbl TABLE(
		-- RowID NVARCHAR(22), 
		-- wStatus VARCHAR(1)
	-- )
	-- SELECT CAST([RowID] AS NVARCHAR(22)) AS [RowID], [wStatus] FROM @syncLogUpdateTbl
	DECLARE @sDbName	AS 		NVARCHAR(100),
			@sSql1		AS		NVARCHAR(MAX),
			@sSql		AS		NVARCHAR(MAX);

	SELECT @sDbName = db_name();

	--DECLARE @spqGetVLineSyncLogUpdateResult TABLE (
	--RowID NVARCHAR(MAX) ,
	--wStatus	VARCHAR(1) 
	--);
	--SELECT *
	--FROM @spqGetVLineSyncLogUpdateResult
		
	CREATE TABLE #syncLogUpdateTbl (
		RowID NVARCHAR(22), 
		wStatus VARCHAR(1)
	)

	--IF @pStatus='C'
	--BEGIN
	SET @sSql = 
			'SELECT [RowID], ''C'' AS [wStatus] FROM ' + @sDbName + '_Sync.dbo.eAPILog WHERE [RowID] IN (' + @pRowIDs + ') AND [wStatus] = ''O'' AND [wType] =  ''SYNC'' AND [wApiName] LIKE ''Smart%''';

	SET @sSql1 = 
			'UPDATE ' + @sDbName + '_Sync.dbo.eAPILog SET [wStatus] = ''C'', [wResponse] = (''Request Update from wStatus = ''''O'''' to wStatus = ''''C'''', DateTime: '' + CONVERT(VARCHAR(24),GETDATE(),121) + '';'' + CHAR(13) + CHAR(10) + [wResponse])' +
				'WHERE [RowID] IN (' + @pRowIDs + ') AND [wStatus] = ''O'' AND [wType] =  ''SYNC'' AND [wApiName] LIKE ''Smart%''';

	INSERT INTO #syncLogUpdateTbl([RowID], [wStatus])
	EXECUTE(@sSql);
	EXECUTE(@sSql1);	
	--END

	SELECT CAST([RowID] AS NVARCHAR(22)) AS [RowID], [wStatus] FROM #syncLogUpdateTbl;

	IF OBJECT_ID('tempdb..#syncLogUpdateTbl') IS NOT NULL
		DROP TABLE #syncLogUpdateTbl

END
GO
