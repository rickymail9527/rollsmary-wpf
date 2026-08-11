-- mAgent 最小演示种子（非生产）
-- 依据（代码内「生成/系统初始化」路径，非瞎编）：
--   1) util.spzCreateSysRec          → SYS 公司户 + 各司 STORE 过数卡
--   2) util.spzCreateCompany (STOREC) → 过数卡克隆形态（本脚本额外补 STOREC 主司）
--   3) spa.mAgentInsert / SetAgentInsert 主路径字段集（演示户只落主表最小列）
-- 依赖：mCompany / mCage 已有（场馆种子）；登录脊柱可选
-- 幂等：按固定 RowID / wAgentCodeIn 跳过已存在
-- 审计：CONTEXT_INFO skipTableLog（同 spzCreate* / 训练脚本）

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;

DECLARE @sContext_info varbinary(128) = CAST('skipTableLog' AS varbinary(128));
SET CONTEXT_INFO @sContext_info;

DECLARE @sMainComp int = ISNULL(dbo.fnGetMainCompNo(NULL, ''), 10);
DECLARE @sMainCage varchar(14) = (
  SELECT TOP 1 wCageCodeIn FROM dbo.mCage
  WHERE wCompNo = @sMainComp AND wStatus = 'A'
  ORDER BY CASE WHEN wCageCode = '001' THEN 0 ELSE 1 END, wCageCode
);
IF @sMainCage IS NULL OR @sMainCage = '' SET @sMainCage = '1000000001';

DECLARE @sRID bigint, @sRecCount int = 1;
DECLARE @sCompNo int, @sCompCName nvarchar(40), @sCompShortName nvarchar(40);
DECLARE @sCageCodeIn varchar(14);
DECLARE @nStore int = 0, @nStoreC int = 0, @nDemo int = 0, @nSys int = 0;

BEGIN TRAN;

/* ---------- 1) SYS 公司户（spzCreateSysRec 形态） ---------- */
IF NOT EXISTS (SELECT 1 FROM dbo.mAgent WHERE RowID = 100000000 OR wAgentCodeIn = '100000000')
BEGIN
  INSERT INTO dbo.mAgent (
    RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn,
    wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll,
    wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
    wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,
    wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo,
    wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark,
    wRelateAgentCodeIn, wAccountType, wAccountType1,
    wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode,
    wType, wUpdBy, wUpdDt, wStoreLock, wStoreNegative, wStoreNoInt,
    wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wAgentCode_Display, wAuthIdentity
  )
  VALUES (
    100000000, @sMainComp, @sMainCage, N'COMPANY', N'A', '100000000',
    N'公司', N'', N'', 'M', NULL, N'', N'', N'', N'',
    N'', N'', N'', N'', N'', N'', N'', N'', N'',
    N'', 0, N'', N'', N'',
    N'', N'', N'',
    N'N', N'N', N'N', N'N', N'N', N'N', N'N', N'N', N'',
    N'', N'NORMAL', N'',
    CONVERT(datetime2, CONVERT(varchar(8), GETDATE(), 112)), NULL, N'', 'A', N'', N'',
    N'SYS', 1000000001, SYSUTCDATETIME(), 'N', 'N', 'N',
    N'', N'COMPANY', N'COMPANY', N'COMPANY', N'COMPANY', N'AUTH'
  );
  SET @nSys = 1;
END

/* ---------- 2) 各司 STORE 过数卡（spzCreateSysRec） ---------- */
DECLARE c_store CURSOR LOCAL FAST_FORWARD FOR
  SELECT m.wCompNo, m.wCName, m.wShortName,
         ISNULL((
           SELECT TOP 1 g.wCageCodeIn FROM dbo.mCage g
           WHERE g.wCompNo = m.wCompNo AND g.wStatus = 'A'
           ORDER BY CASE WHEN g.wCageCode = '001' THEN 0 ELSE 1 END, g.wCageCode
         ), '')
  FROM dbo.mCompany m
  WHERE m.wStatus = 'A'
  ORDER BY m.wSortSeq, m.wCompNo;

OPEN c_store;
FETCH NEXT FROM c_store INTO @sCompNo, @sCompCName, @sCompShortName, @sCageCodeIn;
WHILE @@FETCH_STATUS = 0
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM dbo.mAgent
    WHERE wCompNo = @sCompNo AND wType = 'STORE' AND wStatus = 'A'
  )
  BEGIN
    EXEC dbo.spaGetRowID @sCompNo, 'mAgent', @sRecCount, @rtn = @sRID OUTPUT;
    INSERT INTO dbo.mAgent (
      RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn,
      wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll,
      wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
      wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,
      wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo,
      wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark,
      wRelateAgentCodeIn, wAccountType, wAccountType1,
      wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode,
      wType, wUpdBy, wUpdDt, wStoreLock, wStoreNegative, wStoreNoInt,
      wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wAgentCode_Display, wAuthIdentity,
      wStoreAmt, wStoreNegativeAmt
    )
    VALUES (
      @sRID, @sCompNo, @sCageCodeIn,
      LEFT(ISNULL(NULLIF(@sCompShortName, N''), N'C') + N'卡', 20), N'',
      CONVERT(varchar(14), @sRID),
      LEFT(ISNULL(@sCompCName, N'') + N'過數卡', 50), N'', N'', '', NULL, N'', N'', N'', N'',
      N'', N'', N'', N'', N'', N'', N'', N'', N'',
      N'', 0, N'', N'', N'',
      N'', N'', N'',
      N'N', N'Y', N'N', N'N', N'N', N'N', N'N', N'N', N'',
      N'', N'NORMAL', N'',
      CONVERT(datetime2, CONVERT(varchar(8), GETDATE(), 112)), NULL, N'', 'A', N'', N'',
      N'STORE', 1000000001, SYSUTCDATETIME(), 'N', 'N', 'N',
      N'', CONVERT(nvarchar(20), @sRID), CONVERT(nvarchar(20), @sRID),
      CONVERT(nvarchar(20), @sRID), CONVERT(nvarchar(20), @sRID), N'AUTH',
      0, -99999999999999.0000
    );
    SET @nStore = @nStore + 1;
  END
  FETCH NEXT FROM c_store INTO @sCompNo, @sCompCName, @sCompShortName, @sCageCodeIn;
END
CLOSE c_store;
DEALLOCATE c_store;

/* ---------- 3) 主司 STOREC（spzCreateCompany 克隆源形态，供再开司） ---------- */
IF NOT EXISTS (
  SELECT 1 FROM dbo.mAgent WHERE wCompNo = @sMainComp AND wType = 'STOREC' AND wStatus = 'A'
)
BEGIN
  EXEC dbo.spaGetRowID @sMainComp, 'mAgent', @sRecCount, @rtn = @sRID OUTPUT;
  INSERT INTO dbo.mAgent (
    RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn,
    wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll,
    wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
    wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,
    wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo,
    wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark,
    wRelateAgentCodeIn, wAccountType, wAccountType1,
    wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode,
    wType, wUpdBy, wUpdDt, wStoreLock, wStoreNegative, wStoreNoInt,
    wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wAgentCode_Display, wAuthIdentity,
    wSort1, wStoreAmt, wStoreNegativeAmt
  )
  VALUES (
    @sRID, @sMainComp, @sMainCage, N'主1', N'', CONVERT(varchar(14), @sRID),
    N'主司過數卡(STOREC)', N'', N'', '', NULL, N'', N'', N'', N'',
    N'', N'', N'', N'', N'', N'', N'', N'', N'',
    N'', 0, N'', N'', N'',
    N'', N'', N'',
    N'N', N'Y', N'N', N'N', N'N', N'N', N'N', N'N', N'',
    N'', N'NORMAL', N'',
    CONVERT(datetime2, CONVERT(varchar(8), GETDATE(), 112)), NULL, N'', 'A', N'', N'',
    N'STOREC', 1000000001, SYSUTCDATETIME(), 'N', 'N', 'N',
    N'', N'主1', N'主1', N'主1', N'主1', N'AUTH',
    N'主1', 0, -99999999999999.0000
  );
  SET @nStoreC = 1;
END

/* ---------- 4) 一个演示业务户（列表非 STORE 过滤可见） ---------- */
-- 固定内码 1000099001，便于 GetAgentSummary / 列表探测
IF NOT EXISTS (SELECT 1 FROM dbo.mAgent WHERE wAgentCodeIn = '1000099001' OR RowID = 1000099001)
BEGIN
  INSERT INTO dbo.mAgent (
    RowID, wCompNo, wCageCodeIn, wAgentCode, wSubCode, wAgentCodeIn,
    wCName, wEName, wNickName, wSex, wBirthDate, wAddress, wTel, wTelSMS, wTelSMS_Roll,
    wIDType, wIDNo, wNationality, wProvince, wLang1, wLang2, wEmail, wRemark, wGroupRemark,
    wWebPassword, wAgentLevel, wUpLvlAgentCodeIn, wIntroducerCodeIn, wIntroducerCodeIn2,
    wIntroducerRemark, wAllLevelAgentCodeIn, wMemberCardNo,
    wAuComm, wAuStore, wAuIOU, wAuRoom, wAuTicket, wAuExp, wAuStoreBook, wAuOther, wAuOtherRemark,
    wRelateAgentCodeIn, wAccountType, wAccountType1,
    wCreateDate, wTerminateDate, wLineGrp, wStatus, wCurAgentCodeIn, wCurAgentCode,
    wType, wUpdBy, wUpdDt, wStoreLock, wStoreNegative, wStoreNoInt,
    wGroupNo, wAgentNo, wAgentCode_Src, wAgentCode_Old, wAgentCode_Display, wAuthIdentity,
    wSort1, wSort2, wSort3, wIsShareGrp, wShareLevel
  )
  VALUES (
    1000099001, @sMainComp, @sMainCage, N'DEMO001', N'', '1000099001',
    N'演示代理一', N'Demo Agent 1', N'DEMO', 'M', NULL, N'', N'+85366000001', N'+85366000001', N'+85366000001',
    N'', N'', N'', N'', N'', N'', N'', N'docs seed 0062', N'',
    N'', 3, N'', N'', N'',
    N'', N'|1000099001|', N'',
    N'Y', N'Y', N'Y', N'N', N'N', N'N', N'N', N'N', N'',
    N'', N'NORMAL', N'',
    CONVERT(datetime2, CONVERT(varchar(8), GETDATE(), 112)), NULL, N'', 'A', '1000099001', N'DEMO001',
    N'', 1000000001, SYSUTCDATETIME(), 'N', 'N', 'N',
    N'DEMO', N'001', N'DEMO001', N'DEMO001', N'DEMO001', N'AUTH',
    N'DEMO', N'001', N'', N'N', NULL
  );
  SET @nDemo = 1;
END

COMMIT;

SELECT
  (SELECT COUNT(*) FROM dbo.mAgent) AS mAgent_total,
  (SELECT COUNT(*) FROM dbo.mAgent WHERE wType = 'SYS') AS cnt_SYS,
  (SELECT COUNT(*) FROM dbo.mAgent WHERE wType = 'STORE') AS cnt_STORE,
  (SELECT COUNT(*) FROM dbo.mAgent WHERE wType = 'STOREC') AS cnt_STOREC,
  (SELECT COUNT(*) FROM dbo.mAgent WHERE wAgentCodeIn = '1000099001') AS cnt_DEMO,
  @nSys AS inserted_SYS,
  @nStore AS inserted_STORE,
  @nStoreC AS inserted_STOREC,
  @nDemo AS inserted_DEMO;

-- 列表探测（主页形态、不过滤 Type）
EXEC spq.GetAgentList
  @pAgentCodeIn = '',
  @pShowLevel = '0',
  @pStype = '0',
  @pAgentCode = '',
  @pTel = '',
  @pCName = '',
  @pNickName = '',
  @pLineGrp = '',
  @pType = '0',
  @pAgentType = '',
  @pStatus = '',
  @pBeginCreateDate = NULL,
  @pEndCreateDate = NULL,
  @pBeginBirthDate = NULL,
  @pEndBirthDate = NULL,
  @pCompNo = 0,
  @pCageCodeIn = '',
  @pIDNo = '',
  @pSort = 'DEFAULT',
  @pPageNum = 1,
  @pPageSize = 5;

-- 演示户摘要（有主档即可；子块金额仍可为 0）
IF OBJECT_ID('spq.GetAgentSummary') IS NOT NULL
  EXEC spq.GetAgentSummary '', '', '', '', '1000099001', '';
GO
