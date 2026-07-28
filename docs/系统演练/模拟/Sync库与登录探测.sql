-- RollsMary_Sync 最小库 + ProcessLogin 探测（自治闭环 · 非生产）
-- docs/系统演练/模拟/Sync库与登录探测.sql
-- 背景：trmUsr* 审计触发器调用 spa.WriteTableLog → 动态写 {DB}_Sync.dbo.eTableLog
-- 无 Sync 库时 ProcessLogin 在更新 wLstLogin 时触发 3616 回滚

SET NOCOUNT ON;

IF DB_ID('RollsMary_Sync') IS NULL
  CREATE DATABASE RollsMary_Sync;
GO

USE RollsMary_Sync;
IF OBJECT_ID('dbo.eTableLog') IS NULL
CREATE TABLE dbo.eTableLog (
  RowID bigint IDENTITY(1,1) NOT NULL,
  wCompNo int NULL,
  wCageCodeIn nvarchar(10) NULL,
  wAgentCodeIn nvarchar(18) NULL,
  wTableRowNo bigint NULL,
  wTableName nvarchar(50) NOT NULL,
  wContentOld nvarchar(max) NULL,
  wContentNew nvarchar(max) NULL,
  wOperation varchar(5) NOT NULL,
  wUpdBy bigint NULL,
  wUpdDt datetime NULL,
  CONSTRAINT PK_eTableLog PRIMARY KEY CLUSTERED (RowID)
);
GO

USE RollsMary;
-- 复位探测用户
DISABLE TRIGGER trmUsrLog ON dbo.mUsr;
UPDATE mUsr SET wFailCnt=0 WHERE wUsrId IN ('admin','adminzu') AND wCompNo=10;
ENABLE TRIGGER trmUsrLog ON dbo.mUsr;
GO

DECLARE @err int, @msg nvarchar(200);

PRINT '=== ProcessLogin admin + 证据哈希 ===';
EXEC spa.ProcessLogin
  @pUser='admin',
  @pPassword='jr1IR3PSSWebnxjrgDbzd20wO3Q=',
  @pCompNo=10,
  @pDomain='',
  @pErrCode=@err OUTPUT,
  @pMsg=@msg OUTPUT;
SELECT 'admin_hash' AS case_, @err AS ErrCode, @msg AS Msg;
SELECT wUsrId, wFailCnt, wLstLogin, wStatus FROM mUsr WHERE wUsrId='admin' AND wCompNo=10;
GO
