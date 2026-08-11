-- 存卡 B + 一条龙 eRollingCentre 一笔最小演示种子（非生产 · 0066）
-- 依据：GetChipTran B · GetRollingCenterLst(PlayType=A · ECHIP_B O) · DetailsLst(RefNo=eRoll.wTranNo)
-- 结构补洞：eRollingCentre 缺 wCustomerRid/wDepositor（权威 SP 引用、表文件无）— 幂等 ALTER 后 GO
-- 依赖：mAgent DEMO · eRoll 一笔
-- 审计：skipTableLog

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;
SET ANSI_PADDING ON;
SET ANSI_WARNINGS ON;
SET CONCAT_NULL_YIELDS_NULL ON;
SET ARITHABORT ON;

/* ---- 0) 结构漂移补列（须单独批次） ---- */
IF COL_LENGTH('dbo.eRollingCentre', 'wCustomerRid') IS NULL
  ALTER TABLE dbo.eRollingCentre ADD wCustomerRid bigint NULL;
IF COL_LENGTH('dbo.eRollingCentre', 'wDepositor') IS NULL
  ALTER TABLE dbo.eRollingCentre ADD wDepositor nvarchar(50) NULL;
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;
SET QUOTED_IDENTIFIER ON;
SET ANSI_NULLS ON;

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
DECLARE @rid_chipB bigint = 7000000011;
DECLARE @ref_chipB varchar(15) = 'DCHIPB' + CONVERT(varchar(8), @today, 112);
-- Guid 须含 STC/CTC，否则 GetChipTran @pIsSysTran='N' 滤掉
DECLARE @guid_chipB varchar(30) = 'DEMO-CHIPB-STC-0066';
DECLARE @amt_b numeric(18,4) = 60000.0000;
DECLARE @batch varchar(30) = 'DEMO-RC-BATCH-0066';
DECLARE @rc_rid bigint = 8000000001;
DECLARE @rc_ref varchar(30) = 'DRC' + CONVERT(varchar(8), @today, 112);
DECLARE @dtl_src bigint = 8000000011;
DECLARE @dtl_roll bigint = 8000000012;
DECLARE @roll_tran varchar(14) = ISNULL((
  SELECT TOP 1 wTranNo FROM eRollTran WHERE wAgentCodeIn=@agent ORDER BY RowID
), 'D' + CONVERT(varchar(8), @today, 112) + '001');
DECLARE @roll_rid bigint = ISNULL((
  SELECT TOP 1 RowID FROM eRollTran WHERE wTranNo=@roll_tran
), 5000000001);

IF NOT EXISTS (SELECT 1 FROM mAgent WHERE wAgentCodeIn=@agent)
BEGIN
  RAISERROR(N'mAgent DEMO missing', 16, 1);
  RETURN;
END

BEGIN TRAN;

/* ---- 1) 存卡 B ---- */
UPDATE eChipTran SET wGuid = @guid_chipB
WHERE (RowID = @rid_chipB OR wRefNo = @ref_chipB)
  AND (wGuid IS NULL OR (CHARINDEX('STC', wGuid) = 0 AND CHARINDEX('CTC', wGuid) = 0));

IF NOT EXISTS (SELECT 1 FROM eChipTran WHERE RowID=@rid_chipB OR wGuid=@guid_chipB OR wRefNo=@ref_chipB)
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
    @rid_chipB, @comp, @cage, @today, @now, @shift, @now, '01',
    'CS', @agent, N'演示存卡', @ref_chipB, @chip, @amt_b, 0,
    0, 0, 'STORE_C', 'B', N'', N'docs seed 0066 chip B',
    'O', NULL, 0, 0, @period,
    0, 0, '', @guid_chipB, 1000000001, @now, 0,
    'N', 'N', '', NULL, '', '',
    NULL, '', 'HKD', 1, NULL, '',
    'N', 0, 0, 0, 0,
    0, 0, 0, ''
  );
END

/* ---- 2) eRollingCentre PlayType=A ---- */
IF NOT EXISTS (SELECT 1 FROM eRollingCentre WHERE RowID=@rc_rid OR wBatchGuid=@batch)
BEGIN
  INSERT INTO eRollingCentre (
    RowID, wBatchGuid, wSystage, wStatus, wAgentCodeIn, wChipCode, wCurrCode,
    wRateType, wIsSkipNation, wSettleCurrCode, wRefNo, wCompNo, wUpdDt, wUpdBy,
    wPlayType, wFxRate, wRemark, wCustomerRid, wDepositor
  )
  VALUES (
    @rc_rid, @batch, 1, 'O', @agent, @chip, 'HKD',
    'D', 'N', 'HKD', @rc_ref, @comp, @now, 1000000001,
    'A', 1, N'docs seed 0066 rolling centre', NULL, N'演示'
  );
END

/* ---- 3) Dtl 资金源 ECHIP_B O ---- */
UPDATE eRollingCentreDtl SET wGuid = @guid_chipB WHERE RowID = @dtl_src AND ISNULL(wGuid,'') <> @guid_chipB;

IF NOT EXISTS (SELECT 1 FROM eRollingCentreDtl WHERE RowID=@dtl_src)
BEGIN
  INSERT INTO eRollingCentreDtl (
    RowID, wCompNo, wCageCodeIn, wCurDateTime, wBatchGuid, wGuid, wRefRid, wRefNo,
    wType, wTranType, wCurrCode, wAmount, wTotSetAmt, wSourceType, wStatus,
    wRemark, wCurrCode_Org, wFxRate, wCompNo_Org, wCageCodeIn_Org, wAgentCodeIn_Org,
    wAmount_Org, wSettleRid, wTotSetAmt_Org, wRollingXML, wTransferXML
  )
  VALUES (
    @dtl_src, @comp, @cage, @now, @batch, @guid_chipB, @rid_chipB, @ref_chipB,
    'ECHIP_B', 'CS', 'HKD', @amt_b, 0, 'CHIPB', 'O',
    N'source chip B', 'HKD', 1, @comp, @cage, @agent,
    @amt_b, NULL, 0, N'', N''
  );
END

/* ---- 4) Dtl ROLLING 绑 eRollTran ---- */
IF NOT EXISTS (SELECT 1 FROM eRollingCentreDtl WHERE RowID=@dtl_roll)
BEGIN
  INSERT INTO eRollingCentreDtl (
    RowID, wCompNo, wCageCodeIn, wCurDateTime, wBatchGuid, wGuid, wRefRid, wRefNo,
    wType, wTranType, wCurrCode, wAmount, wTotSetAmt, wSourceType, wStatus,
    wRemark, wCurrCode_Org, wFxRate, wCompNo_Org, wCageCodeIn_Org, wAgentCodeIn_Org,
    wAmount_Org, wSettleRid, wTotSetAmt_Org, wRollingXML, wTransferXML
  )
  VALUES (
    @dtl_roll, @comp, @cage, DATEADD(MINUTE, 5, @now), @batch, 'DEMO-ROLL-0063', @roll_rid, @roll_tran,
    'ROLLING', 'CS', 'HKD', 100000, 0, 'ROLL', 'C',
    N'rolling card link', 'HKD', 1, @comp, @cage, @agent,
    100000, NULL, 0, N'', N''
  );
END

COMMIT;

SELECT
  (SELECT COUNT(*) FROM eChipTran WHERE wType='B') AS chipB_cnt,
  (SELECT COUNT(*) FROM eRollingCentre) AS rc_cnt,
  (SELECT COUNT(*) FROM eRollingCentreDtl) AS rcd_cnt,
  (SELECT COUNT(*) FROM eRollingCentreDtl WHERE wType='ECHIP_B' AND wStatus='O') AS src_open,
  @batch AS batch_guid,
  @ref_chipB AS chipB_ref,
  @roll_tran AS roll_tran,
  @rc_ref AS rc_ref;

EXEC spq.GetChipTran
  @pAgentCodeIn = '1000099001', @pAgentCName = '', @pLineGrp = '',
  @pLocation = '', @pLocationGrp = 'mac01', @pCompNo = 10,
  @pCageCodeIn = '1000000001', @pCurrCode = 'HKD',
  @pFmDate = '2026-07-01', @pToDate = '2026-12-31',
  @pType = 'B', @pTranType = '', @pStatus = 'O', @pDepositor = '',
  @pIsInternal = 'Y', @pIsIncForeignGrp = 'Y', @pIsShowBPlay_B = 'N',
  @pSort = 'A', @pPageNum = 1, @pPageSize = 20, @pIsSysTran = 'N';

IF OBJECT_ID('spq.GetRollingCenterLst') IS NOT NULL
  EXEC spq.GetRollingCenterLst
    NULL, '', 10, '2026-07-01', '2026-12-31', '', '', 'N', 20, 1, '', '', NULL, '', NULL;
ELSE
  SELECT 'spq.GetRollingCenterLst NOT DEPLOYED' AS warn;

IF OBJECT_ID('spq.GetRollingCenterDetailsLst') IS NOT NULL
BEGIN
  DECLARE @xml xml = N'<DataSet><Record wGuid="DEMO-RC-BATCH-0066" /></DataSet>';
  EXEC spq.GetRollingCenterDetailsLst @pBatchGuidXML = @xml;
END
GO
