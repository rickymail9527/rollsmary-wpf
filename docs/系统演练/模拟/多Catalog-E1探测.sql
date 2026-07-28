-- ============================================================
-- 多 Catalog 有数 / E1 粗扫（0054）
-- docs/系统演练/模拟/多Catalog-E1探测.sql
-- ============================================================
SET NOCOUNT ON;

PRINT '==== D0 用户库列表 ====';
SELECT name AS db FROM sys.databases
WHERE name NOT IN ('master', 'tempdb', 'model', 'msdb')
ORDER BY name;

PRINT '==== D1 各库 表数 / 有行表 / 约总行 ====';
DECLARE @db sysname, @sql nvarchar(max);
DECLARE c CURSOR LOCAL FAST_FORWARD FOR
  SELECT name FROM sys.databases
  WHERE name NOT IN ('master', 'tempdb', 'model', 'msdb');
OPEN c;
FETCH NEXT FROM c INTO @db;
WHILE @@FETCH_STATUS = 0
BEGIN
  SET @sql = N'
  SELECT @db AS db,
    (SELECT COUNT(*) FROM ' + QUOTENAME(@db) + N'.sys.tables) AS tables_n,
    (SELECT COUNT(*) FROM (
       SELECT t.object_id FROM ' + QUOTENAME(@db) + N'.sys.tables t
       JOIN ' + QUOTENAME(@db) + N'.sys.partitions p ON p.object_id=t.object_id AND p.index_id IN (0,1)
       GROUP BY t.object_id HAVING SUM(p.rows)>0
    ) z) AS nonempty_tables,
    (SELECT ISNULL(SUM(CAST(p.rows AS bigint)),0)
     FROM ' + QUOTENAME(@db) + N'.sys.partitions p
     JOIN ' + QUOTENAME(@db) + N'.sys.tables t ON t.object_id=p.object_id
     WHERE p.index_id IN (0,1)) AS approx_rows;';
  EXEC sp_executesql @sql, N'@db sysname', @db=@db;
  FETCH NEXT FROM c INTO @db;
END
CLOSE c; DEALLOCATE c;

PRINT '==== D2 缺参 REPORT 叶 ====';
USE RollsMary;
SELECT mf.wFunctionCd, mf.wParentCd, mf.wNamespace
FROM dbo.mFunction mf
WHERE mf.wStatus = 'A' AND mf.wActionType = 'REPORT'
  AND NOT EXISTS (SELECT 1 FROM dbo.mParam p WHERE p.wFunctionCd = mf.wFunctionCd);

PRINT '==== D3 主库关键 COUNT ====';
SELECT t, n FROM (
  SELECT 'mCompany' t, COUNT(*) n FROM mCompany UNION ALL
  SELECT 'mUsr', COUNT(*) FROM mUsr UNION ALL
  SELECT 'mAgent', COUNT(*) FROM mAgent UNION ALL
  SELECT 'eSMS', COUNT(*) FROM eSMS UNION ALL
  SELECT 'mParam', COUNT(*) FROM mParam UNION ALL
  SELECT 'mCurrency', COUNT(*) FROM mCurrency UNION ALL
  SELECT 'mChip', COUNT(*) FROM mChip
) x ORDER BY t;

PRINT '==== D4 RollexAcct 有数表 ====';
IF DB_ID('RollexAcct') IS NOT NULL
BEGIN
  SELECT t.name, SUM(p.rows) r
  FROM RollexAcct.sys.tables t
  JOIN RollexAcct.sys.partitions p ON p.object_id = t.object_id AND p.index_id IN (0, 1)
  GROUP BY t.name HAVING SUM(p.rows) > 0
  ORDER BY r DESC;
END

PRINT '==== 完成：见 Docker就绪天花板一页纸.md ====';
GO
