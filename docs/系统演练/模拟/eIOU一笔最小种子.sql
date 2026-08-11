-- eIOU 一笔最小演示种子（非生产 · 0064）
-- 依据：
--   Marker 模块 · spq.GetIOUTran_ByCage（MARKERLST）
--   表 eIOUTran NOT NULL 列 + TranType IO/SO + Status O + Pending>0
-- 依赖：mAgent DEMO 1000099001（mAgent最小种子）；期/班可选
-- 不做：spa.SetIOUTran 正式写路径 / 罚息 / 特殊贷 eSpecialIOUTran
-- 审计：skipTableLog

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
DECLARE @period varchar(14) = ISNULL((
  SELECT TOP 1 wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo=@comp ORDER BY wStartDate DESC
), '10_202607_001');
DECLARE @today date = CAST(dbo.fnUTC8Now() AS date);
DECLARE @shift char(1) = ISNULL((
  SELECT TOP 1 wShift FROM eCompShift WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wDate=@today ORDER BY wShift
), '1');
DECLARE @now datetime2 = dbo.fnUTC8Now();
DECLARE @rid bigint = 6000000001;
DECLARE @ref varchar(15) = 'DIOU' + CONVERT(varchar(8), @today, 112); -- DIOUyyyyMMdd
DECLARE @amt numeric(18,4) = 50000.0000;
DECLARE @guid varchar(30) = 'DEMO-IOU-0064';
DECLARE @msg varchar(100);

IF NOT EXISTS (SELECT 1 FROM mAgent WHERE wAgentCodeIn=@agent)
BEGIN
  RAISERROR(N'mAgent DEMO missing — run mAgent最小种子.sql first', 16, 1);
  RETURN;
END

BEGIN TRAN;

IF NOT EXISTS (SELECT 1 FROM eIOUTran WHERE RowID=@rid OR wGuid=@guid OR wRefNo=@ref)
BEGIN
  INSERT INTO eIOUTran (
    RowID, wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wCounter,
    wTranType, wIOUType, wAgentCodeIn, wAgentCodeInRoll, wAgentStaff, wBorrower,
    wOrgDate, wRefNo, wCurrCode, wAmount, wAmount_ToNew, wCreditDay, wPenaltyRate, wRemark,
    wStatus, wLastSettleDate, wTotSetAmt, wReferRID, wPeriodCodeIn, wUpdBy, wUpdDt,
    wReturnType, wIsVoid, wCageTotal, wGroupTotal, wGroupAllTotal, wBadDebt,
    wFxRate, wAmountHKD, wTotSetAmtHKD, wGuid, wSysRemark, wRollSource,
    wRateType, wHoldStoreRate, wMaxIOUHoldAmt, wCreditAgentCodeIn, wRoveRefNo,
    wSourceCurrCode, wSourceFxRate
  )
  VALUES (
    @rid, @comp, @cage, @today, @now, @shift, '01',
    'IO', 'IOU', @agent, @agent, N'演示', N'演示借款人',
    @now, @ref, 'HKD', @amt, 0, 7, 0, N'docs seed 0064',
    'O', NULL, 0, '', @period, 1000000001, @now,
    '', 'N', @amt, @amt, @amt, 'N',
    1, @amt, 0, @guid, N'', 'MANUAL',
    'D', 0, 0, @agent, '',
    'HKD', 1
  );
END

COMMIT;

SELECT
  (SELECT COUNT(*) FROM eIOUTran) AS eIOUTran_cnt,
  (SELECT COUNT(*) FROM eIOUTran WHERE wStatus='O' AND wAmount > ISNULL(wTotSetAmt,0)) AS outstanding_cnt,
  @ref AS demo_ref,
  @agent AS demo_agent,
  @amt AS amount;

-- MARKERLST 列表探测
DECLARE @pMsg varchar(100);
EXEC spq.GetIOUTran_ByCage
  @pAllLevelAgentCodeIn = '',
  @pStatus = 'O',
  @pPendingAmount = NULL,
  @pIOUType = '',
  @pCurDateFrom = '2026-07-01',
  @pCurDateTo = '2026-12-31',
  @pCompNo = 10,
  @pRefNo = '',
  @pCompLocation = '',
  @pCompLocationGrp = 'mac01',
  @pCurrCode = '',
  @pLineGrp = '',
  @pCageCodeIn = '',
  @pTranType = '',
  @pPageNum = 1,
  @pPageSize = 20,
  @pMsg = @pMsg OUTPUT;
SELECT @pMsg AS list_msg;
GO
