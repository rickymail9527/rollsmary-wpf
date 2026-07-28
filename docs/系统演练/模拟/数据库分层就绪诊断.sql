-- ============================================================
-- 数据库分层就绪诊断 L-DB0 … L-DB6（在目标 RollsMary 库执行）
-- docs/系统演练/模拟/数据库分层就绪诊断.sql
-- 把每层 PASS/FAIL 贴回 Agent；勿贴密码哈希全文
--
-- 干净库 / 刚部署结构：请先跑「结构就绪诊断.sql」（对象存在性，缺表不炸）
-- 本脚本在缺表时会于 L-DB2 起失败——适合结构已齐后的数据层检查
-- ============================================================

SET NOCOUNT ON;

PRINT '==== L-DB0 连通 ===='
SELECT @@SERVERNAME AS server_name, DB_NAME() AS db_name, SYSTEM_USER AS login_name,
       SYSDATETIME() AS local_now;

PRINT '==== L2c 捷径提示 ===='
PRINT '结构-only / 干净库请优先：docs/系统演练/模拟/结构就绪诊断.sql';
SELECT
  (SELECT COUNT(*) FROM sys.tables WHERE is_ms_shipped = 0) AS table_cnt,
  (SELECT COUNT(*) FROM sys.procedures WHERE is_ms_shipped = 0) AS proc_cnt,
  CASE WHEN OBJECT_ID(N'dbo.mUsr') IS NULL THEN N'MISSING' ELSE N'OK' END AS mUsr_obj,
  CASE WHEN OBJECT_ID(N'spa.ProcessLogin') IS NULL THEN N'MISSING' ELSE N'OK' END AS ProcessLogin_obj;

PRINT '==== L-DB1 结构/函数 ===='
SELECT
  OBJECT_ID('dbo.mUsr') AS mUsr,
  OBJECT_ID('dbo.mCompany') AS mCompany,
  OBJECT_ID('dbo.mCage') AS mCage,
  OBJECT_ID('dbo.mCompanyLineGrp') AS mCompanyLineGrp,
  OBJECT_ID('dbo.mSysTable') AS mSysTable,
  OBJECT_ID('dbo.mRole') AS mRole,
  OBJECT_ID('dbo.mFunction') AS mFunction,
  OBJECT_ID('dbo.mRoleFunction') AS mRoleFunction,
  OBJECT_ID('dbo.eCompShift') AS eCompShift,
  OBJECT_ID('dbo.mSettlePeriod') AS mSettlePeriod,
  OBJECT_ID('dbo.fnUTC8Now') AS fnUTC8Now,
  OBJECT_ID('spa.ProcessLogin') AS spa_ProcessLogin,
  OBJECT_ID('spq.GetLoginInfo') AS spq_GetLoginInfo,
  OBJECT_ID('spq.GetRoleFunctionList') AS spq_GetRoleFunctionList;

BEGIN TRY SELECT dbo.fnUTC8Now() AS utc8_now; END TRY
BEGIN CATCH SELECT ERROR_MESSAGE() AS fnUTC8Now_err; END CATCH

PRINT '==== L-DB2 登录主数据 ===='
SELECT COUNT(*) AS mUsr_all FROM dbo.mUsr;
SELECT COUNT(*) AS mUsr_active_gate
FROM dbo.mUsr mu
WHERE mu.wStatus = 'ACTIVE'
  AND ISNULL(mu.wTerminationDate, '2099-12-31') >= COALESCE((SELECT dbo.fnUTC8Now()), GETDATE())
  AND ISNULL(mu.wFailCnt, 0) < 99;

SELECT TOP 10 wUsrId, wStatus, wFailCnt, wCompNo, wCageCodeIn, wLineGrp, wRoleCd, wDomain,
       LEN(ISNULL(wPass,'')) AS wPass_len
FROM dbo.mUsr
WHERE wStatus = 'ACTIVE'
ORDER BY wUsrId;

PRINT '==== L-DB3 哨兵公司厅柜 ===='
SELECT wItemCode, wValue, wType, wCompNo
FROM dbo.mSysTable
WHERE wType = 'SYS' AND wItemCode IN ('COMPNO','CAGECODEIN','COUNTER_NEED');

SELECT COUNT(*) AS mCompany_cnt FROM dbo.mCompany;
SELECT COUNT(*) AS mCage_cnt FROM dbo.mCage;
SELECT COUNT(*) AS mCurrency_cnt FROM dbo.mCurrency;
SELECT COUNT(*) AS mChip_cnt FROM dbo.mChip;
SELECT COUNT(*) AS mSysTable_sys
FROM dbo.mSysTable WHERE wType IN ('SYS','SYS_SMS','COMP_CTRL');

PRINT '==== L-DB4 菜单权限 ===='
SELECT COUNT(*) AS mRole_cnt FROM dbo.mRole;
SELECT COUNT(*) AS mFunction_A FROM dbo.mFunction WHERE wStatus = 'A';
SELECT COUNT(*) AS mFunction_MENU_A FROM dbo.mFunction WHERE wStatus = 'A' AND wActionType = 'MENU';
SELECT COUNT(*) AS mFunction_ROOT_MENU
FROM dbo.mFunction WHERE wStatus = 'A' AND wActionType = 'MENU' AND wParentCd = 'ROOT';
SELECT COUNT(*) AS mRoleFunction_A FROM dbo.mRoleFunction WHERE wStatus = 'A';
SELECT COUNT(*) AS mFunction_Offline_A FROM dbo.mFunction_Offline WHERE wStatus = 'A';

PRINT '==== L-DB5 班次期间 ===='
SELECT COUNT(*) AS eCompShift_cnt FROM dbo.eCompShift;
SELECT COUNT(*) AS mSettlePeriod_cnt FROM dbo.mSettlePeriod;
SELECT TOP 10 wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wStartDateTime
FROM dbo.eCompShift ORDER BY wDate DESC, wShift DESC;

PRINT '==== L-DB6 SUNERP 跨库 ===='
BEGIN TRY
  SELECT DB_ID(N'SUNERP') AS sunerp_db_id;
END TRY BEGIN CATCH SELECT ERROR_MESSAGE() AS sunerp_id_err; END CATCH

BEGIN TRY
  SELECT TOP 3 CompNo, CageCodeIn, PitDate, EndDT
  FROM SUNERP.dbo.PitShift ORDER BY PitDate DESC;
END TRY BEGIN CATCH SELECT ERROR_MESSAGE() AS pitshift_err; END CATCH

BEGIN TRY
  SELECT SUNERP.dbo.fnShiftCurrEndDT() AS curr_end;
END TRY BEGIN CATCH SELECT ERROR_MESSAGE() AS fn_shift_err; END CATCH

PRINT '==== 规模对照（源控约数：RollsmaryDB 表~551 SP~4109）===='
SELECT
  (SELECT COUNT(*) FROM sys.tables) AS table_cnt,
  (SELECT COUNT(*) FROM sys.procedures) AS proc_cnt;

PRINT '完成：按 L-DB0..6 标记 PASS/FAIL 后贴回'
