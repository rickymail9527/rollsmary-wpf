-- =============================================================================
-- 数据库缺口检查脚本（RollsMary 系 · 只读）
-- 路径: docs/系统演练/模拟/数据库缺口检查.sql
-- 用途: 在 SSMS / sqlcmd 对「当前连接库」跑一遍，看结构/登录/业务缺什么
-- 安全: 不打印完整密码哈希，只报长度；不修改任何数据
--
-- 用法:
--   1) SSMS: 选中目标库（通常 RollsMary）→ 执行全文
--   2) sqlcmd -S host -d RollsMary -U user -P *** -i 数据库缺口检查.sql
--
-- 结果看三块:
--   [A] 环境与结构
--   [B] COUNT 清单 + 建议状态
--   [C] 缺口汇总（只列红/黄/缺表）
-- =============================================================================

SET NOCOUNT ON;
SET XACT_ABORT OFF;
SET TRANSACTION ISOLATION LEVEL READ UNCOMMITTED;

PRINT N'========== [A] 环境 ==========';
SELECT
  srv   = @@SERVERNAME,
  db    = DB_NAME(),
  login = SYSTEM_USER,
  utc8  = CASE WHEN OBJECT_ID(N'dbo.fnUTC8Now') IS NOT NULL
               THEN CONVERT(varchar(30), dbo.fnUTC8Now(), 121)
               ELSE N'(no fnUTC8Now)' END,
  now_local = CONVERT(varchar(30), GETDATE(), 121);

/* ---------- helpers: 安全 COUNT / OBJECT 存在 ---------- */
IF OBJECT_ID(N'tempdb..#chk') IS NOT NULL DROP TABLE #chk;
CREATE TABLE #chk (
  sec       varchar(20)  NOT NULL,  -- STRUCT / LOGIN / ORG / BIZ / CFG / XDB
  item      varchar(80)  NOT NULL,
  cnt       bigint       NULL,      -- NULL = 表/对象不存在
  need_min  bigint       NOT NULL DEFAULT 0,
  severity  varchar(10)  NOT NULL,  -- OK / WARN / GAP / MISS
  note      nvarchar(200) NULL
);

IF OBJECT_ID(N'tempdb..#miss') IS NOT NULL DROP TABLE #miss;
CREATE TABLE #miss (kind varchar(20), name nvarchar(200));

DECLARE @sql nvarchar(max), @n bigint, @exists bit;

-- 统计用户表/过程/视图
SELECT
  user_tables = (SELECT COUNT(*) FROM sys.tables WHERE type = 'U'),
  procedures  = (SELECT COUNT(*) FROM sys.procedures),
  views       = (SELECT COUNT(*) FROM sys.views);

PRINT N'========== [A2] 关键对象（登录/业务脊柱）==========';
;WITH need AS (
  SELECT * FROM (VALUES
    (N'dbo.mUsr', N'TABLE'),
    (N'dbo.mCompany', N'TABLE'),
    (N'dbo.mCage', N'TABLE'),
    (N'dbo.mCompanyLineGrp', N'TABLE'),
    (N'dbo.mSysTable', N'TABLE'),
    (N'dbo.mRole', N'TABLE'),
    (N'dbo.mFunction', N'TABLE'),
    (N'dbo.mRoleFunction', N'TABLE'),
    (N'dbo.mAgent', N'TABLE'),
    (N'dbo.mAgentLevel', N'TABLE'),
    (N'dbo.mChip', N'TABLE'),
    (N'dbo.mSettlePeriod', N'TABLE'),
    (N'dbo.eCompShift', N'TABLE'),
    (N'dbo.mCurrency', N'TABLE'),
    (N'dbo.eRollTran', N'TABLE'),
    (N'dbo.eRollTranDtl', N'TABLE'),
    (N'dbo.eRollTranDtlRatio', N'TABLE'),
    (N'dbo.eIOUTran', N'TABLE'),
    (N'dbo.eChipTran', N'TABLE'),
    (N'dbo.eCapitalTran', N'TABLE'),
    (N'dbo.eCreditTran', N'TABLE'),
    (N'dbo.eRollingCentre', N'TABLE'),
    (N'dbo.eRollingCentreDtl', N'TABLE'),
    (N'dbo.mParam', N'TABLE'),
    (N'dbo.eSMS', N'TABLE'),
    (N'dbo.mRollType', N'TABLE'),
    (N'dbo.mRollCombo', N'TABLE'),
    (N'spa.ProcessLogin', N'PROC'),
    (N'spq.GetLoginInfo', N'PROC'),
    (N'spq.GetAgentList', N'PROC'),
    (N'spq.GetRollEnq', N'PROC'),
    (N'spq.GetIOUTran_ByCage', N'PROC'),
    (N'spq.GetChipTran', N'PROC'),
    (N'spq.GetCapitalTran_ByAgent_Hold', N'PROC'),
    (N'spq.GetCapitalTran_ByAgent_Freeze', N'PROC'),
    (N'spq.GetRollingCenterLst', N'PROC'),
    (N'dbo.fnUTC8Now', N'FN')
  ) v(obj, kind)
)
SELECT
  n.obj,
  n.kind,
  present = CASE
    WHEN n.kind = N'TABLE' AND OBJECT_ID(n.obj, N'U') IS NOT NULL THEN N'Y'
    WHEN n.kind = N'PROC'  AND OBJECT_ID(n.obj, N'P') IS NOT NULL THEN N'Y'
    WHEN n.kind = N'FN'    AND OBJECT_ID(n.obj) IS NOT NULL THEN N'Y'
    ELSE N'N' END
FROM need n
ORDER BY present, n.kind, n.obj;

INSERT INTO #miss(kind, name)
SELECT N'STRUCT', n.obj
FROM (VALUES
  (N'dbo.mUsr'),(N'dbo.mCompany'),(N'dbo.mCage'),(N'dbo.mFunction'),
  (N'dbo.mRoleFunction'),(N'spa.ProcessLogin'),(N'spq.GetLoginInfo'),(N'dbo.fnUTC8Now')
) n(obj)
WHERE OBJECT_ID(n.obj) IS NULL;

/* ---------- 通用 COUNT 宏逻辑 ---------- */
DECLARE @items TABLE (
  sec varchar(20), item varchar(80), expr nvarchar(400), need_min bigint, note nvarchar(200)
);

INSERT INTO @items(sec, item, expr, need_min, note) VALUES
-- LOGIN / ORG
('LOGIN', 'mUsr',                   N'SELECT COUNT(*) FROM dbo.mUsr', 1, N'登录用户；0=E4'),
('LOGIN', 'mUsr_ACTIVE',            N'SELECT COUNT(*) FROM dbo.mUsr WHERE wStatus=''ACTIVE''', 1, N'ACTIVE 用户'),
('LOGIN', 'mUsr_pass_len_ok',       N'SELECT COUNT(*) FROM dbo.mUsr WHERE LEN(ISNULL(wPass,''''))>=20', 1, N'像哈希长度；非明文'),
('LOGIN', 'mRole',                  N'SELECT COUNT(*) FROM dbo.mRole', 1, N'角色'),
('LOGIN', 'mFunction',              N'SELECT COUNT(*) FROM dbo.mFunction', 100, N'功能/版面权限码'),
('LOGIN', 'mFunction_MENU',         N'SELECT COUNT(*) FROM dbo.mFunction WHERE wActionType=''MENU''', 10, N'菜单项'),
('LOGIN', 'mRoleFunction',          N'SELECT COUNT(*) FROM dbo.mRoleFunction', 10, N'角色授权'),
('LOGIN', 'mSysTable',              N'SELECT COUNT(*) FROM dbo.mSysTable', 1, N'系统参数/哨兵'),
('ORG',   'mCompany',               N'SELECT COUNT(*) FROM dbo.mCompany', 1, N'场馆/公司'),
('ORG',   'mCage',                  N'SELECT COUNT(*) FROM dbo.mCage', 1, N'厅柜'),
('ORG',   'mCompanyLineGrp',        N'SELECT COUNT(*) FROM dbo.mCompanyLineGrp', 0, N'线组；外线登录需要'),
('ORG',   'mChip',                  N'SELECT COUNT(*) FROM dbo.mChip', 1, N'码种'),
('ORG',   'mSettlePeriod',          N'SELECT COUNT(*) FROM dbo.mSettlePeriod', 1, N'码期'),
('ORG',   'eCompShift',             N'SELECT COUNT(*) FROM dbo.eCompShift', 1, N'班次；列表日期窗'),
('ORG',   'mCurrency',              N'SELECT COUNT(*) FROM dbo.mCurrency', 1, N'币种'),
-- BIZ
('BIZ',   'mAgent',                 N'SELECT COUNT(*) FROM dbo.mAgent', 1, N'户口总行（含过数卡）'),
('BIZ',   'mAgent_AGENT',           N'SELECT COUNT(*) FROM dbo.mAgent WHERE wType=''AGENT'' OR (ISNULL(wType,'''')='''' AND wAgentCode NOT LIKE N''%卡%'')', 1, N'业务户口（粗估）'),
('BIZ',   'mAgentLevel',            N'SELECT COUNT(*) FROM dbo.mAgentLevel', 0, N'层级；转码查询 INNER 可能要'),
('BIZ',   'mAgentBal',              N'SELECT COUNT(*) FROM dbo.mAgentBal', 0, N'余额缓存'),
('BIZ',   'eRollTran',              N'SELECT COUNT(*) FROM dbo.eRollTran', 1, N'转码头；0=转码查询空'),
('BIZ',   'eRollTranDtl',           N'SELECT COUNT(*) FROM dbo.eRollTranDtl', 1, N'转码明细'),
('BIZ',   'eRollTranDtlRatio',      N'SELECT COUNT(*) FROM dbo.eRollTranDtlRatio', 1, N'转码比例；GetRollEnq INNER'),
('BIZ',   'eIOUTran',               N'SELECT COUNT(*) FROM dbo.eIOUTran', 1, N'借贷；MARKERLST'),
('BIZ',   'eIOUTran_O',             N'SELECT COUNT(*) FROM dbo.eIOUTran WHERE wStatus=''O''', 0, N'未结借贷'),
('BIZ',   'eSpecialIOUTran',        N'SELECT COUNT(*) FROM dbo.eSpecialIOUTran', 0, N'特殊贷 F/Y'),
('BIZ',   'eChipTran',              N'SELECT COUNT(*) FROM dbo.eChipTran', 1, N'码房流水总'),
('BIZ',   'eChipTran_I',            N'SELECT COUNT(*) FROM dbo.eChipTran WHERE wType=''I''', 0, N'存单'),
('BIZ',   'eChipTran_B',            N'SELECT COUNT(*) FROM dbo.eChipTran WHERE wType=''B''', 0, N'存卡'),
('BIZ',   'eCapitalTran_Hold',      N'SELECT COUNT(*) FROM dbo.eCapitalTran WHERE wType=''H'' AND wTranType=''CS'' AND wStatus=''O''', 0, N'持码 Hold'),
('BIZ',   'eCapitalTran_Freeze',    N'SELECT COUNT(*) FROM dbo.eCapitalTran WHERE wType=''F'' AND wTranType=''CS'' AND wStatus=''O''', 0, N'冻结 Freeze'),
('BIZ',   'eCreditTran_O',          N'SELECT COUNT(*) FROM dbo.eCreditTran WHERE wStatus=''O''', 0, N'批额未失效'),
('BIZ',   'eRollingCentre',         N'SELECT COUNT(*) FROM dbo.eRollingCentre', 0, N'一条龙中心'),
('BIZ',   'eRollingCentreDtl',      N'SELECT COUNT(*) FROM dbo.eRollingCentreDtl', 0, N'一条龙明细'),
('BIZ',   'mRollType',              N'SELECT COUNT(*) FROM dbo.mRollType', 0, N'转码类型 C/I'),
('BIZ',   'mRollCombo',             N'SELECT COUNT(*) FROM dbo.mRollCombo', 0, N'转码组合；SetRolling 要'),
-- CFG / SMS
('CFG',   'mParam',                 N'SELECT COUNT(*) FROM dbo.mParam', 0, N'报表参数'),
('CFG',   'mLookUp',                N'SELECT COUNT(*) FROM dbo.mLookUp', 0, N'字典'),
('CFG',   'eSMS',                   N'SELECT COUNT(*) FROM dbo.eSMS', 0, N'短信主表；Enquiry 旁证'),
('CFG',   'eSMSDtl',                N'SELECT COUNT(*) FROM dbo.eSMSDtl', 0, N'短信明细'),
('CFG',   'eUsrSMSTel',             N'SELECT COUNT(*) FROM dbo.eUsrSMSTel', 0, N'发送对象本；0=不能真发'),
('CFG',   'mPrintoutAlign',         N'SELECT COUNT(*) FROM dbo.mPrintoutAlign', 0, N'打印对齐');

DECLARE @sec varchar(20), @item varchar(80), @expr nvarchar(400), @need bigint, @note nvarchar(200);
DECLARE @sev varchar(10);

DECLARE c CURSOR LOCAL FAST_FORWARD FOR
  SELECT sec, item, expr, need_min, note FROM @items;
OPEN c;
FETCH NEXT FROM c INTO @sec, @item, @expr, @need, @note;
WHILE @@FETCH_STATUS = 0
BEGIN
  SET @n = NULL;
  SET @sev = N'MISS';
  BEGIN TRY
    -- 若表达式引用的对象不存在会失败
    SET @sql = N'SET @o = (' + @expr + N');';
    EXEC sp_executesql @sql, N'@o bigint OUTPUT', @o = @n OUTPUT;
    IF @n IS NULL SET @n = 0;
    IF @n >= @need AND @need > 0 SET @sev = N'OK';
    ELSE IF @n >= @need AND @need = 0 AND @n > 0 SET @sev = N'OK';
    ELSE IF @n >= @need AND @need = 0 AND @n = 0 SET @sev = N'WARN'; -- 可选
    ELSE IF @n = 0 AND @need > 0 SET @sev = N'GAP';
    ELSE IF @n > 0 AND @n < @need SET @sev = N'WARN';
    ELSE SET @sev = N'OK';
  END TRY
  BEGIN CATCH
    SET @n = NULL;
    SET @sev = N'MISS';
    SET @note = LEFT(ISNULL(@note,N'') + N' | ' + ERROR_MESSAGE(), 200);
  END CATCH

  INSERT INTO #chk(sec, item, cnt, need_min, severity, note)
  VALUES (@sec, @item, @n, @need, @sev, @note);

  FETCH NEXT FROM c INTO @sec, @item, @expr, @need, @note;
END
CLOSE c; DEALLOCATE c;

/* 用户样例（无完整哈希） */
PRINT N'========== [B1] 用户样例（密码只显示长度）==========';
IF OBJECT_ID(N'dbo.mUsr') IS NOT NULL
  SELECT TOP 20
    wUsrId, wCompNo, wCageCodeIn, wRoleCd, wStatus, wFailCnt,
    pass_len = LEN(ISNULL(wPass, N'')),
    has_action = CASE WHEN LEN(ISNULL(wActionCode, N'')) > 0 THEN N'Y' ELSE N'N' END,
    wCName, wLineGrp
  FROM dbo.mUsr
  ORDER BY wCompNo, wUsrId;
ELSE
  PRINT N'mUsr 不存在';

PRINT N'========== [B2] COUNT 清单 ==========';
SELECT sec, item, cnt, need_min, severity, note
FROM #chk
ORDER BY
  CASE severity WHEN 'MISS' THEN 0 WHEN 'GAP' THEN 1 WHEN 'WARN' THEN 2 ELSE 3 END,
  sec, item;

/* 多库连通（同实例） */
PRINT N'========== [B3] 附属库（同实例名探测）==========';
SELECT
  db_name = d.name,
  state_desc = d.state_desc,
  has_PitShift = CASE WHEN d.name = N'SUNERP' AND OBJECT_ID(N'SUNERP.dbo.PitShift') IS NOT NULL THEN N'Y'
                      WHEN d.name = N'SUNERP' THEN N'N' ELSE N'-' END
FROM sys.databases d
WHERE d.name IN (N'SUNERP', N'CRM', N'RollsMary_Operate', N'RollsMary_Archive',
                 N'RollsMary_Sync', N'RollexAcct', N'Rollex_Operate')
ORDER BY d.name;

-- Sync eTableLog
IF DB_ID(N'RollsMary_Sync') IS NOT NULL
BEGIN
  IF OBJECT_ID(N'RollsMary_Sync.dbo.eTableLog') IS NOT NULL
    SELECT N'RollsMary_Sync.eTableLog' item, COUNT(*) cnt FROM RollsMary_Sync.dbo.eTableLog;
  ELSE
    SELECT N'RollsMary_Sync.eTableLog' item, cnt = NULL, note = N'表不存在（登录写审计可能 3616）';
END
ELSE
  SELECT N'RollsMary_Sync' item, note = N'库不存在（登录写审计可能失败）';

-- RollexAcct sample
IF DB_ID(N'RollexAcct') IS NOT NULL AND OBJECT_ID(N'RollexAcct.dbo.GlCoa') IS NOT NULL
  SELECT N'RollexAcct.GlCoa' item, COUNT(*) cnt FROM RollexAcct.dbo.GlCoa;
IF DB_ID(N'CRM') IS NOT NULL
  SELECT N'CRM.user_tables' item, COUNT(*) cnt FROM CRM.sys.tables WHERE type='U';

/* 业务键对齐抽检 */
PRINT N'========== [B4] 键对齐抽检 ==========';
IF OBJECT_ID(N'dbo.mUsr') IS NOT NULL AND OBJECT_ID(N'dbo.mCompany') IS NOT NULL
BEGIN
  SELECT
    orphan_usr_comp = (
      SELECT COUNT(*) FROM dbo.mUsr u
      WHERE NOT EXISTS (SELECT 1 FROM dbo.mCompany c WHERE c.wCompNo = u.wCompNo)
    ),
    orphan_usr_cage = (
      SELECT COUNT(*) FROM dbo.mUsr u
      WHERE ISNULL(u.wCageCodeIn, N'') <> N''
        AND NOT EXISTS (SELECT 1 FROM dbo.mCage g WHERE g.wCageCodeIn = u.wCageCodeIn)
    );
END

IF OBJECT_ID(N'dbo.eRollTran') IS NOT NULL AND OBJECT_ID(N'dbo.mAgent') IS NOT NULL
  SELECT
    roll_orphan_agent = (
      SELECT COUNT(*) FROM dbo.eRollTran r
      WHERE NOT EXISTS (SELECT 1 FROM dbo.mAgent a WHERE a.wAgentCodeIn = r.wAgentCodeIn)
    );

IF OBJECT_ID(N'dbo.eIOUTran') IS NOT NULL AND OBJECT_ID(N'dbo.mAgent') IS NOT NULL
  SELECT
    iou_orphan_agent = (
      SELECT COUNT(*) FROM dbo.eIOUTran r
      WHERE NOT EXISTS (SELECT 1 FROM dbo.mAgent a WHERE a.wAgentCodeIn = r.wAgentCodeIn)
    );

/* Chip Guid STC 提示（GetChipTran 默认 IsSysTran=N） */
IF OBJECT_ID(N'dbo.eChipTran') IS NOT NULL
  SELECT
    chip_total = COUNT(*),
    chip_guid_has_STC_or_CTC = SUM(CASE WHEN CHARINDEX('STC', ISNULL(wGuid,''))>0 OR CHARINDEX('CTC', ISNULL(wGuid,''))>0 THEN 1 ELSE 0 END),
    chip_may_hidden_by_IsSysTranN = SUM(CASE WHEN CHARINDEX('STC', ISNULL(wGuid,''))=0 AND CHARINDEX('CTC', ISNULL(wGuid,''))=0 THEN 1 ELSE 0 END)
  FROM dbo.eChipTran;

PRINT N'========== [C] 缺口汇总（MISS/GAP/WARN）==========';
SELECT sec, item, cnt, need_min, severity, note
FROM #chk
WHERE severity IN ('MISS', 'GAP', 'WARN')
ORDER BY CASE severity WHEN 'MISS' THEN 0 WHEN 'GAP' THEN 1 ELSE 2 END, sec, item;

SELECT
  miss_objects = (SELECT COUNT(*) FROM #miss),
  gap_rows     = (SELECT COUNT(*) FROM #chk WHERE severity = 'GAP'),
  warn_rows    = (SELECT COUNT(*) FROM #chk WHERE severity = 'WARN'),
  ok_rows      = (SELECT COUNT(*) FROM #chk WHERE severity = 'OK');

PRINT N'';
PRINT N'---- 读法 ----';
PRINT N'MISS = 表/对象不存在 → 先部署结构';
PRINT N'GAP  = 关键但 COUNT 低于建议最小 → 登录/列表会空或失败';
PRINT N'WARN = 可选数据为 0 或偏少 → 不挡登录，挡对应模块';
PRINT N'OK   = 达到建议最小行数';
PRINT N'';
PRINT N'登录最小: mUsr ACTIVE + 哈希密码 + mCompany/mCage + mFunction/mRoleFunction + ProcessLogin';
PRINT N'业务列表: 对应 eRoll/eIOU/eChip/eCapital/eRollingCentre 等有行 + 过滤对齐';
PRINT N'真完整业务世界: 需要外部 bak/有数库，本脚本只报告缺口不造数';
PRINT N'========== 结束 ==========';

-- 可选：把汇总结果再给一张「一句话结论」
SELECT
  conclusion =
    CASE
      WHEN EXISTS (SELECT 1 FROM #miss) THEN N'结构未齐：先补表/SP（见 MISS）'
      WHEN EXISTS (SELECT 1 FROM #chk WHERE item IN ('mUsr_ACTIVE','mUsr') AND severity IN ('GAP','MISS'))
        THEN N'缺登录用户：补 mUsr（ACTIVE+哈希）才能 ProcessLogin'
      WHEN EXISTS (SELECT 1 FROM #chk WHERE item IN ('mCompany','mCage') AND severity IN ('GAP','MISS'))
        THEN N'缺组织主数据：补 mCompany/mCage'
      WHEN EXISTS (SELECT 1 FROM #chk WHERE item IN ('mFunction','mRoleFunction') AND severity IN ('GAP','MISS'))
        THEN N'缺菜单权限：补 mFunction/mRoleFunction，否则登上无菜单'
      WHEN EXISTS (SELECT 1 FROM #chk WHERE sec='BIZ' AND item IN ('mAgent','eRollTran','eIOUTran','eChipTran') AND severity='GAP')
        THEN N'能谈登录结构，但业务事实偏空：列表会 E1（转码/借贷/码房）'
      ELSE N'登录脊柱数据大致具备；请看 WARN 对应模块是否够用'
    END;
GO
