-- ============================================================
-- 菜单(RoleFunction) + 班次(eCompShift) + SUNERP 跨库诊断
-- 在目标 RollsMary 库执行；改 @u / @c / @g
-- docs/系统演练/模拟/菜单与班次诊断.sql
-- ============================================================

DECLARE @u varchar(15) = N'工号';
DECLARE @c int = 0;              -- 0 则从 mUsr 取
DECLARE @g varchar(14) = N'';    -- 空则从 mUsr 取

PRINT '==== M0 环境 ====';
SELECT @@SERVERNAME AS srv, DB_NAME() AS db;

PRINT '==== M1 用户角色 ====';
SELECT wUsrId, wRoleCd, wStatus, wCompNo, wCageCodeIn, wLineGrp
FROM dbo.mUsr WHERE wUsrId = @u;

IF @c = 0 SET @c = (SELECT TOP 1 wCompNo FROM dbo.mUsr WHERE wUsrId = @u);
IF @g = N'' SET @g = (SELECT TOP 1 ISNULL(wCageCodeIn,'') FROM dbo.mUsr WHERE wUsrId = @u);

DECLARE @role varchar(15) = (SELECT TOP 1 wRoleCd FROM dbo.mUsr WHERE wUsrId = @u AND wStatus='ACTIVE');
DECLARE @roleRid bigint = (SELECT TOP 1 RowID FROM dbo.mRole WHERE wRoleCd = @role);

SELECT @c AS use_comp, @g AS use_cage, @role AS role_cd, @roleRid AS role_rid;

PRINT '==== M2 功能与授权规模 ====';
SELECT 'mFunction_A' AS k, COUNT(*) AS n FROM dbo.mFunction WHERE wStatus='A'
UNION ALL SELECT 'mFunction_MENU_A', COUNT(*) FROM dbo.mFunction WHERE wStatus='A' AND wActionType='MENU'
UNION ALL SELECT 'mFunction_ROOT_MENU', COUNT(*) FROM dbo.mFunction WHERE wStatus='A' AND wActionType='MENU' AND wParentCd='ROOT'
UNION ALL SELECT 'mRole', COUNT(*) FROM dbo.mRole
UNION ALL SELECT 'mRoleFunction_A', COUNT(*) FROM dbo.mRoleFunction WHERE wStatus='A'
UNION ALL SELECT 'mRoleFunction_role_A', COUNT(*) FROM dbo.mRoleFunction WHERE wStatus='A' AND wRoleRid=@roleRid
UNION ALL SELECT 'mFunction_Offline_A', COUNT(*) FROM dbo.mFunction_Offline WHERE wStatus='A';

PRINT '==== M3 模拟菜单结果（在线 SP 条件）====';
SELECT mf.wParentCd, mf.wFunctionCd, mf.wActionType, mf.wSort, mrf.wStatus AS rf_status
FROM dbo.mFunction mf
INNER JOIN dbo.mRoleFunction mrf
  ON mf.wFunctionCd = mrf.wFunctionCd AND mf.wActionType = mrf.wActionType AND mrf.wRoleRid = @roleRid
INNER JOIN dbo.mUsr mu ON mu.wRoleCd = mrf.wRoleCd AND mu.wUsrId = @u AND mu.wStatus = 'ACTIVE'
WHERE mf.wStatus = 'A' AND mrf.wStatus = 'A' AND mf.wActionType = 'MENU'
ORDER BY mf.wParentCd, mf.wSort;

PRINT '==== S1 班次 ====';
SELECT COUNT(*) AS eCompShift_cnt FROM dbo.eCompShift;
SELECT TOP 15 wCompNo, wCageCodeIn, wDate, wShift, wLineGrp, wStartDateTime, wEndDateTime, wComplete
FROM dbo.eCompShift
WHERE wCompNo = @c AND (@g = N'' OR wCageCodeIn = @g)
ORDER BY wDate DESC, wShift DESC;

SELECT COUNT(*) AS settle_period_cnt FROM dbo.mSettlePeriod;
SELECT TOP 5 * FROM dbo.mSettlePeriod WHERE wCompNo = @c ORDER BY wStartDate DESC;

PRINT '==== S2 SUNERP 跨库 ====';
BEGIN TRY
    SELECT DB_ID(N'SUNERP') AS sunerp_db_id;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS db_id_err;
END CATCH

BEGIN TRY
    SELECT TOP 5 CompNo, CageCodeIn, PitDate, EndDT
    FROM SUNERP.dbo.PitShift
    WHERE CompNo = @c
    ORDER BY PitDate DESC;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS pitshift_err;
END CATCH

BEGIN TRY
    SELECT SUNERP.dbo.fnShiftCurrEndDT() AS curr_end_dt;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS fn_shift_err;
END CATCH

PRINT '==== 完成：把各结果集贴回 Agent ====';
