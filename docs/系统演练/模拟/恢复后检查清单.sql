-- 恢复后检查清单（在远程库 SSMS 执行，结果贴回演练循环）
-- 不修改业务源码；本文件仅 docs 内文档。
-- 更完整分层：见 数据库分层就绪诊断.sql

SELECT @@SERVERNAME AS srv, DB_NAME() AS db, SYSTEM_USER AS login_name;

SELECT
  (SELECT COUNT(*) FROM sys.tables) AS table_cnt,
  (SELECT COUNT(*) FROM sys.procedures) AS proc_cnt;

-- 登录关键表（不存在会报错，说明结构未恢复完）
SELECT 'mUsr' AS t, COUNT(*) AS cnt FROM dbo.mUsr
UNION ALL SELECT 'mCompany', COUNT(*) FROM dbo.mCompany
UNION ALL SELECT 'mCage', COUNT(*) FROM dbo.mCage
UNION ALL SELECT 'mCompanyLineGrp', COUNT(*) FROM dbo.mCompanyLineGrp;

-- 若 eCompShift 存在：
-- SELECT 'eCompShift', COUNT(*) FROM dbo.eCompShift;

-- ACTIVE 用户抽样（勿在不安全渠道贴密码哈希）
SELECT TOP 5 wUsrId, wStatus, wCompNo, wCageCodeIn, wLineGrp, wFailCnt, wDomain
FROM dbo.mUsr
WHERE wStatus = 'ACTIVE'
ORDER BY wUsrId;
