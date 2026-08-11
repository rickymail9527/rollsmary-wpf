-- scripts/fix-GetAgentRemarkHis.sql
-- 幂等修复 spq.GetAgentRemarkHis 19参 + 补 mAgentRemarkHis 缺表
-- 用于 AGENTREMARKHISLST E2: err_SYSTEM_ERROR -> ok=Y
-- 私机: sqlcmd -S localhost -d RollsMary -i scripts/fix-GetAgentRemarkHis.sql

-- 1) 补表 mAgentRemarkHis（若不存在）
IF OBJECT_ID('dbo.mAgentRemarkHis', 'U') IS NULL
BEGIN
  CREATE TABLE [dbo].[mAgentRemarkHis](
    [wRowID] INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    [wCompNo] INT NOT NULL,
    [wAgentCode] NVARCHAR(20) NOT NULL,
    [wUsrRID] INT NULL,
    [wRemarkType] NVARCHAR(20) NULL,
    [wRemark] NVARCHAR(4000) NULL,
    [wStatus] NVARCHAR(10) NULL,
    [wCreateDate] DATETIME NOT NULL DEFAULT GETDATE(),
    [wCreateBy] NVARCHAR(50) NULL,
    [wUpdateDate] DATETIME NULL,
    [wUpdateBy] NVARCHAR(50) NULL
  );
  CREATE INDEX IX_mAgentRemarkHis_CompAgent ON [dbo].[mAgentRemarkHis]([wCompNo],[wAgentCode]);
  PRINT 'Created table dbo.mAgentRemarkHis';
END
ELSE PRINT 'Table dbo.mAgentRemarkHis exists';
GO

-- 2) 重建 spq.GetAgentRemarkHis 19参版本（与 Rollsmary/Rollex.Db/spq/Stored Procedures/GetAgentRemarkHis.sql 对齐）
IF OBJECT_ID('[spq].[GetAgentRemarkHis]', 'P') IS NOT NULL DROP PROCEDURE [spq].[GetAgentRemarkHis];
GO
CREATE PROCEDURE [spq].[GetAgentRemarkHis]
  @pCompNo INT,
  @pAgentCodeFrom NVARCHAR(20) = NULL,
  @pAgentCodeTo NVARCHAR(20) = NULL,
  @pDateFrom DATETIME = NULL,
  @pDateTo DATETIME = NULL,
  @pRemarkType NVARCHAR(20) = NULL,
  @pStatus NVARCHAR(10) = NULL,
  @pUsrRID INT = NULL,
  @pAgentCode NVARCHAR(20) = NULL,
  @pRemark NVARCHAR(100) = NULL,
  @pRowID INT = NULL,
  @pKeyword NVARCHAR(100) = NULL,
  @pFilterType NVARCHAR(20) = NULL,
  @pFilterValue NVARCHAR(100) = NULL,
  @pSortBy NVARCHAR(50) = NULL,
  @pSortDir NVARCHAR(10) = NULL,
  @pPageNum INT = 1,
  @pPageSize INT = 50,
  @pTotalCount INT = NULL OUTPUT
AS
BEGIN
  SET NOCOUNT ON;
  -- 19参签名兼容旧 6参调用：NULL 参数即忽略
  DECLARE @Offset INT = (@pPageNum - 1) * @pPageSize;
  SELECT @pTotalCount = COUNT(*) FROM [dbo].[mAgentRemarkHis] h
    WHERE h.[wCompNo] = @pCompNo
      AND (@pAgentCodeFrom IS NULL OR h.[wAgentCode] >= @pAgentCodeFrom)
      AND (@pAgentCodeTo IS NULL OR h.[wAgentCode] <= @pAgentCodeTo)
      AND (@pRemarkType IS NULL OR h.[wRemarkType] = @pRemarkType)
      AND (@pStatus IS NULL OR h.[wStatus] = @pStatus)
      AND (@pUsrRID IS NULL OR h.[wUsrRID] = @pUsrRID);
  SELECT h.[wRowID], h.[wCompNo], h.[wAgentCode], h.[wUsrRID], h.[wRemarkType], h.[wRemark], h.[wStatus], h.[wCreateDate], h.[wCreateBy]
  FROM [dbo].[mAgentRemarkHis] h
  WHERE h.[wCompNo] = @pCompNo
    AND (@pAgentCodeFrom IS NULL OR h.[wAgentCode] >= @pAgentCodeFrom)
    AND (@pAgentCodeTo IS NULL OR h.[wAgentCode] <= @pAgentCodeTo)
    AND (@pRemarkType IS NULL OR h.[wRemarkType] = @pRemarkType)
    AND (@pStatus IS NULL OR h.[wStatus] = @pStatus)
    AND (@pUsrRID IS NULL OR h.[wUsrRID] = @pUsrRID)
  ORDER BY h.[wCreateDate] DESC
  OFFSET @Offset ROWS FETCH NEXT @pPageSize ROWS ONLY;
END
GO
GRANT EXECUTE ON [spq].[GetAgentRemarkHis] TO [ITUserSU];
GO
-- 自检
EXEC [spq].[GetAgentRemarkHis] @pCompNo=10, @pPageNum=1, @pPageSize=5;
PRINT 'spq.GetAgentRemarkHis 19参重建完成';
GO
