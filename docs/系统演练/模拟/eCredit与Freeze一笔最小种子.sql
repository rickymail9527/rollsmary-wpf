-- eCredit 批额 + Freeze 持冻 一笔最小演示种子（非生产 · 0067）
-- 依据：
--   GetAgentSummaryCredit_UpLvl（eCreditTran Status=O；代理 wType 常为 AGENT）
--   GetCapitalTran_ByAgent_Freeze（eCapitalTran Type=F TranType=CS Status=O + mAgentIOU.wRefNo）
-- 依赖：mAgent DEMO · eIOU 一笔（DIOU* → mAgentIOU）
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
DECLARE @iou_ref varchar(15) = ISNULL((
  SELECT TOP 1 wRefNo FROM mAgentIOU WHERE wAgentCodeIn=@agent ORDER BY wCurDateTime DESC
), 'DIOU' + CONVERT(varchar(8), @today, 112));
DECLARE @iou_rid bigint = ISNULL((SELECT TOP 1 RowID FROM eIOUTran WHERE wRefNo=@iou_ref), 6000000001);
DECLARE @cred_rid bigint = 9000000001;
DECLARE @guid_frz varchar(30) = 'DEMO-FREEZE-0067';
DECLARE @ref_frz varchar(15) = 'DFRZ' + CONVERT(varchar(8), @today, 112);

IF NOT EXISTS (SELECT 1 FROM mAgent WHERE wAgentCodeIn=@agent)
BEGIN
  RAISERROR(N'mAgent DEMO missing', 16, 1);
  RETURN;
END

BEGIN TRAN;

/* Credit SP 过滤 a.wType='AGENT' — 演示户补齐 */
UPDATE mAgent SET wType = N'AGENT' WHERE wAgentCodeIn = @agent AND ISNULL(wType,'') = '';

/* ---- 1) eCreditTran 批额主档 Status=O ---- */
IF NOT EXISTS (SELECT 1 FROM eCreditTran WHERE RowID=@cred_rid OR (wAgentCodeIn=@agent AND wStatus='O' AND wCreditAmt > 0))
BEGIN
  INSERT INTO eCreditTran (
    RowID, wCompNo, wCageCodeIn, wCurDateTime, wAgentCodeIn, wType,
    wCreditDay, wCreditAmt, wCapitalAmt, wMthInterestAmt, wPercent, wGuarantorCodeIn,
    wCreateDate, wRemark, wUpdBy, wUpdDt, wCreditCapitalAmt, wStatus, wURemark,
    wMasterCasinoCreditAmt, wCashLoanAmt, wCreditAmtYellow, wCreditAmtForeign,
    wCreditAmtDiff, wCapitalAmtDiff, wMthInterestAmtDiff, wCreditCapitalAmtDiff,
    wMasterCasinoCreditAmtDiff, wCashLoanAmtDiff, wCreditAmtYellowDiff, wCreditAmtForeignDiff,
    wLocationGrp, wCurrCode, wForeignCapitalAmt, wForeignCapitalAmtDiff,
    wExtGrpCreditAmt, wExtGrpCreditAmtDiff, wFxRate
  )
  VALUES (
    @cred_rid, @comp, @cage, @now, @agent, N'CREDIT',
    7, 200000.0000, 50000.0000, 0, 0, N'',
    @today, N'docs seed 0067 credit', 1000000001, @now, 30000.0000, 'O', N'DEMO',
    0, 0, 0, 0,
    200000.0000, 50000.0000, 0, 30000.0000,
    0, 0, 0, 0,
    N'mac01', N'HKD', 0, 0,
    0, 0, 1
  );
END

/* ---- 2) Freeze eCapitalTran Type=F 绑 IOU ---- */
IF NOT EXISTS (SELECT 1 FROM eCapitalTran WHERE wGuid=@guid_frz OR wRefNo=@ref_frz)
BEGIN
  INSERT INTO eCapitalTran (
    wCompNo, wCageCodeIn, wDate, wCurDateTime, wShift, wOrgDate,
    wTranType, wAgentCodeIn, wDepositor, wRefNo, wChipCode, wAmount, wAmount_ToNew,
    wType, wSysRemark, wRemark, wStatus, wLastSettleDate, wTotSetAmt, wGrpTotAmt,
    wPeriodCodeIn, wPrtPage, wPrtRow, wLinkRefNo, wGuid, wUpdBy, wUpdDt,
    wIsInternal, wIsInterest, wInterestYearMth, wAuthBy, wCustomerRid,
    wIOURid, wIOUType, wIOURefNo, wCurrCode, wFxRate, wAmountHKD, wTotSetAmtHKD, wGrpTotAmtHKD,
    wCounter, wMIType, wLineGrp
  )
  VALUES (
    @comp, @cage, @today, @now, @shift, @now,
    'CS', @agent, N'演示冻结', @ref_frz, @chip, 10000.000000, 0,
    'F', N'', N'docs seed 0067 freeze F/CS/O', 'O', NULL, 0, 10000.000000,
    @period, 0, 0, '', @guid_frz, 1000000001, @now,
    'N', 'N', '', NULL, NULL,
    @iou_rid, N'IOU', @iou_ref, 'HKD', 1, 10000.000000, 0, 10000.000000,
    '01', '', ''
  );
END

COMMIT;

SELECT
  (SELECT COUNT(*) FROM eCreditTran WHERE wAgentCodeIn=@agent AND wStatus='O') AS credit_O,
  (SELECT COUNT(*) FROM eCapitalTran WHERE wType='F' AND wStatus='O') AS freeze_O,
  (SELECT wType FROM mAgent WHERE wAgentCodeIn=@agent) AS agent_type,
  @iou_ref AS iou_ref,
  @ref_frz AS freeze_ref;

EXEC spq.GetCapitalTran_ByAgent_Freeze @pAgentCodeIn = '1000099001', @pCurrCode = 'HKD';

IF OBJECT_ID('spq.GetAgentSummaryCredit_UpLvl') IS NOT NULL
  EXEC spq.GetAgentSummaryCredit_UpLvl @pAgentCodeIn = '1000099001', @pIsUpAgent = N'N';
ELSE IF OBJECT_ID('dbo.spqGetAgentSummaryCredit_UpLvl') IS NOT NULL
  EXEC dbo.spqGetAgentSummaryCredit_UpLvl '1000099001';
GO
