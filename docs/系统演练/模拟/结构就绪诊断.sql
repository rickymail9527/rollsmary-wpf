-- ============================================================
-- 结构就绪诊断 L2c（干净库 · 对象存在性 · 非业务行验收）
-- docs/系统演练/模拟/结构就绪诊断.sql
--
-- 用途：源控部署后判断「结构是否够分析/够挂登录 SP」
-- 成功：关键 OBJECT_ID 非 NULL + table/proc 有规模
-- 允许：所有业务 COUNT = 0（E1 空数据，干净环境预期）
--
-- 在目标库 SSMS 执行（优先 RollsMary / Rollsmary）
-- 把结果矩阵贴回 Agent；勿贴密码/连接串全文
-- 配套：源控结构部署剧本.md · 干净环境拓扑一页纸.md
-- 更完整数据层：数据库分层就绪诊断.sql（表不在会报错）
-- ============================================================

SET NOCOUNT ON;

DECLARE @db sysname = DB_NAME();
DECLARE @expect_tables_min int = 50;   -- 远低于源控~551，仅作「不是空库」门闩
DECLARE @expect_procs_min  int = 20;   -- 远低于源控~4109

PRINT '======== L2c-0 环境 ========';
SELECT
  @@SERVERNAME AS server_name,
  @db AS db_name,
  SYSTEM_USER AS login_name,
  SYSDATETIME() AS local_now;

PRINT '======== L2c-1 规模（对照源控 RollsmaryDB 表~551 SP~4109）========';
SELECT
  (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS table_cnt,
  (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0) AS proc_cnt,
  (SELECT COUNT(*) FROM sys.views WHERE is_ms_shipped = 0) AS view_cnt,
  (SELECT COUNT(*) FROM sys.objects WHERE type IN ('FN','IF','TF') AND is_ms_shipped = 0) AS func_cnt,
  @expect_tables_min AS gate_tables_min,
  @expect_procs_min AS gate_procs_min;

PRINT '======== L2c-2 登录脊柱对象存在性（NULL=未部署）========';
;WITH objs AS (
  SELECT * FROM (VALUES
    -- 表
    (N'table', N'dbo.mUsr'),
    (N'table', N'dbo.mCompany'),
    (N'table', N'dbo.mCage'),
    (N'table', N'dbo.mCompanyLineGrp'),
    (N'table', N'dbo.mSysTable'),
    (N'table', N'dbo.mRole'),
    (N'table', N'dbo.mFunction'),
    (N'table', N'dbo.mRoleFunction'),
    (N'table', N'dbo.eCompShift'),
    (N'table', N'dbo.mSettlePeriod'),
    (N'table', N'dbo.mCurrency'),
    (N'table', N'dbo.mChip'),
    (N'table', N'dbo.mLookUp'),
    -- 函数
    (N'fn', N'dbo.fnUTC8Now'),
    -- SP（schema.proc）
    (N'sp', N'spa.ProcessLogin'),
    (N'sp', N'spq.GetLoginInfo'),
    (N'sp', N'spq.GetRoleFunctionList')
  ) AS v(kind, obj_name)
)
SELECT
  kind,
  obj_name,
  OBJECT_ID(obj_name) AS object_id,
  CASE WHEN OBJECT_ID(obj_name) IS NULL THEN N'FAIL' ELSE N'PASS' END AS status
FROM objs
ORDER BY
  CASE kind WHEN N'table' THEN 1 WHEN N'fn' THEN 2 ELSE 3 END,
  obj_name;

PRINT '======== L2c-3 登录脊柱 PASS 计数 ========';
SELECT
  SUM(CASE WHEN OBJECT_ID(obj_name) IS NOT NULL THEN 1 ELSE 0 END) AS login_spine_pass,
  COUNT(*) AS login_spine_total,
  CASE
    WHEN SUM(CASE WHEN OBJECT_ID(obj_name) IS NOT NULL THEN 1 ELSE 0 END) = COUNT(*) THEN N'PASS_ALL'
    WHEN SUM(CASE WHEN OBJECT_ID(obj_name) IS NOT NULL THEN 1 ELSE 0 END) >= 10 THEN N'PARTIAL'
    ELSE N'FAIL_MOST'
  END AS login_spine_verdict
FROM (VALUES
  (N'dbo.mUsr'),(N'dbo.mCompany'),(N'dbo.mCage'),(N'dbo.mCompanyLineGrp'),
  (N'dbo.mSysTable'),(N'dbo.mRole'),(N'dbo.mFunction'),(N'dbo.mRoleFunction'),
  (N'dbo.eCompShift'),(N'dbo.mSettlePeriod'),(N'dbo.mCurrency'),(N'dbo.mChip'),
  (N'dbo.mLookUp'),(N'dbo.fnUTC8Now'),
  (N'spa.ProcessLogin'),(N'spq.GetLoginInfo'),(N'spq.GetRoleFunctionList')
) AS v(obj_name);

PRINT '======== L2c-4 业务事实表存在性（有表即可；行数 0 = 干净库正常）========';
;WITH biz AS (
  SELECT * FROM (VALUES
    (N'dbo.mAgent'),
    (N'dbo.eRollTran'),
    (N'dbo.eRollTranDtl'),
    (N'dbo.eIOUTran'),
    (N'dbo.eSpecialIOUTran'),
    (N'dbo.eChipTran'),
    (N'dbo.eCapitalTran'),
    (N'dbo.eCreditTran'),
    (N'dbo.eRollingCentre'),
    (N'dbo.eRollingCentreDtl'),
    (N'dbo.eQueProcs'),
    (N'dbo.eSettleItemSet'),
    (N'dbo.mRollType'),
    (N'dbo.mRollCombo')
  ) AS v(obj_name)
)
SELECT
  obj_name,
  OBJECT_ID(obj_name) AS object_id,
  CASE WHEN OBJECT_ID(obj_name) IS NULL THEN N'FAIL' ELSE N'PASS' END AS status
FROM biz
ORDER BY obj_name;

PRINT '======== L2c-5 业务表 PASS 计数 ========';
SELECT
  SUM(CASE WHEN OBJECT_ID(obj_name) IS NOT NULL THEN 1 ELSE 0 END) AS biz_pass,
  COUNT(*) AS biz_total
FROM (VALUES
  (N'dbo.mAgent'),(N'dbo.eRollTran'),(N'dbo.eRollTranDtl'),(N'dbo.eIOUTran'),
  (N'dbo.eSpecialIOUTran'),(N'dbo.eChipTran'),(N'dbo.eCapitalTran'),(N'dbo.eCreditTran'),
  (N'dbo.eRollingCentre'),(N'dbo.eRollingCentreDtl'),(N'dbo.eQueProcs'),
  (N'dbo.eSettleItemSet'),(N'dbo.mRollType'),(N'dbo.mRollCombo')
) AS v(obj_name);

PRINT '======== L2c-6 行数探针（表不存在则跳过；0 行 = 结构可、数据空）========';
-- 动态：仅对已存在表做 COUNT（干净库期望 row_cnt=0）
DECLARE @sql nvarchar(max);
DECLARE @t sysname;
DECLARE @oid int;
DECLARE c CURSOR LOCAL FAST_FORWARD FOR
  SELECT name FROM (VALUES
    (N'mUsr'),(N'mCompany'),(N'mCage'),(N'mSysTable'),(N'mRoleFunction'),
    (N'mAgent'),(N'eRollTran'),(N'eIOUTran'),(N'eChipTran'),(N'eQueProcs')
  ) AS v(name);
OPEN c;
FETCH NEXT FROM c INTO @t;
WHILE @@FETCH_STATUS = 0
BEGIN
  SET @oid = OBJECT_ID(N'dbo.' + @t);
  IF @oid IS NOT NULL
  BEGIN
    SET @sql = N'SELECT @t AS tbl, COUNT_BIG(*) AS row_cnt, N''OK'' AS note FROM dbo.' + QUOTENAME(@t) + N';';
    BEGIN TRY
      EXEC sp_executesql @sql, N'@t sysname', @t = @t;
    END TRY
    BEGIN CATCH
      SELECT @t AS tbl, CAST(NULL AS bigint) AS row_cnt, ERROR_MESSAGE() AS note;
    END CATCH
  END
  ELSE
    SELECT @t AS tbl, CAST(NULL AS bigint) AS row_cnt, N'MISSING_TABLE' AS note;
  FETCH NEXT FROM c INTO @t;
END
CLOSE c; DEALLOCATE c;

PRINT '======== L2c-7 fnUTC8Now 可执行性 ========';
BEGIN TRY
  SELECT dbo.fnUTC8Now() AS utc8_now, N'PASS' AS fn_status;
END TRY
BEGIN CATCH
  SELECT ERROR_MESSAGE() AS fn_err, N'FAIL' AS fn_status;
END CATCH

PRINT '======== L2c-8 SUNERP 库是否在同实例（跨库）========';
BEGIN TRY
  SELECT
    DB_ID(N'SUNERP') AS sunerp_db_id,
    CASE WHEN DB_ID(N'SUNERP') IS NULL THEN N'ABSENT_OR_NO_ACCESS' ELSE N'PRESENT' END AS sunerp_status;
END TRY
BEGIN CATCH
  SELECT ERROR_MESSAGE() AS sunerp_err;
END CATCH

-- 若 SUNERP 存在，抽关键对象（不存在则 CATCH）
BEGIN TRY
  IF DB_ID(N'SUNERP') IS NOT NULL
  BEGIN
    SELECT
      OBJECT_ID(N'SUNERP.dbo.PitShift') AS PitShift,
      OBJECT_ID(N'SUNERP.dbo.fnShiftCurrEndDT') AS fnShiftCurrEndDT,
      CASE WHEN OBJECT_ID(N'SUNERP.dbo.PitShift') IS NOT NULL THEN N'PASS' ELSE N'FAIL' END AS pitshift_status;
  END
END TRY
BEGIN CATCH
  SELECT ERROR_MESSAGE() AS sunerp_obj_err;
END CATCH

PRINT '======== L2c-9 总判定（规则）========';
/*
  STRUCT_OK:
    table_cnt >= gate_tables_min
    AND login_spine_pass == login_spine_total（或至少含 mUsr+ProcessLogin+GetLoginInfo+fnUTC8Now）
  DATA_EMPTY_OK（干净库预期）:
    mUsr / eIOU / eRoll 等 row_cnt 全为 0 仍算结构成功
  STRUCT_FAIL:
    table_cnt 过低 或 登录关键 OBJECT_ID 大量 NULL
  SUNERP_WARN:
    sunerp 不在 → 登录场面/班次可能挂（T4）
*/
SELECT
  (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS table_cnt,
  (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0) AS proc_cnt,
  CASE
    WHEN (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) < @expect_tables_min
      THEN N'STRUCT_FAIL_TOO_FEW_TABLES'
    WHEN OBJECT_ID(N'dbo.mUsr') IS NULL
      OR OBJECT_ID(N'spa.ProcessLogin') IS NULL
      OR OBJECT_ID(N'spq.GetLoginInfo') IS NULL
      OR OBJECT_ID(N'dbo.fnUTC8Now') IS NULL
      THEN N'STRUCT_FAIL_LOGIN_SPINE'
    WHEN DB_ID(N'SUNERP') IS NULL
      THEN N'STRUCT_OK_SUNERP_WARN'
    ELSE N'STRUCT_OK'
  END AS structure_verdict,
  N'row_cnt=0 is OK for clean env (E1)' AS data_note;

PRINT '完成：将 structure_verdict + L2c-2/4 矩阵贴回；勿声称 L5'
GO
