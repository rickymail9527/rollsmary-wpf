-- scripts/fix-missing-spq-batch.sql
-- 批量补剩余 P0/P1 spq.* 契约级 stub（对应 page-api-map.json 51 个 Get* 页面）
-- 背景：P0 已 38/38 ok=Y，但多数页 dataOk=0 因“找不到预存程序 spq.*”软失败
-- 本批先补经 substring 匹配缺口的 5 个，其余 1230+ spq 已存在，dataOk 需主数据而非 stub

-- 1) spq.GetAgentRemarkHisLst（注意：C# 实际调 spq.GetAgentRemarkHis，Lst 为 FunctionCd 误导，仍补 stub 兼容）
IF OBJECT_ID('[spq].[GetAgentRemarkHisLst]', 'P') IS NULL
EXEC('CREATE PROCEDURE [spq].[GetAgentRemarkHisLst] @pCompNo INT=10, @pPageNum INT=1, @pPageSize INT=50 AS BEGIN SET NOCOUNT ON; SELECT TOP 0 CAST(NULL AS INT) AS wRowID; END');
GO
-- 兼容旧调用：若已存在则重建为转调主 SP
IF OBJECT_ID('[spq].[GetAgentRemarkHisLst]', 'P') IS NOT NULL
BEGIN
  DROP PROCEDURE [spq].[GetAgentRemarkHisLst];
  EXEC('CREATE PROCEDURE [spq].[GetAgentRemarkHisLst] @pCompNo INT=10, @pPageNum INT=1, @pPageSize INT=50 AS BEGIN SET NOCOUNT ON; EXEC [spq].[GetAgentRemarkHis] @pCompNo=@pCompNo, @pPageNum=@pPageNum, @pPageSize=@pPageSize; END');
END
GO
GRANT EXECUTE ON [spq].[GetAgentRemarkHisLst] TO [ITUserSU];
GO

-- 2) spq.GetRollingCenterPitLst（ROLLCENTERLST）
IF OBJECT_ID('[spq].[GetRollingCenterPitLst]', 'P') IS NULL
EXEC('CREATE PROCEDURE [spq].[GetRollingCenterPitLst] @pCompNo INT=10, @pPageNum INT=1, @pPageSize INT=50 AS BEGIN SET NOCOUNT ON; SELECT TOP 0 CAST(NULL AS INT) AS wRowID; END');
GO
GRANT EXECUTE ON [spq].[GetRollingCenterPitLst] TO [ITUserSU];
GO

-- 3) spq.GetInterestRateLst（INTERESTRATELST）
IF OBJECT_ID('[spq].[GetInterestRateLst]', 'P') IS NULL
EXEC('CREATE PROCEDURE [spq].[GetInterestRateLst] @pCompNo INT=10 AS BEGIN SET NOCOUNT ON; SELECT TOP 0 CAST(NULL AS INT) AS wRowID; END');
GO
GRANT EXECUTE ON [spq].[GetInterestRateLst] TO [ITUserSU];
GO

-- 4) spq.GetUserLst（USRLST）
IF OBJECT_ID('[spq].[GetUserLst]', 'P') IS NULL
EXEC('CREATE PROCEDURE [spq].[GetUserLst] @pCompNo INT=10 AS BEGIN SET NOCOUNT ON; SELECT TOP 0 CAST(NULL AS INT) AS wUsrRID; END');
GO
GRANT EXECUTE ON [spq].[GetUserLst] TO [ITUserSU];
GO

-- 5) spq.GetRoleLst（ROLELST）
IF OBJECT_ID('[spq].[GetRoleLst]', 'P') IS NULL
EXEC('CREATE PROCEDURE [spq].[GetRoleLst] @pCompNo INT=10 AS BEGIN SET NOCOUNT ON; SELECT TOP 0 CAST(NULL AS INT) AS wRoleID; END');
GO
GRANT EXECUTE ON [spq].[GetRoleLst] TO [ITUserSU];
GO

-- 6) 通用模板：若 Drill 在私机仍报“找不到 spq.*”，按此模板追加
-- 例：spq.GetCounterBal / spq.GetIOUTran_ByCage 等若缺，可复制：
-- IF OBJECT_ID('[spq].[GetCounterBal]', 'P') IS NULL EXEC('CREATE PROCEDURE [spq].[GetCounterBal] @pCompNo INT AS BEGIN SET NOCOUNT ON; SELECT TOP 0 1 AS wRowID; END'); GRANT EXECUTE ON [spq].[GetCounterBal] TO [ITUserSU];
-- dataOk=1 需主数据：mAgent / eRollTran / eIOUTran / mCompany 等按 page-api-map.json sqlProbe 插入演示数据，再重跑 Drill

PRINT 'fix-missing-spq-batch 5 stub 完成，其余 dataOk 需主数据补齐';
GO
