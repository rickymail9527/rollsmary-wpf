-- eRoll 一笔最小演示种子（非生产 · 0063）
-- 依据：
--   GetRollEnq 表级字典（eRollTran + Dtl + DtlRatio + mAgent + mAgentLevel）
--   util.spzCreateSysRec 的 mRollType C/I
--   SetRollingV2 / mRollCombo 形态（mac01 + LIVE + chip + HKD）
--   演示户 DEMO 1000099001（依赖 mAgent最小种子）
-- 不做：正式 spa.eRollTranRecordInsertXML / SetRollingV2 全状态机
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
DECLARE @loc varchar(15) = ISNULL((SELECT TOP 1 wLocationGrp FROM mCompany WHERE wCompNo=@comp), 'mac01');
DECLARE @period varchar(14) = ISNULL((
  SELECT TOP 1 wPeriodCodeIn FROM mSettlePeriod WHERE wCompNo=@comp ORDER BY wStartDate DESC
), '10_202607_001');
DECLARE @chip varchar(10) = ISNULL((
  SELECT TOP 1 wChipCode FROM mChip WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wChipCode LIKE 'HKD%' ORDER BY wChipCode
), 'HKDB');
DECLARE @curr varchar(3) = 'HKD';
DECLARE @today date = CAST(dbo.fnUTC8Now() AS date);
DECLARE @shift char(1) = ISNULL((
  SELECT TOP 1 wShift FROM eCompShift WHERE wCompNo=@comp AND wCageCodeIn=@cage AND wDate=@today ORDER BY wShift
), '1');
DECLARE @now datetime2 = dbo.fnUTC8Now();
DECLARE @tranNo varchar(14) = 'D' + CONVERT(varchar(8), @today, 112) + '001'; -- DyyyyMMdd001
DECLARE @guid varchar(30) = 'DEMO-ROLL-0063';
DECLARE @roll numeric(22,4) = 100000.0000; -- 10 万（演示）
DECLARE @hdr bigint = 5000000001;
DECLARE @dtl bigint = 5000000002;
DECLARE @ratio bigint = 5000000003;
DECLARE @lvl bigint = 5000000004;
DECLARE @rtC bigint = 2100000001;
DECLARE @rtI bigint = 2100000002;
DECLARE @n int;

IF NOT EXISTS (SELECT 1 FROM mAgent WHERE wAgentCodeIn=@agent)
BEGIN
  RAISERROR(N'mAgent DEMO 1000099001 missing — run mAgent最小种子.sql first', 16, 1);
  RETURN;
END

BEGIN TRAN;

/* ---- 1) mRollType C/I（spzCreateSysRec 形态） ---- */
IF NOT EXISTS (SELECT 1 FROM mRollType WHERE wCompNo=@comp AND wRollTypeCode='C')
  INSERT INTO mRollType (RowID, wCompNo, wRollTypeCode, wCName, wEName, wStatus, wMain, wTerminateDate, wUpdBy, wUpdDt)
  VALUES (@rtC, @comp, 'C', N'現金', N'Cash', 'A', 1, NULL, 1000000001, @now);

IF NOT EXISTS (SELECT 1 FROM mRollType WHERE wCompNo=@comp AND wRollTypeCode='I')
  INSERT INTO mRollType (RowID, wCompNo, wRollTypeCode, wCName, wEName, wStatus, wMain, wTerminateDate, wUpdBy, wUpdDt)
  VALUES (@rtI, @comp, 'I', N'IOU', N'IOU', 'A', 0, NULL, 1000000001, @now);

/* ---- 2) mRollCombo 最小一行（SetRolling 资金源） ---- */
IF NOT EXISTS (
  SELECT 1 FROM mRollCombo
  WHERE wLocationGrp=@loc AND wPlayType='' AND wChipCode=@chip AND wCurrCode=@curr AND wShowType=''
)
  INSERT INTO mRollCombo (
    wLocationGrp, wPlayType, wChipCode, wCurrCode, wShowType,
    wCounterChipCode, wIOUCurrCode, wRollComboCName, wRollComboEName, wRollCombo,
    wCompNoAvailable, wSettleCurrCode
  )
  VALUES (
    @loc, '', @chip, @curr, '',
    @chip, @curr, N'演示轉碼組合', N'Demo Roll Combo', @chip + @curr,
    CONVERT(varchar(100), @comp), @curr
  );

/* ---- 3) mAgentLevel 自指（GetRollEnq INNER #sTmpAgentLevel） ---- */
IF NOT EXISTS (
  SELECT 1 FROM mAgentLevel
  WHERE wAgentCodeIn=@agent AND wLvlAgentCodeIn=@agent AND ISNULL(wExpireYearMth,'')=''
)
  INSERT INTO mAgentLevel (
    RowID, wAgentCodeIn, wAgentLevel, wLvlAgentCodeIn, wType,
    wEffectYearMth, wExpireYearMth, wIsShareGrp, wShareLevel, wGroupHasCapital
  )
  VALUES (
    @lvl, @agent, 3, @agent, N'',
    N'202607', N'', N'N', NULL, 0
  );

/* ---- 4) eRollTran 头 ---- */
IF NOT EXISTS (SELECT 1 FROM eRollTran WHERE RowID=@hdr OR wGuid=@guid)
BEGIN
  INSERT INTO eRollTran (
    RowID, wCompNo, wCageCodeIn, wTranNo, wDate, wShift,
    wInDateTime, wOutDateTime, wCounter, wRollCount, wChipCode, wAgentCodeIn, wCurrCode,
    wCardCode, wRolling, wRollingKey, wCustWinLoss, wStatus, wStatus_Place, wStatus_SMS,
    wPeriodCodeIn, wUpdBy, wUpdDt, wAgentStaffName, wFxRate,
    wIsOperateTran, wShowType, wPlayType, wCustType,
    wIsSCGunner, wPointSettleType, wTableCheckOutAmt, wTips, wWinLoss,
    wGuid, wArchive, wIsSkipNation, wSettleCurrCode
  )
  VALUES (
    @hdr, @comp, @cage, @tranNo, @today, @shift,
    @now, @now, '01', '01', @chip, @agent, @curr,
    N'DEMO', @roll, 0, 0, 'C', 'C', 'N',
    @period, 1000000001, @now, N'演示', 1,
    'N', '', '', 'N',
    'Y', '', 0, 0, 0,
    @guid, 'N', 'N', @curr
  );
END

/* ---- 5) eRollTranDtl 明细 ---- */
IF NOT EXISTS (SELECT 1 FROM eRollTranDtl WHERE RowID=@dtl OR (wTranNo=@tranNo AND wCompNo=@comp AND wSeqNo=1))
BEGIN
  INSERT INTO eRollTranDtl (
    RowID, wCompNo, wCageCodeIn, wTranNo, wSeqNo, wDate, wShift, wPeriodCodeIn,
    wRollDateTime, wCashType, wRolling, wDailyBal, wMthBal, wRemark, wSetType,
    wUpdBy, wUpdDt, wAgentCodeIn, wCurrCode, wFxRate, wFxRateChip, wRollingHKD,
    wRollSource, wGuid, wArchive, wSettleCurrCode, wSettleInstantRefNo, wPlaceUpdBy, wSection,
    wYear, wMonth
  )
  VALUES (
    @dtl, @comp, @cage, @tranNo, 1, @today, @shift, @period,
    @now, 'C', @roll, @roll, @roll, N'docs seed 0063', 'N',
    1000000001, @now, @agent, @curr, 1, 1, @roll,
    'MANUAL', @guid, 'N', @curr, '', 0, 1,
    CONVERT(varchar(4), YEAR(@today)), RIGHT('0'+CONVERT(varchar(2), MONTH(@today)), 2)
  );
END

/* ---- 6) eRollTranDtlRatio（GetRollEnq INNER） ---- */
IF NOT EXISTS (SELECT 1 FROM eRollTranDtlRatio WHERE RowID=@ratio OR wReferRID=@dtl)
BEGIN
  INSERT INTO eRollTranDtlRatio (
    RowID, wReferRID, wRollTypeCode, wRollInput, wRollRatio, wRatio, wUpdBy, wUpdDt, wArchive
  )
  VALUES (
    @ratio, @dtl, 'C', @roll, 100, 100, 1000000001, @now, 'N'
  );
END

COMMIT;

SELECT
  (SELECT COUNT(*) FROM mRollType WHERE wCompNo=@comp) AS mRollType_cnt,
  (SELECT COUNT(*) FROM mRollCombo WHERE wLocationGrp=@loc) AS mRollCombo_cnt,
  (SELECT COUNT(*) FROM mAgentLevel WHERE wAgentCodeIn=@agent) AS mAgentLevel_cnt,
  (SELECT COUNT(*) FROM eRollTran) AS eRollTran_cnt,
  (SELECT COUNT(*) FROM eRollTranDtl) AS eRollTranDtl_cnt,
  (SELECT COUNT(*) FROM eRollTranDtlRatio) AS eRollTranDtlRatio_cnt,
  @tranNo AS demo_tran,
  @agent AS demo_agent,
  @chip AS chip,
  @period AS period,
  @today AS roll_date;

-- 转码查询探测（宽日期 / 主司）
EXEC spq.GetRollEnq
  @pAgentCodeIn = '',
  @pCompNo = '10',
  @pCageCodeIn = '1000000001',
  @pFromDate = NULL,
  @pToDate = NULL,
  @pYearMth = '',
  @pRollingAmt = 0,
  @pLineGrp = '',
  @pRtnCur = 'HKD',
  @pLocationGrp = 'mac01',
  @pChipCode = '',
  @pCurrCode = '',
  @pPlayType = '',
  @pCustType = '',
  @pChipType = '',
  @pIncludeRollingInstant = 'N',
  @pIncludeLineGrpType = 'N',
  @pSettleCurrCode = '',
  @pExcludePropsChipAcct = 'N',
  @pIncludeDownAgent = 'N',
  @pIncludeProgramRolling = 'N';
GO
