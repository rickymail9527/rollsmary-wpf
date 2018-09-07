USE Rollsmary

BEGIN TRAN
PRINT dbo.fnUTC8Now()

declare @sContext_info varbinary(128)
set @sContext_info = cast('skipTableLog' as varbinary(128))
set Context_info @sContext_info

SELECT      wtmpRowNum = ROW_NUMBER() OVER(ORDER BY c.Name,t.name)
			,s.name AS 'Schema'
            ,t.name AS 'TableName'
			,c.name  AS 'ColumnName'
INTO #Tblst
FROM        sys.columns c
JOIN        sys.tables  t   ON c.object_id = t.object_id
JOIN		sys.schemas s   ON t.schema_id = s.schema_id
WHERE       (c.name IN ('wPeriodCodeIn', 'wPeriodCodeIn_Process')) 
AND s.name = 'dbo'
AND t.name NOT IN ('mSettlePeriod'
,'zBackup_eCapitalTran_20160518'
,'zBackup_eSpecialIOUTran_20160322'
,'zImportBFTran'
)
ORDER BY    ColumnName,TableName;

--SELECT * FROM #Tblst

;WITH ctePeriodLst AS (
SELECT LEFT(wPeriodCodeIn,12) AS wPeriodCodeIn_old,LEFT(wPeriodCodeIn,12)+'1' AS wPeriodCodeIn_new,* FROM dbo.mSettlePeriod msp WHERE CONVERT(INT,wYear+msp.wMonth) > 201704
)

SELECT wRowNum = ROW_NUMBER() OVER(ORDER BY tbl.TableName,tbl.ColumnName),tbl.*,plst.wPeriodCodeIn_old,plst.wPeriodCodeIn_new 
INTO #Updatelst
FROM #Tblst tbl
FULL JOIN ctePeriodLst plst
ON 1=1

DECLARE @sLoopCount INT, @sLoopStart INT = 1, @sTableName VARCHAR(50), @sColumnName VARCHAR(50), @sPeriodCodeIn_Old VARCHAR(14), @sPeriodCodeIn_New VARCHAR(14)

SELECT @sLoopCount = COUNT(*) FROM #Updatelst t

PRINT '=================================================================================='

WHILE @sLoopCount >= @sLoopStart
BEGIN
	
	SELECT @sTableName = t.TableName, @sColumnName = t.ColumnName, @sPeriodCodeIn_Old = t.wPeriodCodeIn_old, @sPeriodCodeIn_New = t.wPeriodCodeIn_new FROM #Updatelst t WHERE t.wRowNum = @sLoopStart
	
	DECLARE @sql NVARCHAR(MAX) = ''
	DECLARE @sqlUp NVARCHAR(MAX) = ''

	IF	@sColumnName IN ('wPeriodCodeIn', 'wPeriodCodeIn_Process')
	BEGIN
		SET @sql = ' SELECT ''' + @sTableName + ''' AS wTbName, COUNT(*) as wCnt FROM ' + @sTableName + ' where ' + @sColumnName + ' = ''' + @sPeriodCodeIn_Old + ''' HAVING count(*) > 0' 

		SET @sqlUp = 'update ' + @sTableName + ' set ' + @sColumnName + ' = ''' + @sPeriodCodeIn_New + ''' where ' + @sColumnName + ' = ''' + @sPeriodCodeIn_Old + ''''
	END
	
	--EXECUTE sp_executesql @sql	
	--EXECUTE sp_executesql @sqlUp

	PRINT @sLoopStart
	PRINT @sql
	PRINT @sqlUp
	PRINT dbo.fnUTC8Now()

	SET @sLoopStart = @sLoopStart + 1
END

ROLLBACK



