-- ============================================================
-- GetLoginInfo + 菜单/RoleFunction 探测（自治闭环 · sqlcmd）
-- docs/系统演练/模拟/GetLoginInfo与菜单探测.sql
-- 前置：登录脊柱种子 · ProcessLogin 已 Success · 可选币种最小种子
-- ============================================================
SET NOCOUNT ON;

PRINT '==== G0 环境 ====';
SELECT @@SERVERNAME AS srv, DB_NAME() AS db,
  DB_ID(N'RollsMary_Sync') AS sync_db,
  DB_ID(N'SUNERP') AS sunerp_db;

PRINT '==== G1 COUNT 脊柱 ====';
SELECT t, n FROM (
  SELECT 'mCompany' t, COUNT(*) n FROM mCompany UNION ALL
  SELECT 'mCage', COUNT(*) FROM mCage UNION ALL
  SELECT 'mUsr', COUNT(*) FROM mUsr UNION ALL
  SELECT 'mChip', COUNT(*) FROM mChip UNION ALL
  SELECT 'mSettlePeriod', COUNT(*) FROM mSettlePeriod UNION ALL
  SELECT 'eCompShift', COUNT(*) FROM eCompShift UNION ALL
  SELECT 'mCurrency', COUNT(*) FROM mCurrency UNION ALL
  SELECT 'mCurrencyPeriod', COUNT(*) FROM mCurrencyPeriod UNION ALL
  SELECT 'mAgent', COUNT(*) FROM mAgent UNION ALL
  SELECT 'mFunction_A', COUNT(*) FROM mFunction WHERE wStatus='A' UNION ALL
  SELECT 'mRoleFunction_A', COUNT(*) FROM mRoleFunction WHERE wStatus='A'
) x ORDER BY t;

PRINT '==== G2 GetLoginInfo 哨兵 CompMain=-1 ====';
BEGIN TRY
  EXEC spq.GetLoginInfo
    @pCompMainNo = -1,
    @pCageMainCodeIn = '',
    @pCompNo = -1,
    @pCageCodeIn = '',
    @pLineGrp = N'',
    @pAdj_Date = NULL,
    @pAdj_Shift = NULL,
    @pUsrRid = 0;
END TRY
BEGIN CATCH
  SELECT 'GetLoginInfo_sentry_ERR' AS k, ERROR_NUMBER() AS n, ERROR_MESSAGE() AS m;
END CATCH

PRINT '==== G3 GetLoginInfo 登录后 admin ====';
DECLARE @rid bigint = (SELECT TOP 1 RowID FROM mUsr WHERE wUsrId='admin' AND wCompNo=10 AND wStatus='ACTIVE');
DECLARE @cage varchar(14) = (SELECT TOP 1 wCageCodeIn FROM mUsr WHERE RowID=@rid);
BEGIN TRY
  EXEC spq.GetLoginInfo
    @pCompMainNo = 10,
    @pCageMainCodeIn = @cage,
    @pCompNo = 10,
    @pCageCodeIn = @cage,
    @pLineGrp = N'',
    @pAdj_Date = NULL,
    @pAdj_Shift = NULL,
    @pUsrRid = @rid;
END TRY
BEGIN CATCH
  SELECT 'GetLoginInfo_admin_ERR' AS k, ERROR_NUMBER() AS n, ERROR_MESSAGE() AS m;
END CATCH

PRINT '==== G4 菜单规模（等同 GetRoleFunctionList 条件）====';
DECLARE @u varchar(15) = N'admin';
DECLARE @role varchar(15) = (SELECT TOP 1 wRoleCd FROM mUsr WHERE wUsrId=@u AND wStatus='ACTIVE');
DECLARE @roleRid bigint = (SELECT TOP 1 RowID FROM mRole WHERE wRoleCd=@role);

SELECT @role AS role_cd, @roleRid AS role_rid;

SELECT k, n FROM (
  SELECT 'mFunction_MENU_A' k, COUNT(*) n FROM mFunction WHERE wStatus='A' AND wActionType='MENU' UNION ALL
  SELECT 'mFunction_ROOT_MENU', COUNT(*) FROM mFunction WHERE wStatus='A' AND wActionType='MENU' AND wParentCd='ROOT' UNION ALL
  SELECT 'mRoleFunction_role_A', COUNT(*) FROM mRoleFunction WHERE wStatus='A' AND wRoleRid=@roleRid UNION ALL
  SELECT 'menu_join_admin', COUNT(*) FROM mFunction mf
    INNER JOIN mRoleFunction mrf ON mf.wFunctionCd=mrf.wFunctionCd AND mf.wActionType=mrf.wActionType AND mrf.wRoleRid=@roleRid
    INNER JOIN mUsr mu ON mu.wRoleCd=mrf.wRoleCd AND mu.wUsrId=@u AND mu.wStatus='ACTIVE'
    WHERE mf.wStatus='A' AND mrf.wStatus='A' AND mf.wActionType='MENU' UNION ALL
  SELECT 'GetRoleFunctionList_equiv', COUNT(*) FROM mFunction mf
    INNER JOIN mRoleFunction mrf ON mf.wFunctionCd=mrf.wFunctionCd AND mf.wActionType=mrf.wActionType AND mrf.wRoleRid=@roleRid
    INNER JOIN mUsr mu ON mu.wRoleCd=mrf.wRoleCd AND mu.wUsrId=@u AND mu.wStatus='ACTIVE'
    WHERE mf.wStatus='A' AND mrf.wStatus='A'
) y;

SELECT TOP 20 mf.wParentCd, mf.wFunctionCd, mf.wSort
FROM mFunction mf
INNER JOIN mRoleFunction mrf ON mf.wFunctionCd=mrf.wFunctionCd AND mf.wActionType=mrf.wActionType AND mrf.wRoleRid=@roleRid
INNER JOIN mUsr mu ON mu.wRoleCd=mrf.wRoleCd AND mu.wUsrId=@u AND mu.wStatus='ACTIVE'
WHERE mf.wStatus='A' AND mrf.wStatus='A' AND mf.wActionType='MENU' AND mf.wParentCd='ROOT'
ORDER BY mf.wSort;

PRINT '==== G5 GetRoleFunctionList SP ====';
DECLARE @msg nvarchar(200);
BEGIN TRY
  EXEC spq.GetRoleFunctionList @pUsrId='admin', @pMsg=@msg OUTPUT;
  SELECT 'GetRoleFunctionList_msg' AS k, @msg AS m;
END TRY
BEGIN CATCH
  SELECT 'GetRoleFunctionList_ERR' AS k, ERROR_NUMBER() AS n, ERROR_MESSAGE() AS m;
END CATCH

PRINT '==== G6 SUNERP / SMS 残留 ====';
BEGIN TRY SELECT COUNT(*) AS pitshift_cnt FROM SUNERP.dbo.PitShift; END TRY
BEGIN CATCH SELECT ERROR_MESSAGE() AS pit_err; END CATCH
BEGIN TRY SELECT SUNERP.dbo.fnShiftCurrEndDT() AS curr_end; END TRY
BEGIN CATCH SELECT ERROR_MESSAGE() AS fn_err; END CATCH
BEGIN TRY
  SELECT 'eSMS' t, COUNT(*) n FROM eSMS
  UNION ALL SELECT 'eSMSDtl', COUNT(*) FROM eSMSDtl;
END TRY
BEGIN CATCH SELECT 'eSMS_n/a' t, -1 n; END CATCH

PRINT '==== 完成：结果记入 实体缺口矩阵 / 循环日志 ====';
GO
