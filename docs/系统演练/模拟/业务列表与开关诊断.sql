-- ============================================================
-- mSysTable 开关 + 样例业务键存在性（在 RollsMary 库执行）
-- docs/系统演练/模拟/业务列表与开关诊断.sql
-- ============================================================

PRINT '==== T0 环境 ====';
SELECT @@SERVERNAME, DB_NAME();

PRINT '==== T1 mSysTable 按 Type ====';
SELECT wType, COUNT(*) AS cnt FROM dbo.mSysTable GROUP BY wType ORDER BY cnt DESC;

PRINT '==== T2 关键开关 ====';
SELECT wItemCode, wValue, wType, wCompNo, wLocationGrp
FROM dbo.mSysTable
WHERE wItemCode IN (
  'COMPNO','CAGECODEIN','COUNTER_NEED',
  'IS_ENABLE_CRM','ACCESS_CODE','DB_CONNECT','SIGNAL_R_URL',
  'COMPANY_GROUP_ID','COMPANY_GROUP','IS_SHOW_IOU_MARKER_M',
  'SHR_MODE','IS_ENABLE_COMPGROUP_ROLLINGSHARE',
  'PROPS_CHIP_ACCT','PROPS_CHIP_ACCT_SCMV3',
  'ALLOW_QR_SCAN','UPDATE_ENDPOINT'
)
ORDER BY wItemCode, wCompNo;

PRINT '==== T3 样例公司/厅柜是否存在 ====';
SELECT wCompNo, wCName FROM dbo.mCompany WHERE wCompNo IN (10,19,29,31,33);
SELECT wCompNo, wCageCodeIn, wCName FROM dbo.mCage
WHERE wCageCodeIn IN ('1000000001','1900000001','3300000001');

PRINT '==== T4 代理/转码相关规模（表不存在会报错，按实际库调整）====';
BEGIN TRY SELECT COUNT(*) AS mAgent FROM dbo.mAgent; END TRY BEGIN CATCH SELECT ERROR_MESSAGE() AS mAgent_err; END CATCH
BEGIN TRY SELECT COUNT(*) AS eCompShift FROM dbo.eCompShift; END TRY BEGIN CATCH SELECT ERROR_MESSAGE() err; END CATCH

PRINT '==== T5 注释 exec 提示：转码请在有数库手工跑 GetRollEnq（参数极长，见技能文档）====';
-- 示例骨架（按需取消注释并改参）：
-- EXEC spq.GetRollEnq @pAgentCodeIn='', @pCompNo='10', @pCageCodeIn='1000000001',
--   @pFromDate='2014-04-01', @pToDate='2014-04-30', @pYearMth='', @pLocationGrp='mac01';

PRINT '完成';
