-- ============================================================
-- RollsMary 登录门禁诊断（只读查询；在目标库 SSMS 执行）
-- 用法：改下方 @pUser / @pCompNo，整批跑，把结果贴回 Agent
-- 路径：docs/系统演练/模拟/登录门禁诊断.sql
-- ============================================================

DECLARE @pUser   varchar(15) = N'在此填写工号';
DECLARE @pCompNo int         = 0;   -- 登录界面将选的公司号；未知先 0 再对照 mUsr.wCompNo

PRINT '========== G0 环境 ==========';
SELECT @@SERVERNAME AS server_name, DB_NAME() AS db_name, SYSDATETIME() AS local_now;

-- 若函数不存在会失败：说明恢复不完整
BEGIN TRY
    SELECT dbo.fnUTC8Now() AS utc8_now;
END TRY
BEGIN CATCH
    SELECT ERROR_MESSAGE() AS fnUTC8Now_error;
END CATCH

PRINT '========== G1 mUsr 资格（对齐 spa.ProcessLogin）==========';
SELECT
    mu.wUsrId,
    mu.wStatus,
    mu.wFailCnt,
    mu.wTerminationDate,
    mu.wDomain,
    mu.wLineGrp,
    mu.wCompNo,
    mu.wCageCodeIn,
    mu.wRoleCd,
    CASE WHEN mu.wStatus = 'ACTIVE' THEN 1 ELSE 0 END AS ok_status,
    CASE WHEN ISNULL(mu.wTerminationDate, '2099-12-31') >= 
        COALESCE((SELECT dbo.fnUTC8Now()), GETDATE()) THEN 1 ELSE 0 END AS ok_term,
    CASE WHEN ISNULL(mu.wFailCnt, 0) < 99 THEN 1 ELSE 0 END AS ok_fail,
    LEN(ISNULL(mu.wPass,'')) AS wPass_len   -- 只看长度，不输出哈希全文
FROM dbo.mUsr mu
WHERE mu.wUsrId = @pUser;

SELECT COUNT(*) AS active_user_like_sp
FROM dbo.mUsr mu
WHERE mu.wUsrId = @pUser
  AND mu.wStatus = 'ACTIVE'
  AND ISNULL(mu.wTerminationDate, '2099-12-31') >= COALESCE((SELECT dbo.fnUTC8Now()), GETDATE())
  AND ISNULL(mu.wFailCnt, 0) < 99;

PRINT '========== G2 LineGrp / HaveCounter ==========';
DECLARE @line nvarchar(10) = (SELECT TOP 1 wLineGrp FROM dbo.mUsr WHERE wUsrId = @pUser);
DECLARE @comp int = CASE WHEN @pCompNo <> 0 THEN @pCompNo
                         ELSE (SELECT TOP 1 wCompNo FROM dbo.mUsr WHERE wUsrId = @pUser) END;

SELECT @line AS user_linegrp, @comp AS check_compno;

IF ISNULL(@line, N'') <> N''
BEGIN
    SELECT g.wLineGrp, g.wCompNo, g.wHaveCounter, g.wExpireYearMth
    FROM dbo.mCompanyLineGrp g
    WHERE g.wLineGrp = @line
      AND g.wCompNo = @comp
      AND g.wExpireYearMth = '';

    SELECT COUNT(*) AS have_counter_ok
    FROM dbo.mCompanyLineGrp g
    WHERE g.wLineGrp = @line
      AND g.wCompNo = @comp
      AND g.wExpireYearMth = ''
      AND g.wHaveCounter IN (1, -1);
END
ELSE
    SELECT 'user wLineGrp empty — LineGrp gate skipped' AS note;

PRINT '========== G3 哨兵 mSysTable（GetLoginInfo -1）==========';
SELECT wItemCode, wValue
FROM dbo.mSysTable
WHERE wType = 'SYS'
  AND wItemCode IN ('COMPNO', 'CAGECODEIN', 'COUNTER_NEED');

PRINT '========== G4 规模（E1 快判）==========';
SELECT 'mUsr' AS t, COUNT(*) AS cnt FROM dbo.mUsr
UNION ALL SELECT 'mUsr ACTIVE', COUNT(*) FROM dbo.mUsr WHERE wStatus = 'ACTIVE'
UNION ALL SELECT 'mCompany', COUNT(*) FROM dbo.mCompany
UNION ALL SELECT 'mCage', COUNT(*) FROM dbo.mCage
UNION ALL SELECT 'mCompanyLineGrp', COUNT(*) FROM dbo.mCompanyLineGrp
UNION ALL SELECT 'mSysTable', COUNT(*) FROM dbo.mSysTable
UNION ALL SELECT 'eCompShift', COUNT(*) FROM dbo.eCompShift
UNION ALL SELECT 'mRole / role prog 近似', COUNT(*) FROM dbo.mRole;

PRINT '========== G5 失败次数 Top ==========';
SELECT TOP 15 wUsrId, wFailCnt, wLstFailed, wLstLogin, wStatus
FROM dbo.mUsr
ORDER BY ISNULL(wFailCnt,0) DESC, wLstFailed DESC;

-- 结束：把各结果集行数/关键列贴回循环 VERIFY
