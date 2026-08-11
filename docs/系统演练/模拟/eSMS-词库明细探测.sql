-- ============================================================
-- eSMS 词库 + 明细只读探测（0052 · 勿外发 Tel/正文）
-- docs/系统演练/模拟/eSMS-词库明细探测.sql
-- ============================================================
SET NOCOUNT ON;

PRINT '==== C0 词库/附属 COUNT ====';
SELECT t, n FROM (
  SELECT 'eSMS' t, COUNT(*) n FROM eSMS UNION ALL
  SELECT 'eSMSDtl', COUNT(*) FROM eSMSDtl UNION ALL
  SELECT 'eSMSMessage', COUNT(*) FROM eSMSMessage UNION ALL
  SELECT 'mSMSLexL1', COUNT(*) FROM mSMSLexL1 UNION ALL
  SELECT 'mSMSLexL2', COUNT(*) FROM mSMSLexL2 UNION ALL
  SELECT 'mSMSLexL3', COUNT(*) FROM mSMSLexL3 UNION ALL
  SELECT 'mSMSLanguage', COUNT(*) FROM mSMSLanguage UNION ALL
  SELECT 'eUsrSMSTel', COUNT(*) FROM eUsrSMSTel UNION ALL
  SELECT 'mUsrSMSGroup', COUNT(*) FROM mUsrSMSGroup UNION ALL
  SELECT 'eUsrSMSGroupSet', COUNT(*) FROM eUsrSMSGroupSet UNION ALL
  SELECT 'mSpecialSMSSet', COUNT(*) FROM mSpecialSMSSet UNION ALL
  SELECT 'mSMSManageTel', COUNT(*) FROM mSMSManageTel UNION ALL
  SELECT 'mParam', COUNT(*) FROM mParam UNION ALL
  SELECT 'mPrintoutAlign', COUNT(*) FROM mPrintoutAlign
) x ORDER BY t;

PRINT '==== C1 Lex 类型维 ====';
SELECT 'L1_types' k, COUNT(DISTINCT wTemplateType) n FROM mSMSLexL1
UNION ALL SELECT 'L2_types', COUNT(DISTINCT wTemplateType) FROM mSMSLexL2
UNION ALL SELECT 'L3_types', COUNT(DISTINCT wTemplateType) FROM mSMSLexL3
UNION ALL SELECT 'Lang_types', COUNT(DISTINCT wTemplateType) FROM mSMSLanguage;

SELECT TOP 15 wTemplateType, COUNT(*) n FROM mSMSLexL1 GROUP BY wTemplateType ORDER BY n DESC;
SELECT TOP 10 wLang, COUNT(*) n FROM mSMSLexL1 GROUP BY wLang ORDER BY n DESC;

PRINT '==== C2 明细 SP（只取元数据列意识；结果含敏感字段请本地丢弃）====';
DECLARE @rid bigint =
  (SELECT TOP 1 s.RowID FROM eSMS s
   INNER JOIN eSMSDtl d ON d.wRefRowID = s.RowID
   ORDER BY s.wCurDateTime DESC);

SELECT @rid AS sample_rid, (SELECT COUNT(*) FROM eSMSDtl WHERE wRefRowID = @rid) AS dtl_n;

-- 仅计数：是否有返回
DECLARE @cnt int = 0;
BEGIN TRY
  CREATE TABLE #d (
    RowID bigint, wRefRowID bigint, wAgentCodeIn varchar(20), wTel varchar(50),
    wSendDateTime datetime2, wStatus varchar(5), wTranID varchar(10),
    wReportDateTime datetime2, wDoneDateTime datetime2, wLang varchar(10),
    wSeqNo varchar(40), wAppsID varchar(40), wAppsStatus varchar(10),
    wAppReadStatus varchar(10), wSendSMS varchar(5), wSMSProvider varchar(30),
    wRecordCount int
  );
  INSERT INTO #d EXEC spq.GetSMSDtlById @pRowId = @rid;
  SELECT 'GetSMSDtlById' sp, COUNT(*) rows_n FROM #d;
  -- 脱敏摘要：有无电话 / 状态分布
  SELECT
    SUM(CASE WHEN ISNULL(wTel, '') = '' THEN 0 ELSE 1 END) AS tel_nonempty,
    SUM(CASE WHEN ISNULL(wTel, '') = '' THEN 1 ELSE 0 END) AS tel_empty,
    MIN(wStatus) AS status_sample
  FROM #d;
END TRY
BEGIN CATCH
  SELECT 'GetSMSDtlById_ERR' sp, ERROR_NUMBER() rows_n;
END CATCH

BEGIN TRY
  CREATE TABLE #d2 (
    RowID bigint, wRefRowID bigint, wAgentCodeIn varchar(20), wTel varchar(50),
    wSendDateTime datetime2, wStatus varchar(5), wTranID varchar(10),
    wReportDateTime datetime2, wDoneDateTime datetime2, wLang varchar(10),
    wSeqNo varchar(40), wAppsID varchar(40), wAppsStatus varchar(10),
    wAppReadStatus varchar(10), wSendSMS varchar(5), wSMSProvider varchar(30),
    wSource varchar(30), wRecordCount int
  );
  INSERT INTO #d2 EXEC spq.GetSMSDtl @pRefRowID = @rid, @pSource = 'RollsMary';
  SELECT 'GetSMSDtl' sp, COUNT(*) rows_n FROM #d2;
END TRY
BEGIN CATCH
  SELECT 'GetSMSDtl_ERR' sp, ERROR_NUMBER() rows_n;
END CATCH

PRINT '==== C3 完成：见 eSMS-词库明细只读地图.md ====';
GO
