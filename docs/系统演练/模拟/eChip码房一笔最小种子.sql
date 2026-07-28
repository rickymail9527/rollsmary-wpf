-- eChip / eCapital 码房一笔最小演示种子（非生产 · 0065）
-- 依据：
--   Agent-码房-Rolling三模块地图 · FINANCIAL_CENTRE
--   spq.GetChipTran（pType I 存单 / B 存卡）
--   spq.GetCapitalTran_ByAgent_Hold（Type=H + TranType=CS + Status=O + 空 IOURefNo）
-- 依赖：mAgent DEMO 1000099001；mChip/期/班可选
-- 注意：eChipTran 有 INSTEAD OF INSERT（treChipTranInsert）— 走触发器写余额 + 真插
-- 不做：正式 spa.SetChip / 提码全状态机
-- 审计：skipTableLog（码房触发器仍会改 mAgentBal）

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;

DECLARE @ctx varbinary(128) = CAST('skipTableLog' AS varbinary(128));
SET CONTEXT_INFO @ctx;

DECLARE @comp int = 10;
DECLARE @cage varchar(14) = '1000000001';
DECLARE @agent varchar(14) = '1000099001';
DECLARE @chip varchar(10) = ISNULL((
  SELECT TOP 1 wChipCode FROM mChip WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wChipCode LIKE 'HKD%' ORDER BY wChipCode
), 'HKDB');
DECLARE @period varchar(14) = ISNULL((
  SELECT TOP 1 wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo=@comp ORDER BY wStartDate DESC
), '10_202607_001');
DECLARE @today date = CAST(dbo.fnUTC8Now() AS date);
DECLARE @shift char(1) = ISNULL((
  SELECT TOP 1 wShift FROM eCompShift WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wDate=@today ORDER BY wShift
), '1');
DECLARE @now datetime2 = dbo.fnUTC8Now();
DECLARE @rid_chip bigint = 7000000001;
DECLARE @ref_chip varchar(15) = 'DCHIP' + CONVERT(varchar(8), @today, 112);
DECLARE @amt numeric(18,4) = 80000.0000;
-- Guid 须含 STC/CTC，否则 GetChipTran 默认 @pIsSysTran='N' 会滤掉（wIsSysTran 由 Guid 推导）
DECLARE @guid_chip varchar(30) = 'DEMO-CHIP-STC-0065';
DECLARE @guid_cap varchar(30) = 'DEMO-HOLD-0065';
DECLARE @ref_cap varchar(15) = 'DHOLD' + CONVERT(varchar(8), @today, 112);

IF NOT EXISTS (SELECT 1 FROM mAgent WHERE wAgentCodeIn=@agent)
BEGIN
  RAISERROR(N'mAgent DEMO missing — run mAgent最小种子.sql first', 16, 1);
  RETURN;
END

BEGIN TRAN;

/* ---- 1) 存单 eChipTran Type=I TranType=CS Status=O ---- */
-- 幂等：旧 Guid 无 STC 时升级，避免 e2e 假空列表
UPDATE eChipTran SET wGuid = @guid_chip
WHERE (RowID = @rid_chip OR wRefNo = @ref_chip)
  AND (wGuid IS NULL OR (CHARINDEX('STC', wGuid) = 0 AND CHARINDEX('CTC', wGuid) = 0));

IF NOT EXISTS (SELECT 1 FROM eChipTran WHERE RowID=@rid_chip OR wGuid=@guid_chip OR wRefNo=@ref_chip)
BEGIN
  INSERT INTO eChipTran (
    RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate, wCounter,
    wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wCashChip, wNNChip,
    wCashChip_ToNew, wNNChip_ToNew, wStoreType, wType, wSysRemark, wRemark,
    wStatus, wLastSettleDate, wTotSetAmt_Cash, wTotSetAmt_NN, wPeriodCodeIn,
    wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt, wGrpTotAmt_Cash,
    wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wIOURefNo, wGuidType,
    wCustomerRid, wSettleInstantTranNo, wCurrCode, wFxRate, wMonthlyRowID, wToken,
    wIsTransfer, wLocGrpTotAmt_Cash, wTotAmt_Store, wGrpTotAmt_Store, wLocTotAmt_Store,
    wTotAmt_Win, wGrpTotAmt_Win, wLocTotAmt_Win, wLineGrp
  )
  VALUES (
    @rid_chip, @comp, @cage, @today, @now, @shift, @now, '01',
    'CS', @agent, N'演示存款', @ref_chip, @chip, @amt, 0,
    0, 0, 'STORE_C', 'I', N'', N'docs seed 0065 chip I',
    'O', NULL, 0, 0, @period,
    0, 0, '', @guid_chip, 1000000001, @now, 0,
    'N', 'N', '', NULL, '', '',
    NULL, '', 'HKD', 1, NULL, '',
    'N', 0, 0, 0, 0,
    0, 0, 0, ''
  );
END

/* ---- 2) Hold eCapitalTran Type=H TranType=CS Status=O ---- */
IF NOT EXISTS (SELECT 1 FROM eCapitalTran WHERE wGuid=@guid_cap OR wRefNo=@ref_cap)
BEGIN
  INSERT INTO eCapitalTran (
    wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate,
    wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew,
    wType, wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt,
    wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt,
    wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wCustomerRid,
    wIOURefNo, wCurrCode, wFxRate, wAmountHKD, wTotSetAmtHKD, wGrpTotAmtHKD,
    wCounter, wMIType, wLineGrp
  )
  VALUES (
    @comp, @cage, @today, @now, @shift, @now,
    'CS', @agent, N'演示持码', @ref_cap, @chip, 30000.000000, 0,
    'H', N'', N'docs seed 0065 hold H/CS/O', 'O', NULL, 0, 30000.000000,
    @period, 0, 0, '', @guid_cap, 1000000001, @now,
    'N', 'N', '', NULL, NULL,
    '', 'HKD', 1, 30000.000000, 0, 30000.000000,
    '01', '', ''
  );
END

COMMIT;

SELECT
  (SELECT COUNT(*) FROM eChipTran) AS eChipTran_cnt,
  (SELECT COUNT(*) FROM eChipTran WHERE wType='I' AND wStatus='O') AS chip_I_O,
  (SELECT COUNT(*) FROM eCapitalTran) AS eCapitalTran_cnt,
  (SELECT COUNT(*) FROM eCapitalTran WHERE wType='H' AND wTranType='CS' AND wStatus='O') AS hold_cnt,
  (SELECT COUNT(*) FROM mAgentBal WHERE wAgentCodeIn=@agent) AS mAgentBal_cnt,
  @ref_chip AS chip_ref,
  @ref_cap AS hold_ref,
  @agent AS demo_agent,
  @chip AS chip;

-- 存单列表探测 pType=I
EXEC spq.GetChipTran
  @pAgentCodeIn = '1000099001',
  @pAgentCName = '',
  @pLineGrp = '',
  @pLocation = '',
  @pLocationGrp = 'mac01',
  @pCompNo = 10,
  @pCageCodeIn = '1000000001',
  @pCurrCode = 'HKD',
  @pFmDate = '2026-07-01',
  @pToDate = '2026-12-31',
  @pType = 'I',
  @pTranType = '',
  @pStatus = 'O',
  @pDepositor = '',
  @pIsInternal = 'Y',
  @pIsIncForeignGrp = 'Y',
  @pIsShowBPlay_B = 'N',
  @pSort = 'A',
  @pPageNum = 1,
  @pPageSize = 20,
  @pIsSysTran = 'N';

-- Hold 面板
EXEC spq.GetCapitalTran_ByAgent_Hold
  @pAgentCodeIn = '1000099001',
  @pLocationGrp = 'mac01',
  @pCurrCode = 'HKD';
GO
