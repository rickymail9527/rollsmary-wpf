-- ============================================================
-- eSMS / GetSMS 只读探测（自治闭环 · 非生产）
-- docs/系统演练/模拟/eSMS-GetSMS探测.sql
-- 背景：仓内 2015 SMS 残留；UI 默认近 3 天窗会查到 0
-- 警告：eSMS.wMessage / 电话可能含未脱敏信息 → 勿外发原始结果
-- ============================================================
SET NOCOUNT ON;

PRINT '==== S0 环境 ====';
SELECT @@SERVERNAME AS srv, DB_NAME() AS db,
  OBJECT_ID('dbo.eSMS') AS eSMS,
  OBJECT_ID('arch.vwSMS') AS arch_vw,
  OBJECT_ID('SUNERP.dbo.SMS') AS sun_sms;

PRINT '==== S1 COUNT / 日期窗 ====';
SELECT 'eSMS' t, COUNT(*) n FROM dbo.eSMS
UNION ALL SELECT 'eSMSDtl', COUNT(*) FROM dbo.eSMSDtl
UNION ALL SELECT 'eSMSMessage', COUNT(*) FROM dbo.eSMSMessage
UNION ALL SELECT 'SUNERP.SMS', COUNT(*) FROM SUNERP.dbo.SMS
UNION ALL SELECT 'arch.vwSMS', COUNT(*) FROM arch.vwSMS;

SELECT MIN(wCurDateTime) AS min_dt, MAX(wCurDateTime) AS max_dt FROM dbo.eSMS;

PRINT '==== S2 类型 TOP / 公司 TOP / 状态 ====';
SELECT TOP 15 wType, COUNT(*) n FROM dbo.eSMS GROUP BY wType ORDER BY n DESC;
SELECT TOP 10 wCompNo, COUNT(*) n FROM dbo.eSMS GROUP BY wCompNo ORDER BY n DESC;
SELECT wStatus, COUNT(*) n FROM dbo.eSMS GROUP BY wStatus ORDER BY n DESC;

PRINT '==== S3 GetSMS 模式（只取 wCnt / 页行数，不打印正文）====';
-- 结果列：RowID, wCurDateTime, wType, wMessage, wStatus, wSendType, wSource, wCnt
DECLARE @f2015 datetime2 = '2015-05-01';
DECLARE @t2017 datetime2 = '2017-06-10';
DECLARE @f3 datetime2 = DATEADD(day, -3, CAST(GETDATE() AS date));
DECLARE @t1 datetime2 = DATEADD(day, 1, CAST(GETDATE() AS date));

CREATE TABLE #probe (
  lab varchar(40),
  page_rows int,
  total_wCnt int,
  sample_type varchar(50)
);

CREATE TABLE #page (
  RowID bigint,
  wCurDateTime datetime2(7),
  wType varchar(50),
  wMessage nvarchar(max),
  wStatus varchar(10),
  wSendType varchar(20),
  wSource varchar(30),
  wCnt int
);

DECLARE @lab varchar(40), @from datetime2, @to datetime2, @spec varchar(1), @smsType varchar(30), @comp int;

DECLARE c CURSOR LOCAL FAST_FORWARD FOR
SELECT * FROM (VALUES
  ('wide_N_normal',     @f2015, @t2017, 'N', '',            0),
  ('ui_3day_today_N',   @f3,    @t1,    'N', '',            0),
  ('wide_Y_pct',        @f2015, @t2017, 'Y', '%%',          0),
  ('telb',              @f2015, @t2017, 'Y', '%SMS_TELB_%', 0),
  ('operate',           @f2015, @t2017, 'Y', 'SMS_OPERATE_%',0),
  ('foreign',           @f2015, @t2017, 'Y', 'SMS_FOREIGN_%',0),
  ('crm',               @f2015, @t2017, 'Y', '%CRM%',       0),
  ('scmv3',             @f2015, @t2017, 'Y', '%SMS_SCMV3_%',0),
  ('bplay',             @f2015, @t2017, 'Y', 'SMS_BPLAY_%', 0),
  ('comp10_N',          @f2015, @t2017, 'N', '',           10)
) v(lab, f, t, sp, typ, comp);

OPEN c;
FETCH NEXT FROM c INTO @lab, @from, @to, @spec, @smsType, @comp;
WHILE @@FETCH_STATUS = 0
BEGIN
  TRUNCATE TABLE #page;
  BEGIN TRY
    INSERT INTO #page
    EXEC spq.GetSMS
      @pRowID = -1, @pSeqNo = '', @pCompNo = @comp, @pCageCodeIn = '',
      @pAgentCodeIn = '', @pType = '', @pTel = '',
      @pLineGrp = N'', @pAgentLineGrp = N'', @pAgentViewGrp = N'',
      @pFromDateTime = @from, @pToDateTime = @to,
      @pIsSpecialType = @spec, @pSMSType = @smsType,
      @pMessage = N'', @pStatus = '', @pPageNum = 1, @pPageSize = 15, @pSource = '';
    INSERT INTO #probe
    SELECT @lab, COUNT(*), ISNULL(MAX(wCnt), 0), MIN(wType) FROM #page;
  END TRY
  BEGIN CATCH
    INSERT INTO #probe SELECT @lab, -1, -1, LEFT(ERROR_MESSAGE(), 50);
  END CATCH
  FETCH NEXT FROM c INTO @lab, @from, @to, @spec, @smsType, @comp;
END
CLOSE c; DEALLOCATE c;

SELECT * FROM #probe ORDER BY lab;

PRINT '==== S4 菜单 FunctionCd（SMS*）====';
SELECT mf.wFunctionCd, mf.wActionType, mf.wParentCd
FROM dbo.mFunction mf
WHERE mf.wStatus = 'A' AND mf.wFunctionCd LIKE '%SMSENQUIRY%'
ORDER BY mf.wFunctionCd, mf.wActionType;

PRINT '==== 完成：见 模拟/eSMS-Docker只读地图.md · 勿外发 wMessage 原文 ====';
GO
