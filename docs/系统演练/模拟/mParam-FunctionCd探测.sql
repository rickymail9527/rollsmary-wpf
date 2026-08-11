-- ============================================================
-- mParam 按 FunctionCd 探测（0053 · 报表壳只读）
-- docs/系统演练/模拟/mParam-FunctionCd探测.sql
-- ============================================================
SET NOCOUNT ON;

PRINT '==== P0 规模 ====';
SELECT COUNT(*) AS mParam_n FROM dbo.mParam;
SELECT COUNT(DISTINCT wFunctionCd) AS function_n FROM dbo.mParam;

PRINT '==== P1 按 FunctionCd（与清单同构）====';
;WITH base AS (
  SELECT wFunctionCd,
    COUNT(*) AS param_n,
    SUM(CASE WHEN wParamType = 'UC_AGENT' THEN 1 ELSE 0 END) AS uc_agent_n,
    SUM(CASE WHEN wParamType LIKE 'UC_DATE%' OR wParamType = 'DATEPICKER' THEN 1 ELSE 0 END) AS date_n,
    SUM(CASE WHEN wParamType LIKE 'UC_COMP%' OR wParamType = 'UC_DISTIC' THEN 1 ELSE 0 END) AS comp_n
  FROM dbo.mParam
  GROUP BY wFunctionCd
)
SELECT b.wFunctionCd, b.param_n, b.uc_agent_n, b.date_n, b.comp_n,
  CASE WHEN EXISTS (
    SELECT 1 FROM dbo.mFunction mf
    WHERE mf.wFunctionCd = b.wFunctionCd AND mf.wStatus = 'A' AND mf.wActionType = 'REPORT'
  ) THEN 1 ELSE 0 END AS fn_report,
  CASE WHEN EXISTS (
    SELECT 1 FROM dbo.mFunction mf
    INNER JOIN dbo.mRoleFunction mrf
      ON mrf.wFunctionCd = mf.wFunctionCd AND mrf.wActionType = mf.wActionType AND mrf.wStatus = 'A'
    INNER JOIN dbo.mUsr mu
      ON mu.wRoleCd = mrf.wRoleCd AND mu.wUsrId = 'admin' AND mu.wStatus = 'ACTIVE'
    WHERE mf.wFunctionCd = b.wFunctionCd AND mf.wStatus = 'A'
  ) THEN 1 ELSE 0 END AS admin_rf
FROM base b
ORDER BY b.param_n DESC, b.wFunctionCd;

PRINT '==== P2 控件类型 / SourceType ====';
SELECT wParamType, COUNT(*) n FROM dbo.mParam GROUP BY wParamType ORDER BY n DESC;
SELECT ISNULL(wSourceType, 'NULL') src, COUNT(*) n FROM dbo.mParam GROUP BY wSourceType ORDER BY n DESC;

PRINT '==== P3 GetParamList 样例 RMARKERRPT ====';
DECLARE @msg nvarchar(200);
BEGIN TRY
  EXEC spq.GetParamList @pFunctionCd = 'RMARKERRPT', @pMsg = @msg OUTPUT;
  SELECT 'GetParamList' AS sp, @msg AS msg;
END TRY
BEGIN CATCH
  SELECT 'GetParamList_ERR' AS sp, ERROR_MESSAGE() AS msg;
END CATCH

PRINT '==== P4 户口依赖 vs mAgent ====';
SELECT
  (SELECT COUNT(DISTINCT wFunctionCd) FROM dbo.mParam WHERE wParamType = 'UC_AGENT') AS funcs_need_agent,
  (SELECT COUNT(*) FROM dbo.mAgent) AS mAgent_n;

PRINT '==== P5 REPORT 菜单有、mParam 无（差集 TOP）====';
SELECT TOP 40 mf.wFunctionCd, mf.wActionType, mf.wParentCd
FROM dbo.mFunction mf
WHERE mf.wStatus = 'A'
  AND mf.wActionType IN ('REPORT', 'REPORTGRP')
  AND NOT EXISTS (SELECT 1 FROM dbo.mParam p WHERE p.wFunctionCd = mf.wFunctionCd)
ORDER BY mf.wFunctionCd;

PRINT '==== 完成：见 mParam-FunctionCd只读地图.md ====';
GO
